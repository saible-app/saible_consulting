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

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker;
import 'package:date_picker_form_field/date_picker_form_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  Widget buildTestApp({
    required Widget child,
    Locale locale = const Locale('en', 'GB'),
    TargetPlatform platform = TargetPlatform.android,
  }) => MaterialApp(
    locale: locale,
    theme: ThemeData(platform: platform, splashFactory: NoSplash.splashFactory),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [
      Locale('en', 'GB'),
      Locale('en', 'US'),
      Locale('de', 'DE'),
    ],
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
  );

  Future<void> pumpDateRangeField(
    WidgetTester tester, {
    Locale locale = const Locale('en', 'GB'),
    TargetPlatform platform = TargetPlatform.android,
    DateTimeRange? initialDateRange,
    DateTime? firstDate,
    DateTime? lastDate,
    String rangeSeparator = '-',
    String? pickerHelpText,
    String? semanticId,
    AdaptiveDateRangePicker? dateRangePicker,
    void Function(DateRangeInputValue)? onDateRangeChanged,
    void Function(DateTimeRange)? onPickDateRange,
  }) async {
    await tester.pumpWidget(
      buildTestApp(
        locale: locale,
        platform: platform,
        child: DateRangePickerFormField(
          initialDateRange: initialDateRange,
          firstDate: firstDate,
          lastDate: lastDate,
          rangeSeparator: rangeSeparator,
          pickerHelpText: pickerHelpText,
          semanticId: semanticId,
          dateRangePicker: dateRangePicker,
          onDateRangeChanged: onDateRangeChanged,
          onPickDateRange: onPickDateRange,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enterDateRangeText(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(DateRangePickerFormField.textInputKey), text);
    await tester.pump();
  }

  Future<void> openDateRangePicker(WidgetTester tester) async {
    await tester.tap(find.byKey(DateRangePickerFormField.launchDateRangePickerKey));
    await tester.pumpAndSettle();
  }

  Future<void> tapCupertinoCancel(WidgetTester tester) async {
    await tester.tap(find.byKey(AdaptiveCupertinoDateRangePicker.cancelButtonKey));
    await tester.pumpAndSettle();
  }

  Future<void> tapCupertinoDone(WidgetTester tester) async {
    await tester.tap(find.byKey(AdaptiveCupertinoDateRangePicker.doneButtonKey));
    await tester.pumpAndSettle();
  }

  Future<void> closeMaterialRangePicker(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
  }

  void verifyFormattedRangeText(String expected) => expect(find.text(expected), findsOneWidget);

  void verifyRangeHintText(WidgetTester tester, String expected) {
    final textField = tester.widget<TextField>(find.descendant(
      of: find.byKey(DateRangePickerFormField.textInputKey),
      matching: find.byType(TextField),
    ));
    expect(textField.decoration?.hintText, expected);
  }

  void verifySemanticIdentifier(WidgetTester tester, String expected) {
    final semantics = tester.getSemantics(find.byType(DateRangePickerFormField));
    expect(semantics.identifier, expected);
  }

  Future<void> dragCupertinoPicker(WidgetTester tester) async {
    await tester.drag(find.byType(CupertinoDatePicker), const Offset(0, -40));
    await tester.pumpAndSettle();
  }

  Future<void> tapCupertinoEndpoint(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  void verifyLatestDateRange(
    DateRangeInputValue? value, {
    String? expectedRawText,
    DateTimeRange? expectedRange,
  }) {
    if (expectedRawText != null) expect(value?.rawText, expectedRawText);
    expect(value?.parsedDateRange, expectedRange);
  }

  void verifyDialogVisible(Type dialogType) => expect(find.byType(dialogType), findsOneWidget);

  void verifyPickedRange(DateTimeRange? actual, DateTimeRange? expected) => expect(actual, expected);

  group('DateRangePickerFormField', () {
    testWidgets('typing 0102202601032026 in en-GB formats as 01/02/2026 - 01/03/2026 and emits DateTimeRange', (tester) async {
      DateRangeInputValue? latestValue;
      await tester.pumpWidget(
        buildTestApp(
          child: DateRangePickerFormField(
            onDateRangeChanged: (v) => latestValue = v,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final field = find.byKey(DateRangePickerFormField.textInputKey);
      await tester.enterText(field, '0102202601032026');
      await tester.pump();

      expect(find.text('01/02/2026 - 01/03/2026'), findsOneWidget);
      expect(latestValue?.rawText, '01/02/2026 - 01/03/2026');
      expect(
        latestValue?.parsedDateRange,
        DateTimeRange(start: DateTime(2026, 2), end: DateTime(2026, 3)),
      );
    });

    testWidgets('customisable separator formats hint, typed input, and initialDateRange', (tester) async {
      DateRangeInputValue? latestValue;
      await tester.pumpWidget(
        buildTestApp(
          child: DateRangePickerFormField(
            rangeSeparator: '~',
            onDateRangeChanged: (v) => latestValue = v,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final textField = tester.widget<TextField>(find.descendant(
        of: find.byKey(DateRangePickerFormField.textInputKey),
        matching: find.byType(TextField),
      ));
      expect(textField.decoration?.hintText, 'DD/MM/YYYY ~ DD/MM/YYYY');

      await tester.enterText(find.byKey(DateRangePickerFormField.textInputKey), '0102202601032026');
      await tester.pump();

      expect(find.text('01/02/2026 ~ 01/03/2026'), findsOneWidget);
      expect(latestValue?.rawText, '01/02/2026 ~ 01/03/2026');
      expect(
        latestValue?.parsedDateRange,
        DateTimeRange(start: DateTime(2026, 2), end: DateTime(2026, 3)),
      );
    });

    testWidgets('emits null parsedDateRange when end date is before start date', (tester) async {
      DateRangeInputValue? latestValue;
      await tester.pumpWidget(
        buildTestApp(
          child: DateRangePickerFormField(
            onDateRangeChanged: (v) => latestValue = v,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(DateRangePickerFormField.textInputKey), '0103202601022026');
      await tester.pump();

      expect(find.text('01/03/2026 - 01/02/2026'), findsOneWidget);
      expect(latestValue?.parsedDateRange, isNull);
    });

    testWidgets('integrates with Form validator and onSaved', (tester) async {
      final formKey = GlobalKey<FormState>();
      DateTimeRange? savedRange;

      await tester.pumpWidget(
        buildTestApp(
          child: Form(
            key: formKey,
            child: DateRangePickerFormField(
              validator: (range) => range == null ? 'Required' : null,
              onSaved: (range) => savedRange = range,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);

      await tester.enterText(find.byKey(DateRangePickerFormField.textInputKey), '0102202601032026');
      await tester.pump();

      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      expect(savedRange, DateTimeRange(start: DateTime(2026, 2), end: DateTime(2026, 3)));
    });

    testWidgets('wraps in SemanticField when semanticId is provided', (tester) async {
      await pumpDateRangeField(tester, semanticId: 'travel_dates');
      verifySemanticIdentifier(tester, 'travel_dates');
    });

    test('throws AssertionError when firstDate is after lastDate', () {
      expect(
        () => DateRangePickerFormField(
          firstDate: DateTime(2026, 5),
          lastDate: DateTime(2026, 4),
        ),
        throwsAssertionError,
      );
    });

    test('DateRangeInputFormatter handles backspacing over separators', () {
      final formatter = DateRangeInputFormatter();
      const oldVal = TextEditingValue(text: '01/02/2026 - 0');
      final afterDigit = formatter.formatEditUpdate(oldVal, const TextEditingValue(text: '01/02/2026 - '));
      expect(afterDigit.text, '01/02/2026');

      final afterPartialRangeSep = formatter.formatEditUpdate(
        const TextEditingValue(text: '01/02/2026 - '),
        const TextEditingValue(text: '01/02/2026 -'),
      );
      expect(afterPartialRangeSep.text, '01/02/2026');

      final afterTrailingSpace = formatter.formatEditUpdate(
        const TextEditingValue(text: '01/02/2026 -'),
        const TextEditingValue(text: '01/02/2026 '),
      );
      expect(afterTrailingSpace.text, '01/02/2026');

      final afterDateSep = formatter.formatEditUpdate(
        const TextEditingValue(text: '01/0'),
        const TextEditingValue(text: '01/'),
      );
      expect(afterDateSep.text, '01');
    });

    testWidgets('emits null parsedDateRange for invalid calendar date', (tester) async {
      DateRangeInputValue? latestValue;
      await pumpDateRangeField(tester, onDateRangeChanged: (v) => latestValue = v);
      await enterDateRangeText(tester, '3102202601032026');
      expect(latestValue?.parsedDateRange, isNull);
    });

    testWidgets('formats initialDateRange and re-formats on locale change', (tester) async {
      final range = DateTimeRange(start: DateTime(2026, 2), end: DateTime(2026, 3));
      await pumpDateRangeField(tester, initialDateRange: range);
      verifyFormattedRangeText('01/02/2026 - 01/03/2026');
      await pumpDateRangeField(tester, locale: const Locale('de', 'DE'), initialDateRange: range);
      verifyFormattedRangeText('1.2.2026 - 1.3.2026');
    });

    testWidgets('delegates to injected dateRangePicker and handles null/non-null results', (tester) async {
      final fakePicker = _FakeAdaptiveDateRangePicker();
      DateTimeRange? picked;
      await tester.pumpWidget(
        buildTestApp(
          child: DateRangePickerFormField(
            initialDateRange: DateTimeRange(start: DateTime(2020), end: DateTime(2020, 1, 5)),
            firstDate: DateTime(2022),
            lastDate: DateTime(2027),
            dateRangePicker: fakePicker,
            onPickDateRange: (r) => picked = r,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(DateRangePickerFormField.launchDateRangePickerKey));
      await tester.pumpAndSettle();
      expect(fakePicker.lastInitialDateRange, DateTimeRange(start: DateTime(2022), end: DateTime(2022)));
      expect(picked, isNull);

      fakePicker.result = DateTimeRange(start: DateTime(2026, 4), end: DateTime(2026, 4, 10));
      await tester.tap(find.byKey(DateRangePickerFormField.launchDateRangePickerKey));
      await tester.pumpAndSettle();
      expect(picked, DateTimeRange(start: DateTime(2026, 4), end: DateTime(2026, 4, 10)));
      expect(find.text('01/04/2026 - 10/04/2026'), findsOneWidget);
    });

    testWidgets('Cupertino picker opens, toggles Start/End, and handles Cancel/Done', (tester) async {
      DateTimeRange? picked;
      await tester.pumpWidget(
        buildTestApp(
          platform: TargetPlatform.iOS,
          child: DateRangePickerFormField(
            pickerHelpText: 'Select dates',
            initialDateRange: DateTimeRange(start: DateTime(2026, 2), end: DateTime(2026, 2, 5)),
            firstDate: DateTime(2025),
            lastDate: DateTime(2027),
            onPickDateRange: (r) => picked = r,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(DateRangePickerFormField.launchDateRangePickerKey));
      await tester.pumpAndSettle();
      expect(find.text('Select dates'), findsOneWidget);
      expect(find.byType(CupertinoDatePicker), findsOneWidget);

      await tester.drag(find.byType(CupertinoDatePicker), const Offset(0, -40));
      await tester.pumpAndSettle();

      await tester.tap(find.text('End'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CupertinoDatePicker), const Offset(0, -40));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AdaptiveCupertinoDateRangePicker.cancelButtonKey));
      await tester.pumpAndSettle();
      expect(picked, isNull);

      await tester.tap(find.byKey(DateRangePickerFormField.launchDateRangePickerKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AdaptiveCupertinoDateRangePicker.doneButtonKey));
      await tester.pumpAndSettle();
      expect(picked, DateTimeRange(start: DateTime(2026, 2), end: DateTime(2026, 2, 5)));
    });

    testWidgets('Material picker opens DateRangePickerDialog on Android and dismisses on close', (tester) async {
      DateTimeRange? picked;
      await tester.pumpWidget(
        buildTestApp(
          child: DateRangePickerFormField(
            pickerHelpText: 'Select range',
            initialDateRange: DateTimeRange(start: DateTime(2026, 2), end: DateTime(2026, 2, 5)),
            firstDate: DateTime(2025),
            lastDate: DateTime(2027),
            onPickDateRange: (r) => picked = r,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(DateRangePickerFormField.launchDateRangePickerKey));
      await tester.pumpAndSettle();
      expect(find.byType(DateRangePickerDialog), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(picked, isNull);
    });
  });
}

class _FakeAdaptiveDateRangePicker() extends AdaptiveDateRangePicker {
  DateTimeRange? result;
  DateTimeRange? lastInitialDateRange;

  @override
  Future<DateTimeRange?> show({
    required BuildContext context,
    String? helpText,
    DateTimeRange? initialDateRange,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    lastInitialDateRange = initialDateRange;
    return result;
  }
}
