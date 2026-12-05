import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_starter/core/constants/app_constants.dart';
import 'package:riverpod_starter/core/connectivity/connectivity_status.dart';

/// Internet and VPN detection.
///
/// * **Internet** — a network interface is up *and* [reachabilityHost]
///   resolves (a Wi-Fi with no route out counts as offline).
/// * **VPN** — `connectivity_plus` reports `vpn`, or (Android) a tunnel
///   interface such as `tun0` / `ppp0` exists. Disable with
///   [detectVpn] = false (`AppFeatures.enableVpnDetection`).
class ConnectivityService {
  ConnectivityService({
    Connectivity? connectivity,
    this.detectVpn = true,
    this.reachabilityHost = AppConstants.reachabilityHost,
  }) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final bool detectVpn;
  final String reachabilityHost;

  /// Emits whenever connectivity changes (deduplicated).
  Stream<ConnectivityStatus> get onStatusChange =>
      _connectivity.onConnectivityChanged.asyncMap(_statusFor).distinct();

  Future<ConnectivityStatus> check() async =>
      _statusFor(await _connectivity.checkConnectivity());

  Future<ConnectivityStatus> _statusFor(
    List<ConnectivityResult> results,
  ) async {
    final hasNetwork =
        results.isNotEmpty &&
        !results.every((r) => r == ConnectivityResult.none);
    final hasInternet = hasNetwork && await _canReachInternet();
    final isVpnActive = detectVpn && await _isVpnActive(results);
    return ConnectivityStatus(
      hasInternet: hasInternet,
      isVpnActive: isVpnActive,
    );
  }

  Future<bool> _canReachInternet() async {
    try {
      final result = await InternetAddress.lookup(reachabilityHost)
          .timeout(AppConstants.reachabilityTimeout);
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _isVpnActive(List<ConnectivityResult> results) async {
    if (results.contains(ConnectivityResult.vpn)) return true;
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        includeLinkLocal: true,
      );
      // iOS always has system `utun*` interfaces, so only names that are
      // unambiguous VPN tunnels are checked.
      final pattern = Platform.isIOS
          ? RegExp(r'^(ipsec|ppp)\d*', caseSensitive: false)
          : RegExp(r'^(tun|tap|ppp|ipsec|wg)\d*', caseSensitive: false);
      return interfaces.any((i) => pattern.hasMatch(i.name));
    } catch (_) {
      return false;
    }
  }
}
