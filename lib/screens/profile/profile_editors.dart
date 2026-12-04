import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/cyber_design_system.dart';
import '../../core/localization/auth_error_localizer.dart';
import '../../l10n/app_localizations.dart';
import '../../services/citizen_account.dart';
import '../../services/local_profile_avatar.dart';
import '../../widgets/cyber_status_dialog.dart';

enum ProfileEditorKind { name, avatar, password }

Future<void> openProfileEditor(
  BuildContext context,
  AppLocalizations l,
  CitizenAccount account,
  ProfileEditorKind kind,
) async {
  final success = await showCyberFormDialog<bool>(
    context,
    (_) => _ProfileEditor(l: l, account: account, kind: kind),
  );
  if (!context.mounted || success != true) return;
  final message = switch (kind) {
    ProfileEditorKind.name => l.profSaved,
    ProfileEditorKind.avatar => l.profAvatarSaved,
    ProfileEditorKind.password => l.profPassSaved,
  };
  await showCyberStatusDialog(
    context,
    title: message,
    message: kind == ProfileEditorKind.avatar ? l.profAvatarAbout : '',
    primaryLabel: MaterialLocalizations.of(context).okButtonLabel,
    tone: CyberDialogTone.success,
  );
}

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor({
    required this.l,
    required this.account,
    required this.kind,
  });
  final AppLocalizations l;
  final CitizenAccount account;
  final ProfileEditorKind kind;

  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  late final _name = TextEditingController(
    text: widget.account.user?.displayName,
  );
  final _old = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  Uint8List? _staged;
  bool _avatarChanged = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  Future<void> _pick() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final photo = await LocalProfileAvatar.pick();
      if (photo != null && mounted) {
        setState(() {
          _staged = photo;
          _avatarChanged = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = widget.l.profAvatarError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = widget.l;
    final kind = widget.kind;
    if (kind == ProfileEditorKind.avatar && !_avatarChanged) return;
    if (kind == ProfileEditorKind.password &&
        (_old.text.isEmpty ||
            _old.text == _password.text ||
            _password.text != _confirmation.text ||
            !CitizenAccount.strongNewPassword(_password.text))) {
      setState(() => _error = l.profPassRule);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      switch (kind) {
        case ProfileEditorKind.name:
          await widget.account.rename(_name.text);
        case ProfileEditorKind.avatar:
          await widget.account.setAvatar(_staged);
        case ProfileEditorKind.password:
          await widget.account.changePassword(_old.text, _password.text);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error = switch (kind) {
          ProfileEditorKind.name when error is FormatException =>
            l.profNameRule,
          ProfileEditorKind.avatar => l.profAvatarStorage,
          _ => localizedAuthError(l, error),
        },
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    for (final controller in [_name, _old, _password, _confirmation]) {
      controller.clear();
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final user = widget.account.user;
    final kind = widget.kind;
    final title = switch (kind) {
      ProfileEditorKind.name => l.profEdit,
      ProfileEditorKind.avatar => l.profAvatar,
      ProfileEditorKind.password => l.profPassword,
    };
    final selected = _avatarChanged ? _staged : widget.account.avatar;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        key: ValueKey('profile-editor-${kind.name}'),
        insetPadding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxWidth: 490),
        scrollable: true,
        icon: Icon(switch (kind) {
          ProfileEditorKind.name => Icons.edit_outlined,
          ProfileEditorKind.avatar => Icons.add_a_photo_outlined,
          ProfileEditorKind.password => Icons.lock_outline,
        }, color: Theme.of(context).colorScheme.secondary),
        title: Text(title),
        content: SizedBox(
          width: 390,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (kind != ProfileEditorKind.password)
                Center(
                  child: CyberAccountAvatar(
                    displayName: kind == ProfileEditorKind.name
                        ? _name.text
                        : user?.displayName,
                    email: user?.email,
                    photoUrl: user?.photoURL,
                    localPhoto: selected,
                    semanticLabel: l.profPreview,
                    radius: 43,
                  ),
                ),
              const SizedBox(height: 14),
              if (kind == ProfileEditorKind.name) ...[
                TextField(
                  autofocus: true,
                  enabled: !_busy,
                  controller: _name,
                  maxLength: 48,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l.profDisplay),
                  onChanged: (_) => setState(() => _error = null),
                  onSubmitted: (_) => _save(),
                ),
                if (_name.text.trim().isNotEmpty)
                  Text(
                    _name.text.trim(),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
              if (kind == ProfileEditorKind.avatar) ...[
                Text(l.profAvatarAbout),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _pick,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l.profChoose),
                    ),
                    if (selected != null)
                      TextButton.icon(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _staged = null;
                                _avatarChanged = true;
                                _error = null;
                              }),
                        icon: const Icon(Icons.delete_outline),
                        label: Text(l.profRemove),
                      ),
                  ],
                ),
              ],
              if (kind == ProfileEditorKind.password) ...[
                Text(l.profPassRule),
                const SizedBox(height: 10),
                for (final (input, label, hint) in [
                  (_old, l.profCurrentPass, AutofillHints.password),
                  (_password, l.profNewPass, AutofillHints.newPassword),
                  (
                    _confirmation,
                    l.authConfirmPassword,
                    AutofillHints.newPassword,
                  ),
                ]) ...[
                  TextField(
                    controller: input,
                    enabled: !_busy,
                    obscureText: !_showPassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: [hint],
                    decoration: InputDecoration(labelText: label),
                  ),
                  const SizedBox(height: 10),
                ],
                TextButton.icon(
                  icon: Icon(
                    _showPassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: _busy
                      ? null
                      : () => setState(() => _showPassword = !_showPassword),
                  label: Text(_showPassword ? l.profHidePass : l.profShowPass),
                ),
              ],
              if (_error case final error?) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed:
                _busy || (kind == ProfileEditorKind.avatar && !_avatarChanged)
                ? null
                : _save,
            child: Text(l.profSave),
          ),
        ],
      ),
    );
  }
}
