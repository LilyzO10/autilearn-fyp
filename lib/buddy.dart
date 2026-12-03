import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'voice_clips.dart';

// ---------- Bobo's voice ----------
//
// Two layers:
//  1. Bundled neural recordings (assets/voice) for the learning content —
//     letters, words, numbers, animals, shapes and the main instructions.
//     These sound like a real person, because they were rendered with a neural
//     voice instead of the device's robotic TTS.
//  2. The device's best voice as a fallback for dynamic sentences ("You put
//     three apples in the basket").
class BuddyVoice {
  BuddyVoice._() {
    _player.onPlayerComplete.listen((_) => _finish());
    _player.onPlayerStateChanged.listen((state) {
      if (state == PlayerState.completed) _finish();
    });
  }

  static final BuddyVoice instance = BuddyVoice._();

  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  final ValueNotifier<bool> talking = ValueNotifier(false);

  bool enabled = true;
  double speechRate = 0.48;
  bool _ttsReady = false;
  Timer? _fallback;

  /// Speaks [text]. Uses a bundled recording when one exists for the exact
  /// sentence, otherwise the platform voice.
  Future<void> say(String text) async {
    _fallback?.cancel();
    if (!enabled) {
      await stop();
      return;
    }
    final clip = voiceClips[text];
    if (clip != null) {
      await _playClip(clip, text);
    } else {
      await _speak(text);
    }
  }

  Future<void> _playClip(String asset, String text) async {
    try {
      await _tts.stop();
      await _player.stop();
      talking.value = true;
      // Safety net in case a platform never reports completion.
      _fallback = Timer(const Duration(seconds: 12), _finish);
      await _player.play(AssetSource(asset.replaceFirst('assets/', '')));
    } catch (_) {
      await _speak(text);
    }
  }

