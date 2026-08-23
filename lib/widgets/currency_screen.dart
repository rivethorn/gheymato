import 'package:material_ui/material_ui.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '/models/market_data.dart';
import '/services/pinned_service.dart';
import '/settings.dart';
import '/widgets/price_card.dart';
import '/util/number_formatter.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({
    super.key,
    required this.data,
    required this.onRefresh,
  });

  final MarketData? data;

  /// Called when the user pulls to refresh. Re-fetches market data upstream
  /// (in [MyHome]) and updates [data] via a rebuild.
  final Future<void> Function() onRefresh;

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final RefreshController _refreshController = RefreshController();

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    // Refresh data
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
    } else {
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
          itemCount: data.currency.length,
          itemBuilder: (context, index) {
            final item = data.currency[index];
            final langIsEn = settingsNotifier.value.locale.languageCode == 'en';
            final formattedChangeValue = item.changeValue == 0
                ? '0'
                : NumberFormatter.formatPrice(item.changeValue);
            return PriceCard(
              name: langIsEn ? item.nameEn : item.name,
              symbol: item.symbol,
              price: item.price.toString(),
              changePercent: item.changePercent,
              changeValue: formattedChangeValue,
              unit: item.unit,
              useSplineSansForName: true,
              onLongPress: () =>
                  pinItemWithFeedback(context, 'currency:${item.symbol}'),
            );
          },
        ),
      );
    }
  }
}
