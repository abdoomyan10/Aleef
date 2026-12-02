import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

abstract final class AppBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    bool isScrollControlled = true,
  }) {
    final tokens = context.tokens;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(tokens.radiusSheet)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: tokens.spacingL,
            end: tokens.spacingL,
            top: tokens.spacingL,
            bottom: MediaQuery.paddingOf(ctx).bottom + tokens.spacingL,
          ),
          child: child,
        );
      },
    );
  }
}
