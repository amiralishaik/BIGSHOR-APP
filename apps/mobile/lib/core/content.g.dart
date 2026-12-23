// GENERATED from packages/content by build.mjs. Do not edit by hand.

abstract final class BsContent {
  static const helpTopics = [
    (id: 'start', name: 'Getting started'),
    (id: 'find', name: 'Finding events'),
    (id: 'book', name: 'Booking and paying'),
    (id: 'tickets', name: 'Tickets and entry'),
    (id: 'refunds', name: 'Cancelling and refunds'),
    (id: 'people', name: 'Meeting people'),
    (id: 'privacy', name: 'Privacy and safety'),
    (id: 'account', name: 'Your account'),
    (id: 'host', name: 'Hosting events'),
  ];

  static const help = [
    (id: 'what-is-bigshor', topic: 'start', question: 'What is BIGSHOR?', answer: ['BIGSHOR helps you find events, book tickets and stay in touch with the people you meet there.', 'Every event has its own page with the details, the tickets, the people who chose to be seen, a feed and a group chat.']),
    (id: 'who-can-join', topic: 'start', question: 'Who can join?', answer: ['Anyone aged 18 or over. We ask for your date of birth when you sign up. It is private and never shown on your profile.']),
    (id: 'first-steps', topic: 'start', question: 'What should I do first?', answer: ['- Add a headline and a few lines about yourself, so people know who you are.', '- Choose your city on Home, so nearby events come first.', '- Tap the heart on events you like. They wait for you under Saved events.', '- Decide who can see each part of your profile.']),
    (id: 'app-tabs', topic: 'start', question: 'What are the five tabs for?', answer: ['- Home shows events near you, and news.', '- Explore is for searching and filtering.', '- Tickets holds the QR codes you show at the door.', '- Connect has your chats, requests and connections.', '- Profile is what others see, and who may see it.']),
    (id: 'dark-mode', topic: 'start', question: 'Can I use dark mode or larger text?', answer: ['Yes. Open Settings, then Appearance. Dark mode can follow your phone or stay on.', 'Under Reading and movement you can make text larger, strengthen contrast, and turn off animations. BIGSHOR also follows the text size set on your phone.']),
    (id: 'use-less-data', topic: 'start', question: 'How do I use less mobile data?', answer: ['Turn on Data saver in Settings. Event and news pictures are then replaced by plain colours, and nothing else changes.']),
    (id: 'search-events', topic: 'find', question: 'How do I search for an event?', answer: ['Open Explore and type part of a name. Words match from their start, so "com" finds Comedy.', 'Your last searches are kept on your phone only. Clear them any time in Settings.']),
    (id: 'filter-events', topic: 'find', question: 'How do I narrow the results?', answer: ['Tap Filters in Explore. You can choose dates, time of day, price, city, online or in person, and events that still have tickets.', 'The number on the button shows how many filters are on. Clear all turns them off.']),
    (id: 'save-a-search', topic: 'find', question: 'Can I keep a search for later?', answer: ['Yes. Set your words and filters in Explore, then tap Save this search. It appears at the top of Explore and stays on your phone.']),
    (id: 'change-city', topic: 'find', question: 'How do I look at another city?', answer: ['Tap the city button on Home. Online events always show, because you can join them from anywhere. The city you choose is remembered.']),
    (id: 'save-events', topic: 'find', question: 'How do I save an event?', answer: ['Tap the heart. Saved events are under the heart at the top of Home. Saving doesn\'t hold a ticket for you.']),
    (id: 'recently-viewed', topic: 'find', question: 'Where are the events I just looked at?', answer: ['Home shows the last ones you opened under Recently viewed. The list lives on your phone, and you can clear it in Settings.']),
    (id: 'event-not-found', topic: 'find', question: 'Why can\'t I find an event I was told about?', answer: ['- It may have ended. Explore only lists events that are still to come.', '- It may not be published yet.', '- A filter may be hiding it. Tap Clear all and search again.']),
    (id: 'book-a-ticket', topic: 'book', question: 'How do I book?', answer: ['Open the event, tap Book, choose your tickets and continue. You see the full amount before you pay.', 'Your tickets appear in the Tickets tab as soon as the payment is confirmed.']),
    (id: 'ways-to-pay', topic: 'book', question: 'How can I pay?', answer: ['Payments are handled by Razorpay, which shows the options available to you, such as UPI, cards and net banking. BIGSHOR never sees your card number or UPI PIN.']),
    (id: 'booking-fee', topic: 'book', question: 'What is the booking fee?', answer: ['A small fee on paid tickets that pays for running BIGSHOR, plus the GST on that fee. It is listed on its own line before you pay. Free tickets have no fee.']),
    (id: 'seat-hold', topic: 'book', question: 'Why is there a countdown at checkout?', answer: ['Your seats are held for 10 minutes while you pay, so nobody else can take them. If the time runs out they go back on sale, and you can try again.']),
    (id: 'promo-codes', topic: 'book', question: 'How do I use a promo code?', answer: ['Type it in the promo code box at checkout and apply it. A code works only for the event it was made for, and may have an end date or a limited number of uses.']),
    (id: 'payment-taken-no-ticket', topic: 'book', question: 'Money left my account but I have no ticket', answer: ['Wait a few minutes and pull down on the Tickets tab. Banks sometimes confirm late, and the ticket arrives by itself.', 'If the seats were gone by the time the bank confirmed, the payment is refunded in full.', 'Check Orders and refunds in Settings to see what happened.']),
    (id: 'payment-failed', topic: 'book', question: 'My payment failed', answer: ['Your seats stay held until the countdown ends, so you can try again with another way to pay. If money left your account for a failed payment, your bank returns it.']),
    (id: 'how-many-tickets', topic: 'book', question: 'How many tickets can I buy?', answer: ['The organizer sets a limit for each ticket type. The plus button stops at that number.']),
    (id: 'book-for-friends', topic: 'book', question: 'Can I book for friends?', answer: ['Yes, up to the limit for one order. All the tickets are in your account, so arrive together, or show each code in turn.', 'Use Split the cost on the ticket to work out what each person owes you.']),
    (id: 'sold-out', topic: 'book', question: 'The event is sold out. What now?', answer: ['Save the event and check again. Tickets come back when someone cancels or a payment runs out of time.', 'Please don\'t buy a screenshot of a ticket from a stranger. The code works once, and they may already have used it.']),
    (id: 'see-orders', topic: 'book', question: 'Where are my receipts?', answer: ['Open Settings, then Orders and refunds. Each order shows the tickets, the fee, the GST and any refund. Tap Share receipt to send a copy.']),
    (id: 'show-ticket', topic: 'tickets', question: 'How do I get in?', answer: ['Open the Tickets tab, tap your ticket and show the QR code at the door. Each code lets one person in, once.']),
    (id: 'offline-tickets', topic: 'tickets', question: 'Do tickets work without internet?', answer: ['Yes, if you opened the ticket on this phone while you were online. BIGSHOR keeps the code on the phone. Open it once before you leave home.']),
    (id: 'code-wont-scan', topic: 'tickets', question: 'The scanner can\'t read my code', answer: ['- Turn your screen brightness up.', '- Remove anything covering the screen, and hold the phone still.', '- Or read out the short ticket code under the QR code. The door team can type it in.']),
    (id: 'screenshot-ticket', topic: 'tickets', question: 'Can I send someone a screenshot?', answer: ['It\'s safer not to. Whoever shows the code first gets in, and it won\'t work a second time.']),
    (id: 'when-to-arrive', topic: 'tickets', question: 'When should I arrive?', answer: ['The ticket shows when it starts. Popular events have a queue, so 20 to 30 minutes early is a good habit unless the organizer says otherwise.']),
    (id: 'online-event-link', topic: 'tickets', question: 'How do I join an online event?', answer: ['Open the event page. A Join button works from 30 minutes before the start, for ticket holders only.']),
    (id: 'add-to-calendar', topic: 'tickets', question: 'Can I put an event in my calendar?', answer: ['Yes. On the event page or your ticket, tap Add to calendar. Choose Google Calendar, or a calendar file that works with Apple Calendar and Outlook.']),
    (id: 'event-changed', topic: 'tickets', question: 'The time or place changed', answer: ['You get a notification in the app when an organizer changes the time or place. The ticket updates by itself.']),
    (id: 'cancel-booking', topic: 'refunds', question: 'How do I cancel a booking?', answer: ['Open the ticket and tap Cancel booking. You see exactly how much comes back before you confirm. Cancelling applies to the whole booking.']),
    (id: 'how-much-back', topic: 'refunds', question: 'How much do I get back?', answer: ['Each event has its own refund windows, listed on its page under Refunds. The booking fee isn\'t refunded when you cancel.', 'If the organizer cancels the event you get everything back, including the fee.']),
    (id: 'refund-time', topic: 'refunds', question: 'How long does a refund take?', answer: ['We send it to the payment method you used. After that it depends on your bank, usually 5 to 7 working days. Orders and refunds shows its progress.']),
    (id: 'event-cancelled', topic: 'refunds', question: 'The organizer cancelled the event', answer: ['You don\'t have to do anything. The refund is queued for everyone who booked, and you get a notification.']),
    (id: 'cant-cancel', topic: 'refunds', question: 'Why can\'t I cancel?', answer: ['- The event has already started.', '- One of the tickets in the booking was already used at the door.', '- The last refund window has passed. The event page lists the windows under Refunds.']),
    (id: 'see-attendees', topic: 'people', question: 'Who can I see at an event?', answer: ['Once you have a ticket, the People tab shows attendees who chose to be visible. Everyone starts hidden unless they changed that themselves.']),
    (id: 'connect-with-someone', topic: 'people', question: 'How do I connect with someone?', answer: ['Tap Connect on their profile and add a short note, such as where you met. If they accept, you can message each other.']),
    (id: 'my-qr', topic: 'people', question: 'Is there a quick way to swap contacts?', answer: ['Yes. Open Profile, then My code. The other person opens My code on their phone, taps Scan a code and points it at yours. Your profile opens, ready to connect.']),
    (id: 'request-limits', topic: 'people', question: 'Why can\'t I send more requests?', answer: ['There is a daily limit, so nobody is flooded with requests. It resets the next day.']),
    (id: 'event-chat', topic: 'people', question: 'Who can read the event chat?', answer: ['Everyone with a ticket for that event. Don\'t post your phone number or address there.']),
    (id: 'delete-message', topic: 'people', question: 'Can I delete a message?', answer: ['Yes. Press and hold your message, then Delete for everyone. Others may already have read it.']),
    (id: 'search-in-chat', topic: 'people', question: 'Can I search inside a chat?', answer: ['Yes. Tap the magnifier at the top of a chat. It looks through the latest messages in that conversation.']),
    (id: 'write-review', topic: 'people', question: 'Who can write a review?', answer: ['People whose ticket was scanned at the door, once the event is over. That keeps reviews honest.']),
    (id: 'who-sees-profile', topic: 'privacy', question: 'Who can see my profile?', answer: ['You choose for each section: everyone, people at your events, connections, or only you. Your birthday, phone number and email are never shown.']),
    (id: 'hide-from-search', topic: 'privacy', question: 'Can I stop people finding me?', answer: ['Yes. In Profile, turn off Let people find my profile. Then only your connections and people at your events can open it.']),
    (id: 'block-someone', topic: 'privacy', question: 'How do I block someone?', answer: ['Open their profile, tap More, then Block. They can\'t see you at events or message you, and they aren\'t told. Unblock them under Settings.']),
    (id: 'report-something', topic: 'privacy', question: 'How do I report a person, message or event?', answer: ['Tap More or press and hold, then Report. Choose a reason and add details if you can. The BIGSHOR team can see the reported content even if it is deleted afterwards.']),
    (id: 'spot-a-scam', topic: 'privacy', question: 'How do I spot a scam?', answer: ['- Someone asks you to pay outside BIGSHOR.', '- Someone asks for your sign-in code, UPI PIN or card number. BIGSHOR never asks for these in a chat.', '- A deal that ends in five minutes. Real organizers give you time to think.', 'Report it. You may be protecting someone else.']),
    (id: 'in-an-emergency', topic: 'privacy', question: 'What should I do in an emergency?', answer: ['In India, call 112 for police, fire or ambulance. The women\'s helpline is 181 and the cyber crime helpline is 1930.', 'Tell the event staff too. Report the person in BIGSHOR once you are safe.']),
    (id: 'sign-in-help', topic: 'account', question: 'I can\'t sign in', answer: ['- With an email code: check your spam folder, and use the newest code. Older ones stop working.', '- With a username: check capital letters in the password.', '- After several tries you may have to wait a minute.']),
    (id: 'change-password', topic: 'account', question: 'How do I change my password?', answer: ['Settings, then Change password. Use at least 10 characters, and don\'t use the same one elsewhere.']),
    (id: 'change-username', topic: 'account', question: 'Can I change my username?', answer: ['Not at the moment. Your full name, headline, city and the lines about you can be changed any time under Profile, then Edit.']),
    (id: 'sign-out-lost-phone', topic: 'account', question: 'I lost my phone', answer: ['Sign in on another phone or change your password. Your tickets are in your account, not only on the lost phone, so you can still get in.']),
    (id: 'delete-account', topic: 'account', question: 'How do I delete my account?', answer: ['Settings, then Delete account. Your profile, connections, posts and messages are removed for good.', 'You can\'t delete it while you hold tickets for an upcoming event or own an organizer page. We keep payment records without your profile, because tax law asks for it.']),
    (id: 'what-stays-on-phone', topic: 'account', question: 'What does BIGSHOR keep on my phone?', answer: ['Your tickets, searches, recently viewed events, notes, unsent messages and settings. Signing out removes everything except your settings. You can also clear searches and recently viewed events in Settings.']),
    (id: 'start-hosting', topic: 'host', question: 'How do I host an event?', answer: ['Open Profile, then Host events, and create an organizer page. Add your event, a ticket type and a venue or online link, then send it for review.']),
    (id: 'event-review', topic: 'host', question: 'Why does my event need a review?', answer: ['The BIGSHOR team looks at the first events from every organizer, to keep out scams and unsafe events. You get a notification when it is live or needs changes.']),
    (id: 'sell-paid-tickets', topic: 'host', question: 'What do I need to sell paid tickets?', answer: ['A verified organizer page. Until then you can run free events. Verification checks who you are and where payouts should go.']),
    (id: 'organizer-money', topic: 'host', question: 'When do organizers get paid?', answer: ['After the event, once the holding period is over. The holding period is there so refunds can be paid if something goes wrong. Use the payout estimator under Host events for a rough figure.']),
    (id: 'check-in-guests', topic: 'host', question: 'How do I check people in?', answer: ['Open Profile, find your event under Organizer check-in and scan each ticket. You can also type the short ticket code. The scanner says at once if a ticket was already used.']),
    (id: 'tell-guests', topic: 'host', question: 'How do I tell everyone about a change?', answer: ['Tap the megaphone next to your event. The message appears on the event\'s feed and as a notification for everyone with a ticket.']),
    (id: 'edit-live-event', topic: 'host', question: 'Can I change an event after it\'s published?', answer: ['Yes. If you change the time or place, ticket holders are told automatically. You can\'t change the price of a ticket type once some are sold. Add a new type instead.']),
    (id: 'cancel-event', topic: 'host', question: 'What happens if I cancel my event?', answer: ['Every paid booking is refunded in full, including the booking fee, and everyone is told the reason you give. It can\'t be undone.']),
  ];

