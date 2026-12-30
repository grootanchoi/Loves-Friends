import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/person.dart';
import '../../../l10n/app_localizations.dart';

class ReportSubmission {
  const ReportSubmission({required this.reason, required this.note});

  final ReportReason reason;
  final String note;
}

Future<ReportSubmission?> showReportUserSheet(
  BuildContext context, {
  required Person person,
}) {
  return showModalBottomSheet<ReportSubmission>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _ReportSheetBody(person: person),
  );
}

class _ReportSheetBody extends StatefulWidget {
  const _ReportSheetBody({required this.person});

  final Person person;

  @override
  State<_ReportSheetBody> createState() => _ReportSheetBodyState();
}

class _ReportSheetBodyState extends State<_ReportSheetBody> {
  ReportReason _reason = ReportReason.spam;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _reasonLabel(AppLocalizations l10n, ReportReason r) => switch (r) {
    ReportReason.spam => l10n.reportReasonSpam,
    ReportReason.fake => l10n.reportReasonFake,
    ReportReason.harassment => l10n.reportReasonHarassment,
    ReportReason.inappropriatePhoto => l10n.reportReasonInappropriatePhoto,
    ReportReason.underage => l10n.reportReasonUnderage,
    ReportReason.other => l10n.reportReasonOther,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.reportTitle(widget.person.name), style: serif(24)),
            const SizedBox(height: 6),
            Text(
              l10n.reportSubtitle,
              style: const TextStyle(color: muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (v) {
                if (v != null) setState(() => _reason = v);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final r in ReportReason.values)
                    RadioListTile<ReportReason>(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: r,
                      title: Text(_reasonLabel(l10n, r)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              maxLength: 500,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: l10n.reportNoteHint,
                counterText: '',
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                ReportSubmission(reason: _reason, note: _note.text.trim()),
              ),
              child: Text(l10n.reportSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
