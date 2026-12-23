# 100 additions, improvements and corrections

December 2026. Every item below is in the code of this pull request. "Where" names the main place to look.
Items marked **DB** only take effect once `20261223000700_booking_and_privacy_fixes.sql` is applied to the hosted project,
and items marked **Fn** once that Edge Function is deployed. Until then the app hides or explains what the server can't do yet.

## Corrections: things that were wrong

### Booking and money

| # | What changed | Where |
| --- | --- | --- |
| 1 | Paying twice for one order now refunds the second payment. It used to be kept without anyone noticing. **DB** | `record_payment` |
| 2 | A payment that lands after an event was cancelled or finished is refunded, and never turned into tickets. **DB** | `record_payment` |
| 3 | Orders above about ₹85,899 no longer crash the price calculation. **DB** | `create_order_with_hold` |
| 4 | Payouts above about ₹2.1 crore no longer fail. **DB** | `payouts` columns |
| 5 | A payment of the wrong amount gives the held seats back. **DB** | `record_payment` |
| 6 | A late payment that wins its seats back counts the promo code again, so a code can't be used past its limit. **DB** | `record_payment` |
| 7 | Reserving again for the same event replaces your earlier unpaid hold instead of locking up twice the seats. **DB** | `create_order_with_hold` |
| 8 | One person can have at most 5 unpaid holds, so nobody can block an event's stock for free. **DB** | `create_order_with_hold` |
| 9 | Closing checkout gives the seats back at once instead of after 10 minutes. **DB** | `release_my_hold`, `checkout_sheet.dart` |
| 10 | Cancelling an event frees unpaid holds at once and closes free bookings without a ₹0 refund. **DB** | `cancel_event` |
| 11 | Free bookings can be cancelled by the person who made them. **DB** | `request_cancellation` |
| 12 | A booking can't be cancelled for a refund once the event has started. **DB** | `request_cancellation` |
| 13 | Cancelling gives the promo use back and removes the person from the attendee list and event chat. **DB** | `leave_event_if_no_ticket` |
| 14 | Refunds that got stuck halfway go back in the queue. **DB, Fn** | `requeue_stuck_refunds`, `refund-worker` |
| 15 | A timeout or outage at Razorpay no longer marks a refund or payout as failed for good. It is tried again, and can't be paid twice. **Fn** | `razorpay.ts` |
| 16 | Each refund names the exact payment it returns, for orders with more than one. **DB, Fn** | `refunds.payment_id` |

### Privacy and safety

| # | What changed | Where |
| --- | --- | --- |
| 17 | The join link of an online event was readable by anyone. Now only ticket holders get it. **DB** | column grants, section 9 |
| 18 | Members could read other people's date of birth. Now only you can read yours. **DB** | `my_profile` |
| 19 | Organizers' PAN, GSTIN, payout account and commission are no longer public. **DB** | column grants |
| 20 | People can only edit safe fields of their own rows, so nobody can verify themselves or change their own commission. **DB** | column grants |
| 21 | Deleting a message really removes its text. Before, it could still be read through the API. **DB** | `delete_message` |
| 22 | Blocking someone also ends the connection, so unblocking doesn't reconnect you silently. **DB** | `block_user` |
| 23 | Direct messages need a connection that is still accepted. **DB** | `messages_direct_connected` |
| 24 | Suspended and banned accounts can't post, message or review. **DB** | `*_active_only` policies |

### Everything else