  static const aboutPrompts = [
    'What do you spend your best hours on?',
    'What could you talk about for an hour?',
    'What kind of people do you hope to meet?',
    'What are you learning right now?',
    'Which event would you never miss?',
  ];

  static const guidelines = [
    (id: 'be-real', title: 'Be yourself', body: 'Use your own name and photo. Don\'t pretend to be another person, company or event.'),
    (id: 'be-kind', title: 'Be kind', body: 'Disagree with ideas, not with people. No insults, threats or pile-ons, in public or in private.'),
    (id: 'no-hate', title: 'No hate', body: 'Nobody is attacked here for their religion, caste, gender, sexuality, disability, language, region or nationality.'),
    (id: 'ask-first', title: 'Ask first', body: 'Ask before you take someone\'s photo, share their contact details or tag them. No answer means no.'),
    (id: 'no-harassment', title: 'Take no for an answer', body: 'If someone doesn\'t reply or says no, stop. Making a new account to reach them again gets both accounts closed.'),
    (id: 'no-spam', title: 'Don\'t spam', body: 'Connecting is for people you met or want to meet. Mass messages, sales pitches and link dropping are not.'),
    (id: 'honest-events', title: 'Honest events', body: 'Describe the event you will really run: the right price, place, line-up and age limit. Tell people quickly when something changes.'),
    (id: 'honest-reviews', title: 'Honest reviews', body: 'Review what you saw yourself. Don\'t trade, buy or sell reviews, and don\'t review your own event.'),
    (id: 'legal-and-safe', title: 'Legal and safe', body: 'No weapons, illegal drugs, stolen goods, fake tickets or anything that puts people at risk.'),
    (id: 'adults-only', title: '18 and over', body: 'BIGSHOR is for adults. Never post sexual content, and report anyone who seems to be under 18.'),
    (id: 'what-happens', title: 'What happens when rules are broken', body: 'The team can hide a post, pause an account or close it, and can stop an event. Serious cases may be passed to the police.'),
  ];

