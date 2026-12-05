import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_dimens.dart';
import 'package:riverpod_starter/core/responsive/sizer_ext.dart';
import 'package:riverpod_starter/shared/widgets/adaptive/two_pane_layout.dart';

/// Arranges the home sections for the current window:
///
/// * phones / folded — one scrolling column
/// * medium (small tablet, book fold in portrait) — one centered column
/// * expanded, or any device with a hinge — two panes: [primary] sections
///   on the left/top, [secondary] on the right/bottom of the fold
class HomeLayout extends StatelessWidget {
  const HomeLayout({
    super.key,
    required this.primary,
    required this.secondary,
    required this.onRefresh,
  });

  final List<Widget> primary;
  final List<Widget> secondary;
  final Future<void> Function() onRefresh;

  Widget _list(List<Widget> children) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(AppInsets.page),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppDimens.md),
      itemBuilder: (_, i) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SizedBox(width: double.infinity, child: children[i]),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return TwoPaneLayout(
      start: _list(primary),
      end: _list(secondary),
      compact: _list([...primary, ...secondary]),
    );
  }
}
