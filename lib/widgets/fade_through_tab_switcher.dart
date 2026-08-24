import 'package:material_ui/material_ui.dart';

/// The native Android (Material 3) "fade through" transition used when
/// switching bottom-navigation tabs.
///
/// Per the Material motion spec:
///   * the outgoing tab fades out over the first ~90 ms,
///   * the incoming tab fades in from 90 ms to 300 ms while scaling up
///     slightly (92% -> 100%).
///
/// Like [IndexedStack], every child stays mounted in the tree for the whole
/// lifetime of this widget, so per-tab state (scroll positions, text fields,
/// refresh indicators, ...) is preserved across tab switches. Inactive tabs
/// are kept offstage so they cost nothing to paint or lay out, and their
/// tickers are muted while hidden.
class FadeThroughTabSwitcher extends StatefulWidget {
  const FadeThroughTabSwitcher({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 300),
  });

  /// Index of the currently visible tab.
  final int index;

  /// One widget per tab; must not be empty and `index` must be in range.
  final List<Widget> children;

  /// Total duration of the transition. 300 ms matches the Material spec
  /// default for fade-through on medium-speed transitions.
  final Duration duration;

  @override
  State<FadeThroughTabSwitcher> createState() => _FadeThroughTabSwitcherState();
}

class _FadeThroughTabSwitcherState extends State<FadeThroughTabSwitcher>
    with SingleTickerProviderStateMixin {
  static const Cubic _outgoingCurve = Cubic(0.3, 0.0, 0.8, 0.15);
  static const Cubic _incomingCurve = Cubic(0.05, 0.7, 0.1, 1.0);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addStatusListener((AnimationStatus status) {
    // Once the transition finishes, stop rendering the outgoing tab
    // (it moves back to the plain Offstage branch below).
    if (status == AnimationStatus.completed && mounted) {
      setState(() => _previousIndex = null);
    }
  });

  // Outgoing tab: opacity 1 -> 0 during the first 90 ms of the timeline.
  late final Animation<double> _outgoingOpacity = Tween<double>(
    begin: 1.0,
    end: 0.0,
  ).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.3, curve: _outgoingCurve),
    ),
  );

  // Incoming tab: opacity 0 -> 1 during the last 210 ms of the timeline...
  late final Animation<double> _incomingOpacity = Tween<double>(
    begin: 0.0,
    end: 1.0,
  ).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    ),
  );

  // ...while scaling up from 92% to 100%.
  late final Animation<double> _incomingScale = Tween<double>(
    begin: 0.92,
    end: 1.0,
  ).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: _incomingCurve),
    ),
  );

  /// Tab that was visible before the current one; only non-null while a
  /// transition is running.
  int? _previousIndex;

  @override
  void didUpdateWidget(FadeThroughTabSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index &&
        widget.index >= 0 &&
        widget.index < widget.children.length) {
      setState(() => _previousIndex = oldWidget.index);
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int index = widget.index;
    // Honor the platform "remove animations" accessibility setting.
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool animating =
        _previousIndex != null && _controller.isAnimating && !reduceMotion;

    // Every child gets the exact same permanent wrapper chain so its element
    // (and therefore its State) is never re-created when wrappers change.
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        for (int i = 0; i < widget.children.length; i++)
          FadeTransition(
            opacity: _opacityFor(i, animating),
            child: ScaleTransition(
              scale: _scaleFor(i, animating),
              child: Offstage(
                offstage: i != index && !(animating && i == _previousIndex),
                child: TickerMode(
                  enabled: i == index || (animating && i == _previousIndex),
                  child: RepaintBoundary(child: widget.children[i]),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Animation<double> _opacityFor(int i, bool animating) {
    if (!animating) return kAlwaysCompleteAnimation;
    if (i == widget.index) return _incomingOpacity;
    if (i == _previousIndex) return _outgoingOpacity;
    return kAlwaysCompleteAnimation;
  }

  Animation<double> _scaleFor(int i, bool animating) {
    if (!animating || i != widget.index) return kAlwaysCompleteAnimation;
    return _incomingScale;
  }
}