  static const headlineIdeas = [
    'Product designer who loves live music',
    'Founder in climate tech',
    'Student, looking for my first internship',
    'Teacher by day, comic by night',
    'New in Bengaluru and saying yes to things',
    'Runner, reader, terrible cook',
  ];

  static const helplines = [
    (name: 'Emergency (police, fire, ambulance)', number: '112'),
    (name: 'Women\'s helpline', number: '181'),
    (name: 'Cyber crime', number: '1930'),
    (name: 'Tele-MANAS mental health support', number: '14416'),
  ];

  static const quickReplies = [
    'On my way!',
    'I\'m at the entrance.',
    'Running 10 minutes late.',
    'Save me a seat, please.',
    'Thank you!',
    'See you there.',
    'Can we talk later?',
    'Sounds good.',
  ];

  static const safetyTips = [
    (when: 'before', title: 'Read the reviews', body: 'Look at the organizer\'s earlier events and what people said about them.'),
    (when: 'before', title: 'Tell someone', body: 'Let a friend know where you\'re going and when you expect to be back.'),
    (when: 'before', title: 'Pay in the app', body: 'Money sent outside BIGSHOR can\'t be refunded by us.'),
    (when: 'before', title: 'Plan the way home', body: 'Check the last metro or bus, or book a cab before your phone runs low.'),
    (when: 'before', title: 'Charge your phone', body: 'Your ticket, your map and your way home are all on it.'),
    (when: 'during', title: 'Meet in public first', body: 'Meet new people in the venue, not at a private place.'),
    (when: 'during', title: 'Watch your drink', body: 'Keep it with you, and leave it if you didn\'t see it being poured.'),
    (when: 'during', title: 'Know the exits', body: 'Take ten seconds when you arrive to see where they are.'),
    (when: 'during', title: 'Drink water', body: 'Heat and crowds are tiring. Drink before you feel thirsty.'),
    (when: 'during', title: 'Trust the feeling', body: 'If something seems wrong, leave. You don\'t owe anyone a reason.'),
    (when: 'after', title: 'Share your trip', body: 'Use the share button in your cab app so a friend can follow the ride.'),
    (when: 'after', title: 'Say what happened', body: 'Report anything that made you feel unsafe. It helps the next person.'),
  ];

