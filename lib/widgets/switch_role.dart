import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/account.dart';
import '../state/app_state.dart';

/// Goes to the other account of this number (client <-> provider).
/// A missing account is explained first (the client one asks the name), then
/// created; a new provider account opens its profile form.
/// Returns `true` if the account changed.
Future<bool> switchRole(BuildContext context) async {
  final state = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  final target = state.otherRole;
  if (target == null) return false;
  String? firstName, lastName;
  if (!state.hasOtherAccount) {
    if (target == UserRole.provider) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.t('no_provider_account')),
          content: Text(ctx.t('no_provider_account_q')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(ctx.t('cancel')),
            ),
            FilledButton(
              key: const Key('create-provider-account'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(ctx.t('create_provider_account')),
            ),
          ],
        ),
      );
      if (ok != true) return false;
    } else {
      final names = await _askClientName(context);
      if (names == null) return false;
      (firstName, lastName) = names;
    }
    // The number may already have this account on another phone.
    final problem = await state.checkPhone(
      state.account!.phone,
      target,
      create: true,
    );
    if (problem != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(Strings.get(state.lang, problem))),
      );
      return false;
    }
  }
  state.switchMode(firstName: firstName, lastName: lastName);
  return true;
}

/// "No client account yet": asks the first and last name, then creates it.
Future<(String, String)?> _askClientName(BuildContext context) {
  final first = TextEditingController();
  final last = TextEditingController();
  var missing = false;
  return showDialog<(String, String)>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(ctx.t('no_client_account')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ctx.t('no_client_account_q')),
            const SizedBox(height: 12),
            TextField(
              key: const Key('first-name'),
              controller: first,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: ctx.t('first_name'),
                errorText: missing && first.text.trim().isEmpty
                    ? ctx.t('name_required')
                    : null,
              ),
            ),
            TextField(
              key: const Key('last-name'),
              controller: last,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: ctx.t('last_name'),
                errorText: missing && last.text.trim().isEmpty
                    ? ctx.t('name_required')
                    : null,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.t('cancel')),
          ),
          FilledButton(
            key: const Key('create-client-account'),
            onPressed: () {
              final f = first.text.trim(), l = last.text.trim();
              if (f.isEmpty || l.isEmpty) return setState(() => missing = true);
              Navigator.of(ctx).pop((f, l));
            },
            child: Text(ctx.t('create_client_account')),
          ),
        ],
      ),
    ),
  );
}
