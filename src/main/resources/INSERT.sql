TRUNCATE TABLE
    goal_genre,
    goal_country_of_production,
    goal_keyword,
    goal_theme,
    app_user_badge,
    app_user_stats,
    app_user_course,
    app_user_lesson_progress,
    lesson_card,
    lesson_image,
    lesson,
    course,
    badge,
    genre,
    country_of_production,
    keyword,
    theme,
    goal,
    movie_genre,
    movie,
    advice,
    quiz,
    token,
    app_user,
	image
RESTART IDENTITY CASCADE;

-- Seed data respecting all constraints and relationships
-- Order: base lookup tables -> dependent tables -> link tables

-- Goal Types (unique by type)
INSERT INTO goal_type (id, type) VALUES
(1, 'NOW_PLAYING') ON CONFLICT (id) DO NOTHING;
INSERT INTO goal_type (id, type) VALUES
(2, 'MOST_POPULAR') ON CONFLICT (id) DO NOTHING;
INSERT INTO goal_type (id, type) VALUES
(3, 'TOP_RATED') ON CONFLICT (id) DO NOTHING;
INSERT INTO goal_type (id, type) VALUES
(4, 'DISCOVER') ON CONFLICT (id) DO NOTHING;

-- Genres (referenced by badges and stats)
INSERT INTO genre (tmdb_id, name) VALUES (28, 'Action');
INSERT INTO genre (tmdb_id, name) VALUES (12, 'Adventure');
INSERT INTO genre (tmdb_id, name) VALUES (16, 'Animation');
INSERT INTO genre (tmdb_id, name) VALUES (35, 'Comedy');
INSERT INTO genre (tmdb_id, name) VALUES (80, 'Crime');
INSERT INTO genre (tmdb_id, name) VALUES (99, 'Documentary');
INSERT INTO genre (tmdb_id, name) VALUES (18, 'Drama');
INSERT INTO genre (tmdb_id, name) VALUES (10751, 'Family');
INSERT INTO genre (tmdb_id, name) VALUES (14, 'Fantasy');
INSERT INTO genre (tmdb_id, name) VALUES (36, 'History');
INSERT INTO genre (tmdb_id, name) VALUES (27, 'Horror');
INSERT INTO genre (tmdb_id, name) VALUES (10402, 'Music');
INSERT INTO genre (tmdb_id, name) VALUES (9648, 'Mystery');
INSERT INTO genre (tmdb_id, name) VALUES (10749, 'Romance');
INSERT INTO genre (tmdb_id, name) VALUES (878, 'Science Fiction');
INSERT INTO genre (tmdb_id, name) VALUES (10770, 'TV Movie');
INSERT INTO genre (tmdb_id, name) VALUES (53, 'Thriller');
INSERT INTO genre (tmdb_id, name) VALUES (10752, 'War');
INSERT INTO genre (tmdb_id, name) VALUES (37, 'Western');

-- Countries of production (at least a few for goals)
INSERT INTO country_of_production (name, country_code) VALUES ('United States', 'US');
INSERT INTO country_of_production (name, country_code) VALUES ('United Kingdom', 'GB');
INSERT INTO country_of_production (name, country_code) VALUES ('Italy', 'IT');
INSERT INTO country_of_production (name, country_code) VALUES ('France', 'FR');
INSERT INTO country_of_production (name, country_code) VALUES ('Canada', 'CA');

-- Badges referencing existing genre ids (assumes serial ids assigned in insertion order)
-- Using common TMDB order mapping: 1:Action,2:Adventure,3:Animation,4:Comedy,5:Crime,7:Drama,8:Family,9:Fantasy,10:History,11:Horror,13:Mystery,15:Science Fiction,17:Thriller,19:Western
INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 9, 'crime beginner', id, 1 FROM genre WHERE name='Crime';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 10, 'horror beginner', id, 1 FROM genre WHERE name='Horror';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 11, 'comedy beginner', id, 1 FROM genre WHERE name='Comedy';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 12, 'action beginner', id, 1 FROM genre WHERE name='Action';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 13, 'adventure beginner', id, 1 FROM genre WHERE name='Adventure';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 14, 'animation beginner', id, 1 FROM genre WHERE name='Animation';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 15, 'family beginner', id, 1 FROM genre WHERE name='Family';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 16, 'history beginner', id, 1 FROM genre WHERE name='History';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 17, 'mystery beginner', id, 1 FROM genre WHERE name='Mystery';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 18, 'fantasy beginner', id, 1 FROM genre WHERE name='Fantasy';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 19, 'western beginner', id, 1 FROM genre WHERE name='Western';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 20, 'drama beginner', id, 1 FROM genre WHERE name='Drama';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 21, 'thriller beginner', id, 1 FROM genre WHERE name='Thriller';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 22, 'comedy expert', id, 2 FROM genre WHERE name='Comedy';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 23, 'western expert', id, 2 FROM genre WHERE name='Western';

INSERT INTO badge (id, name, genre_to_unlock, multiplier_level)
SELECT 24, 'science fiction beginner', id, 1 FROM genre WHERE name='Science Fiction';

