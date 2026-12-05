import 'package:riverpod_starter/core/constants/app_messages.dart';

class NoInternetException implements Exception {
  final String message;
  NoInternetException([this.message = AppMessages.noInternet]);

  @override
  String toString() => message;
}