| # | What changed | Where |
| --- | --- | --- |
| 25 | Organizers could never edit a ticket type, because the rule for it looped for ever. Fixed. **DB** | `tiers_update` |
| 26 | The price of a ticket type is locked once the first one has sold. **DB** | `guard_tier_price` |
| 27 | A declined connection request no longer blocks two people for ever. **DB** | `send_connection_request` |
| 28 | Chat messages now arrive live. The database never published them before. **DB** | section 11, `chat_view.dart` |
| 29 | The payment webhook answers unknown or broken messages properly instead of crashing and being retried for a day. **Fn** | `webhook.ts` |
| 30 | News titles no longer show codes such as `&#8211;`, and one broken post doesn't stop the rest. **Fn** | `html.ts`, `news-sync` |
| 31 | A shared event link survives signing in. It used to drop you on Home. | `authRedirect` in `router.dart` |
| 32 | Home and Profile no longer overflow with large text. | `home_screen.dart`, `profile_screen.dart` |
| 33 | The website's Book button linked to its own page. It now opens the app. | `apps/public_web/app/e/[id]` |
| 34 | The website knows about sale dates and finished events, so it no longer offers tickets that can't be bought. | `apps/public_web/lib/events.ts` |
| 35 | If the website can't load events it says so, instead of claiming there are none. | `queries.ts`, `error.tsx` |
| 36 | The admin dashboard no longer flashes on screen before the access check finishes. | `apps/admin_web/app/page.tsx` |
| 37 | Admin payouts show exact paise, so they match the bank statement. | `apps/admin_web/lib/supabase.ts` |
| 38 | Publishing an event or sending it back is now in the audit log. **DB** | `audit_event_review` |

## Additions: new things you can do

### In the app, for everyone

| # | What was added | Where |
| --- | --- | --- |
| 39 | Save events with the heart, and see them on one screen. | `saved_screen.dart` |
| 40 | A notifications screen for bookings, event changes, refunds and connection requests. | `notifications_screen.dart` |
| 41 | Ticket holders are told about announcements, and when an event's time or place changes. **DB** | `notify_announcement`, `notify_event_change` |
| 42 | You are told when a refund has gone through. **DB** | `notify_refund` |
| 43 | Orders and refunds screen with receipts. | `orders_screen.dart` |
| 44 | Tickets and QR codes open without signal once they have been loaded on the phone. | `TicketCache`, `tickets_screen.dart` |
| 45 | Agenda and speakers on the event page. | `event_about_tab.dart` |
| 46 | Star ratings and reviews after an event, from people who were checked in. | `event_about_tab.dart` |
| 47 | Join button for online events, opening 30 minutes before the start. | `event_about_tab.dart` |
| 48 | Add an event to Google Calendar. | `links.dart` |
| 49 | Directions to the venue. | `links.dart` |
| 50 | Share an event with its date, place and link. | `links.dart` |
| 51 | Choose another city on Home, or all of them. | `home_screen.dart` |
| 52 | Recent searches in Explore. | `prefs.dart` |
| 53 | Edit your name, headline, city and bio. | `edit_profile_screen.dart` |
| 54 | Add your work, education, skills, achievements and personal details. | `profile_sections.dart` |
| 55 | Open another person's profile and see what they chose to share. | `person_screen.dart` |
| 56 | Add a note to a connection request. | `person_screen.dart` |
| 57 | Withdraw a request, or remove a connection. **DB** | `remove_connection` |
| 58 | One list of all your chats with the last message and unread count. **DB** | `inbox.dart`, `my_conversations` |
| 59 | A badge on Connect for unread messages and waiting requests. | `inbox.dart` |
| 60 | Delete your own messages and posts. **DB** | `chat_view.dart`, `event_community_tabs.dart` |
| 61 | Report an event, person, post, review or message. | `report_sheet.dart` |
| 62 | See who you blocked, and unblock them. **DB** | `my_blocked_people` |
| 63 | Choose light, dark or automatic appearance. | `settings_screen.dart` |
| 64 | Change your password in the app. | `settings_screen.dart` |
| 65 | Delete your account. Personal details are wiped, and payment records are kept for tax. **DB, Fn** | `account-delete` |

### For organizers

| # | What was added | Where |
| --- | --- | --- |
| 66 | Check someone in by typing the code on their ticket, for broken cameras and cracked screens. **DB** | `check_in_by_code` |
| 67 | Live door totals across every scanner. **DB** | `event_door_stats` |
| 68 | Message everyone who has a ticket. | `announce_sheet.dart` |

### Website and admin

