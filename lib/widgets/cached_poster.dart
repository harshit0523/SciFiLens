import '../core/material.dart'; // Flutter image, layout, and widget classes.
import 'package:cached_network_image/cached_network_image.dart'; // Disk and memory cache for remote poster files.

/// Displays a remote movie poster at display resolution and falls back safely.
class CachedPoster extends StatelessWidget {
  const CachedPoster({
    required this.imageUrl,
    required this.fallback,
    required this.logicalWidth,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String imageUrl;
  final Widget fallback;
  final double logicalWidth;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    // Decode only enough pixels for this screen size to reduce image memory use.
    final pixelWidth = (logicalWidth * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(240, 900)
        .toInt();
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      memCacheWidth: pixelWidth,
      maxWidthDiskCache: pixelWidth,
      maxHeightDiskCache: (pixelWidth * 1.6).round(),
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}