  static const starters = {
    'before': ['Is this your first time at one of these?', 'Anyone travelling from the same side of town?', 'What are you most looking forward to?', 'Who has been to this venue before? Any tips?', 'Coming alone. Anyone up for meeting at the entrance?', 'What made you book this one?'],
    'during': ['What brought you here today?', 'Which part has been your favourite so far?', 'How do you know the organizer?', 'What do you do when you\'re not at events?', 'Seen anyone here I should meet?', 'Is there a good place to eat nearby afterwards?'],
    'after': ['Good to meet you today. Shall we stay in touch?', 'What was the best part for you?', 'You mentioned something I\'d like to hear more about.', 'Are you going to the next one?', 'Here is the link I promised.', 'Coffee next week?'],
    'direct': ['Hi! We met at the event. How was the rest of your evening?', 'Thanks for connecting. What are you working on these days?', 'Would you like to go to an event together some time?', 'I enjoyed our chat. Where can I read more about what you do?'],
  };

  static const categoryGuides = [
    (slug: 'concerts', name: 'Concerts', line: 'Live music, from small rooms to open-air stages.', expect: 'Support acts often play first, so the main artist may start an hour after doors.', bring: ['Ear plugs', 'A light jacket for open-air stages', 'Your ticket, opened once at home'], firstTime: 'Stand to the side of the stage. It\'s less crowded and the sound is often just as good.'),
    (slug: 'comedy', name: 'Comedy', line: 'Stand-up, improv and open mics.', expect: 'Shows start on time and late arrivals become part of the act. Phones go away.', bring: ['A good mood', 'ID, as some rooms serve alcohol'], firstTime: 'Sit in the second row or further back if you don\'t want to be spoken to.'),
    (slug: 'business', name: 'Business', line: 'Talks, mixers and founder meetups.', expect: 'Expect short talks, then an hour of people standing with coffee. That hour is the point.', bring: ['A one-line answer to "what do you do?"', 'Your BIGSHOR code, for swapping contacts'], firstTime: 'Arrive early. It\'s easier to join a group of three than a room of a hundred.'),
    (slug: 'workshops', name: 'Workshops', line: 'Learn something with your hands or your head.', expect: 'Small groups and lots of doing. Materials are usually included, so check the description.', bring: ['Clothes that can get dirty', 'A notebook', 'Questions'], firstTime: 'Tell the host it\'s your first time. They will come by more often.'),
    (slug: 'meetups', name: 'Meetups', line: 'People with one thing in common.', expect: 'Informal and friendly, often with regulars who like new faces.', bring: ['Something to share, if the host asks', 'Cash or UPI for your own food'], firstTime: 'Ask someone how they found the group. It always starts a conversation.'),
    (slug: 'sports', name: 'Sports', line: 'Play, run or cheer.', expect: 'Games are mixed ability unless the page says otherwise. Warm-up starts at the time shown.', bring: ['Sports shoes', 'Water', 'A towel and a spare T-shirt'], firstTime: 'Say honestly how much you\'ve played. Teams work out better.'),
    (slug: 'outdoors', name: 'Outdoors', line: 'Treks, rides and walks.', expect: 'Early starts, and weather that changes. The organizer decides if it\'s safe to go.', bring: ['Shoes with grip', 'At least 2 litres of water', 'A torch for night treks', 'Any medicine you need'], firstTime: 'Pick a level below what you think you can do.'),
    (slug: 'exhibitions', name: 'Exhibitions', line: 'Art, design and trade shows.', expect: 'Come and go as you like. Mornings on weekdays are the quietest.', bring: ['Comfortable shoes', 'Headphones for audio guides'], firstTime: 'Look at five things properly rather than fifty in a hurry.'),
    (slug: 'technology', name: 'Technology', line: 'Developer meetups, demos and hackathons.', expect: 'Talks assume some knowledge, but questions of every level are welcome.', bring: ['A laptop and charger for hands-on sessions', 'Something you\'re building, however small'], firstTime: 'Talk to a speaker right after their talk. They expect it.'),
    (slug: 'food-and-drink', name: 'Food and drink', line: 'Tastings, supper clubs and food walks.', expect: 'Portions add up across an evening. Menus are set in advance.', bring: ['An empty stomach', 'A note of any allergy, sent to the host before the day'], firstTime: 'Don\'t fill up at the first stop.'),
    (slug: 'theatre-and-dance', name: 'Theatre and dance', line: 'Plays, dance and spoken word.', expect: 'Doors close when the show begins. Latecomers wait for a break.', bring: ['A layer for cold halls', 'Tissues, for some plays'], firstTime: 'Read the summary first. You\'ll follow the story better.'),
    (slug: 'health-and-wellness', name: 'Health and wellness', line: 'Yoga, runs, breathing and rest.', expect: 'Go at your own pace. Nobody is watching you.', bring: ['A mat, if the page says so', 'Water', 'Loose clothes'], firstTime: 'Tell the instructor about injuries before you start.'),
    (slug: 'festivals', name: 'Festivals', line: 'A full day, or several, of music, film or culture.', expect: 'Several things happen at once. Choose two or three you\'d hate to miss.', bring: ['Sunscreen and a cap', 'A power bank', 'A refillable bottle, if allowed'], firstTime: 'Agree on a meeting point with friends. Networks get slow in crowds.'),
    (slug: 'books-and-talks', name: 'Books and talks', line: 'Authors, readings and ideas.', expect: 'Usually an hour of conversation, then questions and signing.', bring: ['Your copy of the book', 'One good question'], firstTime: 'Sit near the aisle if you want to be first in the signing queue.'),
  ];

