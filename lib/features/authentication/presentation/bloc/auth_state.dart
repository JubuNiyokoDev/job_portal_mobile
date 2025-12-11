import 'package:equatable/equatable.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserProfileEntity? userProfile;

  const AuthAuthenticated(this.userProfile);

  @override
  List<Object?> get props => [userProfile];
}

class AuthAuthenticatedWithUsers extends AuthState {
  final List<UserProfileEntity> users;

  const AuthAuthenticatedWithUsers(this.users);

  @override
  List<Object?> get props => [users];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
