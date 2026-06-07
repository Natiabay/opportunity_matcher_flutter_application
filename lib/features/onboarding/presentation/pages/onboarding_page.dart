import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _slides = const [
    _OnboardingSlide(
      icon: Icons.explore,
      iconColor: AppColors.secondary,
      title: 'Discover Your Dream Opportunity',
      description:
          'AI matches scholarships, fellowships, and internships to YOUR profile — automatically.',
      features: [],
    ),
    _OnboardingSlide(
      icon: Icons.auto_awesome,
      iconColor: AppColors.accent,
      title: 'Upload Your CV, We Do the Rest',
      description:
          'Our AI reads your resume and academic profile to find opportunities you actually qualify for.',
      features: [
        'Smart profile analysis',
        'Auto deadline tracking',
        'Real-time notifications',
      ],
    ),
    _OnboardingSlide(
      icon: Icons.notifications_active,
      iconColor: AppColors.secondary,
      title: 'Never Miss a Deadline',
      description:
          'Get reminders like clockwork — deadlines, new matches, and application tips delivered daily.',
      features: [
        'New Opportunities',
        'Deadline Reminders',
        'Weekly Digest',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      context.go('/auth/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.go('/auth/login'),
                child: Text(
                  'Skip',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _slides.length,
                itemBuilder: (_, index) => _SlideContent(slide: _slides[index]),
              ),
            ),
            _DotIndicator(count: _slides.length, current: _currentPage),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SPButton(
                label: _currentPage == _slides.length - 1
                    ? 'Start Finding Opportunities →'
                    : 'Continue',
                onPressed: _next,
              ),
            ),
            const SizedBox(height: 12),
            if (_currentPage == 0)
              TextButton(
                onPressed: () => context.go('/auth/login'),
                child: Text(
                  'Already have an account? Sign In',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.teal,
                  ),
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.features,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final List<String> features;
}

class _SlideContent extends StatelessWidget {
  const _SlideContent({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: slide.iconColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(slide.icon, size: 56, color: slide.iconColor),
          ),
          const SizedBox(height: 40),
          Text(
            slide.title,
            style: AppTextStyles.displayMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            slide.description,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (slide.features.isNotEmpty) ...[
            const SizedBox(height: 32),
            ...slide.features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.teal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(f, style: AppTextStyles.bodyLarge),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  const _DotIndicator({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.accent : AppColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
