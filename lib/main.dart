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
          title: 'Gheymato',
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

  Future<void> getData() async {
    try {
      final data = await MarketService().fetchMarketData();
      if (!mounted) return;
      setState(() {
        market = data;
        lastUpdated = DateTime.now();
      });
    } catch (_) {
      // isLoading was already set to false inside fetchMarketData, and the
      // notifier assignment above already triggered a rebuild that shows
      // the "no internet / retry" screen (data stays null).
    }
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
        title: Text(
          AppLocalizations.of(context)!.appName,
          style: TextStyle(
            fontWeight: .w900,
            fontFamily: GoogleFonts.lalezar().fontFamily,
            fontSize: 26,
          ),
        ),
        actions: [
          if (lastUpdated != null)
            Center(
              child: Tooltip(
                message: AppLocalizations.of(context)!.titleLastUpdate,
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
                      MaterialLocalizations.of(
                        context,
                      ).formatTimeOfDay(TimeOfDay.fromDateTime(lastUpdated!)),
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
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
            icon: Icon(Icons.settings),
          ),
        ],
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
      body: IndexedStack(
        index: pageIndex.clamp(0, pages.length - 1),
        children: pages,
      ),
    );
  }
}
