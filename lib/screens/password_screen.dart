import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/account.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/support.dart';
import '../utils/validators.dart';
import 'privacy_screen.dart';

/// Screen "3 · Mot de passe" (step 2 of 2): choose it (sign up), type it
/// (sign in) or confirm the deletion of the account with it.
class PasswordScreen extends StatefulWidget {
  const PasswordScreen({
    super.key,
    required this.phone,
    required this.role,
    this.create = false,
    this.deleting = false,
    this.askName = false,
  });

  final String phone;
  final UserRole role;

  /// A new account: the password is typed twice.
  final bool create;

  /// The password confirms the deletion of the account, not a sign in.
  final bool deleting;

  /// A new client account: asks for a first and a last name, and the policy
  /// (a provider accepts it on the last page of his profile form).
  final bool askName;

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  static const _minLength = 6;

  final _password = TextEditingController();
  final _again = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
  bool _touched = false;
  bool _hidden = true;
  bool _privacy = false;
  bool _loading = false;
  String? _serverError;

  @override
  void dispose() {
    _password.dispose();
    _again.dispose();
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  String? get _passwordError =>
      _password.text.length < _minLength ? 'password_short' : null;

  String? get _againError => widget.create && _again.text != _password.text
      ? 'password_mismatch'
      : null;

  bool get _nameOk =>
      _first.text.trim().isNotEmpty && _last.text.trim().isNotEmpty;

  /// Every field is checked together: the order they were filled in does not
  /// matter, each missing one is flagged at once.
  Future<void> _validate() async {
    final bad =
        (widget.deleting ? _password.text.isEmpty : _passwordError != null) ||
        _againError != null ||
        (widget.askName && !_privacy) ||
        (widget.askName && !_nameOk);
    if (bad) {
      setState(() {
        _touched = true;
        _serverError = null;
      });
      return;
    }
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() {
      _loading = true;
      _serverError = null;
    });
    try {
      if (widget.deleting) {
        await state.confirmDeletion(_password.text);
      } else {
        await state.signIn(
          widget.phone,
          _password.text,
          role: widget.role,
          create: widget.create,
          firstName: widget.askName ? _first.text.trim() : null,
          lastName: widget.askName ? _last.text.trim() : null,
        );
      }
      if (!mounted) return;
      // The first screen of the app now shows the right home for the role.
      navigator.popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _serverError = e.key;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.deleting
        ? 'delete_password_title'
        : (widget.create ? 'password_create' : 'password_enter');
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.t(
            widget.deleting ? 'delete_password_title' : 'password_title',
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.t('step_2'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.orange,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.t(title),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    // Isolate marks keep the number left to right, even
                    // inside an Arabic sentence.
                    '\u2066+216 ${formatPhone(widget.phone)}\u2069',
                    style: TextStyle(fontSize: 14, color: AppTheme.muted),
                  ),
                  if (!widget.deleting) ...[
                    const Text('  ·  '),
                    GestureDetector(
                      key: const Key('modify-phone'),
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        context.t('modify'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: context.navy,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (widget.askName) ...[
                const SizedBox(height: 18),
                for (final f in [
                  ('first-name', _first, 'first_name'),
                  ('last-name', _last, 'last_name'),
                ]) ...[
                  TextField(
                    key: Key(f.$1),
                    controller: f.$2,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: context.t(f.$3),
                      errorText: _touched && f.$2.text.trim().isEmpty
                          ? context.t('name_required')
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
              const SizedBox(height: 14),
              TextField(
                key: const Key('password-field'),
                controller: _password,
                obscureText: _hidden,
                autofocus: !widget.askName,
                onChanged: (_) => setState(() => _serverError = null),
                decoration: InputDecoration(
                  labelText: context.t('password'),
                  suffixIcon: IconButton(
                    key: const Key('password-eye'),
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                  errorText:
                      _touched && !widget.deleting && _passwordError != null
                      ? context.t(_passwordError!)
                      : (_touched && widget.deleting && _password.text.isEmpty
                            ? context.t('password_short')
                            : null),
                ),
              ),
              if (widget.create) ...[
                const SizedBox(height: 10),
                TextField(
                  key: const Key('password2-field'),
                  controller: _again,
                  obscureText: _hidden,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: context.t('password_again'),
                    errorText: _touched && _againError != null
                        ? context.t(_againError!)
                        : null,
                  ),
                ),
              ],
              if (widget.askName) ...[
                const SizedBox(height: 6),
                CheckboxListTile(
                  key: const Key('signup-privacy-check'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(context.t('privacy_check')),
                  subtitle: GestureDetector(
                    key: const Key('read-privacy'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PrivacyPolicyScreen(),
                      ),
                    ),
                    child: Text(
                      context.t('privacy_read'),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: context.navy,
                      ),
                    ),
                  ),
                  value: _privacy,
                  onChanged: (v) => setState(() => _privacy = v ?? false),
                ),
                if (_touched && !_privacy)
                  Text(
                    context.t('privacy_required'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.danger,
                    ),
                  ),
              ],
              if (_serverError != null) ...[
                const SizedBox(height: 10),
                Text(
                  context.t(_serverError!),
                  key: const Key('password-error'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.danger,
                  ),
                ),
              ],
              if (!widget.create && !widget.deleting)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    key: const Key('forgot-password'),
                    onPressed: () => AppScope.read(context).launcher.whatsapp(
                      supportPhone,
                      context.t('support_message', {'phone': widget.phone}),
                    ),
                    child: Text(context.t('forgot_password')),
                  ),
                ),
              const SizedBox(height: 18),
              FilledButton(
                key: const Key('validate-password'),
                onPressed: _loading ? null : _validate,
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : Text(context.t('validate')),
              ),
              if (widget.create) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.navy.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 20,
                        color: context.navy,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.t('password_help'),
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: context.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
