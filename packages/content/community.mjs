// Community guidelines, safety advice and things to say. Plain advice, not legal terms.
export const guidelines = [
  ["be-real", "Be yourself", "Use your own name and photo. Don't pretend to be another person, company or event."],
  ["be-kind", "Be kind", "Disagree with ideas, not with people. No insults, threats or pile-ons, in public or in private."],
  ["no-hate", "No hate", "Nobody is attacked here for their religion, caste, gender, sexuality, disability, language, region or nationality."],
  ["ask-first", "Ask first", "Ask before you take someone's photo, share their contact details or tag them. No answer means no."],
  ["no-harassment", "Take no for an answer", "If someone doesn't reply or says no, stop. Making a new account to reach them again gets both accounts closed."],
  ["no-spam", "Don't spam", "Connecting is for people you met or want to meet. Mass messages, sales pitches and link dropping are not."],
  ["honest-events", "Honest events", "Describe the event you will really run: the right price, place, line-up and age limit. Tell people quickly when something changes."],
  ["honest-reviews", "Honest reviews", "Review what you saw yourself. Don't trade, buy or sell reviews, and don't review your own event."],
  ["legal-and-safe", "Legal and safe", "No weapons, illegal drugs, stolen goods, fake tickets or anything that puts people at risk."],
  ["adults-only", "18 and over", "BIGSHOR is for adults. Never post sexual content, and report anyone who seems to be under 18."],
  ["what-happens", "What happens when rules are broken", "The team can hide a post, pause an account or close it, and can stop an event. Serious cases may be passed to the police."],
].map(([id, title, body]) => ({ id, title, body }));

export const safetyTips = [
  ["before", "Read the reviews", "Look at the organizer's earlier events and what people said about them."],
  ["before", "Tell someone", "Let a friend know where you're going and when you expect to be back."],
  ["before", "Pay in the app", "Money sent outside BIGSHOR can't be refunded by us."],
  ["before", "Plan the way home", "Check the last metro or bus, or book a cab before your phone runs low."],
  ["before", "Charge your phone", "Your ticket, your map and your way home are all on it."],
  ["during", "Meet in public first", "Meet new people in the venue, not at a private place."],
  ["during", "Watch your drink", "Keep it with you, and leave it if you didn't see it being poured."],
  ["during", "Know the exits", "Take ten seconds when you arrive to see where they are."],
  ["during", "Drink water", "Heat and crowds are tiring. Drink before you feel thirsty."],
  ["during", "Trust the feeling", "If something seems wrong, leave. You don't owe anyone a reason."],
  ["after", "Share your trip", "Use the share button in your cab app so a friend can follow the ride."],
  ["after", "Say what happened", "Report anything that made you feel unsafe. It helps the next person."],
  ["before", "Check the age limit", "Bring an ID that shows your date of birth, so you aren't turned away."],
  ["before", "Read the house rules", "They say which bags, bottles and cameras are allowed in."],
  ["before", "Look at the venue on a map", "See which streets are busy, and where a cab can stop."],
  ["before", "Keep your address private", "Give a landmark near you, not your home, until you know someone well."],
  ["before", "Save the numbers you need", "A friend, your cab app and 112. Add them to your emergency card in the app."],
  ["before", "Check the forecast", "Heat, rain and bad air change what you should bring, or if you should go."],
  ["during", "Keep your bag closed", "Wear it in front of you in a crowd, and never hang it on a chair."],
  ["during", "Move sideways in a crush", "If a crowd gets tight, keep your arms in front of your chest and work your way to the edge."],
  ["during", "Protect your ears", "If you have to shout to be heard, step back from the speakers or use ear plugs."],
  ["during", "Look out for each other", "If someone looks lost or unwell, ask if they need help and find staff."],
  ["during", "Keep your phone locked", "Hand it to nobody, even for a photo. Take the photo for them instead."],
  ["during", "Say no once", "To a drink, a dance or a number. Once is enough, and staff will back you up."],
  ["after", "Check your seat before you go", "Phone, wallet, keys, bag, bottle."],
  ["after", "Sit in the back of the cab", "Check the number plate and the driver's photo before you get in."],
  ["after", "Tell someone you're home", "One message, so nobody lies awake."],
  ["after", "Take time before you meet again", "Chat here first. Choose a public place for the first time you meet."],
  ["after", "Look after your ears and feet", "Ringing that lasts more than a day is a reason to see a doctor."],
  ["after", "Don't share the crowd", "Ask before you tag people or post their faces."],
].map(([when, title, body]) => ({ when, title, body }));

export const helplines = [
  { name: "Emergency (police, fire, ambulance)", number: "112" },
  { name: "Women's helpline", number: "181" },
  { name: "Cyber crime", number: "1930" },
  { name: "Tele-MANAS mental health support", number: "14416" },
];

