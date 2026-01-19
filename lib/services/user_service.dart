import '../models/user_profile.dart';

class UserService {
  // Singleton pattern
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  // Current user cache
  UserProfile? _currentUser;

  // Mock data for development
  UserProfile get mockUser => UserProfile(
    id: 'RFK-8821',
    fullName: 'Carlos Jiménez',
    email: 'carlos.j@rafiki.mx',
    phone: '+52 81 8345 6789',
    assignedZone: 'Monterrey Sur - Ruta A',
    role: 'RECOLECTOR',
    preferences: UserPreferences(
      pushNotifications: false,
      language: 'Español',
      biometricEnabled: true,
    ),
  );

  // Get current user
  Future<UserProfile> getCurrentUser() async {
    if (_currentUser != null) {
      return _currentUser!;
    }

    // TODO: Replace with actual API call
    // final response = await http.get(Uri.parse('$baseUrl/users/me'));
    // _currentUser = UserProfile.fromJson(jsonDecode(response.body));
    
    // For now, return mock data
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network
    _currentUser = mockUser;
    return _currentUser!;
  }

  // Update user profile
  Future<UserProfile> updateProfile(UserProfile profile) async {
    // TODO: Replace with actual API call
    // final response = await http.put(
    //   Uri.parse('$baseUrl/users/${profile.id}'),
    //   body: jsonEncode(profile.toJson()),
    // );
    // _currentUser = UserProfile.fromJson(jsonDecode(response.body));
    
    // For now, just update cache
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network
    _currentUser = profile;
    return _currentUser!;
  }

  // Update preferences
  Future<UserPreferences> updatePreferences(UserPreferences preferences) async {
    // TODO: Replace with actual API call
    // final response = await http.patch(
    //   Uri.parse('$baseUrl/users/me/preferences'),
    //   body: jsonEncode(preferences.toJson()),
    // );
    
    await Future.delayed(const Duration(milliseconds: 300));
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(preferences: preferences);
    }
    return preferences;
  }

  // Logout
  Future<void> logout() async {
    // TODO: Clear tokens, call logout endpoint
    // await http.post(Uri.parse('$baseUrl/auth/logout'));
    // await secureStorage.deleteAll();
    
    _currentUser = null;
  }

  // Clear cache
  void clearCache() {
    _currentUser = null;
  }
}
