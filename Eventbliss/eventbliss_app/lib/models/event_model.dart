class EventModel {
  final int id;
  final String title;
  final String description;
  final String location;
  final DateTime eventDate;
  final double price;
  final int availableTickets;
  final String imageUrl;
  final int favoriteCount;
  final bool isFavorited;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.eventDate,
    required this.price,
    required this.availableTickets,
    required this.imageUrl,
    this.favoriteCount = 0,
    this.isFavorited = false,
  });

  // Necessary for Optimistic UI updates (toggling heart locally)
  EventModel copyWith({
    int? id,
    String? title,
    String? description,
    String? location,
    DateTime? eventDate,
    double? price,
    int? availableTickets,
    String? imageUrl,
    int? favoriteCount,
    bool? isFavorited,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      eventDate: eventDate ?? this.eventDate,
      price: price ?? this.price,
      availableTickets: availableTickets ?? this.availableTickets,
      imageUrl: imageUrl ?? this.imageUrl,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      isFavorited: isFavorited ?? this.isFavorited,
    );
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? "",
      location: json['location'] ?? "",
      eventDate: json['eventDate'] != null 
          ? DateTime.parse(json['eventDate']) 
          : DateTime.now(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      availableTickets: json['availableTickets'] ?? 0,
      imageUrl: json['imageUrl'] ?? "",
      favoriteCount: json['favoriteCount'] ?? 0,
      // THE FIX: Check both common JSON keys sent by Spring Boot
      isFavorited: json['isFavorite'] ?? json['favorite'] ?? false,
    );
  }
}