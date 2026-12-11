import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/preferences_provider.dart';
import '../widgets/common_widgets.dart';
import 'item_details_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Selector<AuthProvider, String>(
              selector: (_, a) => a.email,
              builder: (context, email, _) => Text(
                email.isEmpty ? 'Guest' : email,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                Selector<PreferencesProvider, bool>(
                  selector: (_, p) => p.isDarkMode,
                  builder: (context, isDark, _) => SwitchListTile(
                    secondary: const Icon(Icons.dark_mode),
                    title: const Text('Dark mode'),
                    value: isDark,
                    onChanged: (v) =>
                        context.read<PreferencesProvider>().toggleDarkMode(v),
                  ),
                ),
                Selector<CartProvider, int>(
                  selector: (_, c) => c.itemCount,
                  builder: (context, count, _) => ListTile(
                    leading: const Icon(Icons.shopping_cart),
                    title: const Text('Items in cart'),
                    trailing: Text(
                      '$count',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'My Favorites',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Consumer<FavoritesProvider>(
            builder: (context, fav, _) {
              if (fav.favorites.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No favorites yet. Tap the heart on a product.'),
                );
              }
              return Column(
                children: fav.favorites.map((p) {
                  return Card(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: ProductImage(
                          url: p.image,
                          width: 50,
                          height: 50,
                          padding: 2,
                        ),
                      ),
                      title: Text(
                        p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                      trailing: FavoriteButton(product: p),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ItemDetailsScreen(product: p),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              onPressed: () => context.read<AuthProvider>().logout(),
            ),
          ),
        ],
      ),
    );
  }
}