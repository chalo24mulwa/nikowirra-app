import 'package:dio/dio.dart';
import 'api_client.dart';

/// Wraps POST /api/upload — the same endpoint the website uses for photo
/// attachments (multipart/form-data, 8MB limit, image/pdf only).
class UploadRepository {
  UploadRepository._();
  static final instance = UploadRepository._();

  Future<String> uploadFile(String path) async {
    final formData = FormData.fromMap({'file': await MultipartFile.fromFile(path)});
    final res = await ApiClient.instance.dio.post('/api/upload', data: formData);
    return res.data['url'] as String;
  }
}
