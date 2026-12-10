import 'product.dart';

/// Loading / success / offline / error states used by the UI.
enum ViewStatus { initial, loading, success, offline, error }

/// Authentication states.
enum AuthStatus { unknown, loading, authenticated, unauthenticated, error }

/// One line in the cart: a product and how many of it.
class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        product: Product.fromJson(
            Map<String, dynamic>.from(json['product'] as Map)),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}
