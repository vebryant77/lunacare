import 'package:flutter/material.dart';

class GambarArtikel extends StatelessWidget {
  final String gambar;
  final double height;
  final BoxFit fit;

  const GambarArtikel({
    super.key,
    required this.gambar,
    required this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget placeholder() => Container(
      width: double.infinity,
      height: height,
      color: scheme.secondaryContainer,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: scheme.primary,
        size: 40,
      ),
    );
    final path = gambar.trim();
    final uri = Uri.tryParse(path);
    if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
      return Image.network(
        path,
        width: double.infinity,
        height: height,
        fit: fit,
        errorBuilder: (_, error, stackTrace) => placeholder(),
      );
    }
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: double.infinity,
        height: height,
        fit: fit,
        errorBuilder: (_, error, stackTrace) => placeholder(),
      );
    }
    return placeholder();
  }
}
