import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../provider/onboarding_provider.dart';

class OnboardingView extends ConsumerStatefulWidget {
  const OnboardingView({super.key});

  @override
  ConsumerState<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends ConsumerState<OnboardingView> {
  final PageController _pageController = PageController();

  static const _pages = [
    _OnboardingPage(
      background: AppAssets.onboarding2,
      illustration: AppAssets.onboarding1,
      title: 'Welcome to Workmate!',
      description:
          'Make Smart Decisions! Set clear timelines for projects and celebrate your achievements!',
    ),
    _OnboardingPage(
      background: AppAssets.onboarding5,
      illustration: AppAssets.onboarding3,
      title: 'Track your progress',
      description:
          'See your working hours and achievements clearly, all in one place.',
    ),
    _OnboardingPage(
      background: AppAssets.onboarding4,
      illustration: AppAssets.onboarding2,
      title: 'Stay on top of your work',
      description:
          'Keep meetings, tasks, and milestones organized throughout your day.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openLogin() async {
    try {
      await markOnboardingCompleted();
      ref.invalidate(onboardingCompletedProvider);
      if (mounted) context.go('/login');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save onboarding progress: $error')),
      );
    }
  }

  void _nextPage(int pageIndex) {
    if (pageIndex == _pages.length - 1) {
      _openLogin();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pageIndex = ref.watch(onboardingPageProvider);
    final isLastPage = pageIndex == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.onboardGradient),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 5,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: (index) {
                        ref.read(onboardingPageProvider.notifier).state = index;
                      },
                      itemBuilder: (context, index) {
                        final page = _pages[index];
                        final width = constraints.maxWidth;
                        final height = constraints.maxHeight;

                        return Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            Positioned(
                              top: height * 0.02,
                              left: width * 0.04,
                              width: width * 0.84,
                              height: height * 0.7,
                              child: Image.asset(
                                page.background,
                                fit: BoxFit.contain,
                              ),
                            ),
                            Positioned(
                              top: height * 0.28,
                              left: width * 0.18,
                              width: width * 0.8,
                              height: height * 0.7,
                              child: Image.asset(
                                page.illustration,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              Expanded(
                flex: 5,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _pages[pageIndex].title,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h2,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _pages[pageIndex].description,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyText1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _pages.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: index == pageIndex ? 22 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: index == pageIndex
                                  ? AppColors.primary
                                  : AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      CustomButton(
                        text: isLastPage ? 'Sign in' : 'Next',
                        onPressed: () => _nextPage(pageIndex),
                      ),
                      if (!isLastPage) ...[
                        const SizedBox(height: 10),
                        CustomButton(
                          text: 'Skip',
                          onPressed: _openLogin,
                          isOutlined: true,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.background,
    required this.illustration,
    required this.title,
    required this.description,
  });

  final String background;
  final String illustration;
  final String title;
  final String description;
}
