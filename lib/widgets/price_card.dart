import 'package:flag/flag.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '/settings.dart';
import '/util/number_formatter.dart';

// import 'package:home_widget/home_widget.dart';

class PriceCard extends StatelessWidget {
  final String name;
  final String symbol;
  final String price;
  final double? changePercent;
  final String changeValue;
  final String unit;
  final bool useSplineSansForName;
  final bool isWidget;
  final VoidCallback? onLongPress;

  const PriceCard({
    super.key,
    required this.name,
    required this.symbol,
    required this.price,
    required this.changePercent,
    required this.changeValue,
    required this.unit,
    this.useSplineSansForName = false,
    this.isWidget = false,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isPositive = changePercent != null && changePercent! > 0;
    final bool isNegative = changePercent != null && changePercent! < 0;
    final Color changeColor = isPositive
        ? Colors.red
        : (isNegative ? Colors.green : theme.colorScheme.outline);

    // Format the price
    final formattedPrice = NumberFormatter.formatPrice(price);

    // Adjust sizing if this is for a widget
    final nameFontSize = isWidget ? 12.0 : 16.0;
    final symbolFontSize = isWidget ? 9.0 : 11.0;
    final changeValueFontSize = isWidget ? 10.0 : 12.0;
    final priceFontSize = isWidget ? 19.0 : 26.0;
    final iconSize = isWidget ? 32.0 : 43.0;
    final iconWidth = isWidget ? 26.0 : 35.0;
    final iconHeight = isWidget ? 26.0 : 35.0;
    final padding = isWidget ? 15.0 : 12.0;
    final nameMaxLines = isWidget ? 2 : 2;

    final backColor = isWidget
        ? const Color(0xff1c221c)
        : theme.colorScheme.surfaceContainer;
    final textColor = isWidget
        ? const Color(0xffe0e4db)
        : theme.colorScheme.onSurface;

    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        height: isWidget ? 140 : 150,
        width: isWidget ? 130 : 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: backColor,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 0,
              offset: const Offset(1, 1),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            mainAxisAlignment: .spaceBetween,
            children: [
              Row(
                crossAxisAlignment: .start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: .start,
                      textDirection:
                          settingsNotifier.value.locale.languageCode == 'en'
                          ? .ltr
                          : .rtl,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            // fontFamily: useSplineSansForName && isLangEn
                            //     ? GoogleFonts.splineSans().fontFamily
                            //     : "Ravi",
                            fontWeight: .w800,
                            fontSize: nameFontSize,
                            color: textColor,
                            height: isWidget ? 1.1 : null,
                          ),
                          maxLines: nameMaxLines,
                          overflow: .ellipsis,
                        ),
                        // if (isWidget) 2.verticalSpace,
                        Text(
                          symbol,
                          style: TextStyle(
                            fontFamily: GoogleFonts.splineSans().fontFamily,
                            fontWeight: .w700,
                            fontSize: symbolFontSize,
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: isWidget ? 4 : 8),
                  PriceCard.iconForSymbol(
                    symbol,
                    theme,
                    size: iconSize,
                    width: iconWidth,
                    height: iconHeight,
                  ),
                ],
              ),
              Column(
                textDirection: .ltr,
                children: [
                  Row(
                    textDirection: .ltr,
                    children: [
                      Icon(
                        isPositive
                            ? LucideIcons.arrowUp
                            : (isNegative
                                  ? LucideIcons.arrowDown
                                  : LucideIcons.minus),
                        color: changeColor,
                        size: isWidget ? 13 : 16,
                      ),
                      Flexible(
                        child: Text(
                          changeValue,
                          style: TextStyle(
                            fontFamily: GoogleFonts.googleSansCode().fontFamily,
                            fontWeight: .w700,
                            fontSize: changeValueFontSize,
                            color: changeColor,
                          ),
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                      ),
                    ],
                  ),
                  // if (isWidget) 2.verticalSpace,
                  Row(
                    crossAxisAlignment: .center,
                    textDirection: .ltr,
                    children: [
                      if (unit == "دلار") Icon(LucideIcons.dollarSign500),
                      Flexible(
                        // Scale the price down until it fits instead of
                        // truncating it, so long prices (e.g. SHIB) stay
                        // fully visible.
                        child: FittedBox(
                          fit: .scaleDown,
                          child: Text(
                            formattedPrice,
                            style: TextStyle(
                              fontFamily:
                                  GoogleFonts.googleSansCode().fontFamily,
                              fontWeight: .w900,
                              fontSize: priceFontSize,
                              color: textColor,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Future<void> _handleLongPress(BuildContext context) async {
  //   // Check if a widget is already pinned
  //   const MethodChannel widgetChannel = MethodChannel('chand_shod/widget_api');
  //   final isPinned =
  //       await widgetChannel.invokeMethod<bool>('isWidgetPinned') ?? false;

  //   // Save selected symbol for reference
  //   await HomeWidget.saveWidgetData<String>('selectedSymbol', symbol);

  //   // Render the current PriceCard to a PNG and save the path
  //   await HomeWidget.renderFlutterWidget(
  //     Directionality(
  //       textDirection: TextDirection.rtl,
  //       child: PriceCard(
  //         name: name,
  //         symbol: symbol,
  //         price: price,
  //         changePercent: changePercent,
  //         changeValue: changeValue,
  //         unit: unit,
  //         useSplineSansForName: useSplineSansForName,
  //         isWidget: true, // Use smaller text for widget
  //       ),
  //     ),
  //     key: 'priceCardImage',
  //     logicalSize: const Size(150, 150),
  //     pixelRatio: MediaQuery.of(context).devicePixelRatio,
  //   );

  //   if (isPinned) {
  //     await Future.delayed(const Duration(seconds: 1));
  //     // Update existing widget
  //     await HomeWidget.updateWidget(androidName: 'PriceCardWidgetProvider');
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           'ویجت به روز شد',
  //           style: TextStyle(
  //             fontFamily: 'Ravi',
  //             fontWeight: FontWeight.w500,
  //             fontSize: 18.rt,
  //           ),
  //         ),
  //         backgroundColor: Theme.of(context).colorScheme.inverseSurface,
  //       ),
  //     );
  //   } else {
  //     // Request to pin a new widget
  //     final success =
  //         await widgetChannel.invokeMethod<bool>('requestPinWidget') ?? false;
  //     if (!success) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text(
  //             'قادر به پین کردن ویجت نیستم',
  //             style: TextStyle(
  //               fontFamily: 'Ravi',
  //               fontWeight: FontWeight.w500,
  //               fontSize: 18.rt,
  //             ),
  //           ),
  //           backgroundColor: Theme.of(context).colorScheme.inverseSurface,
  //         ),
  //       );
  //     }
  //   }
  // }

  static Widget iconForSymbol(
    String symbol,
    ThemeData theme, {
    double? size,
    double? width,
    double? height,
  }) {
    final h = height ?? 43;
    final w = width ?? 43;
    final s = size ?? 24;

    // Currency country codes
    final currencyFlags = {
      'USD': 'US',
      // 'EUR': 'EU',
      'GBP': 'GB',
      'AED': 'AE',
      'JPY': 'JP',
      'CNY': 'CN',
      'TRY': 'TR',
      'SAR': 'SA',
      'CHF': 'CH',
      'INR': 'IN',
      'PKR': 'PK',
      'IQD': 'IQ',
      'SYP': 'SY',
      'SEK': 'SE',
      'QAR': 'QA',
      'OMR': 'OM',
      'BHD': 'BH',
      'AFN': 'AF',
      'MYR': 'MY',
      'THB': 'TH',
      'RUB': 'RU',
      'AZN': 'AZ',
      'AMD': 'AM',
      'GEL': 'GE',
      'KWD': 'KW',
      'AUD': 'AU',
      'CAD': 'CA',
    };

    // Check if it's a currency with a country flag
    if (currencyFlags.containsKey(symbol)) {
      return Container(
        height: h,
        width: w,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        clipBehavior: Clip.antiAlias,
        child: Flag.fromString(
          currencyFlags[symbol]!,
          width: w,
          height: h,
          flagSize: .size_1x1,
        ),
      );
    }

    // Gold items
    if (symbol.startsWith('EUR') || symbol == 'EUR') {
      return Container(
        height: h,
        width: w,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        clipBehavior: Clip.antiAlias,
        child: SvgPicture.asset('assets/Flag_of_Europe.svg', fit: BoxFit.cover),
      );
    }

    // Coins
    // if (symbol.startsWith('IR_COIN')) {
    //   return Icon(LucideIcons.circleDollarSign, color: Colors.amber, size: s);
    // }

    switch (symbol) {
      case 'IR_GOLD_18K':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/tala-18.svg'),
        );
      case 'IR_GOLD_24K':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/tala-24.svg'),
        );
      case 'IR_GOLD_MELTED':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/tala-ab-shode.svg'),
        );
      case 'XAUUSD':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/tala-ons.svg'),
        );
      case 'IR_COIN_1G':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/sekeh-1grm.svg'),
        );
      case 'IR_COIN_QUARTER':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/sekeh-rob.svg'),
        );
      case 'IR_COIN_HALF':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/sekeh-nim.svg'),
        );
      case 'IR_COIN_EMAMI':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/sekeh-emami.svg'),
        );
      case 'IR_COIN_BAHAR':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: SvgPicture.asset('assets/sekeh-tamam.svg'),
        );
    }

    // Tether
    if (symbol == 'USDT_IRT' || symbol == 'USDT') {
      return Container(
        height: h,
        width: w,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        clipBehavior: Clip.antiAlias,
        child: SvgPicture.asset('assets/tether.svg', fit: BoxFit.cover),
      );
    }

    // Popular cryptocurrencies
    switch (symbol) {
      case 'BTC':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset('assets/bitcoin.svg', fit: BoxFit.cover),
        );
      case 'ETH':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset('assets/ethereum-eth.svg', fit: BoxFit.cover),
        );
      case 'XRP':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset(
            'assets/xrp-symbol-black.svg',
            fit: BoxFit.cover,
            colorFilter: .mode(theme.colorScheme.onSurface, .srcATop),
          ),
        );
      case 'BNB':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset('assets/binance-logo.svg', fit: BoxFit.cover),
        );
      case 'SOL':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset('assets/solana.svg', fit: BoxFit.cover),
        );
      case 'USDC':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset(
            'assets/usd-coin-usdc-logo.svg',
            fit: BoxFit.cover,
          ),
        );
      case 'DOGE':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset('assets/dogecoin.svg', fit: BoxFit.cover),
        );
      case 'ADA':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset('assets/cardano.svg', fit: BoxFit.cover),
        );
      case 'TRX':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Image.asset('assets/Tron TRX Icon.png', fit: BoxFit.cover),
        );
      case 'LINK':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/chainlink-link-logo.png',
            fit: BoxFit.cover,
          ),
        );
      case 'AVAX':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset(
            'assets/avalanche-avax-logo.svg',
            fit: BoxFit.cover,
          ),
        );
      case 'XLM':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset(
            'assets/stellar-xlm-logo.svg',
            fit: BoxFit.cover,
            colorFilter: .mode(theme.colorScheme.onSurface, .srcATop),
          ),
        );
      case 'SHIB':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/shiba-inu-shib-logo.png',
            fit: BoxFit.cover,
          ),
        );
      case 'DOT':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/polkadot-new-dot-logo.png',
            fit: BoxFit.cover,
          ),
        );
      case 'LTC':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset(
            'assets/litecoin-ltc-logo.svg',
            fit: BoxFit.cover,
          ),
        );
      case 'FIL':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Image.asset('assets/filecoin-fil-logo.png', fit: BoxFit.cover),
        );
      case 'UNI':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Image.asset('assets/uniswap-uni-logo.png', fit: BoxFit.cover),
        );
      case 'ATOM':
        return Container(
          height: h,
          width: w,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Image.asset('assets/cosmos-atom-logo.png', fit: BoxFit.cover),
        );
    }

    // Default icon for other symbols
    return Icon(
      LucideIcons.badgeDollarSign,
      color: theme.colorScheme.primary,
      size: s,
    );
  }
}
