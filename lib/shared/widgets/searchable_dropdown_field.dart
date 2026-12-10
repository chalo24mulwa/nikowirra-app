import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';

/// A dropdown field that opens a searchable bottom sheet instead of a plain
/// native picker — for fields with long option lists (professions,
/// categories, counties, constituencies, towns) where scrolling to find an
/// entry is impractical. Drop-in `FormField` replacement for
/// `DropdownButtonFormField`, so it keeps working with an enclosing `Form`'s
/// `validator`/`.validate()`.
class SearchableDropdownField<T> extends FormField<T> {
  SearchableDropdownField({
    super.key,
    required String label,
    required List<T> items,
    required String Function(T) itemLabel,
    super.initialValue,
    ValueChanged<T?>? onChanged,
    super.validator,
    bool enabled = true,
    String? disabledHint,
  }) : super(
          builder: (field) {
            final value = field.value;
            final displayText = value != null ? itemLabel(value) : null;
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: !enabled
                  ? null
                  : () async {
                      final selected = await showModalBottomSheet<T>(
                        context: field.context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(WirraSurface.radius)),
                        ),
                        builder: (ctx) => _SearchSheet<T>(title: label, items: items, itemLabel: itemLabel),
                      );
                      if (selected != null) {
                        field.didChange(selected);
                        onChanged?.call(selected);
                      }
                    },
              child: InputDecorator(
                isEmpty: displayText == null,
                decoration: InputDecoration(
                  labelText: label,
                  hintText: enabled ? null : (disabledHint ?? 'Select $label first'),
                  errorText: field.errorText,
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                  enabled: enabled,
                ),
                child: displayText == null
                    ? null
                    : Text(displayText, overflow: TextOverflow.ellipsis),
              ),
            );
          },
        );
}

class _SearchSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) itemLabel;

  const _SearchSheet({required this.title, required this.items, required this.itemLabel});

  @override
  State<_SearchSheet<T>> createState() => _SearchSheetState<T>();
}

class _SearchSheetState<T> extends State<_SearchSheet<T>> {
  final _query = TextEditingController();
  late List<T> _filtered = widget.items;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _onQueryChanged(String q) {
    setState(() {
      _filtered = q.isEmpty
          ? widget.items
          : widget.items
              .where((i) => widget.itemLabel(i).toLowerCase().contains(q.toLowerCase()))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _query,
                  autofocus: true,
                  onChanged: _onQueryChanged,
                  decoration: InputDecoration(
                    hintText: 'Search…',
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _query,
                      builder: (context, value, _) => value.text.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(
                              icon: const Icon(LucideIcons.x, size: 16),
                              onPressed: () {
                                _query.clear();
                                _onQueryChanged('');
                              },
                            ),
                    ),
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(WirraSurface.pillRadius)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _filtered.isEmpty
                    ? const Center(child: Text('No matches.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final item = _filtered[index];
                          return ListTile(
                            title: Text(widget.itemLabel(item)),
                            onTap: () => Navigator.of(context).pop(item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
