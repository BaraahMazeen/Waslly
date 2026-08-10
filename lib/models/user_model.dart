import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String role;
  final String status;
  final DateTime createdAt;
  final String email;
  final String phone;
  final String name;
  final String nationalId;

  // Driver only
  final String? vehicleType;
  final String? vehiclePlate;
  final String? licenseNumberDriver;
  final String? licenseExpiryDriver;
  final String? vehicleImage;

  UserModel({
    required this.uid,
    required this.role,
    required this.status,
    required this.createdAt,
    required this.email,
    required this.phone,
    required this.name,
    required this.nationalId,
    this.vehicleType,
    this.vehiclePlate,
    this.licenseNumberDriver,
    this.licenseExpiryDriver,
    this.vehicleImage,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'role': role,
      'status': status,
      'createdAt': createdAt,
      'email': email,
      'phone': phone,
      'name': name,
      'nationalId': nationalId,
      if (vehicleType != null) 'vehicleType': vehicleType,
      if (vehiclePlate != null) 'vehiclePlate': vehiclePlate,
      if (licenseNumberDriver != null) 'licenseNumberDriver': licenseNumberDriver,
      if (licenseExpiryDriver != null) 'licenseExpiryDriver': licenseExpiryDriver,
      if (vehicleImage != null) 'vehicleImage': vehicleImage,
    };
  }

  factory UserModel.fromJson(String uid, Map<String, dynamic> json) {
    return UserModel(
      uid: uid,
      role: json['role'] ?? '',
      status: json['status'] ?? 'new',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      name: json['name'] ?? '',
      nationalId: json['nationalId'] ?? '',
      vehicleType: json['vehicleType'],
      vehiclePlate: json['vehiclePlate'],
      licenseNumberDriver: json['licenseNumberDriver'],
      licenseExpiryDriver: json['licenseExpiryDriver'],
      vehicleImage: json['vehicleImage'],
    );
  }
}