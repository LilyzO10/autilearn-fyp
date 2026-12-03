import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../buddy.dart';
import '../models/buddy_kind.dart';
import '../services/buddy_ai_service.dart';

/// Small seam over the app voice. [BuddyVoiceSpeaker] touches the audio
/// plugin only when the buddy actually speaks, so tests and the first frame
/// never pay for it.
abstract class BuddySpeaker {
  ValueListenable<bool> get talking;
  Future<void> say(String text);
  Future<void> stop();
}

class BuddyVoiceSpeaker implements BuddySpeaker {
  final ValueNotifier<bool> _talking = ValueNotifier<bool>(false);
  BuddyVoice? _voice;

  void _start() {
    if (_voice != null) return;
    _voice = BuddyVoice.instance;
    _voice!.talking
        .addListener(() => _talking.value = _voice!.talking.value);
  }

  @override
  ValueListenable<bool> get talking => _talking;

  @override
  Future<void> say(String text) async {
    _start();
    await _voice!.say(text);
  }

  @override
  Future<void> stop() async {
    await _voice?.stop();
    _talking.value = false;
  }
}

/// Tiny storage seam so the controller can be tested without plugins.
abstract class BuddyPrefs {
  Future<String?> readKind();
  Future<bool?> readMuted();
  Future<void> saveKind(String id);
  Future<void> saveMuted(bool muted);
}

class SharedPrefsBuddyPrefs implements BuddyPrefs {
  static const _kindKey = 'buddy_kind';
  static const _mutedKey = 'buddy_muted';

  @override
  Future<String?> readKind() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_kindKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool?> readMuted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_mutedKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveKind(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kindKey, id);
    } catch (_) {}
  }

  @override
  Future<void> saveMuted(bool muted) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_mutedKey, muted);
    } catch (_) {}
  }
}

/// In-memory storage for widget and unit tests.
class MemoryBuddyPrefs implements BuddyPrefs {
  MemoryBuddyPrefs({this.kind, this.muted});
  String? kind;
  bool? muted;

  @override
  Future<String?> readKind() async => kind;
  @override
  Future<bool?> readMuted() async => muted;
  @override
  Future<void> saveKind(String id) async => kind = id;
  @override
  Future<void> saveMuted(bool value) async => muted = value;
}

/// One controller for the whole app. Screens call the four hooks directly:
///
/// ```dart
/// BuddyController.instance.introduceLesson('Count fruits', 'Put five in the basket.');
/// BuddyController.instance.celebrateWin('Five grapes are in the basket.');
/// BuddyController.instance.giveHint(question, 2);
/// BuddyController.instance.explainStepByStep(question, 'You chose three.');
/// ```
///
/// Everything else, including the speech bubble, listens to this object, so a
/// new screen only needs a [BuddyPanel] and the four calls.
class BuddyController extends ChangeNotifier {
  BuddyController({
    BuddyAIService? ai,
    BuddyPrefs? prefs,
    BuddySpeaker? speaker,
  })  : ai = ai ?? const RuleBasedBuddyAI(),
        _prefs = prefs ?? SharedPrefsBuddyPrefs(),
        _speaker = speaker ?? BuddyVoiceSpeaker() {
    _speaker.talking.addListener(_onTalkingChanged);
  }

  static final BuddyController instance = BuddyController();

  /// Replace with [HttpBuddyAI] to use a real model. The default is offline.
  BuddyAIService ai;
  final BuddyPrefs _prefs;
  final BuddySpeaker _speaker;

  BuddyKind _kind = BuddyKind.rexy;
  bool _muted = false;
  bool _loaded = false;
  BuddyMood _mood = BuddyMood.idle;
  String _message = '';
  int _requestId = 0;
  Timer? _idleTimer;

  BuddyKind get kind => _kind;
  bool get muted => _muted;
  bool get loaded => _loaded;
  bool get talking => _speaker.talking.value;
  BuddyMood get mood => _mood;
  String get message => _message;

