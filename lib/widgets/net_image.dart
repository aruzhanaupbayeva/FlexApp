import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Photo from the internet. While loading and when there is no
/// internet, a purple gradient with an icon is shown instead.
class NetImage extends StatelessWidget {
  final String url;
  final IconData fallbackIcon;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  const NetImage({
    super.key,
    required this.url,
    this.fallbackIcon = Icons.fitness_center,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
  });

  /// Unsplash can resize photos on the server, so we load small files.
  String get _sizedUrl {
    if (!url.contains('images.unsplash.com')) return url;
    final w = ((width ?? 400) * 2).clamp(200, 1200).round();
    return '$url?w=$w&q=75&auto=format&fit=crop';
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
      child: Icon(fallbackIcon, color: Colors.white70, size: 32),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: url.isEmpty
          ? _placeholder()
          : Image.network(
              _sizedUrl,
              width: width,
              height: height,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : _placeholder(),
              errorBuilder: (context, error, stack) => _placeholder(),
            ),
    );
  }
}
