import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:dio/dio.dart';

class ApiService {
  static const String _baseUrl = 'https://pdf-extractor-rmc0.onrender.com';

  final Dio _dio;

  ApiService({Dio? dio}) : _dio = dio ?? Dio(BaseOptions(baseUrl: _baseUrl)) {
    checkHealth();
  }

  Future<Map<String, dynamic>> uploadPdf(
    Uint8List fileBytes,
    String fileName, {
    String? pageNumbers,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(fileBytes, filename: fileName),
        if (pageNumbers != null && pageNumbers.trim().isNotEmpty)
          'pages': pageNumbers,
      });

      final response = await _dio.post(
        '/extract-text',
        data: formData,
        options: Options(
          headers: {Headers.contentTypeHeader: 'multipart/form-data'},
        ),
      );

      final status = response.statusCode ?? 0;
      if (status == 200 || status == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) return data;
        if (data is String) return jsonDecode(data) as Map<String, dynamic>;
        return Map<String, dynamic>.from(data);
      } else {
        String errorMessage = response.data?.toString() ?? 'Unknown error';
        try {
          if (response.data is Map && response.data['detail'] != null) {
            errorMessage = response.data['detail'].toString();
          }
        } catch (_) {}
        throw Exception('Server Error: $errorMessage');
      }
    } on DioException catch (e) {
      String message = e.message ?? '';
      if (e.response != null) {
        final resp = e.response!;
        try {
          if (resp.data is String) {
            final parsed = jsonDecode(resp.data as String);
            if (parsed is Map && parsed['detail'] != null) {
              message = parsed['detail'].toString();
            } else {
              message = resp.data.toString();
            }
          } else if (resp.data is Map && resp.data['detail'] != null) {
            message = resp.data['detail'].toString();
          } else {
            message = resp.data.toString();
          }
        } catch (_) {
          message = resp.statusMessage ?? e.message ?? '';
        }
      }
      throw Exception('Network Error: $message');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // check health endpoint
  Future<bool> checkHealth() async {
    try {
      final response = await _dio.get('/health');

      final status = response.statusCode ?? 0;
      log('Health check status: $status');
      return status == 200;
    } catch (e) {
      return false;
    }
  }
}
