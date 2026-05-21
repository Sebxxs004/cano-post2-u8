/// product_model.dart
/// Modelo de datos que representa un producto del catálogo.
/// La función factory [Product.fromJson] se utiliza dentro del isolate
/// secundario para parsear cada elemento del JSON sin bloquear el UI thread.
class Product {
  final int id;
  final String name;
  final double price;

  const Product({
    required this.id,
    required this.name,
    required this.price,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as int,
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
      );
}
