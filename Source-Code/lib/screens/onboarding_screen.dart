import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/surface_card.dart';

/// First-launch 3-step onboarding ("Learn -> Check -> Fix") plus profile setup.
/// Skippable and shown only once until completed.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  final TextEditingController _nameController = TextEditingController();
  UserType _userType = UserType.individual;
  String _region = 'India';
  AppLanguage _language = AppLanguage.en;

  static const int _totalPages = 4; // 3 intro slides + 1 profile setup

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_pageIndex < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() async {
    await widget.controller.completeOnboarding(
      name: _nameController.text,
      userType: _userType,
      region: _region,
      language: _language,
    );
  }

  Future<void> _skip() async {
    await widget.controller.completeOnboarding(
      name: '',
      userType: UserType.individual,
      region: 'India',
      language: AppLanguage.en,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: <Widget>[
                // Top bar with logo and Skip
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: <Widget>[
                      const AppLogo(size: 32),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Legal Awareness',
                        style: textTheme.titleMedium,
                      ),
                      const Spacer(),
                      if (_pageIndex < _totalPages - 1)
                        TextButton(
                          onPressed: _skip,
                          child: const Text('Skip'),
                        ),
                    ],
                  ),
                ),

                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (int i) => setState(() => _pageIndex = i),
                    children: <Widget>[
                      _IntroSlide(
                        stepLabel: 'STEP 1 OF 3',
                        title: 'Learn',
                        headline: 'Simple answers when data goes wrong',
                        body:
                            'Understand breaches, your rights, and common scams '
                            'in plain language—no legal jargon required.',
                        icon: Icons.menu_book_rounded,
                        accentColor: scheme.primary,
                      ),
                      _IntroSlide(
                        stepLabel: 'STEP 2 OF 3',
                        title: 'Check',
                        headline: 'See how prepared you really are',
                        body:
                            'Take a quick 3-minute readiness check across 7 key '
                            'areas to spot weak spots before trouble happens.',
                        icon: Icons.verified_user_rounded,
                        accentColor: scheme.secondary,
                      ),
                      const _IntroSlide(
                        stepLabel: 'STEP 3 OF 3',
                        title: 'Fix',
                        headline: 'Track one case from worried to resolved',
                        body:
                            'Not sure what was leaked? Tell us what happened and '
                            'get a clear step-by-step action plan saved offline.',
                        icon: Icons.task_alt_rounded,
                        accentColor: AppTheme.softGreen,
                      ),
                      _buildProfileSetup(context),
                    ],
                  ),
                ),

                // Dots + bottom action button
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(
                          _totalPages,
                          (int i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _pageIndex == i ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _pageIndex == i
                                  ? scheme.secondary
                                  : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: _pageIndex < _totalPages - 1
                              ? _nextPage
                              : _finish,
                          child: Text(
                            _pageIndex < _totalPages - 1
                                ? (_pageIndex == 2 ? 'Set Up Profile' : 'Next')
                                : 'Start Using Legal Awareness',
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
      ),
    );
  }

  Widget _buildProfileSetup(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'PERSONALIZE (OPTIONAL)',
            style: textTheme.labelSmall?.copyWith(
              color: scheme.secondary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tell us a bit about you',
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Everything stays 100% on your device. No account or login needed.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Your name (optional)',
              hintText: 'e.g., Priya, Arjun, or My Shop',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('I am using this as a...', style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: UserType.values.map((UserType t) {
              final bool selected = _userType == t;
              return ChoiceChip(
                label: Text(t.label),
                selected: selected,
                onSelected: (_) => setState(() => _userType = t),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Text(
            _userType.description,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<String>(
            initialValue: _region,
            decoration: const InputDecoration(
              labelText: 'Region',
              prefixIcon: Icon(Icons.public_rounded),
            ),
            items: UserProfile.regionOptions
                .map(
                  (String r) => DropdownMenuItem<String>(
                    value: r,
                    child: Text(r),
                  ),
                )
                .toList(),
            onChanged: (String? v) {
              if (v != null) setState(() => _region = v);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<AppLanguage>(
            initialValue: _language,
            decoration: const InputDecoration(
              labelText: 'Language',
              prefixIcon: Icon(Icons.translate_rounded),
            ),
            items: AppLanguage.values
                .map(
                  (AppLanguage l) => DropdownMenuItem<AppLanguage>(
                    value: l,
                    enabled: l.isAvailable,
                    child: Text(l.label),
                  ),
                )
                .toList(),
            onChanged: (AppLanguage? v) {
              if (v != null && v.isAvailable) {
                setState(() => _language = v);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _IntroSlide extends StatelessWidget {
  const _IntroSlide({
    required this.stepLabel,
    required this.title,
    required this.headline,
    required this.body,
    required this.icon,
    required this.accentColor,
  });

  final String stepLabel;
  final String title;
  final String headline;
  final String body;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SurfaceCard(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Icon(
              icon,
              size: 72,
              color: accentColor,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            stepLabel,
            style: textTheme.labelSmall?.copyWith(
              color: accentColor,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 32,
              color: accentColor,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            body,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
