import 'package:dio/dio.dart';
import 'dart:io';

class MediaApi {
  final Dio dio;
  MediaApi(this.dio);

  Future<Map<String, dynamic>> uploadImage(String filePath, {ProgressCallback? onSendProgress}) async {
    final file = File(filePath);
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.uri.pathSegments.isEmpty ? 'upload.jpg' : file.uri.pathSegments.last),
    });
    final res = await dio.post(
      '/media/upload',
      data: form,
      onSendProgress: onSendProgress,
      options: Options(contentType: 'multipart/form-data'),
    );
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>?> getMedia(int mediaId) async {
    final res = await dio.get('/media/$mediaId');
    return res.data['data'] as Map<String, dynamic>?;
  }
}
