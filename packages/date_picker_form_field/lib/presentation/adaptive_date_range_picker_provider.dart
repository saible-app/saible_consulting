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

/// Inherited provider that supplies an [AdaptiveDateRangePicker] for the current platform.
library;

import 'package:date_picker_form_field/presentation/adaptive_cupertino_date_range_picker.dart';
import 'package:date_picker_form_field/presentation/adaptive_date_range_picker.dart';
import 'package:date_picker_form_field/presentation/adaptive_material_date_range_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Provides an adaptive date range picker depending on the widget platform.
class const AdaptiveDateRangePickerProvider({
  super.key,
  required this.child,
  this.dateRangePicker,
}) extends StatelessWidget {
  /// Creates an [AdaptiveDateRangePickerProvider].
  this;

  /// The widget below this provider in the tree.
  final Widget child;

  /// An optional custom [AdaptiveDateRangePicker] to override the platform default.
  final AdaptiveDateRangePicker? dateRangePicker;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    return Provider<AdaptiveDateRangePicker>.value(
      value: dateRangePicker ?? switch ((platform, kIsWeb)) {
        (_, true) => AdaptiveMaterialDateRangePicker(),
        (TargetPlatform.iOS || TargetPlatform.macOS, _) => AdaptiveCupertinoDateRangePicker(),
        _ => AdaptiveMaterialDateRangePicker(),
      },
      child: child,
    );
  }
}
