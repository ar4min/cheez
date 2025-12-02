import 'dart:math';
import '../models/trip_plan.dart';

/// سرویس برنامه‌ریزی سفر با هوش مصنوعی
/// این سرویس درخواست‌های سفر کاربر را دریافت کرده و برنامه سفر کامل تولید می‌کند
class TripPlanningService {
  final Random _random = Random();

  /// تولید برنامه سفر بر اساس درخواست کاربر
  Future<TripPlan> generateTripPlan(TripRequest request) async {
    // شبیه‌سازی تاخیر شبکه
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!request.isComplete) {
      throw Exception('اطلاعات درخواست کامل نیست');
    }

    // محاسبه تاریخ‌های سفر
    final startDate = DateTime.now().add(const Duration(days: 7));
    final endDate = startDate.add(Duration(days: request.numberOfDays! - 1));

    // تولید برنامه روزانه
    final dayPlans = <DayPlan>[];
    for (int day = 1; day <= request.numberOfDays!; day++) {
      dayPlans.add(_generateDayPlan(day, request));
    }

    // تولید اطلاعات هواشناسی
    final weatherInfo = _generateWeatherInfo(
      request.destination!,
      request.weatherPreference,
      request.numberOfDays!,
    );

    // تولید توصیه‌ها
    final recommendations = _generateRecommendations(request);

