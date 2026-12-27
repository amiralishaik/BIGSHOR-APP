import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bigshor_core/prefs.dart';

/// Everything below stays on this phone and is wiped on sign-out by [clearPersonalData].

/// Packing list items ticked, as "list:item".
final ListPrefProvider packedProvider = NotifierProvider(() => ListPref('packing_ticked', max: 1000));

/// Items people added to a packing list, one per line, by list.
final TextMapPrefProvider ownPackingProvider = NotifierProvider(() => TextMapPref('packing_own'));

/// Conversation questions kept for later.
final ListPrefProvider keptCardsProvider = NotifierProvider(() => ListPref('cards_kept', max: 100));

/// The emergency card, by field.
final TextMapPrefProvider emergencyCardProvider = NotifierProvider(() => TextMapPref('emergency_card'));

/// The evening budget as typed, by row.
final TextMapPrefProvider eveningBudgetProvider = NotifierProvider(() => TextMapPref('evening_budget'));

/// Who paid what, one line per payment, under "people" and "costs".
final TextMapPrefProvider splitProvider = NotifierProvider(() => TextMapPref('split_costs'));

/// The organizer's planned costs and income, by row.
final TextMapPrefProvider eventBudgetProvider = NotifierProvider(() => TextMapPref('event_budget'));

/// Safety and access checks ticked for an event, as "event:check".
final ListPrefProvider hostChecksProvider = NotifierProvider(() => ListPref('host_checks', max: 1000));
