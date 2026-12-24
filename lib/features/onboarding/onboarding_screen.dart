import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../ai_core/translate/chat_languages.dart';
import '../../ai_core/translate/supported_languages.dart';
import '../../core/theme/app_colors.dart';
import '../../db/providers/db_provider.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/language_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;

  // Form state
  final _nameController = TextEditingController();
  int? _age;
  String? _grade;
  String _language = 'en';
  final Set<String> _interests = {};
  String _learningStyle = 'unknown';
  bool _saving = false;
  int? _existingStudentId;

  @override
  void initState() {
    super.initState();
    // If a profile already exists (opened via Settings → Edit profile),
    // prefill the current name and edit that row in place instead of
    // creating a second profile.
    if (!kIsWeb) {
      final existing = ref.read(activeStudentProvider).valueOrNull;
      if (existing != null) {
        _existingStudentId = existing.id;
        _nameController.text = existing.name;
        _age = existing.age;
        _grade = existing.grade;
        _language = coerceChatLanguage(existing.language);
        _learningStyle = existing.learningStyle;
      } else {
        final already = ref.read(appLanguageProvider);
        if (already != 'en') _language = coerceChatLanguage(already);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  static const _pageCount = 1;

  void _next() {
    if (_page == 0 && _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(context, 'Please enter your name'))));
      return;
    }
    if (_page < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      return;
    }
    _finish();
  }

  void _back() {
    if (_page == 0) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);

    final name = _nameController.text.trim();

    // Always save to SharedPreferences (works on all platforms)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('student_name', name);

    // Navigate IMMEDIATELY — don't wait for database
    // Take the chosen language as the live one before navigating: it outranks
    // any language picked earlier as a guest, and on web (where nothing is
    // written below) it is the only place the choice survives at all.
    await persistLearningLanguage(_language);
    ref.invalidate(persistedLanguageProvider);
    ref.read(languageOverrideProvider.notifier).adoptSaved(_language);

    if (mounted) context.go('/');

    // On every native platform (not web), also save to database in background
    if (!kIsWeb) {
      try {
        final existingId = _existingStudentId;
        if (existingId != null) {
          ref.read(studentNotifierProvider.notifier).updateProfile(
            id: existingId,
            name: name,
            age: _age,
            grade: _grade,
            language: _language,
            interests: _interests.toList(),
            learningStyle: _learningStyle,
          );
        } else {
          ref.read(studentNotifierProvider.notifier).createProfile(
            name: name,
            age: _age,
            grade: _grade,
            language: _language,
            interests: _interests.toList(),
            learningStyle: _learningStyle,
          );
        }
      } catch (e) {
        debugPrint('Profile save error: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final isDark = ac.isDark;
    return AppLocale(
      languageCode: _language,
      child: Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppColors.darkTheme.bgBottom,
                    AppColors.darkTheme.surface,
                    AppColors.darkTheme.bgBottom,
                  ]
                : const [
                    Color(0xFFEDF2FC),
                    Color(0xFFF6F9FF),
                    Color(0xFFEBF1FD),
                  ],
          ),
        ),
        child: Stack(
          children: [
            if (!isDark) ...[
              Positioned(
                top: -60,
                left: -50,
                child: _AmbientOrb(
                  size: 190,
                  colors: [
                    Colors.white.withValues(alpha: 0.9),
                    AppColors.primary.withValues(alpha: 0.14),
                  ],
                ),
              ),
              Positioned(
                top: 120,
                right: -45,
                child: _AmbientOrb(
                  size: 130,
                  colors: [
                    Colors.white.withValues(alpha: 0.85),
                    AppColors.brandCyan.withValues(alpha: 0.16),
                  ],
                ),
              ),
              Positioned(
                bottom: -70,
                right: -40,
                child: _AmbientOrb(
                  size: 210,
                  colors: [
                    Colors.white.withValues(alpha: 0.88),
                    AppColors.brandViolet.withValues(alpha: 0.12),
                  ],
                ),
              ),
            ],
            SafeArea(
              child: Column(
                children: [
                  if (_pageCount > 1)
                    SizedBox(
                      height: 56,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < _pageCount; i++) ...[
                                if (i > 0) const SizedBox(width: 6),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: i == _page ? 24 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: i <= _page
                                        ? AppColors.primary
                                        : AppColors.primary.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (_page > 0)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back),
                                onPressed: _back,
                              ),
                            ),
                        ],
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (i) => setState(() => _page = i),
                      children: [
                        _NamePage(
                          controller: _nameController,
                          language: _language,
                          onLanguageChanged: (code) => setState(() => _language = code),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 32),
                    child: Container(
                      width: double.infinity,
                      height: 54,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        gradient: AppColors.primaryButtonGradient,
                        boxShadow: AppColors.glowShadow(
                          AppColors.primary,
                          isDark: isDark,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(99),
                        child: InkWell(
                          onTap: _saving ? null : _next,
                          borderRadius: BorderRadius.circular(99),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Center(
                              child: _saving
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(width: 28),
                                        Expanded(
                                          child: Text(
                                            _page < _pageCount - 1
                                                ? tr(context, 'Next')
                                                : tr(context, 'Start learning'),
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 30,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.22),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 17,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

// ── Page 1: Name ──────────────────────────────────────────────────────────────

class _NamePage extends StatelessWidget {
  const _NamePage({
    required this.controller,
    required this.language,
    required this.onLanguageChanged,
  });
  final TextEditingController controller;
  final String language;
  final ValueChanged<String> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          Container(
            width: 82,
            height: 82,
            padding: const EdgeInsets.all(14),
            decoration: ac.sculptedSurface(radius: 26),
            child: Image.asset(
              'assets/branding/ai-connect-africa-logo.png',
              fit: BoxFit.contain,
              semanticLabel: 'Logo',
            ),
          ),
          const SizedBox(height: 22),
          Text(
            tr(context, 'Welcome to AI Connect Africa'),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 6),
          Text(
            tr(context, 'Your personal offline AI tutor. Everything stays on this device — no internet ever.'),
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, height: 1.5),
          ),
          const SizedBox(height: 26),
          Text(
            tr(context, "What's your name?"),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: ac.softShadow(ac.isDark),
            ),
            child: TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: tr(context, 'Enter your name'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tr(context, 'What language do you want to learn in?'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: ac.softShadow(ac.isDark),
            ),
            child: DropdownButtonFormField<String>(
              initialValue: coercePickableLanguage(language),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.language),
              ),
              items: [
                for (final lang in pickableLanguages)
                  DropdownMenuItem(value: lang.code, child: Text(lang.name)),
              ],
              onChanged: (code) {
                if (code != null) onLanguageChanged(code);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.75),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B3570).withValues(alpha: 0.08),
              blurRadius: 28,
              offset: const Offset(6, 12),
            ),
          ],
        ),
      ),
    );
  }
}