  Future<void> _configure() async {
    if (_ttsReady) return;
    _ttsReady = true;
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage('en-US');
      await _tts.setPitch(1.0); // 1.0 = natural; 1.3 sounded cartoonish
      await _tts.setSpeechRate(speechRate);
      await _tts.setVolume(1.0);
      await _tts.setSharedInstance(true);
    } catch (_) {}
    try {
      _tts.setCompletionHandler(_finish);
      _tts.setCancelHandler(_finish);
      _tts.setErrorHandler((_) => _finish());
    } catch (_) {}
    await _pickVoice();
  }

  /// Prefer a natural English voice over the platform default.
  Future<void> _pickVoice() async {
    try {
      final voices = await _tts.getVoices;
      if (voices is! List) return;
      final english = voices
          .whereType<Map>()
          .where((v) => '${v['locale']}'.toLowerCase().startsWith('en'))
          .toList();
      const preferred = [
        'ava', 'aria', 'samantha', 'karen', 'jenny',
        'google us english', 'microsoft aria', 'zira',
      ];
      Map? best;
      for (final name in preferred) {
        for (final voice in english) {
          if ('${voice['name']}'.toLowerCase().contains(name)) {
            best = voice;
            break;
          }
        }
        if (best != null) break;
      }
      best ??= english.isNotEmpty ? english.first : null;
      if (best != null && best['name'] is String) {
        await _tts.setVoice({
          'name': best['name'],
          'locale': best['locale'] is String ? best['locale'] : 'en-US',
        });
      }
    } catch (_) {}
  }

  Future<void> _speak(String text) async {
    await _configure();
    _fallback?.cancel();
    talking.value = true;
    _fallback = Timer(Duration(milliseconds: 1200 + text.length * 70), _finish);
    try {
      await _player.stop();
      await _tts.stop();
      await _tts.setSpeechRate(speechRate);
      await _tts.speak(text);
    } catch (_) {
      _finish();
    }
  }

  void _finish() {
    _fallback?.cancel();
    talking.value = false;
  }

  Future<void> stop() async {
    _fallback?.cancel();
    talking.value = false;
    try {
      await _player.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

// ---------- Bobo the buddy (drawn with simple shapes) ----------
class Buddy extends StatefulWidget {
  final double size;
  final bool talking;
  final bool happy;
  const Buddy({
    super.key,
    this.size = 100,
    this.talking = false,
    this.happy = false,
  });

  @override
  State<Buddy> createState() => _BuddyState();
}

class _BuddyState extends State<Buddy> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _blinkTimer;
  bool _blink = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _blinkTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() => _blink = true);
      Timer(const Duration(milliseconds: 150), () {
        if (mounted) setState(() => _blink = false);
      });
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    const dark = Color(0xFF3B2A20);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final bob = math.sin(_c.value * 2 * math.pi);
        final open = widget.talking
            ? math.sin(_c.value * 2 * math.pi * 4).abs()
            : 0.0;
        return Transform.translate(
          offset: Offset(0, -4 * bob),
          child: SizedBox(
            width: s,
            height: s + 8,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // ears
                Positioned(
                  top: 0,
                  left: s * 0.08,
                  child: Container(
                    width: s * 0.24,
                    height: s * 0.24,
                    decoration: BoxDecoration(color: const Color(0xFFE58F3D), shape: BoxShape.circle, border: Border.all(color: const Color(0xFFB95E32), width: s * .025)),
                    child: Center(child: Container(width: s * .11, height: s * .11, decoration: const BoxDecoration(color: Color(0xFFFFC3A0), shape: BoxShape.circle))),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: s * 0.08,
                  child: Container(
                    width: s * 0.24,
                    height: s * 0.24,
                    decoration: BoxDecoration(color: const Color(0xFFE58F3D), shape: BoxShape.circle, border: Border.all(color: const Color(0xFFB95E32), width: s * .025)),
                    child: Center(child: Container(width: s * .11, height: s * .11, decoration: const BoxDecoration(color: Color(0xFFFFC3A0), shape: BoxShape.circle))),
                  ),
                ),
                // body
                Positioned(
                  top: s * 0.1,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const RadialGradient(center: Alignment(-.35, -.45), radius: 1.1, colors: [Color(0xFFFFCF7D), Color(0xFFF49A4E), Color(0xFFE47B43)]),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFB95E32), width: s * .035),
                      boxShadow: [BoxShadow(color: const Color(0xFF9E522E).withValues(alpha: .22), blurRadius: s * .08, offset: Offset(0, s * .035))],
                    ),
                  ),
                ),
                // eyes
                Positioned(
                  top: s * 0.4,
                  left: s * 0.28,
                  child: Container(
                    width: s * 0.1,
                    height: _blink ? s * 0.015 : s * 0.12,
                    decoration: BoxDecoration(
                      color: dark,
                      borderRadius: BorderRadius.circular(s),
                    ),
                  ),
                ),
                Positioned(top: s * .425, left: s * .305, child: Container(width: s * .035, height: s * .035, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))),
                Positioned(top: s * .425, right: s * .305, child: Container(width: s * .035, height: s * .035, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))),
                Positioned(
                  top: s * 0.4,
                  right: s * 0.28,
                  child: Container(
                    width: s * 0.1,
                    height: _blink ? s * 0.015 : s * 0.12,
                    decoration: BoxDecoration(
                      color: dark,
                      borderRadius: BorderRadius.circular(s),
                    ),
                  ),
                ),
                // cheeks
                Positioned(
                  top: s * 0.56,
                  left: s * 0.14,
                  child: Container(
                    width: s * 0.14,
                    height: s * 0.09,
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(255, 107, 107, 0.4),
                      borderRadius: BorderRadius.circular(s),
                    ),
                  ),
                ),
                Positioned(
                  top: s * 0.56,
                  right: s * 0.14,
                  child: Container(
                    width: s * 0.14,
                    height: s * 0.09,
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(255, 107, 107, 0.4),
                      borderRadius: BorderRadius.circular(s),
                    ),
                  ),
                ),
                // mouth: smile when quiet, opens and closes when talking
                Positioned(
                  top: s * 0.62,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: widget.talking
                        ? Container(
                            width: s * 0.2,
                            height: s * (0.05 + 0.12 * open),
                            decoration: BoxDecoration(
                              color: dark,
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(s),
                              ),
                            ),
                          )
                        : Container(
                            width: s * 0.24,
                            height: s * 0.1,
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: dark,
                                  width: s * 0.03,
                                ),
                              ),
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(s),
                              ),
                            ),
                          ),
                  ),
                ),
                if (widget.happy)
                  Positioned(
                    top: -s * 0.1,
                    right: -s * 0.05,
                    child: Text('⭐', style: TextStyle(fontSize: s * 0.28)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SpeechBubble extends StatelessWidget {
  final String text;
  const SpeechBubble({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5DDF8), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x140F1635), blurRadius: 12, offset: Offset(0, 5))],
      ),
      child: Text(text, style: const TextStyle(fontSize: 16, height: 1.35, color: Color(0xFF35304F), fontWeight: FontWeight.w600)),
    );
  }
}

// Bobo is rendered by the home dashboard's welcome banner and by each
// activity screen, so the older BuddyBanner widget was removed.
