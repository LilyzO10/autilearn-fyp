import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'data/progress_store.dart';
import 'module_hub_screen.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';
import 'features/learning_buddy/models/buddy_kind.dart';
import 'features/learning_buddy/screens/buddy_selection_screen.dart';
import 'features/learning_buddy/widgets/buddy_avatar.dart';
import 'widgets/autilearn_components.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Composition root: the only place that knows about SharedPreferences.
  final prefs = await SharedPreferences.getInstance();
  final progress = ProgressRepository(PrefsProgressStore(prefs));

  BuddyVoice.instance.enabled = progress.voiceEnabled;
  BuddyVoice.instance.speechRate = progress.speechRate;
  // Restores the chosen buddy and its mute setting before the first frame.
  BuddyController.instance.load();
  runApp(AutiLearnApp(progress: progress));
}

class AutiLearnApp extends StatelessWidget {
  final ProgressRepository progress;
  const AutiLearnApp({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutiLearn',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            minimumSize: const Size(48, 48),
          ),
        ),
      ),
      home: AutiLearnLandingScreen(
        progress: progress,
        hasProfile: progress.hasProfile,
      ),
    );
  }
}

// ---------------- Animated AutiLearn opening screen ----------------
class AutiLearnLandingScreen extends StatelessWidget {
  final ProgressRepository progress;
  final bool hasProfile;

  const AutiLearnLandingScreen({
    super.key,
    required this.progress,
    required this.hasProfile,
  });

