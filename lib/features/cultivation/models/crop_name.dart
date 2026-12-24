import 'package:farmabook/core/l10n/texts.dart';

final _scripts = {
  'te': RegExp('[\u0C00-\u0C7F]'),
  'hi': RegExp('[\u0900-\u097F]'),
};

/// The backend sends the English crop name and the one used in the farmer's
/// state. The second is shown when it is in the language of the app.
String cropNameFrom(String? english, String? local) {
  final script = _scripts[appTexts.localeName];
  if (local != null && script != null && script.hasMatch(local)) return local;
  return english ?? appTexts.unknownCrop;
}
