// Help articles, shown in the app and on the website. Each says only what BIGSHOR does today.
// [id, topic, question, answer paragraphs]. A paragraph starting with "- " is a list item.
export const helpTopics = [
  { id: "start", name: "Getting started" },
  { id: "find", name: "Finding events" },
  { id: "book", name: "Booking and paying" },
  { id: "tickets", name: "Tickets and entry" },
  { id: "refunds", name: "Cancelling and refunds" },
  { id: "people", name: "Meeting people" },
  { id: "privacy", name: "Privacy and safety" },
  { id: "account", name: "Your account" },
  { id: "host", name: "Hosting events" },
];

const rows = [
  // Getting started
  ["what-is-bigshor", "start", "What is BIGSHOR?", ["BIGSHOR helps you find events, book tickets and stay in touch with the people you meet there.", "Every event has its own page with the details, the tickets, the people who chose to be seen, a feed and a group chat."]],
  ["who-can-join", "start", "Who can join?", ["Anyone aged 18 or over. We ask for your date of birth when you sign up. It is private and never shown on your profile."]],
  ["first-steps", "start", "What should I do first?", ["- Add a headline and a few lines about yourself, so people know who you are.", "- Choose your city on Home, so nearby events come first.", "- Tap the heart on events you like. They wait for you under Saved events.", "- Decide who can see each part of your profile."]],
  ["app-tabs", "start", "What are the five tabs for?", ["- Home shows events near you, and news.", "- Explore is for searching and filtering.", "- Tickets holds the QR codes you show at the door.", "- Connect has your chats, requests and connections.", "- Profile is what others see, and who may see it."]],
  ["dark-mode", "start", "Can I use dark mode or larger text?", ["Yes. Open Settings, then Appearance. Dark mode can follow your phone or stay on.", "Under Reading and movement you can make text larger, strengthen contrast, and turn off animations. BIGSHOR also follows the text size set on your phone."]],
  ["use-less-data", "start", "How do I use less mobile data?", ["Turn on Data saver in Settings. Event and news pictures are then replaced by plain colours, and nothing else changes."]],
  // Finding events
  ["search-events", "find", "How do I search for an event?", ["Open Explore and type part of a name. Words match from their start, so \"com\" finds Comedy.", "Your last searches are kept on your phone only. Clear them any time in Settings."]],
  ["filter-events", "find", "How do I narrow the results?", ["Tap Filters in Explore. You can choose dates, time of day, price, city, online or in person, and events that still have tickets.", "The number on the button shows how many filters are on. Clear all turns them off."]],
  ["save-a-search", "find", "Can I keep a search for later?", ["Yes. Set your words and filters in Explore, then tap Save this search. It appears at the top of Explore and stays on your phone."]],
  ["change-city", "find", "How do I look at another city?", ["Tap the city button on Home. Online events always show, because you can join them from anywhere. The city you choose is remembered."]],
  ["save-events", "find", "How do I save an event?", ["Tap the heart. Saved events are under the heart at the top of Home. Saving doesn't hold a ticket for you."]],
  ["recently-viewed", "find", "Where are the events I just looked at?", ["Home shows the last ones you opened under Recently viewed. The list lives on your phone, and you can clear it in Settings."]],
  ["event-not-found", "find", "Why can't I find an event I was told about?", ["- It may have ended. Explore only lists events that are still to come.", "- It may not be published yet.", "- A filter may be hiding it. Tap Clear all and search again."]],
  // Booking
  ["book-a-ticket", "book", "How do I book?", ["Open the event, tap Book, choose your tickets and continue. You see the full amount before you pay.", "Your tickets appear in the Tickets tab as soon as the payment is confirmed."]],
  ["ways-to-pay", "book", "How can I pay?", ["Payments are handled by Razorpay, which shows the options available to you, such as UPI, cards and net banking. BIGSHOR never sees your card number or UPI PIN."]],
  ["booking-fee", "book", "What is the booking fee?", ["A small fee on paid tickets that pays for running BIGSHOR, plus the GST on that fee. It is listed on its own line before you pay. Free tickets have no fee."]],
  ["seat-hold", "book", "Why is there a countdown at checkout?", ["Your seats are held for 10 minutes while you pay, so nobody else can take them. If the time runs out they go back on sale, and you can try again."]],
  ["promo-codes", "book", "How do I use a promo code?", ["Type it in the promo code box at checkout and apply it. A code works only for the event it was made for, and may have an end date or a limited number of uses."]],
  ["payment-taken-no-ticket", "book", "Money left my account but I have no ticket", ["Wait a few minutes and pull down on the Tickets tab. Banks sometimes confirm late, and the ticket arrives by itself.", "If the seats were gone by the time the bank confirmed, the payment is refunded in full.", "Check Orders and refunds in Settings to see what happened."]],
  ["payment-failed", "book", "My payment failed", ["Your seats stay held until the countdown ends, so you can try again with another way to pay. If money left your account for a failed payment, your bank returns it."]],
  ["how-many-tickets", "book", "How many tickets can I buy?", ["The organizer sets a limit for each ticket type. The plus button stops at that number."]],
  ["book-for-friends", "book", "Can I book for friends?", ["Yes, up to the limit for one order. All the tickets are in your account, so arrive together, or show each code in turn.", "Use Split the cost on the ticket to work out what each person owes you."]],
  ["sold-out", "book", "The event is sold out. What now?", ["Save the event and check again. Tickets come back when someone cancels or a payment runs out of time.", "Please don't buy a screenshot of a ticket from a stranger. The code works once, and they may already have used it."]],
  ["see-orders", "book", "Where are my receipts?", ["Open Settings, then Orders and refunds. Each order shows the tickets, the fee, the GST and any refund. Tap Share receipt to send a copy."]],
  // Tickets
  ["show-ticket", "tickets", "How do I get in?", ["Open the Tickets tab, tap your ticket and show the QR code at the door. Each code lets one person in, once."]],
  ["offline-tickets", "tickets", "Do tickets work without internet?", ["Yes, if you opened the ticket on this phone while you were online. BIGSHOR keeps the code on the phone. Open it once before you leave home."]],
  ["code-wont-scan", "tickets", "The scanner can't read my code", ["- Turn your screen brightness up.", "- Remove anything covering the screen, and hold the phone still.", "- Or read out the short ticket code under the QR code. The door team can type it in."]],
  ["screenshot-ticket", "tickets", "Can I send someone a screenshot?", ["It's safer not to. Whoever shows the code first gets in, and it won't work a second time."]],
  ["when-to-arrive", "tickets", "When should I arrive?", ["The ticket shows when it starts. Popular events have a queue, so 20 to 30 minutes early is a good habit unless the organizer says otherwise."]],
  ["online-event-link", "tickets", "How do I join an online event?", ["Open the event page. A Join button works from 30 minutes before the start, for ticket holders only."]],
  ["add-to-calendar", "tickets", "Can I put an event in my calendar?", ["Yes. On the event page or your ticket, tap Add to calendar. Choose Google Calendar, or a calendar file that works with Apple Calendar and Outlook."]],
  ["event-changed", "tickets", "The time or place changed", ["You get a notification in the app when an organizer changes the time or place. The ticket updates by itself."]],
  // Refunds
  ["cancel-booking", "refunds", "How do I cancel a booking?", ["Open the ticket and tap Cancel booking. You see exactly how much comes back before you confirm. Cancelling applies to the whole booking."]],
  ["how-much-back", "refunds", "How much do I get back?", ["Each event has its own refund windows, listed on its page under Refunds. The booking fee isn't refunded when you cancel.", "If the organizer cancels the event you get everything back, including the fee."]],
  ["refund-time", "refunds", "How long does a refund take?", ["We send it to the payment method you used. After that it depends on your bank, usually 5 to 7 working days. Orders and refunds shows its progress."]],
  ["event-cancelled", "refunds", "The organizer cancelled the event", ["You don't have to do anything. The refund is queued for everyone who booked, and you get a notification."]],
  ["cant-cancel", "refunds", "Why can't I cancel?", ["- The event has already started.", "- One of the tickets in the booking was already used at the door.", "- The last refund window has passed. The event page lists the windows under Refunds."]],
  // People
  ["see-attendees", "people", "Who can I see at an event?", ["Once you have a ticket, the People tab shows attendees who chose to be visible. Everyone starts hidden unless they changed that themselves."]],
  ["connect-with-someone", "people", "How do I connect with someone?", ["Tap Connect on their profile and add a short note, such as where you met. If they accept, you can message each other."]],
  ["my-qr", "people", "Is there a quick way to swap contacts?", ["Yes. Open Profile, then My code. The other person opens My code on their phone, taps Scan a code and points it at yours. Your profile opens, ready to connect."]],
  ["request-limits", "people", "Why can't I send more requests?", ["There is a daily limit, so nobody is flooded with requests. It resets the next day."]],
  ["event-chat", "people", "Who can read the event chat?", ["Everyone with a ticket for that event. Don't post your phone number or address there."]],
  ["delete-message", "people", "Can I delete a message?", ["Yes. Press and hold your message, then Delete for everyone. Others may already have read it."]],
  ["search-in-chat", "people", "Can I search inside a chat?", ["Yes. Tap the magnifier at the top of a chat. It looks through the latest messages in that conversation."]],
  ["write-review", "people", "Who can write a review?", ["People whose ticket was scanned at the door, once the event is over. That keeps reviews honest."]],
  // Privacy
  ["who-sees-profile", "privacy", "Who can see my profile?", ["You choose for each section: everyone, people at your events, connections, or only you. Your birthday, phone number and email are never shown."]],
  ["hide-from-search", "privacy", "Can I stop people finding me?", ["Yes. In Profile, turn off Let people find my profile. Then only your connections and people at your events can open it."]],
  ["block-someone", "privacy", "How do I block someone?", ["Open their profile, tap More, then Block. They can't see you at events or message you, and they aren't told. Unblock them under Settings."]],
  ["report-something", "privacy", "How do I report a person, message or event?", ["Tap More or press and hold, then Report. Choose a reason and add details if you can. The BIGSHOR team can see the reported content even if it is deleted afterwards."]],
  ["spot-a-scam", "privacy", "How do I spot a scam?", ["- Someone asks you to pay outside BIGSHOR.", "- Someone asks for your sign-in code, UPI PIN or card number. BIGSHOR never asks for these in a chat.", "- A deal that ends in five minutes. Real organizers give you time to think.", "Report it. You may be protecting someone else."]],
  ["in-an-emergency", "privacy", "What should I do in an emergency?", ["In India, call 112 for police, fire or ambulance. The women's helpline is 181 and the cyber crime helpline is 1930.", "Tell the event staff too. Report the person in BIGSHOR once you are safe."]],
  // Account
  ["sign-in-help", "account", "I can't sign in", ["- With an email code: check your spam folder, and use the newest code. Older ones stop working.", "- With a username: check capital letters in the password.", "- After several tries you may have to wait a minute."]],
  ["change-password", "account", "How do I change my password?", ["Settings, then Change password. Use at least 10 characters, and don't use the same one elsewhere."]],
  ["change-username", "account", "Can I change my username?", ["Not at the moment. Your full name, headline, city and the lines about you can be changed any time under Profile, then Edit."]],
  ["sign-out-lost-phone", "account", "I lost my phone", ["Sign in on another phone or change your password. Your tickets are in your account, not only on the lost phone, so you can still get in."]],
  ["delete-account", "account", "How do I delete my account?", ["Settings, then Delete account. Your profile, connections, posts and messages are removed for good.", "You can't delete it while you hold tickets for an upcoming event or own an organizer page. We keep payment records without your profile, because tax law asks for it."]],
  ["what-stays-on-phone", "account", "What does BIGSHOR keep on my phone?", ["Your tickets, searches, recently viewed events, notes, unsent messages and settings. Signing out removes everything except your settings. You can also clear searches and recently viewed events in Settings."]],
  // Hosting
  ["start-hosting", "host", "How do I host an event?", ["Open Profile, then Host events, and create an organizer page. Add your event, a ticket type and a venue or online link, then send it for review."]],
  ["event-review", "host", "Why does my event need a review?", ["The BIGSHOR team looks at the first events from every organizer, to keep out scams and unsafe events. You get a notification when it is live or needs changes."]],
  ["sell-paid-tickets", "host", "What do I need to sell paid tickets?", ["A verified organizer page. Until then you can run free events. Verification checks who you are and where payouts should go."]],
  ["organizer-money", "host", "When do organizers get paid?", ["After the event, once the holding period is over. The holding period is there so refunds can be paid if something goes wrong. Use the payout estimator under Host events for a rough figure."]],
  ["check-in-guests", "host", "How do I check people in?", ["Open Profile, find your event under Organizer check-in and scan each ticket. You can also type the short ticket code. The scanner says at once if a ticket was already used."]],
  ["tell-guests", "host", "How do I tell everyone about a change?", ["Tap the megaphone next to your event. The message appears on the event's feed and as a notification for everyone with a ticket."]],
  ["edit-live-event", "host", "Can I change an event after it's published?", ["Yes. If you change the time or place, ticket holders are told automatically. You can't change the price of a ticket type once some are sold. Add a new type instead."]],
  ["cancel-event", "host", "What happens if I cancel my event?", ["Every paid booking is refunded in full, including the booking fee, and everyone is told the reason you give. It can't be undone."]],
];

export const help = rows.map(([id, topic, question, answer]) => ({ id, topic, question, answer }));
