// Longer planning material for people who run events. General advice, not legal, tax or safety certification.
/** [minutes from the start of the event, what happens] */
export const runSheets = [
  ["meetup", "Meetup, 2 hours", [[-60, "Team arrives, signs go up"], [-15, "Doors open, someone greets at the entrance"], [0, "Welcome, and how the evening works"], [10, "Warm-up in pairs"], [30, "Main activity or short talks"], [75, "Open time to talk"], [110, "Thank you, and the date of the next one"], [120, "Close, tidy up"]]],
  ["talk", "Talk, 90 minutes", [[-60, "Test sound, slides and the clicker"], [-30, "Doors open"], [0, "Welcome and introduction of the speaker"], [5, "Talk"], [50, "Questions"], [70, "Thanks, then tea and conversation"], [90, "Close"]]],
  ["workshop", "Workshop, 3 hours", [[-75, "Set up tables and lay out materials"], [-15, "Doors open, name tags"], [0, "Welcome, safety and the plan"], [15, "Show the first step"], [30, "Everyone tries, host walks round"], [80, "Break"], [95, "Second step and finishing"], [165, "Show and tell"], [175, "Photos, thanks and feedback"], [180, "Close, clean up"]]],
  ["concert", "Concert, 3 hours", [[-240, "Load in and stage build"], [-150, "Sound check, main artist first"], [-60, "Door team briefing"], [-45, "Doors open"], [0, "Support act"], [40, "Changeover"], [60, "Main artist"], [165, "Encore"], [180, "House lights on, exits open"], [195, "Load out"]]],
  ["comedy", "Comedy night, 2 hours", [[-60, "Sound and light check"], [-30, "Doors open, seat people from the front"], [0, "Host warms up the room"], [15, "First set"], [50, "Break"], [65, "Second set"], [85, "Headliner"], [120, "Thanks, and the way out"]]],
  ["conference", "One-day conference", [[-90, "Registration desk ready"], [-60, "Doors open, breakfast"], [0, "Opening"], [20, "Keynote"], [65, "Short break"], [80, "Morning sessions"], [180, "Lunch"], [240, "Afternoon sessions"], [330, "Tea"], [350, "Panel"], [400, "Closing and thanks"], [420, "Drinks and conversation"]]],
  ["trek", "Day trek", [[-45, "Leaders meet, check the weather and the first aid kit"], [-15, "Head count and bag check"], [0, "Safety talk, then start walking"], [60, "First water stop and head count"], [150, "Summit or turning point"], [180, "Food"], [210, "Start back, leader at the front and one at the end"], [330, "Final head count"]]],
  ["screening", "Film screening with a talk", [[-60, "Test the whole first five minutes, with sound"], [-30, "Doors open"], [0, "Short introduction"], [10, "Film"], [130, "Lights up slowly, two-minute stretch"], [135, "Conversation with the guest"], [160, "Questions"], [180, "Close"]]],
].map(([id, name, steps]) => ({ id, name, minutes: steps.map((s) => s[0]), steps: steps.map((s) => s[1]) }));

/** What to have in place, by theme. Tick them off in the app. */
export const hostChecks = {
  "Safety": ["Exits are open, lit and not blocked by chairs or equipment", "Fire extinguishers are where the plan says, and in date", "Everyone on the team knows who decides to stop the event", "The number of people allowed in the room is written down and counted", "Cables are taped down or run overhead", "Someone with first-aid training is there from doors to close", "The nearest hospital and the way there are known", "There is a plan for rain, heat and power cuts", "Drinking water is free and easy to find", "The stage, lights and speakers were checked by the person who put them up", "There is a quiet place for someone who feels unwell", "The team has one place to write down anything that goes wrong", "The way out to the road is lit after dark", "People can leave without passing through the crowd coming in"],
  "Access": ["There is a step-free way in, and a sign that shows it", "Somebody checked that the lift works today", "There are seats for people who can't stand", "There is space for a wheelchair with a friend beside it", "There is an accessible toilet, and it isn't used for storage", "The event page says how loud, bright and crowded it gets", "Speakers use a microphone, even in a small room", "Slides are read out, not just shown", "Text on signs can be read from three metres", "Helpers know that a guide dog or a carer comes in too", "There is a number to call about access before the day"],
  "Less waste": ["Tickets are on phones, not on paper", "People are told to bring a bottle, and there's a place to fill it", "Food is ordered for the people who will come, not for every ticket", "There is a plan for leftover food", "Signs have no date on them, so they can be used again", "Bins for wet and dry waste stand next to each other", "Plates and cups are washed or compostable", "The page says how to come by metro, bus or bicycle", "Banners are borrowed or made to be reused"],
  "Welcome": ["Someone's only job is to say hello", "Name tags have the first name large", "First-timers know who to ask", "Music is quiet enough to talk over at the start", "There is something to do for people who arrive alone", "House rules are on the wall and said once from the stage", "Food is labelled veg, non-veg, vegan, Jain and with common allergens", "People are told if photos are being taken"],
};

