import 'package:material_ui/material_ui.dart';

import '../../data/models/person.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'botanical_painter.dart';
import 'interest_chip.dart';

class ProfileDetails extends StatelessWidget {
  const ProfileDetails(this.person, {super.key});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: panel(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 17,
                    color: rose,
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.sectionAboutLabel, style: label(rose)),
                ],
              ),
              const SizedBox(height: 14),
              Text(l10n.aboutPerson(person.name), style: serif(28)),
              if (person.bio.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  person.bio,
                  style: const TextStyle(
                    fontSize: 14,
                    color: muted,
                    height: 1.65,
                  ),
                ),
              ],
              if (person.job.isNotEmpty) ...[
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Icon(
                      Icons.work_outline_rounded,
                      size: 16,
                      color: muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        person.job,
                        style: const TextStyle(fontSize: 13, color: ink),
                      ),
                    ),
                  ],
                ),
              ],
              if (person.interests.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, color: line),
                ),
                Text(l10n.sectionInterests, style: serif(19)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [for (final t in person.interests) InterestChip(t)],
                ),
              ],
            ],
          ),
        ),
        if (person.prompt.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xfff4e6e7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xffe9d3d5)),
            ),
            child: Stack(
              children: [
                const Positioned(
                  right: -9,
                  bottom: -10,
                  width: 90,
                  height: 108,
                  child: CustomPaint(painter: BotanicalPainter()),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(23, 18, 52, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.format_quote_rounded,
                            color: rose,
                            size: 24,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.sectionIdealDateLabel,
                              style: label(rose),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        person.prompt,
                        style: serif(
                          19,
                          italic: true,
                          color: const Color(0xff69454d),
                        ).copyWith(height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
