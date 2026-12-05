import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/connectivity/connectivity_status.dart';
import 'package:riverpod_starter/core/theme/app_colors.dart';

/// Slides a status strip in at the top of the app when the device goes
/// offline or a VPN is detected, and briefly shows "Back online".
class ConnectivityBanner extends StatefulWidget {
  const ConnectivityBanner({
    super.key,
    required this.statusStream,
    required this.initialStatus,
    required this.child,
  });

  final Stream<ConnectivityStatus> statusStream;
  final Future<ConnectivityStatus> initialStatus;
  final Widget child;

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  ConnectivityStatus _status = ConnectivityStatus.unknown;
  bool _showBackOnline = false;

  @override
  void initState() {
    super.initState();
    widget.initialStatus.then(_update);
    widget.statusStream.listen(_update);
  }

  void _update(ConnectivityStatus status) {
    if (!mounted) return;
    final cameBack = !_status.hasInternet && status.hasInternet;
    setState(() {
      _status = status;
      _showBackOnline = cameBack;
    });
    if (cameBack) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showBackOnline = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final (String? text, Color color, IconData icon) = !_status.hasInternet
        ? (AppMessages.noInternetTitle, colors.danger, Icons.wifi_off_rounded)
        : _status.isVpnActive
        ? (AppMessages.vpnDetectedTitle, colors.warning, Icons.vpn_lock_rounded)
        : _showBackOnline
        ? (AppMessages.backOnline, colors.success, Icons.wifi_rounded)
        : (null, colors.success, Icons.wifi_rounded);

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: text == null
              ? const SizedBox(width: double.infinity)
              : Material(
                  color: color,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 16, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            text,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: text != null,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
