import 'package:latlong2/latlong.dart';

enum PostType { idea, need, resource }

enum ExchangeMode { trade, rent, free, donate }

class Post {
  final String id;
  final String title;
  final String description;
  final PostType type;
  final String category;
  final ExchangeMode? exchangeMode;
  final double? price;
  final LatLng location;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.category,
    this.exchangeMode,
    this.price,
    required this.location,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}