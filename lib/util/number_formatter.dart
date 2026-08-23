class NumberFormatter {
  /// Formats a number to a readable format:
  /// - Numbers >= 1,000,000 will be formatted as '1.500M'
  /// - Numbers >= 1,000,000,000 will be formatted as '1.500B'
  /// - Numbers under 10 will keep all decimal places
  /// - Other numbers will have commas as thousand separators
  static String formatPrice(dynamic value) {
    if (value == null) return '0';

    // Parse the value to a number if it's a string
    num numericValue;
    String originalString = '';
    if (value is String) {
      originalString = value;
      numericValue = num.tryParse(value.replaceAll(',', '')) ?? 0;
    } else if (value is num) {
      originalString = value.toString().replaceAll('-', '');
      numericValue = num.tryParse(originalString) ?? 0;
    } else {
      return value.toString();
    }

    // Format based on size
    if (numericValue >= 1000000000) {
      // Billions
      return '${(numericValue / 1000000000).toStringAsFixed(3)}B';
    } else if (numericValue >= 1000000) {
      // Millions
      return '${(numericValue / 1000000).toStringAsFixed(3)}M';
    } else if (numericValue < 10) {
      // Values under 10 dollars - keep all decimal places
      if (value is String && originalString.contains('.')) {
        // Split the number at the decimal point
        List<String> parts = originalString.split('.');
        // Format the integer part with thousand separators
        String integerPart = _addThousandSeparator(parts[0]);
        // Combine with the decimal part
        return '$integerPart.${parts[1]}';
      } else {
        // For numeric values or strings without decimals
        String numStr = numericValue.toString();
        if (numStr.contains('.')) {
          List<String> parts = numStr.split('.');
          String integerPart = _addThousandSeparator(parts[0]);
          return '$integerPart.${parts[1]}';
        } else {
          return _addThousandSeparator(numStr);
        }
      }
    } else {
      // Regular number with thousand separators
      return _addThousandSeparator(numericValue.toInt().toString());
    }
  }

  /// Adds commas as thousand separators
  static String _addThousandSeparator(String number) {
    final pattern = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return number.replaceAllMapped(pattern, (match) => '${match[1]},');
  }
}