export const teamRoles = [
  ["door-lead", "Door lead", ["Opens the door on time and decides when it closes", "Gives each scanner a line and a break", "Sends ticket problems to one side, so the queue keeps moving", "Tells the host how many people are in, every fifteen minutes"]],
  ["scanner", "Ticket scanner", ["Signs in and scans a test ticket an hour before", "Asks people to open their ticket and turn the brightness up", "Types the ticket code if the camera can't read it", "Never argues at the door. Calls the door lead."]],
  ["greeter", "Greeter", ["Says hello within ten seconds", "Points out toilets, water and where to sit", "Looks for people standing alone, and introduces them to someone"]],
  ["stage-manager", "Stage manager", ["Owns the clock and the run sheet", "Has the next speaker ready two minutes early", "Shows five minutes, two minutes and stop", "Tells the host the moment something runs late"]],
  ["sound", "Sound and screen", ["Tests every microphone, then the spare", "Keeps slides on one laptop, with a copy on a stick", "Stays at the desk from the first word to the last"]],
  ["host", "Host on stage", ["Opens with who this is for and how the evening works", "Says each speaker's name right. Asks them first.", "Repeats questions from the audience into the microphone", "Ends on time"]],
  ["first-aid", "First-aid person", ["Wears something people can spot", "Knows where the kit, the exits and the nearest hospital are", "Does nothing else during the event", "Writes down what happened and when"]],
  ["runner", "Runner", ["Has no fixed place, so they can go anywhere", "Carries tape, a pen, a charger and a power bank", "Brings water to the stage and the door"]],
  ["photographer", "Photographer", ["Asks before close-ups, and respects a no", "Gets the full room, the stage, hands and faces laughing", "Shares ten good photos the next day, not three hundred"]],
  ["online-host", "Online host", ["Lets people in and mutes the noise", "Reads questions from the chat out loud", "Records only after telling everyone", "Has a second phone ready as a hotspot"]],
].map(([id, name, duties]) => ({ id, name, duties }));

/** Common questions to answer on the event page. The organizer fills in the answers. */
export const faqIdeas = [
  ["Is there parking?", "Yes, for [number] cars at [place]. It costs [price]. On busy days a cab or the metro is easier."],
  ["When should I arrive?", "Doors open at [time]. Come by [time], so you don't miss the start."],
  ["Can I come late?", "Yes, until [time]. After that, we let people in during the break."],
  ["Is there an age limit?", "You need to be [age] or older. Please bring an ID that shows your date of birth."],
  ["What should I wear?", "Anything you're comfortable in. [Closed shoes are needed for safety.]"],
  ["Is there food?", "[Yes, it's included. / You can buy it at the venue.] We have veg options. Tell us about allergies by [date]."],
  ["Is it suitable for beginners?", "Yes. We start from zero, and nobody is left behind."],
  ["Can I come alone?", "Yes. Many people do, and we'll introduce you to others at the start."],
  ["Is the venue step-free?", "[Yes, from the entrance to the seats and the toilet. / There are [number] steps at the entrance.]"],
  ["Will it be recorded?", "[Yes, and we send the link to everyone with a ticket. / No, it's only for the people in the room.]"],
  ["Can I give my ticket to a friend?", "The ticket is in your account. If you can't come, cancel in time and let your friend book the free seat."],
  ["What happens if it rains?", "[We move indoors. / We decide by [time] on the day and post it in the feed.]"],
  ["Which language is it in?", "Mostly [language]. Questions in [language] are welcome."],
  ["Can I bring my child?", "[Children over [age] are welcome with an adult. / This one is for adults only.]"],
].map(([question, answer]) => ({ question, answer }));

export const pollIdeas = [
  ["What time suits you best?", ["6 pm", "7 pm", "8 pm"]],
  ["Which city should we visit next?", ["Bengaluru", "Mumbai", "Delhi", "Hyderabad"]],
  ["What should we do more of?", ["Talks", "Hands-on sessions", "Time to talk"]],
  ["How did you hear about us?", ["A friend", "BIGSHOR", "Social media", "I came before"]],
  ["How much do you know about the topic?", ["I'm new to it", "A little", "A lot"]],
  ["Which day works for the next one?", ["Friday", "Saturday", "Sunday", "A weekday"]],
  ["What would you like to eat?", ["South Indian", "North Indian", "Chinese", "Anything veg"]],
  ["How are you getting here?", ["Metro or bus", "Cab or auto", "My own vehicle", "Walking or cycling"]],
  ["Are you coming alone or with friends?", ["Alone", "With one person", "With a group"]],
  ["Which song should close the night?", ["Option one", "Option two", "Option three"]],
  ["How long should talks be?", ["10 minutes", "20 minutes", "40 minutes"]],
  ["Should we record the session?", ["Yes, please", "No, keep it in the room", "I don't mind"]],
].map(([question, options]) => ({ question, options }));

