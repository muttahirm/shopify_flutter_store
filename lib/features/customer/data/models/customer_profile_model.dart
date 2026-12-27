import '../../domain/entities/customer_profile.dart';

class CustomerProfileModel {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? email;

  const CustomerProfileModel({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
  });

  factory CustomerProfileModel.fromJson(Map<String, dynamic> json) {
    final emailAddress = json['emailAddress'] as Map<String, dynamic>?;

    return CustomerProfileModel(
      id: json['id'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: emailAddress?['emailAddress'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'emailAddress': email == null ? null : {'emailAddress': email},
    };
  }

  CustomerProfile toEntity() {
    return CustomerProfile(
      id: id,
      firstName: firstName ?? '',
      lastName: lastName ?? '',
      email: email ?? '',
    );
  }
}
