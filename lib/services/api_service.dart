import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/ats_result.dart';
import 'resume_service.dart';

/// An error whose [message] is safe to show to the user.
class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Talks to the Azure Functions backend (Firebase ID token in every call).
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  Future<AtsResult> scoreAts({
    required ResumeFile resume,
    required String jobDescription,
  }) async {
    final json = await _post('/ats-score', {
      'fileName': resume.fileName,
      'fileBase64': base64Encode(resume.bytes),
      'jobDescription': jobDescription,
    });
    return AtsResult.fromJson(json);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw const ApiException('Please sign in again.');

    try {
      final token = await user.getIdToken();
      final res = await http
          .post(
            Uri.parse('${AppConfig.backendBaseUrl}$path'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(AppConfig.apiTimeout);

      Map<String, dynamic>? data;
      try {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes));
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {}

      if (res.statusCode == 200 && data != null) return data;
      throw ApiException(
        (data?['error'] as String?) ?? 'Server error (${res.statusCode}).',
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('The request timed out. Please try again.');
    } on http.ClientException {
      throw const ApiException(
        'Cannot reach the server. Check that the backend is running.',
      );
    } on FirebaseAuthException {
      throw const ApiException('Please sign in again.');
    }
  }
}
