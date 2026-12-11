import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';

class ProductImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final double padding;

  const ProductImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.padding = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Colors.white,
      padding: EdgeInsets.all(padding),
      child: Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.image_not_supported, color: Colors.grey),
        ),
      ),
    );
  }
}

class FavoriteButton extends StatelessWidget {
  final Product product;

  const FavoriteButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Selector<FavoritesProvider, bool>(
      selector: (_, fp) => fp.isFavorite(product.id),
      builder: (context, isFav, _) {
        return IconButton(
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.red : Colors.grey,
          ),
          onPressed: () => context.read<FavoritesProvider>().toggle(product),
        );
      },
    );
  }
}