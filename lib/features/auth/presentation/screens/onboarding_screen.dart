import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/auth_hero_art.dart';
import '../widgets/auth_shell.dart';
import '../widgets/servio_logo.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  var _currentPage = 0;

  static const _pages = [
    _OnboardingData(
      title: 'Hizmet almak artık',
      titleAccent: ' daha kolay',
      description:
          'Ev, araç, elektronik ve endüstriyel servis ihtiyaçlarınız için doğru hizmet verene hızlıca ulaşın.',
      icon: Icons.grid_view_rounded,
      label: 'Kategorini seç, talebini oluştur',
      color: AppColors.primary,
    ),
    _OnboardingData(
      title: 'Yakındaki hizmet verenlerden',
      titleAccent: ' teklif alın',
      description:
          'Konumunuza ve ihtiyacınıza uygun doğrulanmış hizmet verenlerden teklifleri karşılaştırın.',
      icon: Icons.map_rounded,
      label: 'Yakındaki doğrulanmış hizmet verenler',
      color: AppColors.tertiary,
    ),
    _OnboardingData(
      title: 'Acil durumlarda',
      titleAccent: ' hızlı çağrı',
      description:
          'Yol yardım, çekici veya acil teknik müdahale için uygun hizmet verenlere anında bildirim gönderin.',
      icon: Icons.emergency_share_rounded,
      label: 'Acil servis çağrısı ve canlı konum',
      color: AppColors.secondary,
    ),
    _OnboardingData(
      title: 'Güvenli ödeme,',
      titleAccent: ' kontrollü aktarım',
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

    final availableHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical -
        100; // AuthShell padding + safe margin

    return AuthShell(
      showBackButton: false,
      child: SizedBox(
        height: availableHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const ServioLogo(fontSize: 26),
                TextButton(
                  onPressed: _completeOnboarding,
                  child: const Text('Atla'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) =>
                    setState(() => _currentPage = index),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _OnboardingPage(
                    data: _pages[index],
                    index: index,
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _ProgressIndicator(
              currentPage: _currentPage,
              pageCount: _pages.length,
              activeColor: AppColors.secondary,
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (isLastPage) {
                    _completeOnboarding();
                    return;
                  }
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLastPage ? 'Başlayalım' : 'İleri',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!isLastPage) ...[
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _completeOnboarding() {
    ref.read(onboardingControllerProvider.notifier).complete();
    context.go(RoutePaths.welcome);
  }
}

class _ProgressIndicator extends StatelessWidget {
  const _ProgressIndicator({
    required this.currentPage,
    required this.pageCount,
    required this.activeColor,
  });

  final int currentPage;
  final int pageCount;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pageCount, (index) {
        final isActive = index == currentPage;
        final isPast = index < currentPage;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: isActive ? 24 : 8,
            height: 6,
            decoration: BoxDecoration(
              color: isActive || isPast
                  ? activeColor
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
        );
      }),
    );
  }
}

class _OnboardingPage extends StatefulWidget {
  const _OnboardingPage({required this.data, required this.index});

  final _OnboardingData data;
  final int index;

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  late final _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final _slide =
      Tween<Offset>(
        begin: const Offset(0.08, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthHeroArt(
                icon: widget.data.icon,
                label: widget.data.label,
                accentColor: widget.data.color,
              ),
              const SizedBox(height: AppSpacing.xl),
              RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(letterSpacing: -0.5),
                  children: [
                    TextSpan(text: widget.data.title),
                    TextSpan(
                      text: widget.data.titleAccent,
                      style: TextStyle(
                        color: widget.data.color == AppColors.primary
                            ? AppColors.secondary
                            : widget.data.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.data.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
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
    this.titleAccent = '',
  });

  final String title;
  final String titleAccent;
  final String description;
  final IconData icon;
  final String label;
  final Color color;
}
