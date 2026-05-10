import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthCodeSent extends AuthState {
  final String phoneNumber;
  final String verificationId;
  final dynamic confirmationResult; // ConfirmationResult for Web

  const AuthCodeSent({
    required this.phoneNumber,
    required this.verificationId,
    this.confirmationResult,
  });

  @override
  List<Object?> get props => [phoneNumber, verificationId, confirmationResult];
}

class AuthSuccess extends AuthState {
  final String uid;

  const AuthSuccess({required this.uid});

  @override
  List<Object?> get props => [uid];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
