import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/vietnam_provinces.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/person.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_validators.dart';
import '../../discovery/application/discovery_controller.dart';

class ProfileEditorPage extends ConsumerStatefulWidget {
  const ProfileEditorPage({super.key, this.onCreated});

  final VoidCallback? onCreated;

  @override
  ConsumerState<ProfileEditorPage> createState() => _ProfileEditorPageState();
}

class _ProfileEditorPageState extends ConsumerState<ProfileEditorPage> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  late ProfileMode _mode;
  late String _city;
  DateTime? _birthDate;
  Uint8List? _photo;
  bool _busy = false;
  bool _locating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final me = ref.read(sessionProvider).valueOrNull?.me;
    _fields = {
      'name': me?.name ?? '',
      'job': me?.job ?? '',
      'bio': me?.bio ?? '',
      'tags': me?.interests.join(', ') ?? '',
      'prompt': me?.prompt ?? '',
    }.map((k, v) => MapEntry(k, TextEditingController(text: v)));
    _mode = me?.mode ?? ProfileMode.both;
    _city = (me?.city.trim().isNotEmpty ?? false)
        ? me!.city.trim()
        : vietnamProvinces.first;
    if (me?.birthDate != null) {
      _birthDate = me!.birthDate;
    } else if (me != null) {
      final now = DateTime.now();
      _birthDate = DateTime(now.year - me.age, now.month, now.day);
    }
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final maxDate = DateTime(now.year - 18, now.month, now.day);
    final minDate = DateTime(now.year - 100, now.month, now.day);
    final initial =
        _birthDate != null &&
            !_birthDate!.isAfter(maxDate) &&
            !_birthDate!.isBefore(minDate)
        ? _birthDate!
        : DateTime(now.year - 25, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
    );
    if (picked != null && mounted) {
      setState(() => _birthDate = picked);
    }
  }

  Widget _field(
    String key,
    String title, {
    int max = 80,
    int lines = 1,
    bool required = false,
  }) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: _fields[key],
        maxLength: max,
        minLines: lines,
        maxLines: lines,
        decoration: InputDecoration(labelText: title, counterText: ''),
        validator: (v) {
          if (required && (v ?? '').trim().isEmpty) {
            return l10n.validationRequired(title.toLowerCase());
          }
          if (key == 'tags' &&
              (v ?? '').split(',').where((i) => i.trim().isNotEmpty).length >
                  8) {
            return l10n.validationMaxInterests;
          }
          return null;
        },
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final l10n = AppLocalizations.of(context);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 1000,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 3145728) {
        setState(() => _error = l10n.photoTooLarge);
        return;
      }
      setState(() {
        _photo = bytes;
        _error = null;
      });
    } catch (e, st) {
      AppLogger.error('Pick profile photo failed', error: e, stackTrace: st);
      if (mounted) setState(() => _error = l10n.photoOpenError);
    }
  }

  Future<void> _updateApproxLocation() async {
    if (_locating || _busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.updateApproxLocationDenied)),
          );
        }
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.updateApproxLocationDenied)),
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );
      await ref
          .read(profileRepositoryProvider)
          .updateApproximateLocation(
            latitude: pos.latitude,
            longitude: pos.longitude,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.updateApproxLocationSuccess)),
        );
      }
    } catch (e, st) {
      AppLogger.warning('Update approximate location failed', e, st);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.updateApproxLocationDenied)),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final birthDate = _birthDate;
    if (birthDate == null || !AuthValidators.isAdultAge(birthDate)) {
      setState(() => _error = l10n.validationBirthDateRequired);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    String val(String k) => _fields[k]!.text.trim();
    try {
      final currentMe = ref.read(sessionProvider).valueOrNull?.me;
      final uid = ref.read(authRepositoryProvider).currentUserId;
      final computedAge = AuthValidators.calculateAge(birthDate);
      final profile = Person(
        uid,
        val('name'),
        computedAge,
        currentMe?.photo ?? '',
        val('bio'),
        val('tags')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList(),
        city: _city,
        job: val('job'),
        prompt: val('prompt'),
        mode: _mode,
        birthDate: birthDate,
      );
      await ref
          .read(sessionProvider.notifier)
          .updateProfile(profile, imageBytes: _photo);
      if (!mounted) return;
      if (widget.onCreated != null) {
        widget.onCreated!();
      } else {
        Navigator.pop(context, true);
      }
    } catch (e, st) {
      AppLogger.error('Save profile failed', error: e, stackTrace: st);
      if (mounted) setState(() => _error = l10n.saveProfileError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentPhoto = ref.watch(sessionProvider).valueOrNull?.me?.photo ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.onCreated != null
              ? l10n.createProfileTitle
              : l10n.editProfileTitle,
          style: serif(22),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: _photo == null
                          ? Avatar(currentPhoto, size: 84)
                          : ClipOval(
                              child: Image.memory(
                                _photo!,
                                width: 84,
                                height: 84,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                    TextButton(
                      onPressed: _busy ? null : _pickPhoto,
                      child: Text(l10n.pickAvatar),
                    ),
                    const SizedBox(height: 14),
                    _field('name', l10n.fieldName, max: 40, required: true),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: FormField<DateTime>(
                        initialValue: _birthDate,
                        validator: (_) =>
                            _birthDate == null ||
                                !AuthValidators.isAdultAge(_birthDate!)
                            ? l10n.validationBirthDateRequired
                            : null,
                        builder: (state) => InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _busy ? null : _pickBirthDate,
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.fieldBirthDate,
                              errorText: state.errorText,
                              suffixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                              ),
                            ),
                            child: Text(
                              _birthDate == null
                                  ? l10n.birthDateSelectHint
                                  : l10n.birthDateAgePreview(
                                      _formatDate(_birthDate!),
                                      AuthValidators.calculateAge(_birthDate!),
                                    ),
                              style: TextStyle(
                                color: _birthDate == null ? muted : ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _city,
                      decoration: InputDecoration(labelText: l10n.fieldCity),
                      items: [
                        if (!vietnamProvinces.contains(_city))
                          DropdownMenuItem(value: _city, child: Text(_city)),
                        for (final province in vietnamProvinces)
                          DropdownMenuItem(
                            value: province,
                            child: Text(province),
                          ),
                      ],
                      onChanged: _busy
                          ? null
                          : (v) {
                              if (v != null) setState(() => _city = v);
                            },
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: (_busy || _locating)
                            ? null
                            : _updateApproxLocation,
                        icon: const Icon(Icons.my_location_rounded, size: 17),
                        label: Text(l10n.updateApproxLocation),
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<ProfileMode>(
                      initialValue: _mode,
                      decoration: InputDecoration(labelText: l10n.fieldMode),
                      items: [
                        DropdownMenuItem(
                          value: ProfileMode.both,
                          child: Text(l10n.modeBoth),
                        ),
                        DropdownMenuItem(
                          value: ProfileMode.date,
                          child: Text(l10n.modeDate),
                        ),
                        DropdownMenuItem(
                          value: ProfileMode.friend,
                          child: Text(l10n.modeFriend),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) _mode = v;
                      },
                    ),
                    const SizedBox(height: 14),
                    _field('job', l10n.fieldJob),
                    _field('bio', l10n.fieldBio, max: 500, lines: 3),
                    _field('tags', l10n.fieldInterests, max: 150),
                    _field('prompt', l10n.fieldPrompt, max: 250, lines: 2),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: rose),
                        ),
                      ),
                    FilledButton(
                      onPressed: _busy ? null : _save,
                      child: Text(_busy ? l10n.saving : l10n.saveProfile),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
