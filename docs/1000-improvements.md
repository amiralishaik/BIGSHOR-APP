# 1000 more additions and improvements

December 2026. These come on top of the [first 100](100-improvements.md) and the [500 after that](500-improvements.md). Every row
names a file and a piece of text in it, and `node scripts/check-improvements.mjs` fails in CI if a row's text is no longer in its
file. That proves the work is in the code (`words.…` is a message in `packages/localization/lib/l10n/app_en.arb`); whether it works
is covered by the tests in this repository.

476 rows are things the app, the website or the dashboard can now do, and the checks behind them. The other 524 are new pieces of
content, one row each: answers, guides, tips, templates, checks and questions.

How finished each item is:

| Mark | Items | Meaning |
| --- | --- | --- |
| no mark | 733 | Done. In the app once version 1.3.0 is installed; the website and dashboard items once those are deployed. |
| **DB** | 267 | Done in the code, but only takes effect once the database migrations from the 500 list are applied. Until then the app leaves these parts out or shows them empty, and saving in them gives an error message. |

No new database migrations were needed. Nothing here has been applied to the live database or deployed to bigshor.com.


## Going out: tools on your phone

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 1 | A Tools for going out page that gathers seven small tools. | `words.toolsToolsForGoingOut` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 2 | It says that what you enter stays on the phone and is wiped when you sign out. | `words.toolsWhatYouEnterStaysOnThis` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 3 | A packing list for each kind of event. | `class PackingListScreen` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 4 | Tap things off as you pack them. | `CheckboxListTile(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 5 | Ticks are kept when you close the app. | `ref.read(packedProvider.notifier).toggle(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 6 | A bar and a count show how much is packed. | `words.toolsOfPacked(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 7 | A short well-done once everything is packed. | `words.toolsAllPackedHaveAGoodTime` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 8 | Add your own things to any packing list. | `words.toolsAddYourOwn` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 9 | Take one of your own things off again. | `words.toolsRemove2(i)` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 10 | Send a packing list to a friend. | `words.toolsShareThisList` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 11 | Clear the ticks and start again for the next event. | `words.toolsStartAgain` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 12 | The overview says how many things each list has. | `words.toolsThingsToBring(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 13 | The overview says how many things you have packed. | `words.toolsThingsPacked(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 14 | An old link to a packing list that is gone says so instead of failing. | `words.toolsThatListIsntHere` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 15 | When to leave: works back from the start to the time you should go. | `class LeaveScreen` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 16 | It fills in the start of your next booked event by itself. | `nextTicket(ref.watch(myTicketsProvider)` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 17 | Pick another start time if you are going to something else. | `words.toolsStartsAt(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 18 | Set how long the trip takes, from 5 minutes to 3 hours. | `words.toolsTheTripTakesMinutes(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 19 | Set how early you want to be there. | `words.toolsBeThereMinutesEarly(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 20 | A busy roads switch adds a quarter to the trip. | `words.toolsBusyRoads` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 21 | It shows when you arrive as well as when you leave. | `words.toolsYouArriveAtMinutesBeforeIt(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 22 | Tell a friend when you leave and arrive, in one tap. | `words.toolsImLeavingAtAndGetThere(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 23 | It says plainly that it does not look at live traffic. | `words.toolsThisDoesntLookAtLiveTraffic` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 24 | Sliders read out the whole sentence to screen readers, not only a number. | `semanticFormatterCallback: (_) => label` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 25 | Evening budget: adds up a night out before you go. | `class EveningBudgetScreen` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 26 | A row for the ticket. | `words.toolsTicket,` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 27 | Rows for getting there, food and drinks. | `words.toolsGettingThere` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 28 | A row for getting home, with a note that late rides often cost more. | `words.toolsLateRidesOftenCostMore` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 29 | A row for anything else, with examples. | `words.toolsParkingATShirtAGift` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 30 | Count more than one person, up to 20. | `_people == 20 ? null` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 31 | The cost for each person is shown next to the total. | `words.toolsPerPerson` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 32 | Amounts that cannot be read get a hint with an example. | `words.toolsUseNumbersSuchAs250` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 33 | Empty the whole budget in one tap. | `words.toolsEmptyAllFields` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 34 | Split the cost: who owes whom after a night out. | `class SplitScreen` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 35 | Add up to 20 people by name. | `people.length < 20` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 36 | Write down who paid what, and for what. | `words.toolsAddThisCost` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 37 | Remove a cost that was entered by mistake. | `words.toolsRemoveThisCost` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 38 | Removing a person also removes what they paid. | `if (c.payer != p) c]` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 39 | It works out who pays whom to end up even. | `words.toolsToSettleUp` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 40 | A clear message when nobody owes anything. | `words.toolsYoureAllEven` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 41 | Send the split to the group as plain text. | `words.toolsShareWithTheGroup` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 42 | It says that BIGSHOR only does the sums and moves no money. | `words.toolsInAllSharedEquallyBIGSHOROnly(` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 43 | Start a new split when this one is settled. | `words.toolsStartANewSplit` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 44 | Conversation cards: one question at a time to get people talking. | `class CardsScreen` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 45 | Pick a deck: light, curious, work, events or team. | `BsContent.conversationCards.keys` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 46 | The cards come in a new order each time, and none repeats until the deck is through. | `_order = _shuffled();` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 47 | Keep the questions you like. | `words.toolsKeep` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 48 | Your kept questions are listed under the cards. | `words.toolsYourFavourites` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 49 | Take a question out of your favourites. | `words.toolsRemoveFromFavourites` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 50 | Screen readers read each new question by themselves. | `Semantics(liveRegion: true, child: Text(card` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 51 | My calendar: your tickets and saved events in date order. | `class MyCalendarScreen` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 52 | Booked and saved events have different icons, and screen readers hear which is which. | `semanticLabel: e.booked ? words.toolsBooked : words.toolsSaved` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 53 | It points out two events at the same time. | `words.toolsAtTheSameTimeAsAnother` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 54 | An event that is both saved and booked shows once. | `counts as booked` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 55 | Cancelled tickets are left out of the calendar. | `t['status'] == 'cancelled') continue` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 56 | An empty calendar explains what appears there and leads to events. | `words.toolsEventsYouBookOrSaveShow` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 57 | Emergency card: who to call and what a helper should know. | `class EmergencyCardScreen` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 58 | Room for two people to call. | `words.toolsSecondPerson` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 59 | Call either of them straight from the card. | `words.toolsCall(value)` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 60 | A line for your blood group. | `words.toolsBloodGroup` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 61 | A line for allergies. | `words.toolsAllergies` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 62 | A line for medicine you take. | `words.toolsMedicineYouTake` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 63 | A line for conditions a helper should know about. | `words.toolsConditionsToKnowAbout` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 64 | A line for anything else that helps. | `words.toolsAnythingElseThatHelps` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 65 | The card says that BIGSHOR never sees it. | `words.toolsOnlyOnThisPhoneBIGSHORNever` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 66 | Only the lines you filled in are shown on the card. | `if (card[id] case final value?)` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 67 | Helplines are one tap from the card. | `words.toolsHelplines` | `apps/customer_mobile/lib/features/tools/going_out_tools.dart` |
| 68 | Splits are exact to the paisa, and the odd paisa is never lost. | `(i < over ? 1 : 0)` | `apps/customer_mobile/lib/features/tools/tools_math.dart` |
| 69 | Traffic time is rounded up, never down. | `(travel * 1.25).ceil()` | `apps/customer_mobile/lib/features/tools/tools_math.dart` |
| 70 | The emergency card is stored only on the phone. | `TextMapPref('emergency_card')` | `apps/customer_mobile/lib/features/tools/tools_prefs.dart` |
| 71 | The budget is still there when you come back to it. | `TextMapPref('evening_budget')` | `apps/customer_mobile/lib/features/tools/tools_prefs.dart` |
| 72 | Signing out wipes the emergency card, budgets, splits, packing and kept questions. | `emergencyCardProvider` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 73 | The tools open from your profile. | `words.profileToolsForGoingOut` | `apps/customer_mobile/lib/features/profile/profile_screen.dart` |
| 74 | The tools open from the home screen. | `words.homeToolsForGoingOut` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 75 | A tip of the day on the home screen. | `class _DailyTip` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 76 | Another tip is one tap away. | `words.homeAnotherTip` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 77 | Notifications about comments, waiting lists and answers from help open the right page. | `route: '/help/contact'` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |

## Events: before, during and after

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 78 | How many people are going, on the event page. **DB** | `words.eventTogetherPeopleGoing(` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 79 | How many people went, once it is over. **DB** | `words.eventTogetherPeopleWent(` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 80 | How many people saved the event. **DB** | `words.eventTogetherPeopleSavedThis(` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 81 | Counts of zero are left out instead of making an event look empty. **DB** | `if (n('saved') > 0)` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 82 | Join a waiting list when an event is sold out. **DB** | `words.eventTogetherJoinTheWaitingList)` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 83 | Leave the waiting list at any time. **DB** | `words.eventTogetherLeaveTheWaitingList` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 84 | The list says that a returned ticket is not held for you. **DB** | `words.eventTogetherWeTellYouWhenATicket` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 85 | You see that you are already on the list. **DB** | `words.eventTogetherYoureOnTheWaitingList` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 86 | Like a post in the feed. **DB** | `Future<void> _like()` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 87 | A like shows at once and is taken back if the server refuses it. **DB** | `What I just tapped, until the server's answer is loaded.` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 88 | Screen readers hear how many likes there are and whether yours is one. **DB** | `words.eventTogetherLikesYouLikeThis(` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 89 | Private feedback for the organizer after an event. **DB** | `class FeedbackSheet` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 90 | Say from 0 to 10 whether you would tell a friend to come. **DB** | `words.eventTogetherWouldYouTellAFriendTo` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 91 | Say what was best. **DB** | `words.eventTogetherWhatWasBest` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 92 | Say what should change. **DB** | `words.eventTogetherWhatShouldChange` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 93 | It says that your name is not shown. **DB** | `words.eventTogetherThreeQuickQuestionsYourNameIsnt` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 94 | Only people whose ticket was scanned are asked, and only once. **DB** | `t['status'] == 'checked_in'` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 95 | The organizer's reply shows under a review. **DB** | `words.eventTogetherReplyFrom(` | `apps/customer_mobile/lib/features/events/event_together.dart` |
| 96 | Comments under each post. **DB** | `class CommentsSheet` | `apps/customer_mobile/lib/features/events/comments_sheet.dart` |
| 97 | Write a comment. **DB** | `words.commentsWriteAComment` | `apps/customer_mobile/lib/features/events/comments_sheet.dart` |
| 98 | Your text stays in the box if sending fails. **DB** | `the text stays, so nothing is lost` | `apps/customer_mobile/lib/features/events/comments_sheet.dart` |
| 99 | Delete your own comment, after a question. **DB** | `words.commentsDeleteThisComment` | `apps/customer_mobile/lib/features/events/comments_sheet.dart` |
| 100 | Report someone else's comment. **DB** | `words.commentsReportThisComment` | `apps/customer_mobile/lib/features/events/comments_sheet.dart` |
| 101 | An invitation to go first when there are no comments. **DB** | `words.commentsBeTheFirstToReply` | `apps/customer_mobile/lib/features/events/comments_sheet.dart` |
| 102 | A counter appears only when a comment gets long. **DB** | `currentLength > 900` | `apps/customer_mobile/lib/features/events/comments_sheet.dart` |
| 103 | Vote in the organizer's polls. **DB** | `class PollCard` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 104 | Results stay hidden until you vote, so nobody is swayed. **DB** | `words.pollsResultsShowAfterYouVote` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 105 | Change your vote until the poll closes. **DB** | `words.pollsTapAnotherAnswerToChangeYours` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 106 | Each answer shows its share as a bar and a percentage. **DB** | `widthFactor: percent / 100` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 107 | When the poll closes is written under it. **DB** | `words.pollsCloses(` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 108 | A closed poll is marked as closed. **DB** | `words.pollsClosed` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 109 | The winning answer gets a small trophy once the poll is over. **DB** | `Icons.emoji_events_outlined` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 110 | Two answers that tie are both marked. **DB** | `Set<String> pollLeaders(` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 111 | Screen readers hear the answer and its percentage together. **DB** | `words.pollsPercent(` | `apps/customer_mobile/lib/features/events/polls.dart` |
| 112 | Pinned posts come first in the feed. **DB** | `words.eventCommunityTabsPinned` | `apps/customer_mobile/lib/features/events/event_community_tabs.dart` |
| 113 | Posts by the organizer carry a label, so you know it is really them. **DB** | `words.eventCommunityTabsOrganizer` | `apps/customer_mobile/lib/features/events/event_community_tabs.dart` |
| 114 | Polls sit at the top of the feed. **DB** | `child: PollCard(poll: p, eventId: event.id, canVote: going)` | `apps/customer_mobile/lib/features/events/event_community_tabs.dart` |
| 115 | Only people who are going can vote. **DB** | `canVote: going` | `apps/customer_mobile/lib/features/events/event_community_tabs.dart` |
| 116 | Pulling down also refreshes likes, comments and polls. **DB** | `ref.invalidate(eventPollsProvider(event.id));` | `apps/customer_mobile/lib/features/events/event_community_tabs.dart` |
| 117 | Ideas for a first post appear while you write one. | `more: BsContent.postIdeas` | `apps/customer_mobile/lib/features/events/event_community_tabs.dart` |
| 118 | Picked for you: events chosen from your interests, saves and follows. **DB** | `words.homePickedForYou` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 119 | Each pick says why it was chosen. **DB** | `if (why != null && why.isNotEmpty) why` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 120 | Change your interests right under the picks. **DB** | `words.homeChangeYourInterests` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 121 | A short message from the BIGSHOR team at the top of the home screen. **DB** | `class _Banner` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 122 | The message can open a page in the app or a website. **DB** | `link.startsWith('/') ? context.push(link) : openLink(context, link)` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 123 | Nothing shows when the team has not set a message. **DB** | `b['active'] != true \|\| text.isEmpty` | `apps/customer_mobile/lib/features/events/home_screen.dart` |
| 124 | Page visits are counted for the organizer, per day and without names. **DB** | `logView(widget.event.id)` | `apps/customer_mobile/lib/features/events/event_screen.dart` |
| 125 | A page for every organizer. **DB** | `class OrganizerPageScreen` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 126 | Follow an organizer. **DB** | `words.organizerPageFollow)` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 127 | How long they have been on BIGSHOR. **DB** | `words.organizerPageOnBIGSHORSince(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 128 | How many events they have held. **DB** | `words.organizerPageEventsHeld(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 129 | How many people follow them. **DB** | `words.organizerPageFollowers(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 130 | Their average rating. **DB** | `words.organizerPageOutOf5(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 131 | The page says how many reviews by real guests the rating comes from. **DB** | `words.organizerPageFromReviewsByPeopleWhoWere(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 132 | A new organizer shows "No reviews yet" instead of a zero. **DB** | `words.organizerPageNoReviewsYet` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 133 | A mark for verified organizers that screen readers can read. **DB** | `words.organizerPageVerifiedOrganizer` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 134 | Everything they have coming up, on one page. **DB** | `words.organizerPageComingUp` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 135 | A suggestion to follow when they have nothing on sale. **DB** | `words.organizerPageNothingOnSaleRightNowFollow` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 136 | Share an organizer's page. **DB** | `words.organizerPageOnBIGSHOR(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 137 | Report an organizer. **DB** | `words.organizerPageReport2(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 138 | A clear message when an organizer is no longer there. **DB** | `words.organizerPageTheyMayHaveLeftBIGSHOR` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 139 | A list of everyone you follow. **DB** | `class FollowingScreen` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 140 | The list says how many events each has coming up. **DB** | `words.organizerPageEventsComingUp(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 141 | Unfollow from the list. **DB** | `words.organizerPageUnfollow(` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 142 | An empty list explains how to follow someone. **DB** | `words.organizerPageTapFollowOnAnEventOr` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 143 | Pull down to refresh an organizer's page. **DB** | `ref.refresh(organizerPageProvider(organizer).future)` | `apps/customer_mobile/lib/features/events/organizer_page_screen.dart` |
| 144 | Tap the organizer's name on an event to open their page. **DB** | `context.push('/o/$id')` | `apps/customer_mobile/lib/features/events/event_extras.dart` |
| 145 | A notification when someone comments on your post. **DB** | `words.notificationsRepliedToYourPost(` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 146 | A notification when a ticket for a sold-out event comes back. **DB** | `words.notificationsATicketIsFreeFor(` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 147 | A reminder the day before your event. **DB** | `words.notificationsIsTomorrow(` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 148 | A reminder shortly before it starts. **DB** | `words.notificationsStartsSoon(` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 149 | The last reminder opens your tickets, so the code is ready at the door. **DB** | `words.notificationsHaveYourCodeReadyAtThe` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 150 | A nudge when an event you saved but did not book is close. **DB** | `words.notificationsYouSavedItButDontHave` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 151 | A friendly request for a review afterwards. **DB** | `words.notificationsAShortReviewHelpsTheNext` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 152 | A notification when the organizer replies to your review. **DB** | `words.notificationsTheOrganizerRepliedToYourReview` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 153 | A notification when BIGSHOR answers your question. **DB** | `words.notificationsBIGSHORAnsweredYourQuestion` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 154 | A notification when you are added to a team. **DB** | `words.notificationsYoureOnTheTeamOf(` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 155 | It says whether you can manage events or only check tickets. **DB** | `words.notificationsYouCanCheckTicketsAtThe` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 156 | Clear your notifications, after a question. **DB** | `Future<void> _clear(` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |
| 157 | Comments are filed under People when you filter notifications. **DB** | `'connection_accepted' \|\| 'post_comment' =>` | `apps/customer_mobile/lib/features/notifications/notifications_screen.dart` |

## People, chats and your profile

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 158 | React to a message with one of six emoji. **DB** | `const chatReactions =` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 159 | Take your reaction back. **DB** | `words.chatViewRemove(e)` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 160 | Your own reaction is highlighted in the menu. **DB** | `backgroundColor: Theme.of(c).colorScheme.primaryContainer` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 161 | Reactions show under the message, the most used first. **DB** | `countReactions(reactions[m['id']]` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 162 | Screen readers hear how many people sent each reaction. **DB** | `words.chatViewFromPeople(` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 163 | Reactions are hidden on deleted messages. **DB** | `reactions.isNotEmpty && !deleted` | `apps/customer_mobile/lib/features/connect/chat_view.dart` |
| 164 | Quieten a chat without leaving it. **DB** | `words.connectQuietenThisChat` | `apps/customer_mobile/lib/features/connect/connect_screen.dart` |
| 165 | Turn a quiet chat back on. **DB** | `words.connectUnquietenThisChat` | `apps/customer_mobile/lib/features/connect/connect_screen.dart` |
| 166 | The app explains what quiet means the moment you turn it on. **DB** | `words.connectQuietMessagesStillArriveWithoutA` | `apps/customer_mobile/lib/features/connect/connect_screen.dart` |
| 167 | Quiet chats no longer add to the number on the Connect tab. **DB** | `!quiet.contains(c['conversation_id'])` | `apps/customer_mobile/lib/features/connect/inbox.dart` |
| 168 | What you and someone else have in common, on their page. **DB** | `InCommon(personId: personId)` | `apps/customer_mobile/lib/features/connect/person_screen.dart` |
| 169 | More about a person on their page, if they filled it in. **DB** | `ExtrasView(profileId: personId)` | `apps/customer_mobile/lib/features/connect/person_screen.dart` |
| 170 | Choose your interests from a list. **DB** | `class InterestsScreen` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 171 | Interests are grouped by kind. **DB** | `final groups = {for (final i in shown) i.group}` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 172 | Search the list of interests. **DB** | `words.myFindAnInterest` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 173 | The button says how many interests you are saving. **DB** | `words.mySaveInterests(` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 174 | Saving interests refreshes the events picked for you. **DB** | `ref.invalidate(recommendedProvider);` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 175 | Events you both know, by name. **DB** | `words.myEventsYouBothKnow(` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 176 | Interests you share. **DB** | `words.mySharedInterests(` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 177 | Connections you share. **DB** | `words.myConnectionsYouShare(` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 178 | Pronouns on your profile. **DB** | `words.myPronouns, 30` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 179 | Languages you speak. **DB** | `words.myLanguagesYouSpeak` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 180 | What people can ask you about. **DB** | `words.myAskMeAbout, 160` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 181 | What you are looking for. **DB** | `words.myLookingFor, 160` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 182 | What you can help with. **DB** | `words.myCanHelpWith, 160` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 183 | A link to your website. **DB** | `words.myWebsite` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 184 | A link to your LinkedIn page. **DB** | `words.myLinkedInName` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 185 | A link to your Instagram page. **DB** | `words.myInstagramName` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 186 | A website, name or link that cannot work is pointed out before saving. **DB** | `words.myThatDoesntLookRightCheckIt` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 187 | The page says that all of it is optional and who sees it. **DB** | `words.myAllOfThisIsOptionalPeople` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 188 | Examples in every field show what to write. **DB** | `words.myFilmPhotographyMovingCities` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 189 | Your numbers: a page only you can see. **DB** | `class MyNumbersScreen` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 190 | How many events you went to. **DB** | `words.myEventsYouWentTo` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 191 | How many you have coming up. **DB** | `words.myEventsComingUp` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 192 | How many cities you went out in. **DB** | `words.myCitiesYouWentOutIn` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 193 | How many people you connected with. **DB** | `words.myPeopleYouConnectedWith` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 194 | How many reviews you wrote. **DB** | `words.myReviewsYouWrote` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 195 | How many organizers you follow. **DB** | `'following'))` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 196 | The page explains that an event counts once your ticket was scanned. **DB** | `words.myOnlyYouCanSeeThisPage` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 197 | Choose which notifications you get. **DB** | `class NotificationSettingsScreen` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 198 | A switch for messages from organizers. **DB** | `words.myMessagesFromOrganizers` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 199 | A switch for reminders. **DB** | `words.myReminders` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 200 | A switch for comments, answers and connection requests. **DB** | `words.myCommentsAnswersAndConnectionRequests` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 201 | A switch for organizers you follow. **DB** | `words.myWhenTheyPublishANewEvent` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 202 | A switch for waiting lists. **DB** | `words.myWaitingLists` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 203 | It says that bookings, refunds and cancelled events always reach you. **DB** | `words.myBookingsRefundsChangedTimesAndCancelled` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 204 | A switch jumps back if the choice could not be saved. **DB** | `_changed.remove(column)` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 205 | Download everything BIGSHOR keeps about you. **DB** | `class DownloadDataScreen` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 206 | You see what the file holds before you save it. **DB** | `words.myReadyTheFileHolds` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 207 | A warning that the file is private. **DB** | `words.myTheFileIsPrivateOnlyShare` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 208 | Save the file or send it to yourself. **DB** | `words.mySaveOrShareTheFile` | `apps/customer_mobile/lib/features/profile/my_pages.dart` |
| 209 | Interests open from your profile. **DB** | `words.profileInterests` | `apps/customer_mobile/lib/features/profile/profile_screen.dart` |
| 210 | Your numbers open from your profile. **DB** | `words.profileYourNumbers` | `apps/customer_mobile/lib/features/profile/profile_screen.dart` |
| 211 | The organizers you follow open from your profile. **DB** | `words.profileFollowing` | `apps/customer_mobile/lib/features/profile/profile_screen.dart` |
| 212 | Pronouns, languages and links are one tap from Edit profile. **DB** | `words.editProfilePronounsLanguagesAndLinks` | `apps/customer_mobile/lib/features/profile/edit_profile_screen.dart` |
| 213 | Notification choices open from Settings. **DB** | `words.settingsNotifications` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 214 | Downloading your data opens from Settings. **DB** | `words.settingsDownloadMyData` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |
| 215 | Contact us opens from Settings. **DB** | `words.settingsContactUs` | `apps/customer_mobile/lib/features/profile/settings_screen.dart` |

## Help, guides and cities in the app

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 216 | Short guides to going out, with the time each takes to read. | `words.goingOutMinutesToRead(` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 217 | Three more guides are offered at the end of each one. | `words.goingOutReadNext` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 218 | Good manners for every kind of event, on one page. | `words.goingOutGoodManners` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 219 | An old link to a guide that is gone leads to all guides. | `words.goingOutThatGuideIsntHere` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 220 | City guides you can open without internet. | `class CityGuidesScreen` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 221 | Find a city by typing its name. | `words.goingOutFindACity` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 222 | Cities are listed in alphabetical order. | `sort((a, b) => a.name.compareTo(b.name))` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 223 | How to get around each city. | `words.goingOutGettingAround` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 224 | What the weather is like in each city. | `words.goingOutWeather` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 225 | Go from a city guide to the events in that city. | `words.goingOutEventsIn(` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 226 | How many events each city has coming up. **DB** | `words.goingOutEventsComingUp(` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 227 | What to do if something goes wrong, step by step and without signal. | `class WhatIfScreen` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 228 | Steps are numbered, one line each. | `in w.steps.indexed` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 229 | Calling 112 comes before everything else on that page. | `words.goingOutInDangerCall112First` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 230 | Write to the BIGSHOR team from the app. **DB** | `class ContactScreen` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 231 | Seven topics to pick from, so the right person answers. **DB** | `Map<String, String> get supportTopics` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 232 | Pick the order it is about, by event name. **DB** | `words.goingOutWhichOrder` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 233 | A question about safety shows the emergency number first. **DB** | `words.goingOutInDangerRightNowDontWait` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 234 | A warning appears if you type something that looks like a code or a card number. **DB** | `asksForSecrets(_body.text)` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 235 | The app version is sent along, and the page says so. **DB** | `words.goingOutWeAddYourAppVersionSo(` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 236 | Your earlier questions are listed with their answers. **DB** | `words.goingOutWhatYouAskedBefore` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 237 | Each question shows whether it is waiting or closed. **DB** | `words.goingOutWaitingForAnAnswer` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 238 | People who cannot sign in are led to help about accounts. | `words.goingOutCantSignInTheHelpPages` | `apps/customer_mobile/lib/features/help/going_out_screens.dart` |
| 239 | A More help section on the first help page. | `words.helpMoreHelp` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 240 | Ask us is offered when a search finds nothing. | `actionLabel: words.helpAskUs` | `apps/customer_mobile/lib/features/help/help_screens.dart` |
| 241 | Ask us is offered when an answer did not help. | `child: Text(words.helpAskUs)` | `apps/customer_mobile/lib/features/help/help_screens.dart` |

## Hosting: one event at a time

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 242 | A Guests and numbers section on every event you host. | `words.hostEventGuestsAndNumbers` | `apps/customer_mobile/lib/features/organizer/host_event_screen.dart` |
| 243 | A page with the numbers for one event. **DB** | `class EventStatsScreen` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 244 | How many times the page was visited. **DB** | `words.hostPagesPageVisits` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 245 | How many people saved it. **DB** | `words.hostPagesSavedBy` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 246 | How many are on the waiting list. **DB** | `words.hostPagesOnTheWaitingList` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 247 | How many tickets are booked. **DB** | `(words.hostPagesTicketsBooked, formatCount(sold))` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 248 | How many guests have checked in. **DB** | `words.hostPagesCheckedIn` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 249 | How many tickets were cancelled. **DB** | `words.hostPagesCancelled` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 250 | What the tickets brought in. **DB** | `words.hostPagesTicketSales` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 251 | How much was given away as discounts. **DB** | `words.hostPagesGivenAsDiscounts` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 252 | How many tickets are booked for every 100 visits. **DB** | `words.hostPagesTicketsPer100Visits` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 253 | A bar for each of the last days, with the number on top. **DB** | `class DailyBars` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 254 | Screen readers hear the days and numbers of the chart. **DB** | `for (final d in daily) if (_int(d['tickets']) > 0) '${formatDay` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 255 | How full each kind of ticket is. **DB** | `words.hostPagesByTicketType` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 256 | Private feedback from guests, without names. **DB** | `words.hostPagesPrivateFeedback` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 257 | The average answer to "Would you tell a friend?". **DB** | `words.hostPagesWouldTellAFriendOutOf(` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 258 | What guests liked and what they would change, in their words. **DB** | `words.hostPagesToChange(` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 259 | A guest list with everyone who booked. **DB** | `class GuestListScreen` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 260 | Find a guest by name. **DB** | `words.hostPagesFindAName` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 261 | Show only those who are here, or only those who are not. **DB** | `words.hostPagesNotHereYet` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 262 | How many of your guests are here, at the top. **DB** | `words.hostPagesOfAreHere(` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 263 | When each guest came in. **DB** | `words.hostPagesInAt(` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 264 | Share the guest list as a spreadsheet file. **DB** | `words.hostPagesShareAsAFile` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 265 | A reminder to look after the names before the list is shared. **DB** | `words.hostPagesItHasTheNamesOfYour` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 266 | Names that look like formulas cannot run in a spreadsheet. **DB** | `t = "'$t"` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 267 | Pull down to refresh the list at the door. **DB** | `ref.refresh(guestListProvider(widget.eventId).future)` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 268 | Copy an event to a new date. **DB** | `Future<void> copyToNewDate` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 269 | The new date is suggested: a week later, or two weeks from today. **DB** | `const Duration(days: 14)` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 270 | The copy starts as a draft, so nothing goes on sale by accident. **DB** | `words.hostPagesCopiedAsADraftCheckIt` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 271 | A Good to know page for everything guests ask before they come. **DB** | `class GoodToKnowScreen` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 272 | When the doors open. **DB** | `words.hostPagesDoorsOpenMinutesBeforeTheStart` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 273 | The youngest age allowed. **DB** | `words.hostPagesYoungestAge` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 274 | Languages on stage. **DB** | `words.hostPagesLanguagesOnStage` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 275 | What to bring. **DB** | `words.hostPagesWhatToBring` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 276 | Dress code. **DB** | `words.hostPagesDressCode` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 277 | Food and drink. **DB** | `words.hostPagesFoodAndDrink` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 278 | Parking. **DB** | `words.hostPagesParking` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 279 | Getting there. **DB** | `words.hostPagesGettingThere` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 280 | Access for people with a disability. **DB** | `words.hostPagesAccess` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 281 | House rules. **DB** | `words.hostPagesHouseRules` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 282 | Every field has an example. **DB** | `words.hostPagesStepFreeEntranceOnTheLeft` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 283 | Doors more than 10 hours early are caught as a mistake. **DB** | `words.hostPagesAtMost600` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 284 | What you leave empty is not shown to guests. **DB** | `words.hostPagesFillInWhatAppliesWhatYou` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 285 | Write common questions with their answers. **DB** | `class FaqEditorScreen` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 286 | Change a question later. **DB** | `id: f['id'] as String, question: f['question'] as String` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 287 | Remove a question, after a check. **DB** | `words.hostPagesRemoveThisQuestion,` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 288 | Start from questions guests often ask. **DB** | `for (final i in BsContent.faqIdeas)` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 289 | Ideas you have used disappear from the list. **DB** | `if (!asked.contains(i.question))` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 290 | An answer with a [blank] still in it cannot be saved. **DB** | `final blanks = hasBlanks(_a.text)` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 291 | Ask your guests in a poll. **DB** | `class HostPollsScreen` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 292 | Start from a ready-made poll. **DB** | `for (final i in BsContent.pollIdeas)` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 293 | Two to six answers. **DB** | `if (_o.length < 6)` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 294 | Two identical answers are not accepted. **DB** | `options.toSet().length == options.length` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 295 | Choose when the poll closes, or close it yourself. **DB** | `words.hostPagesWhenICloseIt` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 296 | Closing a poll asks first, because it cannot be opened again. **DB** | `words.hostPagesNobodyCanVoteAfterThisAnd` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 297 | All posts of an event in one list for the host. **DB** | `class HostPostsScreen` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 298 | Likes and comments for each post. **DB** | `words.hostPagesLikes(` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 299 | Pin a post to the top. **DB** | `words.hostPagesPinToTheTop` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 300 | Open the comments from the list. **DB** | `onTap: () => showCommentsSheet(context` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 301 | A nudge to post first when the feed is empty. **DB** | `words.hostPagesPostFirstOnTheEventPage` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 302 | Reply to reviews in public. **DB** | `class HostReviewsScreen` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 303 | Reviews without a reply come first, the lowest rating on top. **DB** | `lowest rating first among those without a reply` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 304 | Start a reply from a template. **DB** | `for (final t in BsContent.replyTemplates)` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 305 | Change a reply you already gave. **DB** | `r['reply'] == null ? Icons.reply_rounded : Icons.edit_outlined` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 306 | A reply with a [blank] still in it is not published. **DB** | `words.hostPagesFillInThePartsInBrackets)));` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 307 | It says that everyone who reads the review sees the reply. **DB** | `words.hostPagesEveryoneWhoReadsTheReviewSees` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 308 | A poster with a code that opens the event page. | `class PosterScreen` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 309 | The code stays black on white in dark mode, so every phone can read it. | `White in dark mode too, so any phone can read the code.` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 310 | The poster says when the code does not work yet. | `words.hostPagesTheCodeWorksOnceTheEvent` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 311 | Copy the event's link from the poster page. | `words.hostPagesCopyTheLink` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |
| 312 | Screen readers hear what the code is for. | `words.hostPagesCodeThatOpensTheEventPage` | `apps/customer_mobile/lib/features/organizer/host_event_pages.dart` |

## Hosting: planning tools and your team

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 313 | The planning tools sit together on the Host page. | `words.hostTheWholeEveningWithClockTimes` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 314 | Tap your organizer page to see it the way guests do. | `context.push('/o/${o.id}')` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 315 | Open your team from the Host page. | `words.hostTeamOf(` | `apps/customer_mobile/lib/features/organizer/host_screen.dart` |
| 316 | A run sheet: the whole evening with clock times. | `class RunSheetScreen` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 317 | Pick the kind of event and get a fitting plan. | `for (final s in BsContent.runSheets) ChoiceChip` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 318 | Change the start and every time moves with it. | `final times = runTimes(` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 319 | Send the run sheet to your team as text. | `words.planningSendToTheTeam` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 320 | An event budget with costs and income. | `class EventBudgetScreen` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 321 | A row for the venue. | `words.planningVenue` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 322 | A row for sound, light and screen. | `words.planningSoundLightAndScreen` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 323 | A row for artists or speakers. | `words.planningArtistsOrSpeakers` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 324 | A row for staff and security. | `words.planningStaffAndSecurity` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 325 | A row for permits and insurance. | `words.planningPermitsAndInsurance` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 326 | A row for posters and advertising. | `words.planningPostersAndAdvertising` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 327 | A reminder to keep a tenth for surprises. | `words.planningKeepATenthOfTheTotal` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 328 | Food and drink for each guest. | `words.planningFoodAndDrinkPerGuest` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 329 | A badge, print or gift for each guest. | `words.planningBadgePrintOrGiftPerGuest` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 330 | Income from sponsors. | `words.planningSponsors` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 331 | Income from stalls and sales. | `words.planningStallsAndSales` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 332 | Whether you keep money or lose it, in large type at the top. | `words.planningYouLose` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 333 | How many tickets cover your costs. | `words.planningTicketsCoverYourCosts(` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 334 | A warning when each guest costs more than the ticket. | `words.planningEachGuestCostsAsMuchAs` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 335 | A note when sponsors already cover everything. | `words.planningYourCostsAreCoveredBeforeThe` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 336 | It says that this is a plan and leaves out taxes. | `words.planningAPlanNotAccountsItStays` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 337 | Room size: how many people fit, by the way you seat them. | `class RoomSizeScreen` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 338 | Measure in metres or feet. | `words.planningFeet` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 339 | Say how much of the floor stage, bar and aisles take. | `words.planningOfTheFloorIsFreeFor(` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 340 | A clear warning that the licence and the exits decide the real number. | `words.planningAFirstGuessOnlyTheNumber` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 341 | A list of safety, access and welcome checks. | `class HostChecksScreen` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 342 | Each group shows how many checks are done. | `words.planningOf(group` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 343 | Ticks are kept for each event on its own. | `ticked.contains('$key:$l')` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 344 | Clear the ticks for the next event. | `words.planningStartAgain` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 345 | Letters you can copy and fill in. | `class LettersScreen` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 346 | Copy a letter in one tap. | `words.planningCopied` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 347 | A list of who does what on the day. | `class RolesScreen` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 348 | Send someone their role with all its duties. | `words.planningSendThisRole` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 349 | See who runs an organizer page. **DB** | `class TeamScreen` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 350 | Add someone by their username. **DB** | `words.planningTheirBIGSHORUsername` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 351 | Choose between manager and ticket scanner. **DB** | `const ['scanner', 'manager']` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 352 | The page explains what each role can do. **DB** | `words.planningManagersEditEventsSeeSalesAnd` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 353 | Remove someone, after a check. **DB** | `words.planningTheyLoseAccessToItsEvents` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 354 | Leave a team yourself. **DB** | `words.planningLeaveThisTeam :` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |
| 355 | The owner cannot be removed by accident. **DB** | `m['role'] == 'owner' \|\| !(owner \|\| m['profile_id'] == me)` | `apps/customer_mobile/lib/features/organizer/host_planning.dart` |

## Website

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 356 | A page with all guides to going out. | `Guides to going out</h1>` | `apps/public_web/app/guides/page.tsx` |
| 357 | Packing lists, emergencies and conversation cards are linked from it. | `Lost phone, missed train, bad weather` | `apps/public_web/app/guides/page.tsx` |
| 358 | Each guide has a page of its own. | `export default async function Guide(` | `apps/public_web/app/guides/[id]/page.tsx` |
| 359 | The next guide is linked at the end. | `const next = content.guides[` | `apps/public_web/app/guides/[id]/page.tsx` |
| 360 | A description for search engines taken from the guide itself. | `description: g.body[0]` | `apps/public_web/app/guides/[id]/page.tsx` |
| 361 | A page with all packing lists. | `Packing lists</h1>` | `apps/public_web/app/packing/page.tsx` |
| 362 | The number of things on each list. | `{p.items.length} things` | `apps/public_web/app/packing/page.tsx` |
| 363 | A packing list page for each kind of event. | `What to pack: {p.name}</h1>` | `apps/public_web/app/packing/[slug]/page.tsx` |
| 364 | Boxes to tick on the page. | `<input type="checkbox" />` | `apps/public_web/app/packing/[slug]/page.tsx` |
| 365 | A print button for packing lists. | `Print this list` | `apps/public_web/app/packing/[slug]/page.tsx` |
| 366 | Good manners for that kind of event under its list. | `const manners = etiquette(p.slug)` | `apps/public_web/app/packing/[slug]/page.tsx` |
| 367 | A link from each packing list to what is on. | `What to expect, and what&apos;s on` | `apps/public_web/app/packing/[slug]/page.tsx` |
| 368 | A page for when something goes wrong. | `If something goes wrong</h1>` | `apps/public_web/app/what-if/page.tsx` |
| 369 | 112 is at the top and calls when tapped. | `href="tel:112"` | `apps/public_web/app/what-if/page.tsx` |
| 370 | Jump straight to your situation. | `aria-label="On this page"` | `apps/public_web/app/what-if/page.tsx` |
| 371 | The conversation cards on the website. | `Conversation cards</h1>` | `apps/public_web/app/conversation-cards/page.tsx` |
| 372 | Print the cards for a meetup table. | `Print the cards` | `apps/public_web/app/conversation-cards/page.tsx` |
| 373 | A page with every city guide. | `{cities.length} city guides` | `apps/public_web/app/city/page.tsx` |
| 374 | A Plan an event page with free tools for hosts. | `Plan an event</h1>` | `apps/public_web/app/plan/page.tsx` |
| 375 | Quick links to each part of the page. | `<a href="#run-sheet">Run sheet</a>` | `apps/public_web/app/plan/page.tsx` |
| 376 | Safety and access checks to tick. | `id="checks"` | `apps/public_web/app/plan/page.tsx` |
| 377 | Who does what on the day. | `content.teamRoles.map` | `apps/public_web/app/plan/page.tsx` |
| 378 | Letters with a copy button. | `Copy the letter` | `apps/public_web/app/plan/page.tsx` |
| 379 | The questions guests ask most, with answers to adapt. | `Questions guests ask</h2>` | `apps/public_web/app/plan/page.tsx` |
| 380 | A run sheet that follows the start time you enter. | `clockAt(start, sheet.minutes[i])` | `apps/public_web/components/run-sheets.tsx` |
| 381 | An event budget that adds up as you type. | `export function EventBudget()` | `apps/public_web/components/event-budget.tsx` |
| 382 | The number of tickets that cover your costs. | `Tickets that cover your costs` | `apps/public_web/components/event-budget.tsx` |
| 383 | It says so when no number of tickets covers them. | `No number of tickets does` | `apps/public_web/components/event-budget.tsx` |
| 384 | How many people fit in a room, on the website. | `export function RoomSize(` | `apps/public_web/components/room-size.tsx` |
| 385 | The same licence warning as in the app. | `The venue&apos;s licence and exits decide` | `apps/public_web/components/room-size.tsx` |
| 386 | Copy buttons say "Copied", for screen readers too. | `aria-live="polite">{done ? "Copied"` | `apps/public_web/components/copy-button.tsx` |
| 387 | The organizer page links to the planning tools. | `href="/plan"` | `apps/public_web/app/organizers/page.tsx` |
| 388 | Good manners on each category page. | `<dt>Good manners</dt>` | `apps/public_web/app/c/[slug]/page.tsx` |
| 389 | A packing list link on each category page. | `` href={`/packing/${g.slug}`} `` | `apps/public_web/app/c/[slug]/page.tsx` |
| 390 | All cities are linked at the bottom of every page. | `All cities` | `apps/public_web/app/layout.tsx` |
| 391 | Guides are linked at the bottom of every page. | `href="/guides"` | `apps/public_web/app/layout.tsx` |
| 392 | Help for when something goes wrong is linked at the bottom of every page. | `href="/what-if"` | `apps/public_web/app/layout.tsx` |
| 393 | Planning tools are linked at the bottom of every page. | `href="/plan"` | `apps/public_web/app/layout.tsx` |
| 394 | Search engines find every guide. | `content.guides.map((g)` | `apps/public_web/app/sitemap.ts` |
| 395 | Search engines find every packing list. | `content.packingLists.map((p)` | `apps/public_web/app/sitemap.ts` |
| 396 | Good to know on the event page: doors, age, food, parking and more. **DB** | `export function GoodToKnow(` | `apps/public_web/components/event-extras.tsx` |
| 397 | Access information for people with a disability. **DB** | `["Access", d.accessibility]` | `apps/public_web/components/event-extras.tsx` |
| 398 | Common questions and their answers. **DB** | `faqs.map((f)` | `apps/public_web/components/event-extras.tsx` |
| 399 | Questions guests asked, once they are answered. **DB** | `Asked by {q.asked_by}` | `apps/public_web/components/event-extras.tsx` |
| 400 | Reviews by people who went. **DB** | `export function Reviews(` | `apps/public_web/components/event-extras.tsx` |
| 401 | The average rating and how many people gave it. **DB** | `average.toFixed(1)` | `apps/public_web/components/event-extras.tsx` |
| 402 | The organizer's reply under a review. **DB** | `The organizer: {r.reply}` | `apps/public_web/components/event-extras.tsx` |
| 403 | The host's name opens their page. **DB** | `` href={`/o/${event.organizers.id}`} `` | `apps/public_web/app/e/[id]/page.tsx` |
| 404 | A link to the full packing list on event pages. | `Full packing list` | `apps/public_web/app/e/[id]/page.tsx` |
| 405 | A page for every organizer on the website. **DB** | `export default async function Organizer(` | `apps/public_web/app/o/[slug]/page.tsx` |
| 406 | How long they have been on BIGSHOR, how many events and followers. **DB** | `` `On BIGSHOR since ${year}` `` | `apps/public_web/app/o/[slug]/page.tsx` |
| 407 | Their rating and how many reviews it comes from. **DB** | `` `${o.rating} out of 5 from `` | `apps/public_web/app/o/[slug]/page.tsx` |
| 408 | What they have coming up. **DB** | `Coming up</h2>` | `apps/public_web/app/o/[slug]/page.tsx` |
| 409 | What they did before. **DB** | `Before</h2>` | `apps/public_web/app/o/[slug]/page.tsx` |
| 410 | A button that opens the organizer in the app. **DB** | `bigshor://app/o/${o.slug}` | `apps/public_web/app/o/[slug]/page.tsx` |
| 411 | Pages for organizers that do not exist stay out of search engines. **DB** | `Organizer not found` | `apps/public_web/app/o/[slug]/page.tsx` |
| 412 | If the extra details cannot be loaded, the event page still opens. | `whatever fails is left out` | `apps/public_web/lib/queries.ts` |
| 413 | Odd characters in an organizer link are refused before they reach the database. | `/^[\w-]{1,80}$/` | `apps/public_web/lib/queries.ts` |

## Admin dashboard

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 414 | A growth chart with one bar per day. **DB** | `export function Growth()` | `apps/admin_web/app/more.tsx` |
| 415 | Switch between new members, tickets and sales. **DB** | `const MEASURES` | `apps/admin_web/app/more.tsx` |
| 416 | Look back 7, 30 or 90 days. **DB** | `["90", "Last 90 days"]` | `apps/admin_web/app/more.tsx` |
| 417 | The change against the earlier half of the days. **DB** | `the half before` | `apps/admin_web/app/more.tsx` |
| 418 | The best day is named under the chart. **DB** | `Most in a day:` | `apps/admin_web/app/more.tsx` |
| 419 | The same numbers as a table, for screen readers and for reading exactly. **DB** | `Show as a table` | `apps/admin_web/app/more.tsx` |
| 420 | Download the growth numbers as a file. **DB** | `name="growth"` | `apps/admin_web/app/more.tsx` |
| 421 | Details about one person before you act: counts only, never messages. **DB** | `export function PersonFacts(` | `apps/admin_web/app/more.tsx` |
| 422 | Reports about them and reports they made, side by side. **DB** | `"Reports they made"` | `apps/admin_web/app/more.tsx` |
| 423 | How many people have blocked them. **DB** | `"Blocked by"` | `apps/admin_web/app/more.tsx` |
| 424 | A queue with the help requests from the app. **DB** | `export function Support()` | `apps/admin_web/app/more.tsx` |
| 425 | See only those waiting, or all of them. **DB** | `"Waiting for an answer"` | `apps/admin_web/app/more.tsx` |
| 426 | Search help requests by name, words or order. **DB** | `Filter by name, words or order` | `apps/admin_web/app/more.tsx` |
| 427 | Filter help requests by topic. **DB** | `"Every topic"` | `apps/admin_web/app/more.tsx` |
| 428 | Safety requests stand out in red. **DB** | `className="error">Safety` | `apps/admin_web/app/more.tsx` |
| 429 | How long someone has been waiting. **DB** | `waiting {waited(t.created_at)}` | `apps/admin_web/app/more.tsx` |
| 430 | The app version and the order are shown with the request. **DB** | `app ${t.app_version}` | `apps/admin_web/app/more.tsx` |
| 431 | Your last reply is shown above the box. **DB** | `Our last reply:` | `apps/admin_web/app/more.tsx` |
| 432 | Common replies to start from. **DB** | `Common replies` | `apps/admin_web/app/more.tsx` |
| 433 | A reply with a [blank] still in it cannot be sent. **DB** | `disabled={busy \|\| blanks \|\| !text.trim()}` | `apps/admin_web/app/more.tsx` |
| 434 | Reply and keep it open, or reply and close it. **DB** | `"Send and close"` | `apps/admin_web/app/more.tsx` |
| 435 | Close a request without a reply. **DB** | `"Close without a reply"` | `apps/admin_web/app/more.tsx` |
| 436 | Look up the person from their request. **DB** | `About this person` | `apps/admin_web/app/more.tsx` |
| 437 | Download the help requests as a file. **DB** | `name="help-requests"` | `apps/admin_web/app/more.tsx` |
| 438 | Write the message on the app's home screen. **DB** | `export function Banner()` | `apps/admin_web/app/more.tsx` |
| 439 | See how the message looks before you save it. **DB** | `aria-label="How it looks"` | `apps/admin_web/app/more.tsx` |
| 440 | Turn the message on or off without losing the text. **DB** | `Show the message` | `apps/admin_web/app/more.tsx` |
| 441 | A counter shows how many characters are left. **DB** | `characters left` | `apps/admin_web/app/more.tsx` |
| 442 | A change that the rules refuse is reported, not silently lost. **DB** | `a change the rules refuse touches no rows` | `apps/admin_web/app/more.tsx` |
| 443 | An older server gets a clear explanation instead of an error. **DB** | `Apply the latest database migration first.` | `apps/admin_web/app/more.tsx` |
| 444 | Help requests are open to support, moderators and finance. **DB** | `id: "support", label: "Help requests"` | `apps/admin_web/app/page.tsx` |
| 445 | Only the highest admins can change the app's home message. **DB** | `id: "home", label: "App home", roles: ["super_admin"]` | `apps/admin_web/app/page.tsx` |
| 446 | Reported questions and comments can be hidden. **DB** | `"question", "comment"]` | `apps/admin_web/app/tabs.tsx` |
| 447 | Details open from the People page. **DB** | `` aria-label={`Details for ${p.full_name}`} `` | `apps/admin_web/app/tabs.tsx` |
| 448 | The app's message can only link to a page in the app or a secure website. | `export function bannerProblem` | `apps/admin_web/lib/tools.ts` |
| 449 | A message cannot be turned on while it is empty. | `Write a title or a message before you turn it on.` | `apps/admin_web/lib/tools.ts` |
| 450 | Six replies the help desk writes most often. | `export const SUPPORT_REPLIES` | `apps/admin_web/lib/tools.ts` |
| 451 | No percentage is shown when there is nothing to compare with. | `return before === 0 ? null` | `apps/admin_web/lib/tools.ts` |

## Checks that keep all of this working

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 452 | 36 new screens are tested on a small phone with large text in dark mode. | `fits a small phone with 1.6x text in dark mode` | `apps/customer_mobile/test/together_test.dart` |
| 453 | Every button on those screens must have a name for screen readers. | `meetsGuideline(labeledTapTargetGuideline)` | `apps/customer_mobile/test/together_test.dart` |
| 454 | The same 36 screens must open on a server without the new features. | `opens on a server without the new features` | `apps/customer_mobile/test/together_test.dart` |
| 455 | The home message and the reasons for picks are tested. | `home: message from the team, picks with a reason` | `apps/customer_mobile/test/together_test.dart` |
| 456 | The feed, likes and voting are tested. | `event page: people going, the feed, likes and a poll vote` | `apps/customer_mobile/test/together_test.dart` |
| 457 | Making a poll is tested, including two identical answers. | `an idea opens filled in and needs two different answers` | `apps/customer_mobile/test/together_test.dart` |
| 458 | Common questions with blanks are tested. | `can\'t be saved with its blanks` | `apps/customer_mobile/test/together_test.dart` |
| 459 | Finding guests at the door is tested. | `guest list: find a name` | `apps/customer_mobile/test/together_test.dart` |
| 460 | Saving Good to know is tested. | `good to know saves what was typed` | `apps/customer_mobile/test/together_test.dart` |
| 461 | Replying to reviews is tested. | `reviews: the one without an answer comes first` | `apps/customer_mobile/test/together_test.dart` |
| 462 | Adding and removing team members is tested. | `the owner adds and removes people, but not themselves` | `apps/customer_mobile/test/together_test.dart` |
| 463 | Saving interests is tested. | `interests are saved together` | `apps/customer_mobile/test/together_test.dart` |
| 464 | Leaving times are tested. | `leave early enough for the doors` | `apps/customer_mobile/test/tools_math_test.dart` |
| 465 | Splits are tested to the paisa. | `settling up leaves everyone having paid the same` | `apps/customer_mobile/test/tools_math_test.dart` |
| 466 | Room sizes and break-even are tested. | `room size, run times and break-even` | `apps/customer_mobile/test/tools_math_test.dart` |
| 467 | Poll shares and ties are tested. | `poll shares and leaders` | `apps/customer_mobile/test/tools_math_test.dart` |
| 468 | Guest list files are tested for harmful formulas. | `guest list files never hold a live formula` | `apps/customer_mobile/test/tools_math_test.dart` |
| 469 | Blanks in templates are tested. | `templates with blanks are caught` | `apps/customer_mobile/test/tools_math_test.dart` |
| 470 | Run sheets past midnight are tested on the website. | `run sheet times wrap around midnight` | `apps/public_web/lib/discover.test.ts` |
| 471 | Room sizes are tested on the website. | `room size never promises more than the floor` | `apps/public_web/lib/discover.test.ts` |
| 472 | Break-even is tested on the website. | `break-even tickets` | `apps/public_web/lib/discover.test.ts` |
| 473 | The growth comparison is tested. | `growth compares the later half of the days with the earlier half` | `apps/admin_web/lib/tools.test.ts` |
| 474 | Harmful links in the home message are tested. | `a banner needs words and a safe link` | `apps/admin_web/lib/tools.test.ts` |
| 475 | Reply templates with blanks are tested. | `reply templates with blanks can't go out as they are` | `apps/admin_web/lib/tools.test.ts` |
| 476 | Both long lists are checked against the code every time something changes. | `"docs/1000-improvements.md"` | `scripts/check-improvements.mjs` |

## Help answers

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 477 | Help answer: What is under Tools for going out? | `"What is under Tools for going out?"` | `packages/content/help.mjs` |
| 478 | Help answer: How do I tell BIGSHOR what I like? | `"How do I tell BIGSHOR what I like?"` | `packages/content/help.mjs` |
| 479 | Help answer: Where do the daily tips come from? | `"Where do the daily tips come from?"` | `packages/content/help.mjs` |
| 480 | Help answer: Are there guides for going out? | `"Are there guides for going out?"` | `packages/content/help.mjs` |
| 481 | Help answer: Can I see my plans as a calendar? | `"Can I see my plans as a calendar?"` | `packages/content/help.mjs` |
| 482 | Help answer: Why was this event suggested to me? | `"Why was this event suggested to me?"` | `packages/content/help.mjs` |
| 483 | Help answer: What happens when I follow an organizer? | `"What happens when I follow an organizer?"` | `packages/content/help.mjs` |
| 484 | Help answer: How do I see more about an organizer? | `"How do I see more about an organizer?"` | `packages/content/help.mjs` |
| 485 | Help answer: What are the city guides? | `"What are the city guides?"` | `packages/content/help.mjs` |
| 486 | Help answer: What should I bring to an event? | `"What should I bring to an event?"` | `packages/content/help.mjs` |
| 487 | Help answer: How does the waiting list work? | `"How does the waiting list work?"` | `packages/content/help.mjs` |
| 488 | Help answer: How do I plan what an evening costs? | `"How do I plan what an evening costs?"` | `packages/content/help.mjs` |
| 489 | Help answer: How do we split costs when several people paid? | `"How do we split costs when several people paid?"` | `packages/content/help.mjs` |
| 490 | Help answer: Which currency are prices in? | `"Which currency are prices in?"` | `packages/content/help.mjs` |
| 491 | Help answer: Do free events need a ticket? | `"Do free events need a ticket?"` | `packages/content/help.mjs` |
| 492 | Help answer: What should I check before I pay? | `"What should I check before I pay?"` | `packages/content/help.mjs` |
| 493 | Help answer: How do I know when to leave home? | `"How do I know when to leave home?"` | `packages/content/help.mjs` |
| 494 | Help answer: Does the packing list remember my ticks? | `"Does the packing list remember my ticks?"` | `packages/content/help.mjs` |
| 495 | Help answer: The scanner can't read my code | `"The scanner can't read my code", ["Turn the brightness ` | `packages/content/help.mjs` |
| 496 | Help answer: Can I open my ticket on two phones? | `"Can I open my ticket on two phones?"` | `packages/content/help.mjs` |
| 497 | Help answer: Where do old tickets go? | `"Where do old tickets go?"` | `packages/content/help.mjs` |
| 498 | Help answer: Can I change my ticket type? | `"Can I change my ticket type?"` | `packages/content/help.mjs` |
| 499 | Help answer: Can a refund go to another account? | `"Can a refund go to another account?"` | `packages/content/help.mjs` |
| 500 | Help answer: The event moved to another day. Can I get my money back? | `"The event moved to another day. Can I get my money back?"` | `packages/content/help.mjs` |
| 501 | Help answer: Why isn't the booking fee refunded when I cancel? | `"Why isn't the booking fee refunded when I cancel?"` | `packages/content/help.mjs` |
| 502 | Help answer: My refund hasn't arrived | `"My refund hasn't arrived"` | `packages/content/help.mjs` |
| 503 | Help answer: Can I react to a message? | `"Can I react to a message?"` | `packages/content/help.mjs` |
| 504 | Help answer: How do I quieten a chat? | `"How do I quieten a chat?"` | `packages/content/help.mjs` |
| 505 | Help answer: How do polls work? | `"How do polls work?"` | `packages/content/help.mjs` |
| 506 | Help answer: Can I like or comment on a post? | `"Can I like or comment on a post?"` | `packages/content/help.mjs` |
| 507 | Help answer: Why is a post always at the top? | `"Why is a post always at the top?"` | `packages/content/help.mjs` |
| 508 | Help answer: What is shown under In common? | `"What is shown under In common?"` | `packages/content/help.mjs` |
| 509 | Help answer: What are conversation cards? | `"What are conversation cards?"` | `packages/content/help.mjs` |
| 510 | Help answer: What's the difference between a review and private feedback? | `"What's the difference between a review and private feedback?"` | `packages/content/help.mjs` |
| 511 | Help answer: Can organizers answer my review? | `"Can organizers answer my review?"` | `packages/content/help.mjs` |
| 512 | Help answer: What can I add under More about you? | `"What can I add under More about you?"` | `packages/content/help.mjs` |
| 513 | Help answer: What is the emergency card? | `"What is the emergency card?"` | `packages/content/help.mjs` |
| 514 | Help answer: What do I do when something goes wrong at an event? | `"What do I do when something goes wrong at an event?"` | `packages/content/help.mjs` |
| 515 | Help answer: Can I get a copy of my data? | `"Can I get a copy of my data?"` | `packages/content/help.mjs` |
| 516 | Help answer: Can I choose which notifications I get? | `"Can I choose which notifications I get?"` | `packages/content/help.mjs` |
| 517 | Help answer: Who can see my statistics? | `"Who can see my statistics?"` | `packages/content/help.mjs` |
| 518 | Help answer: Is a message from BIGSHOR support real? | `"Is a message from BIGSHOR support real?"` | `packages/content/help.mjs` |
| 519 | Help answer: How do I contact BIGSHOR? | `"How do I contact BIGSHOR?"` | `packages/content/help.mjs` |
| 520 | Help answer: What should I write when I contact support? | `"What should I write when I contact support?"` | `packages/content/help.mjs` |
| 521 | Help answer: I have a new phone | `"I have a new phone"` | `packages/content/help.mjs` |
| 522 | Help answer: The app is slow or something looks wrong | `"The app is slow or something looks wrong"` | `packages/content/help.mjs` |
| 523 | Help answer: Where do I see how my event is doing? | `"Where do I see how my event is doing?"` | `packages/content/help.mjs` |
| 524 | Help answer: Can I see and print a guest list? | `"Can I see and print a guest list?"` | `packages/content/help.mjs` |
| 525 | Help answer: How do I run the same event again? | `"How do I run the same event again?"` | `packages/content/help.mjs` |
| 526 | Help answer: How do I add my team? | `"How do I add my team?"` | `packages/content/help.mjs` |
| 527 | Help answer: What goes into Good to know? | `"What goes into Good to know?"` | `packages/content/help.mjs` |
| 528 | Help answer: How do I add common questions to my page? | `"How do I add common questions to my page?"` | `packages/content/help.mjs` |
| 529 | Help answer: How do I ask a poll? | `"How do I ask a poll?"` | `packages/content/help.mjs` |
| 530 | Help answer: How do I reply to a review? | `"How do I reply to a review?"` | `packages/content/help.mjs` |
| 531 | Help answer: How do I pin a post? | `"How do I pin a post?"` | `packages/content/help.mjs` |
| 532 | Help answer: What is the run sheet planner? | `"What is the run sheet planner?"` | `packages/content/help.mjs` |
| 533 | Help answer: How do I plan the budget for an event? | `"How do I plan the budget for an event?"` | `packages/content/help.mjs` |
| 534 | Help answer: How many people fit in my room? | `"How many people fit in my room?"` | `packages/content/help.mjs` |
| 535 | Help answer: Are there checklists for safety and access? | `"Are there checklists for safety and access?"` | `packages/content/help.mjs` |
| 536 | Help answer: Can I make a poster with a QR code? | `"Can I make a poster with a QR code?"` | `packages/content/help.mjs` |
| 537 | Help answer: Can BIGSHOR help me write to venues and speakers? | `"Can BIGSHOR help me write to venues and speakers?"` | `packages/content/help.mjs` |

## Guides to going out

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 538 | Guide: Going to your first event alone. | `"Going to your first event alone"` | `packages/content/going-out.mjs` |
| 539 | Guide: Starting a conversation. | `"Starting a conversation"` | `packages/content/going-out.mjs` |
| 540 | Guide: Leaving a conversation politely. | `"Leaving a conversation politely"` | `packages/content/going-out.mjs` |
| 541 | Guide: Following up so people reply. | `"Following up so people reply"` | `packages/content/going-out.mjs` |
| 542 | Guide: Going as a group without the chaos. | `"Going as a group without the chaos"` | `packages/content/going-out.mjs` |
| 543 | Guide: Meeting people when crowds tire you. | `"Meeting people when crowds tire you"` | `packages/content/going-out.mjs` |
| 544 | Guide: New in a city. | `"New in a city"` | `packages/content/going-out.mjs` |
| 545 | Guide: Good nights out for little money. | `"Good nights out for little money"` | `packages/content/going-out.mjs` |
| 546 | Guide: Phones, photos and manners. | `"Phones, photos and manners"` | `packages/content/going-out.mjs` |
| 547 | Guide: What to wear when you're not sure. | `"What to wear when you're not sure"` | `packages/content/going-out.mjs` |
| 548 | Guide: Eating and drinking at events. | `"Eating and drinking at events"` | `packages/content/going-out.mjs` |
| 549 | Guide: Bringing a child or an older parent. | `"Bringing a child or an older parent"` | `packages/content/going-out.mjs` |
| 550 | Guide: Planning for access needs. | `"Planning for access needs"` | `packages/content/going-out.mjs` |
| 551 | Guide: Getting more from online events. | `"Getting more from online events"` | `packages/content/going-out.mjs` |
| 552 | Guide: Making it a habit. | `"Making it a habit"` | `packages/content/going-out.mjs` |
| 553 | Guide: When an event wasn't good. | `"When an event wasn't good"` | `packages/content/going-out.mjs` |

## What to do if something goes wrong

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 554 | Steps for: I lost my phone. | `"I lost my phone"` | `packages/content/going-out.mjs` |
| 555 | Steps for: My ticket won't open. | `"My ticket won't open"` | `packages/content/going-out.mjs` |
| 556 | Steps for: I'm running late. | `"I'm running late"` | `packages/content/going-out.mjs` |
| 557 | Steps for: The event isn't what the page said. | `"The event isn't what the page said"` | `packages/content/going-out.mjs` |
| 558 | Steps for: I can't find my friend. | `"I can't find my friend"` | `packages/content/going-out.mjs` |
| 559 | Steps for: I feel unwell. | `"I feel unwell"` | `packages/content/going-out.mjs` |
| 560 | Steps for: Someone makes me uncomfortable. | `"Someone makes me uncomfortable"` | `packages/content/going-out.mjs` |
| 561 | Steps for: Someone asks me for money. | `"Someone asks me for money"` | `packages/content/going-out.mjs` |
| 562 | Steps for: I paid but have no ticket. | `"I paid but have no ticket"` | `packages/content/going-out.mjs` |
| 563 | Steps for: The event was cancelled. | `"The event was cancelled"` | `packages/content/going-out.mjs` |
| 564 | Steps for: The weather turns bad. | `"The weather turns bad"` | `packages/content/going-out.mjs` |
| 565 | Steps for: I'm stuck late at night. | `"I'm stuck late at night"` | `packages/content/going-out.mjs` |

## Safety tips

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 566 | Safety tip for before an event: Check the age limit. | `"Check the age limit"` | `packages/content/community.mjs` |
| 567 | Safety tip for before an event: Read the house rules. | `"Read the house rules"` | `packages/content/community.mjs` |
| 568 | Safety tip for before an event: Look at the venue on a map. | `"Look at the venue on a map"` | `packages/content/community.mjs` |
| 569 | Safety tip for before an event: Keep your address private. | `"Keep your address private"` | `packages/content/community.mjs` |
| 570 | Safety tip for before an event: Save the numbers you need. | `"Save the numbers you need"` | `packages/content/community.mjs` |
| 571 | Safety tip for before an event: Check the forecast. | `"Check the forecast"` | `packages/content/community.mjs` |
| 572 | Safety tip for during an event: Keep your bag closed. | `"Keep your bag closed"` | `packages/content/community.mjs` |
| 573 | Safety tip for during an event: Move sideways in a crush. | `"Move sideways in a crush"` | `packages/content/community.mjs` |
| 574 | Safety tip for during an event: Protect your ears. | `"Protect your ears"` | `packages/content/community.mjs` |
| 575 | Safety tip for during an event: Look out for each other. | `"Look out for each other"` | `packages/content/community.mjs` |
| 576 | Safety tip for during an event: Keep your phone locked. | `"Keep your phone locked"` | `packages/content/community.mjs` |
| 577 | Safety tip for during an event: Say no once. | `"Say no once"` | `packages/content/community.mjs` |
| 578 | Safety tip for after an event: Check your seat before you go. | `"Check your seat before you go"` | `packages/content/community.mjs` |
| 579 | Safety tip for after an event: Sit in the back of the cab. | `"Sit in the back of the cab"` | `packages/content/community.mjs` |
| 580 | Safety tip for after an event: Tell someone you're home. | `"Tell someone you're home"` | `packages/content/community.mjs` |
| 581 | Safety tip for after an event: Take time before you meet again. | `"Take time before you meet again"` | `packages/content/community.mjs` |
| 582 | Safety tip for after an event: Look after your ears and feet. | `"Look after your ears and feet"` | `packages/content/community.mjs` |
| 583 | Safety tip for after an event: Don't share the crowd. | `"Don't share the crowd"` | `packages/content/community.mjs` |

## Tips of the day

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 584 | Tip of the day: Hold down a message to react to it, copy it or report it. | `Hold down a message to react` | `packages/content/community.mjs` |
| 585 | Tip of the day: Tap the cover photo on an event page to see it full screen. | `Tap the cover photo on an` | `packages/content/community.mjs` |
| 586 | Tip of the day: Star the sessions you want in an agenda, and My plan shows only those. | `Star the sessions you want` | `packages/content/community.mjs` |
| 587 | Tip of the day: Share a ticket's date with your calendar from the ticket itself. | `Share a ticket's date with` | `packages/content/community.mjs` |
| 588 | Tip of the day: Follow an organizer you liked, and their next event finds you. | `Follow an organizer you liked,` | `packages/content/community.mjs` |
| 589 | Tip of the day: Make a packing list for an event, so you leave nothing at home. | `Make a packing list for an` | `packages/content/community.mjs` |
| 590 | Tip of the day: The door view on your ticket makes the screen bright and the code large. | `The door view on your ticket` | `packages/content/community.mjs` |
| 591 | Tip of the day: Split the cost of a booking with friends from the ticket. | `Split the cost of a booking` | `packages/content/community.mjs` |
| 592 | Tip of the day: Save a search in Explore, and run it again with one tap. | `Save a search in Explore,` | `packages/content/community.mjs` |
| 593 | Tip of the day: Your BIGSHOR code swaps profiles without typing anything. | `Your BIGSHOR code swaps profiles` | `packages/content/community.mjs` |
| 594 | Tip of the day: Write a private note on someone's profile, so you remember where you met. | `Write a private note on someone's` | `packages/content/community.mjs` |
| 595 | Tip of the day: Use conversation cards when the table goes quiet. | `Use conversation cards when` | `packages/content/community.mjs` |
| 596 | Tip of the day: Work out when to leave with the travel planner in Tools for going out. | `Work out when to leave with` | `packages/content/community.mjs` |
| 597 | Tip of the day: Going alone? Open the People tab and see who else chose to be seen. | `Going alone? Open the People` | `packages/content/community.mjs` |
| 598 | Tip of the day: Turn on data saver in Settings when you're travelling. | `Turn on data saver in Settings` | `packages/content/community.mjs` |
| 599 | Tip of the day: Fill in your emergency card. It stays on your phone and opens offline. | `Fill in your emergency card.` | `packages/content/community.mjs` |
| 600 | Tip of the day: Choose your interests, and Home suggests events that fit them. | `Choose your interests, and` | `packages/content/community.mjs` |
| 601 | Tip of the day: Reviews help small organizers more than anything else you can do. | `Reviews help small organizers` | `packages/content/community.mjs` |
| 602 | Tip of the day: Ask the organizer a question on the event page. Everyone sees the answer. | `Ask the organizer a question` | `packages/content/community.mjs` |
| 603 | Tip of the day: Make text larger in Settings, on top of what your phone already does. | `Make text larger in Settings,` | `packages/content/community.mjs` |

## City guides

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 604 | City guide for Ahmedabad: getting around and the weather. | `"Ahmedabad"` | `packages/content/guides.mjs` |
| 605 | City guide for Surat: getting around and the weather. | `"Surat"` | `packages/content/guides.mjs` |
| 606 | City guide for Vadodara: getting around and the weather. | `"Vadodara"` | `packages/content/guides.mjs` |
| 607 | City guide for Lucknow: getting around and the weather. | `"Lucknow"` | `packages/content/guides.mjs` |
| 608 | City guide for Kanpur: getting around and the weather. | `"Kanpur"` | `packages/content/guides.mjs` |
| 609 | City guide for Indore: getting around and the weather. | `"Indore"` | `packages/content/guides.mjs` |
| 610 | City guide for Bhopal: getting around and the weather. | `"Bhopal"` | `packages/content/guides.mjs` |
| 611 | City guide for Nagpur: getting around and the weather. | `"Nagpur"` | `packages/content/guides.mjs` |
| 612 | City guide for Nashik: getting around and the weather. | `"Nashik"` | `packages/content/guides.mjs` |
| 613 | City guide for Goa: getting around and the weather. | `"Goa"` | `packages/content/guides.mjs` |
| 614 | City guide for Kochi: getting around and the weather. | `"Kochi"` | `packages/content/guides.mjs` |
| 615 | City guide for Thiruvananthapuram: getting around and the weather. | `"Thiruvananthapuram"` | `packages/content/guides.mjs` |
| 616 | City guide for Kozhikode: getting around and the weather. | `"Kozhikode"` | `packages/content/guides.mjs` |
| 617 | City guide for Coimbatore: getting around and the weather. | `"Coimbatore"` | `packages/content/guides.mjs` |
| 618 | City guide for Madurai: getting around and the weather. | `"Madurai"` | `packages/content/guides.mjs` |
| 619 | City guide for Mysuru: getting around and the weather. | `"Mysuru"` | `packages/content/guides.mjs` |
| 620 | City guide for Mangaluru: getting around and the weather. | `"Mangaluru"` | `packages/content/guides.mjs` |
| 621 | City guide for Visakhapatnam: getting around and the weather. | `"Visakhapatnam"` | `packages/content/guides.mjs` |
| 622 | City guide for Vijayawada: getting around and the weather. | `"Vijayawada"` | `packages/content/guides.mjs` |
| 623 | City guide for Bhubaneswar: getting around and the weather. | `"Bhubaneswar"` | `packages/content/guides.mjs` |
| 624 | City guide for Patna: getting around and the weather. | `"Patna"` | `packages/content/guides.mjs` |
| 625 | City guide for Ranchi: getting around and the weather. | `"Ranchi"` | `packages/content/guides.mjs` |
| 626 | City guide for Guwahati: getting around and the weather. | `"Guwahati"` | `packages/content/guides.mjs` |
| 627 | City guide for Shillong: getting around and the weather. | `"Shillong"` | `packages/content/guides.mjs` |
| 628 | City guide for Chandigarh: getting around and the weather. | `"Chandigarh"` | `packages/content/guides.mjs` |
| 629 | City guide for Amritsar: getting around and the weather. | `"Amritsar"` | `packages/content/guides.mjs` |
| 630 | City guide for Ludhiana: getting around and the weather. | `"Ludhiana"` | `packages/content/guides.mjs` |
| 631 | City guide for Dehradun: getting around and the weather. | `"Dehradun"` | `packages/content/guides.mjs` |
| 632 | City guide for Udaipur: getting around and the weather. | `"Udaipur"` | `packages/content/guides.mjs` |
| 633 | City guide for Jodhpur: getting around and the weather. | `"Jodhpur"` | `packages/content/guides.mjs` |
| 634 | City guide for Gurugram: getting around and the weather. | `"Gurugram"` | `packages/content/guides.mjs` |
| 635 | City guide for Noida: getting around and the weather. | `"Noida"` | `packages/content/guides.mjs` |

## Packing lists

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 636 | Packing list: Concert, 6 things. | `"Concert"` | `packages/content/going-out.mjs` |
| 637 | Packing list: Comedy night, 4 things. | `"Comedy night"` | `packages/content/going-out.mjs` |
| 638 | Packing list: Business event, 6 things. | `"Business event"` | `packages/content/going-out.mjs` |
| 639 | Packing list: Workshop, 6 things. | `"Workshop"` | `packages/content/going-out.mjs` |
| 640 | Packing list: Meetup, 4 things. | `"Meetup"` | `packages/content/going-out.mjs` |
| 641 | Packing list: Sports, 7 things. | `"Sports"` | `packages/content/going-out.mjs` |
| 642 | Packing list: Trek or outdoor day, 10 things. | `"Trek or outdoor day"` | `packages/content/going-out.mjs` |
| 643 | Packing list: Exhibition, 5 things. | `"Exhibition"` | `packages/content/going-out.mjs` |
| 644 | Packing list: Tech event or hackathon, 7 things. | `"Tech event or hackathon"` | `packages/content/going-out.mjs` |
| 645 | Packing list: Food event, 6 things. | `"Food event"` | `packages/content/going-out.mjs` |
| 646 | Packing list: Theatre or dance, 4 things. | `"Theatre or dance"` | `packages/content/going-out.mjs` |
| 647 | Packing list: Yoga or wellness, 5 things. | `"Yoga or wellness"` | `packages/content/going-out.mjs` |
| 648 | Packing list: Festival, 10 things. | `"Festival"` | `packages/content/going-out.mjs` |
| 649 | Packing list: Book talk, 5 things. | `"Book talk"` | `packages/content/going-out.mjs` |

## Good manners

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 650 | Good manners for concerts. | `"Let shorter people stand in front of you. You lose nothing and they gain the show."` | `packages/content/going-out.mjs` |
| 651 | Good manners for comedy. | `"Don't shout out. The comic has done the joke before, and it's better with their ending."` | `packages/content/going-out.mjs` |
| 652 | Good manners for business. | `"Don't look over someone's shoulder for a better conversation. They always notice."` | `packages/content/going-out.mjs` |
| 653 | Good manners for workshops. | `"Finish your piece before you help your neighbour, unless they ask."` | `packages/content/going-out.mjs` |
| 654 | Good manners for meetups. | `"Leave a gap in the circle, so someone new can step in."` | `packages/content/going-out.mjs` |
| 655 | Good manners for sports. | `"Turn up if you said you would. A team of four can't play five-a-side."` | `packages/content/going-out.mjs` |
| 656 | Good manners for outdoors. | `"Carry back everything you carried in, and keep your music in your headphones."` | `packages/content/going-out.mjs` |
| 657 | Good manners for exhibitions. | `"Step back after you've read the label, so others can too."` | `packages/content/going-out.mjs` |
| 658 | Good manners for technology. | `"Ask questions, not speeches. If it starts with \"more of a comment\", save it for the tea break."` | `packages/content/going-out.mjs` |
| 659 | Good manners for food and drink. | `"Ask before you photograph the cook. They're working."` | `packages/content/going-out.mjs` |
| 660 | Good manners for theatre and dance. | `"Unwrap the sweet before the lights go down."` | `packages/content/going-out.mjs` |
| 661 | Good manners for health and wellness. | `"Leave your phone outside the room, and leave quietly if you have to go early."` | `packages/content/going-out.mjs` |
| 662 | Good manners for festivals. | `"Keep moving at the exits and entrances. Stop where there's space."` | `packages/content/going-out.mjs` |
| 663 | Good manners for books and talks. | `"One question each. The people behind you came with theirs."` | `packages/content/going-out.mjs` |

## Words explained

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 664 | The word "Agenda" explained. | `"Agenda"` | `packages/content/guides.mjs` |
| 665 | The word "Announcement" explained. | `"Announcement"` | `packages/content/guides.mjs` |
| 666 | The word "Cover picture" explained. | `"Cover picture"` | `packages/content/guides.mjs` |
| 667 | The word "Doors" explained. | `"Doors"` | `packages/content/guides.mjs` |
| 668 | The word "Encore" explained. | `"Encore"` | `packages/content/guides.mjs` |
| 669 | The word "Event feed" explained. | `"Event feed"` | `packages/content/guides.mjs` |
| 670 | The word "Featured" explained. | `"Featured"` | `packages/content/guides.mjs` |
| 671 | The word "Green room" explained. | `"Green room"` | `packages/content/guides.mjs` |
| 672 | The word "Hackathon" explained. | `"Hackathon"` | `packages/content/guides.mjs` |
| 673 | The word "Headliner" explained. | `"Headliner"` | `packages/content/guides.mjs` |
| 674 | The word "Home city" explained. | `"Home city"` | `packages/content/guides.mjs` |
| 675 | The word "House rules" explained. | `"House rules"` | `packages/content/guides.mjs` |
| 676 | The word "Hybrid event" explained. | `"Hybrid event"` | `packages/content/guides.mjs` |
| 677 | The word "Interests" explained. | `"Interests"` | `packages/content/guides.mjs` |
| 678 | The word "Join link" explained. | `"Join link"` | `packages/content/guides.mjs` |
| 679 | The word "Keynote" explained. | `"Keynote"` | `packages/content/guides.mjs` |
| 680 | The word "Last entry" explained. | `"Last entry"` | `packages/content/guides.mjs` |
| 681 | The word "Lineup" explained. | `"Lineup"` | `packages/content/guides.mjs` |
| 682 | The word "Mixer" explained. | `"Mixer"` | `packages/content/guides.mjs` |
| 683 | The word "No-show" explained. | `"No-show"` | `packages/content/guides.mjs` |
| 684 | The word "Open mic" explained. | `"Open mic"` | `packages/content/guides.mjs` |
| 685 | The word "Order" explained. | `"Order"` | `packages/content/guides.mjs` |
| 686 | The word "Organizer reply" explained. | `"Organizer reply"` | `packages/content/guides.mjs` |
| 687 | The word "Panel" explained. | `"Panel"` | `packages/content/guides.mjs` |
| 688 | The word "Pinned post" explained. | `"Pinned post"` | `packages/content/guides.mjs` |
| 689 | The word "Poll" explained. | `"Poll"` | `packages/content/guides.mjs` |
| 690 | The word "Private feedback" explained. | `"Private feedback"` | `packages/content/guides.mjs` |
| 691 | The word "Quiet chat" explained. | `"Quiet chat"` | `packages/content/guides.mjs` |
| 692 | The word "RSVP" explained. | `"RSVP"` | `packages/content/guides.mjs` |
| 693 | The word "Run sheet" explained. | `"Run sheet"` | `packages/content/guides.mjs` |
| 694 | The word "Seated" explained. | `"Seated"` | `packages/content/guides.mjs` |
| 695 | The word "Slot" explained. | `"Slot"` | `packages/content/guides.mjs` |
| 696 | The word "Sold out" explained. | `"Sold out"` | `packages/content/guides.mjs` |
| 697 | The word "Sound check" explained. | `"Sound check"` | `packages/content/guides.mjs` |
| 698 | The word "Support act" explained. | `"Support act"` | `packages/content/guides.mjs` |
| 699 | The word "Unconference" explained. | `"Unconference"` | `packages/content/guides.mjs` |
| 700 | The word "Venue" explained. | `"Venue"` | `packages/content/guides.mjs` |
| 701 | The word "Waiting list" explained. | `"Waiting list"` | `packages/content/guides.mjs` |
| 702 | The word "Walk-in" explained. | `"Walk-in"` | `packages/content/guides.mjs` |

## Conversation cards

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 703 | Question: What's the best thing you've eaten this month? | `What's the best thing you've` | `packages/content/going-out.mjs` |
| 704 | Question: Which song could you listen to on repeat? | `Which song could you listen` | `packages/content/going-out.mjs` |
| 705 | Question: What was your first job? | `What was your first job?` | `packages/content/going-out.mjs` |
| 706 | Question: What do you always have in your bag? | `What do you always have in` | `packages/content/going-out.mjs` |
| 707 | Question: Tea or coffee, and how do you make it? | `Tea or coffee, and how do` | `packages/content/going-out.mjs` |
| 708 | Question: Which city would you move to tomorrow? | `Which city would you move` | `packages/content/going-out.mjs` |
| 709 | Question: What's a small thing that makes your day better? | `What's a small thing that` | `packages/content/going-out.mjs` |
| 710 | Question: What did you want to be when you were ten? | `What did you want to be when` | `packages/content/going-out.mjs` |
| 711 | Question: Which film have you seen the most times? | `Which film have you seen` | `packages/content/going-out.mjs` |
| 712 | Question: What's your go-to order at a dhaba? | `What's your go-to order at` | `packages/content/going-out.mjs` |
| 713 | Question: Morning person or night owl? | `Morning person or night owl?` | `packages/content/going-out.mjs` |
| 714 | Question: What's the last photo you took? | `What's the last photo you` | `packages/content/going-out.mjs` |
| 715 | Question: What do you know a lot about that few people ask you? | `What do you know a lot about` | `packages/content/going-out.mjs` |
| 716 | Question: What have you changed your mind about? | `What have you changed your` | `packages/content/going-out.mjs` |
| 717 | Question: Who taught you something you still use? | `Who taught you something` | `packages/content/going-out.mjs` |
| 718 | Question: What's a skill you'd like to learn this year? | `What's a skill you'd like` | `packages/content/going-out.mjs` |
| 719 | Question: Which book or show do you keep recommending? | `Which book or show do you` | `packages/content/going-out.mjs` |
| 720 | Question: What does a perfect Sunday look like? | `What does a perfect Sunday` | `packages/content/going-out.mjs` |
| 721 | Question: What would you do with a free month? | `What would you do with a` | `packages/content/going-out.mjs` |
| 722 | Question: What's something your hometown does better than anywhere? | `What's something your hometown` | `packages/content/going-out.mjs` |
| 723 | Question: What's the best advice you've ignored? | `What's the best advice you've` | `packages/content/going-out.mjs` |
| 724 | Question: Which question do you wish people asked you? | `Which question do you wish` | `packages/content/going-out.mjs` |
| 725 | Question: What are you proud of that isn't on your CV? | `What are you proud of that` | `packages/content/going-out.mjs` |
| 726 | Question: What's something ordinary that you find beautiful? | `What's something ordinary` | `packages/content/going-out.mjs` |
| 727 | Question: What are you working on that you're excited about? | `What are you working on that` | `packages/content/going-out.mjs` |
| 728 | Question: What does a good day at work look like for you? | `What does a good day at work` | `packages/content/going-out.mjs` |
| 729 | Question: What did you think your job would be like? | `What did you think your job` | `packages/content/going-out.mjs` |
| 730 | Question: Which tool could you not work without? | `Which tool could you not` | `packages/content/going-out.mjs` |
| 731 | Question: What's a problem you'd pay someone to solve? | `What's a problem you'd pay` | `packages/content/going-out.mjs` |
| 732 | Question: Who do you learn from in your field? | `Who do you learn from in` | `packages/content/going-out.mjs` |
| 733 | Question: What do people get wrong about your work? | `What do people get wrong` | `packages/content/going-out.mjs` |
| 734 | Question: What was your best mistake? | `What was your best mistake?` | `packages/content/going-out.mjs` |
| 735 | Question: How did you end up doing this? | `How did you end up doing` | `packages/content/going-out.mjs` |
| 736 | Question: What would help you most right now? | `What would help you most` | `packages/content/going-out.mjs` |
| 737 | Question: What would you tell someone starting out? | `What would you tell someone` | `packages/content/going-out.mjs` |
| 738 | Question: Which project would you do again for free? | `Which project would you do` | `packages/content/going-out.mjs` |
| 739 | Question: What's the best live show you've been to? | `What's the best live show` | `packages/content/going-out.mjs` |
| 740 | Question: How did you hear about this one? | `How did you hear about this` | `packages/content/going-out.mjs` |
| 741 | Question: What kind of event should exist but doesn't? | `What kind of event should` | `packages/content/going-out.mjs` |
| 742 | Question: Do you plan your evenings or decide on the day? | `Do you plan your evenings` | `packages/content/going-out.mjs` |
| 743 | Question: Who would you bring to the next one? | `Who would you bring to the` | `packages/content/going-out.mjs` |
| 744 | Question: What makes you leave an event early? | `What makes you leave an event` | `packages/content/going-out.mjs` |
| 745 | Question: Front row or back of the room? | `Front row or back of the` | `packages/content/going-out.mjs` |
| 746 | Question: What's the furthest you've travelled for an event? | `What's the furthest you've` | `packages/content/going-out.mjs` |
| 747 | Question: Which event surprised you? | `Which event surprised you?` | `packages/content/going-out.mjs` |
| 748 | Question: If you ran an event, what would it be? | `If you ran an event, what` | `packages/content/going-out.mjs` |
| 749 | Question: What's the best thing that happened to you because you showed up? | `What's the best thing that` | `packages/content/going-out.mjs` |
| 750 | Question: What did you notice when you walked in? | `What did you notice when` | `packages/content/going-out.mjs` |
| 751 | Question: What should people know about working with you? | `What should people know about` | `packages/content/going-out.mjs` |
| 752 | Question: How do you like to be thanked? | `How do you like to be thanked?` | `packages/content/going-out.mjs` |
| 753 | Question: When do you do your best thinking? | `When do you do your best` | `packages/content/going-out.mjs` |
| 754 | Question: What's one thing we should stop doing? | `What's one thing we should` | `packages/content/going-out.mjs` |
| 755 | Question: What are you good at that this team doesn't know? | `What are you good at that` | `packages/content/going-out.mjs` |
| 756 | Question: What helps you when you're stuck? | `What helps you when you're` | `packages/content/going-out.mjs` |
| 757 | Question: Which meeting would you delete? | `Which meeting would you delete?` | `packages/content/going-out.mjs` |
| 758 | Question: What does a good weekend do for you? | `What does a good weekend` | `packages/content/going-out.mjs` |
| 759 | Question: What have you learned from someone in this room? | `What have you learned from` | `packages/content/going-out.mjs` |
| 760 | Question: What would make next month better? | `What would make next month` | `packages/content/going-out.mjs` |
| 761 | Question: What's your favourite way to get feedback? | `What's your favourite way` | `packages/content/going-out.mjs` |
| 762 | Question: What are you looking forward to? | `What are you looking forward` | `packages/content/going-out.mjs` |

## Openers for a chat

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 763 | Opener: What should a first-timer know? | `What should a first-timer` | `packages/content/community.mjs` |
| 764 | Opener: Is anyone sharing a cab from the station? | `Is anyone sharing a cab from` | `packages/content/community.mjs` |
| 765 | Opener: What are you wearing? | `What are you wearing?` | `packages/content/community.mjs` |
| 766 | Opener: I'm coming on my own. Who else is? | `I'm coming on my own. Who` | `packages/content/community.mjs` |
| 767 | Opener: Which session will you not miss? | `Which session will you not` | `packages/content/community.mjs` |
| 768 | Opener: Where are you sitting? | `Where are you sitting?` | `packages/content/community.mjs` |
| 769 | Opener: What did you think of that last part? | `What did you think of that` | `packages/content/community.mjs` |
| 770 | Opener: Shall we get some water? | `Shall we get some water?` | `packages/content/community.mjs` |
| 771 | Opener: Is this your kind of thing, or did a friend bring you? | `Is this your kind of thing,` | `packages/content/community.mjs` |
| 772 | Opener: Which speaker should I talk to? | `Which speaker should I talk` | `packages/content/community.mjs` |
| 773 | Opener: Did you get home safely? | `Did you get home safely?` | `packages/content/community.mjs` |
| 774 | Opener: What will you do differently after today? | `What will you do differently` | `packages/content/community.mjs` |
| 775 | Opener: Here are the photos I took. | `Here are the photos I took.` | `packages/content/community.mjs` |
| 776 | Opener: Which part would you tell a friend about? | `Which part would you tell` | `packages/content/community.mjs` |
| 777 | Opener: Shall we go to the next one together? | `Shall we go to the next one` | `packages/content/community.mjs` |
| 778 | Opener: What are you listening to these days? | `What are you listening to` | `packages/content/community.mjs` |
| 779 | Opener: How did you get into what you do? | `How did you get into what` | `packages/content/community.mjs` |
| 780 | Opener: I saw you're going to the same event. Shall we meet at the entrance? | `I saw you're going to the` | `packages/content/community.mjs` |
| 781 | Opener: Do you know a good place to work from near you? | `Do you know a good place` | `packages/content/community.mjs` |

## Quick replies in chats

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 782 | Quick reply: I'll be there in 5 minutes. | `I'll be there in 5 minutes.` | `packages/content/community.mjs` |
| 783 | Quick reply: I'm near the stage. | `I'm near the stage.` | `packages/content/community.mjs` |
| 784 | Quick reply: Which gate are you at? | `Which gate are you at?` | `packages/content/community.mjs` |
| 785 | Quick reply: Can't make it, sorry! | `Can't make it, sorry!` | `packages/content/community.mjs` |
| 786 | Quick reply: Yes, I'd love to. | `Yes, I'd love to.` | `packages/content/community.mjs` |
| 787 | Quick reply: Let me check and tell you. | `Let me check and tell you.` | `packages/content/community.mjs` |
| 788 | Quick reply: Which row are you in? | `Which row are you in?` | `packages/content/community.mjs` |
| 789 | Quick reply: Good night, get home safe. | `Good night, get home safe.` | `packages/content/community.mjs` |
| 790 | Quick reply: Congratulations! | `Congratulations!` | `packages/content/community.mjs` |
| 791 | Quick reply: Happy birthday! | `Happy birthday!` | `packages/content/community.mjs` |

## Ideas for a post

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 792 | Post idea: Hi, I'm new here. Say hello if you see me! | `Hi, I'm new here. Say hello` | `packages/content/community.mjs` |
| 793 | Post idea: Travelling from [area]. Anyone want to share a cab? | `Travelling from [area]. Anyone` | `packages/content/community.mjs` |
| 794 | Post idea: What are you looking forward to most? | `What are you looking forward` | `packages/content/community.mjs` |
| 795 | Post idea: First time at this venue. Any tips? | `First time at this venue.` | `packages/content/community.mjs` |
| 796 | Post idea: Looking for two people to make a team. | `Looking for two people to` | `packages/content/community.mjs` |
| 797 | Post idea: I have a question for people who came last time. | `I have a question for people` | `packages/content/community.mjs` |
| 798 | Post idea: Best place to eat nearby? | `Best place to eat nearby?` | `packages/content/community.mjs` |
| 799 | Post idea: Here's a photo from today. | `Here's a photo from today.` | `packages/content/community.mjs` |
| 800 | Post idea: Found something at the venue. Is it yours? | `Found something at the venue.` | `packages/content/community.mjs` |
| 801 | Post idea: Thank you to the organizers. That was a good evening. | `Thank you to the organizers.` | `packages/content/community.mjs` |

## Ideas for a profile headline

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 802 | Headline idea: Nurse on weekdays, dancer on weekends | `Nurse on weekdays, dancer` | `packages/content/community.mjs` |
| 803 | Headline idea: Architect who sketches on napkins | `Architect who sketches on` | `packages/content/community.mjs` |
| 804 | Headline idea: Backend developer, front-row fan | `Backend developer, front-row` | `packages/content/community.mjs` |
| 805 | Headline idea: Trying every filter coffee in the city | `Trying every filter coffee` | `packages/content/community.mjs` |
| 806 | Headline idea: Baker who gives away the first batch | `Baker who gives away the` | `packages/content/community.mjs` |
| 807 | Headline idea: Reads more than is healthy | `Reads more than is healthy` | `packages/content/community.mjs` |
| 808 | Headline idea: Runs a small shop, dreams of a big one | `Runs a small shop, dreams` | `packages/content/community.mjs` |
| 809 | Headline idea: Looking for a badminton partner | `Looking for a badminton partner` | `packages/content/community.mjs` |
| 810 | Headline idea: Photographer of ordinary things | `Photographer of ordinary` | `packages/content/community.mjs` |
| 811 | Headline idea: Retired, and busier than ever | `Retired, and busier than` | `packages/content/community.mjs` |
| 812 | Headline idea: Learning Kannada, one auto ride at a time | `Learning Kannada, one auto` | `packages/content/community.mjs` |
| 813 | Headline idea: Volunteer, organizer, tea drinker | `Volunteer, organizer, tea` | `packages/content/community.mjs` |

## Prompts for a profile text

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 814 | Prompt: What did you move here for? | `What did you move here for?` | `packages/content/community.mjs` |
| 815 | Prompt: What are you better at than you admit? | `What are you better at than` | `packages/content/community.mjs` |
| 816 | Prompt: Which three places in your city do you love? | `Which three places in your` | `packages/content/community.mjs` |
| 817 | Prompt: What would you like help with? | `What would you like help` | `packages/content/community.mjs` |
| 818 | Prompt: How do your friends describe you? | `How do your friends describe` | `packages/content/community.mjs` |
| 819 | Prompt: What are you looking for right now? | `What are you looking for` | `packages/content/community.mjs` |
| 820 | Prompt: What did you do last weekend? | `What did you do last weekend?` | `packages/content/community.mjs` |
| 821 | Prompt: What do you collect, fix, grow or cook? | `What do you collect, fix,` | `packages/content/community.mjs` |

## Guides for hosts

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 822 | Host guide: Find your first fifty guests. | `"Find your first fifty guests"` | `packages/content/organizer.mjs` |
| 823 | Host guide: Choose a venue. | `"Choose a venue"` | `packages/content/organizer.mjs` |
| 824 | Host guide: Choose a date. | `"Choose a date"` | `packages/content/organizer.mjs` |
| 825 | Host guide: Look after your speakers. | `"Look after your speakers"` | `packages/content/organizer.mjs` |
| 826 | Host guide: Get good questions from the audience. | `"Get good questions from the audience"` | `packages/content/organizer.mjs` |
| 827 | Host guide: Get more reviews. | `"Get more reviews"` | `packages/content/organizer.mjs` |
| 828 | Host guide: Answer a bad review. | `"Answer a bad review"` | `packages/content/organizer.mjs` |
| 829 | Host guide: Use promo codes well. | `"Use promo codes well"` | `packages/content/organizer.mjs` |
| 830 | Host guide: Read your numbers. | `"Read your numbers"` | `packages/content/organizer.mjs` |
| 831 | Host guide: Use polls and the feed. | `"Use polls and the feed"` | `packages/content/organizer.mjs` |
| 832 | Host guide: Share the work. | `"Share the work"` | `packages/content/organizer.mjs` |
| 833 | Host guide: Set a budget that holds. | `"Set a budget that holds"` | `packages/content/organizer.mjs` |
| 834 | Host guide: Paid or free? | `"Paid or free?"` | `packages/content/organizer.mjs` |
| 835 | Host guide: Run a good online event. | `"Run a good online event"` | `packages/content/organizer.mjs` |
| 836 | Host guide: Turn one event into a series. | `"Turn one event into a series"` | `packages/content/organizer.mjs` |
| 837 | Host guide: Photos that sell the next event. | `"Photos that sell the next event"` | `packages/content/organizer.mjs` |
| 838 | Host guide: Handle a full house. | `"Handle a full house"` | `packages/content/organizer.mjs` |
| 839 | Host guide: Cancel in a way people respect. | `"Cancel in a way people respect"` | `packages/content/organizer.mjs` |

## Checklist for hosts

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 840 | Checklist step: Search for the name you want, so you don't share it with another event. | `"Search for the name you want, so you don't share it with another event"` | `packages/content/organizer.mjs` |
| 841 | Checklist step: Talk to five people who might come, before you plan anything else. | `"Talk to five people who might come, before you plan anything else"` | `packages/content/organizer.mjs` |
| 842 | Checklist step: Get the venue booking in writing, with what happens if either side cancels. | `"Get the venue booking in writing, with what happens if either side cancels"` | `packages/content/organizer.mjs` |
| 843 | Checklist step: Decide on two or three ticket types and what each one includes. | `"Decide on two or three ticket types and what each one includes"` | `packages/content/organizer.mjs` |
| 844 | Checklist step: Write to possible partners with one clear offer. | `"Write to possible partners with one clear offer"` | `packages/content/organizer.mjs` |
| 845 | Checklist step: Collect photos you're allowed to use for the page and posts. | `"Collect photos you're allowed to use for the page and posts"` | `packages/content/organizer.mjs` |
| 846 | Checklist step: Answer the questions people always ask on the event page. | `"Answer the questions people always ask on the event page"` | `packages/content/organizer.mjs` |
| 847 | Checklist step: Tell five groups your guests already belong to. | `"Tell five groups your guests already belong to"` | `packages/content/organizer.mjs` |
| 848 | Checklist step: Write the run sheet, minute by minute. | `"Write the run sheet, minute by minute"` | `packages/content/organizer.mjs` |
| 849 | Checklist step: Look at sales. Change the message before you change the price. | `"Look at sales. Change the message before you change the price"` | `packages/content/organizer.mjs` |
| 850 | Checklist step: Decide what happens if the speaker, the power or the weather fails. | `"Decide what happens if the speaker, the power or the weather fails"` | `packages/content/organizer.mjs` |
| 851 | Checklist step: Give every helper a job, a time and a break. | `"Give every helper a job, a time and a break"` | `packages/content/organizer.mjs` |
| 852 | Checklist step: Prepare name tags with the first name large. | `"Prepare name tags with the first name large"` | `packages/content/organizer.mjs` |
| 853 | Checklist step: Send allergies and food choices to the kitchen. | `"Send allergies and food choices to the kitchen"` | `packages/content/organizer.mjs` |
| 854 | Checklist step: Pay deposits that are due, and keep the receipts together. | `"Pay deposits that are due, and keep the receipts together"` | `packages/content/organizer.mjs` |
| 855 | Checklist step: Tell the venue and the kitchen how many people you expect. | `"Tell the venue and the kitchen how many people you expect"` | `packages/content/organizer.mjs` |
| 856 | Checklist step: Ask a quick poll in the feed, so people start talking. | `"Ask a quick poll in the feed, so people start talking"` | `packages/content/organizer.mjs` |
| 857 | Checklist step: Print the guest list and the run sheet, in case the phones fail. | `"Print the guest list and the run sheet, in case the phones fail"` | `packages/content/organizer.mjs` |
| 858 | Checklist step: Test every microphone with someone standing at the back. | `"Test every microphone with someone standing at the back"` | `packages/content/organizer.mjs` |
| 859 | Checklist step: Walk up to three people who are standing alone. | `"Walk up to three people who are standing alone"` | `packages/content/organizer.mjs` |
| 860 | Checklist step: Count empty seats twenty minutes in, to learn how many people didn't come. | `"Count empty seats twenty minutes in, to learn how many people didn't come"` | `packages/content/organizer.mjs` |
| 861 | Checklist step: Post a photo of lost items in the feed. | `"Post a photo of lost items in the feed"` | `packages/content/organizer.mjs` |
| 862 | Checklist step: Reply to every review, starting with the unhappy ones. | `"Reply to every review, starting with the unhappy ones"` | `packages/content/organizer.mjs` |
| 863 | Checklist step: Send partners the numbers you promised them. | `"Send partners the numbers you promised them"` | `packages/content/organizer.mjs` |

## Safety, access and welcome checks

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 864 | Check: Exits are open, lit and not blocked by chairs or equipment. | `Exits are open, lit and not` | `packages/content/hosting.mjs` |
| 865 | Check: Fire extinguishers are where the plan says, and in date. | `Fire extinguishers are where` | `packages/content/hosting.mjs` |
| 866 | Check: Everyone on the team knows who decides to stop the event. | `Everyone on the team knows` | `packages/content/hosting.mjs` |
| 867 | Check: The number of people allowed in the room is written down and counted. | `The number of people allowed` | `packages/content/hosting.mjs` |
| 868 | Check: Cables are taped down or run overhead. | `Cables are taped down or` | `packages/content/hosting.mjs` |
| 869 | Check: Someone with first-aid training is there from doors to close. | `Someone with first-aid training` | `packages/content/hosting.mjs` |
| 870 | Check: The nearest hospital and the way there are known. | `The nearest hospital and` | `packages/content/hosting.mjs` |
| 871 | Check: There is a plan for rain, heat and power cuts. | `There is a plan for rain,` | `packages/content/hosting.mjs` |
| 872 | Check: Drinking water is free and easy to find. | `Drinking water is free and` | `packages/content/hosting.mjs` |
| 873 | Check: The stage, lights and speakers were checked by the person who put them up. | `The stage, lights and speakers` | `packages/content/hosting.mjs` |
| 874 | Check: There is a quiet place for someone who feels unwell. | `There is a quiet place for` | `packages/content/hosting.mjs` |
| 875 | Check: The team has one place to write down anything that goes wrong. | `The team has one place to` | `packages/content/hosting.mjs` |
| 876 | Check: The way out to the road is lit after dark. | `The way out to the road is` | `packages/content/hosting.mjs` |
| 877 | Check: People can leave without passing through the crowd coming in. | `People can leave without` | `packages/content/hosting.mjs` |
| 878 | Check: There is a step-free way in, and a sign that shows it. | `There is a step-free way` | `packages/content/hosting.mjs` |
| 879 | Check: Somebody checked that the lift works today. | `Somebody checked that the` | `packages/content/hosting.mjs` |
| 880 | Check: There are seats for people who can't stand. | `There are seats for people` | `packages/content/hosting.mjs` |
| 881 | Check: There is space for a wheelchair with a friend beside it. | `There is space for a wheelchair` | `packages/content/hosting.mjs` |
| 882 | Check: There is an accessible toilet, and it isn't used for storage. | `There is an accessible toilet,` | `packages/content/hosting.mjs` |
| 883 | Check: The event page says how loud, bright and crowded it gets. | `The event page says how loud,` | `packages/content/hosting.mjs` |
| 884 | Check: Speakers use a microphone, even in a small room. | `Speakers use a microphone,` | `packages/content/hosting.mjs` |
| 885 | Check: Slides are read out, not just shown. | `Slides are read out, not` | `packages/content/hosting.mjs` |
| 886 | Check: Text on signs can be read from three metres. | `Text on signs can be read` | `packages/content/hosting.mjs` |
| 887 | Check: Helpers know that a guide dog or a carer comes in too. | `Helpers know that a guide` | `packages/content/hosting.mjs` |
| 888 | Check: There is a number to call about access before the day. | `There is a number to call` | `packages/content/hosting.mjs` |
| 889 | Check: Tickets are on phones, not on paper. | `Tickets are on phones, not` | `packages/content/hosting.mjs` |
| 890 | Check: People are told to bring a bottle, and there's a place to fill it. | `People are told to bring` | `packages/content/hosting.mjs` |
| 891 | Check: Food is ordered for the people who will come, not for every ticket. | `Food is ordered for the people` | `packages/content/hosting.mjs` |
| 892 | Check: There is a plan for leftover food. | `There is a plan for leftover` | `packages/content/hosting.mjs` |
| 893 | Check: Signs have no date on them, so they can be used again. | `Signs have no date on them,` | `packages/content/hosting.mjs` |
| 894 | Check: Bins for wet and dry waste stand next to each other. | `Bins for wet and dry waste` | `packages/content/hosting.mjs` |
| 895 | Check: Plates and cups are washed or compostable. | `Plates and cups are washed` | `packages/content/hosting.mjs` |
| 896 | Check: The page says how to come by metro, bus or bicycle. | `The page says how to come` | `packages/content/hosting.mjs` |
| 897 | Check: Banners are borrowed or made to be reused. | `Banners are borrowed or made` | `packages/content/hosting.mjs` |
| 898 | Check: Someone's only job is to say hello. | `Someone's only job is to` | `packages/content/hosting.mjs` |
| 899 | Check: Name tags have the first name large. | `Name tags have the first` | `packages/content/hosting.mjs` |
| 900 | Check: First-timers know who to ask. | `First-timers know who to` | `packages/content/hosting.mjs` |
| 901 | Check: Music is quiet enough to talk over at the start. | `Music is quiet enough to` | `packages/content/hosting.mjs` |
| 902 | Check: There is something to do for people who arrive alone. | `There is something to do` | `packages/content/hosting.mjs` |
| 903 | Check: House rules are on the wall and said once from the stage. | `House rules are on the wall` | `packages/content/hosting.mjs` |
| 904 | Check: Food is labelled veg, non-veg, vegan, Jain and with common allergens. | `Food is labelled veg, non-veg,` | `packages/content/hosting.mjs` |
| 905 | Check: People are told if photos are being taken. | `People are told if photos` | `packages/content/hosting.mjs` |

## Run sheets

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 906 | Run sheet: Meetup, 2 hours, 8 steps. | `"Meetup, 2 hours"` | `packages/content/hosting.mjs` |
| 907 | Run sheet: Talk, 90 minutes, 7 steps. | `"Talk, 90 minutes"` | `packages/content/hosting.mjs` |
| 908 | Run sheet: Workshop, 3 hours, 10 steps. | `"Workshop, 3 hours"` | `packages/content/hosting.mjs` |
| 909 | Run sheet: Concert, 3 hours, 10 steps. | `"Concert, 3 hours"` | `packages/content/hosting.mjs` |
| 910 | Run sheet: Comedy night, 2 hours, 8 steps. | `"Comedy night, 2 hours"` | `packages/content/hosting.mjs` |
| 911 | Run sheet: One-day conference, 12 steps. | `"One-day conference"` | `packages/content/hosting.mjs` |
| 912 | Run sheet: Day trek, 8 steps. | `"Day trek"` | `packages/content/hosting.mjs` |
| 913 | Run sheet: Film screening with a talk, 8 steps. | `"Film screening with a talk"` | `packages/content/hosting.mjs` |

## Room layouts

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 914 | Room layout: Standing, relaxed. | `"Standing, relaxed"` | `packages/content/hosting.mjs` |
| 915 | Room layout: Rows of chairs. | `"Rows of chairs"` | `packages/content/hosting.mjs` |
| 916 | Room layout: Tables in rows. | `"Tables in rows"` | `packages/content/hosting.mjs` |
| 917 | Room layout: Round tables for dinner. | `"Round tables for dinner"` | `packages/content/hosting.mjs` |
| 918 | Room layout: Round tables facing a stage. | `"Round tables facing a stage"` | `packages/content/hosting.mjs` |
| 919 | Room layout: Workbenches. | `"Workbenches"` | `packages/content/hosting.mjs` |
| 920 | Room layout: Yoga mats. | `"Yoga mats"` | `packages/content/hosting.mjs` |

## Team roles

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 921 | Team role: Door lead, with 4 duties. | `"Door lead"` | `packages/content/hosting.mjs` |
| 922 | Team role: Ticket scanner, with 4 duties. | `"Ticket scanner"` | `packages/content/hosting.mjs` |
| 923 | Team role: Greeter, with 3 duties. | `"Greeter"` | `packages/content/hosting.mjs` |
| 924 | Team role: Stage manager, with 4 duties. | `"Stage manager"` | `packages/content/hosting.mjs` |
| 925 | Team role: Sound and screen, with 3 duties. | `"Sound and screen"` | `packages/content/hosting.mjs` |
| 926 | Team role: Host on stage, with 4 duties. | `"Host on stage"` | `packages/content/hosting.mjs` |
| 927 | Team role: First-aid person, with 4 duties. | `"First-aid person"` | `packages/content/hosting.mjs` |
| 928 | Team role: Runner, with 3 duties. | `"Runner"` | `packages/content/hosting.mjs` |
| 929 | Team role: Photographer, with 3 duties. | `"Photographer"` | `packages/content/hosting.mjs` |
| 930 | Team role: Online host, with 4 duties. | `"Online host"` | `packages/content/hosting.mjs` |

## Letters

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 931 | Letter: Asking a venue for a price. | `"Asking a venue for a price"` | `packages/content/hosting.mjs` |
| 932 | Letter: Inviting a speaker. | `"Inviting a speaker"` | `packages/content/hosting.mjs` |
| 933 | Letter: Writing to a sponsor. | `"Writing to a sponsor"` | `packages/content/hosting.mjs` |
| 934 | Letter: Telling the local press. | `"Telling the local press"` | `packages/content/hosting.mjs` |
| 935 | Letter: Finding volunteers. | `"Finding volunteers"` | `packages/content/hosting.mjs` |
| 936 | Letter: Telling the neighbours. | `"Telling the neighbours"` | `packages/content/hosting.mjs` |
| 937 | Letter: Thanking your team. | `"Thanking your team"` | `packages/content/hosting.mjs` |
| 938 | Letter: Asking about photos. | `"Asking about photos"` | `packages/content/hosting.mjs` |

## Messages to guests

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 939 | Message template: Last tickets. | `"Last tickets"` | `packages/content/organizer.mjs` |
| 940 | Message template: Lineup change. | `"Lineup change"` | `packages/content/organizer.mjs` |
| 941 | Message template: Venue change. | `"Venue change"` | `packages/content/organizer.mjs` |
| 942 | Message template: Food choices. | `"Food choices"` | `packages/content/organizer.mjs` |
| 943 | Message template: Parking is full. | `"Parking is full", "Parking is full", "Th` | `packages/content/organizer.mjs` |
| 944 | Message template: Doors are open. | `"Doors are open", "Doors are open", "Com` | `packages/content/organizer.mjs` |
| 945 | Message template: Break. | `"Break"], [95, "Second step and` | `packages/content/hosting.mjs` |
| 946 | Message template: Lost and found. | `"Lost and found"` | `packages/content/organizer.mjs` |
| 947 | Message template: Photos are up. | `"Photos are up"` | `packages/content/organizer.mjs` |
| 948 | Message template: Slides. | `"Slides"` | `packages/content/organizer.mjs` |
| 949 | Message template: Heat. | `"Heat"` | `packages/content/organizer.mjs` |
| 950 | Message template: Safety message. | `"Safety message"` | `packages/content/organizer.mjs` |
| 951 | Message template: Online link. | `"Online link"` | `packages/content/organizer.mjs` |
| 952 | Message template: Volunteers wanted. | `"Volunteers wanted"` | `packages/content/organizer.mjs` |

## Event descriptions

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 953 | Description template: Hackathon. | `"Hackathon"` | `packages/content/organizer.mjs` |
| 954 | Description template: Food walk. | `"Food walk"` | `packages/content/organizer.mjs` |
| 955 | Description template: Supper club. | `"Supper club"` | `packages/content/organizer.mjs` |
| 956 | Description template: Yoga or movement. | `"Yoga or movement"` | `packages/content/organizer.mjs` |
| 957 | Description template: Exhibition. | `"Exhibition"` | `packages/content/organizer.mjs` |
| 958 | Description template: Tournament. | `"Tournament"` | `packages/content/organizer.mjs` |
| 959 | Description template: Film screening. | `"Film screening"` | `packages/content/organizer.mjs` |
| 960 | Description template: Online class. | `"Online class"` | `packages/content/organizer.mjs` |
| 961 | Description template: Panel discussion. | `"Panel discussion"` | `packages/content/organizer.mjs` |
| 962 | Description template: Community clean-up. | `"Community clean-up"` | `packages/content/organizer.mjs` |
| 963 | Description template: Open mic. | `"Open mic"` | `packages/content/organizer.mjs` |
| 964 | Description template: Launch party. | `"Launch party"` | `packages/content/organizer.mjs` |

## Questions guests ask

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 965 | Question with an answer to adapt: Is there parking? | `"Is there parking?"` | `packages/content/hosting.mjs` |
| 966 | Question with an answer to adapt: When should I arrive? | `"When should I arrive?"` | `packages/content/hosting.mjs` |
| 967 | Question with an answer to adapt: Can I come late? | `"Can I come late?"` | `packages/content/hosting.mjs` |
| 968 | Question with an answer to adapt: Is there an age limit? | `"Is there an age limit?"` | `packages/content/hosting.mjs` |
| 969 | Question with an answer to adapt: What should I wear? | `"What should I wear?"` | `packages/content/hosting.mjs` |
| 970 | Question with an answer to adapt: Is there food? | `"Is there food?"` | `packages/content/hosting.mjs` |
| 971 | Question with an answer to adapt: Is it suitable for beginners? | `"Is it suitable for beginners?"` | `packages/content/hosting.mjs` |
| 972 | Question with an answer to adapt: Can I come alone? | `"Can I come alone?"` | `packages/content/hosting.mjs` |
| 973 | Question with an answer to adapt: Is the venue step-free? | `"Is the venue step-free?"` | `packages/content/hosting.mjs` |
| 974 | Question with an answer to adapt: Will it be recorded? | `"Will it be recorded?"` | `packages/content/hosting.mjs` |
| 975 | Question with an answer to adapt: Can I give my ticket to a friend? | `"Can I give my ticket to a friend?"` | `packages/content/hosting.mjs` |
| 976 | Question with an answer to adapt: What happens if it rains? | `"What happens if it rains?"` | `packages/content/hosting.mjs` |
| 977 | Question with an answer to adapt: Which language is it in? | `"Which language is it in?"` | `packages/content/hosting.mjs` |
| 978 | Question with an answer to adapt: Can I bring my child? | `"Can I bring my child?"` | `packages/content/hosting.mjs` |

## Ready-made polls

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 979 | Poll: What time suits you best? | `"What time suits you best?"` | `packages/content/hosting.mjs` |
| 980 | Poll: Which city should we visit next? | `"Which city should we visit next?"` | `packages/content/hosting.mjs` |
| 981 | Poll: What should we do more of? | `"What should we do more of?"` | `packages/content/hosting.mjs` |
| 982 | Poll: How did you hear about us? | `"How did you hear about us?"` | `packages/content/hosting.mjs` |
| 983 | Poll: How much do you know about the topic? | `"How much do you know about the topic?"` | `packages/content/hosting.mjs` |
| 984 | Poll: Which day works for the next one? | `"Which day works for the next one?"` | `packages/content/hosting.mjs` |
| 985 | Poll: What would you like to eat? | `"What would you like to eat?"` | `packages/content/hosting.mjs` |
| 986 | Poll: How are you getting here? | `"How are you getting here?"` | `packages/content/hosting.mjs` |
| 987 | Poll: Are you coming alone or with friends? | `"Are you coming alone or with friends?"` | `packages/content/hosting.mjs` |
| 988 | Poll: Which song should close the night? | `"Which song should close the night?"` | `packages/content/hosting.mjs` |
| 989 | Poll: How long should talks be? | `"How long should talks be?"` | `packages/content/hosting.mjs` |
| 990 | Poll: Should we record the session? | `"Should we record the session?"` | `packages/content/hosting.mjs` |

## Replies to reviews

| # | What changed | Text to find | File |
| --- | --- | --- | --- |
| 991 | Reply template: Good review. | `"Good review"` | `packages/content/hosting.mjs` |
| 992 | Reply template: Mixed review. | `"Mixed review"` | `packages/content/hosting.mjs` |
| 993 | Reply template: Bad review. | `"Bad review"` | `packages/content/hosting.mjs` |
| 994 | Reply template: Review about sound. | `"Review about sound"` | `packages/content/hosting.mjs` |
| 995 | Reply template: Review about the queue. | `"Review about the queue"` | `packages/content/hosting.mjs` |
| 996 | Reply template: Review about food. | `"Review about food"` | `packages/content/hosting.mjs` |
| 997 | Reply template: Question about refunds. | `"Question about refunds"` | `packages/content/hosting.mjs` |
| 998 | Reply template: Question about access. | `"Question about access"` | `packages/content/hosting.mjs` |
| 999 | Reply template: Question about bringing a friend. | `"Question about bringing a friend"` | `packages/content/hosting.mjs` |
| 1000 | Reply template: Question we can't answer yet. | `"Question we can't answer yet"` | `packages/content/hosting.mjs` |
