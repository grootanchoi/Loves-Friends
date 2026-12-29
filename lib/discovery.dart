import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'design.dart';
import 'models.dart';
import 'store.dart';

class Discovery extends StatelessWidget {
  const Discovery({
    super.key,
    required this.store,
    required this.busy,
    required this.onChoose,
    required this.onSave,
    required this.onChange,
  });
  final AppStore store;
  final bool busy;
  final void Function(Person, bool) onChoose;
  final ValueChanged<Person> onSave;
  final VoidCallback onChange;
  Future<void> filters(BuildContext context) async {
    var range = RangeValues(store.minAge.toDouble(), store.maxAge.toDouble());
    var local = store.sameCity;
    final apply = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: StatefulBuilder(
            builder: (c, update) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Bộ lọc khám phá', style: serif(26)),
                const SizedBox(height: 22),
                Text('Độ tuổi · ${range.start.round()} – ${range.end.round()}'),
                RangeSlider(
                  min: 18,
                  max: 100,
                  divisions: 82,
                  values: range,
                  onChanged: (v) => update(() => range = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Cùng thành phố với tôi'),
                  subtitle: Text(store.me!.city),
                  value: local,
                  onChanged: (v) => update(() => local = v),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('Áp dụng bộ lọc'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (apply == true) {
      store.minAge = range.start.round();
      store.maxAge = range.end.round();
      store.sameCity = local;
      await store.persist();
      onChange();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, box) {
      final wide = box.maxWidth >= 760;
      final candidates = store.candidates;
      final p = candidates.firstOrNull;
      final mode = Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xffeeeae3),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final f in [false, true])
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () async {
                  store.friendship = f;
                  await store.persist();
                  onChange();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 18 : 13,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: store.friendship == f ? white : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: store.friendship == f
                        ? [
                            const BoxShadow(
                              color: Color(0x13000000),
                              blurRadius: 5,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        f ? Icons.people_outline : Icons.favorite_border,
                        size: 17,
                        color: store.friendship == f ? rose : muted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        f ? 'Kết bạn' : 'Hẹn hò',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: store.friendship == f ? rose : muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
      final filter = OutlinedButton.icon(
        onPressed: () => filters(c),
        icon: const Icon(Icons.tune_rounded, size: 17),
        label: const Text('Bộ lọc'),
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: line),
          backgroundColor: white,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        ),
      );
      final heading = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Khám phá', style: serif(wide ? 44 : 34)),
              const SizedBox(width: 7),
              const Sparkles(),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on_outlined, color: rose, size: 16),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  store.me!.city,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      );
      final photoHeight = wide
          ? (MediaQuery.sizeOf(c).height * .52).clamp(350.0, 530.0)
          : math.min(530.0, math.max(285.0, box.maxHeight - 255));
      final card = p == null
          ? null
          : ProfileCard(
              key: ValueKey(p.id),
              person: p,
              height: photoHeight,
              busy: busy,
              saved: store.saved.contains(p.id),
              friendship: store.friendship,
              onChoose: (v) => onChoose(p, v),
              onSave: () => onSave(p),
              onInfo: () => showModalBottomSheet(
                context: c,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (c) => FractionallySizedBox(
                  heightFactor: .78,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Details(p),
                  ),
                ),
              ),
            );
      return SingleChildScrollView(
        key: const PageStorageKey('discovery'),
        padding: EdgeInsets.fromLTRB(
          wide ? 36 : 18,
          wide ? 30 : 16,
          wide ? 36 : 18,
          28,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  Row(
                    children: [
                      Expanded(child: heading),
                      mode,
                      const SizedBox(width: 12),
                      filter,
                    ],
                  )
                else ...[
                  heading,
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 6,
                    children: [mode, filter],
                  ),
                ],
                SizedBox(height: wide ? 24 : 16),
                if (p == null)
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: panel(),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.travel_explore_rounded,
                          size: 40,
                          color: rose,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Đã xem hết hồ sơ phù hợp',
                          textAlign: TextAlign.center,
                          style: serif(24),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          children: [
                            TextButton(
                              onPressed: () => filters(c),
                              child: const Text('Đổi bộ lọc'),
                            ),
                            if (store.decisions.containsValue('pass'))
                              TextButton(
                                onPressed: () async {
                                  try {
                                    await store.resetSkipped();
                                    onChange();
                                  } catch (_) {
                                    if (c.mounted) {
                                      ScaffoldMessenger.of(c).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Chưa thể tải lại hồ sơ.',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: const Text('Xem lại người đã bỏ qua'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  )
                else if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 54, child: card!),
                      const SizedBox(width: 24),
                      Expanded(flex: 46, child: Details(p)),
                    ],
                  )
                else ...[
                  card!,
                  const SizedBox(height: 18),
                  Details(p),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

BoxDecoration panel() => BoxDecoration(
  color: white,
  border: Border.all(color: line),
  borderRadius: BorderRadius.circular(22),
);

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
  });
  final Person person;
  final double height;
  final bool busy, saved, friendship;
  final ValueChanged<bool> onChoose;
  final VoidCallback onSave, onInfo;
  @override
  State<ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<ProfileCard> {
  double dx = 0;
  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    return Container(
      decoration: panel().copyWith(
        boxShadow: [
          const BoxShadow(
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
                : (d) => setState(() => dx += d.delta.dx),
            onHorizontalDragCancel: () => setState(() => dx = 0),
            onHorizontalDragEnd: widget.busy
                ? null
                : (d) {
                    final x = dx;
                    setState(() => dx = 0);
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
                    offset: Offset(dx * .22, 0),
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
                            widget.friendship ? 'Tìm bạn mới' : 'Muốn hẹn hò',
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
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: widget.onInfo,
                          tooltip: 'Chi tiết hồ sơ',
                          icon: const Icon(
                            Icons.info_outline,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (dx.abs() > 25)
                    Center(
                      child: Chip(label: Text(dx > 0 ? 'Thích' : 'Bỏ qua')),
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
                action(
                  'Bỏ qua',
                  Icons.close_rounded,
                  () => widget.onChoose(false),
                ),
                action(
                  'Thích',
                  Icons.favorite_rounded,
                  () => widget.onChoose(true),
                  primary: true,
                ),
                action(
                  widget.saved ? 'Đã lưu' : 'Lưu',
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
    );
  }

  Widget action(
    String text,
    IconData icon,
    VoidCallback tap, {
    bool primary = false,
  }) => TextButton.icon(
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
  );
}

class Details extends StatelessWidget {
  const Details(this.p, {super.key});
  final Person p;
  @override
  Widget build(BuildContext context) => Column(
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
                const Icon(Icons.person_outline_rounded, size: 17, color: rose),
                const SizedBox(width: 8),
                Text('GIỚI THIỆU', style: label(rose)),
              ],
            ),
            const SizedBox(height: 14),
            Text('Về ${p.name}', style: serif(28)),
            if (p.bio.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                p.bio,
                style: const TextStyle(
                  fontSize: 14,
                  color: muted,
                  height: 1.65,
                ),
              ),
            ],
            if (p.job.isNotEmpty) ...[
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
                      p.job,
                      style: const TextStyle(fontSize: 13, color: ink),
                    ),
                  ),
                ],
              ),
            ],
            if (p.interests.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(height: 1, color: line),
              ),
              Text('Sở thích', style: serif(19)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [for (final t in p.interests) Interest(t)],
              ),
            ],
          ],
        ),
      ),
      if (p.prompt.isNotEmpty) ...[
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
                child: CustomPaint(painter: Botanical()),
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
                          child: Text('CUỘC HẸN LÝ TƯỞNG', style: label(rose)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p.prompt,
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
