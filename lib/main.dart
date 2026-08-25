import 'package:flutter/services.dart';
import 'package:gheymato/util/internet_access.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myket_updater/myket_updater.dart';

import 'models/market_data.dart';
import 'services/market_service.dart';
import 'services/onboarding_service.dart';
import 'services/version_service.dart';
import 'settings.dart';
import 'l10n/app_localizations.dart';
import 'services/pinned_service.dart';
import 'widgets/crypto_screen.dart';
import 'widgets/currency_screen.dart';
import 'widgets/fade_through_tab_switcher.dart';
import 'widgets/gold_screen.dart';
import 'widgets/onboarding_screen.dart';
import 'widgets/pinned_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await settingsNotifier.loadSettings();
  await pinnedStore.load();

  // Hydrate from the last known prices so the UI renders instantly; fresh
  // data is then fetched in the background by MyHome.
  final cachedMarket = await MarketService().loadCachedMarketData();

  // The onboarding intro is shown exactly once, on the very first launch.
  final showOnboarding = !await onboardingService.isCompleted();

  runApp(
    GheymatoApp(initialMarket: cachedMarket, showOnboarding: showOnboarding),
  );
}

/// Root navigator key so the onboarding flow (which replaces the "home" route)
/// can swap in the real home screen without knowing about it directly.
final _rootNavigatorKey = GlobalKey<NavigatorState>();

class GheymatoApp extends StatelessWidget {
  const GheymatoApp({
    super.key,
    required this.initialMarket,
    this.showOnboarding = false,
  });

  final MarketData? initialMarket;

  /// True on the very first launch, while the intro screens should appear.
  final bool showOnboarding;

  /// Called when the user finishes (or skips) the onboarding: persists the
  /// flag so it never shows again, then fades into the real home screen.
  Future<void> _finishOnboarding() async {
    await onboardingService.markCompleted();

    final navigator = _rootNavigatorKey.currentState;
    if (navigator == null) return;

    navigator.pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => MyHome(initialMarket: initialMarket),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: settingsNotifier,
      builder: (_, settings, _) {
        // Compute the language flag from the current settings snapshot so
        // that the font family updates whenever the locale changes. Using a
        // widget-level field here would freeze the value at construction
        // time and prevent the font from switching at runtime.
        final bool isLangEn = settings.locale.languageCode == 'en';
        return MaterialApp(
          title: 'قیمتو',
          navigatorKey: _rootNavigatorKey,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: settings.locale,
          // Bridges ThemeData / MaterialLocalizations between the new
          // material_ui widget tree and legacy packages that still import
          // package:flutter/material.dart (e.g. pull_to_refresh).
          builder: (context, child) {
            return MaterialUiCompatibilityBridge(child: child!);
          },
          theme: ThemeData(
            brightness: .light,
            colorScheme: .fromSeed(seedColor: Colors.blue, brightness: .light),
            fontFamily: isLangEn ? GoogleFonts.inter().fontFamily : "Ravi",
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: .dark,
            colorScheme: .fromSeed(seedColor: Colors.blue, brightness: .dark),
            fontFamily: isLangEn ? GoogleFonts.inter().fontFamily : "Ravi",
            useMaterial3: true,
          ),
          themeMode: settings.themeMode,
          home: showOnboarding
              ? OnboardingScreen(onDone: _finishOnboarding)
              : MyHome(initialMarket: initialMarket),
        );
      },
    );
  }
}

class MyHome extends StatefulWidget {
  const MyHome({super.key, required this.initialMarket});

  /// Prices restored from disk at startup, shown immediately while a
  /// background refresh fetches up-to-date data. Null on first launch.
  final MarketData? initialMarket;

  @override
  State<MyHome> createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  bool _isAppEnabled = true;
  int pageIndex = 0;
  int segIndex = 0;
  MarketData? market;
  DateTime? lastUpdated;

  /// True when the latest refresh attempt failed while previously fetched
  /// data is still on screen. The cached prices stay visible untouched, but
  /// a warning indicator appears next to the last-update time in the app bar.
  bool refreshFailed = false;

