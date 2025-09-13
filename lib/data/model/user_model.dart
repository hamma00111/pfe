import 'package:cmandi/core/constants/user_role.dart';
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String? phone;
  final UserRole role;
  final DateTime? dateOfBirth;
  final String? establishmentId;
  final String? sex;
  final List<String>? orderIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? profileImageUrl;

  const UserModel({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.role,
    this.dateOfBirth,
    this.establishmentId,
    this.sex,
    this.orderIds,
    this.createdAt,
    this.updatedAt,
    this.profileImageUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      phone: json['phone'],
      role: UserRole.fromString(json['role']),
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'])
          : null,
      establishmentId: json['establishment_id'],
      sex: json['sex'],
      orderIds: json['order_ids'] != null
          ? List<String>.from(json['order_ids'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      profileImageUrl: json['profile_image_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'first_name': firstName, // Correction: utiliser first_name
      'last_name': lastName, // Correction: utiliser last_name
      'phone': phone,
      'role': role.toString(),
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'establishment_id': establishmentId,
      'sex': sex,
      'order_ids': orderIds,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'profile_image_url': profileImageUrl, // Nouveau champ
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? username,
    String? firstName,
    String? lastName,
    String? phone,
    UserRole? role,
    DateTime? dateOfBirth,
    String? establishmentId,
    String? sex,
    List<String>? orderIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? profileImageUrl, // Nouveau champ
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName, // Correction: inclure firstName
      lastName: lastName ?? this.lastName, // Correction: inclure lastName
      phone: phone ?? this.phone,
      role: role ?? this.role,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      establishmentId: establishmentId ?? this.establishmentId,
      sex: sex ?? this.sex,
      orderIds: orderIds ?? this.orderIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl, // Nouveau champ
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    username,
    firstName, // Ajout à la liste des props
    lastName, // Ajout à la liste des props
    phone,
    role,
    dateOfBirth,
    establishmentId,
    sex,
    orderIds,
    createdAt,
    updatedAt,
    profileImageUrl, // Nouveau champ
  ];
}