  static const cityGuides = [
    (slug: 'bengaluru', name: 'Bengaluru', gettingAround: 'Traffic is slowest between 8 and 11 am and 5 and 9 pm. Namma Metro is often faster than a cab.', weather: 'Evenings are cool for most of the year. Carry a light layer, and an umbrella from June to October.'),
    (slug: 'mumbai', name: 'Mumbai', gettingAround: 'Local trains are the quickest way across the city but very full at rush hour. The metro is calmer.', weather: 'June to September is monsoon season. Check for waterlogging before you leave.'),
    (slug: 'delhi', name: 'Delhi', gettingAround: 'The Delhi Metro reaches most venues, and the first coach is for women.', weather: 'Summers are very hot and winter evenings cold. Check the air quality for outdoor events from October to January.'),
    (slug: 'hyderabad', name: 'Hyderabad', gettingAround: 'The metro links the old city side, Ameerpet and Hitec City. Leave extra time for cabs near Gachibowli in the evening.', weather: 'April and May are hot. Outdoor events usually start after sunset.'),
    (slug: 'chennai', name: 'Chennai', gettingAround: 'The metro runs to the airport and Central station. MTC buses fill the gaps.', weather: 'Humid all year. The heaviest rain comes from October to December.'),
    (slug: 'pune', name: 'Pune', gettingAround: 'Autos and cabs are easiest. The metro covers a growing part of the city.', weather: 'Pleasant from November to February. Treks around Pune are green and slippery from July to September.'),
    (slug: 'kolkata', name: 'Kolkata', gettingAround: 'The metro runs north to south and under the Hooghly to Howrah. Trams and yellow taxis are a treat, not a shortcut.', weather: 'Durga Puja, in September or October, fills the streets. Plan for crowds and road closures.'),
    (slug: 'jaipur', name: 'Jaipur', gettingAround: 'Autos are easy to find in the old city. Agree the fare or use an app.', weather: 'Days are hot from April to June. Winter mornings are cold enough for a jacket.'),
  ];

