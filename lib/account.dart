import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'design.dart';
import 'models.dart';
import 'store.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.db});
  final SupabaseClient db;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController(), password = TextEditingController();
  bool signup = false, busy = false;
  String? notice;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!email.text.contains('@') || password.text.length < 6) {
      setState(() => notice = 'Nhập email hợp lệ và mật khẩu từ 6 ký tự.');
      return;
    }
    setState(() {
      busy = true;
      notice = null;
    });
    try {
      if (signup) {
        final r = await widget.db.auth.signUp(
          email: email.text.trim(),
          password: password.text,
        );
        if (mounted && r.session == null) {
          setState(() {
            signup = false;
            notice = 'Hãy xác nhận email rồi đăng nhập.';
          });
        }
      } else {
        await widget.db.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => notice = e.message);
    } catch (_) {
      if (mounted) setState(() => notice = 'Chưa thể kết nối. Hãy thử lại.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(child: Brand()),
                const SizedBox(height: 38),
                Text(
                  signup ? 'Tạo tài khoản' : 'Chào bạn trở lại',
                  style: serif(31),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Mật khẩu'),
                ),
                if (notice != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(notice!),
                  ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: busy ? null : submit,
                  child: Text(
                    busy
                        ? 'Đang xử lý…'
                        : signup
                        ? 'Tạo tài khoản'
                        : 'Đăng nhập',
                  ),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => setState(() {
                          signup = !signup;
                          notice = null;
                        }),
                  child: Text(
                    signup
                        ? 'Đã có tài khoản? Đăng nhập'
                        : 'Chưa có tài khoản? Đăng ký',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class ProfileEditor extends StatefulWidget {
  const ProfileEditor(this.store, {super.key, this.onCreated});
  final AppStore store;
  final VoidCallback? onCreated;
  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  final form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> fields;
  late String mode;
  Uint8List? photo;
  bool busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final p = widget.store.me;
    fields = {
      'name': p?.name ?? '',
      'age': p?.age.toString() ?? '',
      'city': p?.city ?? '',
      'job': p?.job ?? '',
      'bio': p?.bio ?? '',
      'tags': p?.interests.join(', ') ?? '',
      'prompt': p?.prompt ?? '',
    }.map((k, v) => MapEntry(k, TextEditingController(text: v)));
    mode = p?.mode ?? 'both';
  }

  @override
  void dispose() {
    for (final t in fields.values) {
      t.dispose();
    }
    super.dispose();
  }

  Widget field(
    String key,
    String title, {
    int max = 80,
    int lines = 1,
    bool required = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: fields[key],
      maxLength: max,
      minLines: lines,
      maxLines: lines,
      keyboardType: key == 'age' ? TextInputType.number : null,
      decoration: InputDecoration(labelText: title, counterText: ''),
      validator: (v) {
        if (required && (v ?? '').trim().isEmpty) {
          return 'Vui lòng nhập $title'.toLowerCase();
        }
        if (key == 'age') {
          final a = int.tryParse(v ?? '') ?? 0;
          if (a < 18 || a > 100) return 'Tuổi từ 18 đến 100';
        }
        if (key == 'tags' &&
            (v ?? '').split(',').where((i) => i.trim().isNotEmpty).length > 8) {
          return 'Chọn tối đa 8 sở thích';
        }
        return null;
      },
    ),
  );
  Future<void> pick() async {
    try {
      final f = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 1000,
        imageQuality: 80,
      );
      if (f == null) return;
      final bytes = await f.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 3145728) {
        setState(() => error = 'Chọn ảnh nhỏ hơn 3 MB.');
        return;
      }
      setState(() {
        photo = bytes;
        error = null;
      });
    } catch (_) {
      if (mounted) setState(() => error = 'Chưa mở được ảnh. Hãy thử lại.');
    }
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    String val(String k) => fields[k]!.text.trim();
    try {
      final p = Person(
        widget.store.uid,
        val('name'),
        int.parse(val('age')),
        widget.store.me?.photo ?? '',
        val('bio'),
        val('tags')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList(),
        city: val('city'),
        job: val('job'),
        prompt: val('prompt'),
        mode: mode,
      );
      await widget.store.updateProfile(p, photo);
      if (!mounted) return;
      if (widget.onCreated != null) {
        widget.onCreated!();
      } else {
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Chưa thể lưu hồ sơ. Kiểm tra kết nối và ảnh đã chọn.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.onCreated != null ? 'Tạo hồ sơ của bạn' : 'Chỉnh sửa hồ sơ',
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
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: photo == null
                        ? Avatar(widget.store.me?.photo ?? '', size: 84)
                        : ClipOval(
                            child: Image.memory(
                              photo!,
                              width: 84,
                              height: 84,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                  TextButton(
                    onPressed: busy ? null : pick,
                    child: const Text('Chọn ảnh đại diện'),
                  ),
                  const SizedBox(height: 14),
                  field('name', 'Tên hiển thị', max: 40, required: true),
                  field('age', 'Tuổi', max: 3, required: true),
                  field('city', 'Thành phố', required: true),
                  DropdownButtonFormField<String>(
                    initialValue: mode,
                    decoration: const InputDecoration(labelText: 'Tôi muốn'),
                    items: const [
                      DropdownMenuItem(
                        value: 'both',
                        child: Text('Hẹn hò và kết bạn'),
                      ),
                      DropdownMenuItem(value: 'date', child: Text('Hẹn hò')),
                      DropdownMenuItem(value: 'friend', child: Text('Kết bạn')),
                    ],
                    onChanged: (v) => mode = v!,
                  ),
                  const SizedBox(height: 14),
                  field('job', 'Nghề nghiệp'),
                  field('bio', 'Giới thiệu', max: 500, lines: 3),
                  field('tags', 'Sở thích, cách nhau bằng dấu phẩy', max: 150),
                  field('prompt', 'Cuộc hẹn lý tưởng', max: 250, lines: 2),
                  if (error != null)
                    Text(error!, style: const TextStyle(color: rose)),
                  FilledButton(
                    onPressed: busy ? null : save,
                    child: Text(busy ? 'Đang lưu…' : 'Lưu hồ sơ'),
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
