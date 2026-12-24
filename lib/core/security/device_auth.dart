import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

enum DeviceAuthResult {
  confirmed,

  /// Cancelled, not recognised or tried too often.
  refused,

  /// The phone has no screen lock set up.
  unavailable,
}

/// Fingerprint, face or the PIN of the phone.
class DeviceAuth {
  final _auth = LocalAuthentication();

  Future<DeviceAuthResult> ask(String reason) async {
    try {
      final ok = await _auth.authenticate(
          localizedReason: reason, persistAcrossBackgrounding: true);
      return ok ? DeviceAuthResult.confirmed : DeviceAuthResult.refused;
    } on LocalAuthException catch (e) {
      return e.code == LocalAuthExceptionCode.noCredentialsSet
          ? DeviceAuthResult.unavailable
          : DeviceAuthResult.refused;
    } on PlatformException {
      return DeviceAuthResult.unavailable;
    } on MissingPluginException {
      return DeviceAuthResult.unavailable;
    }
  }
}

final deviceAuthProvider = Provider((_) => DeviceAuth());
