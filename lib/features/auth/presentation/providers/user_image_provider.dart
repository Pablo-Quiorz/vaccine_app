import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_vaccine_app/config/constants/environment.dart';

final userImageProvider = StateNotifierProvider<UserImageNotifier, File?>((ref) {
  return UserImageNotifier();
});

class UserImageNotifier extends StateNotifier<File?> {
  UserImageNotifier() : super(null);

  final ImagePicker _picker = ImagePicker();
  final dio = Dio(
    BaseOptions(
      baseUrl: Environment.apiUrl,
    ),
  );

  Future<bool> pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      state = File(pickedFile.path);
      return true;
    }
    return false;
  }

  void clearImage() {
    state = null;
  }

  Future<void> uploadImage(String token) async {
    if (state == null || token.isEmpty) return;

    final filePath = state!.path;
    final lowerPath = filePath.toLowerCase();
    final isPng = lowerPath.endsWith('.png');
    final subType = isPng ? 'png' : 'jpeg';
    final fileName = isPng ? 'profile_image.png' : 'profile_image.jpg';

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        filePath,
        filename: fileName,
        contentType: MediaType('image', subType),
      ),
    });

    final response = await dio.post(
      '/api/Auth/update-user-photo-profile',
      data: formData,
      options: Options(
        headers: {
          'Content-Type': 'multipart/form-data',
          'accept': '*/*',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode != 200) {
      throw Exception('No se pudo actualizar la imagen de perfil');
    }
  }
}
