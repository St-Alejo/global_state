// lib/models/product_model.dart

class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  int stock;

  /// URL de la imagen del producto.
  /// Ejemplo: 'https://tu-servidor.com/imagenes/acetaminofen.png'
  /// Déjalo en null para mostrar el ícono por defecto.
  final String? imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    this.imageUrl,
  });
}
