// Tools for people who run events: a checklist by time, messages to reuse, and advice.
export const checklist = [
  // [id, days before the event (negative is after), task]
  ["goal", 60, "Write one sentence that says who the event is for and what they leave with"],
  ["budget", 60, "List every cost, then add 10% for surprises"],
  ["date", 60, "Check the date against holidays, exams, elections and big matches"],
  ["venue", 56, "Visit the venue at the same hour as your event"],
  ["access", 56, "Check step-free entry, toilets and seating for people who can't stand"],
  ["permits", 49, "Ask the venue which permissions you need for music, food, alcohol and crowds"],
  ["speakers", 45, "Confirm speakers or artists in writing"],
  ["page", 42, "Publish the event page with a clear picture and an honest description"],
  ["early-bird", 42, "Open early bird tickets"],
  ["promo", 35, "Give partners a promo code each, so you can see who brings people"],
  ["announce", 35, "Announce it to people who came last time"],
  ["insurance", 30, "Decide if you need event insurance"],
  ["volunteers", 21, "Find volunteers for the door, the stage and questions"],
  ["food", 21, "Confirm food numbers and mark veg, non-veg, vegan and Jain options"],
  ["sound", 14, "List every microphone, cable and screen you need, and who brings it"],
  ["first-aid", 14, "Agree who has first-aid training, and find the nearest hospital"],
  ["signs", 10, "Print signs for the entrance, toilets and exits"],
  ["agenda", 7, "Share the final agenda and how to get there"],
  ["reminder", 3, "Send a reminder with parking, entry time and what to bring"],
  ["scanner", 2, "Sign in on every phone that will scan, and test one ticket"],
  ["power", 1, "Charge phones and power banks for the door team"],
  ["briefing", 1, "Brief the team: who decides, who to call, where people leave in an emergency"],
  ["arrive", 0, "Arrive two hours early and walk the route a guest will take"],
  ["door", 0, "Open the door on time, even if the stage isn't ready"],
  ["photos", 0, "Tell people if photos are being taken, and how to opt out"],
  ["thanks", -1, "Thank everyone who came, and share photos or slides"],
  ["reviews", -2, "Ask for a review while people still remember"],
  ["learn", -3, "Write down three things to keep and three to change"],
  ["money", -7, "Compare what you spent with the budget"],
  ["next", -14, "Announce the next one"],
].map(([id, daysBefore, task]) => ({ id, daysBefore, task }));

export const announcements = [
  ["Doors and entry", "Doors open at [time]", "Entry is from [gate]. Please have your BIGSHOR ticket open before you reach the door. It works without internet once you've opened it."],
  ["How to get there", "Getting to [venue]", "The nearest metro station is [station]. Parking is [details]. If you're taking a cab, ask for [landmark]."],
  ["What to bring", "What to bring", "Please bring [things]. You won't need [things], because we'll have them there."],
  ["Time change", "New start time: [time]", "We've moved the start to [time] because [reason]. Your ticket stays valid. If the new time doesn't work for you, you can cancel from your ticket under the event's refund policy."],
  ["Weather", "Weather update", "Rain is forecast for [day]. The event goes ahead [indoors / as planned]. Bring [umbrella / jacket] and leave some extra time."],
  ["Running late", "We're running a little late", "We'll start at [time] instead. The door is open, so come in and get comfortable."],
  ["Thank you", "Thank you for coming", "It was good to have you with us. If you have a minute, leave a review on the event page. It helps us plan the next one."],
  ["Next event", "Our next event", "We're back on [date] with [event]. Find it on our BIGSHOR page."],
].map(([name, title, body]) => ({ name, title, body }));

export const descriptions = [
  ["Concert", "[Artist] plays [venue] on [date], with [support act] opening.\n\nExpect [style of music] and a set of about [length]. The room is [standing / seated] and holds [number] people.\n\nDoors open at [time]. The main set starts around [time]."],
  ["Workshop", "Spend [length] learning [skill] with [host], who has [experience].\n\nBy the end you will have made [thing] and know how to [skill].\n\nNo experience needed. We provide [materials]. Please bring [things]."],
  ["Meetup", "An easy evening for people who care about [topic].\n\nWe start with [short activity], then there is plenty of time to talk. Come alone or with a friend.\n\nFirst time? Look for [host] near the entrance, who will introduce you."],
  ["Talk", "[Speaker] talks about [topic]: why it matters, what most people get wrong, and what to do about it.\n\nThe talk is [length] long, with [length] for questions."],
  ["Trek or walk", "A [distance] km [trek / walk] to [place], led by [guide].\n\nThe difficulty is [easy / moderate / hard], with [height] m of climbing. We meet at [place] at [time] and are back by [time].\n\nBring [things]. We decide by [time] on the day if the weather is safe."],
  ["Comedy night", "[Number] comics, one mic, about [length].\n\nThe line-up: [names]. Some jokes are for adults, and all of them are for fun.\n\nDoors close at [time], so don't be late."],
].map(([name, body]) => ({ name, body }));

export const organizerGuides = [
  ["write-a-title", "Write a title people can find", ["Say what it is before you say how good it is. \"Beginner pottery class\" beats \"An unforgettable clay journey\".", "Keep it under 60 characters, so it isn't cut off on a phone.", "Leave out the date and city. They are already shown."]],
  ["choose-a-price", "Choose a ticket price", ["Add up your costs and divide by the number of people you're sure will come, not by the size of the room.", "Two or three ticket types are enough. More makes people stop and think.", "An early bird price should save at least 20%, or people won't notice it."]],
  ["pick-a-picture", "Pick a cover picture", ["Use a wide photo with one clear subject. Text on the picture is hard to read on a phone.", "Use photos you took or have permission to use.", "Show the kind of people who come. New guests look for someone like them."]],
  ["free-events", "Run a free event that people come to", ["Fewer people turn up to free events than book, so plan for empty seats.", "Ask people to cancel if they can't come, and remind them the day before.", "A small price often brings more people through the door than no price."]],
  ["welcome-everyone", "Welcome everyone", ["Say on the page if there are steps, loud sound, flashing lights or standing room only.", "Offer water and a quiet place to sit.", "Put someone friendly at the door whose only job is to greet people."]],
  ["door-queue", "Keep the queue short", ["One phone scans about 10 people a minute when tickets are open. Use the door planner to see how many phones you need.", "Ask people to open their ticket while they wait.", "Send ticket problems to a second person, so the line keeps moving."]],
  ["when-it-rains", "Have a plan for rain", ["Decide the day before, not an hour before.", "Tell everyone once, clearly, with the new plan.", "If it isn't safe, cancel. Everyone is refunded, and people remember that you put them first."]],
  ["after-the-event", "What to do the day after", ["Thank people while they still feel it.", "Read every review, including the bad ones, and look for what two people said.", "Choose the date of the next event before the energy fades."]],
].map(([id, title, body]) => ({ id, title, body }));
