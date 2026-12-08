import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../models/account.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/small_widgets.dart';
import 'password_screen.dart';

/// Writes the number as "22 345 678" while the user types.
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 8) d = d.substring(0, 8);
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 2 || i == 5) b.write(' ');
      b.write(d[i]);
    }
    final text = b.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Screen "2 · Inscription": phone number and role (step 1 of 2).
class SignupScreen extends StatefulWidget {
  const SignupScreen({
    super.key,
    this.create = true,
    this.phone = '',
    this.role = UserRole.client,
  });

  /// `true` = create an account (choose a role); `false` = sign in.
  final bool create;

  /// Number and role already typed (kept when moving from sign in to sign up).
  final String phone;
  final UserRole role;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  late final _phone = TextEditingController(text: widget.phone);
  late UserRole _role = widget.role;
  bool _touched = false;
  bool _loading = false;
  String? _serverError;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  String? get _errorKey => phoneErrorKey(_phone.text);

  Future<void> _send() async {
    setState(() => _touched = true);
    if (_errorKey != null) return;
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    final phone = phoneDigits(_phone.text);
    setState(() {
      _loading = true;
      _serverError = null;
    });
    final problem = await state.checkPhone(phone, _role, create: widget.create);
    if (!mounted) return;
    if (problem != null) {
      setState(() {
        _loading = false;
        _serverError = problem;
      });
      return;
    }
    setState(() => _loading = false);
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => PasswordScreen(
          phone: phone,
          role: _role,
          create: widget.create,
          // A new client gives a first and a last name with the password.
          askName: widget.create && _role == UserRole.client,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final valid = _errorKey == null;
    final error = _serverError != null
        ? context.t(_serverError!)
        : (_touched && !valid ? context.t(_errorKey!) : null);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.t(widget.create ? 'signup_title' : 'signin_title')),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: LanguageToggle(
                onTap: () => state.setLanguage(state.lang.other),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.t('step_1'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.orange,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.t('phone_q'),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                context.t('phone_help'),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppTheme.muted,
                ),
              ),
              const SizedBox(height: 18),
              Directionality(
                // A phone number is always written left to right.
                textDirection: TextDirection.ltr,
                child: TextField(
                  key: const Key('phone-field'),
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [_PhoneFormatter()],
                  onChanged: (_) => setState(() => _serverError = null),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                  decoration: InputDecoration(
                    hintText: '22 345 678',
                    prefixIcon: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          '+216',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: context.navy,
                          ),
                        ),
                      ),
                    ),
                    suffixIcon: valid
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppTheme.success,
                          )
                        : null,
                    errorText: error,
                  ),
                ),
              ),
              // Unknown number on "Se connecter": offer to create the account.
              if (!widget.create && _serverError == 'phone_unknown')
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    key: const Key('go-create'),
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            SignupScreen(phone: _phone.text, role: _role),
                      ),
                    ),
                    child: Text(context.t('create_account')),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                context.t('phone_hint'),
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: AppTheme.muted,
                ),
              ),
              ...[
                const SizedBox(height: 22),
                Text(
                  context.t('you_are'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: context.navy,
                  ),
                ),
                const SizedBox(height: 10),
                _RoleCard(
                  key: const Key('role-client'),
                  icon: Icons.search_rounded,
                  title: context.t('role_client'),
                  subtitle: context.t('role_client_sub'),
                  selected: _role == UserRole.client,
                  onTap: () => setState(() => _role = UserRole.client),
                ),
                const SizedBox(height: 10),
                _RoleCard(
                  key: const Key('role-provider'),
                  icon: Icons.handyman_outlined,
                  title: context.t('role_provider'),
                  subtitle: context.t('role_provider_sub'),
                  selected: _role == UserRole.provider,
                  onTap: () => setState(() => _role = UserRole.provider),
                ),
              ],
              const SizedBox(height: 22),
              FilledButton(
                key: const Key('get-code'),
                onPressed: _loading ? null : _send,
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : Text(context.t('get_code')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.orange.withValues(alpha: 0.1) : context.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppTheme.orange : Colors.blueGrey.shade100,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? AppTheme.orange : context.navy),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: context.navy,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12.5, color: AppTheme.muted),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded, color: AppTheme.orange),
            ],
          ),
        ),
      ),
    );
  }
}
