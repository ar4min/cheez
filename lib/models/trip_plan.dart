/// مدل برنامه سفر
class TripPlan {
  final String id;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final int numberOfDays;
  final List<DayPlan> dayPlans;
  final String weatherInfo;
  final List<String> recommendations;
  final DateTime createdAt;

  TripPlan({
    required this.id,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.numberOfDays,
    required this.dayPlans,
    required this.weatherInfo,
    required this.recommendations,
    required this.createdAt,
  });
}

/// برنامه یک روز سفر
class DayPlan {
  final int dayNumber;
  final String title;
  final List<Activity> activities;
  final String notes;

  DayPlan({
    required this.dayNumber,
    required this.title,
    required this.activities,
    this.notes = '',
  });
}

/// فعالیت در برنامه سفر
class Activity {
  final String time;
  final String title;
  final String description;
  final String location;
  final String category; // صبحانه، دیدن جاذبه، ناهار، استراحت، شام
  final String? icon;
  final double? estimatedCost;

  Activity({
    required this.time,
    required this.title,
    required this.description,
    required this.location,
    required this.category,
    this.icon,
    this.estimatedCost,
  });
}

/// درخواست برنامه سفر از کاربر
class TripRequest {
  final String? destination;
  final String? preferences; // کوهستان، ساحل، شهری، تاریخی
  final String? weatherPreference; // گرم، سرد، معتدل
  final List<String>? foodPreferences; // سنتی، فست‌فود، غذاهای محلی
  final int? numberOfDays;
  final String? budget; // اقتصادی، متوسط، لوکس
  final List<String>? interests; // طبیعت، تاریخ، غذا، خرید، ورزش

  TripRequest({
    this.destination,
    this.preferences,
    this.weatherPreference,
    this.foodPreferences,
    this.numberOfDays,
    this.budget,
    this.interests,
  });

  bool get isComplete =>
      destination != null &&
      destination!.isNotEmpty &&
      numberOfDays != null &&
      numberOfDays! > 0;
}
