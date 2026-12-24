# 500 more additions, content, improvements and corrections

December 2026. These come on top of the [first 100](100-improvements.md). Every row names a file and a piece of text in it,
and `node scripts/check-improvements.mjs` fails in CI if a row's text is no longer in its file. That proves the work is in the
code (`words.…` is a message in `packages/localization/lib/l10n/app_en.arb`); whether it works is covered by the tests in this repository.

How finished each item is:

| Mark | Items | Meaning |
| --- | --- | --- |
| no mark | 448 | Done. In the app once the new version is installed; the 63 website and 45 dashboard items once those are deployed. |
| **DB** | 16 | Done in the code, but only takes effect once the new migrations or demo data are loaded into the database. |
| **Server only** | 36 | Half done. The database part is written and tested, but no screen uses it yet. |

Nothing here has been applied to the live database or deployed to bigshor.com.


## Reading, movement and settings

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 1 | A text size setting with four steps, on top of the phone's own size. | `enum TextSize` | `packages/core/lib/prefs.dart` |
| 2 | A stronger contrast setting with black and white text and clearer edges. | `_Palette contrast(bool on)` | `packages/design_system/lib/theme/app_theme.dart` |
| 3 | Stronger contrast also switches on by itself when the phone asks for it. | `highContrastTheme: AppTheme.light(highContrast: true)` | `apps/customer_mobile/lib/app.dart` |
| 4 | A setting to turn off animations in the whole app. | `words.settingsTurnOffAnimations` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 5 | Animations stay off if either the phone or the app asks for that. | `disableAnimations: still ? true : null` | `apps/customer_mobile/lib/app.dart` |
| 6 | The app never makes text smaller than the phone's setting. | `double scale(double fontSize) => base.scale(fontSize) * factor` | `apps/customer_mobile/lib/app.dart` |
| 7 | A 24-hour clock setting that changes every time shown in the app. | `words.settings24HourClock` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 8 | Data saver shows drawn artwork instead of downloading photos. | `words.settingsDataSaver` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 9 | Choose the tab the app opens on. | `enum StartTab` | `packages/core/lib/prefs.dart` |
| 10 | Vibration can be turned off. | `words.settingsVibration` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 11 | Clear recent searches and recently viewed events in one tap, after a question. | `words.settingsClearYourHistory` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 12 | Help, safety, guidelines, your information and what's new all open from Settings. | `context.push('/whats-new')` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 13 | Tap the version number to copy it for support. | `words.settingsVersionCopied` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 14 | Signing out clears private notes, drafts and searches from the phone. | `Future<void> clearPersonalData` | `packages/core/lib/prefs.dart` |
| 15 | Damaged saved notes on the phone no longer stop the app; it starts with an empty list. | `jsonDecode(ref.watch(prefsProvider)?.getString(key) ?? '{}')` | `packages/core/lib/prefs.dart` |

## Help and safety inside the app

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 16 | A help centre in the app that works without internet. | `/// The help centre. Everything here ships with the app` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 17 | Help search that needs every word and puts matches in the question first. | `/// Articles that contain every word typed, best matches first` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 18 | A plain message with a tip when help search finds nothing. | `words.helpNoAnswerFound` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 19 | The questions asked most often sit on the first help screen. | `words.helpAskedMostOften` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 20 | Every topic has its own page with the number of answers. | `class HelpTopicScreen` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 21 | Each answer lists related questions. | `words.helpRelated` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 22 | "Did this help?" on each answer, with other answers offered after a No. | `words.helpDidThisHelp` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 23 | An old link to an answer that was removed leads back to all help. | `words.helpThatAnswerHasMoved` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 24 | Community guidelines as a page in the app. | `class GuidelinesScreen` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 25 | Safety tips grouped by before, during and after an event. | `words.helpAfterwards` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 26 | Helplines open the phone's dialler with the number filled in. | `/// Opens the phone's dialler` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 27 | A tablet without a phone shows the helpline number instead of doing nothing. | `words.helpThisDeviceCantMakeCalls` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 28 | Screen readers read helpline numbers digit by digit. | `words.helpCall` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 29 | A page of the words BIGSHOR uses, explained. | `class GlossaryScreen` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 30 | A page that says in plain words what is kept about you, marked as not being the privacy policy. | `words.helpThisPageDescribesHowThe` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 31 | A What's new page by version, with this version marked. | `words.helpVersionThisOne` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 32 | Help and safety pages open without signing in. | `bool isPublicPath` | `apps/customer_mobile/lib/core/router.dart` |
| 33 | A help link on the sign-in screen. | `words.signInNeedHelpSigningIn` | `apps/customer_mobile/lib/features/auth/sign_in_screen.dart` |

## Signing in and first steps

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 34 | Common email typing mistakes such as gmial.com are spotted, with the fix one tap away. | `words.signInDidYouMean` | `apps/customer_mobile/lib/features/auth/sign_in_screen.dart` |
| 35 | Username ideas made from your name when you join. | `words.onboardingUsernameIdeas` | `apps/customer_mobile/lib/features/auth/onboarding_screen.dart` |
| 36 | Every suggested username already passes the rules. | `if (validateUsername(i) == null) i` | `packages/core/lib/format.dart` |
| 37 | The welcome form says how much there is to fill in. | `words.onboardingFourThingsAboutAMinute` | `apps/customer_mobile/lib/features/auth/onboarding_screen.dart` |
| 38 | City choices to tap when you join. | `CityChips` | `apps/customer_mobile/lib/features/auth/onboarding_screen.dart` |

## Home

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 39 | Home remembers the city you picked. | `/// The city Home shows, remembered on this phone` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 40 | Your next event sits on top of Home with a countdown. | `/// The next event someone has a ticket for, with a countdown` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 41 | One-tap lists for Today, Tomorrow, This weekend, Free and Online. | `/// One tap to the lists people look for most.` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 42 | An On now row for events that have started. | `words.homeOnNow` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 43 | A Recently viewed row. | `words.homeRecentlyViewed` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 44 | A This weekend row. | `words.homeThisWeekend` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 45 | A Free to join row. | `words.homeFreeToJoin` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 46 | A From your sofa row for online events. | `words.homeFromYourSofa` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 47 | A Just added row. | `words.homeJustAdded` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 48 | See all on each row opens Explore with the matching filter on. | `context.go('/explore?show=free')` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 49 | Rows stay hidden when there are too few events to fill them. | `// With only a handful of events, these would repeat` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 50 | Tips for getting around in the city you picked. | `words.homeGoingOutIn` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 51 | A different safety tip each day. | `/// A different safety tip each day.` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 52 | A button with the number of all events at the end of Home. | `words.homeSeeAllEvents` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 53 | Fourteen categories instead of eight, each with its own shape and colour. | `slug: 'books-and-talks'` | `apps/customer_mobile/lib/features/events/categories.dart` |

