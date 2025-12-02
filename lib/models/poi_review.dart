class PoiReview {
  final String id;
  final String poiId;
  final String userId;
  final String userName;
  final double rating; // 1-5
  final String comment;
  final DateTime createdAt;
  final List<String> images; // Optional review images

  PoiReview({
    required this.id,
    required this.poiId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.images = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'poiId': poiId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'images': images,
    };
  }

  factory PoiReview.fromJson(Map<String, dynamic> json) {
    return PoiReview(
      id: json['id'] as String,
      poiId: json['poiId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      images: (json['images'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  // Helper to get relative time (e.g., "2 روز پیش")
  String getRelativeTime() {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ماه پیش';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} روز پیش';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ساعت پیش';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} دقیقه پیش';
    } else {
      return 'همین الان';
    }
  }
}
