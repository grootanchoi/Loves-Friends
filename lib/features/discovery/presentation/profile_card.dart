import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/activity_status.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../data/models/person.dart';
import '../../../l10n/app_localizations.dart';

class ProfileCard extends StatefulWidget {
  const ProfileCard({
    super.key,
    required this.person,
    required this.height,
    required this.busy,
    required this.saved,
    required this.friendship,
    required this.onChoose,
    required this.onSave,
    required this.onInfo,
    this.onSafety,
  });

  final Person person;
  final double height;
  final bool busy;
  final bool saved;
  final bool friendship;
  final ValueChanged<bool> onChoose;
  final VoidCallback onSave;
  final VoidCallback onInfo;
  final VoidCallback? onSafety;

  @override
  State<ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<ProfileCard> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = widget.person;
    final activity = formatLastActive(l10n, p.lastActiveAt);

    return Semantics(
      container: true,
      label: '${p.name}, ${p.age}, ${p.city}',
      child: Container(
        decoration: panel().copyWith(
        boxShadow: const [
          BoxShadow(
            color: Color(0x09000000),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onHorizontalDragUpdate: widget.busy
                ? null
                : (d) => setState(() => _dx += d.delta.dx),
            onHorizontalDragCancel: () => setState(() => _dx = 0),
            onHorizontalDragEnd: widget.busy
                ? null
                : (d) {
                    final x = _dx;
                    setState(() => _dx = 0);
                    if (x.abs() > 60 ||
                        d.velocity.pixelsPerSecond.dx.abs() > 550) {
                      widget.onChoose(
                        (x.abs() > 60 ? x : d.velocity.pixelsPerSecond.dx) > 0,
                      );
                    }
                  },
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Transform.translate(
                    offset: Offset(_dx * .22, 0),
                    child: Photo(p.photo, alignment: const Alignment(0, -.53)),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x22000000),
                          Colors.transparent,
                          Color(0x05000000),
                          Color(0xbb201a19),
                        ],
                        stops: [0, .28, .48, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    left: 18,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xeafbf8ef),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            widget.friendship
                                ? Icons.people_alt_outlined
                                : Icons.favorite,
                            size: 13,
                            color: rose,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.friendship
                                ? l10n.badgeFindingFriends
                                : l10n.badgeLookingToDate,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 22,
                    left: 22,
                    right: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.name}, ${p.age}',
                                style: serif(38, color: Colors.white),
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${p.city}${p.km == null ? "" : "  ·  ${p.km} km"}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (activity != null) ...[
                                const SizedBox(height: 5),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: activity.isOnline
                                            ? Colors.greenAccent
                                            : Colors.white70,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      activity.label,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (widget.onSafety != null)
                          IconButton(
                            onPressed: widget.onSafety,
                            tooltip: l10n.safetyActionsTooltip,
                            icon: const Icon(
                              Icons.flag_outlined,
                              color: Colors.white,
                            ),
                          ),
                        IconButton(
                          onPressed: widget.onInfo,
                          tooltip: l10n.profileDetailsTooltip,
                          icon: const Icon(
                            Icons.info_outline,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_dx.abs() > 25)
                    Center(
                      child: Chip(
                        label: Text(
                          _dx > 0 ? l10n.actionLike : l10n.actionPass,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              runSpacing: 5,
              children: [
                _actionButton(
                  l10n.actionPass,
                  Icons.close_rounded,
                  () => widget.onChoose(false),
                ),
                _actionButton(
                  l10n.actionLike,
                  Icons.favorite_rounded,
                  () => widget.onChoose(true),
                  primary: true,
                ),
                _actionButton(
                  widget.saved ? l10n.actionSaved : l10n.actionSave,
                  widget.saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  widget.onSave,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _actionButton(
    String text,
    IconData icon,
    VoidCallback tap, {
    bool primary = false,
  }) => Semantics(
    button: true,
    label: text,
    child: TextButton.icon(
      onPressed: widget.busy ? null : tap,
      icon: Icon(icon, size: primary ? 21 : 19),
      label: Text(text),
      style: TextButton.styleFrom(
        backgroundColor: primary ? rose : paper,
        foregroundColor: primary ? Colors.white : ink,
        padding: EdgeInsets.symmetric(
          horizontal: primary ? 22 : 12,
          vertical: 12,
        ),
        side: primary ? null : const BorderSide(color: line),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