-- Courses
INSERT INTO course (title) VALUES ('Introduction to film directing');
INSERT INTO course (title) VALUES ('Introduction to Nouvelle vague');

-- Lessons (linked to courses)
INSERT INTO lesson (id, course_id, title, type, lesson_order, total_cards)
SELECT 1, id, 'Framing Basics', 'THEORY', 1, 3
FROM course
WHERE title = 'Introduction to film directing';

INSERT INTO lesson (id, course_id, title, type, lesson_order, total_cards)
SELECT 2, id, 'Blocking and Movement', 'THEORY', 2, 2
FROM course
WHERE title = 'Introduction to film directing';

INSERT INTO lesson (id, course_id, title, type, lesson_order, total_cards)
SELECT 3, id, 'Origins of Nouvelle Vague', 'HISTORY', 1, 2
FROM course
WHERE title = 'Introduction to Nouvelle vague';

-- Images
INSERT INTO image (id, base64_data, description, url) VALUES
(1, NULL, 'Rule of thirds example', 'https://example.com/images/thirds.jpg');
INSERT INTO image (id, base64_data, description, url) VALUES
(2, NULL, 'Camera movement', 'https://example.com/images/movement.jpg');

-- Lesson Images junction
INSERT INTO lesson_image (image_id, lesson_id) VALUES (1, 1);
INSERT INTO lesson_image (image_id, lesson_id) VALUES (2, 2);

-- Lesson Cards (respect uk_lesson_order and type check)
INSERT INTO lesson_card (lesson_id, order_index, type, content, media_url) VALUES
(1, 1, 'TEXT', 'Welcome to framing basics. We will cover composition techniques.', NULL);
INSERT INTO lesson_card (lesson_id, order_index, type, content, media_url) VALUES
(1, 2, 'IMAGE', 'Rule of thirds diagram', 'https://example.com/images/thirds.jpg');
INSERT INTO lesson_card (lesson_id, order_index, type, content, media_url) VALUES
(1, 3, 'MARKDOWN', '# Leading lines\nUse lines to direct attention.', NULL);
INSERT INTO lesson_card (lesson_id, order_index, type, content, media_url) VALUES
(2, 1, 'TEXT', 'Blocking defines actor positions and movements.', NULL);
INSERT INTO lesson_card (lesson_id, order_index, type, content, media_url) VALUES
(2, 2, 'VIDEO', 'Dolly vs Steadicam demo', 'https://example.com/videos/movement.mp4');
INSERT INTO lesson_card (lesson_id, order_index, type, content, media_url) VALUES
(3, 1, 'TEXT', 'French New Wave emerged in late 1950s.', NULL);
INSERT INTO lesson_card (lesson_id, order_index, type, content, media_url) VALUES
(3, 2, 'CODE', 'print("Jump cuts and on-location shooting")', NULL);

-- Goal base rows (tie to goal_type)
INSERT INTO goal (id, time_to_dedicate, min_year, type_id, max_year, page) VALUES
(1, 5.0, 1990, 4, 2020, 1);
INSERT INTO goal (id, time_to_dedicate, min_year, type_id, max_year, page) VALUES
(2, 2.0, 2000, 1, 2023, 1);

-- Keywords
INSERT INTO keyword (id, tmdb_id, name) VALUES (1, 1234, 'independent film');
INSERT INTO keyword (id, tmdb_id, name) VALUES (2, 5678, 'long take');

-- Themes
INSERT INTO theme (id, name, tmdb_id) VALUES (1, 'Rebellion', 2001);
INSERT INTO theme (id, name, tmdb_id) VALUES (2, 'Identity', 2002);

-- Goal associations
INSERT INTO goal_genre (genre_id, goal_id)
SELECT g.id, 1
FROM genre g
WHERE g.name = 'Action';

INSERT INTO goal_genre (genre_id, goal_id)
SELECT g.id, 1
FROM genre g
WHERE g.name = 'Comedy';

INSERT INTO goal_country_of_production (country_of_production_id, goal_id)
SELECT c.id, 1
FROM country_of_production c
WHERE c.name = 'United States';

INSERT INTO goal_country_of_production (country_of_production_id, goal_id)
SELECT c.id, 1
FROM country_of_production c
WHERE c.name = 'United Kingdom';
INSERT INTO goal_keyword (goal_id, keyword_id) VALUES (1, 1);
INSERT INTO goal_keyword (goal_id, keyword_id) VALUES (1, 2);
INSERT INTO goal_theme (id, goal_id, theme_id) VALUES (1, 1, 1);
INSERT INTO goal_theme (id, goal_id, theme_id) VALUES (2, 1, 2);

-- Users (must satisfy role check; provide password and email; unique username and unique goal_id per user)
INSERT INTO app_user (id, age, points, streak, goal_id, password, first_name, last_name, username, role, email) VALUES
(1, 25, 1200, 5, 1, '{noop}pass', 'John', 'Doe', 'johndoe', 'USER', 'john@gmail.com');
INSERT INTO app_user (id, age, points, streak, goal_id, password, first_name, last_name, username, role, email) VALUES
(2, 30, 1500, 7, 2, '{noop}pass', 'Jane', 'Smith', 'janesmith', 'ADMIN', 'jane@gmail.com');

