import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.image,
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? image;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? username : name;
  }

  String get initials {
    final letters = <String>[
      if (firstName.isNotEmpty) firstName[0],
      if (lastName.isNotEmpty) lastName[0],
    ];
    if (letters.isEmpty && username.isNotEmpty) letters.add(username[0]);
    if (letters.isEmpty) return '?';
    return letters.join().toUpperCase();
  }

  @override
  List<Object?> get props =>
      <Object?>[id, username, email, firstName, lastName, image];
}
