import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/assistant_service.dart';

final assistantServiceProvider = Provider((_) => const AssistantService());

/// Whether typed questions can be answered now.
final assistantReadyProvider = FutureProvider.autoDispose<bool>(
    (ref) => ref.watch(assistantServiceProvider).isReady());
