import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class InterestChip extends StatelessWidget {
  const InterestChip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final icon = switch (text) {
      'Cà phê' => Icons.coffee_outlined,
      'Nhiếp ảnh' => Icons.camera_alt_outlined,
      'Du lịch' => Icons.flight_outlined,
      'Âm nhạc' => Icons.music_note_outlined,
      'Sách' => Icons.menu_book_outlined,
      'Ẩm thực' => Icons.restaurant_outlined,
      _ => Icons.local_florist_outlined,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: line),
        color: paper,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: rose),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12, color: ink)),
        ],
      ),
    );
  }
}
