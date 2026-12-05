import 'package:riverpod_starter/core/constants/app_messages.dart';

/// Raised when `*_BLOCK_ON_VPN=true` and a VPN connection is active.
class VpnDetectedException implements Exception {
  final String message;
  VpnDetectedException([this.message = AppMessages.vpnDetected]);

  @override
  String toString() => message;
}
