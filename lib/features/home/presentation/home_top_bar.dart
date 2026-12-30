import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../l10n/app_localizations.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.wide,
    required this.page,
    required this.avatarPhoto,
    required this.titles,
    required this.icons,
    required this.unreadCount,
    required this.onSelectPage,
  });

  final bool wide;
  final int page;
  final String avatarPhoto;
  final List<String> titles;
  final List<IconData> icons;
  final int unreadCount;
  final ValueChanged<int> onSelectPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: wide ? 74 : 58,
      decoration: const BoxDecoration(
        color: white,
        border: Border(bottom: BorderSide(color: line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: wide ? 36 : 18),
            child: Row(
              children: [
                if (wide)
                  const Brand()
                else
                  const Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(fit: BoxFit.scaleDown, child: Brand()),
                    ),
                  ),
                if (wide) const Spacer(),
                if (wide) ...[
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: TextButton.icon(
                        onPressed: () => onSelectPage(i),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          backgroundColor: page == i ? pale : null,
                          foregroundColor: page == i ? rose : muted,
                        ),
                        icon: i == 2 && unreadCount > 0
                            ? Badge.count(
                                count: unreadCount,
                                backgroundColor: rose,
                                child: Icon(icons[i], size: 18),
                              )
                            : Icon(icons[i], size: 18),
                        label: Text(titles[i]),
                      ),
                    ),
                  const Spacer(),
                ],
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => onSelectPage(3),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Avatar(avatarPhoto, size: 34),
                        if (wide) ...[
                          const SizedBox(width: 8),
                          Text(
                            l10n.navProfile,
                            style: TextStyle(
                              color: page == 3 ? rose : ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
