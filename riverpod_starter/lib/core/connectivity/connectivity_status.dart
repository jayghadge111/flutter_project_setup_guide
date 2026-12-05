/// Snapshot of the device's network state.
class ConnectivityStatus {
  const ConnectivityStatus({
    required this.hasInternet,
    required this.isVpnActive,
  });

  static const unknown = ConnectivityStatus(
    hasInternet: true,
    isVpnActive: false,
  );

  /// Connected to a network *and* able to reach the internet.
  final bool hasInternet;

  /// A VPN tunnel is up (only detected when VPN detection is enabled).
  final bool isVpnActive;

  @override
  bool operator ==(Object other) =>
      other is ConnectivityStatus &&
      other.hasInternet == hasInternet &&
      other.isVpnActive == isVpnActive;

  @override
  int get hashCode => Object.hash(hasInternet, isVpnActive);

  @override
  String toString() =>
      'ConnectivityStatus(internet: $hasInternet, vpn: $isVpnActive)';
}
