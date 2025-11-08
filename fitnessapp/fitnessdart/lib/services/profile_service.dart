import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

class ProfileService {
  final _baseUrl = 'http://10.0.2.2:8000'; // ✅ For Android Emulator
  final Logger _logger = Logger();

  /// 🔐 Get access token, refresh if expired
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    String? accessToken = prefs.getString('accessToken');
    final String? refreshToken = prefs.getString('refreshToken');

    _logger.i('🔐 Access Token: $accessToken');
    _logger.i('🔁 Refresh Token: $refreshToken');

    // ✅ If accessToken exists, test it
    if (accessToken != null) {
      final testResponse = await http.get(
        Uri.parse('$_baseUrl/api/profile/'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      if (testResponse.statusCode == 200) {
        _logger.i('✅ Valid access token');
        return accessToken;
      } else {
        _logger.w('⚠️ Access token expired or invalid: ${testResponse.statusCode}');
      }
    }

    // 🔁 Try refreshing the token
    if (refreshToken != null) {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/token/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccessToken = data['access'];

        await prefs.setString('accessToken', newAccessToken); // 🆕 Update stored token
        _logger.i('🔄 Token refreshed successfully');

        return newAccessToken;
      } else {
        _logger.e('❌ Refresh failed: ${response.statusCode} - ${response.body}');
      }
    }

    _logger.e('🚫 No valid token found');
    return null;
  }

  /// 📥 Fetch profile
  Future<Map<String, dynamic>?> getProfile() async {
    final token = await _getToken();
    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/profile/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _logger.i('✅ Profile fetched: $data');

        // 🚫 Prevent image caching
        if (data['profile_picture'] != null) {
          data['profile_picture'] += '?v=${DateTime.now().millisecondsSinceEpoch}';
        }

        return data;
      } else {
        _logger.w('❌ Failed to load profile: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _logger.e('❌ Exception in getProfile(): $e');
      return null;
    }
  }

  /// ✏️ Update profile info
  Future<bool> updateProfile({
    required String name,
    required String username,
    required String bio,
    XFile? imageFile,
  }) async {
    final token = await _getToken();
    if (token == null) return false;

    try {
      final request = http.MultipartRequest('PUT', Uri.parse('$_baseUrl/api/profile/'));
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['name'] = name;
      request.fields['username'] = username;
      request.fields['bio'] = bio;

      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('profile_picture', imageFile.path));
        _logger.i('📸 Profile image added');
      }

      final response = await request.send();
      final result = await http.Response.fromStream(response);

      if (result.statusCode == 200) {
        _logger.i('✅ Profile updated');
        return true;
      } else {
        _logger.w('❌ Profile update failed: ${result.statusCode}');
        return false;
      }
    } catch (e) {
      _logger.e('❌ Exception in updateProfile(): $e');
      return false;
    }
  }

  /// 🗑️ Delete profile picture
  Future<bool> deleteProfilePicture() async {
    final token = await _getToken();
    if (token == null) return false;

    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/api/profile-picture/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 204) {
        _logger.i('✅ Profile picture deleted');
        return true;
      } else {
        _logger.w('❌ Failed to delete profile picture: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _logger.e('❌ Exception in deleteProfilePicture(): $e');
      return false;
    }
  }
}
