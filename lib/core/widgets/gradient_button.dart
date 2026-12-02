import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Primary gradient pill button with loading / disabled / press scale.
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  var _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = _pressed && _enabled ? 0.97 : 1.0;

    return AnimatedScale(
      scale: scale,
      duration: tokens.durationFast,
      curve: tokens.curvePress,
      child: Opacity(
        opacity: _enabled || widget.isLoading ? 1 : 0.5,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: _enabled ? widget.onPressed : null,
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            borderRadius: BorderRadius.circular(tokens.radiusPill),
            child: Ink(
              height: 52,
              decoration: BoxDecoration(
                gradient: tokens.primaryGradient,
                borderRadius: BorderRadius.circular(tokens.radiusPill),
              ),
              child: Center(
                child: widget.isLoading
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: tokens.onPrimary),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: tokens.onPrimary, size: 20),
                            SizedBox(width: tokens.spacingS),
                          ],
                          Text(
                            widget.label,
                            style: Theme.of(
                              context,
                            ).textTheme.labelLarge?.copyWith(color: tokens.onPrimary),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
