// Copyright 2026 Saible Ltd
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

/// Presentation layer for [DateRangePickerFormField].
library;

import 'package:date_picker_form_field/presentation/adaptive_date_range_picker.dart';
import 'package:date_picker_form_field/presentation/adaptive_date_range_picker_provider.dart';
import 'package:date_picker_form_field/presentation/date_picker_form_field.dart';
import 'package:date_picker_form_field/presentation/date_range_input_formatter.dart';
import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:saible_consulting_core/saible_consulting_core.dart' show SemanticField;

/// The current state of a date range input field, containing the parsed
/// `parsedDateRange` (or `null` if invalid, incomplete, or out of range) and
/// the `rawText` as typed.
typedef DateRangeInputValue = ({
  DateTimeRange? parsedDateRange,
  String rawText,
});

Future<DateTimeRange?> _chooseDateRange(
  BuildContext context,
  DateTimeRange? initialDateRange,
  DateTime firstDate,
  DateTime lastDate,
  TextEditingController controller,
  DateFormat dateFormat,
  String rangeSeparator,
  void Function(DateTimeRange)? onPickDateRange,
  void Function(DateRangeInputValue)? onDateRangeChanged,
  String? pickerHelpText,
) async => await context.read<AdaptiveDateRangePicker>().show(
  context: context,
  helpText: pickerHelpText,
  initialDateRange: initialDateRange,
  firstDate: firstDate,
  lastDate: lastDate,
).then((range) {
  if (range == null || !context.mounted) return null;
  controller.text = '${dateFormat.format(range.start)} $rangeSeparator ${dateFormat.format(range.end)}';
  onPickDateRange?.call(range);
  onDateRangeChanged?.call((rawText: controller.text, parsedDateRange: range));
  FocusScope.of(context).nextFocus();
  return range;
});

class const _DateRangePickerFormField({
  this.initialDateRange,
  this.firstDate,
  this.lastDate,
  this.rangeSeparator = '-',
  this.decoration,
  this.onPickDateRange,
  this.onDateRangeChanged,
  this.onEditText,
  this.onFieldSubmitted,
  this.onEditingComplete,
  this.focusNode,
  this.pickerHelpText,
  this.validator,
  this.onSaved,
}) extends StatefulWidget {
  final DateTimeRange? initialDateRange;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String rangeSeparator;
  final InputDecoration? decoration;
  final String? pickerHelpText;
  final FocusNode? focusNode;
  final void Function(DateTimeRange)? onPickDateRange;
  final void Function(DateRangeInputValue)? onDateRangeChanged;
  final void Function(String)? onEditText;
  final void Function(String)? onFieldSubmitted;
  final void Function()? onEditingComplete;
  final String? Function(DateTimeRange? range)? validator;
  final void Function(DateTimeRange? range)? onSaved;

  @override
  State<_DateRangePickerFormField> createState() => _DateRangePickerFormFieldState();
}

class _DateRangePickerFormFieldState() extends State<_DateRangePickerFormField> {
  late final TextEditingController controller;
  Locale? _lastLocale;
  DateTimeRange? currentRange;

  DateFormat _fieldDateFormat(BuildContext context) {
    final languageTag = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.yMd(languageTag)..useNativeDigits = false;
  }

  DateRangeInputValue _parseDateRange(String text, DateFormat dateFormat) {
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 16) return (rawText: text, parsedDateRange: null);
    final parts = text.split(' ${widget.rangeSeparator} ');
    if (parts.length != 2) return (rawText: text, parsedDateRange: null);
    try {
      final start = dateFormat.parseStrict(parts[0]);
      final end = dateFormat.parseStrict(parts[1]);
      if (end.isBefore(start)) return (rawText: text, parsedDateRange: null);
      return (rawText: text, parsedDateRange: DateTimeRange(start: start, end: end));
    } catch (_) {
      return (rawText: text, parsedDateRange: null);
    }
  }

  @override
  void initState() {
    super.initState();
    controller = TextEditingController();
    currentRange = widget.initialDateRange;
  }

  @override
  void dispose() {
    super.dispose();
    controller.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.maybeLocaleOf(context);
    if (locale == _lastLocale) return;
    _lastLocale = locale;
    final dateFormat = _fieldDateFormat(context);
    final range = currentRange;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      controller.text = range == null
          ? ''
          : '${dateFormat.format(range.start)} ${widget.rangeSeparator} ${dateFormat.format(range.end)}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageTag = Localizations.localeOf(context).toLanguageTag();
    final dateFormat = _fieldDateFormat(context);
    final inputFormatter = DateRangeInputFormatter(
      locale: languageTag,
      separator: widget.rangeSeparator,
    );
    return TextFormField(
      key: DateRangePickerFormField.textInputKey,
      focusNode: widget.focusNode,
      keyboardType: TextInputType.datetime,
      inputFormatters: [inputFormatter],
      onChanged: (text) {
        widget.onEditText?.call(text);
        final value = _parseDateRange(text, dateFormat);
        setState(() {
          currentRange = value.parsedDateRange;
        });
        widget.onDateRangeChanged?.call(value);
      },
      onFieldSubmitted: widget.onFieldSubmitted,
      onEditingComplete: widget.onEditingComplete,
      validator: (_) => widget.validator?.call(currentRange),
      onSaved: (_) => widget.onSaved?.call(currentRange),
      controller: controller,
      decoration: (widget.decoration ?? const InputDecoration()).copyWith(
        hintText: widget.decoration?.hintText ?? inputFormatter.hintText,
        errorMaxLines: widget.decoration?.errorMaxLines ?? 2,
        suffixIcon: widget.decoration?.suffixIcon ?? IconButton(
          key: DateRangePickerFormField.launchDateRangePickerKey,
          icon: const Icon(Icons.date_range),
          onPressed: () async {
            final range = await _chooseDateRange(
              context,
              _pickerInitialDateRange(),
              widget.firstDate ?? defaultFirstDate,
              widget.lastDate ?? defaultLastDate,
              controller,
              dateFormat,
              widget.rangeSeparator,
              widget.onPickDateRange,
              widget.onDateRangeChanged,
              widget.pickerHelpText,
            );
            if (range != null) {
              setState(() {
                currentRange = range;
              });
            }
          },
        ),
      ),
    );
  }

  DateTimeRange? _pickerInitialDateRange() {
    final proposed = widget.initialDateRange;
    if (proposed == null) return null;
    final first = widget.firstDate ?? defaultFirstDate;
    final last = widget.lastDate ?? defaultLastDate;
    final start = proposed.start.isBefore(first)
        ? first
        : (proposed.start.isAfter(last) ? last : proposed.start);
    final end = proposed.end.isBefore(start)
        ? start
        : (proposed.end.isAfter(last) ? last : proposed.end);
    return DateTimeRange(start: start, end: end);
  }
}

