import '../../../../core/error/exceptions.dart';
import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.username,
    required super.email,
    required super.firstName,
    required super.lastName,
    super.image,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! int) {
      throw const ParsingException('User payload is missing a numeric id');
    }
    return UserModel(
      id: id,
      username: _asString(json['username']),
      email: _asString(json['email']),
      firstName: _asString(json['firstName']),
      lastName: _asString(json['lastName']),
      image: json['image'] is String ? json['image'] as String : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'username': username,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'image': image,
      };

  static String _asString(Object? value) => value is String ? value : '';
}