  static const glossary = [
    (term: 'Attendee list', meaning: 'People with a ticket who chose to be seen by others at the event.'),
    (term: 'Booking fee', meaning: 'A small charge on paid tickets, with GST, shown before you pay.'),
    (term: 'Check-in', meaning: 'Scanning a ticket at the door. A ticket can be checked in once.'),
    (term: 'Connection', meaning: 'Someone who accepted your request, or whose request you accepted. Connections can message each other.'),
    (term: 'Early bird', meaning: 'A cheaper ticket type that ends on a date or after a number of sales.'),
    (term: 'Hold', meaning: 'Seats kept for you for 10 minutes while you pay.'),
    (term: 'Organizer', meaning: 'The person, company, venue or community that runs an event.'),
    (term: 'Payout', meaning: 'Ticket money sent to the organizer after the event.'),
    (term: 'Promo code', meaning: 'A word that takes money off one event\'s tickets.'),
    (term: 'Refund window', meaning: 'How long before the start you can cancel, and how much comes back.'),
    (term: 'Ticket code', meaning: 'The short text under a QR code, for typing in when a scanner can\'t read it.'),
    (term: 'Ticket type', meaning: 'A kind of ticket with its own price and number, such as General or Front row.'),
    (term: 'Verified', meaning: 'BIGSHOR has checked who this person or organizer is.'),
  ];

