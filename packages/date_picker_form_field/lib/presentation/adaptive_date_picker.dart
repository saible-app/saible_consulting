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

/// Abstract interface for platform-adaptive date pickers.
library;

import 'package:flutter/widgets.dart';

/// An adaptive date picker that uses Cupertino styling in MacOS and iOS platforms, and Material styling in others
abstract class const AdaptiveDatePicker() {
  /// Creates an [AdaptiveDatePicker].
  this;

  /// Displays the date picker UI and resolves with the selected [DateTime],
  /// or `null` if the user cancels.
  ///
  /// - [context]: The build context used to display the picker overlay/dialog.
  /// - [helpText]: Optional header/title text shown in the picker.
  /// - [initialDate]: The date initially highlighted when the picker opens.
  /// - [firstDate]: The earliest selectable date.
  /// - [lastDate]: The latest selectable date.
  Future<DateTime?> show({
    required BuildContext context,
    String? helpText,
    DateTime? initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  });
}