-- User Stats per genre
-- User 1 stats
INSERT INTO app_user_stats (app_user_id, genre_id)
SELECT 1, g.id FROM genre g WHERE g.name = 'Action';

INSERT INTO app_user_stats (app_user_id, genre_id)
SELECT 1, g.id FROM genre g WHERE g.name = 'Comedy';

-- User 2 stats
INSERT INTO app_user_stats (app_user_id, genre_id)
SELECT 2, g.id FROM genre g WHERE g.name = 'Drama';

-- Award some badges to users
INSERT INTO app_user_badge (app_user_id, badge_id) VALUES (1, 12);
INSERT INTO app_user_badge (app_user_id, badge_id) VALUES (1, 11);
INSERT INTO app_user_badge (app_user_id, badge_id) VALUES (2, 20);

-- Movies
INSERT INTO movie (id, overview, original_language, original_title, title, poster_path, backdrop_path, release_date, tmdb_id) VALUES
(1, 'A filmmaker learns framing.', 'en', 'Framing 101', 'Framing 101', '/p/framing.jpg', '/b/framing.jpg', '2020-01-01', 900001);
INSERT INTO movie (id, overview, original_language, original_title, title, poster_path, backdrop_path, release_date, tmdb_id) VALUES
(2, 'Exploring French New Wave.', 'fr', 'Nouvelle Vague', 'Nouvelle Vague', '/p/nv.jpg', '/b/nv.jpg', '1960-05-10', 900002);

-- Movie Genres
INSERT INTO movie_genre (movie_id, genre_id)
SELECT 1, g.id
FROM genre g
WHERE g.name = 'Comedy';

INSERT INTO movie_genre (movie_id, genre_id)
SELECT 2, g.id
FROM genre g
WHERE g.name = 'Drama';

-- Advice (requires movie_id; optional app_user_id; obey status and quiz_result checks)
INSERT INTO advice (id, app_user_id, status, deadline, points, quiz_result, movie_id)
VALUES (1, 1, 'UNCOMPLETED', CURRENT_TIMESTAMP + interval '7 days', 10, 'UNCOMPLETED', 1);
INSERT INTO advice (id, app_user_id, status, deadline, points, quiz_result, movie_id)
VALUES (2, 2, 'COMPLETED', CURRENT_TIMESTAMP - interval '1 days', 20, 'SUCCEEDED', 2);

-- Quizzes linked either to lesson or advice; honor quiz_check2 per type
INSERT INTO quiz (id, title, type, lesson_id, advice_id, question, options, correct_option, correct_answer, correct_order, status) VALUES
(1, 'Framing Basics Quiz', 'MULTIPLE_CHOICE', 1, NULL, 'Which rule helps composition?', '["Rule of thirds","Inverse square","Golden shutter"]', 1, NULL, NULL, 'UNCOMPLETED');
INSERT INTO quiz (id, title, type, lesson_id, advice_id, question, options, correct_option, correct_answer, correct_order, status) VALUES
(2, 'Blocking True/False', 'TRUE_FALSE', 2, NULL, 'Blocking is actor movement planning.', NULL, NULL, TRUE, NULL, 'UNCOMPLETED');
INSERT INTO quiz (id, title, type, lesson_id, advice_id, question, options, correct_option, correct_answer, correct_order, status) VALUES
(3, 'Watch Order', 'CHRONOLOGICAL_ORDER', NULL, 1, 'Order these steps', NULL, NULL, NULL, '["Idea","Script","Shoot"]', 'UNCOMPLETED');

-- App user enrollments to courses
-- User 1 iscrive al corso "Introduction to film directing"
INSERT INTO app_user_course (app_user_id, course_id)
SELECT 1, c.id
FROM course c
WHERE c.title = 'Introduction to film directing';

-- User 2 iscrive al corso "Introduction to Nouvelle vague"
INSERT INTO app_user_course (app_user_id, course_id)
SELECT 2, c.id
FROM course c
WHERE c.title = 'Introduction to Nouvelle vague';

-- Lesson progress for users (checks for status and quiz_result)
INSERT INTO app_user_lesson_progress (completed_cards, progress, app_user_id, lesson_id, quiz_result, status) VALUES
(2, 0.67, 1, 1, 'UNCOMPLETED', 'UNCOMPLETED');
INSERT INTO app_user_lesson_progress (completed_cards, progress, app_user_id, lesson_id, quiz_result, status) VALUES
(2, 1.0, 2, 2, 'SUCCEEDED', 'COMPLETED');

-- Tokens for users
INSERT INTO token (is_logged_out, user_id, access_token, refresh_token, reset_password_token) VALUES
(FALSE, 1, 'access-token-1', 'refresh-token-1', NULL);
INSERT INTO token (is_logged_out, user_id, access_token, refresh_token, reset_password_token) VALUES
(TRUE, 2, 'access-token-2', 'refresh-token-2', NULL);
