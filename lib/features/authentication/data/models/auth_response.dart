import 'package:equatable/equatable.dart';

class AuthResponse extends Equatable {
  final String status;
  final String message;
  final String accessToken;
  final String refreshToken;
  final dynamic
  data; // Pour les endpoints qui renvoient des données supplémentaires

  const AuthResponse({
    required this.status,
    required this.message,
    required this.accessToken,
    required this.refreshToken,
    this.data,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      status: json['status'] as String,
      message: json['message'] as String,
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      data: json['data'],
    );
  }

  @override
  List<Object?> get props => [status, message, accessToken, refreshToken, data];
}