  void _play(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => hasProfile
            ? HomeScreen(progress: progress)
            : WelcomeScreen(progress: progress),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxHeight: 390),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: const Color(0xFFE4E9FA)),
                          boxShadow: const [
                            BoxShadow(color: Color(0x102F477A), blurRadius: 22, offset: Offset(0, 8)),
                          ],
                        ),
                        child: Semantics(
                          label: 'AutiLearn animated title',
                          image: true,
                          child: Image.asset(
                            'assets/ui/autilearn_title_korean.gif',
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                            errorBuilder: (context, error, stackTrace) =>
                                const Text('AutiLearn', textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.primaryDark, fontSize: 42, fontWeight: FontWeight.w900)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('A little space. A bright beginning.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.mutedText, fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: 230,
                    child: AutiButton(
                      label: 'PLAY',
                      icon: Icons.play_arrow_rounded,
                      height: 60,
                      style: AutiButtonStyle.yellow,
                      onPressed: () => _play(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Welcome screen (creates the ChildProfile) ----------------
class WelcomeScreen extends StatefulWidget {
  final ProgressRepository progress;
  const WelcomeScreen({super.key, required this.progress});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  static const avatars = ['🦊', '🐼', '🐸', '🐳', '🦄', '🐯', '🐢', '🐬'];
  String _avatar = avatars[0];

  Future<void> _start() async {
    final name = _name.text.trim().isEmpty ? 'Friend' : _name.text.trim();
    await widget.progress.saveProfile(name: name, avatar: _avatar);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(progress: widget.progress)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    "Hello! Let's learn together.",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tell us who is playing today.',
                    style: TextStyle(fontSize: 18, color: Color(0xFF5A6F76)),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _name,
                    maxLength: 20,
                    style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pick a friend',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final a in avatars)
                        InkWell(
                          onTap: () => setState(() => _avatar = a),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 70,
                            height: 70,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _avatar == a
                                  ? const Color(0xFFD6E6F5)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: _avatar == a
                                    ? const Color(0xFF34729F)
                                    : const Color(0xFFD5E0DC),
                                width: 3,
                              ),
                            ),
                            child: Text(
                              a,
                              style: const TextStyle(fontSize: 34),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  AutiButton(
                    label: 'Start learning',
                    icon: Icons.play_arrow_rounded,
                    showLabel: true,
                    height: 58,
                    onPressed: _start,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Korean-minimal, autism-friendly home dashboard ----------------
class HomeScreen extends StatefulWidget {
  final ProgressRepository progress;
  const HomeScreen({super.key, required this.progress});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavigation = 0;

  static const _background = AppColors.background;
  static const _ink = AppColors.text;
  static const _muted = AppColors.mutedText;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BuddyController.instance.setMessage('Hello, friend.');
    });
  }

  Future<void> _open(ModuleHubKind kind) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModuleHubScreen(progress: widget.progress, kind: kind),
      ),
    );
    if (mounted) setState(() => _selectedNavigation = 1);
  }

  Future<void> _switchChild() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Start a new child?'),
        content: const Text(
          'Learning progress on this device belongs to the current child. '
          'Starting a new child clears it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Start fresh'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.progress.clearProfile();
    await widget.progress.resetProgress();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => WelcomeScreen(progress: widget.progress)),
    );
  }

  void _goToLessons() => setState(() => _selectedNavigation = 1);

  Future<void> _showLearningPreferences() async {
    var voiceEnabled = widget.progress.voiceEnabled;
    var speechRate = widget.progress.speechRate;
    BuddyVoice.instance.speechRate = speechRate;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42, height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Learning preferences',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900,
                    color: AppColors.text)),
                const SizedBox(height: 5),
                const Text('Choose what feels comfortable while learning.',
                  style: TextStyle(fontSize: 13, color: AppColors.mutedText)),
                const SizedBox(height: 16),
                AutiSettingTile(
                  title: 'Spoken instructions',
                  description: 'Bobo can read learning instructions aloud.',
                  value: voiceEnabled,
                  onChanged: (value) async {
                    setSheetState(() => voiceEnabled = value);
                    BuddyVoice.instance.enabled = value;
                    await widget.progress.setVoiceEnabled(value);
                    if (value) {
                      BuddyVoice.instance.say('Voice instructions are on.');
                    } else {
                      BuddyVoice.instance.stop();
                    }
                  },
                ),
                const SizedBox(height: 10),
                AutiSliderTile(
                  title: 'Voice speed',
                  description: 'Choose a comfortable speaking pace.',
                  value: speechRate,
                  min: 0.25,
                  max: 0.65,
                  divisions: 8,
                  valueLabel: speechRate < 0.38
                      ? 'Slow'
                      : speechRate > 0.54 ? 'A little faster' : 'Gentle',
                  onChanged: (value) async {
                    setSheetState(() => speechRate = value);
                    BuddyVoice.instance.speechRate = value;
                    await widget.progress.setSpeechRate(value);
                  },
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(children: [
                    Icon(Icons.pets_rounded,
                        color: BuddyController.instance.kind.accent, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Learning buddy',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text)),
                          Text(
                            '${BuddyController.instance.kind.displayName} · '
                            '${BuddyController.instance.kind.role}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.mutedText),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await openBuddySelection(context);
                        setSheetState(() {});
                      },
                      child: const Text('Change'),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AutiAudioButton(
                      label: 'Preview the voice',
                      compact: true,
                      onPressed: () => BuddyVoice.instance.say(
                        'Hello! Let us learn together, one step at a time.',
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text('Preview the voice',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mutedText)),
                  ],
                ),
                const SizedBox(height: 14),
                AutiButton(
                  label: 'Done',
                  icon: Icons.check_rounded,
                  showLabel: true,
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showProfile() async {
    final profile = widget.progress.profile;
    final name = profile?.name ?? 'Friend';
    final avatar = profile?.avatar ?? '🐼';
    final stars = widget.progress.totalStars;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7E2ED),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.softBlue,
                  shape: BoxShape.circle,
                ),
                child: Text(avatar, style: const TextStyle(fontSize: 42)),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '$stars stars collected',
                style: const TextStyle(color: _muted, fontSize: 14),
              ),
              const SizedBox(height: 22),
              AutiButton(
                label: 'Close profile',
                icon: Icons.close_rounded,
                showLabel: true,
                style: AutiButtonStyle.outline,
                onPressed: () => Navigator.pop(sheetContext),
              ),
              const SizedBox(height: 10),
              AutiButton(
                label: 'Learning preferences',
                icon: Icons.tune_rounded,
                showLabel: true,
                style: AutiButtonStyle.secondary,
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _showLearningPreferences();
                },
              ),
              const SizedBox(height: 10),
              AutiButton(
                label: 'Start a new child',
                icon: Icons.switch_account_rounded,
                showLabel: true,
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _switchChild();
                },
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() => _selectedNavigation = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedNavigation,
          children: [
            _BrandHome(onStart: () => setState(() => _selectedNavigation = 1)),
            _LearnView(
              progress: widget.progress,
              onOpen: _open,
              onProfile: _showProfile,
              onExplore: _goToLessons,
            ),
            _ProfileView(
              progress: widget.progress,
              onPreferences: _showLearningPreferences,
              onChangeChild: _switchChild,
            ),
          ],
        ),
      ),
      bottomNavigationBar: AutiBottomNavigationBar(
        selectedIndex: _selectedNavigation,
        onSelected: (index) => setState(() => _selectedNavigation = index),
      ),
    );
  }
}

