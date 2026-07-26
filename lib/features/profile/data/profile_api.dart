import 'package:dio/dio.dart';

class ProfileApi {
  final Dio _dio;
  ProfileApi(this._dio);

  Future<Map<String, dynamic>> getProfile() async {
    final r = await _dio.get<Map<String, dynamic>>('/auth/profile');
    return r.data!;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final r = await _dio.patch<Map<String, dynamic>>('/auth/profile', data: data);
    return r.data!;
  }

  /// Upload avatar as multipart. The backend endpoint is POST /auth/profile/avatar
  /// (added in the same change that fixed the 401 on PATCH /auth/profile).
  Future<Map<String, dynamic>> uploadAvatar(String filePath) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(
        filePath,
        filename: filePath.split('/').last,
      ),
    });
    final r = await _dio.post<Map<String, dynamic>>(
      '/auth/profile/avatar',
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );
    return r.data!;
  }
}
