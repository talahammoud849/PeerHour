-- Optional sample data for trying the app and presenting the charts.
-- Run schema.sql first, then this file on the still empty tables.
-- Dates are counted from the day you run it, so some sessions are always upcoming.
--
-- Every sample student logs in with the password StudyHour26, for example
--   maya@example.com  (tutor)     jad@example.com  (student)
-- example.com addresses cannot receive mail. Delete these users before real use.

SET NAMES utf8mb4;

INSERT INTO users (user_id, full_name, email, password_hash, created_at) VALUES
  (1, 'Maya Haddad', 'maya@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (2, 'Karim Nasser', 'karim@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (3, 'Lea Khoury', 'lea@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (4, 'Omar Saad', 'omar@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (5, 'Rana Fares', 'rana@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (6, 'Jad Mansour', 'jad@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (7, 'Nour Aoun', 'nour@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (8, 'Tarek Daher', 'tarek@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (9, 'Yasmine Rizk', 'yasmine@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY),
  (10, 'Ali Hamdan', 'ali@example.com', '$2y$10$FR7l1bCH0k4nIjQQtlqj5exBJwV/dDDfP2STj86jBTKdSKJcD6ZGm', CURDATE() - INTERVAL 30 DAY);

INSERT INTO tutors (user_id, major, bio, created_at) VALUES
  (1, 'Computer Science', 'I like working through old exams together, one question at a time.', CURDATE() - INTERVAL 29 DAY),
  (2, 'Mathematics', 'Bring the exercise you are stuck on and we start from there.', CURDATE() - INTERVAL 29 DAY),
  (3, 'Computer Science', 'Built two Flutter apps last year. Happy to debug yours with you.', CURDATE() - INTERVAL 29 DAY),
  (4, 'Mechanical Engineering', 'Physics makes sense once you draw it. I bring the markers.', CURDATE() - INTERVAL 29 DAY),
  (5, 'English Literature', 'I help with outlines, citations and first drafts.', CURDATE() - INTERVAL 29 DAY);

INSERT INTO tutor_subjects (user_id, subject_id) VALUES
  (1, 1), (1, 2), (1, 3), (2, 5), (2, 6), (3, 4), (3, 3), (4, 7), (4, 5), (5, 8);

-- slot_id, tutor, subject, room, start, end
INSERT INTO slots (slot_id, tutor_id, subject_id, room_id, starts_at, ends_at, created_at) VALUES
  (1, 1, 1, 2, CURDATE() + INTERVAL -28200 MINUTE, CURDATE() + INTERVAL -28140 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (2, 1, 2, 2, CURDATE() + INTERVAL -23640 MINUTE, CURDATE() + INTERVAL -23550 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (3, 1, 3, 3, CURDATE() + INTERVAL -16620 MINUTE, CURDATE() + INTERVAL -16560 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (4, 1, 1, 1, CURDATE() + INTERVAL -8100 MINUTE, CURDATE() + INTERVAL -8040 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (5, 1, 3, 2, CURDATE() + INTERVAL -3540 MINUTE, CURDATE() + INTERVAL -3480 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (6, 2, 5, 4, CURDATE() + INTERVAL -26760 MINUTE, CURDATE() + INTERVAL -26640 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (7, 2, 6, 2, CURDATE() + INTERVAL -14940 MINUTE, CURDATE() + INTERVAL -14880 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (8, 2, 5, 4, CURDATE() + INTERVAL -5040 MINUTE, CURDATE() + INTERVAL -4950 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (9, 3, 4, 3, CURDATE() + INTERVAL -20640 MINUTE, CURDATE() + INTERVAL -20550 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (10, 3, 4, 3, CURDATE() + INTERVAL -6240 MINUTE, CURDATE() + INTERVAL -6150 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (11, 4, 7, 4, CURDATE() + INTERVAL -12420 MINUTE, CURDATE() + INTERVAL -12360 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (12, 4, 5, 2, CURDATE() + INTERVAL -1860 MINUTE, CURDATE() + INTERVAL -1800 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (13, 5, 8, 1, CURDATE() + INTERVAL -10800 MINUTE, CURDATE() + INTERVAL -10740 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (14, 1, 1, 2, CURDATE() + INTERVAL 2040 MINUTE, CURDATE() + INTERVAL 2100 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (15, 1, 3, 3, CURDATE() + INTERVAL 3720 MINUTE, CURDATE() + INTERVAL 3810 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (16, 1, 2, 1, CURDATE() + INTERVAL 4860 MINUTE, CURDATE() + INTERVAL 4920 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (17, 2, 5, 4, CURDATE() + INTERVAL 2160 MINUTE, CURDATE() + INTERVAL 2220 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (18, 2, 6, 2, CURDATE() + INTERVAL 3480 MINUTE, CURDATE() + INTERVAL 3570 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (19, 2, 5, 1, CURDATE() + INTERVAL 6720 MINUTE, CURDATE() + INTERVAL 6780 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (20, 3, 4, 3, CURDATE() + INTERVAL 2340 MINUTE, CURDATE() + INTERVAL 2430 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (21, 3, 3, 2, CURDATE() + INTERVAL 4980 MINUTE, CURDATE() + INTERVAL 5040 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (22, 3, 4, 5, CURDATE() + INTERVAL 7980 MINUTE, CURDATE() + INTERVAL 8100 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (23, 4, 7, 4, CURDATE() + INTERVAL 3420 MINUTE, CURDATE() + INTERVAL 3480 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (24, 4, 5, 2, CURDATE() + INTERVAL 6600 MINUTE, CURDATE() + INTERVAL 6660 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (25, 5, 8, 1, CURDATE() + INTERVAL 2220 MINUTE, CURDATE() + INTERVAL 2280 MINUTE, CURDATE() - INTERVAL 28 DAY),
  (26, 5, 8, 2, CURDATE() + INTERVAL 7800 MINUTE, CURDATE() + INTERVAL 7860 MINUTE, CURDATE() - INTERVAL 28 DAY);

INSERT INTO reservations (slot_id, student_id, reserved_at) VALUES
  (1, 6, CURDATE() - INTERVAL 21 DAY), (1, 7, CURDATE() - INTERVAL 21 DAY), (1, 8, CURDATE() - INTERVAL 21 DAY),
  (2, 6, CURDATE() - INTERVAL 18 DAY), (2, 9, CURDATE() - INTERVAL 18 DAY),
  (3, 7, CURDATE() - INTERVAL 13 DAY), (3, 8, CURDATE() - INTERVAL 13 DAY), (3, 9, CURDATE() - INTERVAL 13 DAY), (3, 10, CURDATE() - INTERVAL 13 DAY),
  (4, 10, CURDATE() - INTERVAL 7 DAY),
  (5, 6, CURDATE() - INTERVAL 4 DAY), (5, 7, CURDATE() - INTERVAL 4 DAY),
  (6, 6, CURDATE() - INTERVAL 20 DAY), (6, 8, CURDATE() - INTERVAL 20 DAY), (6, 10, CURDATE() - INTERVAL 20 DAY),
  (7, 9, CURDATE() - INTERVAL 12 DAY),
  (8, 7, CURDATE() - INTERVAL 5 DAY), (8, 8, CURDATE() - INTERVAL 5 DAY),
  (9, 1, CURDATE() - INTERVAL 16 DAY), (9, 6, CURDATE() - INTERVAL 16 DAY), (9, 7, CURDATE() - INTERVAL 16 DAY), (9, 9, CURDATE() - INTERVAL 16 DAY),
  (10, 6, CURDATE() - INTERVAL 6 DAY), (10, 10, CURDATE() - INTERVAL 6 DAY), (10, 1, CURDATE() - INTERVAL 6 DAY),
  (11, 8, CURDATE() - INTERVAL 10 DAY), (11, 10, CURDATE() - INTERVAL 10 DAY),
  (12, 9, CURDATE() - INTERVAL 3 DAY),
  (13, 7, CURDATE() - INTERVAL 9 DAY),
  (14, 8, CURDATE() - INTERVAL 1 DAY),
  (15, 6, CURDATE() - INTERVAL 1 DAY), (15, 9, CURDATE() - INTERVAL 1 DAY),
  (17, 7, CURDATE() - INTERVAL 1 DAY),
  (19, 10, CURDATE() - INTERVAL 1 DAY), (19, 8, CURDATE() - INTERVAL 1 DAY),
  (20, 1, CURDATE() - INTERVAL 1 DAY), (20, 10, CURDATE() - INTERVAL 1 DAY),
  (24, 6, CURDATE() - INTERVAL 1 DAY),
  (26, 7, CURDATE() - INTERVAL 1 DAY);

INSERT INTO reservations (slot_id, student_id, status, reserved_at, cancelled_at) VALUES
  (22, 9, 'cancelled', CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 1 DAY);

