import 'dart:convert';

import 'package:http/http.dart' as http;

/// Only a positive acknowledgement for the current record permits a local save.
String? saveConfirmationError(http.Response response, int id) {
  const uncertain =
      'Check History before trying again. Your result is still here.';
  if (response.statusCode >= 200 && response.statusCode < 300) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map &&
          body['is_saved'] == true &&
          body['classification_id'] == id) {
        return null;
      }
    } on FormatException {
      return uncertain;
    }
    return uncertain;
  }
  return switch (response.statusCode) {
    401 || 403 => 'Log in again to access your History.',
    404 => 'This assessment is no longer available. Classify the photo again.',
    429 => 'Please wait a moment before trying to save again.',
    502 || 503 => 'History is temporarily unavailable. Try saving again later.',
    _ => uncertain,
  };
}
