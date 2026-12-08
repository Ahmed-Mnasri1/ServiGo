import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/artisan.dart';
import '../models/service_category.dart';
import '../models/suggestion.dart';
import '../services/artisan_api.dart';
import '../services/suggestions.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/artisan_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/search_suggest_field.dart';
import '../widgets/small_widgets.dart';
import 'artisan_profile_screen.dart';

/// Screen "5 · Résultats": artisans of a trade (or every trade, from the
/// "Recherche" tab) with filters on place, distance and availability.
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    this.categoryId,
    this.initialQuery = '',
    this.initialSort = ArtisanSort.distance,
    this.embedded = false,
  });

  /// `null` = all trades (the "Recherche" tab).
  final String? categoryId;
  final String initialQuery;
  final ArtisanSort initialSort;

  /// `true` in the "Recherche" tab (no back arrow); `false` when the screen
  /// is opened above another one.
  final bool embedded;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final _search = TextEditingController();
  late String? _categoryId = widget.categoryId;
  String? _governorate; // null = whole country
  late ArtisanSort _sort = widget.initialSort;
  bool _onlyAvailable = false;
  late String _query = widget.initialQuery;

  List<Artisan>? _result;
  int _requestId = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialQuery;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready) {
      _ready = true;
      _governorate = AppScope.read(context).governorate;
      _load();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    final id = ++_requestId;
    setState(() => _result = null);
    final list = await state.api.fetchArtisans(
      source: state.allArtisans,
      categoryId: _categoryId,
      governorate: _governorate,
      query: _query,
      onlyAvailable: _onlyAvailable,
      freeOn: state.now(),
      sort: _sort,
    );
    if (!mounted || id != _requestId) return;
    setState(() => _result = list);
  }

  Future<void> _pickGovernorate() async {
    final g = await showGovernorateSheet(
      context,
      selected: _governorate,
      includeAll: true,
    );
    if (g == null) return;
    _governorate = g == allGovernorates ? null : g;
    _load();
  }

  void _onSuggestion(Suggestion s) {
    switch (s.kind) {
      case SuggestionKind.trade:
        _categoryId = (s.payload as ServiceCategory).id;
        _query = '';
        _search.clear();
        _load();
      case SuggestionKind.governorate:
        _governorate = s.payload as String;
        _query = '';
        _search.clear();
        _load();
      case SuggestionKind.artisan:
        _search.clear();
        _query = '';
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                ArtisanProfileScreen(artisanId: (s.payload as Artisan).id),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final category = _categoryId == null
        ? null
        : ServiceCategory.byId(_categoryId!);
    final result = _result;
    final place = _governorate == null
        ? context.t('all_tunisia')
        : governorateName(_governorate!, lang);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: widget.embedded
            ? null
            : BackButton(key: const Key('results-back')),
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category?.label(lang) ?? context.t('search_title'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            if (result != null)
              Text(
                context.t('providers_count', {
                  'g': place,
                  'n': '${result.length}',
                  's': result.length > 1 ? 's' : '',
                }),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.muted,
                ),
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (widget.categoryId == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchSuggestField(
                controller: _search,
                hint: context.t('search_hint'),
                suggestions: (q) => buildSuggestions(
                  q,
                  lang: lang,
                  artisans: state.allArtisans,
                ),
                onSelected: _onSuggestion,
                onChanged: (q) {
                  _query = q.trim();
                  _load();
                },
                onSubmitted: (q) {
                  _query = q.trim();
                  _load();
                },
              ),
            ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                PlaceChip(
                  key: const Key('filter-governorate'),
                  label: place,
                  onTap: _pickGovernorate,
                ),
                const SizedBox(width: 8),
                PlaceChip(
                  key: const Key('filter-sort'),
                  icon: Icons.swap_vert_rounded,
                  label: context.t(
                    _sort == ArtisanSort.distance
                        ? 'sort_distance'
                        : 'sort_rating',
                  ),
                  onTap: () {
                    _sort = _sort == ArtisanSort.distance
                        ? ArtisanSort.rating
                        : ArtisanSort.distance;
                    _load();
                  },
                ),
                const SizedBox(width: 8),
                PlaceChip(
                  key: const Key('filter-available'),
                  icon: Icons.check_rounded,
                  selected: _onlyAvailable,
                  label: context.t('only_available'),
                  onTap: () {
                    _onlyAvailable = !_onlyAvailable;
                    _load();
                  },
                ),
              ],
            ),
          ),
          Expanded(child: _body(context, result)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, List<Artisan>? result) {
    if (result == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (result.isEmpty) {
      final noPlaceYet = _governorate != null;
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: noPlaceYet
            ? context.t('none_in_gov', {
                'g': governorateName(_governorate!, context.lang),
              })
            : context.t('search_empty'),
        message: noPlaceYet
            ? context.t('none_in_gov_sub')
            : context.t('search_empty_sub'),
        buttonLabel: noPlaceYet ? context.t('widen') : null,
        onPressed: noPlaceYet
            ? () {
                _governorate = null;
                _load();
              }
            : null,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: result.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) => ArtisanCard(
        artisan: result[i],
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ArtisanProfileScreen(artisanId: result[i].id),
          ),
        ),
      ),
    );
  }
}
