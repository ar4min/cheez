import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/nominatim_search_result.dart';

class NominatimService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  /// Search for locations using Nominatim API
  ///
  /// [query] - The search query (e.g., "تهران، میدان آزادی")
  /// [limit] - Maximum number of results to return (default: 5)
  ///
  /// Returns a list of search results
  Future<List<NominatimSearchResult>> searchLocation(
    String query, {
    int limit = 5,
  }) async {
    try {
      final Uri url = Uri.parse(
        '$_baseUrl/search?q=$query&format=json&addressdetails=1&accept-language=fa&limit=$limit',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'NearbyApp/1.0',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((item) => NominatimSearchResult.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to search location: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching location: $e');
    }
  }

  /// Get address from coordinates (Reverse Geocoding)
  ///
  /// [lat] - Latitude
  /// [lon] - Longitude
  ///
  /// Returns the address as a string
  Future<String> reverseGeocode(double lat, double lon) async {
    try {
      final Uri url = Uri.parse(
        '$_baseUrl/reverse?lat=$lat&lon=$lon&format=json&accept-language=fa',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'NearbyApp/1.0',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data['display_name'] ?? 'آدرس نامشخص';
      } else {
        throw Exception('Failed to reverse geocode: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error in reverse geocoding: $e');
    }
  }
}
