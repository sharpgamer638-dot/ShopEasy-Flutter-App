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

  factory Product.fromMap(Map<String, dynamic> map) {
    double rate = 0;
    int count = (map['ratingCount'] as num?)?.toInt() ?? 0;
    final r = map['rating'];
    if (r is Map) {
      rate = (r['rate'] as num?)?.toDouble() ?? 0;
      count = (r['count'] as num?)?.toInt() ?? count;
    } else if (r is num) {
      rate = r.toDouble();
    }
    return Product(
      id: (map['id'] as num).toInt(),
      title: (map['title'] ?? '').toString(),
      price: (map['price'] as num?)?.toDouble() ?? 0,
      description: (map['description'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      image: (map['image'] ?? '').toString(),
      rating: rate,
      ratingCount: count,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) =>
      Product.fromMap(json);

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'price': price,
        'description': description,
        'category': category,
        'image': image,
        'rating': rating,
        'ratingCount': ratingCount,
      };

  Map<String, dynamic> toJson() => toMap();

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}