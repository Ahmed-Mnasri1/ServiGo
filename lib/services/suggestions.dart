import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/artisan.dart';
import '../models/service_category.dart';
import '../models/suggestion.dart';
import '../utils/text.dart';
import '../utils/validators.dart';

/// Words that complete what the user is typing, best matches first.
///
/// "electr" finds "Électricité" (accents and capitals are ignored), and a
/// word that *starts* with the text comes before a word that only contains it.
/// Trades, artisans and governorates are suggested, in the chosen language.
List<Suggestion> buildSuggestions(
  String query, {
  required AppLang lang,
  required Iterable<Artisan> artisans,
  int limit = 7,
}) {
  final q = normalizeText(query.trim());
  if (q.isEmpty) return const [];

  final candidates = <Suggestion>[];

  for (final c in ServiceCategory.all) {
    candidates.add(
      Suggestion(
        text: c.label(lang),
        kind: SuggestionKind.trade,
        icon: c.icon,
        color: c.color,
        subtitle: Strings.get(lang, 'suggest_trade'),
        payload: c,
      ),
    );
    candidates.add(
      Suggestion(
        text: c.job(lang),
        kind: SuggestionKind.trade,
        icon: c.icon,
        color: c.color,
        subtitle: Strings.get(lang, 'suggest_trade'),
        payload: c,
      ),
    );
  }
  for (final a in artisans) {
    final c = ServiceCategory.byId(a.categoryId);
    candidates.add(
      Suggestion(
        text: a.displayName(lang),
        kind: SuggestionKind.artisan,
        icon: Icons.person_rounded,
        color: c.color,
        subtitle: '${c.label(lang)} · ${governorateName(a.governorate, lang)}',
        payload: a,
      ),
    );
  }
  for (final g in tunisianGovernorates.keys) {
    candidates.add(
      Suggestion(
        text: governorateName(g, lang),
        kind: SuggestionKind.governorate,
        icon: Icons.location_on_rounded,
        color: Colors.blueGrey,
        subtitle: Strings.get(lang, 'suggest_governorate'),
        payload: g,
      ),
    );
  }

  final scored = <(int, Suggestion)>[];
  final seen = <String>{};
  for (final s in candidates) {
    final t = normalizeText(s.text);
    final int rank;
    if (t.startsWith(q)) {
      rank = 0;
    } else if (t.contains(' $q') || t.contains('-$q') || t.contains('\'$q')) {
      rank = 1;
    } else if (t.contains(q)) {
      rank = 2;
    } else {
      continue;
    }
    if (!seen.add('${s.kind.name}:$t')) continue;
    scored.add((rank * 10 + s.kind.index, s));
  }

  scored.sort((a, b) {
    final byScore = a.$1.compareTo(b.$1);
    return byScore != 0 ? byScore : a.$2.text.compareTo(b.$2.text);
  });
  return [for (final e in scored.take(limit)) e.$2];
}
