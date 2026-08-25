import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '/models/market_data.dart';
import '/services/widget_service.dart';
import '/settings.dart';

/// Thrown when the device has no usable network connection, so callers can
/// react differently from generic API or parsing failures.
class NoInternetException implements Exception {}

class MarketService {
  static const String _apiUrl = 'https://curapi.vercel.app/api/data';
  static const String _cacheKey = 'cached_market_data';

  Future<MarketData> fetchMarketData() async {
    // Assign a NEW AppSettings instance (not mutate in place) so the
    // ValueNotifier fires and listening widgets rebuild.
    settingsNotifier.value = settingsNotifier.value.copyWith(isLoading: true);

    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        settingsNotifier.value = settingsNotifier.value.copyWith(
          isLoading: false,
        );
        // Persist the payload so the next app start can show these prices
        // instantly while fresh data is fetched in the background.
        await _cacheMarketData(response.body);
        // Push the payload to the Android home-screen widgets.
        await WidgetService.pushMarketData(response.body);
        return parseMarketData(response.body);
      } else {
        throw Exception("not 200 res");
      }
    } catch (e) {
      // Never leave the app stuck on the spinner if the request fails.
      settingsNotifier.value = settingsNotifier.value.copyWith(
        isLoading: false,
      );
      // Surface connectivity problems (no internet, DNS failure, ...) as a
      // distinct exception so the UI can show a specific "no internet"
      // message instead of a generic error.
      if (e is SocketException || e is http.ClientException) {
        // throw NoInternetException();
      }
      throw Exception(e.toString());
    }
  }

  /// Restores the last successfully fetched [MarketData] from disk, or null
  /// if nothing was cached yet (e.g. first launch) or the cache is corrupt.
  Future<MarketData?> loadCachedMarketData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_cacheKey);
      if (jsonString == null) return null;
      return parseMarketData(jsonString);
    } catch (_) {
      // A broken cache must never crash the app - just start empty.
      return null;
    }
  }

  Future<void> _cacheMarketData(String jsonString) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonString);
    } catch (_) {
      // Caching is best-effort; ignore persistence failures.
    }
  }

  MarketData parseMarketData(String jsonString) {
    try {
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      return MarketData.fromJson(jsonData);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  List<GoldItem> getGoldItems(MarketData data) => data.gold;
  List<CurrencyItem> getCurrencyItems(MarketData data) => data.currency;
  List<CryptocurrencyItem> getCryptocurrencyItems(MarketData data) =>
      data.cryptocurrency;

  GoldItem? getGoldItemBySymbol(MarketData data, String symbol) {
    return data.gold.firstWhere(
      (item) => item.symbol == symbol,
      orElse: () => throw Exception("no $symbol found"),
    );
  }

  CurrencyItem? getCurrencyItemBySymbol(MarketData data, String symbol) {
    return data.currency.firstWhere(
      (item) => item.symbol == symbol,
      orElse: () => throw Exception("no $symbol found"),
    );
  }

  CryptocurrencyItem? getCryptocurrencyItemBySymbol(
    MarketData data,
    String symbol,
  ) {
    return data.cryptocurrency.firstWhere(
      (item) => item.symbol == symbol,
      orElse: () => throw Exception(symbol),
    );
  }
}
