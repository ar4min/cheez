import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService authService;

  AuthBloc({required this.authService}) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthSendOtpRequested>(_onSendOtpRequested);
    on<AuthVerifyOtpRequested>(_onVerifyOtpRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final isLoggedIn = await authService.isLoggedIn();

      if (isLoggedIn) {
        final user = await authService.getCurrentUser();
        if (user != null) {
          emit(AuthAuthenticated(user));
        } else {
          emit(AuthUnauthenticated());
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onSendOtpRequested(
    AuthSendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('🔵 AuthBloc: _onSendOtpRequested called with phone: ${event.phoneNumber}');
    print('🔵 AuthBloc: Current state before emit: ${state.runtimeType}');

    emit(AuthLoading());
    print('🟡 AuthBloc: Emitted AuthLoading state');

    // Add a small delay to ensure state propagates
    await Future.delayed(const Duration(milliseconds: 100));
    print('🟡 AuthBloc: State after AuthLoading: ${state.runtimeType}');

    try {
      final success = await authService.sendOtp(event.phoneNumber);
      print('🟢 AuthBloc: sendOtp returned success: $success');

      if (success) {
        print('✅ AuthBloc: About to emit AuthOtpSent state');
        print('✅ AuthBloc: Current state before AuthOtpSent: ${state.runtimeType}');
        emit(AuthOtpSent(event.phoneNumber));
        print('✅ AuthBloc: AuthOtpSent state emitted');

        // Verify the state changed
        await Future.delayed(const Duration(milliseconds: 100));
        print('✅ AuthBloc: State after AuthOtpSent emit: ${state.runtimeType}');
      } else {
        print('❌ AuthBloc: Phone number validation failed');
        emit(const AuthError('شماره موبایل نامعتبر است'));
      }
    } catch (e) {
      print('❌ AuthBloc: Exception caught: $e');
      emit(AuthError('خطا در ارسال کد: ${e.toString()}'));
    }
  }

  Future<void> _onVerifyOtpRequested(
    AuthVerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final user = await authService.verifyOtp(event.phoneNumber, event.otp);

      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthError('کد وارد شده صحیح نیست'));
      }
    } catch (e) {
      emit(AuthError('خطا در تایید کد: ${e.toString()}'));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await authService.logout();
    emit(AuthUnauthenticated());
  }
}
