import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Rounded asset image wrapper with graceful placeholder fallback.
class LikaAssetImage extends StatelessWidget {
  const LikaAssetImage({
    super.key,
    required this.asset,
    this.width,
    this.height,
    this.aspectRatio,
    this.borderRadius = 16,
    this.fit = BoxFit.cover,
  });

  final String asset;
  final double? width;
  final double? height;
  final double? aspectRatio;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height ?? 120,
        color: AppColors.surfaceMuted,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.inkMuted,
        ),
      ),
    );

    if (aspectRatio != null) {
      img = AspectRatio(aspectRatio: aspectRatio!, child: img);
    }

    if (borderRadius <= 0) return img;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: img,
    );
  }
}
