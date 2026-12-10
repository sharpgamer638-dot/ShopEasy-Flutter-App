import 'package:hive/hive.dart';

/// Product model. Stored in Hive using the hand-written [ProductAdapter]
/// below, so no build_runner / code generation is needed (phone-friendly).
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final double rating;
  final int ratingCount;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    this.rating = 0,
    this.ratingCount = 0,
  });

  /// Works with the FakeStore API format:
  /// { id, title, price, description, category, image, rating: {rate, count} }
  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingJson = json['rating'];
    double rate = 0;
    int count = 0;
    if (ratingJson is Map) {
      rate = (ratingJson['rate'] as num?)?.toDouble() ?? 0;
      count = (ratingJson['count'] as num?)?.toInt() ?? 0;
    }
    return Product(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
      rating: rate,
      ratingCount: count,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'description': description,
        'category': category,
        'image': image,
        'rating': {'rate': rating, 'count': ratingCount},
      };

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Hive adapter for [Product] (typeId 0).
class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 0;

  @override
  Product read(BinaryReader reader) {
    return Product(
      id: reader.readInt(),
      title: reader.readString(),
      price: reader.readDouble(),
      description: reader.readString(),
      category: reader.readString(),
      image: reader.readString(),
      rating: reader.readDouble(),
      ratingCount: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeInt(obj.id)
      ..writeString(obj.title)
      ..writeDouble(obj.price)
      ..writeString(obj.description)
      ..writeString(obj.category)
      ..writeString(obj.image)
      ..writeDouble(obj.rating)
      ..writeInt(obj.ratingCount);
  }
}
