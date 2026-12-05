import 'package:material_ui/material_ui.dart';

String featureText(
  BuildContext context, {
  required String uk,
  required String ru,
  required String en,
}) {
  switch (Localizations.localeOf(context).languageCode) {
    case 'uk':
      return uk;
    case 'ru':
      return ru;
    default:
      return en;
  }
}
