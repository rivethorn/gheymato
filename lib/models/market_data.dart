class MarketData {
  final List<GoldItem> gold;
  final List<CurrencyItem> currency;
  final List<CryptocurrencyItem> cryptocurrency;

  MarketData({
    required this.gold,
    required this.currency,
    required this.cryptocurrency,
  });

  factory MarketData.fromJson(Map<String, dynamic> json) {
    return MarketData(
      gold: (json['gold'] as List)
          .map((item) => GoldItem.fromJson(item))
          .toList(),
      currency: (json['currency'] as List)
          .map((item) => CurrencyItem.fromJson(item))
          .toList(),
      cryptocurrency: (json['cryptocurrency'] as List)
          .map((item) => CryptocurrencyItem.fromJson(item))
          .toList(),
    );
  }
}

class GoldItem {
  final String date;
  final String time;
  final int timeUnix;
  final String symbol;
  final String nameEn;
  final String name;
  final int price;
  final int changeValue;
  final double changePercent;
  final String unit;

  GoldItem({
    required this.date,
    required this.time,
    required this.timeUnix,
    required this.symbol,
    required this.nameEn,
    required this.name,
    required this.price,
    required this.changeValue,
    required this.changePercent,
    required this.unit,
  });

  factory GoldItem.fromJson(Map<String, dynamic> json) {
    return GoldItem(
      date: json['date'],
      time: json['time'],
      timeUnix: json['time_unix'],
      symbol: json['symbol'],
      nameEn: json['name_en'],
      name: json['name'],
      price: json['price'],
      changeValue: json['change_value'],
      changePercent: json['change_percent'].toDouble(),
      unit: json['unit'],
    );
  }
}

class CurrencyItem {
  final String date;
  final String time;
  final int timeUnix;
  final String symbol;
  final String nameEn;
  final String name;
  final int price;
  final int changeValue;
  final double changePercent;
  final String unit;

  CurrencyItem({
    required this.date,
    required this.time,
    required this.timeUnix,
    required this.symbol,
    required this.nameEn,
    required this.name,
    required this.price,
    required this.changeValue,
    required this.changePercent,
    required this.unit,
  });

  factory CurrencyItem.fromJson(Map<String, dynamic> json) {
    return CurrencyItem(
      date: json['date'],
      time: json['time'],
      timeUnix: json['time_unix'],
      symbol: json['symbol'],
      nameEn: json['name_en'],
      name: json['name'],
      price: json['price'],
      changeValue: json['change_value'],
      changePercent: json['change_percent'].toDouble(),
      unit: json['unit'],
    );
  }
}

class CryptocurrencyItem {
  final String date;
  final String time;
  final int timeUnix;
  final String symbol;
  final String nameEn;
  final String name;
  final String price;
  final double changePercent;
  final int marketCap;
  final String unit;
  final String description;

  CryptocurrencyItem({
    required this.date,
    required this.time,
    required this.timeUnix,
    required this.symbol,
    required this.nameEn,
    required this.name,
    required this.price,
    required this.changePercent,
    required this.marketCap,
    required this.unit,
    required this.description,
  });

  factory CryptocurrencyItem.fromJson(Map<String, dynamic> json) {
    return CryptocurrencyItem(
      date: json['date'],
      time: json['time'],
      timeUnix: json['time_unix'],
      symbol: json['symbol'],
      nameEn: json['name_en'],
      name: json['name'],
      price: json['price'].toString(),
      changePercent: json['change_percent'].toDouble(),
      marketCap: json['market_cap'],
      unit: json['unit'],
      description: json['description'],
    );
  }
}
