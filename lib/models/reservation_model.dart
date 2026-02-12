import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationModel {
  final String id;
  final String userId;
  final String staffId;
  final String houseId;
  final DateTime dateStart;
  final DateTime dateEnd;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReservationModel({
    required this.id,
    required this.userId,
    required this.staffId,
    required this.houseId,
    required this.dateStart,
    required this.dateEnd,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReservationModel.fromMap(Map<String, dynamic> map, String id) {
    return ReservationModel(
      id: id,
      userId: map['userId'],
      staffId: map['staffId'],
      houseId: map['houseId'],
      dateStart: (map['dateStart'] as Timestamp).toDate(),
      dateEnd: (map['dateEnd'] as Timestamp).toDate(),
      status: map['status'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'staffId': staffId,
    'houseId': houseId,
    'dateStart': dateStart,
    'dateEnd': dateEnd,
    'status': status,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
