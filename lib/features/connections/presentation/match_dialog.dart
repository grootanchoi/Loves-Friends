import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../data/models/person.dart';
import '../../../l10n/app_localizations.dart';

Future<bool?> showMatchDialog(
  BuildContext context, {
  required Person me,
  required Person matchedPerson,
}) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: paper,
      contentPadding: const EdgeInsets.fromLTRB(24, 30, 24, 6),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Avatar(me.photo, size: 60),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.favorite, color: rose),
              ),
              Avatar(matchedPerson.photo, size: 60),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            l10n.matchDialogTitle,
            textAlign: TextAlign.center,
            style: serif(25),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.matchDialogBody(matchedPerson.name),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l10n.matchDialogKeepExploring),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(l10n.matchDialogMessage),
        ),
      ],
    ),
  );
}