## Finding events

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 54 | All filters in one sheet. | `/// All filters in one place.` | `apps/customer_mobile/lib/features/events/filter_sheet.dart` |
| 55 | Filter by tomorrow. | `words.eventFilterTomorrow` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 56 | Filter by this month. | `words.eventFilterThisMonth` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 57 | Pick your own dates. | `words.eventFilterChooseDates` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 58 | Filter by morning, afternoon or evening. | `/// When in the day an event starts` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 59 | Late events after midnight count as evening. | `// to 5 am the next day` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 60 | A highest-price slider. | `/// Price steps on the slider` | `apps/customer_mobile/lib/features/events/filter_sheet.dart` |
| 61 | Filter by in person. | `words.filterInPerson` | `apps/customer_mobile/lib/features/events/filter_sheet.dart` |
| 62 | Filter by events that still have tickets. | `words.filterOnlyEventsWithTicketsLeft` | `apps/customer_mobile/lib/features/events/filter_sheet.dart` |
| 63 | Sort by highest price. | `words.eventFilterHighestPrice` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 64 | Sort by newly added. | `words.eventFilterNewlyAdded` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 65 | Sort by name. | `words.eventFilterAToZ` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 66 | The filter button says how many filters are on. | `words.exploreFilters2` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 67 | Every filter that is on shows as a chip you can remove. | `words.exploreRemove` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 68 | Save a search and run it again with one tap. | `words.exploreSaveThisSearch` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 69 | Saved searches get a readable name by themselves. | `/// A short name for a search` | `apps/customer_mobile/lib/features/events/saved_searches.dart` |
| 70 | One damaged saved search no longer loses the others. | `// One unreadable entry shouldn't lose the others.` | `apps/customer_mobile/lib/features/events/saved_searches.dart` |
| 71 | Remove recent searches one by one. | `words.exploreRemove` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 72 | Search ideas when the box is empty. | `/// Searches that work in any city` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 73 | Matching titles appear while you type. | `// Titles that match while typing` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 74 | Results grouped under Today, Tomorrow, This week and Later. | `/// Splits events into Today, Tomorrow, This week and Later` | `apps/customer_mobile/lib/features/events/event_filter.dart` |
| 75 | Day headings disappear when the list isn't in date order. | `// Day headings only make sense when the list is in date order.` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 76 | A compact list for scanning many events quickly. | `words.exploreShowACompactList` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 77 | A short guide to a kind of event on its category list. | `/// What to expect at this kind of event. Folded until tapped` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 78 | No results explains how many filters are on and offers to show everything. | `words.exploreYouHaveFiltersOnRemove` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 79 | Links can open Explore with a filter on. | `/// The filter behind a link such as` | `apps/customer_mobile/lib/features/events/explore_screen.dart` |
| 80 | Cards say Happening now while an event is on. | `words.eventCardHappeningNow` | `apps/customer_mobile/lib/features/events/event_card.dart` |
| 81 | Cards say how many tickets are left when ten or fewer remain. | `if (e.ticketsLeft <= 10) return` | `apps/customer_mobile/lib/features/events/event_card.dart` |
| 82 | City guides find a city by its old name too, such as Bangalore. | `/// The guide for a city. The old names people still use find it too.` | `apps/customer_mobile/lib/features/events/categories.dart` |

