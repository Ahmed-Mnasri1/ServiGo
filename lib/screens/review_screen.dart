import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/review.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/artisan_avatar.dart';
import 'confirmation_screen.dart';

/// Screen "7 · Avis": stars, little tags and a short comment.
/// Only possible after a call or a message started from the app.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.artisanId});

  final String artisanId;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  static const _tags = ['punctual', 'price', 'clean', 'kind'];

  final _comment = TextEditingController();
  final Set<String> _selected = {};
  int _stars = 0;
  bool _showError = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _publish() {
    if (_stars == 0) {
      setState(() => _showError = true);
      return;
    }
    final state = AppScope.read(context);
    state.addReview(
      widget.artisanId,
      stars: _stars,
      tags: _selected.toList(),
      text: _comment.text,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const ConfirmationScreen(isReport: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final a = state.artisanById(widget.artisanId);
    final contact = state.lastContact(widget.artisanId);
    if (a == null) return const Scaffold(body: SizedBox.shrink());
    final when = contact == null
        ? null
        : context.t(
            contact.kind == ContactKind.call ? 'you_called' : 'you_wrote',
            {'d': formatDate(contact.at, lang)},
          );

    return Scaffold(
      appBar: AppBar(title: Text(context.t('your_review'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ArtisanAvatar(artisan: a, size: 46),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.displayName(lang),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: context.navy,
                              ),
                            ),
                            if (when != null)
                              Text(
                                when,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                context.t('how_went'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: context.navy,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      key: Key('star-$i'),
                      iconSize: 40,
                      onPressed: () => setState(() {
                        _stars = i;
                        _showError = false;
                      }),
                      icon: Icon(
                        i <= _stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: AppTheme.amber,
                      ),
                    ),
                ],
              ),
              SizedBox(
                height: 22,
                child: Text(
                  _stars == 0 ? '' : context.t('stars_$_stars'),
                  style: TextStyle(fontSize: 13.5, color: AppTheme.muted),
                ),
              ),
              if (_showError)
                Text(
                  context.t('pick_stars'),
                  key: const Key('stars-error'),
                  style: const TextStyle(
                    color: AppTheme.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final t in _tags)
                    FilterChip(
                      key: Key('tag-$t'),
                      label: Text(context.t('tag_$t')),
                      selected: _selected.contains(t),
                      showCheckmark: true,
                      selectedColor: AppTheme.orange.withValues(alpha: 0.16),
                      onSelected: (on) => setState(
                        () => on ? _selected.add(t) : _selected.remove(t),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('review-text'),
                controller: _comment,
                minLines: 3,
                maxLines: 5,
                maxLength: 300,
                decoration: InputDecoration(hintText: context.t('story_hint')),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('publish-review'),
                onPressed: _publish,
                child: Text(context.t('publish_review')),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.t('later')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
