import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '/l10n/app_localizations.dart';
import '/models/market_data.dart';
import '/services/pinned_service.dart';
import '/settings.dart';
import '/util/number_formatter.dart';
import '/widgets/price_card.dart';

class PinnedScreen extends StatefulWidget {
  const PinnedScreen({super.key, required this.data, required this.onRefresh});

  final MarketData? data;

  /// Called when the user pulls to refresh. Re-fetches market data upstream
  /// (in [MyHome]) and updates [data] via a rebuild.
  final Future<void> Function() onRefresh;

  @override
  State<PinnedScreen> createState() => _PinnedScreenState();
}

class _PinnedScreenState extends State<PinnedScreen> {
  final RefreshController _refreshController = RefreshController();

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    try {
      await widget.onRefresh();

      // If we got here, the fetch succeeded (or was handled upstream) and
      // this widget has been rebuilt with the new data.
      _refreshController.refreshCompleted();
    } catch (_) {
      _refreshController.refreshFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final header = MaterialClassicHeader(
      backgroundColor: Theme.of(context).colorScheme.surface,
      color: Theme.of(context).colorScheme.primary,
    );

    // No data yet: show a spinner while the fetch is in flight, then the
    // error screen once it finishes without data. When data exists, the
    // grid stays visible during refreshes - the SmartRefresher header
    // already signals the ongoing update.
    if (data == null) {
      return ValueListenableBuilder<AppSettings>(
        valueListenable: settingsNotifier,
        builder: (context, settings, _) {
          if (settings.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off, size: 150),
                const Text('لطفاً اتصال خود به اینترنت را بررسی کنید'),
                ElevatedButton(
                  onPressed: () => widget.onRefresh(),
                  child: const Text('تلاش دوباره'),
                ),
              ],
            ),
          );
        },
      );
    }

    // NOTE: SmartRefresher must sit INSIDE this builder with the GridView as
    // its direct child. pull_to_refresh only injects its header sliver into
    // the scroll view when its direct child is a ScrollView - wrapping the
    // refresher around the ValueListenableBuilder instead makes the package
    // create its own outer CustomScrollView, and the inner grid then swallows
    // the drag gesture so the header never appears.
    return ValueListenableBuilder<Set<String>>(
      valueListenable: pinnedStore,
      builder: (context, pinnedKeys, _) {
        final cards = <Widget>[];

        for (final item in data.currency) {
          final pinKey = 'currency:${item.symbol}';
          if (!pinnedKeys.contains(pinKey)) continue;
          final langIsEn = settingsNotifier.value.locale.languageCode == 'en';
          final formattedChangeValue = item.changeValue == 0
              ? '0'
              : NumberFormatter.formatPrice(item.changeValue);
          cards.add(
            PriceCard(
              name: langIsEn ? item.nameEn : item.name,
              symbol: item.symbol,
              price: item.price.toString(),
              changePercent: item.changePercent,
              changeValue: formattedChangeValue,
              unit: item.unit,
              useSplineSansForName: true,
              onLongPress: () => confirmUnpin(
                context,
                pinKey,
                name: langIsEn ? item.nameEn : item.name,
              ),
            ),
          );
        }

        for (final item in data.gold) {
          final pinKey = 'gold:${item.symbol}';
          if (!pinnedKeys.contains(pinKey)) continue;
          final langIsEn = settingsNotifier.value.locale.languageCode == 'en';
          final formattedChangeValue = item.changeValue == 0
              ? '0'
              : NumberFormatter.formatPrice(item.changeValue);
          cards.add(
            PriceCard(
              name: langIsEn ? item.nameEn : item.name,
              symbol: item.symbol,
              price: item.price.toString(),
              changePercent: item.changePercent,
              changeValue: formattedChangeValue,
              unit: item.unit,
              useSplineSansForName: true,
              onLongPress: () => confirmUnpin(
                context,
                pinKey,
                name: langIsEn ? item.nameEn : item.name,
              ),
            ),
          );
        }

        for (final item in data.cryptocurrency) {
          final pinKey = 'crypto:${item.symbol}';
          if (!pinnedKeys.contains(pinKey)) continue;
          final langIsEn = settingsNotifier.value.locale.languageCode == 'en';
          cards.add(
            PriceCard(
              name: langIsEn ? item.nameEn : item.name,
              symbol: item.symbol,
              price: item.price.toString(),
              changePercent: item.changePercent,
              changeValue:
                  '${NumberFormatter.formatPrice(item.changePercent)}%',
              unit: item.unit,
              useSplineSansForName: true,
              onLongPress: () => confirmUnpin(
                context,
                pinKey,
                name: langIsEn ? item.nameEn : item.name,
              ),
            ),
          );
        }

        if (cards.isEmpty) {
          // Wrap the empty placeholder in SmartRefresher as well so the pull
          // gesture still works when nothing is pinned - pull_to_refresh
          // auto-wraps non-scrollable children in a refreshable scroll view.
          return LayoutBuilder(
            builder: (context, constraints) => SizedBox(
              height: constraints.maxHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.pin,
                    size: 100,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context)!.emptyPinned),
                ],
              ),
            ),
          );
        }

        return SmartRefresher(
          controller: _refreshController,
          onRefresh: _onRefresh,
          header: header,
          child: GridView.builder(
            padding: EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
            ),
            itemCount: cards.length,
            itemBuilder: (context, index) => cards[index],
          ),
        );
      },
    );
  }
}