  /// Guards against stacking multiple "no internet" dialogs when several
  /// refresh attempts fail back to back.
  bool _noInternetDialogOpen = false;
  bool _hasInternet = true;

  bool _isUpdateForce = false;
  bool _hasUpdate = false;

  Future<void> _checkForceUpdate() async {
    _isUpdateForce = await VersionService().isUpdateForce();
  }

  Future<void> _checkForUpdate() async {
    final result = await MyketUpdater.checkForUpdate();
    if (result.isUpdateAvailable) {
      _hasUpdate = true;
    }
  }

  Future<void> _checkAppState() async {
    _isAppEnabled = await EnableService().isAppEnable();
  }

  Future<void> getData() async {
    try {
      _hasInternet = await hasInternet();

      if (!_hasInternet) {
        _showNoInternetPopup();
        setState(() {
          refreshFailed = true;
        });
        return;
      }

      await _checkAppState();
      await _checkForUpdate();
      await _checkForceUpdate();

      final data = await MarketService().fetchMarketData();
      if (!mounted) return;
      setState(() {
        market = data;
        lastUpdated = DateTime.now();
        refreshFailed = false;
      });
    } catch (e) {
      // isLoading was already set to false inside fetchMarketData.
      if (!mounted) return;

      setState(() {
        // Keep showing previously fetched data exactly as-is: do not clear
        // it, do not bump the last-update time. Just flag the failure so
        // the app bar can show a warning. Only when there is no data at
        // all does the "no internet / retry" screen appear.
        if (market != null) {
          refreshFailed = true;
        }
      });
    }
  }

