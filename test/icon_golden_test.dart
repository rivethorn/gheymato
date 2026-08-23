// A utility test: generates every home-screen widget icon PNG into
// test/goldens/. Run with:
//   flutter test --update-goldens test/icon_golden_test.dart
// The generated PNGs in test/goldens/ are then copied into
// android/app/src/main/res/drawable-nodpi/ so the home-screen widget
// (RemoteViews) can display them — RemoteViews cannot render Flutter
// assets, SVGs or the painted `flag` package widgets directly.
//
// Two generation strategies are used:
//
// 1. RENDERED: currency flags (painted `flag` widgets), vector crypto SVGs
//    and the default fallback icon are rendered exactly as PriceCard draws
//    them via a RepaintBoundary golden.
//
// 2. BYTE-FOR-BYTE: the gold/coin "SVGs" (tala-*.svg / sekeh-*.svg) are just
//    wrappers around embedded base64 PNG rasters, which flutter_svg cannot
//    render (<image> elements are unsupported -> blank output), and plain
//    PNG assets don't decode reliably under the test framework's fake async.
//    For those the real image bytes are written out directly: extracted from
//    the SVG's data URI for gold items, copied from the asset for PNG logos.
//
// NOTE: this app uses `material_ui`, a vendored fork of Flutter's Material
// library, so ThemeData/MaterialApp MUST come from that package to match
// PriceCard.iconForSymbol's parameter types.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gheymato/widgets/price_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final goldensDir = Directory('test/goldens');
  if (!goldensDir.existsSync()) goldensDir.createSync(recursive: true);

  // resource name (without .png) -> symbol understood by PriceCard.iconForSymbol
  final renderedSymbols = <String, String>{
    // Currency flags
    'ic_usd': 'USD',
    'ic_gbp': 'GBP',
    'ic_aed': 'AED',
    'ic_jpy': 'JPY',
    'ic_cny': 'CNY',
    'ic_try': 'TRY',
    'ic_sar': 'SAR',
    'ic_chf': 'CHF',
    'ic_inr': 'INR',
    'ic_pkr': 'PKR',
    'ic_iqd': 'IQD',
    'ic_syp': 'SYP',
    'ic_sek': 'SEK',
    'ic_qar': 'QAR',
    'ic_omr': 'OMR',
    'ic_bhd': 'BHD',
    'ic_afn': 'AFN',
    'ic_myr': 'MYR',
    'ic_thb': 'THB',
    'ic_rub': 'RUB',
    'ic_azn': 'AZN',
    'ic_amd': 'AMD',
    'ic_gel': 'GEL',
    'ic_kwd': 'KWD',
    'ic_aud': 'AUD',
    'ic_cad': 'CAD',
    'ic_eur': 'EUR',
    // Vector crypto logos (real SVGs, no embedded rasters)
    'ic_usdt': 'USDT',
    'ic_btc': 'BTC',
    'ic_eth': 'ETH',
    'ic_xrp': 'XRP',
    'ic_bnb': 'BNB',
    'ic_sol': 'SOL',
    'ic_usdc': 'USDC',
    'ic_doge': 'DOGE',
    'ic_ada': 'ADA',
    'ic_avax': 'AVAX',
    'ic_xlm': 'XLM',
    'ic_ltc': 'LTC',
  };

  // Gold & coin icons: the source SVGs contain a single embedded base64 PNG.
  final embeddedRasterSvgs = <String, String>{
    'ic_ir_gold_18k': 'assets/tala-18.svg',
    'ic_ir_gold_24k': 'assets/tala-24.svg',
    'ic_ir_gold_melted': 'assets/tala-ab-shode.svg',
    'ic_xauusd': 'assets/tala-ons.svg',
    'ic_ir_coin_1g': 'assets/sekeh-1grm.svg',
    'ic_ir_coin_quarter': 'assets/sekeh-rob.svg',
    'ic_ir_coin_half': 'assets/sekeh-nim.svg',
    'ic_ir_coin_emami': 'assets/sekeh-emami.svg',
    'ic_ir_coin_bahar': 'assets/sekeh-tamam.svg',
  };

  // Crypto logos shipped as plain PNG assets (copied byte-for-byte).
  final pngAssets = <String, String>{
    'ic_trx': 'assets/Tron TRX Icon.png',
    'ic_link': 'assets/chainlink-link-logo.png',
    'ic_shib': 'assets/shiba-inu-shib-logo.png',
    'ic_dot': 'assets/polkadot-new-dot-logo.png',
    'ic_fil': 'assets/filecoin-fil-logo.png',
    'ic_uni': 'assets/uniswap-uni-logo.png',
    'ic_atom': 'assets/cosmos-atom-logo.png',
  };

  testWidgets('generate rendered widget icons', (tester) async {
    const side = 96.0;

    Future<void> capture(String name, Widget icon) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(width: side, height: side, child: icon),
            ),
          ),
        ),
      );
      // Give painted flags time to finish; vector SVGs load through
      // rootBundle and settle within this window too.
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/$name.png'),
      );
    }

    for (final entry in renderedSymbols.entries) {
      await capture(
        entry.key,
        PriceCard.iconForSymbol(entry.value, ThemeData.light()),
      );
    }

    // Default fallback icon (unknown symbol).
    await capture(
      'ic_default',
      PriceCard.iconForSymbol('___UNKNOWN___', ThemeData.light()),
    );
  });

    testWidgets('generate raster widget icons', (tester) async {
    // Extracting/copying file bytes requires real async IO, which must run
    // outside the fake-async test zone via tester.runAsync.
    await tester.runAsync(() async {
      // Gold & coin "SVGs": a single <image> wrapping an embedded PNG.
      // flutter_svg cannot render <image> elements (its output is blank),
      // so the PNG is decoded straight from the SVG's base64 data URI.
      final svgPattern = RegExp(r'base64,([A-Za-z0-9+/]+)');
      for (final entry in embeddedRasterSvgs.entries) {
        final svg = File(entry.value).readAsStringSync();
        final match = svgPattern.firstMatch(svg)
            ?? (throw StateError('No base64 image in ${entry.value}'));
        var b64 = match.group(1)!;
        final remainder = b64.length % 4;
        if (remainder == 2) {
          b64 += '==';
        } else if (remainder == 3) {
          b64 += '=';
        } else if (remainder == 1) {
          throw StateError('Malformed base64 in ${entry.value}');
        }
        File('test/goldens/${entry.key}.png').writeAsBytesSync(
          base64Decode(b64),
        );
      }

      // Crypto logos shipped as plain PNG assets: copy byte-for-byte.
      for (final entry in pngAssets.entries) {
        File('test/goldens/${entry.key}.png').writeAsBytesSync(
          File(entry.value).readAsBytesSync(),
        );
      }
    });
  });
}
