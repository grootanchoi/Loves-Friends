import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../discovery/application/discovery_controller.dart';

class DeleteAccountPage extends ConsumerStatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  ConsumerState<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends ConsumerState<DeleteAccountPage> {
  int _step = 1;
  bool _confirmed = false;
  bool _busy = false;
  String? _error;

  Future<void> _executeDelete() async {
    if (_busy || !_confirmed) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).deleteAccount();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.deleteAccountSuccess)),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e, st) {
      AppLogger.error('Delete account failed', error: e, stackTrace: st);
      if (mounted) {
        setState(() {
          _error = l10n.deleteAccountError;
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.deleteAccountTitle, style: serif(22))),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                decoration: panel(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 44,
                      color: rose,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _step == 1
                          ? l10n.deleteAccountStep1Title
                          : l10n.deleteAccountStep2Title,
                      style: serif(24),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.deleteAccountStep1Body,
                      style: const TextStyle(color: muted, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    if (_step == 1) ...[
                      FilledButton(
                        onPressed: () => setState(() => _step = 2),
                        child: Text(l10n.deleteAccountContinue),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancel),
                      ),
                    ] else ...[
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _confirmed,
                        onChanged: _busy
                            ? null
                            : (v) => setState(() => _confirmed = v ?? false),
                        title: Text(
                          l10n.deleteAccountStep2Check,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(_error!, style: const TextStyle(color: rose)),
                      ],
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: (!_confirmed || _busy)
                            ? null
                            : _executeDelete,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                        ),
                        child: Text(
                          _busy
                              ? l10n.authProcessing
                              : l10n.deleteAccountConfirmButton,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : () => setState(() => _step = 1),
                        child: Text(l10n.cancel),
                      ),
                    ],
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