export const replyTemplates = [
  ["Good review", "Thank you, [name]. It means a lot that you came and took the time to write. See you at the next one."],
  ["Mixed review", "Thank you for being honest, [name]. You're right about [thing], and next time we will [change]. We're glad [other thing] worked for you."],
  ["Bad review", "I'm sorry the evening fell short, [name]. [What went wrong] shouldn't have happened. We have [what you changed] since then."],
  ["Review about sound", "Thank you for telling us. The sound at the back wasn't good enough. We're adding [speakers / a sound check with the room full] next time."],
  ["Review about the queue", "You waited too long, and we're sorry. Next time we'll have [number] scanners and open the doors at [time]."],
  ["Review about food", "Thank you for this. We ran out of [thing] too early. We'll order for [number] more people next time."],
  ["Question about refunds", "You can cancel from your ticket in the app. The amount you get back depends on how close the event is, and it's shown before you confirm."],
  ["Question about access", "Thank you for asking. [Describe the entrance, the seats and the toilet.] Tell us when you'll arrive, and someone will meet you at the door."],
  ["Question about bringing a friend", "Yes, please do. Your friend needs their own ticket, and there are still some left."],
  ["Question we can't answer yet", "We don't know yet, and we don't want to guess. We'll post it in the feed by [day]."],
].map(([name, body]) => ({ name, body }));

/** Words to copy when you talk to venues, partners and the press. */
export const letters = [
  ["venue", "Asking a venue for a price", "Hello [name],\n\nWe're planning [event] on [date] for about [number] people, from [time] to [time], plus [hours] for setting up.\n\nCould you tell us the price, what it includes (chairs, sound, power backup, parking) and until when we can cancel?\n\nMay we visit this week?\n\nThank you,\n[your name]"],
  ["speaker", "Inviting a speaker", "Hello [name],\n\n[One sentence about something they said or made that you liked.]\n\nWould you speak at [event] on [date] in [city]? We'd like [length] about [topic], for about [number] people who [who they are].\n\nWe can offer [fee / travel / stay]. Would you let me know by [date]?\n\nThank you,\n[your name]"],
  ["sponsor", "Writing to a sponsor", "Hello [name],\n\n[Event] brings [number] [kind of people] together on [date]. Last time [a number you can prove].\n\nWe're looking for one partner for [food / the venue / prizes]. In return you get [what you offer, exactly].\n\nCould we talk for ten minutes this week?\n\nThank you,\n[your name]"],
  ["press", "Telling the local press", "Hello [name],\n\nOn [date], [who] will [what] at [place]. It's the first time [what is new about it].\n\nPhotos and people to talk to are ready. Would you like to come? I'll keep a seat for you.\n\nBest,\n[your name], [phone]"],
  ["volunteers", "Finding volunteers", "Hi everyone,\n\nWe need [number] people to help at [event] on [date], from [time] to [time]: [jobs].\n\nYou get [food, a ticket, a certificate] and a briefing the day before. Nobody works more than [hours].\n\nReply with the job you'd like."],
  ["neighbours", "Telling the neighbours", "Hello,\n\nWe're holding [event] at [place] on [date], from [time] to [time]. There will be music until [time].\n\nIf anything bothers you, call [name] on [phone]. We'll be there the whole evening.\n\nThank you for your patience."],
  ["thank-you", "Thanking your team", "Hi all,\n\nWe did it. [Number] people came, and [one good moment].\n\n[Name], thank you for [thing]. [Name], thank you for [thing].\n\nWe'll meet on [date] to say what to keep and what to change. Bring one of each."],
  ["photo-consent", "Asking about photos", "We take photos at [event] for our own pages. If you'd rather not be in them, take a [colour] sticker at the door, or tell anyone on the team. We'll leave you out, and we'll remove a photo if you ask later."],
].map(([id, name, body]) => ({ id, name, body }));

/** Room for one person in square metres, by layout. Rules of thumb: the venue's approved number always wins. */
export const roomLayouts = [
  ["standing", "Standing, relaxed", 1],
  ["theatre", "Rows of chairs", 0.9],
  ["classroom", "Tables in rows", 1.8],
  ["banquet", "Round tables for dinner", 1.6],
  ["cabaret", "Round tables facing a stage", 2],
  ["workshop", "Workbenches", 3],
  ["yoga", "Yoga mats", 3.5],
].map(([id, name, metres]) => ({ id, name, metres }));
