import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// A short, expressive intro shown only on the very first launch of the app.
///
/// Material 3 "Expressive" design: generous rounded shapes, a tonal
/// page-aware background, motion built from M3 tokens ([Easing],
/// [Durations]), a parallax-swiping PageView, an interactive page indicator
/// that stretches with a spring, and large display typography. Each page's
/// content (medallion, title, body) enters with a staggered fade + slide.
/// The whole flow is RTL-aware.
///
/// When the user finishes or skips the flow it invokes [onDone]. The caller
/// (the app shell, in `main.dart`) owns persisting the "completed" flag and
/// navigating to the home screen — keeping onboarding decoupled from the home
/// route and trivially testable.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  /// Invoked once the user completes or skips the onboarding.
  final Future<void> Function() onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

/// One page of the onboarding flow.
final class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String description;

  /// The page's accent color — drives the medallion, the dots and the
  /// tonal background tint so each page feels distinct and expressive.
  final Color accent;
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const int _pageCount = 3;

  final PageController _controller = PageController();

  late final AnimationController _entrance;
  late final Animation<double> _pop;
  late final Animation<double> _title;
  late final Animation<double> _desc;

  int _page = 0;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();

    // One controller drives the whole staggered entrance so every page gets
    // the same choreographed pop.
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();

    // Staggered timing following a "layered content" rhythm. The icon pops
    // first (with an overshoot for expressive weight), then the title, then
    // the body copy.
    _pop = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.52, curve: Curves.easeOutBack),
    );
    _title = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.26, 0.72, curve: Curves.easeOutCubic),
    );
    _desc = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.48, 0.92, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _entrance.dispose();
    super.dispose();
  }

  /// Resets the entrance animation so the next page pops in freshly.
  void _resetEntrance() {
    _entrance
      ..duration = const Duration(milliseconds: 520)
      ..reset()
      ..forward();
  }

  void _onPageChanged(int index) {
    if (index != _page) {
      setState(() => _page = index);
      _resetEntrance();
    }
  }

  void _goToPage(int index) {
    if (index == _page || index < 0 || index >= _pageCount) return;
    _controller.animateToPage(
      index,
      duration: Durations.medium2,
      curve: Easing.emphasizedDecelerate,
    );
  }

  void _goToNext() {
    if (_page >= _pageCount - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: Durations.medium2,
      curve: Easing.emphasizedDecelerate,
    );
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    await widget.onDone();
  }

  /// Builds the three expressive onboarding pages. The third page now
  /// highlights the home-screen widget (instead of offline support) since it
  /// directly shows how users get the pinned rates live on their home screen.
  List<_OnboardingPage> _buildPages(ColorScheme scheme, AppLocalizations l10n) {
    return [
      _OnboardingPage(
        icon: LucideIcons.trendingUp,
        title: l10n.onboardingLiveTitle,
        description: l10n.onboardingLiveDescription,
        accent: scheme.primary,
      ),
      _OnboardingPage(
        icon: LucideIcons.pin,
        title: l10n.onboardingPinTitle,
        description: l10n.onboardingPinDescription,
        accent: scheme.secondary,
      ),
      _OnboardingPage(
        icon: LucideIcons.layoutGrid,
        title: l10n.onboardingWidgetTitle,
        description: l10n.onboardingWidgetDescription,
        accent: scheme.tertiary,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final pages = _buildPages(colorScheme, l10n);
    final accent = pages[_page].accent;
    final bool isLast = _page == pages.length - 1;

    return Scaffold(
      body: AnimatedContainer(
        duration: Durations.long2,
        curve: Easing.emphasizedDecelerate,
        // decoration: BoxDecoration(
        //   gradient: LinearGradient(
        //     begin: Alignment.topCenter,
        //     end: Alignment.bottomCenter,
        //     colors: <Color>[accent.withValues(alpha: .16), colorScheme.surface],
        //     stops: const [0, 1],
        //   ),
        // ),
        child: SafeArea(
          child: Column(
            children: [
              // Header row: app mark + skip link.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    // const _AppMark(),
                    if (!isLast)
                      TextButton(
                        onPressed: _finish,
                        style: TextButton.styleFrom(
                          foregroundColor: colorScheme.onSurfaceVariant,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                        ),
                        child: Text(l10n.onboardingSkip),
                      )
                    else
                      const TextButton(onPressed: null, child: SizedBox()),
                    const Spacer(),
                  ],
                ),
              ),
              // Page content with parallax swiping.
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) => _PageViewItem(
                    controller: _controller,
                    index: index,
                    page: pages[index],
                    entrance: _entrance,
                    pop: _pop,
                    title: _title,
                    desc: _desc,
                  ),
                ),
              ),
              // Dots indicator: the active dot stretches into a pill with a
              // spring curve and is directly tappable to jump pages.
              Padding(
                padding: const .symmetric(vertical: 14),
                child: _DotsIndicator(
                  count: pages.length,
                  current: _page,
                  color: accent,
                  onSelected: _goToPage,
                ),
              ),
              // Primary CTA: text becomes "شروع/Get Started" on the last
              // page, "بعدی/Next" otherwise.
              Padding(
                padding: const .only(bottom: 34, top: 6),
                child: FilledButton(
                  onPressed: isLast ? _finish : _goToNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const .symmetric(horizontal: 46, vertical: 16),
                  ),
                  child: Text(
                    isLast ? l10n.onboardingGetStarted : l10n.onboardingNext,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: .w700,
                      color: colorScheme.onPrimary,
                    ),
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

/// A single PageView page: renders its content with a parallax offset
/// relative to the page currently centered in the viewport, and pops in with
/// the shared staggered entrance animation.
class _PageViewItem extends StatelessWidget {
  const _PageViewItem({
    required this.controller,
    required this.index,
    required this.page,
    required this.entrance,
    required this.pop,
    required this.title,
    required this.desc,
  });

  final PageController controller;
  final int index;
  final _OnboardingPage page;
  final Animation<double> entrance;
  final Animation<double> pop;
  final Animation<double> title;
  final Animation<double> desc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: Listenable.merge([entrance, controller]),
      builder: (context, _) {
        // Distance of this page from the visible one, roughly in [-1, 1].
        final double position = controller.hasClients
            ? (controller.page ?? index.toDouble())
            : index.toDouble();
        final double delta = (position - index).clamp(-1.0, 1.0);

        return Opacity(
          opacity: (1 - delta.abs()).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(delta * 42, 0),
            child: Padding(
              padding: const .symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: .center,
                children: [
                  Transform.translate(
                    offset: Offset(0, (1 - pop.value) * 22),
                    child: Transform.scale(
                      scale: 0.72 + 0.28 * pop.value,
                      child: _FeatureMedallion(page: page),
                    ),
                  ),
                  const SizedBox(height: 42),
                  FadeTransition(
                    opacity: title,
                    child: Transform.translate(
                      offset: Offset(0, (1 - title.value) * 18),
                      child: Text(
                        page.title,
                        textAlign: .center,
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: .w800,
                          height: 1.22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeTransition(
                    opacity: desc,
                    child: Transform.translate(
                      offset: Offset(0, (1 - desc.value) * 20),
                      child: Text(
                        page.description,
                        textAlign: .center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.65,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Expressive icon backdrop: a large rounded "medallion" with a tonal radial
/// glow, an inset gradient border and a soft shadow that follows the page's
/// accent colour.
class _FeatureMedallion extends StatelessWidget {
  const _FeatureMedallion({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final accent = page.accent;

    return SizedBox(
      width: 170,
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft coloured aura behind the medallion.
          Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: .circle,
              // gradient: RadialGradient(
              //   colors: [
              //     accent.withValues(alpha: .30),
              //     accent.withValues(alpha: 0),
              //   ],
              // ),
            ),
          ),
          // The medallion itself: rounded squircle + inset gradient + border.
          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(42),
              gradient: LinearGradient(
                begin: .topLeft,
                end: .bottomRight,
                colors: [
                  accent.withValues(alpha: .24),
                  accent.withValues(alpha: .10),
                ],
              ),
              border: Border.all(
                color: accent.withValues(alpha: .30),
                width: 1.5,
              ),
              // boxShadow: [
              //   BoxShadow(
              //     color: accent.withValues(alpha: .25),
              //     blurRadius: 32,
              //     offset: const Offset(0, 6),
              //   ),
              // ],
            ),
            child: Icon(page.icon, size: 58, color: accent),
          ),
        ],
      ),
    );
  }
}

/// Animated, clickable page indicator. The active dot stretches into a pill
/// with a spring curve; laid out automatically RTL under a Persian locale.
class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({
    required this.count,
    required this.current,
    required this.color,
    required this.onSelected,
  });

  final int count;
  final int current;
  final Color color;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .center,
      spacing: 8,
      children: [
        for (int i = 0; i < count; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelected(i),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: AnimatedContainer(
                duration: Durations.medium2,
                curve: Curves.easeOutBack,
                width: i == current ? 30 : 9,
                height: 9,
                decoration: BoxDecoration(
                  color: i == current ? color : color.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
