import '../../../../core/error/exceptions.dart';
import '../../domain/entities/auth_session.dart';
import 'user_model.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required UserModel super.user,
    required super.accessToken,
    super.refreshToken,
  });

  factory AuthSessionModel.fromLoginResponse(Map<String, dynamic> json) {
    final accessToken = json['accessToken'] ?? json['token'];
    if (accessToken is! String || accessToken.isEmpty) {
      throw const ParsingException('Login response did not contain an access token');
    }
    return AuthSessionModel(
      user: UserModel.fromJson(json),
      accessToken: accessToken,
      refreshToken: json['refreshToken'] is String ? json['refreshToken'] as String : null,
    );
  }

  factory AuthSessionModel.fromCacheJson(Map<String, dynamic> json) {
    final accessToken = json['accessToken'];
    final user = json['user'];
    if (accessToken is! String || user is! Map) {
      throw const ParsingException('Cached session is malformed');
    }
    return AuthSessionModel(
      user: UserModel.fromJson(Map<String, dynamic>.from(user)),
      accessToken: accessToken,
      refreshToken: json['refreshToken'] is String ? json['refreshToken'] as String : null,
    );
  }

  Map<String, dynamic> toCacheJson() => <String, dynamic>{
        'user': (user as UserModel).toJson(),
        'accessToken': accessToken,
        'refreshToken': refreshToken,
      };
}
