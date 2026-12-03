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

/// An international phone number form field with country code selection,
/// as-you-type formatting, and E.164 validation.
library;

export 'package:saible_consulting_core/saible_consulting_core.dart'
    show CountryLocalizations, SaibleLocalizations;

export 'application/phone_util.dart';
export 'domain/phone_number.dart';
export 'presentation/as_you_type_phone_number_formatter.dart';
export 'presentation/phone_number_form_field.dart';
