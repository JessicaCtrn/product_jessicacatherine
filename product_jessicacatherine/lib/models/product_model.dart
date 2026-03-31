class Product {
  final int id;
  final String title;
  final double price;
  final String category;
  final String image;
  final double rating;
  final int count;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.image,
    required this.rating,
    required this.count,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      price: (json['price'] as num).toDouble(),
      category: json['category'],
      image: json['image'],
      rating: (json['rating']['rate'] as num).toDouble(),
      count: (json['rating']['count'] as num).toInt(),
    );
  }

  bool get isExpensive => price > 50;

  String getShortTitle() {
    if (title.length <= 35) {
      return title;
    }
    return '${title.substring(0, 35)}...';
  }
}

Map<String, dynamic> productToJson(Product product) {
  return {
    'id': product.id,
    'title': product.title,
    'price': product.price,
    'category': product.category,
    'image': product.image,
    'rating': {'rate': product.rating, 'count': product.count},
  };
}
