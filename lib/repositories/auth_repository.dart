import 'package:firebase_auth/firebase_auth.dart';
import '../auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository({AuthService? authService})
      : _authService = authService ?? AuthService();

  Stream<User?> get userStream => _authService.authStateChanges;

  User? get currentUser => _authService.currentUser;

  Future<UserCredential?> signInWithGoogle() => _authService.signInWithGoogle();

  Future<void> signOut() => _authService.signOut();
}
