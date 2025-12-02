import '../models/chat_message.dart';
import '../models/poi.dart';
import '../models/poi_category.dart';
import 'mock_data.dart';

class AiChatService {
  // پردازش پیام کاربر و تولید پاسخ هوشمند
  Future<ChatMessage> processUserMessage(
    String userMessage,
    double userLat,
    double userLon,
  ) async {
    // شبیه‌سازی تاخیر شبکه
    await Future.delayed(const Duration(seconds: 2));

    // تحلیل پیام و استخراج کلمات کلیدی
    final analysis = _analyzeMessage(userMessage);

    // پیدا کردن POI های مناسب
    List<Poi> suggestions = _findMatchingPois(
      analysis,
      userLat,
      userLon,
    );

    // تولید پاسخ متنی
    final responseText = _generateResponse(
      analysis,
      suggestions,
      userLat,
      userLon,
    );

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: responseText,
      type: MessageType.ai,
      timestamp: DateTime.now(),
      suggestions: suggestions.isEmpty ? null : suggestions,
    );
  }

  // تحلیل پیام کاربر
  Map<String, dynamic> _analyzeMessage(String message) {
    final lowerMessage = message.toLowerCase();

    // شناسایی دسته‌بندی
    PoiCategory? category;
    if (_containsAny(lowerMessage, [
      'سینما',
      'فیلم',
      'movie',
      'cinema',
      'سالن',
      'film'
    ])) {
      category = PoiCategory.cinema;
    } else if (_containsAny(lowerMessage, [
      'کافه',
      'قهوه',
      'cafe',
      'coffee',
      'کافی',
      'نوشیدنی'
    ])) {
      category = PoiCategory.cafe;
    } else if (_containsAny(lowerMessage, [
      'رستوران',
      'غذا',
      'restaurant',
      'غذای',
      'ناهار',
      'شام',
      'خوردن',
      'بخوریم',
      'سنتی',
      'ایرانی',
      'کباب'
    ])) {
      category = PoiCategory.restaurant;
    } else if (_containsAny(lowerMessage, [
      'پارک',
      'park',
      'سبز',
      'طبیعت',
      'قدم',
      'پیاده',
      'ورزش'
    ])) {
      category = PoiCategory.park;
    } else if (_containsAny(lowerMessage, [
      'دیدنی',
      'منظره',
      'viewpoint',
      'طبیعت',
      'کوه',
      'بام',
      'برج',
      'ارتفاع',
      'view'
    ])) {
      category = PoiCategory.viewpoint;
    }

    // شناسایی کیفیت‌ها
    bool wantTraditional = _containsAny(lowerMessage, [
      'سنتی',
      'ایرانی',
      'قدیمی',
      'traditional',
      'محلی'
    ]);

    bool wantModern = _containsAny(lowerMessage, [
      'مدرن',
      'modern',
      'جدید',
      'شیک',
      'لوکس'
    ]);

    bool withPartner = _containsAny(lowerMessage, [
      'همسر',
      'دوست',
      'خانواده',
      'همراه',
      'دونفره',
      'باهم',
      'زوج'
    ]);

    bool wantQuiet = _containsAny(lowerMessage, [
      'آروم',
      'ساکت',
      'quiet',
      'هادی',
      'peaceful'
    ]);

    bool wantNearby = _containsAny(lowerMessage, [
      'نزدیک',
      'nearby',
      'close',
      'دور نباشه',
      'نزدیکی'
    ]);

    // شناسایی فعالیت‌ها
    bool wantEating = _containsAny(lowerMessage, [
      'غذا',
      'خوردن',
      'بخوریم',
      'ناهار',
      'شام',
      'صبحانه'
    ]);

    bool wantViewing = _containsAny(lowerMessage, [
      'دیدن',
      'ببینم',
      'منظره',
      'view',
      'تماشا'
    ]);

    bool wantRelaxing = _containsAny(lowerMessage, [
      'استراحت',
      'relax',
      'آرامش',
      'نشستن'
    ]);

    return {
      'category': category,
      'wantTraditional': wantTraditional,
      'wantModern': wantModern,
      'withPartner': withPartner,
      'wantQuiet': wantQuiet,
      'wantNearby': wantNearby,
      'wantEating': wantEating,
      'wantViewing': wantViewing,
      'wantRelaxing': wantRelaxing,
    };
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  // پیدا کردن POI های مناسب
  List<Poi> _findMatchingPois(
    Map<String, dynamic> analysis,
    double userLat,
    double userLon,
  ) {
    List<Poi> allPois = MockData.getPois();
    List<Poi> matches = [];

    for (var poi in allPois) {
      double score = 0.0;
      final distance = poi.distanceFromLocation(userLat, userLon);

      // امتیاز دسته‌بندی (مهم‌ترین فاکتور)
      if (analysis['category'] != null &&
          poi.category == analysis['category']) {
        score += 50;
      } else if (analysis['category'] == null) {
        // اگر دسته‌بندی مشخص نبود، همه را در نظر بگیر
        score += 10;
      }

      // امتیاز سنتی بودن
      if (analysis['wantTraditional'] == true) {
        if (poi.descriptionFarsi.contains('سنتی') ||
            poi.descriptionFarsi.contains('تاریخی')) {
          score += 20;
        }
      }

      // امتیاز مدرن بودن
      if (analysis['wantModern'] == true) {
        if (poi.descriptionFarsi.contains('مدرن') ||
            poi.descriptionFarsi.contains('جدید')) {
          score += 20;
        }
      }

      // امتیاز نزدیک بودن
      if (analysis['wantNearby'] == true) {
        if (distance < 5) {
          score += 30;
        } else if (distance < 10) {
          score += 15;
        }
      } else {
        // فاصله همیشه مهم است
        if (distance < 10) {
          score += 10;
        }
      }

      // امتیاز AI اصلی
      score += poi.aiScore * 20;

      // امتیاز رتبه
      score += poi.rating * 5;

      if (score > 20) {
        // فقط POI های با امتیاز بالا
        matches.add(poi);
      }
    }

    // مرتب‌سازی بر اساس امتیاز و فاصله
    matches.sort((a, b) {
      final distA = a.distanceFromLocation(userLat, userLon);
      final distB = b.distanceFromLocation(userLat, userLon);

      // ترکیب امتیاز AI و فاصله
      final scoreA = a.aiScore * 10 - (distA * 0.5);
      final scoreB = b.aiScore * 10 - (distB * 0.5);

      return scoreB.compareTo(scoreA);
    });

    // برگرداندن 5 پیشنهاد برتر
    return matches.take(5).toList();
  }

  // تولید پاسخ متنی
  String _generateResponse(
    Map<String, dynamic> analysis,
    List<Poi> suggestions,
    double userLat,
    double userLon,
  ) {
    if (suggestions.isEmpty) {
      return 'متأسفانه مکان مناسبی برای درخواست شما پیدا نکردم. می‌توانید جستجوی دیگری امتحان کنید.';
    }

    String response = '';

    // سلام شخصی‌سازی شده
    if (analysis['withPartner'] == true) {
      response += 'چند پیشنهاد عالی برای شما و همراهتان:\n\n';
    } else {
      response += 'بهترین پیشنهادات برای شما:\n\n';
    }

    // توضیح هر POI
    for (int i = 0; i < suggestions.length; i++) {
      final poi = suggestions[i];
      final distance = poi.distanceFromLocation(userLat, userLon);
      final distanceText = distance < 1
          ? '${(distance * 1000).toInt()} متر'
          : '${distance.toStringAsFixed(1)} کیلومتر';

      response += '${i + 1}. ${poi.nameFarsi}\n';

      // توضیح ویژگی‌ها
      if (analysis['wantTraditional'] == true &&
          poi.descriptionFarsi.contains('سنتی')) {
        response += '   ✓ فضای سنتی و اصیل\n';
      }

      if (analysis['wantModern'] == true &&
          poi.descriptionFarsi.contains('مدرن')) {
        response += '   ✓ محیط مدرن و شیک\n';
      }

      // فاصله
      response += '   📍 فاصله: $distanceText از شما\n';

      // امتیاز
      response += '   ⭐ امتیاز: ${poi.rating.toStringAsFixed(1)}\n';

      // ساعت کاری
      if (poi.hours.isNotEmpty) {
        response += '   🕐 ${poi.hours}\n';
      }

      response += '\n';
    }

    // پیام پایانی
    if (analysis['category'] == PoiCategory.restaurant) {
      response += 'نوش جان! 🍽️';
    } else if (analysis['category'] == PoiCategory.cafe) {
      response += 'وقت خوشی داشته باشید! ☕';
    } else if (analysis['category'] == PoiCategory.cinema) {
      response += 'تماشای خوبی داشته باشید! 🎬';
    } else if (analysis['category'] == PoiCategory.park) {
      response += 'گردش خوبی داشته باشید! 🌳';
    } else if (analysis['category'] == PoiCategory.viewpoint) {
      response += 'منظره‌ی زیبایی در انتظارتونه! 🏔️';
    } else {
      response += 'امیدوارم از انتخابتان لذت ببرید! 😊';
    }

    return response;
  }

  // پیام خوش‌آمدگویی
  ChatMessage getGreetingMessage() {
    return ChatMessage(
      id: '0',
      text:
          'سلام! 👋\n\nمن دستیار هوشمند Nearby Explorer هستم. می‌تونم بهتون کمک کنم بهترین مکان‌های اطراف رو پیدا کنید.\n\nبه من بگید چی دنبال می‌گردید. مثلاً:\n• "میخوام با همسرم بریم یه جایی غذای سنتی بخوریم"\n• "یه کافه آروم برای مطالعه می‌خوام"\n• "دنبال پارکی برای قدم زدن هستم"\n\nچطور می‌تونم کمکتون کنم؟ 😊',
      type: MessageType.ai,
      timestamp: DateTime.now(),
    );
  }
}
