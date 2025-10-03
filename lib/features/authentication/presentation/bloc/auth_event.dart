import 'package:equatable/equatable.dart';
import '../../../../shared/enums/user_type.dart';
import '../../../../core/models/user_model.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final UserType userType;

  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.userType,
  });

  @override
  List<Object?> get props => [name, email, password, userType];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  const AuthPasswordResetRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class AuthUserProfileRequested extends AuthEvent {
  final String userId;

  const AuthUserProfileRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class AuthUpdateProfileRequested extends AuthEvent {
  final UserModel user;

  const AuthUpdateProfileRequested({required this.user});

  @override
  List<Object?> get props => [user];
}
