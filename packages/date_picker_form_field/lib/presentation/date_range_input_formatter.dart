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

/// Locale-aware [TextInputFormatter] for typed date range input.
library;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

enum _DatePart() { day, month, year }

class const _DatePattern({required this.parts, required this.separator}) {
  final List<_DatePart> parts;
  final String separator;
}

/// Formats user date range input dynamically based on the date format of the
/// given [locale] and a single-character [separator] between start and end dates.
class DateRangeInputFormatter({
  this.locale = 'en_GB',
  this.separator = '-',
}) extends TextInputFormatter {
  /// Creates a [DateRangeInputFormatter] configured for [locale] and [separator].
  this : assert(separator.length == 1, 'separator must be a single character.') {
    _pattern = _parseLocale(locale);
  }

  /// The locale string (e.g. `'en_GB'`, `'en_US'`) determining the date part
  /// ordering and date separator.
  final String locale;

  /// The single-character separator placed between the start and end dates
  /// (defaults to `'-'`).
  final String separator;

  late final _DatePattern _pattern;

  String get _rangeSeparator => ' $separator ';

  /// Hint text matching the locale and [separator]
  /// (e.g. `"DD/MM/YYYY - DD/MM/YYYY"`).
  String get hintText {
    final single = _pattern.parts
        .map(
          (part) => switch (part) {
            _DatePart.day => 'DD',
            _DatePart.month => 'MM',
            _DatePart.year => 'YYYY',
          },
        )
        .join(_pattern.separator);
    return '$single$_rangeSeparator$single';
  }

  static _DatePattern _parseLocale(String locale) {
    final rawPattern = DateFormat.yMd(locale).pattern ?? 'dd/MM/yyyy';
    final separatorMatch = RegExp('[^a-zA-Z0-9]').firstMatch(rawPattern);
    final sep = separatorMatch?.group(0) ?? '/';

    final parts = <_DatePart>[];
    for (int i = 0; i < rawPattern.length; i++) {
      final char = rawPattern[i].toLowerCase();
      if (char == 'y' && !parts.contains(_DatePart.year)) {
        parts.add(_DatePart.year);
      } else if (char == 'm' && !parts.contains(_DatePart.month)) {
        parts.add(_DatePart.month);
      } else if (char == 'd' && !parts.contains(_DatePart.day)) {
        parts.add(_DatePart.day);
      }
    }

    if (parts.length < 3) {
      return const _DatePattern(
        parts: [_DatePart.day, _DatePart.month, _DatePart.year],
        separator: '/',
      );
    }

    return _DatePattern(parts: parts, separator: sep);
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final isDeleting = newValue.text.length < oldValue.text.length &&
        oldValue.text.startsWith(newValue.text);
    if (isDeleting) {
      String text = newValue.text;
      if (text.endsWith(_rangeSeparator)) {
        text = text.substring(0, text.length - _rangeSeparator.length);
      } else if (text.endsWith(' $separator')) {
        text = text.substring(0, text.length - 2);
      } else if (text.endsWith(' ')) {
        text = text.substring(0, text.length - 1);
      } else if (text.endsWith(_pattern.separator)) {
        text = text.substring(0, text.length - _pattern.separator.length);
      }
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    // Extract all ASCII digits (up to 16: 8 for start date, 8 for end date).
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clampedDigits = digits.length > 16 ? digits.substring(0, 16) : digits;

    final startDigits = clampedDigits.length > 8
        ? clampedDigits.substring(0, 8)
        : clampedDigits;
    final endDigits = clampedDigits.length > 8
        ? clampedDigits.substring(8)
        : '';

    final buffer = StringBuffer(_formatSingleDate(startDigits));
    if (startDigits.length == 8 && endDigits.isNotEmpty) {
      buffer
        ..write(_rangeSeparator)
        ..write(_formatSingleDate(endDigits));
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatSingleDate(String digits) {
    final buffer = StringBuffer();
    int idx = 0;
    for (int partIdx = 0; partIdx < _pattern.parts.length && idx < digits.length; partIdx++) {
      final maxDigits = _pattern.parts[partIdx] == _DatePart.year ? 4 : 2;
      final take = (digits.length - idx).clamp(0, maxDigits);
      buffer.write(digits.substring(idx, idx + take));
      idx += take;
      if (take == maxDigits && partIdx < _pattern.parts.length - 1 && idx < digits.length) {
        buffer.write(_pattern.separator);
      }
    }
    return buffer.toString();
  }
}
