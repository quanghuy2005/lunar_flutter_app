import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _fadeController;
  late AnimationController _scaleController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context, 'language') == 'Language' ? 'en' : 'vi';

    final slides = [
      _SlideData(
        gradient: [const Color(0xFF1A237E), const Color(0xFF0A1628)],
        title: lang == 'vi'
            ? 'Lịch Âm - Dương thông minh'
            : 'Smart Lunar-Solar Calendar',
        subtitle: lang == 'vi'
            ? 'Tra cứu ngày tốt, xấu, Hoàng Đạo, Hắc Đạo\nTất cả trong một ứng dụng'
            : 'Look up auspicious & inauspicious days\nAll in one app',
        emoji: '🌙',
      ),
      _SlideData(
        gradient: [const Color(0xFF1B3A5C), const Color(0xFF0A1628)],
        title: lang == 'vi' ? 'Quản lý sự kiện kép' : 'Dual Calendar Events',
        subtitle: lang == 'vi'
            ? 'Tạo sự kiện theo Dương lịch hoặc Âm lịch\nTự động chuyển đổi giữa hai hệ'
            : 'Create events by Solar or Lunar date\nAutomatic conversion between both systems',
        emoji: '📅',
      ),
      _SlideData(
        gradient: [const Color(0xFF2C1654), const Color(0xFF0A1628)],
        title: lang == 'vi'
            ? 'Không bỏ lỡ ngày quan trọng'
            : 'Never Miss Important Dates',
        subtitle: lang == 'vi'
            ? '39 ngày lễ Việt Nam + thông báo tự động\nNhắc nhở thông minh cho mọi sự kiện'
            : '39 Vietnamese holidays + auto notifications\nSmart reminders for all your events',
        emoji: '🔔',
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1628), Color(0xFF152447)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _currentPage < slides.length - 1
                      ? TextButton(
                          onPressed: _goToLogin,
                          child: Text(
                            lang == 'vi' ? 'Bỏ qua' : 'Skip',
                            style: TextStyle(
                              color: AppColors.textMuted.withValues(alpha: 0.7),
                              fontSize: 15,
                            ),
                          ),
                        )
                      : const SizedBox(height: 48),
                ),
              ),
              // Page content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                    _fadeController.reset();
                    _fadeController.forward();
                    _scaleController.reset();
                    _scaleController.forward();
                  },
                  itemBuilder: (context, index) {
                    return _buildSlide(slides[index]);
                  },
                ),
              ),
              // Dots + Button
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
                child: Column(
                  children: [
                    // Page dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(slides.length, (i) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == i ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: _currentPage == i
                                ? AppColors.gold
                                : AppColors.textMuted.withValues(alpha: 0.3),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 32),
                    // Action button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _currentPage == slides.length - 1
                            ? _goToLogin
                            : _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.navyDark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 8,
                          shadowColor: AppColors.gold.withValues(alpha: 0.4),
                        ),
                        child: Text(
                          _currentPage == slides.length - 1
                              ? (lang == 'vi' ? 'Bắt đầu ngay' : 'Get Started')
                              : (lang == 'vi' ? 'Tiếp tục' : 'Continue'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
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

  Widget _buildSlide(_SlideData slide) {
    return FadeTransition(
      opacity: _fadeController,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon container
            ScaleTransition(
              scale: Tween<double>(begin: 0.5, end: 1.0).animate(
                CurvedAnimation(
                  parent: _scaleController,
                  curve: Curves.elasticOut,
                ),
              ),
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.gold.withValues(alpha: 0.2),
                      AppColors.gold.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: 0.15),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    slide.emoji,
                    style: const TextStyle(fontSize: 64),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
            // Title
            Text(
              slide.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.2,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            // Subtitle
            Text(
              slide.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textMuted.withValues(alpha: 0.8),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  void _goToLogin() {
    widget.onComplete();
  }
}

class _SlideData {
  final List<Color> gradient;
  final String title;
  final String subtitle;
  final String emoji;

  const _SlideData({
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.emoji,
  });
}
