enum AppRoute {
  splash('/'),
  rootDetection('/root-detection'),
  login('/login'),
  lock('/lock'),
  home('/home');

  const AppRoute(this.path);

  final String path;
}
