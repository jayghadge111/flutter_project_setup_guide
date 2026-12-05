import 'package:flutter/widgets.dart';

/// Material 3 window size classes, by the *window* width (not the device):
/// a folded phone is `compact`, the same phone unfolded is `medium` /
/// `expanded`, and split-screen shrinks the class accordingly.
enum WindowSize {
  /// < 600 — phones, folded foldables, flip outer screens.
  compact,

  /// 600–839 — small tablets, unfolded book-style foldables in portrait.
  medium,

  /// 840–1199 — tablets, unfolded foldables in landscape.
  expanded,

  /// ≥ 1200 — large tablets, desktop windows.
  large;

  static WindowSize fromWidth(double width) {
    if (width < 600) return WindowSize.compact;
    if (width < 840) return WindowSize.medium;
    if (width < 1200) return WindowSize.expanded;
    return WindowSize.large;
  }

  bool get isCompact => this == WindowSize.compact;
  bool get isAtLeastMedium => index >= WindowSize.medium.index;
  bool get isAtLeastExpanded => index >= WindowSize.expanded.index;
}

extension WindowSizeX on BuildContext {
  WindowSize get windowSize =>
      WindowSize.fromWidth(MediaQuery.sizeOf(this).width);

  /// Picks a value for the current window size, falling back to the next
  /// smaller one that was given.
  T responsive<T>({required T compact, T? medium, T? expanded, T? large}) {
    return switch (windowSize) {
      WindowSize.compact => compact,
      WindowSize.medium => medium ?? compact,
      WindowSize.expanded => expanded ?? medium ?? compact,
      WindowSize.large => large ?? expanded ?? medium ?? compact,
    };
  }
}