  static const announcements = [
    (name: 'Doors and entry', title: 'Doors open at [time]', body: 'Entry is from [gate]. Please have your BIGSHOR ticket open before you reach the door. It works without internet once you\'ve opened it.'),
    (name: 'How to get there', title: 'Getting to [venue]', body: 'The nearest metro station is [station]. Parking is [details]. If you\'re taking a cab, ask for [landmark].'),
    (name: 'What to bring', title: 'What to bring', body: 'Please bring [things]. You won\'t need [things], because we\'ll have them there.'),
    (name: 'Time change', title: 'New start time: [time]', body: 'We\'ve moved the start to [time] because [reason]. Your ticket stays valid. If the new time doesn\'t work for you, you can cancel from your ticket under the event\'s refund policy.'),
    (name: 'Weather', title: 'Weather update', body: 'Rain is forecast for [day]. The event goes ahead [indoors / as planned]. Bring [umbrella / jacket] and leave some extra time.'),
    (name: 'Running late', title: 'We\'re running a little late', body: 'We\'ll start at [time] instead. The door is open, so come in and get comfortable.'),
    (name: 'Thank you', title: 'Thank you for coming', body: 'It was good to have you with us. If you have a minute, leave a review on the event page. It helps us plan the next one.'),
    (name: 'Next event', title: 'Our next event', body: 'We\'re back on [date] with [event]. Find it on our BIGSHOR page.'),
  ];

  static const checklist = [
    (id: 'goal', daysBefore: 60, task: 'Write one sentence that says who the event is for and what they leave with'),
    (id: 'budget', daysBefore: 60, task: 'List every cost, then add 10% for surprises'),
    (id: 'date', daysBefore: 60, task: 'Check the date against holidays, exams, elections and big matches'),
    (id: 'venue', daysBefore: 56, task: 'Visit the venue at the same hour as your event'),
    (id: 'access', daysBefore: 56, task: 'Check step-free entry, toilets and seating for people who can\'t stand'),
    (id: 'permits', daysBefore: 49, task: 'Ask the venue which permissions you need for music, food, alcohol and crowds'),
    (id: 'speakers', daysBefore: 45, task: 'Confirm speakers or artists in writing'),
    (id: 'page', daysBefore: 42, task: 'Publish the event page with a clear picture and an honest description'),
    (id: 'early-bird', daysBefore: 42, task: 'Open early bird tickets'),
    (id: 'promo', daysBefore: 35, task: 'Give partners a promo code each, so you can see who brings people'),
    (id: 'announce', daysBefore: 35, task: 'Announce it to people who came last time'),
    (id: 'insurance', daysBefore: 30, task: 'Decide if you need event insurance'),
    (id: 'volunteers', daysBefore: 21, task: 'Find volunteers for the door, the stage and questions'),
    (id: 'food', daysBefore: 21, task: 'Confirm food numbers and mark veg, non-veg, vegan and Jain options'),
    (id: 'sound', daysBefore: 14, task: 'List every microphone, cable and screen you need, and who brings it'),
    (id: 'first-aid', daysBefore: 14, task: 'Agree who has first-aid training, and find the nearest hospital'),
    (id: 'signs', daysBefore: 10, task: 'Print signs for the entrance, toilets and exits'),
    (id: 'agenda', daysBefore: 7, task: 'Share the final agenda and how to get there'),
    (id: 'reminder', daysBefore: 3, task: 'Send a reminder with parking, entry time and what to bring'),
    (id: 'scanner', daysBefore: 2, task: 'Sign in on every phone that will scan, and test one ticket'),
    (id: 'power', daysBefore: 1, task: 'Charge phones and power banks for the door team'),
    (id: 'briefing', daysBefore: 1, task: 'Brief the team: who decides, who to call, where people leave in an emergency'),
    (id: 'arrive', daysBefore: 0, task: 'Arrive two hours early and walk the route a guest will take'),
    (id: 'door', daysBefore: 0, task: 'Open the door on time, even if the stage isn\'t ready'),
    (id: 'photos', daysBefore: 0, task: 'Tell people if photos are being taken, and how to opt out'),
    (id: 'thanks', daysBefore: -1, task: 'Thank everyone who came, and share photos or slides'),
    (id: 'reviews', daysBefore: -2, task: 'Ask for a review while people still remember'),
    (id: 'learn', daysBefore: -3, task: 'Write down three things to keep and three to change'),
    (id: 'money', daysBefore: -7, task: 'Compare what you spent with the budget'),
    (id: 'next', daysBefore: -14, task: 'Announce the next one'),
  ];

  static const descriptions = [
    (name: 'Concert', body: '[Artist] plays [venue] on [date], with [support act] opening.\n\nExpect [style of music] and a set of about [length]. The room is [standing / seated] and holds [number] people.\n\nDoors open at [time]. The main set starts around [time].'),
    (name: 'Workshop', body: 'Spend [length] learning [skill] with [host], who has [experience].\n\nBy the end you will have made [thing] and know how to [skill].\n\nNo experience needed. We provide [materials]. Please bring [things].'),
    (name: 'Meetup', body: 'An easy evening for people who care about [topic].\n\nWe start with [short activity], then there is plenty of time to talk. Come alone or with a friend.\n\nFirst time? Look for [host] near the entrance, who will introduce you.'),
    (name: 'Talk', body: '[Speaker] talks about [topic]: why it matters, what most people get wrong, and what to do about it.\n\nThe talk is [length] long, with [length] for questions.'),
    (name: 'Trek or walk', body: 'A [distance] km [trek / walk] to [place], led by [guide].\n\nThe difficulty is [easy / moderate / hard], with [height] m of climbing. We meet at [place] at [time] and are back by [time].\n\nBring [things]. We decide by [time] on the day if the weather is safe.'),
    (name: 'Comedy night', body: '[Number] comics, one mic, about [length].\n\nThe line-up: [names]. Some jokes are for adults, and all of them are for fun.\n\nDoors close at [time], so don\'t be late.'),
  ];

