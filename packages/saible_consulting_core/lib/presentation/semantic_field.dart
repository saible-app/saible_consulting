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

/// Accessibility wrapper for form fields with semantic validation state and
/// an optional identifier.
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Wraps [child] in a [Semantics] container that exposes an optional
/// [identifier] and validation state derived from [message].
class const SemanticField({
  super.key,
  this.message,
  required this.child,
  this.identifier,
}) extends StatelessWidget {
  /// Creates a [SemanticField].
  this;
  /// Optional validation error message; when non-null, marks the semantic
  /// node as [SemanticsValidationResult.invalid] and exposes it as the
  /// semantic hint.
  final String? message;

  /// The form field widget wrapped by this semantic container.
  final Widget child;

  /// Optional semantic identifier exposed to accessibility tools and UI tests.
  final String? identifier;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return Semantics(
      container: true,
      identifier: identifier,
      validationResult: message == null
        ? SemanticsValidationResult.none
        : SemanticsValidationResult.invalid,
      hint: message,
      child: child,
    );
  }
}
