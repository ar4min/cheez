import 'dart:math';

class DistanceService {
  /// محاسبه فاصله بین دو نقطه جغرافیایی (Haversine formula)
  /// برمی‌گرداند: فاصله به کیلومتر
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // کیلومتر

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final double distance = earthRadius * c;

    return distance;
  }

  /// محاسبه زمان تخمینی رسیدن به مقصد
  /// [distance] فاصله به کیلومتر
  /// [mode] نوع حرکت: 'walking', 'driving', 'transit'
  /// برمی‌گرداند: زمان به دقیقه
  static int calculateEstimatedTime(double distance, {String mode = 'driving'}) {
    double speedKmPerHour;

    switch (mode) {
      case 'walking':
        speedKmPerHour = 5.0; // میانگین سرعت پیاده‌روی
        break;
      case 'transit':
        speedKmPerHour = 30.0; // میانگین سرعت حمل‌ونقل عمومی در شهر
        break;
      case 'driving':
      default:
        speedKmPerHour = 40.0; // میانگین سرعت رانندگی در شهر (با احتساب ترافیک)
        break;
    }

    final double timeInHours = distance / speedKmPerHour;
    final int timeInMinutes = (timeInHours * 60).ceil();

    return timeInMinutes;
  }

  /// فرمت کردن زمان به فارسی
  /// مثال: "۱۵ دقیقه"، "۱ ساعت و ۲۰ دقیقه"
  static String formatTime(int minutes) {
    if (minutes < 60) {
      return '$minutes دقیقه';
    } else {
      final int hours = minutes ~/ 60;
      final int remainingMinutes = minutes % 60;
      if (remainingMinutes == 0) {
        return '$hours ساعت';
      } else {
        return '$hours ساعت و $remainingMinutes دقیقه';
      }
    }
  }

  /// فرمت کردن فاصله به فارسی
  /// مثال: "۵۰۰ متر"، "۲.۵ کیلومتر"
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      final int meters = (distanceKm * 1000).round();
      return '$meters متر';
    } else {
      return '${distanceKm.toStringAsFixed(1)} کیلومتر';
    }
  }

  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  /// دریافت اطلاعات کامل مسیر
  /// برمی‌گرداند: Map شامل distance, time, formattedDistance, formattedTime
  static Map<String, dynamic> getRouteInfo(
    double userLat,
    double userLon,
    double destLat,
    double destLon, {
    String mode = 'driving',
  }) {
    final double distance = calculateDistance(userLat, userLon, destLat, destLon);
    final int time = calculateEstimatedTime(distance, mode: mode);

    return {
      'distance': distance,
      'distanceFormatted': formatDistance(distance),
      'time': time,
      'timeFormatted': formatTime(time),
      'mode': mode,
    };
  }
}