/// A form field widget for selecting or typing date ranges with calendar picker integration.
class DateRangePickerFormField({
  super.key,
  this.initialDateRange,
  this.firstDate,
  this.lastDate,
  this.rangeSeparator = '-',
  this.decoration,
  this.onPickDateRange,
  this.onDateRangeChanged,
  this.onEditText,
  this.onFieldSubmitted,
  this.onEditingComplete,
  this.focusNode,
  this.pickerHelpText,
  this.validator,
  this.onSaved,
  this.dateRangePicker,
  this.semanticId,
}) extends StatelessWidget {
  /// The [Key] for the text input field.
  static const textInputKey = Key('dateRangePickerTextField_textInput');

  /// The [Key] for the suffix icon button that launches the date range picker dialog.
  static const launchDateRangePickerKey = Key('dateRangePickerTextField_launchDateRangePicker');

  /// Creates a [DateRangePickerFormField].
  this {
    final effectiveFirst = firstDate ?? defaultFirstDate;
    final effectiveLast = lastDate ?? defaultLastDate;
    assert(
      !effectiveFirst.isAfter(effectiveLast),
      'firstDate ($effectiveFirst) must not be after lastDate ($effectiveLast).',
    );
    assert(rangeSeparator.length == 1, 'rangeSeparator must be a single character.');
  }

  /// The initial date range displayed and selected in the field.
  final DateTimeRange? initialDateRange;

  /// The earliest selectable date (defaults to [defaultFirstDate]).
  final DateTime? firstDate;

  /// The latest selectable date (defaults to [defaultLastDate]).
  final DateTime? lastDate;

  /// The single-character separator placed between the formatted start and end
  /// dates (defaults to `'-'`).
  final String rangeSeparator;

  /// The decoration applied to the underlying [TextFormField].
  final InputDecoration? decoration;

  /// Optional help text displayed in the date range picker dialog header.
  final String? pickerHelpText;

  /// An optional [FocusNode] to control the focus of the input field.
  final FocusNode? focusNode;

  /// Callback invoked when a date range is selected from the calendar dialog.
  final void Function(DateTimeRange)? onPickDateRange;

  /// Callback invoked when the date range value changes, firing the parsed
  /// [DateTimeRange] if valid or `null` if incomplete, invalid, or inverted.
  final void Function(DateRangeInputValue)? onDateRangeChanged;

  /// Callback invoked when the user edits text directly in the field.
  final void Function(String)? onEditText;

  /// Callback invoked when the user indicates they are done editing.
  final void Function(String)? onFieldSubmitted;

  /// Callback invoked when editing is complete on the text field.
  final void Function()? onEditingComplete;

  /// Validates the parsed [DateTimeRange] whenever the enclosing [Form] validates.
  final String? Function(DateTimeRange? range)? validator;

  /// Callback invoked with the parsed [DateTimeRange] (or `null`) when the
  /// enclosing [Form] saves.
  final void Function(DateTimeRange? range)? onSaved;

  /// An optional custom [AdaptiveDateRangePicker] to override the platform default.
  final AdaptiveDateRangePicker? dateRangePicker;

  /// Optional semantic identifier. When non-null, wraps the field in a
  /// [SemanticField] with this `identifier`.
  final String? semanticId;

  @override
  Widget build(BuildContext context) {
    final child = AdaptiveDateRangePickerProvider(
      dateRangePicker: dateRangePicker,
      child: _DateRangePickerFormField(
        initialDateRange: initialDateRange,
        firstDate: firstDate,
        lastDate: lastDate,
        rangeSeparator: rangeSeparator,
        decoration: decoration,
        onPickDateRange: onPickDateRange,
        onDateRangeChanged: onDateRangeChanged,
        onEditText: onEditText,
        onFieldSubmitted: onFieldSubmitted,
        onEditingComplete: onEditingComplete,
        focusNode: focusNode,
        pickerHelpText: pickerHelpText,
        validator: validator,
        onSaved: onSaved,
      ),
    );
    if (semanticId == null) return child;
    return SemanticField(
      identifier: semanticId,
      message: decoration?.errorText,
      child: child,
    );
  }
}
