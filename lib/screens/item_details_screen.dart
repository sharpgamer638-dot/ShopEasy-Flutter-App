import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../widgets/common_widgets.dart';

class ItemDetailsScreen extends StatelessWidget {
  final Product product;

  const ItemDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final qty = context
        .select<CartProvider, int>((cart) => cart.quantityOf(product.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        actions: [FavoriteButton(product: product)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ProductImage(
                url: product.image,
                height: 280,
                width: double.infinity,
                padding: 16,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              product.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  '${product.rating.toStringAsFixed(1)} (${product.ratingCount} reviews)',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Chip(label: Text(product.category)),
            const SizedBox(height: 12),
            Text(product.description),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(
                qty == 0 ? 'Add to Cart' : 'Add More (in cart: $qty)',
              ),
              onPressed: () {
                context.read<CartProvider>().add(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Added to cart'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}