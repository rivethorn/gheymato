import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'models/market_data.dart';
import 'services/market_service.dart';
import 'settings.dart';
import 'l10n/app_localizations.dart';
import 'services/pinned_service.dart';
import 'widgets/crypto_screen.dart';
import 'widgets/currency_screen.dart';
import 'widgets/fade_through_tab_switcher.dart';
import 'widgets/gold_screen.dart';
import 'widgets/pinned_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await settingsNotifier.loadSettings();
  await pinnedStore.load();

  // Hydrate from the last known prices so the UI renders instantly; fresh
  // data is then fetched in the background by MyHome.
  final cachedMarket = await MarketService().loadCachedMarketData();

  runApp(GheymatoApp(initialMarket: cachedMarket));
}

class GheymatoApp extends StatelessWidget {
  const GheymatoApp({super.key, this.initialMarket});

  final MarketData? initialMarket;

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
          ),
          darkTheme: ThemeData(
            brightness: .dark,
            colorScheme: .fromSeed(seedColor: Colors.blue, brightness: .dark),
            fontFamily: isLangEn ? GoogleFonts.inter().fontFamily : "Ravi",
          ),
          themeMode: settings.themeMode,
          home: MyHome(initialMarket: initialMarket),
        );
      },
    );
  }
}

class MyHome extends StatefulWidget {
  const MyHome({super.key, this.initialMarket});

  /// Prices restored from disk at startup, shown immediately while a
  /// background refresh fetches up-to-date data. Null on first launch.
  final MarketData? initialMarket;

  @override
  State<MyHome> createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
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

  Future<void> getData() async {
    try {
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

      final isNoInternet = e is NoInternetException;

      setState(() {
        // Keep showing previously fetched data exactly as-is: do not clear
        // it, do not bump the last-update time. Just flag the failure so
        // the app bar can show a warning. Only when there is no data at
        // all does the "no internet / retry" screen appear.
        if (market != null) {
          refreshFailed = true;
        }
      });

      if (isNoInternet) {
        _showNoInternetPopup();
      }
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
          title: Text(AppLocalizations.of(dialogContext)!.noInternetTitle),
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
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      CurrencyScreen(data: market, onRefresh: getData),
      GoldScreen(data: market, onRefresh: getData),
      CryptoScreen(data: market, onRefresh: getData),
      PinnedScreen(data: market, onRefresh: getData),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Tooltip(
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
        elevation: 0.2,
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