export const starters = {
  before: ["Is this your first time at one of these?", "Anyone travelling from the same side of town?", "What are you most looking forward to?", "Who has been to this venue before? Any tips?", "Coming alone. Anyone up for meeting at the entrance?", "What made you book this one?", "What should a first-timer know?", "Is anyone sharing a cab from the station?", "What are you wearing?", "I'm coming on my own. Who else is?", "Which session will you not miss?"],
  during: ["What brought you here today?", "Which part has been your favourite so far?", "How do you know the organizer?", "What do you do when you're not at events?", "Seen anyone here I should meet?", "Is there a good place to eat nearby afterwards?", "Where are you sitting?", "What did you think of that last part?", "Shall we get some water?", "Is this your kind of thing, or did a friend bring you?", "Which speaker should I talk to?"],
  after: ["Good to meet you today. Shall we stay in touch?", "What was the best part for you?", "You mentioned something I'd like to hear more about.", "Are you going to the next one?", "Here is the link I promised.", "Coffee next week?", "Did you get home safely?", "What will you do differently after today?", "Here are the photos I took.", "Which part would you tell a friend about?", "Shall we go to the next one together?"],
  direct: ["Hi! We met at the event. How was the rest of your evening?", "Thanks for connecting. What are you working on these days?", "Would you like to go to an event together some time?", "I enjoyed our chat. Where can I read more about what you do?", "What are you listening to these days?", "How did you get into what you do?", "I saw you're going to the same event. Shall we meet at the entrance?", "Do you know a good place to work from near you?"],
};

export const quickReplies = ["On my way!", "I'm at the entrance.", "Running 10 minutes late.", "Save me a seat, please.", "Thank you!", "See you there.", "Can we talk later?", "Sounds good.", "I'll be there in 5 minutes.", "I'm near the stage.", "Which gate are you at?", "Can't make it, sorry!", "Yes, I'd love to.", "Let me check and tell you.", "Which row are you in?", "Good night, get home safe.", "Congratulations!", "Happy birthday!"];

export const headlineIdeas = ["Product designer who loves live music", "Founder in climate tech", "Student, looking for my first internship", "Teacher by day, comic by night", "New in Bengaluru and saying yes to things", "Runner, reader, terrible cook", "Nurse on weekdays, dancer on weekends", "Architect who sketches on napkins", "Backend developer, front-row fan", "Trying every filter coffee in the city", "Baker who gives away the first batch", "Reads more than is healthy", "Runs a small shop, dreams of a big one", "Looking for a badminton partner", "Photographer of ordinary things", "Retired, and busier than ever", "Learning Kannada, one auto ride at a time", "Volunteer, organizer, tea drinker"];

export const aboutPrompts = ["What do you spend your best hours on?", "What could you talk about for an hour?", "What kind of people do you hope to meet?", "What are you learning right now?", "Which event would you never miss?", "What did you move here for?", "What are you better at than you admit?", "Which three places in your city do you love?", "What would you like help with?", "How do your friends describe you?", "What are you looking for right now?", "What did you do last weekend?", "What do you collect, fix, grow or cook?"];

/** Openers for the event feed, for when the box is empty. */
export const postIdeas = ["Hi, I'm new here. Say hello if you see me!", "Travelling from [area]. Anyone want to share a cab?", "What are you looking forward to most?", "First time at this venue. Any tips?", "Looking for two people to make a team.", "I have a question for people who came last time.", "Best place to eat nearby?", "Here's a photo from today.", "Found something at the venue. Is it yours?", "Thank you to the organizers. That was a good evening."];

/** One line on Home each day. */
export const dailyTips = [
  "Hold down a message to react to it, copy it or report it.",
  "Tap the cover photo on an event page to see it full screen.",
  "Star the sessions you want in an agenda, and My plan shows only those.",
  "Share a ticket's date with your calendar from the ticket itself.",
  "Follow an organizer you liked, and their next event finds you.",
  "Make a packing list for an event, so you leave nothing at home.",
  "The door view on your ticket makes the screen bright and the code large.",
  "Split the cost of a booking with friends from the ticket.",
  "Save a search in Explore, and run it again with one tap.",
  "Your BIGSHOR code swaps profiles without typing anything.",
  "Write a private note on someone's profile, so you remember where you met.",
  "Use conversation cards when the table goes quiet.",
  "Work out when to leave with the travel planner in Tools for going out.",
  "Going alone? Open the People tab and see who else chose to be seen.",
  "Turn on data saver in Settings when you're travelling.",
  "Fill in your emergency card. It stays on your phone and opens offline.",
  "Choose your interests, and Home suggests events that fit them.",
  "Reviews help small organizers more than anything else you can do.",
  "Ask the organizer a question on the event page. Everyone sees the answer.",
  "Make text larger in Settings, on top of what your phone already does.",
];
