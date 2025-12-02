import 'package:flutter/services.dart';

/// Converts Persian/Arabic digits to English digits
class PersianNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String converted = _convertPersianToEnglish(newValue.text);

    return TextEditingValue(
      text: converted,
      selection: newValue.selection,
    );
  }

  /// Convert Persian and Arabic digits to English
  static String _convertPersianToEnglish(String text) {
    const persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

    String result = text;

    for (int i = 0; i < 10; i++) {
      result = result.replaceAll(persianDigits[i], englishDigits[i]);
      result = result.replaceAll(arabicDigits[i], englishDigits[i]);
    }

    return result;
  }

  /// Helper method to convert any string with Persian/Arabic numbers
  static String convertToEnglish(String text) {
    return _convertPersianToEnglish(text);
  }
}
