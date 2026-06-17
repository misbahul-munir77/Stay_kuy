class FavoriteItem {
  final String id;
  final String name;
  final String location;
  final double rating;
  final int price;
  final String imageUrl;

  FavoriteItem({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.price,
    required this.imageUrl,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'rating': rating,
      'price': price,
      'imageUrl': imageUrl,
    };
  }

  // Create from JSON
  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      rating: (json['rating'] as num).toDouble(),
      price: json['price'] as int,
      imageUrl: json['imageUrl'] as String,
    );
  }
}

