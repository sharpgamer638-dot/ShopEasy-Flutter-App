import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductApi {
  static const String _url = 'https://fakestoreapi.com/products';

  static Future<List<Product>> fetchProducts() async {
    final response =
        await http.get(Uri.parse(_url)).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Server error ${response.statusCode}');
    }
    final List data = jsonDecode(response.body) as List;
    return data
        .map((e) => Product.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}