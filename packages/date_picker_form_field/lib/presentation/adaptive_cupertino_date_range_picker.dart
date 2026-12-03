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

/// Cupertino-styled adaptive date range picker implementation.
library;

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:date_picker_form_field/presentation/adaptive_date_range_picker.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

enum _RangeEndpoint() { start, end }

class const _CupertinoDateRangeToolbar({
  required this.cancelText,
  this.helpText,
  required this.onCancel,
  required this.onDone,
}) extends StatelessWidget {
  final String cancelText;
  final String? helpText;
  final VoidCallback onCancel;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: CupertinoColors.secondarySystemBackground.resolveFrom(context),
      border: Border(
        bottom: BorderSide(color: CupertinoColors.separator.resolveFrom(context), width: 0),
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CupertinoButton(
          key: AdaptiveCupertinoDateRangePicker.cancelButtonKey,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          onPressed: onCancel,
          child: Text(cancelText),
        ),
        if (helpText != null && helpText!.isNotEmpty)
          Expanded(
            child: Text(
              helpText!,
              textAlign: TextAlign.center,
              style: CupertinoTheme.of(context).textTheme.navTitleTextStyle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        CupertinoButton(
          key: AdaptiveCupertinoDateRangePicker.doneButtonKey,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          onPressed: onDone,
          child: const Text('Done'),
        ),
      ],
    ),
  );
}

/// Shows a date range picker using the Cupertino UI library. This is primarily
/// for Apple-supported platforms, conforming to their native UI date-picking
/// implementation.
final class AdaptiveCupertinoDateRangePicker() extends AdaptiveDateRangePicker {
  /// Creates an [AdaptiveCupertinoDateRangePicker].
  this;

  /// The [Key] for the cancel button in the Cupertino date range picker toolbar.
  static const cancelButtonKey = Key('cupertinoDateRangePicker_cancelButton');

  /// The [Key] for the done button in the Cupertino date range picker toolbar.
  static const doneButtonKey = Key('cupertinoDateRangePicker_doneButton');

  /// The [Key] for the segmented control toggling between start and end dates.
  static const endpointToggleKey = Key('cupertinoDateRangePicker_endpointToggle');

  @override
  Future<DateTimeRange?> show({
    required BuildContext context,
    String? helpText,
    DateTimeRange? initialDateRange,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final now = DateTime.now();
    final clampedNow = now.isBefore(firstDate)
        ? firstDate
        : (now.isAfter(lastDate) ? lastDate : now);
    DateTime start = initialDateRange?.start ?? clampedNow;
    DateTime end = initialDateRange?.end ?? start;
    DateTimeRange? result;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) {
        var activeEndpoint = _RangeEndpoint.start;
        return StatefulBuilder(
          builder: (popupContext, setModalState) {
            final backgroundColor = CupertinoColors.systemBackground.resolveFrom(popupContext);
            final cupertinoLocalizations = Localizations.of<CupertinoLocalizations>(
              popupContext,
              CupertinoLocalizations,
            );
            final cancelText = cupertinoLocalizations?.cancelButtonLabel ?? 'Cancel';
            final activeDate = activeEndpoint == _RangeEndpoint.start ? start : end;
            final minDate = activeEndpoint == _RangeEndpoint.start ? firstDate : start;

            return ColoredBox(
              color: backgroundColor,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CupertinoDateRangeToolbar(
                      cancelText: cancelText,
                      helpText: helpText,
                      onCancel: () {
                        result = null;
                        Navigator.of(popupContext).pop();
                      },
                      onDone: () {
                        result = DateTimeRange(start: start, end: end);
                        Navigator.of(popupContext).pop();
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: CupertinoSlidingSegmentedControl<_RangeEndpoint>(
                        key: endpointToggleKey,
                        groupValue: activeEndpoint,
                        children: const {
                          _RangeEndpoint.start: Text('Start'),
                          _RangeEndpoint.end: Text('End'),
                        },
                        onValueChanged: (value) => setModalState(() => activeEndpoint = value!),
                      ),
                    ),
                    SizedBox(
                      height: 216,
                      child: CupertinoDatePicker(
                        key: ValueKey(activeEndpoint),
                        backgroundColor: backgroundColor,
                        mode: CupertinoDatePickerMode.date,
                        initialDateTime: activeDate,
                        minimumDate: minDate,
                        maximumDate: lastDate,
                        onDateTimeChanged: (d) {
                          setModalState(() {
                            if (activeEndpoint == _RangeEndpoint.start) {
                              start = d;
                              if (end.isBefore(start)) end = start;
                            } else {
                              end = d;
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    return result;
  }
}
