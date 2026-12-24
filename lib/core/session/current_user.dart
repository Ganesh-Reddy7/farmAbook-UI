import 'package:farmabook/models/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_manager.dart';

/// The signed-in user. Invalidate after changing the stored login.
final currentUserProvider =
    FutureProvider.autoDispose<User?>((_) => SessionManager.getUser());