  static const organizerGuides = [
    (id: 'write-a-title', title: 'Write a title people can find', body: ['Say what it is before you say how good it is. "Beginner pottery class" beats "An unforgettable clay journey".', 'Keep it under 60 characters, so it isn\'t cut off on a phone.', 'Leave out the date and city. They are already shown.']),
    (id: 'choose-a-price', title: 'Choose a ticket price', body: ['Add up your costs and divide by the number of people you\'re sure will come, not by the size of the room.', 'Two or three ticket types are enough. More makes people stop and think.', 'An early bird price should save at least 20%, or people won\'t notice it.']),
    (id: 'pick-a-picture', title: 'Pick a cover picture', body: ['Use a wide photo with one clear subject. Text on the picture is hard to read on a phone.', 'Use photos you took or have permission to use.', 'Show the kind of people who come. New guests look for someone like them.']),
    (id: 'free-events', title: 'Run a free event that people come to', body: ['Fewer people turn up to free events than book, so plan for empty seats.', 'Ask people to cancel if they can\'t come, and remind them the day before.', 'A small price often brings more people through the door than no price.']),
    (id: 'welcome-everyone', title: 'Welcome everyone', body: ['Say on the page if there are steps, loud sound, flashing lights or standing room only.', 'Offer water and a quiet place to sit.', 'Put someone friendly at the door whose only job is to greet people.']),
    (id: 'door-queue', title: 'Keep the queue short', body: ['One phone scans about 10 people a minute when tickets are open. Use the door planner to see how many phones you need.', 'Ask people to open their ticket while they wait.', 'Send ticket problems to a second person, so the line keeps moving.']),
    (id: 'when-it-rains', title: 'Have a plan for rain', body: ['Decide the day before, not an hour before.', 'Tell everyone once, clearly, with the new plan.', 'If it isn\'t safe, cancel. Everyone is refunded, and people remember that you put them first.']),
    (id: 'after-the-event', title: 'What to do the day after', body: ['Thank people while they still feel it.', 'Read every review, including the bad ones, and look for what two people said.', 'Choose the date of the next event before the energy fades.']),
  ];

  static const whatsNew = [
    (version: '1.2.0', title: 'Find events your way', body: 'Filter by date, time of day, price and city, save a search, and pick up where you left off with Recently viewed.'),
    (version: '1.2.0', title: 'Easier to read', body: 'Larger text, stronger contrast, less movement and a 24-hour clock, all in Settings.'),
    (version: '1.2.0', title: 'Help inside the app', body: 'Answers to common questions, safety tips and community guidelines, with a search box. They work offline.'),
    (version: '1.2.0', title: 'More from your ticket', body: 'See it full screen at the door, add the event to any calendar and split the cost with friends.'),
    (version: '1.2.0', title: 'Meet people faster', body: 'Swap profiles by scanning a code, start a chat with a suggested question and search inside a conversation.'),
    (version: '1.2.0', title: 'Host your own event', body: 'Create an organizer page, set up events and ticket types, and plan with checklists, templates and calculators.'),
    (version: '1.1.0', title: 'Tickets that work offline', body: 'Codes are kept on your phone, so a venue with no signal is no problem.'),
    (version: '1.1.0', title: 'Saved events and notifications', body: 'Keep events for later and hear when something changes.'),
  ];

  static const yourData = [
    (title: 'What you give us', body: 'Your name, username, date of birth, city and what you write on your profile. Your email or phone number, to sign you in.'),
    (title: 'What others see', body: 'Your name, photo and headline, and only the profile sections you open to them. Your date of birth, email and phone number are never shown.'),
    (title: 'Who sees you at an event', body: 'Nobody, unless you turn on the attendee list for that event. The organizer can see who booked, so they can run the door.'),
    (title: 'Payments', body: 'Razorpay handles the payment. BIGSHOR stores the amount, the order and its status, never your card number or UPI PIN.'),
    (title: 'Your messages', body: 'Only the people in a conversation can read it. If someone reports a message, the BIGSHOR team can read the reported message.'),
    (title: 'On this phone', body: 'Tickets, searches, recently viewed events, notes and unsent messages stay on this phone. Signing out removes them.'),
    (title: 'Leaving', body: 'Delete your account in Settings at any time. We keep payment records without your profile, because tax law asks for it.'),
  ];
}
