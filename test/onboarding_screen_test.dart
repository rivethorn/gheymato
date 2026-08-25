import 'package:flutter_test/flutter_test.dart';
import 'package:gheymato/l10n/app_localizations.dart';
import 'package:gheymato/services/onboarding_service.dart';
import 'package:gheymato/widgets/onboarding_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('OnboardingService', () {
    test('starts uncompleted and persists once marked complete', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      expect(await onboardingService.isCompleted(), isFalse);

      await onboardingService.markCompleted();
      expect(await onboardingService.isCompleted(), isTrue);
    });
  });

  group('OnboardingScreen', () {
    Widget wrap(Widget child) {
      return MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fa'),
        home: child,
      );
    }

    testWidgets('first page shows the title, next and skip buttons', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(OnboardingScreen(onDone: () async {})));

      expect(find.text('قیمت لحظه‌ای، همیشه به‌روز'), findsOneWidget);
      expect(find.text('بعدی'), findsOneWidget);
      expect(find.text('رد شدن'), findsOneWidget);
    });

    testWidgets('skip finishes the onboarding immediately', (tester) async {
      var done = false;
      await tester.pumpWidget(
        wrap(OnboardingScreen(onDone: () async => done = true)),
      );

      await tester.tap(find.text('رد شدن'));
      await tester.pumpAndSettle();

      expect(done, isTrue);
    });

    testWidgets('walking all pages ends on the get-started CTA', (
      tester,
    ) async {
      var done = false;
      await tester.pumpWidget(
        wrap(OnboardingScreen(onDone: () async => done = true)),
      );

      // Page 1 -> 2.
      await tester.tap(find.text('بعدی'));
      await tester.pumpAndSettle();
      expect(find.text('مهم‌هات رو پین کن'), findsOneWidget);

      // Page 2 -> 3 (last).
      await tester.tap(find.text('بعدی'));
      await tester.pumpAndSettle();
            expect(find.text('ویجت صفحه‌ی اصلی؛ قیمت‌ها جلوی چشمت'), findsOneWidget);

      // On the last page the CTA becomes "شروع" and skip disappears.
      expect(find.text('شروع'), findsOneWidget);
      expect(find.text('رد شدن'), findsNothing);

      await tester.tap(find.text('شروع'));
      await tester.pumpAndSettle();
      expect(done, isTrue);
    });
  });
}
