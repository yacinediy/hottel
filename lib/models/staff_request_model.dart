import 'package:cloud_firestore/cloud_firestore.dart';

class StaffRequestModel {
  final String id;
  final String userId;
  final String pdfIdCardUrl;
  final String pdfHouseDocumentUrl;
  final String status; // pending, approved, rejected
  final DateTime submittedAt;
  final DateTime? reviewedAt;
  final String? reviewedByAdminId;

  StaffRequestModel({
    required this.id,
    required this.userId,
    required this.pdfIdCardUrl,
    required this.pdfHouseDocumentUrl,
    required this.status,
    required this.submittedAt,
    this.reviewedAt,
    this.reviewedByAdminId,
  });

  factory StaffRequestModel.fromMap(Map<String, dynamic> data, String id) {
    return StaffRequestModel(
      id: id,
      userId: data['userId'],
      pdfIdCardUrl: data['pdfIdCardUrl'],
      pdfHouseDocumentUrl: data['pdfHouseDocumentUrl'],
      status: data['status'],
      submittedAt: (data['submittedAt'] as Timestamp).toDate(),
      reviewedAt: data['reviewedAt'] == null
          ? null
          : (data['reviewedAt'] as Timestamp).toDate(),
      reviewedByAdminId: data['reviewedByAdminId'],
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'pdfIdCardUrl': pdfIdCardUrl,
    'pdfHouseDocumentUrl': pdfHouseDocumentUrl,
    'status': status,
    'submittedAt': submittedAt,
    'reviewedAt': reviewedAt,
    'reviewedByAdminId': reviewedByAdminId,
  };
}
