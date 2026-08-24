import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gheymato/widgets/fade_through_tab_switcher.dart';

/// Records which tabs had their State created, so we can assert that tab
/// states survive switches (IndexedStack-like behavior).
final Set<String> initializedTabs = <String>{};

class _Tab extends StatefulWidget {
  const _Tab(this.label);

  final String label;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  @override
  void initState() {
    super.initState();
    initializedTabs.add(widget.label);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(child: Text('${widget.label}-content'));
  }
}

Widget _wrap(int index) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: FadeThroughTabSwitcher(
      index: index,
      children: <Widget>[
        for (final String label in <String>['A', 'B', 'C']) _Tab(label),
      ],
    ),
  );
}

void main() {
  setUp(initializedTabs.clear);

  testWidgets(
    'runs fade-through transition and preserves tab state across switches',
    (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(0));
      expect(find.text('A-content'), findsOneWidget);
      expect(initializedTabs, <String>{'A', 'B', 'C'});

      // Switch to tab B: mid-transition both outgoing and incoming pages
      // should be present in the tree.
      await tester.pumpWidget(_wrap(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('A-content'), findsOneWidget);
      expect(find.text('B-content'), findsOneWidget);

      // Let the transition finish.
      await tester.pumpAndSettle();
      expect(find.text('B-content'), findsOneWidget);
      expect(
        tester
            .widget<Offstage>(
              find.ancestor(
                of: find.text('A-content', skipOffstage: false),
                matching: find.byType(Offstage),
              ),
            )
            .offstage,
        isTrue,
      );

      // Rapid switching mid-animation must not break anything.
      await tester.pumpWidget(_wrap(2));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(_wrap(0));
      await tester.pumpAndSettle();

      // Every tab was initialized exactly once despite all the switching.
      expect(initializedTabs.length, 3);
      expect(find.text('A-content'), findsOneWidget);
    },
  );

  testWidgets('no transition when animations are disabled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _wrap(0),
      ),
    );
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _wrap(1),
      ),
    );
    await tester.pump();
    // Outgoing tab is stowed immediately instead of animating out.
    expect(
      tester
          .widget<Offstage>(
            find.ancestor(
              of: find.text('A-content', skipOffstage: false),
              matching: find.byType(Offstage),
            ),
          )
          .offstage,
      isTrue,
    );
    expect(find.text('B-content'), findsOneWidget);
  });
}
