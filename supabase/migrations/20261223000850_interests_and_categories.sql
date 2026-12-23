-- Reference content every environment needs: more categories, a real list of interests, and which
-- interests point to which categories (used by recommended_events).
-- "do nothing" keeps anything an admin has already added or renamed.

insert into categories (name, slug, sort) values
  ('Concerts', 'concerts', 1), ('Comedy', 'comedy', 2), ('Business', 'business', 3), ('Workshops', 'workshops', 4),
  ('Meetups', 'meetups', 5), ('Sports', 'sports', 6), ('Outdoors', 'outdoors', 7), ('Exhibitions', 'exhibitions', 8),
  ('Technology', 'technology', 9), ('Food and drink', 'food-and-drink', 10), ('Theatre and dance', 'theatre-and-dance', 11),
  ('Health and wellness', 'health-and-wellness', 12), ('Festivals', 'festivals', 13), ('Books and talks', 'books-and-talks', 14)
on conflict (slug) do nothing;

insert into interests (name, category) values
  ('Startups', 'Professional'), ('Design', 'Professional'), ('Marketing', 'Professional'), ('Finance', 'Professional'),
  ('Product management', 'Professional'), ('Sales', 'Professional'), ('Careers', 'Professional'), ('Freelancing', 'Professional'),
  ('Software', 'Technology'), ('Artificial intelligence', 'Technology'), ('Data', 'Technology'), ('Gaming', 'Technology'),
  ('Robotics', 'Technology'), ('Cyber security', 'Technology'), ('Climate tech', 'Technology'),
  ('Stand-up comedy', 'Entertainment'), ('Live music', 'Entertainment'), ('Film', 'Entertainment'), ('Theatre', 'Entertainment'),
  ('Classical music', 'Entertainment'), ('Indie music', 'Entertainment'), ('Electronic music', 'Entertainment'), ('Quizzing', 'Entertainment'),
  ('Trekking', 'Outdoors'), ('Cycling', 'Outdoors'), ('Birdwatching', 'Outdoors'), ('Camping', 'Outdoors'), ('Heritage walks', 'Outdoors'),
  ('Cricket', 'Sports'), ('Football', 'Sports'), ('Badminton', 'Sports'), ('Running', 'Sports'), ('Chess', 'Sports'), ('Pickleball', 'Sports'),
  ('Photography', 'Arts'), ('Painting', 'Arts'), ('Pottery', 'Arts'), ('Dance', 'Arts'), ('Writing', 'Arts'), ('Crafts', 'Arts'),
  ('Books', 'Learning'), ('Languages', 'Learning'), ('Public speaking', 'Learning'), ('History', 'Learning'), ('Science', 'Learning'),
  ('Cooking', 'Food'), ('Coffee', 'Food'), ('Baking', 'Food'), ('Street food', 'Food'),
  ('Yoga', 'Wellness'), ('Meditation', 'Wellness'), ('Fitness', 'Wellness'), ('Mental health', 'Wellness'),
  ('Volunteering', 'Community'), ('Sustainability', 'Community'), ('Pets', 'Community'), ('Board games', 'Community')
on conflict (name) do nothing;

insert into interest_categories (interest_id, category_id)
select i.id, c.id
  from (values
    ('Startups', 'business'), ('Startups', 'meetups'), ('Design', 'workshops'), ('Design', 'exhibitions'), ('Marketing', 'business'),
    ('Finance', 'business'), ('Product management', 'business'), ('Product management', 'technology'), ('Sales', 'business'),
    ('Careers', 'business'), ('Freelancing', 'business'), ('Freelancing', 'meetups'), ('Software', 'technology'),
    ('Artificial intelligence', 'technology'), ('Data', 'technology'), ('Gaming', 'technology'), ('Gaming', 'meetups'), ('Robotics', 'technology'),
    ('Cyber security', 'technology'), ('Climate tech', 'technology'), ('Stand-up comedy', 'comedy'), ('Live music', 'concerts'),
    ('Film', 'festivals'), ('Theatre', 'theatre-and-dance'), ('Classical music', 'concerts'), ('Indie music', 'concerts'),
    ('Electronic music', 'concerts'), ('Quizzing', 'meetups'), ('Trekking', 'outdoors'), ('Cycling', 'outdoors'), ('Birdwatching', 'outdoors'),
    ('Camping', 'outdoors'), ('Heritage walks', 'outdoors'), ('Cricket', 'sports'), ('Football', 'sports'), ('Badminton', 'sports'),
    ('Running', 'sports'), ('Chess', 'sports'), ('Pickleball', 'sports'), ('Photography', 'workshops'), ('Photography', 'exhibitions'),
    ('Painting', 'workshops'), ('Painting', 'exhibitions'), ('Pottery', 'workshops'), ('Dance', 'theatre-and-dance'), ('Writing', 'books-and-talks'),
    ('Crafts', 'workshops'), ('Books', 'books-and-talks'), ('Languages', 'meetups'), ('Public speaking', 'workshops'), ('History', 'books-and-talks'),
    ('Science', 'books-and-talks'), ('Cooking', 'food-and-drink'), ('Coffee', 'food-and-drink'), ('Baking', 'food-and-drink'),
    ('Street food', 'food-and-drink'), ('Yoga', 'health-and-wellness'), ('Meditation', 'health-and-wellness'), ('Fitness', 'health-and-wellness'),
    ('Mental health', 'health-and-wellness'), ('Volunteering', 'meetups'), ('Sustainability', 'meetups'), ('Pets', 'meetups'), ('Board games', 'meetups')
  ) m(interest, category)
  join interests i on i.name = m.interest join categories c on c.slug::text = m.category
on conflict do nothing;
