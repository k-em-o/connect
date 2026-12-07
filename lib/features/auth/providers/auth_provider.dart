import 'package:flutter_riverpod/legacy.dart';

import '../../../core/auth/auth_service.dart';

/// Riverpod provider for the auth state (auth screens and shared UI read it).
final authProvider = ChangeNotifierProvider<AuthService>(
  (ref) => AuthService(),
);