  /// Reads the saved buddy and mute choice. Safe to call more than once.
  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final savedKind = await _prefs.readKind();
    final savedMuted = await _prefs.readMuted();
    if (savedKind != null) {
      _kind = BuddyKind.values.firstWhere(
        (k) => k.name == savedKind,
        orElse: () => _kind,
      );
    }
    if (savedMuted != null) _muted = savedMuted;
    notifyListeners();
  }

  Future<void> selectKind(BuddyKind kind) async {
    if (_kind == kind) return;
    _kind = kind;
    notifyListeners();
    await _prefs.saveKind(kind.name);
    await say(kind == BuddyKind.rexy
        ? 'Hello. I am Rexy.'
        : 'Hello. I am Bleep.');
  }

  Future<void> setMuted(bool muted) async {
    _muted = muted;
    if (muted) await _speaker.stop();
    notifyListeners();
    await _prefs.saveMuted(muted);
  }

  void toggleMuted() => setMuted(!_muted);

  /// Replays the current line, if the buddy is not muted.
  void replay() {
    if (_message.isEmpty) return;
    _speakOnly(_message, _mood);
  }

  /// Updates the bubble without speaking. Useful when a screen already has
  /// its own recorded line (for example "Trace the number three").
  void setMessage(String text, {BuddyMood mood = BuddyMood.idle}) {
    _message = text;
    _mood = mood;
    notifyListeners();
  }

  Future<void> say(String text, {BuddyMood mood = BuddyMood.idle}) async {
    _message = text;
    _mood = mood;
    notifyListeners();
    _speakOnly(text, mood);
  }

  void _speakOnly(String text, BuddyMood mood) {
    if (_muted) {
      _scheduleIdle(seconds: _readingTime(text));
      return;
    }
    _idleTimer?.cancel();
    _speaker.say(text);
    _scheduleIdle(seconds: _readingTime(text) + 1, force: true);
  }

  double _readingTime(String text) {
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    return (2.2 + words * 0.42).clamp(2.5, 12);
  }

  void _onTalkingChanged() {
    notifyListeners();
    if (!_speaker.talking.value) {
      _scheduleIdle(seconds: _mood == BuddyMood.idle ? 0.6 : 2.6);
    }
  }

  void _scheduleIdle({required double seconds, bool force = false}) {
    _idleTimer?.cancel();
    _idleTimer = Timer(Duration(milliseconds: (seconds * 1000).round()), () {
      if (_mood == BuddyMood.idle && !force) return;
      _mood = BuddyMood.idle;
      notifyListeners();
    });
  }

  // ------------------------------------------------------------- lesson hooks

  Future<void> introduceLesson(String lessonTitle, String goal) async {
    final id = ++_requestId;
    final text = await ai.introduceLesson(
      buddy: _kind,
      lessonTitle: lessonTitle,
      goal: goal,
    );
    if (id != _requestId) return;
    await say(text, mood: BuddyMood.guiding);
  }

  Future<void> celebrateWin(String contextMessage) async {
    final id = ++_requestId;
    final text = await ai.celebrateWin(buddy: _kind, context: contextMessage);
    if (id != _requestId) return;
    await say(text, mood: BuddyMood.celebrating);
  }

  Future<void> giveHint(String questionContext, int attemptCount) async {
    final id = ++_requestId;
    final text = await ai.giveHint(
      buddy: _kind,
      questionContext: questionContext,
      attemptCount: attemptCount,
    );
    if (id != _requestId) return;
    await say(text, mood: BuddyMood.guiding);
  }

  Future<void> explainStepByStep(
      String questionContext, String wrongAnswer) async {
    final id = ++_requestId;
    final text = await ai.explainStepByStep(
      buddy: _kind,
      questionContext: questionContext,
      wrongAnswer: wrongAnswer,
    );
    if (id != _requestId) return;
    await say(text, mood: BuddyMood.guiding);
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _speaker.talking.removeListener(_onTalkingChanged);
    super.dispose();
  }
}
