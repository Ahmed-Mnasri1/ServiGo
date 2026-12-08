import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';

/// A problem during sign in. [key] is the key of the message to show
/// (see `strings.dart`) and [args] fills its blanks.
class AuthException implements Exception {
  const AuthException(this.key, [this.args = const {}]);

  final String key;
  final Map<String, String> args;

  @override
  String toString() => key;
}

/// The accounts known on this phone and the one signed in. The password
/// itself is checked by the database (see `CloudStore.authenticate`).
class AuthService {
  AuthService({this.prefs}) {
    _load();
  }

  /// Where accounts are saved. `null` = nothing is saved (tests).
  final SharedPreferences? prefs;

  final List<Account> _accounts = [];
  Account? _current;

  /// The signed in account, or `null`.
  Account? get current => _current;

  /// The account of this number (with this [role] if given). A number can
  /// have one client account and one provider account, kept apart.
  Account? accountFor(String phone, [UserRole? role]) {
    for (final a in _accounts) {
      if (a.phone == phone && (role == null || a.role == role)) return a;
    }
    return null;
  }

  /// Moves to the account of the same number with [role], creating it first
  /// if the number has none.
  Account switchTo(UserRole role, {String? firstName, String? lastName}) {
    final phone = _current!.phone;
    final a =
        accountFor(phone, role) ??
        Account(
          phone: phone,
          role: role,
          createdAt: DateTime.now(),
          firstName: firstName,
          lastName: lastName,
        );
    if (!_accounts.contains(a)) _accounts.add(a);
    _current = a;
    _save();
    return a;
  }

  /// Puts an account directly in place (tests only).
  void seed(Account account, {bool signedIn = true}) {
    _accounts.removeWhere(
      (a) => a.phone == account.phone && a.role == account.role,
    );
    _accounts.add(account);
    _current = signedIn ? account : null;
    _save();
  }

  /// Signs in. A number without an account for [role] gets one.
  Account signIn(
    String phone, {
    required UserRole role,
    String? firstName,
    String? lastName,
    bool draft = false,
  }) {
    final account =
        accountFor(phone, role) ??
        Account(
          phone: phone,
          role: role,
          createdAt: DateTime.now(),
          firstName: firstName,
          lastName: lastName,
        );
    // A draft is signed in but not recorded: nothing is kept until [commitDraft].
    if (!draft && !_accounts.contains(account)) _accounts.add(account);
    _current = account;
    _save();
    return account;
  }

  /// The signed in account is not recorded yet (provider sign up, profile not saved).
  bool get isDraft => _current != null && !_accounts.contains(_current);

  /// Records the draft account (the first save of the provider profile).
  void commitDraft() {
    if (isDraft) _accounts.add(_current!);
    _save();
  }

  Future<void> signOut() async {
    _current = null;
    _save();
  }

  /// Forgets the [role] account of [phone] (the other one stays) and signs out.
  Future<void> deleteAccount(String phone, UserRole role) async {
    _accounts.removeWhere((a) => a.phone == phone && a.role == role);
    _current = null;
    _save();
  }

  void _save() {
    final p = prefs;
    if (p == null) return;
    p.setString(
      'accounts',
      jsonEncode([for (final a in _accounts) a.toJson()]),
    );
    final c = _current;
    if (c == null) {
      p.remove('current_phone');
      p.remove('current_role');
    } else {
      p.setString('current_phone', c.phone);
      p.setString('current_role', c.role.name);
    }
  }

  void _load() {
    final p = prefs;
    if (p == null) return;
    final raw = p.getString('accounts');
    if (raw != null) {
      try {
        for (final item in jsonDecode(raw) as List) {
          _accounts.add(Account.fromJson(item as Map<String, dynamic>));
        }
      } catch (_) {
        _accounts.clear(); // damaged data: start again
      }
    }
    final phone = p.getString('current_phone');
    if (phone != null) {
      final role = UserRole.values.asNameMap()[p.getString('current_role')];
      _current = accountFor(phone, role);
    }
  }
}
