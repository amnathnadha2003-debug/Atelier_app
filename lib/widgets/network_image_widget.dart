import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A robust network image widget that shows a placeholder on error/load.
class AtelierImage extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AtelierImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget image = Image.network(
      url,
      height: height,
      width: width ?? double.infinity,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _placeholder();
      },
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }

  Widget _placeholder() {
    return Container(
      height: height,
      width: width ?? double.infinity,
      color: const Color(0xFFE8E8E3),
      child: const Center(
        child:
            Icon(Icons.image_outlined, color: AppTheme.textLight, size: 32),
      ),
    );
  }
}

/// Backward-compatible alias — some screens import NetworkImageWidget by name.
/// It accepts [imageUrl] (named param) and delegates to [AtelierImage].
class NetworkImageWidget extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const NetworkImageWidget({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return AtelierImage(
      url: imageUrl,
      height: height,
      width: width,
      fit: fit,
      borderRadius: borderRadius,
    );
  }
}
