import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';

/// The server answered with a non-2xx status.
///
/// [message] is the server's own message when it sends one, otherwise a
/// readable default for the status code.
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic responseBody;

  ApiException({
    required this.statusCode,
    required this.message,
    this.responseBody,
  });

  factory ApiException.fromResponse(Response<dynamic> response) {
    final statusCode = response.statusCode ?? -1;
    final serverMessage = _extractServerMessage(response.data);
    return ApiException(
      statusCode: statusCode,
      message: serverMessage.isNotEmpty
          ? serverMessage
          : _messageForStatusCode(statusCode),
      responseBody: response.data,
    );
  }

  bool get isUnauthorized => statusCode == 401;

  static String _extractServerMessage(dynamic body) {
    if (body == null) return '';
    try {
      final json = body is String
          ? (body.isEmpty ? null : jsonDecode(body))
          : body;
      if (json is! Map<String, dynamic>) return '';

      final error = json['error'];
      if (error is Map<String, dynamic>) {
        final errorMessage = error['message'];
        if (errorMessage is String && errorMessage.trim().isNotEmpty) {
          return errorMessage.trim();
        }
        if (errorMessage is Map<String, dynamic>) {
          final value = errorMessage['value'];
          if (value is String && value.trim().isNotEmpty) return value.trim();
        }
      }
      for (final key in ['message', 'error_description', 'details']) {
        final value = json[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
      if (error is String && error.trim().isNotEmpty) return error.trim();
    } catch (_) {
      // Not JSON — fall back to the status-based message.
    }
    return '';
  }

  static String _messageForStatusCode(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request';
      case 401:
        return 'Unauthorized access';
      case 403:
        return 'Forbidden request';
      case 404:
        return 'Resource not found';
      case 408:
        return AppMessages.timeout;
      case 429:
        return 'Too many requests, please slow down';
      case 500:
        return 'Server error';
      case 502:
        return 'Bad gateway';
      case 503:
        return 'Service unavailable';
      default:
        return 'Unexpected API error ($statusCode)';
    }
  }

  @override
  String toString() => message;
}