## The event page

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 83 | Labels under the title say how soon an event starts. | `words.eventExtrasStarts` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 84 | A label marks events picked by BIGSHOR. | `words.eventExtrasPickedByBigshor` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 85 | Open the cover photo full screen and zoom in. | `/// Opens the cover photo full screen` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 86 | A photo that can't load says so. | `words.eventExtrasThisPhotoCouldntBeLoaded` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 87 | How long the event lasts. | `words.eventAboutTabLasts` | `apps/customer_mobile/lib/features/events/event_about_tab.dart` |
| 88 | A note when your phone is in another time zone. | `words.eventAboutTabTimesAreShownInYour` | `apps/customer_mobile/lib/features/events/event_about_tab.dart` |
| 89 | Copy the address. | `words.eventAboutTabAddressCopied` | `apps/customer_mobile/lib/features/events/event_about_tab.dart` |
| 90 | Add to any calendar, not only Google's. | `words.linksForAppleCalendarOutlookAnd` | `packages/core/lib/links.dart` |
| 91 | Calendar entries remind you a day and two hours before. | `const ['P1D', 'PT2H']` | `packages/core/lib/links.dart` |
| 92 | Long lines in calendar files are split the way the standard asks, so strict calendars open them. | `String _foldLine(String line)` | `packages/core/lib/links.dart` |
| 93 | The date until which you can still cancel, and what you get back. | `words.eventAboutTabCancelByToGetBack` | `apps/customer_mobile/lib/features/events/event_about_tab.dart` |
| 94 | Long descriptions fold, with a More button. | `/// Shows about this many lines and a More button` | `packages/design_system/lib/widgets/linked_text.dart` |
| 95 | Web addresses in descriptions, posts and chats can be tapped. | `/// Text whose web addresses can be tapped.` | `packages/design_system/lib/widgets/linked_text.dart` |
| 96 | A full stop after a web address is no longer part of the link. | `A full stop or bracket after an address isn't part of it.` | `packages/design_system/lib/widgets/linked_text.dart` |
| 97 | Plain http links open as https. | `/// Plain http is upgraded, because only https is ever opened.` | `packages/design_system/lib/widgets/linked_text.dart` |
| 98 | Star agenda items to build your own plan. | `words.eventAboutTabAddToMyPlan` | `apps/customer_mobile/lib/features/events/event_about_tab.dart` |
| 99 | Switch the agenda between everything and your plan. | `words.eventExtrasMyPlan` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 100 | Agendas over several days get a heading for each day. | `// Events over several days get a heading for each day.` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 101 | Bars show how many people gave each star rating. | `/// How many reviews gave each number of stars` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 102 | Sort reviews by newest or lowest first. | `words.eventAboutTabLowestFirst` | `apps/customer_mobile/lib/features/events/event_about_tab.dart` |
| 103 | A card about the host. | `words.eventExtrasHostedBy` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 104 | The host card counts their other upcoming events. | `words.eventExtrasMoreEventsComingUp` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 105 | A You may also like row based on host, category and city. | `words.eventAboutTabYouMayAlsoLike` | `apps/customer_mobile/lib/features/events/event_about_tab.dart` |
| 106 | Before you go: what to expect and what to bring for this kind of event. | `words.eventExtrasBeforeYouGo` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 107 | A tip for people who are there for the first time. | `words.eventExtrasFirstTime` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 108 | Safety tips one tap from the event page. | `words.eventExtrasSafetyTips` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 109 | A private note on any event, kept on your phone. | `words.eventExtrasYourNote` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 110 | A More menu with copy link, calendar, note and report. | `words.eventCopyLink` | `apps/customer_mobile/lib/features/events/event_screen.dart` |
| 111 | The bottom bar shows the price range when ticket types differ. | `/// "₹499", or "₹499 to ₹1,499" when ticket types differ.` | `apps/customer_mobile/lib/features/events/event_screen.dart` |
| 112 | The bottom bar says when booking closes, if that is within a week. | `words.eventBookingCloses` | `apps/customer_mobile/lib/features/events/event_screen.dart` |
| 113 | Free events say there is no booking fee. | `words.eventNoBookingFee` | `apps/customer_mobile/lib/features/events/event_screen.dart` |
| 114 | Search the people going by name or what they do. | `words.eventCommunityTabsNameOrWhatTheyDo` | `apps/customer_mobile/lib/features/events/event_community_tabs.dart` |
| 115 | Suggested first lines for the event's feed and chat, which change before, during and after. | `/// Which set of openers fits: before, during or after the event.` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 116 | Suggestions fill the box, so you can change them before sending. | `/// Openers to tap when you don't know what to write.` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 117 | Good to know: language, doors, dress, food, parking, getting there and access. **DB** | `words.eventExtrasGoodToKnow` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 118 | Common questions answered by the organizer. **DB** | `words.eventExtrasCommonQuestions` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 119 | Ask the organizer a question before booking. **DB** | `words.eventExtrasAskTheOrganizer` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 120 | The question form says that others can see your first name. **DB** | `words.eventExtrasEveryoneLookingAtThisEvent` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 121 | Vote for a question you also have. **DB** | `repo.toggleQuestionVote(` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 122 | Follow an organizer from the event page. **DB** | `words.eventExtrasFollowing` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 123 | These parts stay hidden while the server doesn't have them, instead of showing an error. | `Future<T> orIfMissing<T>` | `packages/core/lib/errors.dart` |

## Saved events

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 124 | Sort saved events by date, price or name. | `words.savedCheapest` | `apps/customer_mobile/lib/features/events/saved_screen.dart` |
| 125 | Events that are over move to their own part of the list. | `words.savedAlreadyHappened` | `apps/customer_mobile/lib/features/events/saved_screen.dart` |
| 126 | Share your saved list with friends. | `words.savedShareThisList` | `apps/customer_mobile/lib/features/events/saved_screen.dart` |

## Tickets

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 127 | The Upcoming tab counts your tickets. | `words.ticketsUpcoming2` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |
| 128 | Search tickets by event, venue or code. | `words.ticketsEventVenueOrTicketCode` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |
| 129 | A full-screen ticket for the door, on plain white. | `words.ticketsFullScreen` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |
| 130 | Swipe through every ticket of a booking. | `words.ticketsSwipeForTheNextTicket` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |
| 131 | A tip to turn up the brightness when a code won't scan. | `words.ticketsTurnYourScreenBrightnessUp` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |
| 132 | Add the event to a calendar from the ticket. | `words.ticketsAddToCalendar` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |
| 133 | Tell a friend where you'll be, without ever sending the code. | `Never the code or the QR` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |
| 134 | Split the cost between friends and send the message. | `/// Works out what each person owes` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |
| 135 | The shares always add up to the exact total. | `so the parts always add up to the total.` | `packages/core/lib/format.dart` |
| 136 | Splitting says clearly that friends pay you directly. | `words.ticketsBigshorDoesntCollectThisMoney` | `apps/customer_mobile/lib/features/tickets/tickets_screen.dart` |

## Orders and receipts

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 137 | Share a receipt as text. | `words.ordersShareReceipt` | `apps/customer_mobile/lib/features/tickets/orders_screen.dart` |
| 138 | Receipts list tickets, discount, booking fee, GST and refunds. | `words.ordersGstOnFee` | `apps/customer_mobile/lib/features/tickets/orders_screen.dart` |
| 139 | Receipts say they aren't tax invoices. | `words.ordersThisIsAPaymentSummary` | `apps/customer_mobile/lib/features/tickets/orders_screen.dart` |
| 140 | The total you spent, after refunds. | `/// What someone spent on these orders after refunds.` | `apps/customer_mobile/lib/features/tickets/orders_screen.dart` |
| 141 | Search orders by event or order number. | `words.ordersEventOrOrderNumber` | `apps/customer_mobile/lib/features/tickets/orders_screen.dart` |
| 142 | Show only orders with a refund. | `words.ordersWithARefund` | `apps/customer_mobile/lib/features/tickets/orders_screen.dart` |
| 143 | Open the event page from an order. | `words.ordersEventPage` | `apps/customer_mobile/lib/features/tickets/orders_screen.dart` |
| 144 | Help with refunds sits under the orders. | `words.ordersHelpWithRefunds` | `apps/customer_mobile/lib/features/tickets/orders_screen.dart` |

## People and connections

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 145 | My code: your profile as a QR code. | `/// My profile as a QR code` | `apps/customer_mobile/lib/features/connect/my_code_screen.dart` |
| 146 | Scan someone's code to open their profile. | `class ScanCodeScreen` | `apps/customer_mobile/lib/features/connect/my_code_screen.dart` |
| 147 | Only bigshor.com codes open, so a stranger's sticker can't take you anywhere else. | `/// Only links on bigshor.com count` | `apps/customer_mobile/lib/features/connect/my_code_screen.dart` |
| 148 | A torch button while scanning people's codes. | `words.myCodeTorch` | `apps/customer_mobile/lib/features/connect/my_code_screen.dart` |
| 149 | A clear message when the camera isn't allowed or is busy. | `words.myCodeTheCameraCouldntStartClose` | `apps/customer_mobile/lib/features/connect/my_code_screen.dart` |
| 150 | The code stays dark on white in dark mode, so it scans. | `// Always light: scanners struggle with inverted codes.` | `apps/customer_mobile/lib/features/connect/my_code_screen.dart` |
| 151 | Share your profile link or copy it. | `words.myCodeShareMyProfile` | `apps/customer_mobile/lib/features/connect/my_code_screen.dart` |
| 152 | Search connections by name, headline or your own note. | `words.connectNameHeadlineOrYourNote` | `apps/customer_mobile/lib/features/connect/connect_screen.dart` |
| 153 | Sort connections by newest or by name. | `words.connectAToZ` | `apps/customer_mobile/lib/features/connect/connect_screen.dart` |
| 154 | Show only chats with unread messages. | `words.connectUnread` | `apps/customer_mobile/lib/features/connect/connect_screen.dart` |
| 155 | Scan a code straight from an empty connections list. | `words.connectScanACode` | `apps/customer_mobile/lib/features/connect/connect_screen.dart` |
| 156 | Private notes about people you met, only on your phone. | `words.personAddAPrivateNote` | `apps/customer_mobile/lib/features/connect/person_screen.dart` |
| 157 | Your note shows under the person's name in the list. | `words.connectNote` | `apps/customer_mobile/lib/features/connect/connect_screen.dart` |
| 158 | First lines to tap when you send a connection request. | `words.personWeMetAtTheEvent` | `apps/customer_mobile/lib/features/connect/person_screen.dart` |
| 159 | Share a profile or copy a username. | `words.personUsernameCopied` | `apps/customer_mobile/lib/features/connect/person_screen.dart` |
| 160 | A Meeting safely link on every profile. | `words.personMeetingSafely` | `apps/customer_mobile/lib/features/connect/person_screen.dart` |

## Chat

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 161 | Unsent text is kept when you leave a chat. | `// What was typed but not sent is still there next time.` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 162 | Quick replies one tap away. | `words.chatQuickReplies` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 163 | A button back to the latest message. | `words.chatLatestMessage` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 164 | Search inside a chat. | `words.chatSearchThisChat` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 165 | Emoji on their own show larger. | `bool isOnlyEmoji` | `packages/core/lib/format.dart` |
| 166 | A warning when a message asks for codes, PINs or money. | `words.chatTakeCareNeverShareCodes` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 167 | Hold a message to see when it was sent and copy it. | `words.chatMessageCopied` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 168 | Chat search says it looks through the last 100 messages. | `words.chatLooksThroughTheLast100` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 169 | A new chat starts with suggested first lines. | `words.chatTapALineToStart` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 170 | Deleted messages say so. | `words.chatMessageDeleted` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |

## Profile

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 171 | A progress bar with the next thing to add to your profile. | `/// How complete the profile is, with the next thing to add.` | `apps/customer_mobile/lib/features/profile/profile_tools.dart` |
| 172 | See your profile as a stranger, a fellow guest or a connection sees it. | `words.profileToolsHowOthersSeeYou` | `apps/customer_mobile/lib/features/profile/profile_tools.dart` |
| 173 | The preview lists what nobody ever sees: email, phone and birthday. | `words.profileToolsNeverShownToAnyoneYour` | `apps/customer_mobile/lib/features/profile/profile_tools.dart` |
| 174 | The preview warns when you turned profiles off. | `words.profileToolsTheyCantOpenYourProfile` | `apps/customer_mobile/lib/features/profile/profile_tools.dart` |
| 175 | Headline ideas to start from. | `BsContent.headlineIdeas` | `apps/customer_mobile/lib/features/profile/edit_profile_screen.dart` |
| 176 | A prompt under About you when it is empty. | `BsContent.about` | `apps/customer_mobile/lib/features/profile/edit_profile_screen.dart` |
| 177 | Leaving with unsaved changes asks first. | `words.editProfileLeaveWithoutSaving` | `apps/customer_mobile/lib/features/profile/edit_profile_screen.dart` |

## Notifications

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 178 | Filter by people, hosting or events. | `/// The groups people filter by.` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 179 | Headings for today, yesterday, this week and earlier. | `/// The heading a notification sits under` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 180 | Hosting notifications open the organizer area. | `route: '/host'` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |

## Hosting events in the app

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 181 | A Host events area, opened from the profile. | `words.profileHostEvents` | `apps/customer_mobile/lib/features/profile/profile_screen.dart` |
| 182 | Make an organizer page in the app. | `words.hostMakeAnOrganizerPage` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 183 | The page address is made from the name and shown as you type. | `words.hostPageAddress` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 184 | See what you may do on each page: own, manage or scan. | `static String _roleLabel` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 185 | Unverified pages say that they can run free events only. | `words.hostNotVerifiedFreeEventsOnly` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 186 | Make more than one organizer page. | `words.hostMakeAnotherPage` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 187 | All your events in one list, filtered by status. | `/// An event's status as an organizer thinks of it.` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 188 | Each event in the list shows how many are booked. | `words.hostOfBooked` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 189 | Write an event in the app and save it as a draft. | `words.eventEditorSaveDraft` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 190 | Drafts say that only your team can see them. | `words.eventEditorOnlyYourTeamCanSee` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 191 | Title help: what to write, and a warning past 60 letters. | `words.eventEditorPhonesCutTitlesOffAfter` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 192 | The editor shows what guests expect from the category you pick. | `words.eventEditorPeopleWhoComeToThese` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 193 | Choose a venue from a searchable list. | `/// Finds a venue already on BIGSHOR, or adds one.` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 194 | Add a new venue with its size. | `words.eventEditorHowManyPeopleFitOptional` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 195 | Venues can say how to get in without steps. | `words.eventEditorStepsLiftsAndToiletsOptional` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 196 | Online events need a link, which guests get 30 minutes before the start. | `words.eventEditorOnlyTicketHoldersGetIt` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 197 | Moving the start time keeps the event's length. | `// Moving the start keeps the length.` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 198 | The editor refuses an end before the start. | `words.eventEditorTheEndHasToBe` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 199 | Description templates to start from. | `words.eventEditorStartTheDescriptionFromA` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 200 | Four refund choices in plain words. | `/// Refund choices in plain words` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 201 | Leaving the editor with unsaved work asks first. | `words.eventEditorLeaveWithoutSaving` | `apps/customer_mobile/lib/features/organizer/event_editor_screen.dart` |
| 202 | Copy an old event into a new draft. | `words.hostEventMakeACopy` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 203 | A list of what is missing before an event can go for review. | `words.hostEventBeforeYouCanPublish` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 204 | Send an event for review from the app. | `words.hostEventSendForReview` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 205 | Tips that make a listing better, such as a longer description. | `/// Things that aren't required but make people more likely to book.` | `apps/customer_mobile/lib/features/organizer/host_math.dart` |
| 206 | Leftover [brackets] from a template are pointed out. | `words.hostMathReplaceThePartsStillIn` | `apps/customer_mobile/lib/features/organizer/host_math.dart` |
| 207 | A bar shows how many tickets are booked. | `words.hostEventTicketsBooked` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 208 | Ticket types: name, price, number, most per order and last day of sale. | `words.hostEventNewTicketType` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 209 | Each ticket type says until when it is on sale. | `words.hostEventOnSaleUntilTheEvent` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 210 | Common ticket names to tap. | `words.hostEventEarlyBird` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 211 | The price locks once someone has booked. | `words.hostEventThePriceCantChangeOnce` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 212 | Promo codes with a percentage or rupees off. | `words.hostEventRupeesOff` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 213 | A limit on how many orders can use a promo code. | `words.hostEventHowManyOrdersCanUse` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 214 | See how often a code was used, and stop it. | `words.hostEventCodeStopped` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 215 | Tap a promo code to copy it. | `words.hostEventCodeCopied` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 216 | Add and remove speakers or artists. | `words.hostEventAddASpeakerOrArtist` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 217 | Build the agenda, with each item starting where the last one ended. | `// Starts where the last one ended.` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 218 | Cancelling an event asks for a reason and a tick, and says what happens. | `/// Cancelling an event can't be undone, so it asks` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 219 | Manage, share, scan and message guests from one page. | `words.hostEventMessageTicketHolders` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 220 | Notices show when an event is in review or cancelled. | `words.hostEventOurTeamIsLookingAt` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 221 | A payout estimator: what reaches your bank after fees. | `words.hostToolsPayoutEstimator` | `apps/customer_mobile/lib/features/organizer/host_tools_screens.dart` |
| 222 | The estimator shows what one buyer pays in total. | `words.hostToolsEachBuyerPaysWithThe` | `apps/customer_mobile/lib/features/organizer/host_tools_screens.dart` |
| 223 | How many tickets cover your costs. | `words.hostToolsTicketsAtThisPriceCover` | `apps/customer_mobile/lib/features/organizer/host_tools_screens.dart` |
| 224 | A door planner: how many phones you need to scan. | `words.hostToolsDoorPlanner` | `apps/customer_mobile/lib/features/organizer/host_tools_screens.dart` |
| 225 | The door planner says how long the queue takes. | `words.hostToolsTheQueueClearsInAbout` | `apps/customer_mobile/lib/features/organizer/host_tools_screens.dart` |
| 226 | A planning checklist that remembers what you ticked. | `/// The planning checklist, on its own or with real dates` | `apps/customer_mobile/lib/features/organizer/host_tools_screens.dart` |
| 227 | Eight short guides open inside the Host events area. | `words.hostGuidesForOrganizers` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 228 | The checklist for an event uses real dates and marks what is late. | `words.hostToolsLate2` | `apps/customer_mobile/lib/features/organizer/host_tools_screens.dart` |
| 229 | Share the checklist with your team. | `words.hostToolsShareTheList` | `apps/customer_mobile/lib/features/organizer/host_tools_screens.dart` |
| 230 | Announcement templates. | `/// Templates mark what to fill in` | `apps/customer_mobile/lib/features/profile/announce_sheet.dart` |
| 231 | An announcement can't be sent with [brackets] still in it. | `words.announceFillInThePartsIn` | `apps/customer_mobile/lib/features/profile/announce_sheet.dart` |

## Clearer errors

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 232 | A duplicate says that it already exists. | `words.errorsThatAlreadyExists` | `packages/core/lib/errors.dart` |
| 233 | An answer that is too long or not allowed says so. | `words.errorsOneOfTheAnswersIs` | `packages/core/lib/errors.dart` |
| 234 | An event in the past can't be published, and the message says why. | `'starts_in_past' =>` | `packages/core/lib/errors.dart` |
| 235 | A missing venue is named. | `'venue_required' =>` | `packages/core/lib/errors.dart` |
| 236 | A missing ticket type is named. | `'no_ticket_tiers' =>` | `packages/core/lib/errors.dart` |
| 237 | Paid tickets without verification explain the two ways forward. | `'kyc_required_for_paid_events' =>` | `packages/core/lib/errors.dart` |
| 238 | Sending the same event twice is explained. | `'not_a_draft' =>` | `packages/core/lib/errors.dart` |
| 239 | A taken page address is explained. | `'slug_taken' =>` | `packages/core/lib/errors.dart` |

## Website: finding events

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 240 | Filter by date: today, tomorrow, weekend, 7 or 30 days. | `weekend: "This weekend"` | `apps/public_web/lib/discover.ts` |
| 241 | Date filters follow Indian days, wherever the server runs. | `const IST_OFFSET` | `apps/public_web/lib/discover.ts` |
| 242 | Filter by free events. | `name="free"` | `apps/public_web/app/(home)/page.tsx` |
| 243 | Filter by online events. | `name="online"` | `apps/public_web/app/(home)/page.tsx` |
| 244 | Each filter that is on can be removed by itself. | `` aria-label={`Remove ${label}`} `` | `apps/public_web/app/(home)/page.tsx` |
| 245 | Clear all filters at once. | `Clear all` | `apps/public_web/app/(home)/page.tsx` |
| 246 | Pages of 24 events instead of one cut-off list. | `export const PAGE_SIZE = 24` | `apps/public_web/lib/queries.ts` |
| 247 | Going past the last page leads back to the first. | `That was the last page.` | `apps/public_web/app/(home)/page.tsx` |
| 248 | An empty result suggests what to do. | `No events match. Try fewer filters` | `apps/public_web/app/(home)/page.tsx` |
| 249 | Cards say Today, Tomorrow or In 5 days. | `/** "Today", "Tomorrow", "In 5 days"` | `apps/public_web/lib/discover.ts` |
| 250 | Cards say when ten or fewer tickets are left, from the real count. | `export function fewLeft` | `apps/public_web/lib/discover.ts` |
| 251 | A page for each of eight cities. | `Events in {c.name}` | `apps/public_web/app/city/[slug]/page.tsx` |
| 252 | A city with no events offers online ones instead. | `See online events` | `apps/public_web/app/city/[slug]/page.tsx` |
| 253 | A page for each of fourteen categories. | `What to expect` | `apps/public_web/app/c/[slug]/page.tsx` |
| 254 | A page of events that already happened. | `past` | `apps/public_web/app/past/page.tsx` |
| 255 | Filtered lists stay out of search engines, so the main page ranks. | `// Filtered lists are for people, not for search engines.` | `apps/public_web/app/(home)/page.tsx` |
| 256 | Search engines can offer a BIGSHOR search box. | `"SearchAction"` | `apps/public_web/app/(home)/page.tsx` |

## Website: the event page

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 257 | Share on WhatsApp. | `https://wa.me/` | `apps/public_web/components/share.tsx` |
| 258 | Copy the link. | `"Link copied."` | `apps/public_web/components/share.tsx` |
| 259 | The phone's own share sheet where there is one. | `navigator.share` | `apps/public_web/components/share.tsx` |
| 260 | Share buttons load no other company's scripts. | `without any other company's scripts` | `apps/public_web/components/share.tsx` |
| 261 | A calendar file for any calendar. | `calendar.ics` | `apps/public_web/app/e/[id]/page.tsx` |
| 262 | A Google Calendar button. | `Google Calendar</a>` | `apps/public_web/app/e/[id]/page.tsx` |
| 263 | Calendar files mark cancelled events as cancelled. | `"CANCELLED" : "CONFIRMED"` | `apps/public_web/lib/discover.ts` |
| 264 | A path back to the category at the top. | `className="crumbs"` | `apps/public_web/app/e/[id]/page.tsx` |
| 265 | Search engines get the same path as data. | `"BreadcrumbList"` | `apps/public_web/app/e/[id]/page.tsx` |
| 266 | How long the event lasts. | `({duration(event.starts_at, event.ends_at)})` | `apps/public_web/app/e/[id]/page.tsx` |
| 267 | Verified hosts are marked. | `" (verified)"` | `apps/public_web/app/e/[id]/page.tsx` |
| 268 | Agendas over several days are grouped by day. | `export function byDay` | `apps/public_web/lib/discover.ts` |
| 269 | Agenda items show when they end. | `export const timeSpan` | `apps/public_web/lib/discover.ts` |
| 270 | What speakers do and who they are. | `{s.bio && <span>{s.bio}</span>}` | `apps/public_web/app/e/[id]/page.tsx` |
| 271 | Advice for a first visit to this kind of event. | `If this is your first time` | `apps/public_web/app/e/[id]/page.tsx` |
| 272 | About the host. | `id="host">About` | `apps/public_web/app/e/[id]/page.tsx` |
| 273 | More events from the same host. | `More from {event.organizers?.name}` | `apps/public_web/app/e/[id]/page.tsx` |
| 274 | Similar events. | `You may also like` | `apps/public_web/app/e/[id]/page.tsx` |
| 275 | Links to help and safety. | `Questions about booking or refunds?` | `apps/public_web/app/e/[id]/page.tsx` |
| 276 | Events without a photo get a BIGSHOR picture when shared. | `["/opengraph-image"]` | `apps/public_web/app/e/[id]/page.tsx` |
| 277 | Search engines get the start page as a proper website entry. | `"@type": "WebSite"` | `apps/public_web/app/(home)/page.tsx` |

## Website: pages and access

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 278 | A help centre with search. | `Search help` | `apps/public_web/app/help/page.tsx` |
| 279 | One page per answer, which search engines can quote. | `"FAQPage"` | `apps/public_web/app/help/[id]/page.tsx` |
| 280 | Community guidelines. | `guidelines` | `apps/public_web/app/guidelines/page.tsx` |
| 281 | Staying safe, with helplines to call. | `helplines` | `apps/public_web/app/safety/page.tsx` |
| 282 | A page for organizers with guides and a checklist to print. | `PrintButton` | `apps/public_web/app/organizers/page.tsx` |
| 283 | A payout calculator for organizers. | `export function PayoutCalculator` | `apps/public_web/components/payout-calculator.tsx` |
| 284 | Words we use. | `glossary` | `apps/public_web/app/glossary/page.tsx` |
| 285 | Your information in plain words. | `yourData` | `apps/public_web/app/your-data/page.tsx` |
| 286 | What's new. | `whatsNew` | `apps/public_web/app/whats-new/page.tsx` |
| 287 | A page for profile codes that never says whose code it is. | `This page never says whose code it is.` | `apps/public_web/app/p/[id]/page.tsx` |
| 288 | Older addresses such as /support and /faq lead to the new pages. | `source: "/support"` | `apps/public_web/next.config.ts` |
| 289 | A menu with Events, Host, Help and News. | `<Link href="/organizers">Host</Link>` | `apps/public_web/app/layout.tsx` |
| 290 | A footer with cities, categories, help and company links. | `id="f-cities"` | `apps/public_web/app/layout.tsx` |
| 291 | A feed of upcoming events for readers and other sites. | `rss` | `apps/public_web/app/feed.xml/route.ts` |
| 292 | The website can be put on a phone's home screen. | `display: "standalone"` | `apps/public_web/app/manifest.ts` |
| 293 | Holding the website's icon offers Help and Host events. | `shortcuts: [` | `apps/public_web/app/manifest.ts` |
| 294 | All new pages are in the sitemap. | `content.help.map` | `apps/public_web/app/sitemap.ts` |
| 295 | Profile links are kept out of search engines. | `disallow: "/p/"` | `apps/public_web/app/robots.ts` |
| 296 | The page for a wrong address links to help. | `/help` | `apps/public_web/app/not-found.tsx` |
| 297 | Stronger contrast when the device asks for it. | `prefers-contrast: more` | `apps/public_web/app/globals.css` |
| 298 | Buttons keep an outline in Windows high contrast mode. | `forced-colors: active` | `apps/public_web/app/globals.css` |
| 299 | Pages print without menus and buttons. | `@media print` | `apps/public_web/app/globals.css` |
| 300 | Bigger tap areas for links and buttons. | `min-height: 44px; padding: 0 var(--bs-space-lg); border: 1px` | `apps/public_web/app/globals.css` |
| 301 | Numbers on pages no longer turn into phone links on iPhones. | `formatDetection: { telephone: false }` | `apps/public_web/app/layout.tsx` |

## Admin dashboard

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 302 | Warnings on each event waiting for review. | `/** What a reviewer should look at before publishing.` | `apps/admin_web/lib/tools.ts` |
| 303 | Phone numbers in a listing are flagged. | `Has a phone number.` | `apps/admin_web/lib/tools.ts` |
| 304 | UPI IDs are flagged. | `Has a UPI ID.` | `apps/admin_web/lib/tools.ts` |
| 305 | Unfilled template text is flagged. | `was never filled in.` | `apps/admin_web/lib/tools.ts` |
| 306 | Words common in scams and banned events are flagged. | `Uses words that are often in scams` | `apps/admin_web/lib/tools.ts` |
| 307 | Odd prices are flagged, such as a ticket under ₹10. | `Rupees and paise may be mixed up.` | `apps/admin_web/lib/tools.ts` |
| 308 | Odd dates are flagged, such as an event over a week long. | `Runs for more than a week.` | `apps/admin_web/lib/tools.ts` |
| 309 | Events that start within two days are marked to review first. | `Review this one first.` | `apps/admin_web/lib/tools.ts` |
| 310 | Missing venue, category or cover is flagged. | `"In person, but no venue."` | `apps/admin_web/lib/tools.ts` |
| 311 | Titles all in capitals are flagged. | `The title is all in capitals.` | `apps/admin_web/lib/tools.ts` |
| 312 | Each waiting event says how soon it starts. | `export function until` | `apps/admin_web/lib/tools.ts` |
| 313 | Common review notes to tap instead of typing. | `export const REVIEW_NOTES` | `apps/admin_web/lib/tools.ts` |
| 314 | Common reasons for identity checks. | `export const KYC_NOTES` | `apps/admin_web/lib/tools.ts` |
| 315 | Common reasons for account changes. | `export const ACCOUNT_REASONS` | `apps/admin_web/lib/tools.ts` |
| 316 | A count of characters left in every note. | `characters left` | `apps/admin_web/app/ui.tsx` |
| 317 | A filter for live events. | `Filter by event, organizer or city` | `apps/admin_web/app/tabs.tsx` |
| 318 | Bars show how full each live event is. | `Tickets sold for ${e.title}` | `apps/admin_web/app/tabs.tsx` |
| 319 | Filter reports by priority. | `"Any priority"` | `apps/admin_web/app/tabs.tsx` |
| 320 | Filter reports by what was reported. | `label="What was reported"` | `apps/admin_web/app/tabs.tsx` |
| 321 | Reports of the same thing show how often it was reported. | `Reported {times(r)} times` | `apps/admin_web/app/tabs.tsx` |
| 322 | Reports show how long they have waited. | `Waiting {waited(r.created_at)}` | `apps/admin_web/app/tabs.tsx` |
| 323 | Filter organizers by name or GSTIN. | `Filter by name or GSTIN` | `apps/admin_web/app/tabs.tsx` |
| 324 | Filter organizers by identity check. | `label="Identity check"` | `apps/admin_web/app/tabs.tsx` |
| 325 | A checklist to read before verifying an organizer. | `Before you verify someone` | `apps/admin_web/app/tabs.tsx` |
| 326 | Filter people by account status. | `label="Account status"` | `apps/admin_web/app/tabs.tsx` |
| 327 | Suspended and banned accounts stand out. | `<strong className="error">{words(p.status)}</strong>` | `apps/admin_web/app/tabs.tsx` |
| 328 | Filter payouts by organizer, event or status. | `Filter by organizer or event` | `apps/admin_web/app/tabs.tsx` |
| 329 | A row of totals under the payouts. | `Total of {shown.length} listed` | `apps/admin_web/app/tabs.tsx` |
| 330 | Refunds show how long they have waited. | `name="open-refunds"` | `apps/admin_web/app/tabs.tsx` |
| 331 | Filter the activity log by person, reason or kind of change. | `Filter by person, reason or ID` | `apps/admin_web/app/tabs.tsx` |
| 332 | Load older activity, up to 1,000 entries. | `Load older` | `apps/admin_web/app/tabs.tsx` |
| 333 | Download any list as a spreadsheet. | `export function Export` | `apps/admin_web/app/ui.tsx` |
| 334 | Spreadsheets can't run hidden formulas from someone's text. | `Cells that a spreadsheet would run as a formula are kept as text.` | `apps/admin_web/lib/tools.ts` |
| 335 | Copy any ID with one click. | `export function CopyId` | `apps/admin_web/app/ui.tsx` |
| 336 | Each list says when it was updated and how many rows match. | `Updated {state.at` | `apps/admin_web/app/ui.tsx` |
| 337 | Overview tiles open the list behind them, and urgent ones are outlined. | `className={urgent ? "urgent"` | `apps/admin_web/app/tabs.tsx` |
| 338 | The average ticket price in the last 30 days. | `Average ticket, last 30 days` | `apps/admin_web/app/tabs.tsx` |
| 339 | Refresh, Back and links keep the section you were in. | `/** The open section is kept in the address` | `apps/admin_web/app/page.tsx` |
| 340 | The browser tab names the section. | `document.title =` | `apps/admin_web/app/page.tsx` |
| 341 | Your role shows next to your email. | `const ROLE_NAMES` | `apps/admin_web/app/page.tsx` |
| 342 | An admin screen left open signs itself out after 30 minutes. | `const IDLE_MINUTES = 30` | `apps/admin_web/app/page.tsx` |
| 343 | A link to skip the menu with the keyboard. | `Skip to the section` | `apps/admin_web/app/page.tsx` |
| 344 | The dashboard no longer scrolls sideways on phones. | `.scroll { overflow-x: auto; position: relative; }` | `apps/admin_web/app/globals.css` |
| 345 | Stronger contrast and printing in the dashboard. | `prefers-contrast: more` | `apps/admin_web/app/globals.css` |

## Content: 65 help answers, in the app and on the website

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 346 | Getting started: What is BIGSHOR? | `"What is BIGSHOR?"` | `packages/content/dist/content.json` |
| 347 | Getting started: Who can join? | `"Who can join?"` | `packages/content/dist/content.json` |
| 348 | Getting started: What should I do first? | `"What should I do first?"` | `packages/content/dist/content.json` |
| 349 | Getting started: What are the five tabs for? | `"What are the five tabs for?"` | `packages/content/dist/content.json` |
| 350 | Getting started: Can I use dark mode or larger text? | `"Can I use dark mode or larger text?"` | `packages/content/dist/content.json` |
| 351 | Getting started: How do I use less mobile data? | `"How do I use less mobile data?"` | `packages/content/dist/content.json` |
| 352 | Finding events: How do I search for an event? | `"How do I search for an event?"` | `packages/content/dist/content.json` |
| 353 | Finding events: How do I narrow the results? | `"How do I narrow the results?"` | `packages/content/dist/content.json` |
| 354 | Finding events: Can I keep a search for later? | `"Can I keep a search for later?"` | `packages/content/dist/content.json` |
| 355 | Finding events: How do I look at another city? | `"How do I look at another city?"` | `packages/content/dist/content.json` |
| 356 | Finding events: How do I save an event? | `"How do I save an event?"` | `packages/content/dist/content.json` |
| 357 | Finding events: Where are the events I just looked at? | `"Where are the events I just looked at?"` | `packages/content/dist/content.json` |
| 358 | Finding events: Why can't I find an event I was told about? | `"Why can't I find an event I was told about?"` | `packages/content/dist/content.json` |
| 359 | Booking and paying: How do I book? | `"How do I book?"` | `packages/content/dist/content.json` |
| 360 | Booking and paying: How can I pay? | `"How can I pay?"` | `packages/content/dist/content.json` |
| 361 | Booking and paying: What is the booking fee? | `"What is the booking fee?"` | `packages/content/dist/content.json` |
| 362 | Booking and paying: Why is there a countdown at checkout? | `"Why is there a countdown at checkout?"` | `packages/content/dist/content.json` |
| 363 | Booking and paying: How do I use a promo code? | `"How do I use a promo code?"` | `packages/content/dist/content.json` |
| 364 | Booking and paying: Money left my account but I have no ticket | `"Money left my account but I have no ticket"` | `packages/content/dist/content.json` |
| 365 | Booking and paying: My payment failed | `"My payment failed"` | `packages/content/dist/content.json` |
| 366 | Booking and paying: How many tickets can I buy? | `"How many tickets can I buy?"` | `packages/content/dist/content.json` |
| 367 | Booking and paying: Can I book for friends? | `"Can I book for friends?"` | `packages/content/dist/content.json` |
| 368 | Booking and paying: The event is sold out. What now? | `"The event is sold out. What now?"` | `packages/content/dist/content.json` |
| 369 | Booking and paying: Where are my receipts? | `"Where are my receipts?"` | `packages/content/dist/content.json` |
| 370 | Tickets and entry: How do I get in? | `"How do I get in?"` | `packages/content/dist/content.json` |
| 371 | Tickets and entry: Do tickets work without internet? | `"Do tickets work without internet?"` | `packages/content/dist/content.json` |
| 372 | Tickets and entry: The scanner can't read my code | `"The scanner can't read my code"` | `packages/content/dist/content.json` |
| 373 | Tickets and entry: Can I send someone a screenshot? | `"Can I send someone a screenshot?"` | `packages/content/dist/content.json` |
| 374 | Tickets and entry: When should I arrive? | `"When should I arrive?"` | `packages/content/dist/content.json` |
| 375 | Tickets and entry: How do I join an online event? | `"How do I join an online event?"` | `packages/content/dist/content.json` |
| 376 | Tickets and entry: Can I put an event in my calendar? | `"Can I put an event in my calendar?"` | `packages/content/dist/content.json` |
| 377 | Tickets and entry: The time or place changed | `"The time or place changed"` | `packages/content/dist/content.json` |
| 378 | Cancelling and refunds: How do I cancel a booking? | `"How do I cancel a booking?"` | `packages/content/dist/content.json` |
| 379 | Cancelling and refunds: How much do I get back? | `"How much do I get back?"` | `packages/content/dist/content.json` |
| 380 | Cancelling and refunds: How long does a refund take? | `"How long does a refund take?"` | `packages/content/dist/content.json` |
| 381 | Cancelling and refunds: The organizer cancelled the event | `"The organizer cancelled the event"` | `packages/content/dist/content.json` |
| 382 | Cancelling and refunds: Why can't I cancel? | `"Why can't I cancel?"` | `packages/content/dist/content.json` |
| 383 | Meeting people: Who can I see at an event? | `"Who can I see at an event?"` | `packages/content/dist/content.json` |
| 384 | Meeting people: How do I connect with someone? | `"How do I connect with someone?"` | `packages/content/dist/content.json` |
| 385 | Meeting people: Is there a quick way to swap contacts? | `"Is there a quick way to swap contacts?"` | `packages/content/dist/content.json` |
| 386 | Meeting people: Why can't I send more requests? | `"Why can't I send more requests?"` | `packages/content/dist/content.json` |
| 387 | Meeting people: Who can read the event chat? | `"Who can read the event chat?"` | `packages/content/dist/content.json` |
| 388 | Meeting people: Can I delete a message? | `"Can I delete a message?"` | `packages/content/dist/content.json` |
| 389 | Meeting people: Can I search inside a chat? | `"Can I search inside a chat?"` | `packages/content/dist/content.json` |
| 390 | Meeting people: Who can write a review? | `"Who can write a review?"` | `packages/content/dist/content.json` |
| 391 | Privacy and safety: Who can see my profile? | `"Who can see my profile?"` | `packages/content/dist/content.json` |
| 392 | Privacy and safety: Can I stop people finding me? | `"Can I stop people finding me?"` | `packages/content/dist/content.json` |
| 393 | Privacy and safety: How do I block someone? | `"How do I block someone?"` | `packages/content/dist/content.json` |
| 394 | Privacy and safety: How do I report a person, message or event? | `"How do I report a person, message or event?"` | `packages/content/dist/content.json` |
| 395 | Privacy and safety: How do I spot a scam? | `"How do I spot a scam?"` | `packages/content/dist/content.json` |
| 396 | Privacy and safety: What should I do in an emergency? | `"What should I do in an emergency?"` | `packages/content/dist/content.json` |
| 397 | Your account: I can't sign in | `"I can't sign in"` | `packages/content/dist/content.json` |
| 398 | Your account: How do I change my password? | `"How do I change my password?"` | `packages/content/dist/content.json` |
| 399 | Your account: Can I change my username? | `"Can I change my username?"` | `packages/content/dist/content.json` |
| 400 | Your account: I lost my phone | `"I lost my phone"` | `packages/content/dist/content.json` |
| 401 | Your account: How do I delete my account? | `"How do I delete my account?"` | `packages/content/dist/content.json` |
| 402 | Your account: What does BIGSHOR keep on my phone? | `"What does BIGSHOR keep on my phone?"` | `packages/content/dist/content.json` |
| 403 | Hosting events: How do I host an event? | `"How do I host an event?"` | `packages/content/dist/content.json` |
| 404 | Hosting events: Why does my event need a review? | `"Why does my event need a review?"` | `packages/content/dist/content.json` |
| 405 | Hosting events: What do I need to sell paid tickets? | `"What do I need to sell paid tickets?"` | `packages/content/dist/content.json` |
| 406 | Hosting events: When do organizers get paid? | `"When do organizers get paid?"` | `packages/content/dist/content.json` |
| 407 | Hosting events: How do I check people in? | `"How do I check people in?"` | `packages/content/dist/content.json` |
| 408 | Hosting events: How do I tell everyone about a change? | `"How do I tell everyone about a change?"` | `packages/content/dist/content.json` |
| 409 | Hosting events: Can I change an event after it's published? | `"Can I change an event after it's published?"` | `packages/content/dist/content.json` |
| 410 | Hosting events: What happens if I cancel my event? | `"What happens if I cancel my event?"` | `packages/content/dist/content.json` |

## Content: guides

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 411 | First-visit guide to concerts: what to expect, bring and know. | `"concerts"` | `packages/content/dist/content.json` |
| 412 | First-visit guide to comedy: what to expect, bring and know. | `"comedy"` | `packages/content/dist/content.json` |
| 413 | First-visit guide to business: what to expect, bring and know. | `"business"` | `packages/content/dist/content.json` |
| 414 | First-visit guide to workshops: what to expect, bring and know. | `"workshops"` | `packages/content/dist/content.json` |
| 415 | First-visit guide to meetups: what to expect, bring and know. | `"meetups"` | `packages/content/dist/content.json` |
| 416 | First-visit guide to sports: what to expect, bring and know. | `"sports"` | `packages/content/dist/content.json` |
| 417 | First-visit guide to outdoors: what to expect, bring and know. | `"outdoors"` | `packages/content/dist/content.json` |
| 418 | First-visit guide to exhibitions: what to expect, bring and know. | `"exhibitions"` | `packages/content/dist/content.json` |
| 419 | First-visit guide to technology: what to expect, bring and know. | `"technology"` | `packages/content/dist/content.json` |
| 420 | First-visit guide to food and drink: what to expect, bring and know. | `"food-and-drink"` | `packages/content/dist/content.json` |
| 421 | First-visit guide to theatre and dance: what to expect, bring and know. | `"theatre-and-dance"` | `packages/content/dist/content.json` |
| 422 | First-visit guide to health and wellness: what to expect, bring and know. | `"health-and-wellness"` | `packages/content/dist/content.json` |
| 423 | First-visit guide to festivals: what to expect, bring and know. | `"festivals"` | `packages/content/dist/content.json` |
| 424 | First-visit guide to books and talks: what to expect, bring and know. | `"books-and-talks"` | `packages/content/dist/content.json` |
| 425 | Going out in Bengaluru: getting around and the weather. | `"Traffic is slowest between 8 and 11 am and 5 and 9 pm. Namma Metro is often faster than a cab."` | `packages/content/dist/content.json` |
| 426 | Going out in Mumbai: getting around and the weather. | `"Local trains are the quickest way across the city but very full at rush hour. The metro is calmer."` | `packages/content/dist/content.json` |
| 427 | Going out in Delhi: getting around and the weather. | `"The Delhi Metro reaches most venues, and the first coach is for women."` | `packages/content/dist/content.json` |
| 428 | Going out in Hyderabad: getting around and the weather. | `"The metro links the old city side, Ameerpet and Hitec City. Leave extra time for cabs near Gachibowli in the evening."` | `packages/content/dist/content.json` |
| 429 | Going out in Chennai: getting around and the weather. | `"The metro runs to the airport and Central station. MTC buses fill the gaps."` | `packages/content/dist/content.json` |
| 430 | Going out in Pune: getting around and the weather. | `"Autos and cabs are easiest. The metro covers a growing part of the city."` | `packages/content/dist/content.json` |
| 431 | Going out in Kolkata: getting around and the weather. | `"The metro runs north to south and under the Hooghly to Howrah. Trams and yellow taxis are a treat, not a shortcut."` | `packages/content/dist/content.json` |
| 432 | Going out in Jaipur: getting around and the weather. | `"Autos are easy to find in the old city. Agree the fare or use an app."` | `packages/content/dist/content.json` |
| 433 | Organizer guide: Write a title people can find. | `"Write a title people can find"` | `packages/content/dist/content.json` |
| 434 | Organizer guide: Choose a ticket price. | `"Choose a ticket price"` | `packages/content/dist/content.json` |
| 435 | Organizer guide: Pick a cover picture. | `"Pick a cover picture"` | `packages/content/dist/content.json` |
| 436 | Organizer guide: Run a free event that people come to. | `"Run a free event that people come to"` | `packages/content/dist/content.json` |
| 437 | Organizer guide: Welcome everyone. | `"Welcome everyone"` | `packages/content/dist/content.json` |
| 438 | Organizer guide: Keep the queue short. | `"Keep the queue short"` | `packages/content/dist/content.json` |
| 439 | Organizer guide: Have a plan for rain. | `"Have a plan for rain"` | `packages/content/dist/content.json` |
| 440 | Organizer guide: What to do the day after. | `"What to do the day after"` | `packages/content/dist/content.json` |
| 441 | Description template: Concert. | `"[Artist] plays [venue] on [date], with ` | `packages/content/dist/content.json` |
| 442 | Description template: Workshop. | `"Spend [length] learning [skill] with [h` | `packages/content/dist/content.json` |
| 443 | Description template: Meetup. | `"An easy evening for people who care abo` | `packages/content/dist/content.json` |
| 444 | Description template: Talk. | `"[Speaker] talks about [topic]: why it m` | `packages/content/dist/content.json` |
| 445 | Description template: Trek or walk. | `"A [distance] km [trek / walk] to [place` | `packages/content/dist/content.json` |
| 446 | Description template: Comedy night. | `"[Number] comics, one mic, about [length` | `packages/content/dist/content.json` |

## Content: demo data for trying the app

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 447 | 30 made-up events, always moved to fresh dates. **DB** | `it moves every demo event to fresh dates` | `supabase/demo_content.sql` |
| 448 | 6 made-up organizers. **DB** | `Hooghly Arts Room` | `supabase/demo_content.sql` |
| 449 | 10 made-up venues, each with notes on access. **DB** | `Pink City Forum` | `supabase/demo_content.sql` |
| 450 | Loading the demo events twice changes nothing, and never touches bookings. **DB** | `leaves bookings alone` | `supabase/demo_content.sql` |

## Server: works once the new backend carries these migrations

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 451 | Storage for language, age, food, parking, access and house rules. Organizers can't fill it in from the app yet. **Server only** | `create table event_details` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 452 | Storage for common questions. Organizers can't write them in the app yet. **Server only** | `create table event_faqs` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 453 | Questions from anyone signed in, shown with a first name only. **DB** | `create or replace function event_questions_list` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 454 | Organizers answer or hide questions from the event's Manage page. **DB** | `words.hostEventQuestionsFromGuests` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 455 | Polls with 2 to 6 answers for people who are going. **Server only** | `create or replace function create_poll` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 456 | Poll counts stay hidden until you vote. **Server only** | `-- Counts stay hidden until you have voted` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 457 | Likes on posts. **Server only** | `create or replace function toggle_post_like` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 458 | Comments on posts. **Server only** | `create or replace function add_comment` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 459 | Organizers pin a post. **Server only** | `create or replace function pin_post` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 460 | Emoji reactions to messages. **Server only** | `create table message_reactions` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 461 | Quiet a chat without leaving it. **Server only** | `create or replace function set_conversation_silenced` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 462 | Followers hear about an organizer's new event. **DB** | `words.notificationsNewEvent` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 463 | A waiting list for sold-out events. **Server only** | `create or replace function join_waitlist` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 464 | People who waited longest hear first when seats come back. **Server only** | `create or replace function private.notify_waitlist` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 465 | Booking takes you off the waiting list. **Server only** | `create trigger tickets_leave_waitlist` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 466 | Event reminders, sent once each. **Server only** | `create or replace function send_event_reminders` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 467 | Choices for which notifications you get. **Server only** | `create table notification_preferences` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 468 | Booking, refund and event changes always come through. **Server only** | `Bookings, refunds and changes to an event always come through.` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 469 | Suggested events with the reason spelled out. **Server only** | `create or replace function recommended_events` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 470 | Event counts per city and category. **Server only** | `create or replace function discover_counts` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 471 | A public page for each organizer. **Server only** | `create or replace function organizer_page` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 472 | Page views counted per day, never per person. **Server only** | `create or replace function log_event_view` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 473 | More fields for profiles, such as links. **Server only** | `create table profile_extras` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 474 | What you and another person have in common, respecting their choices. **Server only** | `create or replace function person_context` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 475 | Download everything held about you. **Server only** | `create or replace function export_my_data` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 476 | Closing an account also removes the new personal data. **DB** | `create or replace function private.wipe_extra_data` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 477 | Your own numbers: events, people met and more. **Server only** | `create or replace function my_stats` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 478 | Sales and visits for one event. **Server only** | `create or replace function organizer_event_stats` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 479 | A guest list for organizers. **Server only** | `create or replace function event_guest_list` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 480 | Copy an event with everything moved to the new date. **Server only** | `create or replace function duplicate_event` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 481 | Add and remove team members, with the last owner protected. **Server only** | `create or replace function add_team_member` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 482 | Organizers reply to reviews. **Server only** | `create table review_replies` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 483 | Private feedback to the organizer. **Server only** | `create table event_feedback` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 484 | Help requests with answers from staff. **Server only** | `create table support_requests` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 485 | A growth chart's numbers for admins. **Server only** | `create or replace function admin_growth` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 486 | Everything a moderator needs about one person. **Server only** | `create or replace function admin_person` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 487 | Reported questions and comments can be hidden. **Server only** | `alter type report_target add value if not exists 'comment'` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 488 | Limits on how fast one person can post questions, comments and help requests. **DB** | `create trigger event_questions_limit` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 489 | You can delete your own notifications. **Server only** | `create policy notifications_delete` | `supabase/migrations/20261223000800_community_and_organizer_tools.sql` |
| 490 | Six more categories. **DB** | `'books-and-talks', 14` | `supabase/migrations/20261223000850_interests_and_categories.sql` |
| 491 | A list of 57 interests. **Server only** | `('Board games', 'Community')` | `supabase/migrations/20261223000850_interests_and_categories.sql` |
| 492 | Reminders run every 10 minutes. **Server only** | `send_event_reminders` | `supabase/migrations/20261223000900_scheduled_jobs_reminders.sql` |

## Quality and tests

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 493 | Ten more database scenarios for the rules above. | `ok 37 - quiet chats, reactions` | `supabase/tests/core.test.sql` |
| 494 | Tests for the hosting sums, dates and screens. | `estimatePayout` | `apps/customer_mobile/test/host_test.dart` |
| 495 | Tests for names, links, receipts, calendars and filters. | `splitPaise` | `apps/customer_mobile/test/helpers_test.dart` |
| 496 | Tests for the website's dates, feeds and calendar files. | `dateRange` | `apps/public_web/lib/discover.test.ts` |
| 497 | Tests for the dashboard's warnings and exports. | `problems are flagged` | `apps/admin_web/lib/tools.test.ts` |
| 498 | The app and website share one source of help and guides, with tests. | `every help article has a known topic` | `packages/content/content.test.mjs` |
| 499 | Every test run now covers the dashboard and the shared content. | `npm test -w @bigshor/admin` | `.github/workflows/ci.yml` |
| 500 | App builds keep their downloads, so they stop failing when a library server is busy. | `cache: gradle` | `.github/workflows/android-apk.yml` |
