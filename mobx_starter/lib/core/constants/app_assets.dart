/// Asset paths. Declare the folder in `pubspec.yaml` (already done for
/// `assets/images/`) and reference files only through these constants.
class AppAssets {
  AppAssets._();

  static const String _images = 'assets/images';
  static const String _icons = 'assets/icons';
  static const String _animations = 'assets/animations';

  // Add files to the folders above, then uncomment / add constants:
  // static const String logo = '$_images/logo.png';
  // static const String emptyState = '$_images/empty_state.png';
  // static const String icHome = '$_icons/ic_home.svg';
  // static const String loader = '$_animations/loader.json';

  static const String imagesDir = _images;
  static const String iconsDir = _icons;
  static const String animationsDir = _animations;
}
