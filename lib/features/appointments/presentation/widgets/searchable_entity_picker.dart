import 'package:flutter/material.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';

typedef EntityLabel<T> = String Function(T item);
typedef EntityId<T> = int Function(T item);

/// Search field + result list + optional add action for picking an entity.
class SearchableEntityPicker<T> extends StatefulWidget {
  const SearchableEntityPicker({
    super.key,
    required this.label,
    required this.items,
    required this.labelOf,
    required this.idOf,
    required this.selectedId,
    required this.onSelected,
    required this.onQueryChanged,
    this.onAdd,
    this.enabled = true,
    this.emptyHint,
  });

  final String label;
  final List<T> items;
  final EntityLabel<T> labelOf;
  final EntityId<T> idOf;
  final int? selectedId;
  final ValueChanged<T> onSelected;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback? onAdd;
  final bool enabled;
  final String? emptyHint;

  @override
  State<SearchableEntityPicker<T>> createState() => _SearchableEntityPickerState<T>();
}

class _SearchableEntityPickerState<T> extends State<SearchableEntityPicker<T>> {
  late final TextEditingController _query;
  var _showList = false;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: _selectedLabel());
  }

  @override
  void didUpdateWidget(covariant SearchableEntityPicker<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedId != widget.selectedId || oldWidget.items != widget.items) {
      final label = _selectedLabel();
      if (_query.text != label && !_showList) {
        _query.text = label;
      }
    }
  }

  String _selectedLabel() {
    if (widget.selectedId == null) return '';
    for (final item in widget.items) {
      if (widget.idOf(item) == widget.selectedId) return widget.labelOf(item);
    }
    return '';
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _query,
                enabled: widget.enabled,
                decoration: InputDecoration(
                  labelText: widget.label,
                  suffixIcon: const Icon(Icons.search),
                ),
                onTap: widget.enabled
                    ? () {
                        setState(() => _showList = true);
                        widget.onQueryChanged(_query.text);
                      }
                    : null,
                onChanged: (v) {
                  setState(() => _showList = true);
                  widget.onQueryChanged(v);
                },
              ),
            ),
            if (widget.onAdd != null) ...[
              SizedBox(width: tokens.spacingS),
              IconButton(
                tooltip: ArStrings.add,
                onPressed: widget.enabled ? widget.onAdd : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ],
        ),
        if (_showList && widget.enabled) ...[
          SizedBox(height: tokens.spacingS),
          Material(
            color: tokens.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radiusField),
              side: BorderSide(color: tokens.outline),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: widget.items.isEmpty
                  ? ListTile(title: Text(widget.emptyHint ?? ArStrings.noResults))
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: widget.items.length,
                      itemBuilder: (context, index) {
                        final item = widget.items[index];
                        final selected = widget.idOf(item) == widget.selectedId;
                        return ListTile(
                          dense: true,
                          selected: selected,
                          title: Text(widget.labelOf(item)),
                          onTap: () {
                            widget.onSelected(item);
                            setState(() {
                              _showList = false;
                              _query.text = widget.labelOf(item);
                            });
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ],
    );
  }
}
