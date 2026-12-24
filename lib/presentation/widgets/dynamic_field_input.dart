import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../domain/entities/form_field_entity.dart';

/// Renders the appropriate Material 3 input control for a [FormFieldEntity].
class DynamicFieldInput extends StatefulWidget {
  const DynamicFieldInput({
    super.key,
    required this.field,
    required this.value,
    required this.errorText,
    required this.accentColor,
    required this.onChanged,
    required this.onToggleOption,
  });

  final FormFieldEntity field;
  final dynamic value;
  final String? errorText;
  final Color accentColor;
  final ValueChanged<dynamic> onChanged;
  final ValueChanged<String> onToggleOption;

  @override
  State<DynamicFieldInput> createState() => _DynamicFieldInputState();
}

class _DynamicFieldInputState extends State<DynamicFieldInput> {
  TextEditingController? _textController;

  bool get _usesTextController => switch (widget.field.type) {
        FormFieldType.text ||
        FormFieldType.email ||
        FormFieldType.phone ||
        FormFieldType.multiline =>
          true,
        _ => false,
      };

  @override
  void initState() {
    super.initState();
    if (_usesTextController) {
      _textController = TextEditingController(
        text: (widget.value as String?) ?? '',
      );
    }
  }

  @override
  void didUpdateWidget(covariant DynamicFieldInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_usesTextController) {
      final externalText = (widget.value as String?) ?? '';
      if (_textController != null && _textController!.text != externalText) {
        _textController!.value = TextEditingValue(
          text: externalText,
          selection: TextSelection.collapsed(offset: externalText.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _textController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (field.type != FormFieldType.toggle) ...[
          _FieldLabel(field: field),
          const SizedBox(height: 8),
        ],
        _buildControl(context),
        if (field.helperText != null &&
            widget.errorText == null &&
            field.type != FormFieldType.toggle) ...[
          const SizedBox(height: 6),
          Text(
            field.helperText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (widget.errorText != null && !_usesTextController && field.type != FormFieldType.dropdown) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.error_outline_rounded, size: 15, color: colorScheme.error),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  widget.errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildControl(BuildContext context) {
    final field = widget.field;
    final colorScheme = Theme.of(context).colorScheme;

    switch (field.type) {
      case FormFieldType.text:
      case FormFieldType.email:
      case FormFieldType.phone:
      case FormFieldType.multiline:
        final isMultiline = field.type == FormFieldType.multiline;
        return TextField(
          controller: _textController,
          maxLines: isMultiline ? 4 : 1,
          minLines: isMultiline ? 3 : 1,
          maxLength: field.maxLength,
          keyboardType: switch (field.type) {
            FormFieldType.email => TextInputType.emailAddress,
            FormFieldType.phone => TextInputType.phone,
            FormFieldType.multiline => TextInputType.multiline,
            _ => TextInputType.text,
          },
          decoration: InputDecoration(
            hintText: field.hint,
            errorText: widget.errorText,
            prefixIcon: switch (field.type) {
              FormFieldType.email => const Icon(Icons.email_outlined, size: 20),
              FormFieldType.phone => const Icon(Icons.phone_outlined, size: 20),
              _ => null,
            },
          ),
          onChanged: widget.onChanged,
        );

      case FormFieldType.dropdown:
        final current = widget.value as String?;
        return DropdownButtonFormField<String>(
          initialValue: (current != null && field.options.contains(current))
              ? current
              : null,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: field.hint ?? 'Select an option',
            errorText: widget.errorText,
          ),
          items: field.options
              .map(
                (option) => DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                ),
              )
              .toList(),
          onChanged: widget.onChanged,
        );

      case FormFieldType.radio:
        final selected = widget.value as String?;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: field.options.map((option) {
            final isSelected = selected == option;
            return ChoiceChip(
              label: Text(option),
              selected: isSelected,
              showCheckmark: true,
              selectedColor: widget.accentColor.withValues(alpha: 0.18),
              checkmarkColor: widget.accentColor,
              labelStyle: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? widget.accentColor : colorScheme.onSurface,
              ),
              side: BorderSide(
                color: isSelected
                    ? widget.accentColor
                    : colorScheme.outlineVariant,
              ),
              onSelected: (_) => widget.onChanged(option),
            );
          }).toList(),
        );

      case FormFieldType.checkboxGroup:
        final selectedList = (widget.value as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toSet();
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: field.options.map((option) {
            final isSelected = selectedList.contains(option);
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              selectedColor: widget.accentColor.withValues(alpha: 0.18),
              checkmarkColor: widget.accentColor,
              labelStyle: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? widget.accentColor : colorScheme.onSurface,
              ),
              side: BorderSide(
                color: isSelected
                    ? widget.accentColor
                    : colorScheme.outlineVariant,
              ),
              onSelected: (_) => widget.onToggleOption(option),
            );
          }).toList(),
        );

      case FormFieldType.toggle:
        final isOn = widget.value == true;
        return Material(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          child: SwitchListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            title: Text(
              field.label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            subtitle: field.helperText != null ? Text(field.helperText!) : null,
            activeThumbColor: widget.accentColor,
            value: isOn,
            onChanged: widget.onChanged,
          ),
        );

      case FormFieldType.rating:
        final current = widget.value is int ? widget.value as int : 0;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.errorText != null
                  ? colorScheme.error
                  : colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  tooltip: '$star star${star == 1 ? '' : 's'}',
                  onPressed: () => widget.onChanged(star),
                  icon: Icon(
                    star <= current
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 32,
                    color: star <= current
                        ? Colors.amber.shade600
                        : colorScheme.outline,
                  ),
                ),
              const Spacer(),
              if (current > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    '$current / 5',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
            ],
          ),
        );

      case FormFieldType.slider:
        final min = field.minValue ?? 0;
        final max = field.maxValue ?? 10;
        final raw = widget.value is num
            ? (widget.value as num).toDouble()
            : (field.defaultValue as num?)?.toDouble() ?? min;
        final clamped = raw.clamp(min, max);
        final display = clamped == clamped.roundToDouble()
            ? clamped.round().toString()
            : clamped.toStringAsFixed(1);

        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Selected value',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  Text(
                    field.unit != null ? '$display ${field.unit}' : display,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: widget.accentColor,
                        ),
                  ),
                ],
              ),
              Slider(
                min: min,
                max: max,
                divisions: field.divisions,
                value: clamped,
                activeColor: widget.accentColor,
                label: display,
                onChanged: widget.onChanged,
              ),
            ],
          ),
        );

      case FormFieldType.date:
        final dateStr = widget.value as String?;
        final parsed =
            (dateStr != null && dateStr.isNotEmpty) ? DateTime.tryParse(dateStr) : null;
        return InkWell(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDatePicker(
              context: context,
              initialDate: parsed ?? DateTime(now.year - 20),
              firstDate: DateTime(1920),
              lastDate: now,
            );
            if (picked != null) {
              widget.onChanged(picked.toIso8601String());
            }
          },
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            decoration: InputDecoration(
              errorText: widget.errorText,
              prefixIcon: const Icon(Icons.calendar_today_outlined, size: 19),
              suffixIcon: parsed != null
                  ? IconButton(
                      tooltip: 'Clear date',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => widget.onChanged(''),
                    )
                  : null,
            ),
            child: Text(
              parsed != null
                  ? DateFormatter.formatDate(parsed)
                  : (field.hint ?? 'Choose date'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: parsed != null
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        );
    }
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.field});

  final FormFieldEntity field;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Flexible(
          child: Text(
            field.label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        if (field.required)
          Text(
            ' *',
            style: TextStyle(
              color: colorScheme.error,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}