// ---------------------------------------------------------------- home tab

/// The first thing a child sees. A calm, animated AutiLearn title instead of
/// a second dashboard: the lesson list now lives only on the Learn tab.
class _BrandHome extends StatefulWidget {
  final VoidCallback onStart;
  const _BrandHome({required this.onStart});

  @override
  State<_BrandHome> createState() => _BrandHomeState();
}

class _BrandHomeState extends State<_BrandHome> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();

  static const _title = 'AutiLearn';
  static const _palette = [
    AppColors.primaryDark,
    Color(0xFFE07A3F),
    Color(0xFF2F8F6B),
    Color(0xFF8B5CF6),
    Color(0xFF3D8BFD),
    Color(0xFFE07A3F),
    Color(0xFF2F8F6B),
    Color(0xFF8B5CF6),
    AppColors.primaryDark,
  ];

  @override
  void dispose() {
    _intro.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isTablet = constraints.maxWidth >= 700;
      final titleSize = isTablet ? 66.0 : 47.0;
      return Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFFDF7EC),
                    AppColors.background,
                    const Color(0xFFEFF3FF),
                  ],
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _float,
            builder: (context, _) => Stack(
              children: [
                _FloatDot(
                    left: 26,
                    top: 110,
                    size: 30,
                    color: AppColors.softBlue,
                    phase: .0,
                    t: _float.value),
                _FloatDot(
                    right: 30,
                    top: 170,
                    size: 20,
                    color: AppColors.sunshine,
                    phase: .3,
                    t: _float.value),
                _FloatDot(
                    left: 40,
                    bottom: 170,
                    size: 36,
                    color: const Color(0xFFEADFFF),
                    phase: .55,
                    t: _float.value),
                _FloatDot(
                    right: 46,
                    bottom: 110,
                    size: 22,
                    color: const Color(0xFFD8F7E3),
                    phase: .8,
                    t: _float.value),
              ],
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([_intro, _float]),
                    builder: (context, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < _title.length; i++)
                          _titleLetter(i, titleSize),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Learn at your own pace.',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const BuddyAvatar(size: 118),
                  const SizedBox(height: 6),
                  const Text(
                    "Let's learn together.",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    button: true,
                    label: 'Start learning',
                    child: Material(
                      color: AppColors.primaryDark,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: widget.onStart,
                        child: SizedBox(
                          width: 88,
                          height: 88,
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: .45),
                                  width: 2),
                            ),
                            child: const Icon(Icons.play_arrow_rounded,
                                color: Colors.white, size: 48),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Tap to begin',
                    style: TextStyle(fontSize: 12, color: AppColors.mutedText),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _titleLetter(int i, double size) {
    final start = 0.08 + i * 0.07;
    final t = ((_intro.value - start) / 0.45).clamp(0.0, 1.0);
    final eased = Curves.easeOutBack.transform(t);
    final bob = math.sin(_float.value * 2 * math.pi + i * 0.45) * 2.4;
    return Transform.translate(
      offset: Offset(0, (1 - eased) * 22 + bob),
      child: Transform.scale(
        scale: 0.85 + 0.15 * eased,
        child: Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Text(
            _title[i],
            style: TextStyle(
              fontSize: size,
              height: 1,
              letterSpacing: -1,
              fontWeight: FontWeight.w900,
              color: _palette[i % _palette.length],
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatDot extends StatelessWidget {
  final double? left, right, top, bottom;
  final double size;
  final Color color;
  final double phase;
  final double t;

  const _FloatDot({
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.size,
    required this.color,
    required this.phase,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Transform.translate(
        offset: Offset(0, math.sin((t + phase) * 2 * math.pi) * 7),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .55),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- learn tab

class _LearnView extends StatelessWidget {
  final ProgressRepository progress;
  final ValueChanged<ModuleHubKind> onOpen;
  final VoidCallback onProfile;
  final VoidCallback onExplore;

  const _LearnView({
    required this.progress,
    required this.onOpen,
    required this.onProfile,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    final profile = progress.profile;
    final avatar = profile?.avatar ?? '🐼';
    final firstName = profile?.firstName ?? 'Friend';
    final alphabetStars = progress.starsFor(LearningModule.alphabet);
    final numberStars = progress.starsFor(LearningModule.numbers);
    final shapesStars = progress.starsFor(LearningModule.shapesColours);
    final animalsStars = progress.starsFor(LearningModule.animals);

    return LayoutBuilder(builder: (context, constraints) {
      final isTablet = constraints.maxWidth >= 700;
      final horizontalPadding = isTablet ? 32.0 : 20.0;
      final contentWidth = isTablet ? 720.0 : 620.0;
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: contentWidth),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isTablet ? 26 : 18,
              horizontalPadding,
              28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DashboardHeader(
                  name: firstName,
                  avatar: avatar,
                  onProfileTap: onProfile,
                ),
                const SizedBox(height: 22),
                _WelcomeLearningBanner(onExplore: onExplore),
                const SizedBox(height: 18),
                _ProgressSummaryCard(stars: progress.totalStars),
                const SizedBox(height: 28),
                const _SectionHeading(
                  title: 'Choose a lesson',
                  subtitle: 'Pick one topic to start learning.',
                ),
                const SizedBox(height: 14),
                _HorizontalLearningCard(
                  title: 'Alphabet',
                  subtitle: 'Learn letters A to Z.',
                  buttonLabel: 'Start Alphabet',
                  imageAsset: 'assets/learning_elements/29.png',
                  background: AppColors.alphabetSurface,
                  accent: AppColors.alphabetAccent,
                  progressLabel:
                      alphabetStars > 0 ? '$alphabetStars stars' : null,
                  onTap: () => onOpen(ModuleHubKind.alphabet),
                ),
                const SizedBox(height: 12),
                _HorizontalLearningCard(
                  title: 'Numbers',
                  subtitle: 'Learn numbers and counting.',
                  buttonLabel: 'Start Numbers',
                  imageAsset: 'assets/learning_elements/33.png',
                  background: AppColors.numbersSurface,
                  accent: AppColors.numbersAccent,
                  progressLabel: numberStars > 0 ? '$numberStars stars' : null,
                  onTap: () => onOpen(ModuleHubKind.numbers),
                ),
                const SizedBox(height: 12),
                _HorizontalLearningCard(
                  title: 'Shapes & Colours',
                  subtitle: 'Explore simple shapes and colours.',
                  buttonLabel: 'Start Exploring',
                  imageAsset: 'assets/learning_elements/74.png',
                  background: AppColors.shapesSurface,
                  accent: AppColors.shapesAccent,
                  progressLabel: shapesStars > 0 ? '$shapesStars stars' : null,
                  onTap: () => onOpen(ModuleHubKind.shapes),
                ),
                const SizedBox(height: 12),
                _HorizontalLearningCard(
                  title: 'Animals',
                  subtitle: 'Meet animals and hear their sounds.',
                  buttonLabel: 'Explore Animals',
                  imageAsset: 'assets/learning_elements/62.png',
                  background: AppColors.animalsSurface,
                  accent: AppColors.animalsAccent,
                  progressLabel: animalsStars > 0 ? '$animalsStars stars' : null,
                  onTap: () => onOpen(ModuleHubKind.animals),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'You can learn at your own pace.',
                    style: TextStyle(color: Color(0xFF8A8492), fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// ------------------------------------------------------------- profile tab

class _ProfileView extends StatelessWidget {
  final ProgressRepository progress;
  final VoidCallback onPreferences;
  final VoidCallback onChangeChild;

  const _ProfileView({
    required this.progress,
    required this.onPreferences,
    required this.onChangeChild,
  });

  @override
  Widget build(BuildContext context) {
    final profile = progress.profile;
    final name = profile?.name ?? 'Friend';
    final avatar = profile?.avatar ?? '🐼';
    final tracedLetters = progress.tracedLetters().length;
    final tracedNumbers = progress.tracedNumbers().length;
    final tracedShapes = progress.tracedShapes().length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.softBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Text(avatar, style: const TextStyle(fontSize: 40)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.text)),
                        const SizedBox(height: 3),
                        Text(
                          '${progress.totalStars} stars collected',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.mutedText),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.stars_rounded,
                      color: Color(0xFFE2B84D), size: 30),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Learning progress',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text)),
            const SizedBox(height: 4),
            const Text('Saved on this device for this child.',
                style: TextStyle(fontSize: 12.5, color: AppColors.mutedText)),
            const SizedBox(height: 12),
            _ModuleProgress(
              icon: Icons.abc_rounded,
              title: 'Alphabet',
              surface: AppColors.alphabetSurface,
              accent: AppColors.alphabetAccent,
              learned:
                  '${progress.seenCount(LearningModule.alphabet)} / 26 letters',
              extra: '$tracedLetters traced',
              stars: progress.starsFor(LearningModule.alphabet),
            ),
            const SizedBox(height: 10),
            _ModuleProgress(
              icon: Icons.pin_rounded,
              title: 'Numbers',
              surface: AppColors.numbersSurface,
              accent: AppColors.numbersAccent,
              learned:
                  '${progress.seenCount(LearningModule.numbers)} / 11 numbers',
              extra: '$tracedNumbers written',
              stars: progress.starsFor(LearningModule.numbers),
            ),
            const SizedBox(height: 10),
            _ModuleProgress(
              icon: Icons.category_rounded,
              title: 'Shapes & Colours',
              surface: AppColors.shapesSurface,
              accent: AppColors.shapesAccent,
              learned:
                  '${progress.seenCount(LearningModule.shapesColours)} / 6 shapes',
              extra: '$tracedShapes traced',
              stars: progress.starsFor(LearningModule.shapesColours),
            ),
            const SizedBox(height: 10),
            _ModuleProgress(
              icon: Icons.pets_rounded,
              title: 'Animals',
              surface: AppColors.animalsSurface,
              accent: AppColors.animalsAccent,
              learned:
                  '${progress.seenCount(LearningModule.animals)} / 7 animals',
              extra: 'Picture quiz',
              stars: progress.starsFor(LearningModule.animals),
            ),
            const SizedBox(height: 22),
            AutiButton(
              label: 'Learning preferences',
              icon: Icons.tune_rounded,
              showLabel: true,
              style: AutiButtonStyle.secondary,
              onPressed: onPreferences,
            ),
            const SizedBox(height: 10),
            AutiButton(
              label: 'Start a new child',
              icon: Icons.switch_account_rounded,
              showLabel: true,
              style: AutiButtonStyle.secondary,
              onPressed: onChangeChild,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleProgress extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color surface;
  final Color accent;
  final String learned;
  final String extra;
  final int stars;

  const _ModuleProgress({
    required this.icon,
    required this.title,
    required this.surface,
    required this.accent,
    required this.learned,
    required this.extra,
    required this.stars,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: .18)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .75),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.text)),
                const SizedBox(height: 2),
                Text('$learned · $extra',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.mutedText)),
              ],
            ),
          ),
          Text(
            '${List.filled(stars, '★').join()}${List.filled(3 - stars, '☆').join()}',
            style: const TextStyle(fontSize: 16, color: Color(0xFFE2B84D)),
          ),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final String name;
  final String avatar;
  final VoidCallback onProfileTap;

  const _DashboardHeader({
    required this.name,
    required this.avatar,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.softBlue,
            shape: BoxShape.circle,
          ),
          child: Text(avatar, style: const TextStyle(fontSize: 29)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'WELCOME BACK',
                style: TextStyle(
                  color: Color(0xFF898292),
                  fontSize: 10,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Hello, $name!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Ready to learn today?',
                style: TextStyle(color: AppColors.mutedText, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        AutiIconButton(
          icon: Icons.person_outline_rounded,
          label: 'Open child profile',
          onPressed: onProfileTap,
        ),
      ],
    );
  }
}

class _WelcomeLearningBanner extends StatelessWidget {
  final VoidCallback onExplore;

  const _WelcomeLearningBanner({required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final buddySize = constraints.maxWidth < 360 ? 82.0 : 104.0;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 17, 12, 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.softBlue, AppColors.background],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'LET’S LEARN TOGETHER',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 9,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'A little learning,\none step at a time.',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 19,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Choose an activity and learn at your own pace.',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 13),
                    AutiButton(
                      label: 'Explore lessons',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: onExplore,
                      expanded: false,
                      height: 44,
                      style: AutiButtonStyle.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 3),
              GestureDetector(
                onTap: () => BuddyVoice.instance.say(
                  'Hello! Let us learn together!',
                ),
                child: BuddyAvatar(size: buddySize),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  final int stars;

  const _ProgressSummaryCard({required this.stars});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.shapesSurface,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.star_rounded,
              color: AppColors.shapesAccent,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your learning stars',
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  stars == 0
                      ? 'Complete a lesson to earn stars.'
                      : 'You have collected $stars stars.',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$stars',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeading({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
        ),
      ],
    );
  }
}

class _HorizontalLearningCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final String imageAsset;
  final Color background;
  final Color accent;
  final String? progressLabel;
  final VoidCallback onTap;

  const _HorizontalLearningCard({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.imageAsset,
    required this.background,
    required this.accent,
    required this.onTap,
    this.progressLabel,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 380;
        final cardHeight = compact ? 158.0 : 168.0;
        return Semantics(
          button: true,
          label: '$title. $subtitle $buttonLabel.',
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(25),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(25),
              child: Ink(
                width: double.infinity,
                height: cardHeight,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Color.lerp(accent, Colors.white, .60)!,
                    width: 1.25,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: .12),
                      blurRadius: 13,
                      offset: const Offset(0, 5),
                    ),
                    const BoxShadow(
                      color: Color(0x0A29344D),
                      blurRadius: 3,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 15 : 18, 13, compact ? 12 : 16, 13),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.text,
                                      fontSize: compact ? 16 : 18,
                                      height: 1.12,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -.3,
                                    ),
                                  ),
                                ),
                                if (progressLabel != null) ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: .82),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        progressLabel!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: accent,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 11,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .92),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withValues(alpha: .18),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(Icons.play_arrow_rounded,
                                color: accent, size: 28),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        flex: 5,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(3),
                              child: Image.asset(
                                imageAsset,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(Icons.auto_awesome_rounded,
                                      color: accent, size: 52),
                              ),
                            ),
                            Positioned(
                              right: 2,
                              bottom: 0,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryDark,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryDark.withValues(alpha: .22),
                                      blurRadius: 7,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.arrow_forward_rounded,
                                  color: Colors.white, size: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Module routing now goes through ModuleHubScreen for all four modules, so the
// former placeholder screen and the unused ModuleCard have been removed.

