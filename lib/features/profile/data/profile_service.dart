import 'dart:convert';
import 'dart:typed_data';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/session/session_manager.dart';
import 'package:farmabook/core/utils/formatters.dart';

import '../models/farmer_profile.dart';

/// The signed-in user's own account. Errors are thrown as ApiException.
class ProfileService {
  ProfileService({this.api = const ApiClient()});

  final ApiClient api;

  Future<FarmerProfile> getFarmerProfile() async =>
      FarmerProfile.fromJson(await api.get('/farmers/me'));

  /// Also updates the stored login, which the header shows.
  Future<void> updateAccount(
      {required String name, required String email}) async {
    final saved =
        await api.patch('/users/me', body: {'username': name, 'email': email});
    await SessionManager.updateUser(Map<String, dynamic>.from(saved));
  }

  /// Details that are null keep their saved value.
  Future<void> updateFarmerDetails({
    DateTime? dateOfBirth,
    Gender? gender,
    String? aadhaarNumber,
    double? farmSizeInAcres,
    String? pincode,
    String? villageId,
  }) async {
    final changes = {
      if (dateOfBirth != null) 'dateOfBirth': apiDate(dateOfBirth),
      if (gender != null) appTexts.missingGender: gender.code,
      if (aadhaarNumber != null) 'aadhaarNumber': aadhaarNumber,
      if (farmSizeInAcres != null) 'farmSizeInAcres': farmSizeInAcres,
      if (pincode != null) appTexts.missingPincode: pincode,
      if (villageId != null) 'villageId': villageId,
    };
    if (changes.isNotEmpty) await api.patch('/farmers/me', body: changes);
  }

  /// Null when the user has no photo.
  Future<Uint8List?> getPhoto() async {
    final data = await api.get('/users/me/photo');
    return data == null ? null : base64Decode(data['image']);
  }

  Future<void> savePhoto(Uint8List photo) =>
      api.put('/users/me/photo', body: {'image': base64Encode(photo)});

  Future<void> deletePhoto() => api.delete('/users/me/photo');

  Future<void> changePassword(String current, String next) =>
      _withPassword('/users/me/password',
          {'currentPassword': current, 'newPassword': next});

  /// Stops the login. The backend keeps the records.
  Future<void> closeAccount(String password) =>
      _withPassword('/users/me/close', {'password': password});

  Future<void> _withPassword(String path, Map<String, String> body) async {
    try {
      await api.post(path, body: body);
    } on ApiException catch (e) {
      throw switch (e.message) {
        'INVALID_CREDENTIALS' =>
          ApiException(appTexts.errorWrongPassword,
              statusCode: e.statusCode),
        'ACCOUNT_LOCKED' => ApiException(
            appTexts.errorTooManyWrong,
            statusCode: e.statusCode),
        _ => e,
      };
    }
  }
}
