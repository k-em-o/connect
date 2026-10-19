import 'package:flutter_riverpod/legacy.dart';

import 'auth_service.dart';

final authProvider = ChangeNotifierProvider<AuthService>(
  (ref) => AuthService(),
);