| # | What was added | Where |
| --- | --- | --- |
| 69 | Search, city and category filters on the website. | `apps/public_web/app/(home)` |
| 70 | Agenda, speakers and the refund policy in plain words on event pages. | `apps/public_web/app/e/[id]` |
| 71 | Sitemap, robots file and event data for search engines. | `sitemap.ts`, `robots.ts` |
| 72 | Proper "not found", "didn't load" and loading pages, and a site icon. | `apps/public_web/app` |
| 73 | Admin overview: events to review, reports, refunds, members, tickets and sales. **DB** | `admin_overview` |
| 74 | Admin tab to verify or reject organizers. **DB** | `review_organizer` |
| 75 | Admin tab to find people, and suspend, ban or restore them with a reason. **DB** | `set_account_status` |
| 76 | Hide reported content in one step, and see what it said even if it was deleted. **DB** | `hide_content`, `reports.snapshot` |
| 77 | Feature an event on the app's Home screen. **DB** | `feature_event` |
| 78 | Unfinished refunds, a full payout breakdown and an activity log. | `apps/admin_web/app/tabs.tsx` |

## Improvements: things that now work better

| # | What got better | Where |
| --- | --- | --- |
| 79 | Explore filters by today, weekend, next 7 days, free and online, and sorts by date or lowest price. | `event_filter.dart` |
| 80 | Search finds words as you type them, so "com" finds Comedy. | `prefixQuery` |
| 81 | News stories on Home open the full article. | `home_screen.dart` |
| 82 | When a reservation runs out, checkout says so and offers to reserve again. | `checkout_sheet.dart` |
| 83 | Payment problems say what happened and whether your seats are still held. | `paymentErrorText` |
| 84 | Razorpay opens with your phone and email filled in. | `checkout_sheet.dart` |
| 85 | After paying, Tickets keeps checking until the new tickets arrive. | `ticketArrivalProvider` |
| 86 | You see how much you'll get back before you cancel a booking. | `tickets_screen.dart` |
| 87 | Several tickets in one booking are numbered, and each code can be copied. | `tickets_screen.dart` |
| 88 | The event page's bottom bar says why you can't book, or that you're already going. | `event_screen.dart` |
| 89 | Errors are written in plain words. Raw server messages never show. | `errors.dart` |
| 90 | Sign-in matches the new design, fills codes in automatically and counts down to "send again". | `sign_in_screen.dart` |
| 91 | New accounts see at once whether a username is free, and can read the terms before accepting them. | `onboarding_screen.dart` |
| 92 | The scanner explains camera problems instead of showing a black screen. | `scanner_screen.dart` |
| 93 | A limit on how fast anyone can post, message or report, to stop spam. **DB** | `limit_posting` |
| 94 | Faster database: 17 new indexes, and each privacy rule looks up who you are once per query instead of once per row. **DB** | sections 1 and 11 |
| 95 | Server functions check every request before using it, and give up after 15 seconds instead of hanging. **Fn** | `checkout.ts`, `http.ts` |
| 96 | Android no longer backs up tickets to the cloud, installs on phones without a camera, and opens BIGSHOR links. iOS shows the right name and camera text. | `AndroidManifest.xml`, `Info.plist` |
| 97 | Both sites send security headers that stop them being embedded in other pages. | `next.config.ts` |
| 98 | Website accessibility and sharing: skip link, visible focus, labelled fields, larger tap targets, and proper link previews. | `apps/public_web/app` |
| 99 | Every admin change asks first, takes a reason where one is needed, and can't be sent twice. Each role sees only the tabs it can use. | `ui.tsx` |
| 100 | More automatic checks: database scenarios went from 15 to 27, the app, functions and website have new tests, and CI runs with read-only access. | `ci.yml` |

## What still needs a person

- **Apply the migration and deploy the functions** on the hosted project. Install the new app first: older copies can't load your own profile after the migration.
- **Razorpay keys** are needed before paid booking, refunds and payouts can be tried for real. They have only been tested with made-up data.
- **https://bigshor.com/e/... links** show the event only once `apps/public_web` runs on that address. For Android to open them in the app by itself, that site also needs `/.well-known/assetlinks.json` with the release key's fingerprint. iPhones need the matching Apple file and entitlement.
- **The iOS app** was not built, because that needs a Mac and an Apple developer account.
