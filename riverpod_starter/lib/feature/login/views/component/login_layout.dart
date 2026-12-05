import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_dimens.dart';
import 'package:riverpod_starter/feature/login/views/component/brand_panel.dart';
import 'package:riverpod_starter/feature/login/views/component/login_header.dart';
import 'package:riverpod_starter/shared/widgets/adaptive/constrained_content.dart';
import 'package:riverpod_starter/shared/widgets/adaptive/two_pane_layout.dart';

/// Phones: header + form. Tablets, unfolded foldables and dual screens:
/// brand panel on one side (of the hinge), form on the other.
class LoginLayout extends StatelessWidget {
  const LoginLayout({super.key, required this.form});

  final Widget form;

  @override
  Widget build(BuildContext context) {
    final formPane = SafeArea(
      child: ConstrainedContent(
        maxWidth: AppDimens.maxContentWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LoginHeader(),
            const SizedBox(height: AppDimens.xl),
            form,
          ],
        ),
      ),
    );
    return Scaffold(
      body: TwoPaneLayout(
        start: const BrandPanel(),
        end: formPane,
        compact: formPane,
        divider: false,
      ),
    );
  }
}
