import 'package:cloud_firestore/cloud_firestore.dart';

class MessagesModel {
  final String id; // Firestore document ID
  final String userEmail; // Email of sender
  final String message; // Message content
  final DateTime createdAt; // Timestamp

  MessagesModel({
    required this.id,
    required this.userEmail,
    required this.message,
    required this.createdAt,
  });

  // Convert Firestore Document -> Model
  factory MessagesModel.fromMap(Map<String, dynamic> map, String id) {
    return MessagesModel(
      id: id,
      userEmail: map['userEmail'] ?? '',
      message: map['message'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  // Convert Model -> Firestore Document
  Map<String, dynamic> toMap() {
    return {'userEmail': userEmail, 'message': message, 'createdAt': createdAt};
  }
}
