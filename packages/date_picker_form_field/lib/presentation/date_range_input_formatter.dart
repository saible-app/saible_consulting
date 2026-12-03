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

  bool _isSeparator(String char) {
    if (char == _pattern.separator || char == separator) return true;
    return char == '/' || char == '.' || char == '-' || char == ' ' || char == ',';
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

    final buffer = StringBuffer();
    int partIdx = 0;
    final currentPartDigits = StringBuffer();
    bool rangeSeparatorWritten = false;

    void commitCurrentPart({required bool addSeparator}) {
      if (currentPartDigits.isEmpty) return;
      final part = _pattern.parts[partIdx % 3];
      String digits = currentPartDigits.toString();
      if (addSeparator && digits.length == 1 && (part == _DatePart.day || part == _DatePart.month)) {
        digits = '0$digits';
      }
      buffer.write(digits);
      if (partIdx == 2) {
        if (addSeparator) {
          buffer.write(_rangeSeparator);
          rangeSeparatorWritten = true;
        }
      } else if (addSeparator && partIdx < 5) {
        buffer.write(_pattern.separator);
      }
      currentPartDigits.clear();
      partIdx++;
    }

    for (int i = 0; i < newValue.text.length; i++) {
      if (partIdx >= 6) break;
      final char = newValue.text[i];
      final isDigit = char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57;

      if (isDigit) {
        if (partIdx == 3 && !rangeSeparatorWritten) {
          buffer.write(_rangeSeparator);
          rangeSeparatorWritten = true;
        }
        final part = _pattern.parts[partIdx % 3];
        final maxDigits = part == _DatePart.year ? 4 : 2;
        if (currentPartDigits.length == maxDigits) {
          commitCurrentPart(addSeparator: true);
          if (partIdx < 6) {
            currentPartDigits.write(char);
          }
        } else {
          currentPartDigits.write(char);
        }
      } else if (_isSeparator(char)) {
        if (currentPartDigits.isNotEmpty) {
          commitCurrentPart(addSeparator: true);
        } else if (partIdx == 3 && !rangeSeparatorWritten) {
          buffer.write(_rangeSeparator);
          rangeSeparatorWritten = true;
        }
      }
    }

    if (currentPartDigits.isNotEmpty && partIdx < 6) {
      final part = _pattern.parts[partIdx % 3];
      final maxDigits = part == _DatePart.year ? 4 : 2;
      final completedStartYear = partIdx == 2 && currentPartDigits.length == maxDigits;
      commitCurrentPart(addSeparator: completedStartYear);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
