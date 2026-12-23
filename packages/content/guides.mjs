// What to expect at each kind of event, and how to get around the cities where BIGSHOR lists events.
export const categoryGuides = [
  ["concerts", "Concerts", "Live music, from small rooms to open-air stages.", "Support acts often play first, so the main artist may start an hour after doors.", ["Ear plugs", "A light jacket for open-air stages", "Your ticket, opened once at home"], "Stand to the side of the stage. It's less crowded and the sound is often just as good."],
  ["comedy", "Comedy", "Stand-up, improv and open mics.", "Shows start on time and late arrivals become part of the act. Phones go away.", ["A good mood", "ID, as some rooms serve alcohol"], "Sit in the second row or further back if you don't want to be spoken to."],
  ["business", "Business", "Talks, mixers and founder meetups.", "Expect short talks, then an hour of people standing with coffee. That hour is the point.", ["A one-line answer to \"what do you do?\"", "Your BIGSHOR code, for swapping contacts"], "Arrive early. It's easier to join a group of three than a room of a hundred."],
  ["workshops", "Workshops", "Learn something with your hands or your head.", "Small groups and lots of doing. Materials are usually included, so check the description.", ["Clothes that can get dirty", "A notebook", "Questions"], "Tell the host it's your first time. They will come by more often."],
  ["meetups", "Meetups", "People with one thing in common.", "Informal and friendly, often with regulars who like new faces.", ["Something to share, if the host asks", "Cash or UPI for your own food"], "Ask someone how they found the group. It always starts a conversation."],
  ["sports", "Sports", "Play, run or cheer.", "Games are mixed ability unless the page says otherwise. Warm-up starts at the time shown.", ["Sports shoes", "Water", "A towel and a spare T-shirt"], "Say honestly how much you've played. Teams work out better."],
  ["outdoors", "Outdoors", "Treks, rides and walks.", "Early starts, and weather that changes. The organizer decides if it's safe to go.", ["Shoes with grip", "At least 2 litres of water", "A torch for night treks", "Any medicine you need"], "Pick a level below what you think you can do."],
  ["exhibitions", "Exhibitions", "Art, design and trade shows.", "Come and go as you like. Mornings on weekdays are the quietest.", ["Comfortable shoes", "Headphones for audio guides"], "Look at five things properly rather than fifty in a hurry."],
  ["technology", "Technology", "Developer meetups, demos and hackathons.", "Talks assume some knowledge, but questions of every level are welcome.", ["A laptop and charger for hands-on sessions", "Something you're building, however small"], "Talk to a speaker right after their talk. They expect it."],
  ["food-and-drink", "Food and drink", "Tastings, supper clubs and food walks.", "Portions add up across an evening. Menus are set in advance.", ["An empty stomach", "A note of any allergy, sent to the host before the day"], "Don't fill up at the first stop."],
  ["theatre-and-dance", "Theatre and dance", "Plays, dance and spoken word.", "Doors close when the show begins. Latecomers wait for a break.", ["A layer for cold halls", "Tissues, for some plays"], "Read the summary first. You'll follow the story better."],
  ["health-and-wellness", "Health and wellness", "Yoga, runs, breathing and rest.", "Go at your own pace. Nobody is watching you.", ["A mat, if the page says so", "Water", "Loose clothes"], "Tell the instructor about injuries before you start."],
  ["festivals", "Festivals", "A full day, or several, of music, film or culture.", "Several things happen at once. Choose two or three you'd hate to miss.", ["Sunscreen and a cap", "A power bank", "A refillable bottle, if allowed"], "Agree on a meeting point with friends. Networks get slow in crowds."],
  ["books-and-talks", "Books and talks", "Authors, readings and ideas.", "Usually an hour of conversation, then questions and signing.", ["Your copy of the book", "One good question"], "Sit near the aisle if you want to be first in the signing queue."],
].map(([slug, name, line, expect, bring, firstTime]) => ({ slug, name, line, expect, bring, firstTime }));

export const cityGuides = [
  ["bengaluru", "Bengaluru", "Traffic is slowest between 8 and 11 am and 5 and 9 pm. Namma Metro is often faster than a cab.", "Evenings are cool for most of the year. Carry a light layer, and an umbrella from June to October."],
  ["mumbai", "Mumbai", "Local trains are the quickest way across the city but very full at rush hour. The metro is calmer.", "June to September is monsoon season. Check for waterlogging before you leave."],
  ["delhi", "Delhi", "The Delhi Metro reaches most venues, and the first coach is for women.", "Summers are very hot and winter evenings cold. Check the air quality for outdoor events from October to January."],
  ["hyderabad", "Hyderabad", "The metro links the old city side, Ameerpet and Hitec City. Leave extra time for cabs near Gachibowli in the evening.", "April and May are hot. Outdoor events usually start after sunset."],
  ["chennai", "Chennai", "The metro runs to the airport and Central station. MTC buses fill the gaps.", "Humid all year. The heaviest rain comes from October to December."],
  ["pune", "Pune", "Autos and cabs are easiest. The metro covers a growing part of the city.", "Pleasant from November to February. Treks around Pune are green and slippery from July to September."],
  ["kolkata", "Kolkata", "The metro runs north to south and under the Hooghly to Howrah. Trams and yellow taxis are a treat, not a shortcut.", "Durga Puja, in September or October, fills the streets. Plan for crowds and road closures."],
  ["jaipur", "Jaipur", "Autos are easy to find in the old city. Agree the fare or use an app.", "Days are hot from April to June. Winter mornings are cold enough for a jacket."],
].map(([slug, name, gettingAround, weather]) => ({ slug, name, gettingAround, weather }));

export const glossary = [
  ["Attendee list", "People with a ticket who chose to be seen by others at the event."],
  ["Booking fee", "A small charge on paid tickets, with GST, shown before you pay."],
  ["Check-in", "Scanning a ticket at the door. A ticket can be checked in once."],
  ["Connection", "Someone who accepted your request, or whose request you accepted. Connections can message each other."],
  ["Early bird", "A cheaper ticket type that ends on a date or after a number of sales."],
  ["Hold", "Seats kept for you for 10 minutes while you pay."],
  ["Organizer", "The person, company, venue or community that runs an event."],
  ["Payout", "Ticket money sent to the organizer after the event."],
  ["Promo code", "A word that takes money off one event's tickets."],
  ["Refund window", "How long before the start you can cancel, and how much comes back."],
  ["Ticket code", "The short text under a QR code, for typing in when a scanner can't read it."],
  ["Ticket type", "A kind of ticket with its own price and number, such as General or Front row."],
  ["Verified", "BIGSHOR has checked who this person or organizer is."],
].map(([term, meaning]) => ({ term, meaning }));
