import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../config/app_env.dart';

/// Displays MinIO-backed or external network images with shimmer & fallback.
class LuckyImage extends StatelessWidget {
  const LuckyImage({
    super.key,
    required this.fileName,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String? fileName;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final url = AppEnv.imageUrl(fileName);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F2F4);

    Widget child;
    if (url == null) {
      child = Container(
        width: width,
        height: height,
        color: placeholderColor,
        alignment: Alignment.center,
        child: Icon(
          fallbackIcon,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35),
          size: 28,
        ),
      );
    } else {
      child = CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) => Shimmer.fromColors(
          baseColor: placeholderColor,
          highlightColor:
              isDark ? const Color(0xFF3A3A3A) : const Color(0xFFFFFFFF),
          child: Container(
            width: width,
            height: height,
            color: placeholderColor,
          ),
        ),
        errorWidget: (_, _, _) => Container(
          width: width,
          height: height,
          color: placeholderColor,
          alignment: Alignment.center,
          child: Icon(
            fallbackIcon,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35),
            size: 28,
          ),
        ),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }
}
