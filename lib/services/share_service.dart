import 'package:share_plus/share_plus.dart';
import '../models/poi.dart';

class ShareService {
  /// اشتراک‌گذاری یک POI با دوستان
  static Future<void> sharePoi(Poi poi) async {
    final String message = '''
🌟 ${poi.nameFarsi}

📍 ${poi.addressFarsi}

⭐ امتیاز: ${poi.rating}/5
📏 فاصله: ${poi.distance.toStringAsFixed(1)} کیلومتر

💬 ${poi.descriptionFarsi}

🗺️ مشاهده در نقشه:
https://www.google.com/maps/search/?api=1&query=${poi.latitude},${poi.longitude}

📱 ارسال شده از اپلیکیشن نزدیکا
''';

    try {
      await Share.share(
        message,
        subject: '${poi.nameFarsi} - پیشنهاد از نزدیکا',
      );
    } catch (e) {
      throw Exception('خطا در اشتراک‌گذاری: $e');
    }
  }

  /// اشتراک‌گذاری لیستی از POI‌ها (مجموعه)
  static Future<void> sharePoiList(List<Poi> pois, String collectionName) async {
    if (pois.isEmpty) {
      throw Exception('لیست خالی است');
    }

    final StringBuffer message = StringBuffer();
    message.writeln('📌 مجموعه: $collectionName\n');
    message.writeln('${pois.length} مکان پیشنهادی:\n');

    for (int i = 0; i < pois.length; i++) {
      final poi = pois[i];
      message.writeln('${i + 1}. ${poi.nameFarsi}');
      message.writeln('   ⭐ ${poi.rating}/5 | 📏 ${poi.distance.toStringAsFixed(1)} کیلومتر');
      message.writeln('   📍 ${poi.addressFarsi}\n');
    }

    message.writeln('\n📱 ارسال شده از اپلیکیشن نزدیکا');

    try {
      await Share.share(
        message.toString(),
        subject: '$collectionName - مجموعه از نزدیکا',
      );
    } catch (e) {
      throw Exception('خطا در اشتراک‌گذاری: $e');
    }
  }

  /// اشتراک‌گذاری موقعیت فعلی کاربر
  static Future<void> shareLocation(double lat, double lon, String? locationName) async {
    final String message = '''
📍 ${locationName ?? 'موقعیت من'}

🗺️ مشاهده در نقشه:
https://www.google.com/maps/search/?api=1&query=$lat,$lon

📱 ارسال شده از اپلیکیشن نزدیکا
''';

    try {
      await Share.share(
        message,
        subject: 'اشتراک‌گذاری موقعیت - نزدیکا',
      );
    } catch (e) {
      throw Exception('خطا در اشتراک‌گذاری: $e');
    }
  }
}
