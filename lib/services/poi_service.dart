import '../models/poi.dart';
import '../models/poi_category.dart';
import '../models/user.dart';
import 'mock_data.dart';

class PoiService {
  // Get all POIs
  Future<List<Poi>> getAllPois() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return MockData.getPois();
  }

  // Get POI by ID
  Future<Poi?> getPoiById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.getPoiById(id);
  }

  // Get POIs by category
  Future<List<Poi>> getPoisByCategory(PoiCategory category) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.getPoiByCategory(category);
  }

  // Get nearby POIs with AI-based personalization
  Future<List<Poi>> getNearbyPois({
    required double latitude,
    required double longitude,
    PoiCategory? category,
    User? user,
    double radiusKm = 50.0,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    List<Poi> pois = MockData.getPois();

    // Filter by category if specified
    if (category != null) {
      pois = pois.where((poi) => poi.category == category).toList();
    }

    // Filter by radius
    pois = pois.where((poi) {
      final distance = poi.distanceFromLocation(latitude, longitude);
      return distance <= radiusKm;
    }).toList();

    // Apply AI personalization if user is provided
    if (user != null && user.categoryInteractions.isNotEmpty) {
      pois = _applyAiPersonalization(pois, user);
    }

    // Sort by combined score (distance + AI score)
    pois.sort((a, b) {
      final distanceA = a.distanceFromLocation(latitude, longitude);
      final distanceB = b.distanceFromLocation(latitude, longitude);

      // Normalize distance (0-1, where closer = higher score)
      final maxDistance = radiusKm;
      final distanceScoreA = 1 - (distanceA / maxDistance);
      final distanceScoreB = 1 - (distanceB / maxDistance);

      // Combined score: 40% distance + 60% AI score
      final scoreA = (distanceScoreA * 0.4) + (a.aiScore * 0.6);
      final scoreB = (distanceScoreB * 0.4) + (b.aiScore * 0.6);

      return scoreB.compareTo(scoreA);
    });

    return pois;
  }

  // Apply AI personalization based on user interactions
  List<Poi> _applyAiPersonalization(List<Poi> pois, User user) {
    // Calculate total interactions
    int totalInteractions = 0;
    user.categoryInteractions.forEach((_, count) {
      totalInteractions += count;
    });

    if (totalInteractions == 0) {
      return pois;
    }

    // Boost AI score based on user preferences
    return pois.map((poi) {
      final categoryInteractions =
          user.categoryInteractions[poi.category] ?? 0;
      final categoryPreference = categoryInteractions / totalInteractions;

      // Boost AI score by up to 0.3 based on preference
      final boostedScore = poi.aiScore + (categoryPreference * 0.3);
      final clampedScore = boostedScore > 1.0 ? 1.0 : boostedScore;

      return poi.copyWith(aiScore: clampedScore);
    }).toList();
  }

  // Search POIs by name
  Future<List<Poi>> searchPois(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final pois = MockData.getPois();
    final lowerQuery = query.toLowerCase();

    return pois.where((poi) {
      return poi.name.toLowerCase().contains(lowerQuery) ||
          poi.nameFarsi.contains(query);
    }).toList();
  }
}
