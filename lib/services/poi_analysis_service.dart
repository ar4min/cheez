import '../models/poi.dart';
import '../models/poi_category.dart';

class PoiAnalysisService {
  /// Generate AI-powered analysis for a POI
  static PoiAnalysis analyzePlace(Poi poi) {
    // Mock AI analysis based on POI properties
    final insights = _generateInsights(poi);
    final pros = _generatePros(poi);
    final cons = _generateCons(poi);
    final bestTimeToVisit = _getBestTimeToVisit(poi);
    final crowdLevel = _getCrowdLevel(poi);
    final recommendation = _getRecommendation(poi);

    return PoiAnalysis(
      insights: insights,
      pros: pros,
      cons: cons,
      bestTimeToVisit: bestTimeToVisit,
      crowdLevel: crowdLevel,
      recommendation: recommendation,
    );
  }

  static String _generateInsights(Poi poi) {
    final rating = poi.rating;
    final category = poi.category;

    if (rating >= 4.5) {
      return 'این مکان یکی از محبوب‌ترین ${category.name}های منطقه است با امتیاز عالی $rating. بسیاری از بازدیدکنندگان از کیفیت خدمات و فضای آن راضی بوده‌اند.';
    } else if (rating >= 4.0) {
      return 'این ${category.name} با امتیاز $rating گزینه خوبی برای بازدید است. کیفیت خدمات در سطح مناسبی قرار دارد.';
    } else if (rating >= 3.5) {
      return 'این ${category.name} با امتیاز $rating گزینه متوسطی است. پیشنهاد می‌شود نظرات دیگران را بررسی کنید.';
    } else {
      return 'این ${category.name} امتیاز $rating دارد. ممکن است کیفیت خدمات در سطح مورد انتظار نباشد.';
    }
  }

  static List<String> _generatePros(Poi poi) {
    final pros = <String>[];

    if (poi.rating >= 4.5) {
      pros.add('امتیاز عالی از کاربران');
    }

    if (poi.distance < 1.0) {
      pros.add('فاصله بسیار کم (کمتر از ۱ کیلومتر)');
    } else if (poi.distance < 3.0) {
      pros.add('موقعیت مناسب و نزدیک');
    }

    switch (poi.category) {
      case PoiCategory.cinema:
        pros.add('امکانات سینمایی مدرن');
        if (poi.rating >= 4.0) pros.add('کیفیت صدا و تصویر عالی');
        break;
      case PoiCategory.cafe:
        pros.add('فضای دنج و آرام');
        if (poi.rating >= 4.0) pros.add('کیفیت نوشیدنی‌های عالی');
        break;
      case PoiCategory.restaurant:
        pros.add('تنوع غذایی مناسب');
        if (poi.rating >= 4.0) pros.add('کیفیت غذا و سرویس عالی');
        break;
      case PoiCategory.park:
        pros.add('فضای سبز و طبیعی');
        pros.add('مناسب برای پیاده‌روی');
        break;
      case PoiCategory.viewpoint:
        pros.add('منظره زیبا');
        pros.add('مناسب برای عکاسی');
        break;
      case PoiCategory.other:
        pros.add('امکانات متنوع');
        break;
    }

    if (poi.aiScore >= 0.8) {
      pros.add('پیشنهاد ویژه هوش مصنوعی');
    }

    return pros;
  }

  static List<String> _generateCons(Poi poi) {
    final cons = <String>[];

    if (poi.rating < 4.0) {
      cons.add('امتیاز متوسط کاربران');
    }

    if (poi.distance > 5.0) {
      cons.add('فاصله زیاد (بیش از ۵ کیلومتر)');
    } else if (poi.distance > 3.0) {
      cons.add('فاصله نسبتاً زیاد');
    }

    if (poi.phone == '-') {
      cons.add('شماره تماس در دسترس نیست');
    }

    // Random potential cons based on category
    switch (poi.category) {
      case PoiCategory.cafe:
      case PoiCategory.restaurant:
        if (poi.id.hashCode % 3 == 0) {
          cons.add('احتمال شلوغی در ساعات اوج');
        }
        break;
      case PoiCategory.park:
        cons.add('امکانات محدود در هوای بارانی');
        break;
      default:
        break;
    }

    if (cons.isEmpty) {
      cons.add('مشکل خاصی گزارش نشده');
    }

    return cons;
  }

  static String _getBestTimeToVisit(Poi poi) {
    switch (poi.category) {
      case PoiCategory.cinema:
        return 'عصرها و شب‌ها (۱۸-۲۲)';
      case PoiCategory.cafe:
        return 'بعدازظهرها (۱۵-۱۹)';
      case PoiCategory.restaurant:
        if (poi.nameFarsi.contains('سنتی')) {
          return 'ناهار و شام (۱۲-۱۴ و ۱۹-۲۲)';
        }
        return 'ناهار و شام (۱۲-۱۵ و ۱۹-۲۳)';
      case PoiCategory.park:
        return 'صبح زود و عصر (۷-۹ و ۱۷-۱۹)';
      case PoiCategory.viewpoint:
        return 'غروب آفتاب (۱۷-۱۹)';
      case PoiCategory.other:
        return 'طبق ساعات کاری';
    }
  }

  static String _getCrowdLevel(Poi poi) {
    if (poi.rating >= 4.5) {
      return 'شلوغ (محبوبیت بالا)';
    } else if (poi.rating >= 4.0) {
      return 'متوسط';
    } else {
      return 'آرام';
    }
  }

  static String _getRecommendation(Poi poi) {
    if (poi.rating >= 4.5 && poi.distance < 2.0) {
      return 'بسیار پیشنهاد می‌شود! این مکان با امتیاز عالی و فاصله کم، گزینه‌ای ایده‌آل است.';
    } else if (poi.rating >= 4.0 && poi.distance < 3.0) {
      return 'پیشنهاد می‌شود. این مکان ترکیب خوبی از کیفیت و نزدیکی دارد.';
    } else if (poi.rating >= 4.0) {
      return 'گزینه خوب. اگر مسافت برایتان مشکلی نیست، ارزش بازدید دارد.';
    } else if (poi.distance < 1.0) {
      return 'اگر به دنبال نزدیک‌ترین گزینه هستید، مناسب است.';
    } else {
      return 'گزینه‌های بهتری در منطقه وجود دارد.';
    }
  }
}

class PoiAnalysis {
  final String insights;
  final List<String> pros;
  final List<String> cons;
  final String bestTimeToVisit;
  final String crowdLevel;
  final String recommendation;

  PoiAnalysis({
    required this.insights,
    required this.pros,
    required this.cons,
    required this.bestTimeToVisit,
    required this.crowdLevel,
    required this.recommendation,
  });
}
