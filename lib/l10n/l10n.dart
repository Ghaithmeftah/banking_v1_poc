import 'package:flutter/widgets.dart';

import '../features/cards/domain/card_failure.dart';
import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension ErrorText on AppLocalizations {
  /// Maps typed failures to translated, user-safe text. Unknown errors
  /// never leak internal messages to the UI.
  String errorText(Object? error) => switch (error) {
        CardNotFound() => errorCardNotFound,
        InvalidCardState() => errorInvalidCardState,
        AuthenticationRequired() => errorVerificationFailed,
        _ => errorGeneric,
      };
}
