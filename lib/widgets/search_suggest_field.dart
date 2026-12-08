import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/suggestion.dart';
import '../theme/app_theme.dart';
import '../utils/text.dart';

/// A search bar that shows a list of suggestions while the user types.
///
/// - Touching a line chooses the suggestion ([onSelected]).
/// - Touching the small arrow of a line only completes the text in the bar,
///   so the user can keep typing.
class SearchSuggestField extends StatefulWidget {
  const SearchSuggestField({
    super.key,
    required this.controller,
    required this.hint,
    required this.suggestions,
    required this.onSelected,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;

  /// Gives the suggestions for the text typed so far.
  final List<Suggestion> Function(String query) suggestions;

  final ValueChanged<Suggestion> onSelected;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<SearchSuggestField> createState() => _SearchSuggestFieldState();
}

class _SearchSuggestFieldState extends State<SearchSuggestField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _complete(Suggestion s) {
    widget.controller.value = TextEditingValue(
      text: s.text,
      selection: TextSelection.collapsed(offset: s.text.length),
    );
    widget.onChanged?.call(s.text);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        return RawAutocomplete<Suggestion>(
          textEditingController: widget.controller,
          focusNode: _focus,
          optionsBuilder: (value) => widget.suggestions(value.text),
          displayStringForOption: (s) => s.text,
          onSelected: (s) {
            _focus.unfocus();
            widget.onSelected(s);
          },
          fieldViewBuilder: (context, controller, focusNode, _) {
            return ListenableBuilder(
              listenable: controller,
              builder: (context, _) => TextField(
                controller: controller,
                focusNode: focusNode,
                textInputAction: TextInputAction.search,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  // The magnifier searches what was typed, like the keyboard's
                  // search key.
                  prefixIcon: IconButton(
                    key: const Key('search-submit'),
                    tooltip: context.t('nav_search'),
                    icon: const Icon(Icons.search_rounded),
                    onPressed: () {
                      focusNode.unfocus();
                      widget.onSubmitted?.call(controller.text);
                    },
                  ),
                  suffixIcon: controller.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: context.t('clear'),
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            controller.clear();
                            widget.onChanged?.call('');
                          },
                        ),
                ),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            final list = options.toList();
            return Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Material(
                  elevation: 8,
                  shadowColor: Colors.black38,
                  color: context.card,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: box.maxWidth,
                      maxHeight: 300,
                    ),
                    child: ListView.separated(
                      key: const Key('suggestions'),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shrinkWrap: true,
                      itemCount: list.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        indent: 60,
                        color: Colors.blueGrey.shade50,
                      ),
                      itemBuilder: (context, i) => _SuggestionTile(
                        key: Key(
                          'suggestion-${list[i].kind.name}-${list[i].text}',
                        ),
                        item: list[i],
                        query: widget.controller.text,
                        onTap: () => onSelected(list[i]),
                        onComplete: () => _complete(list[i]),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    super.key,
    required this.item,
    required this.query,
    required this.onTap,
    required this.onComplete,
  });

  final Suggestion item;
  final String query;
  final VoidCallback onTap;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final color = item.color ?? context.navy;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, size: 19, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Highlighted(text: item.text, query: query),
                  if (item.subtitle != null)
                    Text(
                      item.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: AppTheme.muted),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: context.t('complete'),
              visualDensity: VisualDensity.compact,
              onPressed: onComplete,
              icon: Icon(
                Icons.north_west_rounded,
                size: 18,
                color: AppTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The text with the part already typed in bold orange.
class _Highlighted extends StatelessWidget {
  const _Highlighted({required this.text, required this.query});

  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: context.navy,
    );
    final nt = normalizeText(text);
    final nq = normalizeText(query.trim());
    final i = nq.isEmpty ? -1 : nt.indexOf(nq);
    if (i < 0 || nt.length != text.length) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: base,
      );
    }
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: text.substring(0, i)),
          TextSpan(
            text: text.substring(i, i + nq.length),
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: AppTheme.orange,
            ),
          ),
          TextSpan(text: text.substring(i + nq.length)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
