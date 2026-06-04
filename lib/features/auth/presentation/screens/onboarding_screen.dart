import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/auth_hero_art.dart';
import '../widgets/auth_shell.dart';
import '../widgets/servio_logo.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  var _currentPage = 0;

  static const _pages = [
    _OnboardingData(
      title: 'Teknik servis artık daha kolay',
      description:
          'Ev, araç, elektronik ve endüstriyel servis ihtiyaçlarınız için doğru hizmet verene hızlıca ulaşın.',
      icon: Icons.grid_view_rounded,
      label: 'Kategorini seç, talebini oluştur',
      color: AppColors.primary,
    ),
    _OnboardingData(
      title: 'Yakındaki hizmet verenlerden teklif alın',
      description:
          'Konumunuza ve ihtiyacınıza uygun doğrulanmış hizmet verenlerden teklifleri karşılaştırın.',
      icon: Icons.map_rounded,
      label: 'Yakındaki doğrulanmış hizmet verenler',
      color: AppColors.tertiary,
    ),
    _OnboardingData(
      title: 'Acil durumlarda hızlı çağrı',
      description:
          'Yol yardım, çekici veya acil teknik müdahale için uygun hizmet verenlere anında bildirim gönderin.',
      icon: Icons.emergency_share_rounded,
      label: 'Acil servis çağrısı ve canlı konum',
      color: AppColors.secondary,
    ),
    _OnboardingData(
      title: 'Güvenli ödeme, kontrollü aktarım',
      description:
          'Ödemeniz Servio havuzunda tutulur; iş tamamlanınca hizmet verene aktarılır.',
      icon: Icons.verified_user_rounded,
      label: 'Escrow ile güvenli ödeme',
      color: AppColors.primary,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return AuthShell(
      showBackButton: false,
      child: SizedBox(
        height:
            MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).vertical -
            AppSpacing.xl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const ServioLogo(fontSize: 26),
                TextButton(
                  onPressed: () => context.go(RoutePaths.welcome),
                  child: const Text('Atla'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _OnboardingPage(data: _pages[index]);
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _PageDots(currentPage: _currentPage, pageCount: _pages.length),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (isLastPage) {
                    context.go(RoutePaths.welcome);
                    return;
                  }
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                  );
                },
                child: Text(isLastPage ? 'Başlayalım' : 'İleri'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthHeroArt(
          icon: data.icon,
          label: data.label,
          accentColor: data.color,
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(data.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(data.description, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.currentPage, required this.pageCount});

  final int currentPage;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pageCount, (index) {
        final isSelected = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: isSelected ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.secondary : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        );
      }),
    );
  }
}

class _OnboardingData {
  const _OnboardingData({
    required this.title,
    required this.description,
    required this.icon,
    required this.label,
    required this.color,
  });

  final String title;
  final String description;
  final IconData icon;
  final String label;
  final Color color;
}
