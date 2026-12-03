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

/// Abstract interface for platform-adaptive date range pickers.
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

/// An adaptive date range picker that uses Cupertino styling on macOS and iOS
/// platforms, and Material styling on others.
abstract class const AdaptiveDateRangePicker() {
  /// Creates an [AdaptiveDateRangePicker].
  this;

  /// Displays the date range picker UI and resolves with the selected
  /// [DateTimeRange], or `null` if the user cancels.
  ///
  /// - [context]: The build context used to display the picker overlay/dialog.
  /// - [helpText]: Optional header/title text shown in the picker.
  /// - [initialDateRange]: The date range initially highlighted when the picker opens.
  /// - [firstDate]: The earliest selectable date.
  /// - [lastDate]: The latest selectable date.
  Future<DateTimeRange?> show({
    required BuildContext context,
    String? helpText,
    DateTimeRange? initialDateRange,
    required DateTime firstDate,
    required DateTime lastDate,
  });
}
