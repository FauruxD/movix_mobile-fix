import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';

class MovixImage extends StatelessWidget {
  const MovixImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final imagePath = path.trim();
    final child = imagePath.startsWith('http')
        ? _networkImage(imagePath)
        : Image.asset(
            imagePath.isEmpty ? AppAssets.placeholder : imagePath,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) =>
                Image.asset(AppAssets.placeholder, fit: fit),
          );

    if (borderRadius == null) return child;
    return ClipRRect(borderRadius: borderRadius!, child: child);
  }

  Widget _networkImage(String imagePath) {
    return Image.network(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return const ColoredBox(color: AppColors.card);
      },
      errorBuilder: (_, _, _) => _localPosterFallback(imagePath),
    );
  }

  Widget _localPosterFallback(String imagePath) {
    final uri = Uri.tryParse(imagePath);
    final fileName = uri == null || uri.pathSegments.isEmpty
        ? imagePath.split('/').last
        : uri.pathSegments.last;
    final localPath = 'assets/images/posters/$fileName';

    return Image.asset(
      localPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => Image.asset(
        AppAssets.placeholder,
        width: width,
        height: height,
        fit: fit,
      ),
    );
  }
}
