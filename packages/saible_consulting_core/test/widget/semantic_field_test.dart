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

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saible_consulting_core/saible_consulting_core.dart';

Future<void> pumpSemanticField(
  WidgetTester tester, {
  required String identifier,
  String? message,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SemanticField(
          identifier: identifier,
          message: message,
          child: const Text('Email'),
        ),
      ),
    ),
  );
}

void verifySemanticFieldState(
  WidgetTester tester, {
  required String identifier,
  required SemanticsValidationResult validationResult,
  String? hint,
}) {
  final semantics = tester.getSemantics(find.byType(SemanticField));
  expect(semantics.identifier, identifier);
  expect(semantics.validationResult, validationResult);
  if (hint != null) {
    expect(semantics.hint, hint);
  }
}

void main() {
  testWidgets('SemanticField exposes identifier and none validation when message is null', (tester) async {
    await pumpSemanticField(tester, identifier: 'email_field');
    verifySemanticFieldState(
      tester,
      identifier: 'email_field',
      validationResult: SemanticsValidationResult.none,
    );
  });

  testWidgets('SemanticField exposes invalid validation and hint when message is non-null', (tester) async {
    await pumpSemanticField(tester, identifier: 'email_field', message: 'Invalid email');
    verifySemanticFieldState(
      tester,
      identifier: 'email_field',
      validationResult: SemanticsValidationResult.invalid,
      hint: 'Invalid email',
    );
  });
}