    return TripPlan(
      id: 'trip_${DateTime.now().millisecondsSinceEpoch}',
      destination: request.destination!,
      startDate: startDate,
      endDate: endDate,
      numberOfDays: request.numberOfDays!,
      dayPlans: dayPlans,
      weatherInfo: weatherInfo,
      recommendations: recommendations,
      createdAt: DateTime.now(),
    );
  }

  /// تولید برنامه یک روز
  DayPlan _generateDayPlan(int dayNumber, TripRequest request) {
    final activities = <Activity>[];
    final isFirstDay = dayNumber == 1;
    final isLastDay = dayNumber == request.numberOfDays!;

    // صبحانه
    activities.add(_generateBreakfastActivity(request));

    // فعالیت صبح
    if (!isFirstDay) {
      activities.add(_generateMorningActivity(request, dayNumber));
    }

    // ناهار
    activities.add(_generateLunchActivity(request));

    // فعالیت بعدازظهر
    activities.add(_generateAfternoonActivity(request, dayNumber));

    // استراحت
    if (dayNumber % 2 == 0) {
      // هر روز زوج استراحت
      activities.add(Activity(
        time: '16:30',
        title: 'زمان استراحت',
        description: 'استراحت در هتل یا کافه',
        location: request.destination!,
        category: 'استراحت',
        icon: 'hotel',
      ));
    }

    // شام
    activities.add(_generateDinnerActivity(request));

    // فعالیت شب (فقط برای روزهای خاص)
    if (!isLastDay && dayNumber % 3 != 0) {
      activities.add(_generateEveningActivity(request, dayNumber));
    }

    return DayPlan(
      dayNumber: dayNumber,
      title: _generateDayTitle(dayNumber, request),
      activities: activities,
      notes: _generateDayNotes(dayNumber, request),
    );
  }

  /// تولید فعالیت صبحانه
  Activity _generateBreakfastActivity(TripRequest request) {
    final isTraditional = request.foodPreferences?.contains('سنتی') ?? false;
    final isFastFood = request.foodPreferences?.contains('فست‌فود') ?? false;
    final isLocal = request.foodPreferences?.contains('غذاهای محلی') ?? false;

    String title;
    String description;
    double cost;

    if (isTraditional || isLocal) {
      title = 'صبحانه سنتی محلی';
      description = 'صبحانه اصیل ${request.destination} با نان تازه و عسل محلی';
      cost = _calculateCost(request.budget, 150000, 250000);
    } else if (isFastFood) {
      title = 'صبحانه سریع';
      description = 'صبحانه کانتیننتال در کافه';
      cost = _calculateCost(request.budget, 100000, 180000);
    } else {
      title = 'صبحانه در رستوران';
      description = 'صبحانه متنوع در رستوران هتل';
      cost = _calculateCost(request.budget, 120000, 220000);
    }

    return Activity(
      time: '08:00',
      title: title,
      description: description,
      location: request.destination!,
      category: 'صبحانه',
      icon: 'restaurant',
      estimatedCost: cost,
    );
  }

  /// تولید فعالیت صبح
  Activity _generateMorningActivity(TripRequest request, int dayNumber) {
    final interests = request.interests ?? [];
    final preference = request.preferences ?? '';

    if (interests.contains('تاریخ') || preference.contains('تاریخی')) {
      return Activity(
        time: '09:30',
        title: 'بازدید از بنای تاریخی',
        description: 'گشت در مکان‌های تاریخی و موزه‌های ${request.destination}',
        location: request.destination!,
        category: 'دیدن جاذبه',
        icon: 'museum',
        estimatedCost: _calculateCost(request.budget, 50000, 150000),
      );
    }

    if (interests.contains('طبیعت') || preference.contains('کوهستان')) {
      return Activity(
        time: '09:00',
        title: 'پیاده‌روی در طبیعت',
        description: 'قدم زدن در مسیرهای طبیعی و کوهستانی',
        location: request.destination!,
        category: 'دیدن جاذبه',
        icon: 'terrain',
        estimatedCost: _calculateCost(request.budget, 30000, 100000),
      );
    }

    if (preference.contains('ساحل')) {
      return Activity(
        time: '09:30',
        title: 'گشت در ساحل',
        description: 'قدم زدن کنار دریا و تماشای منظره',
        location: request.destination!,
        category: 'دیدن جاذبه',
        icon: 'beach_access',
        estimatedCost: _calculateCost(request.budget, 20000, 80000),
      );
    }

    // پیش‌فرض: گشت شهری
    return Activity(
      time: '09:30',
      title: 'گشت در مرکز شهر',
      description: 'بازدید از مناطق اصلی و پر جنب‌وجوش ${request.destination}',
      location: request.destination!,
      category: 'دیدن جاذبه',
      icon: 'location_city',
      estimatedCost: _calculateCost(request.budget, 40000, 120000),
    );
  }

  /// تولید فعالیت ناهار
  Activity _generateLunchActivity(TripRequest request) {
    final isTraditional = request.foodPreferences?.contains('سنتی') ?? false;
    final isFastFood = request.foodPreferences?.contains('فست‌فود') ?? false;
    final isLocal = request.foodPreferences?.contains('غذاهای محلی') ?? false;

    String title;
    String description;
    double cost;

    if (isTraditional || isLocal) {
      title = 'ناهار سنتی';
      description = 'تجربه طعم اصیل غذاهای محلی ${request.destination}';
      cost = _calculateCost(request.budget, 200000, 400000);
    } else if (isFastFood) {
      title = 'ناهار سریع';
      description = 'غذای سریع و راحت';
      cost = _calculateCost(request.budget, 120000, 220000);
    } else {
      title = 'ناهار در رستوران';
      description = 'ناهار با منوی متنوع';
      cost = _calculateCost(request.budget, 180000, 350000);
    }

    return Activity(
      time: '13:00',
      title: title,
      description: description,
      location: request.destination!,
      category: 'ناهار',
      icon: 'restaurant_menu',
      estimatedCost: cost,
    );
  }

  /// تولید فعالیت بعدازظهر
  Activity _generateAfternoonActivity(TripRequest request, int dayNumber) {
    final interests = request.interests ?? [];

    if (interests.contains('خرید')) {
      return Activity(
        time: '15:00',
        title: 'خرید سوغات',
        description: 'بازدید از بازار محلی و خرید سوغاتی‌های ${request.destination}',
        location: request.destination!,
        category: 'دیدن جاذبه',
        icon: 'shopping_bag',
        estimatedCost: _calculateCost(request.budget, 100000, 500000),
      );
    }

    if (interests.contains('ورزش')) {
      return Activity(
        time: '15:30',
        title: 'فعالیت ورزشی',
        description: 'تجربه ورزش‌های محلی یا فعالیت‌های هیجان‌انگیز',
        location: request.destination!,
        category: 'دیدن جاذبه',
        icon: 'sports',
        estimatedCost: _calculateCost(request.budget, 150000, 300000),
      );
    }

    if (interests.contains('غذا')) {
      return Activity(
        time: '15:00',
        title: 'تجربه خوراکی‌های محلی',
        description: 'امتحان کردن غذاها و شیرینی‌های معروف منطقه',
        location: request.destination!,
        category: 'دیدن جاذبه',
        icon: 'restaurant',
        estimatedCost: _calculateCost(request.budget, 80000, 200000),
      );
    }

    // پیش‌فرض: بازدید از جاذبه
    return Activity(
      time: '15:00',
      title: 'بازدید از جاذبه گردشگری',
      description: 'دیدن مکان‌های دیدنی و عکاسی',
      location: request.destination!,
      category: 'دیدن جاذبه',
      icon: 'photo_camera',
      estimatedCost: _calculateCost(request.budget, 60000, 180000),
    );
  }

  /// تولید فعالیت شام
  Activity _generateDinnerActivity(TripRequest request) {
    final isTraditional = request.foodPreferences?.contains('سنتی') ?? false;
    final budget = request.budget ?? 'متوسط';

    String title;
    String description;
    double cost;

    if (budget == 'لوکس') {
      title = 'شام در رستوران لوکس';
      description = 'تجربه غذای درجه یک با منظره‌ای زیبا';
      cost = _calculateCost(request.budget, 400000, 800000);
    } else if (isTraditional) {
      title = 'شام سنتی';
      description = 'شام خانوادگی با غذاهای محلی';
      cost = _calculateCost(request.budget, 180000, 350000);
    } else {
      title = 'شام در رستوران';
      description = 'شام راحت با منوی متنوع';
      cost = _calculateCost(request.budget, 200000, 400000);
    }

    return Activity(
      time: '20:00',
      title: title,
      description: description,
      location: request.destination!,
      category: 'شام',
      icon: 'dinner_dining',
      estimatedCost: cost,
    );
  }

  /// تولید فعالیت شب
  Activity _generateEveningActivity(TripRequest request, int dayNumber) {
    final preference = request.preferences ?? '';

    if (preference.contains('شهری')) {
      return Activity(
        time: '21:30',
        title: 'گشت شبانه شهر',
        description: 'تماشای شهر در شب و فضای شبانه',
        location: request.destination!,
        category: 'دیدن جاذبه',
        icon: 'nightlife',
        estimatedCost: _calculateCost(request.budget, 50000, 150000),
      );
    }

    return Activity(
      time: '21:30',
      title: 'استراحت و آماده شدن',
      description: 'بازگشت به هتل و استراحت برای روز بعد',
      location: request.destination!,
      category: 'استراحت',
      icon: 'hotel',
    );
  }

  /// محاسبه هزینه بر اساس بودجه
  double _calculateCost(String? budget, double baseMin, double baseMax) {
    final rand = baseMin + _random.nextDouble() * (baseMax - baseMin);

    switch (budget) {
      case 'اقتصادی':
        return rand * 0.7;
      case 'لوکس':
        return rand * 1.5;
      case 'متوسط':
      default:
        return rand;
    }
  }

  /// تولید عنوان روز
  String _generateDayTitle(int dayNumber, TripRequest request) {
    if (dayNumber == 1) {
      return 'ورود و آشنایی با ${request.destination}';
    }
    if (dayNumber == request.numberOfDays) {
      return 'آخرین روز و بازگشت';
    }

    final interests = request.interests ?? [];
    final preference = request.preferences ?? '';

    if (dayNumber == 2) {
      if (interests.contains('تاریخ') || preference.contains('تاریخی')) {
        return 'کاوش در تاریخ و فرهنگ';
      }
      if (interests.contains('طبیعت') || preference.contains('کوهستان')) {
        return 'سفر به دل طبیعت';
      }
      if (preference.contains('ساحل')) {
        return 'روز کنار دریا';
      }
    }

    if (dayNumber == 3) {
      if (interests.contains('خرید')) {
        return 'خرید و سوغات';
      }
      if (interests.contains('غذا')) {
        return 'تجربه طعم‌های محلی';
      }
    }

    return 'روز $dayNumber - ادامه گشت و گذار';
  }

  /// تولید یادداشت روز
  String _generateDayNotes(int dayNumber, TripRequest request) {
    if (dayNumber == 1) {
      return 'لطفاً زودتر از موعد به فرودگاه بروید. پس از ورود، ابتدا در هتل استراحت کنید.';
    }
    if (dayNumber == request.numberOfDays) {
      return 'فراموش نکنید که پرواز بازگشت را چک کنید. برای رسیدن به فرودگاه حداقل 3 ساعت وقت در نظر بگیرید.';
    }

    final notes = <String>[
      'کفش راحت برای پیاده‌روی به همراه داشته باشید.',
      'آب و میان‌وعده برای طول روز فراموش نشود.',
      'دوربین یا گوشی را شارژ کنید تا لحظات خوب را ثبت کنید.',
      'پول نقد کافی به همراه داشته باشید.',
      'از آب و هوای روز مطلع شوید و لباس مناسب بپوشید.',
    ];

    return notes[_random.nextInt(notes.length)];
  }

  /// تولید اطلاعات هواشناسی
  String _generateWeatherInfo(String destination, String? weatherPref, int days) {
    final temps = <String>[];
    final conditions = <String>[];

    for (int i = 0; i < days; i++) {
      int temp;
      String condition;

      switch (weatherPref) {
        case 'گرم':
          temp = 28 + _random.nextInt(10);
          condition = _random.nextBool() ? 'آفتابی' : 'کمی ابری';
          break;
        case 'سرد':
          temp = 5 + _random.nextInt(10);
          condition = _random.nextBool() ? 'ابری' : 'احتمال بارش';
          break;
        case 'معتدل':
        default:
          temp = 18 + _random.nextInt(10);
          condition = _random.nextBool() ? 'آفتابی' : 'کمی ابری';
      }

      temps.add('$temp°C');
      conditions.add(condition);
    }

    return 'پیش‌بینی هوا برای $destination:\n' +
        List.generate(days, (i) => 'روز ${i + 1}: ${temps[i]} - ${conditions[i]}')
            .join('\n');
  }

  /// تولید توصیه‌ها
  List<String> _generateRecommendations(TripRequest request) {
    final recommendations = <String>[];
    final budget = request.budget ?? 'متوسط';
    final interests = request.interests ?? [];

    // توصیه بودجه
    if (budget == 'اقتصادی') {
      recommendations.add(
        'برای صرفه‌جویی، از وسایل حمل‌ونقل عمومی استفاده کنید و از رستوران‌های محلی بازدید کنید.',
      );
    } else if (budget == 'لوکس') {
      recommendations.add(
        'برای تجربه‌ای لوکس، پیشنهاد می‌کنیم از خدمات راهنمای خصوصی و رستوران‌های پنج ستاره استفاده کنید.',
      );
    }

    // توصیه علاقه‌مندی
    if (interests.contains('تاریخ')) {
      recommendations.add(
        'حتماً از موزه‌ها و بناهای تاریخی با راهنما بازدید کنید تا بیشتر بدانید.',
      );
    }

    if (interests.contains('غذا')) {
      recommendations.add(
        'سعی کنید از غذاهای خیابانی و بازارهای محلی هم تجربه کنید، نه فقط رستوران‌ها.',
      );
    }

    if (interests.contains('طبیعت')) {
      recommendations.add(
        'لباس و کفش مناسب کوهنوردی به همراه داشته باشید. کیت کمک‌های اولیه فراموش نشود.',
      );
    }

    // توصیه عمومی
    recommendations.add(
      'بیمه مسافرتی تهیه کنید و مدارک مهم را کپی بگیرید.',
    );

    recommendations.add(
      'شماره تماس اورژانس و سفارت را ذخیره کنید.',
    );

    recommendations.add(
      'از ${request.destination} با مردم محلی گپ بزنید - بهترین توصیه‌ها را آن‌ها می‌دهند!',
    );

    return recommendations;
  }

  /// جستجوی پلن‌های سفر ذخیره شده (برای آینده - فعلاً خالی)
  Future<List<TripPlan>> getSavedTripPlans() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  /// ذخیره پلن سفر (برای آینده - فعلاً فقط موفقیت برمی‌گرداند)
  Future<bool> saveTripPlan(TripPlan plan) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  /// حذف پلن سفر (برای آینده)
  Future<bool> deleteTripPlan(String planId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }
}
