class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.gstNumber,
    required this.isActive,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String gstNumber;
  final bool isActive;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      gstNumber: json['gstNumber']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