  /// Pops up a localized dialog telling the user there is no internet
  /// connection. Scheduled after the current frame so it is safe to call
  /// even from a fetch that fails during the very first layout pass.
  void _showNoInternetPopup() {
    if (_noInternetDialogOpen) return;
    _noInternetDialogOpen = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_noInternetDialogOpen) return;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(
            Icons.wifi_off,
            color: Theme.of(dialogContext).colorScheme.error,
            size: 48,
          ),
          title: Text(
            AppLocalizations.of(dialogContext)!.noInternetTitle,
            style: TextStyle(fontWeight: .bold),
          ),
          content: Text(AppLocalizations.of(dialogContext)!.noInternetMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(AppLocalizations.of(context)!.ok),
            ),
          ],
        ),
      ).whenComplete(() {
        _noInternetDialogOpen = false;
      });
    });
  }

  @override
  void initState() {
    super.initState();
    // Show last known prices immediately (no loading screen); the fresh
    // fetch below updates them silently once it completes.
    market = widget.initialMarket;
    if (market != null) {
      lastUpdated = DateTime.now();
    }
    // Open on the user's configured default tab (clamped defensively in
    // case a stale value is stored on disk).
    pageIndex = settingsNotifier.value.defaultPageIndex.clamp(0, 3);
    getData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_hasUpdate && !_isUpdateForce) _showUpdateDialog(context);
    });
  }

  static void _showUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('به‌روزرسانی', style: TextStyle(fontWeight: .bold)),
        content: const Text('نسخه جدیدی از برنامه به مایکت اومده.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('بعداً'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await MyketUpdater.openMyketPage();
            },
            child: const Text('به‌روزرسانی'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      CurrencyScreen(data: market, onRefresh: getData),
      GoldScreen(data: market, onRefresh: getData),
      CryptoScreen(data: market, onRefresh: getData),
      PinnedScreen(data: market, onRefresh: getData),
    ];

    if ((_hasUpdate && _isUpdateForce) ||
        (_hasUpdate && !_isAppEnabled && !_isUpdateForce)) {
      TextStyle msgStyle = TextStyle(fontSize: 16);

      return Scaffold(
        body: Column(
          mainAxisAlignment: .center,
          spacing: 8,
          children: [
            Icon(
              Icons.update,
              size: 36,
              color: Theme.of(context).colorScheme.primary,
            ),
            const Text(
              "به‌روزرسانی",
              style: TextStyle(fontSize: 32, fontWeight: .bold),
            ),
            Row(
              mainAxisAlignment: .center,
              children: [
                Text("این نسخه‌ی", style: msgStyle),
                Text(" قیمتو ", style: msgStyle.copyWith(fontWeight: .bold)),
                Text("قدیمی شده و دیگه کار نمی‌کنه.", style: msgStyle),
              ],
            ),
            Text(
              "برای استفاده از برنامه، لطفا برنامه رو به‌روزرسانی کنید.",
              style: msgStyle,
            ),
            FilledButton(
              onPressed: () async {
                await MyketUpdater.openMyketPage();
              },
              style: ButtonStyle(elevation: .all(4)),
              child: Text("به‌روزرسانی", style: TextStyle(fontWeight: .bold)),
            ),
          ],
        ),
      );
    }

    if ((!_isAppEnabled && !_isUpdateForce) || !_isAppEnabled) {
      TextStyle msgStyle = TextStyle(fontSize: 20);

      return Scaffold(
        body: Column(
          mainAxisAlignment: .center,
          spacing: 8,
          children: [
            Icon(
              Icons.warning,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            Padding(
              padding: const .all(8.0),
              child: Text(
                "متاسفانه برنامه فعلا غیرفعال شده، امیدواریم بتونیم زود برگردیم",
                style: msgStyle,
                textAlign: .center,
              ),
            ),
            ElevatedButton(
              onPressed: () {
                SystemNavigator.pop();
              },
              child: Text("خروج", style: TextStyle(fontWeight: .bold)),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Tooltip(
              message: AppLocalizations.of(context)!.motto,
              child: Text(
                AppLocalizations.of(context)!.appName,
                style: TextStyle(
                  fontWeight: .w900,
                  fontFamily: GoogleFonts.lalezar().fontFamily,
                  fontSize: 26,
                ),
              ),
            ),
            if (_hasUpdate)
              IconButton(
                onPressed: () {
                  _showUpdateDialog(context);
                },
                icon: Icon(Icons.update),
              ),
          ],
        ),
        actions: [
          if (lastUpdated != null)
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon(
                  //   LucideIcons.clock,
                  //   size: 16,
                  //   color: Theme.of(
                  //     context,
                  //   ).colorScheme.onSurfaceVariant,
                  // ),
                  Text(AppLocalizations.of(context)!.titleLastUpdate),
                  const SizedBox(width: 6),
                  Text(
                    MaterialLocalizations.of(context)
                        .formatTimeOfDay(TimeOfDay.fromDateTime(lastUpdated!)),
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          if (refreshFailed)
            Center(
              child: IconButton(
                tooltip: AppLocalizations.of(context)!.refreshFailedTitle,
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      icon: Icon(
                        Icons.warning_amber_rounded,
                        color: Theme.of(dialogContext).colorScheme.error,
                        size: 48,
                      ),
                      title: Text(
                        AppLocalizations.of(dialogContext)!.refreshFailedTitle,
                      ),
                      content: Text(
                        AppLocalizations.of(dialogContext)!
                            .refreshFailedMessage,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: Text(AppLocalizations.of(context)!.ok),
                        ),
                      ],
                    ),
                  );
                },
                icon: Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                ModalBottomSheetRoute(
                  builder: (context) => const SettingsModal(),
                  isScrollControlled: false,
                ),
              );
            },
            icon: const Icon(Icons.settings),
          ),
        ],
        forceMaterialTransparency: true,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
        selectedIndex: pageIndex,
        onDestinationSelected: (index) {
          setState(() {
            pageIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: Icon(LucideIcons.dollarSign),
            label: AppLocalizations.of(context)!.titleCurrency,
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.coins),
            label: AppLocalizations.of(context)!.titleGold,
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.bitcoin),
            label: AppLocalizations.of(context)!.titleCrypto,
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.pin),
            label: AppLocalizations.of(context)!.titlePinned,
          ),
        ],
      ),
      body: FadeThroughTabSwitcher(
        index: pageIndex.clamp(0, pages.length - 1),
        children: pages,
      ),
    );
  }
}
