import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _slideContentController;
  late Animation<double> _contentOpacity;
  late Animation<Offset> _contentSlide;
  late Animation<double> _illustrationScale;

  static const _slides = [
    _OnboardingSlideData(
      illustration: 'assets/images/onboarding_1.png',
      fallbackIcon: Icons.shopping_bag_outlined,
      title: 'هر کاری داری\nهمیار انجامش می‌ده',
      subtitle: 'از خرید روزانه تا کارهای اداری — یک اپ برای همه نیازهات.',
      bgColor: Color(0xFFD4EDE0),
    ),
    _OnboardingSlideData(
      illustration: 'assets/images/onboarding_2.png',
      fallbackIcon: Icons.people_outline,
      title: 'همیاران تأیید شده\nنزدیک تو',
      subtitle: 'از بین صدها همیار معتبر، بهترین و نزدیک‌ترین را انتخاب کن.',
      bgColor: Color(0xFFCCE8DA),
    ),
    _OnboardingSlideData(
      illustration: 'assets/images/onboarding_3.png',
      fallbackIcon: Icons.verified_user_outlined,
      title: 'پرداخت امن\nو ضمانت کیفیت',
      subtitle: 'تا وقتی از کار راضی نشی، پول آزاد نمی‌شه. ساده، مطمئن.',
      bgColor: Color(0xFFBFE0D0),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initContentAnimation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _slideContentController.forward();
    });
  }

  void _initContentAnimation() {
    _slideContentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _contentOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slideContentController, curve: Curves.easeOut),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideContentController, curve: Curves.easeOut),
    );
    _illustrationScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
          parent: _slideContentController, curve: Curves.easeOutBack),
    );
  }

  void _onPageChanged(int page) {
    _slideContentController.reset();
    setState(() => _currentPage = page);
    _slideContentController.forward();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _goToApp();
    }
  }

  Future<void> _goToApp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_seen', true);
    } catch (_) {}
    if (mounted) context.go('/landing');
  }

  @override
  void dispose() {
    _pageController.dispose();
    _slideContentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _slides.length - 1;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!isLast)
                    GestureDetector(
                      onTap: () => _goToApp(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'رد کردن',
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 80),
                  _PageDots(count: _slides.length, current: _currentPage),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  return _SlideView(
                    data: _slides[index],
                    contentOpacity: _contentOpacity,
                    contentSlide: _contentSlide,
                    illustrationScale: _illustrationScale,
                  );
                },
              ),
            ),
            _BottomActions(
              isLast: isLast,
              currentPage: _currentPage,
              totalPages: _slides.length,
              onNext: _nextPage,
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlideData {
  final String illustration;
  final IconData fallbackIcon;
  final String title;
  final String subtitle;
  final Color bgColor;

  const _OnboardingSlideData({
    required this.illustration,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
    required this.bgColor,
  });
}

class _SlideView extends StatelessWidget {
  final _OnboardingSlideData data;
  final Animation<double> contentOpacity;
  final Animation<Offset> contentSlide;
  final Animation<double> illustrationScale;

  const _SlideView({
    required this.data,
    required this.contentOpacity,
    required this.contentSlide,
    required this.illustrationScale,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: contentOpacity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: illustrationScale,
              child: Container(
                width: double.infinity,
                height: 280,
                decoration: BoxDecoration(
                  color: data.bgColor,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Image.asset(
                        data.illustration,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          data.fallbackIcon,
                          size: 100,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 44),
            SlideTransition(
              position: contentSlide,
              child: FadeTransition(
                opacity: contentOpacity,
                child: Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                    height: 1.45,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SlideTransition(
              position: contentSlide,
              child: FadeTransition(
                opacity: contentOpacity,
                child: Text(
                  data.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textHint,
                    height: 1.7,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  final int count;
  final int current;
  const _PageDots({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.borderDark,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _BottomActions extends StatelessWidget {
  final bool isLast;
  final int currentPage;
  final int totalPages;
  final VoidCallback onNext;

  const _BottomActions({
    required this.isLast,
    required this.currentPage,
    required this.totalPages,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: isLast
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: 20, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'شروع کن',
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'بعدی',
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_back,
                            size: 20, color: Colors.white),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${currentPage + 1} از $totalPages',
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 12,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}
