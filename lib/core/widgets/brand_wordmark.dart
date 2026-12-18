import 'package:flutter/material.dart';

import '../config/brand_config.dart';
import '../theme/colors.dart';

/// The Vidhigya logo wordmark shown in the app bars.
///
/// Renders [assetPath] (the official logo, trimmed of its empty padding so it
/// fills [height]). If the image ever fails to load, it falls back to the app
/// name drawn as text, so the header is never empty.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({
    super.key,
    this.height = 30,
    this.color = AppColors.secondary,
    this.alignment = Alignment.centerLeft,
  });

  /// Official logo. The untrimmed original is `assets/logo/logo.png`.
  static const assetPath = 'assets/logo/logo_wordmark.png';

  /// Visual height of the wordmark.
  final double height;

  /// Colour of the text fallback only; the logo image keeps its own colours.
  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Align(
        alignment: alignment,
        child: Image.asset(
          assetPath,
          height: height,
          fit: BoxFit.contain,
          alignment: alignment,
          filterQuality: FilterQuality.medium,
          semanticLabel: BrandConfig.appName,
          errorBuilder: (_, _, _) => _TextWordmark(
            height: height,
            color: color,
            alignment: alignment,
          ),
        ),
      ),
    );
  }
}

class _TextWordmark extends StatelessWidget {
  const _TextWordmark({
    required this.height,
    required this.color,
    required this.alignment,
  });

  final double height;
  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text(
        BrandConfig.appName,
        maxLines: 1,
        style: TextStyle(
          fontSize: height * 0.8,
          height: 1,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
          color: color,
        ),
      ),
    );
  }
}
