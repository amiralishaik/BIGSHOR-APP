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
].map(([when, title, body]) => ({ when, title, body }));

export const helplines = [
  { name: "Emergency (police, fire, ambulance)", number: "112" },
  { name: "Women's helpline", number: "181" },
  { name: "Cyber crime", number: "1930" },
  { name: "Tele-MANAS mental health support", number: "14416" },
];

export const starters = {
  before: ["Is this your first time at one of these?", "Anyone travelling from the same side of town?", "What are you most looking forward to?", "Who has been to this venue before? Any tips?", "Coming alone. Anyone up for meeting at the entrance?", "What made you book this one?"],
  during: ["What brought you here today?", "Which part has been your favourite so far?", "How do you know the organizer?", "What do you do when you're not at events?", "Seen anyone here I should meet?", "Is there a good place to eat nearby afterwards?"],
  after: ["Good to meet you today. Shall we stay in touch?", "What was the best part for you?", "You mentioned something I'd like to hear more about.", "Are you going to the next one?", "Here is the link I promised.", "Coffee next week?"],
  direct: ["Hi! We met at the event. How was the rest of your evening?", "Thanks for connecting. What are you working on these days?", "Would you like to go to an event together some time?", "I enjoyed our chat. Where can I read more about what you do?"],
};

export const quickReplies = ["On my way!", "I'm at the entrance.", "Running 10 minutes late.", "Save me a seat, please.", "Thank you!", "See you there.", "Can we talk later?", "Sounds good."];

export const headlineIdeas = ["Product designer who loves live music", "Founder in climate tech", "Student, looking for my first internship", "Teacher by day, comic by night", "New in Bengaluru and saying yes to things", "Runner, reader, terrible cook"];

export const aboutPrompts = ["What do you spend your best hours on?", "What could you talk about for an hour?", "What kind of people do you hope to meet?", "What are you learning right now?", "Which event would you never miss?"];
