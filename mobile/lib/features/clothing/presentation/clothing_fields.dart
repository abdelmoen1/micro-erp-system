import 'package:flutter/material.dart';

import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// The sections most clothing shops have, offered before any is saved.
List<String> defaultCategories(AppLocalizations t) => [t.cloCatMen, t.cloCatWomen, t.cloCatKids, t.cloCatShoes, t.cloCatAccessories];

List<String> defaultSeasons(AppLocalizations t) => [t.cloSeasonSummer, t.cloSeasonWinter, t.cloSeasonAll];

/// Chips to pick values from [options], plus a field to type one that is not there. [single]
/// keeps one value at most (a section, a season); otherwise several (sizes, colours).
class PickChips extends StatefulWidget {
  const PickChips({
    super.key,
    required this.options,
    required this.picked,
    required this.onChanged,
    this.single = false,
    this.enabled = true,
    this.fieldKey,
  });

  final List<String> options;
  final Set<String> picked;
  final ValueChanged<Set<String>> onChanged;
  final bool single;
  final bool enabled;
  final String? fieldKey;

  @override
  State<PickChips> createState() => _PickChipsState();
}

class _PickChipsState extends State<PickChips> {
  final _input = TextEditingController();
  final _typed = <String>[];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _toggle(String value, bool on) {
    final next = widget.single ? <String>{} : {...widget.picked};
    if (on) {
      next.add(value);
    } else {
      next.remove(value);
    }
    widget.onChanged(next);
  }

  void _addTyped() {
    final value = _input.text.trim();
    if (value.isEmpty) return;
    setState(() {
      if (!widget.options.contains(value) && !_typed.contains(value)) _typed.add(value);
      _input.clear();
    });
    _toggle(value, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final all = [
      ...widget.options,
      for (final v in _typed)
        if (!widget.options.contains(v)) v,
      for (final v in widget.picked)
        if (!widget.options.contains(v) && !_typed.contains(v)) v,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in all)
              FilterChip(
                label: Text(option),
                selected: widget.picked.contains(option),
                onSelected: widget.enabled ? (on) => _toggle(option, on) : null,
                selectedColor: HisbahColors.primaryTint,
                checkmarkColor: HisbahColors.primary,
                side: BorderSide(color: widget.picked.contains(option) ? HisbahColors.primary : HisbahColors.border),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: widget.fieldKey == null ? null : Key(widget.fieldKey!),
                  controller: _input,
                  enabled: widget.enabled,
                  decoration: InputDecoration(hintText: t.varCustomHint, isDense: true),
                  onSubmitted: (_) => _addTyped(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: t.varAddChip,
                onPressed: widget.enabled ? _addTyped : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
