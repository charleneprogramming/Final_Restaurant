class Restaurant {
  final int id;
  final String name;
  final String address;
  final String type;
  final String imageUrl;

  Restaurant({
    required this.id,
    required this.name,
    required this.address,
    required this.type,
    required this.imageUrl,
  });

  factory Restaurant.fromMap(Map<String, dynamic> map) {
    final int id = map['restaurantID'] ?? 0;
    return Restaurant(
      id: id,
      name: map['restaurantName'] ?? 'Unknown Restaurant',
      address: map['address'] ?? 'No address available',
      type: map['type'] ?? 'N/A',
      // Generate a consistent placeholder image based on the restaurant ID
      imageUrl: 'https://picsum.photos/seed/$id/200/200',
    );
  }
}
