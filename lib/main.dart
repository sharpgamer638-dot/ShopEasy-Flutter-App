import 'package:flutter/material.dart';

void main() {
  runApp(const ShopEasyApp());
}

// APP THEME

class AppTheme {
  static const primary = Color(0xFF673AB7);

  static ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF8F5FF),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF8F5FF),
      centerTitle: false,
    ),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ),
  );
}

// PRODUCT MODEL

class Product {
  final String name;
  final double price;
  final String description;
  final IconData icon;

  const Product(
    this.name,
    this.price,
    this.description,
    this.icon,
  );
}

const products = [
  Product(
    "Smart Watch",
    1499,
    "Modern smartwatch with stylish design.",
    Icons.watch,
  ),
  Product(
    "Headphones",
    999,
    "Comfortable headphones with clear sound.",
    Icons.headphones,
  ),
  Product(
    "Mobile Phone",
    15999,
    "Experience smart technology.",
    Icons.phone_android,
  ),
  Product(
    "Laptop",
    45999,
    "Powerful laptop for everyday work.",
    Icons.laptop,
  ),
];

// MAIN APP

class ShopEasyApp extends StatefulWidget {
  const ShopEasyApp({super.key});

  @override
  State<ShopEasyApp> createState() => _ShopEasyAppState();
}

class _ShopEasyAppState extends State<ShopEasyApp> {
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "ShopEasy",
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode:
          isDark ? ThemeMode.dark : ThemeMode.light,
      home: OnboardingScreen(
        onThemeChanged: (value) {
          setState(() => isDark = value);
        },
        isDark: isDark,
      ),
    );
  }
}

// ONBOARDING SCREEN

class OnboardingScreen extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const OnboardingScreen({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(size.width * 0.07),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_bag_rounded,
                  size: size.width * 0.28,
                  color: AppTheme.primary,
                ),
                const SizedBox(height: 30),
                const Text(
                  "Welcome to ShopEasy!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Discover amazing products and enjoy a wonderful shopping experience.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        pageRoute(
                          MainScreen(
                            isDark: isDark,
                            onThemeChanged: onThemeChanged,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Get Started",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// PAGE TRANSITION

Route pageRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (_, animation, secondaryAnimation) => page,
    transitionsBuilder:
        (_, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 350),
  );
}

// MAIN NAVIGATION

class MainScreen extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const MainScreen({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final List<Product> cartItems = [];

  void addToCart(Product product) {
    setState(() {
      cartItems.add(product);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${product.name} added to cart!"),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void removeFromCart(Product product) {
    setState(() {
      cartItems.remove(product);
    });
  }

  void openDetails(Product product) {
    Navigator.push(
      context,
      pageRoute(
        DetailsScreen(
          product: product,
          onAdd: () => addToCart(product),
        ),
      ),
    );
  }

  void openCart() {
    Navigator.push(
      context,
      pageRoute(
        CartScreen(
          items: cartItems,
          onRemove: removeFromCart,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: selectedIndex == 0
            ? HomeScreen(
                key: const ValueKey("home"),
                cartCount: cartItems.length,
                onOpenCart: openCart,
                onOpenDetails: openDetails,
              )
            : ProfileScreen(
                key: const ValueKey("profile"),
                isDark: widget.isDark,
                onThemeChanged: widget.onThemeChanged,
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

// HOME FEED

class HomeScreen extends StatefulWidget {
  final int cartCount;
  final VoidCallback onOpenCart;
  final ValueChanged<Product> onOpenDetails;

  const HomeScreen({
    super.key,
    required this.cartCount,
    required this.onOpenCart,
    required this.onOpenDetails,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchText = "";

  @override
  Widget build(BuildContext context) {
    final filteredProducts = products.where((product) {
      return product.name.toLowerCase().contains(
            searchText.toLowerCase(),
          );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "ShopEasy",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: widget.onOpenCart,
                icon: const Icon(Icons.shopping_cart),
              ),
              if (widget.cartCount > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      "${widget.cartCount}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final columns =
              constraints.maxWidth > 600 ? 3 : 2;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Find Your Products",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search products",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Popular Products",
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                if (filteredProducts.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text("No products found"),
                    ),
                  ),

                GridView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(),
                  itemCount: filteredProducts.length,
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          widget.onOpenDetails(product);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Hero(
                                tag: product.name,
                                child: Icon(
                                  product.icon,
                                  size: 55,
                                  color: AppTheme.primary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                product.name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "₹${product.price.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text("View Details"),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ITEM DETAILS

class DetailsScreen extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;

  const DetailsScreen({
    super.key,
    required this.product,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Item Details"),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              Hero(
                tag: product.name,
                child: Icon(
                  product.icon,
                  size: width * 0.35,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 25),
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                "₹${product.price.toStringAsFixed(0)}",
                style: const TextStyle(
                  fontSize: 25,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                product.description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text("Add to Cart"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// USER PROFILE

class ProfileScreen extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const ProfileScreen({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 55,
            child: Icon(Icons.person, size: 60),
          ),
          const SizedBox(height: 15),
          const Text(
            "ShopEasy User",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            "user@example.com",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 25),
          Center(
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Edit Profile selected"),
                  ),
                );
              },
              child: const Text("Edit Profile"),
            ),
          ),
          const Divider(height: 40),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text("Dark Mode"),
            value: isDark,
            onChanged: onThemeChanged,
          ),
          const ListTile(
            leading: Icon(Icons.settings),
            title: Text("Settings"),
          ),
          const ListTile(
            leading: Icon(Icons.help_outline),
            title: Text("Help & Support"),
          ),
          const ListTile(
            leading: Icon(Icons.logout),
            title: Text("Logout"),
          ),
        ],
      ),
    );
  }
}

// SHOPPING CART

class CartScreen extends StatefulWidget {
  final List<Product> items;
  final ValueChanged<Product> onRemove;

  const CartScreen({
    super.key,
    required this.items,
    required this.onRemove,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final total = widget.items.fold<double>(
      0,
      (sum, product) => sum + product.price,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cart"),
      ),
      body: widget.items.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                  ),
                  SizedBox(height: 15),
                  Text(
                    "Your Cart is Empty!",
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.items.length,
                    itemBuilder: (context, index) {
                      final product = widget.items[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Icon(
                            product.icon,
                            color: AppTheme.primary,
                            size: 35,
                          ),
                          title: Text(product.name),
                          subtitle: Text(
                            "₹${product.price.toStringAsFixed(0)}",
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              setState(() {
                                widget.onRemove(product);
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        "Total: ₹${total.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Order placed successfully!",
                                ),
                              ),
                            );
                          },
                          child: const Text("Place Order"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}