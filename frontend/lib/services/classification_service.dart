import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../models/classification_result.dart';
import '../models/selected_image.dart';
import 'auth_service.dart';

enum ClassificationFailureType {
  sessionExpired,
  unreachable,
  invalidImage,
  serviceUnavailable,
  requestTimeout,
  serverError,
  unknown,
}

class ClassificationServiceException implements Exception {
  const ClassificationServiceException({
    required this.type,
    required this.message,
  });

  final ClassificationFailureType type;
  final String message;

  @override
  String toString() => message;
}

class ClassificationService {
  const ClassificationService();

  static const String _baseUrl = String.fromEnvironment(
    'GUSO_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  // static const String _baseUrl = 'http://127.0.0.1:8000';

  // =====================================================
  // CLASSIFY IMAGE WITH JWT AUTHENTICATION
  // =====================================================

  Future<ClassificationResult> classifyImage(SelectedImage image) async {
    if (image.bytes.isEmpty) {
      throw Exception('The selected image contains no data.');
    }

    // Make sure the user is logged in.
    if (!AuthService.hasAccessToken) {
      throw const ClassificationServiceException(
        type: ClassificationFailureType.sessionExpired,
        message: 'Log in again to classify a photo.',
      );
    }

    final uri = Uri.parse('$_baseUrl/classifications/');

    final request = http.MultipartRequest('POST', uri);

    // Add JWT to the request.
    request.headers.addAll(AuthService.authorizationHeaders);

    // Detect MIME type from filename.
    final contentType = _getContentType(image.fileName);

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        image.bytes,
        filename: image.fileName,
        contentType: contentType,
      ),
    );

    final response = await sendClassification(request);

    // Decode FastAPI response.
    final decoded = jsonDecode(response.body);

    if (decoded is! Map) {
      throw Exception('Invalid response received from backend.');
    }

    final json = Map<String, dynamic>.from(decoded);

    return ClassificationResult.fromApiResponse(json);
  }

  // =====================================================
  // DETECT IMAGE CONTENT TYPE
  // =====================================================

  MediaType _getContentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'png':
        return MediaType('image', 'png');

      case 'webp':
        return MediaType('image', 'webp');

      case 'jpeg':
      case 'jpg':
      default:
        return MediaType('image', 'jpeg');
    }
  }
}

/// Time the entire response, including the body. Never replay an upload.
Future<http.Response> sendClassification(
  http.BaseRequest request, {
  Duration timeout = const Duration(seconds: 60),
}) async {
  final http.Response response;
  try {
    response = await request
        .send()
        .then(http.Response.fromStream)
        .timeout(timeout);
  } on TimeoutException {
    throw const ClassificationServiceException(
      type: ClassificationFailureType.requestTimeout,
      message: 'The assessment timed out. Your photo is still selected.',
    );
  } on http.ClientException {
    throw const ClassificationServiceException(
      type: ClassificationFailureType.unreachable,
      message: 'Could not reach gUSo. Check your connection and try again.',
    );
  }
  final status = response.statusCode;
  if (status >= 200 && status < 300) return response;
  final (type, message) = switch (status) {
    401 => (
      ClassificationFailureType.sessionExpired,
      'Your session expired. Log in again to classify a photo.',
    ),
    408 || 504 => (
      ClassificationFailureType.requestTimeout,
      'The assessment timed out. Your photo is still selected.',
    ),
    502 || 503 => (
      ClassificationFailureType.serviceUnavailable,
      'Quality assessment is temporarily unavailable. Your photo is still selected. Try again later.',
    ),
    400 || 415 || 422 => (
      ClassificationFailureType.invalidImage,
      'Choose a valid PNG or JPEG photo.',
    ),
    413 => (
      ClassificationFailureType.invalidImage,
      'This photo is too large. Choose a smaller image.',
    ),
    _ => (
      ClassificationFailureType.serverError,
      'gUSo could not process this photo. Please try again.',
    ),
  };
  throw ClassificationServiceException(type: type, message: message);
}
