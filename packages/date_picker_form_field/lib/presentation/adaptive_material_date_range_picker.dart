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

/// Material-styled adaptive date range picker implementation.
library;

import 'package:date_picker_form_field/presentation/adaptive_date_range_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a date range picker using the Material UI library. This is primarily
/// for Android and web platforms.
final class AdaptiveMaterialDateRangePicker() extends AdaptiveDateRangePicker {
  /// Creates an [AdaptiveMaterialDateRangePicker].
  this;

  @override
  Future<DateTimeRange?> show({
    required BuildContext context,
    String? helpText,
    DateTimeRange? initialDateRange,
    required DateTime firstDate,
    required DateTime lastDate,
  }) => showDateRangePicker(
    context: context,
    helpText: helpText,
    initialDateRange: initialDateRange,
    firstDate: firstDate,
    lastDate: lastDate,
    initialEntryMode: DatePickerEntryMode.calendarOnly,
    builder: (context, child) => Theme(
      data: Theme.of(context).copyWith(textButtonTheme: const TextButtonThemeData()),
      child: child!,
    ),
  );
}
