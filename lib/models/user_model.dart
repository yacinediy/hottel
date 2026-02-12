class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // guest, staff, admin
  final String? phone;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? staffApprovedDate;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
    this.staffApprovedDate,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      role: map['role'],
      phone: map['phone'],
      isVerified: map['isVerified'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      staffApprovedDate: map['staffApprovedDate'] == null
          ? null
          : DateTime.parse(map['staffApprovedDate']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'isVerified': isVerified,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'staffApprovedDate': staffApprovedDate?.toIso8601String(),
    };
  }
}
