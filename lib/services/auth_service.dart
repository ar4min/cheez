import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String _keyPhoneNumber = 'phone_number';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _mockOtp = '1234';

  // Mock OTP sending
  Future<bool> sendOtp(String phoneNumber) async {
    print('🔐 AuthService: sendOtp called with phone: $phoneNumber');
    print('🔐 AuthService: Phone length: ${phoneNumber.length}, starts with 09: ${phoneNumber.startsWith('09')}');

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock: Always succeeds for valid phone numbers
    if (phoneNumber.length >= 11 && phoneNumber.startsWith('09')) {
      print('✅ AuthService: Phone validation passed, returning true');
      return true;
    }
    print('❌ AuthService: Phone validation failed, returning false');
    return false;
  }

  // Mock OTP verification
  Future<User?> verifyOtp(String phoneNumber, String otp) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Check if OTP matches the mock OTP
    if (otp == _mockOtp) {
      // Save user session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPhoneNumber, phoneNumber);
      await prefs.setBool(_keyIsLoggedIn, true);

      return User(
        phoneNumber: phoneNumber,
        createdAt: DateTime.now(),
      );
    }

    return null;
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;

    if (!isLoggedIn) {
      return null;
    }

    final phoneNumber = prefs.getString(_keyPhoneNumber);
    if (phoneNumber == null) {
      return null;
    }

    return User(phoneNumber: phoneNumber);
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPhoneNumber);
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  // Update user category interactions
  Future<void> updateUserInteractions(
      String phoneNumber, Map<dynamic, int> interactions) async {
    // In a real app, this would update the backend
    // For mock, we just store it locally
    final prefs = await SharedPreferences.getInstance();
    final interactionsJson = interactions.map(
      (key, value) => MapEntry(key.toString(), value),
    );
    // Store as JSON string (simplified)
    await prefs.setString(
      'interactions_$phoneNumber',
      interactionsJson.toString(),
    );
  }
}
