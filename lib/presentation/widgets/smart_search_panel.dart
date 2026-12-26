import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../controllers/directory_controller.dart';

/// Displays live smart-search suggestions OR recent searches & trending keywords.
class SmartSearchPanel extends StatelessWidget {
  const SmartSearchPanel({
    super.key,
    required this.query,
    required this.suggestions,
    required this.recentQueries,
    required this.onSelectSuggestion,
    required this.onSelectQuery,
    required this.onRemoveRecent,
    required this.onClearRecent,
  });

  final String query;
  final List<SearchSuggestion> suggestions;
  final List<String> recentQueries;
  final ValueChanged<SearchSuggestion> onSelectSuggestion;
  final ValueChanged<String> onSelectQuery;
  final ValueChanged<String> onRemoveRecent;
  final VoidCallback onClearRecent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final trimmed = query.trim();

    if (trimmed.isNotEmpty) {
      if (suggestions.isEmpty) return const SizedBox.shrink();

      return Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xxs,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Text(
                  'Suggestions',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (var i = 0; i < suggestions.length; i++) ...[
                _SuggestionTile(
                  suggestion: suggestions[i],
                  query: trimmed,
                  onTap: () => onSelectSuggestion(suggestions[i]),
                ),
                if (i < suggestions.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: AppSpacing.compactCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (recentQueries.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 17,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Recent Searches',
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: onClearRecent,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 6,
                      ),
                      minimumSize: const Size(48, 44),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    child: const Text('Clear all'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: recentQueries.map((term) {
                  return InputChip(
                    avatar: const Icon(Icons.history_rounded, size: 15),
                    label: Text(term),
                    onPressed: () => onSelectQuery(term),
                    onDeleted: () => onRemoveRecent(term),
                    deleteIcon: const Icon(Icons.close_rounded, size: 15),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Icon(
                  Icons.trending_up_rounded,
                  size: 17,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Popular Keywords',
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: DirectoryController.popularKeywords.map((keyword) {
                return ActionChip(
                  avatar: const Icon(Icons.search_rounded, size: 15),
                  label: Text(keyword),
                  onPressed: () => onSelectQuery(keyword),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.suggestion,
    required this.query,
    required this.onTap,
  });

  final SearchSuggestion suggestion;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final icon = switch (suggestion.type) {
      SearchSuggestionType.category => Icons.category_outlined,
      SearchSuggestionType.form => Icons.description_outlined,
      SearchSuggestionType.keyword => Icons.tag_rounded,
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 11,
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightedLabel(
                    text: suggestion.label,
                    query: query,
                  ),
                  if (suggestion.subtitle != null)
                    Text(
                      suggestion.subtitle!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.north_west_rounded,
              size: 15,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightedLabel extends StatelessWidget {
  const _HighlightedLabel({
    required this.text,
    required this.query,
  });

  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);

    if (index < 0 || query.isEmpty) {
      return Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colorScheme.primary,
            ),
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }
}
