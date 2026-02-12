import 'package:cloud_firestore/cloud_firestore.dart';

class HouseModel {
  final String id;
  final String ownerId;
  final String title;
  final String description;
  final int roomsCount;
  final List<String> images;
  final List<String> features;
  final double price;
  final DateTime createdAt;

  final String? localisation;
  final int? capacity;

  HouseModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.roomsCount,
    required this.images,
    required this.features,
    required this.price,
    required this.createdAt,
    this.localisation,
    this.capacity,
  });

  factory HouseModel.fromMap(Map<String, dynamic> map, String id) {
    return HouseModel(
      id: id,
      ownerId: map['ownerId'],
      title: map['title'],
      description: map['description'],
      roomsCount: map['roomsCount'],
      images: List<String>.from(map['images'] ?? []),
      features: List<String>.from(map['features'] ?? []),
      price: (map['price'] ?? 0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),

      // read nullable values safely
      localisation: map['localisation'],
      capacity: map['capacity'],
    );
  }

  get reservations => null;

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'title': title,
      'description': description,
      'roomsCount': roomsCount,
      'images': images,
      'features': features,
      'price': price,
      'createdAt': createdAt,

      // write only if not null to avoid clutter
      if (localisation != null) 'localisation': localisation,
      if (capacity != null) 'capacity': capacity,
    };
  }
}
