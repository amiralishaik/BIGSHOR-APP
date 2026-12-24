import 'package:flutter/widgets.dart';

import 'l10n/bs_words.dart';

export 'l10n/bs_words.dart';

/// The words on screen, in the language the app is showing. English until the app sets another, so code that has no
/// BuildContext (errors, dates, prices, tests) can use it too. The app sets it whenever the language changes.
BsWords words = lookupBsWords(const Locale('en'));
