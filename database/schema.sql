-- PeerHour: Peer Study & Tutoring Slot Reservation System
-- CSCI 410 Project 2
--
-- Creates every table the API needs and fills in the subjects and rooms.
-- Run it once on an empty online MySQL database.
--
-- To get an admin: create a normal account from the app, then run
--   UPDATE users SET role = 'admin' WHERE email = 'you@example.com';

SET NAMES utf8mb4;

-- Everyone who can log in. A tutor is a student who also has a row in `tutors`.
CREATE TABLE users (
  user_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name     VARCHAR(80)  NOT NULL,
  email         VARCHAR(190) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role          ENUM('student','admin') NOT NULL DEFAULT 'student',
  created_at    DATETIME NOT NULL,
  PRIMARY KEY (user_id),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE subjects (
  subject_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  code       VARCHAR(12) NOT NULL,
  name       VARCHAR(80) NOT NULL,
  PRIMARY KEY (subject_id),
  UNIQUE KEY uq_subjects_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- capacity = the most students that can reserve one slot held in the room.
CREATE TABLE rooms (
  room_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name     VARCHAR(40) NOT NULL,
  building VARCHAR(60) NOT NULL,
  capacity SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (room_id),
  UNIQUE KEY uq_rooms_name (name, building),
  CONSTRAINT ck_rooms_capacity CHECK (capacity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- A student who registered to help others.
CREATE TABLE tutors (
  user_id    INT UNSIGNED NOT NULL,
  major      VARCHAR(80)  NOT NULL,
  bio        VARCHAR(400) NOT NULL DEFAULT '',
  created_at DATETIME NOT NULL,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_tutors_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE tutor_subjects (
  user_id    INT UNSIGNED NOT NULL,
  subject_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (user_id, subject_id),
  CONSTRAINT fk_ts_tutor   FOREIGN KEY (user_id)    REFERENCES tutors (user_id) ON DELETE CASCADE,
  CONSTRAINT fk_ts_subject FOREIGN KEY (subject_id) REFERENCES subjects (subject_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- An available time slot. Removed slots are kept so the history stays complete.
CREATE TABLE slots (
  slot_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  tutor_id   INT UNSIGNED NOT NULL,
  subject_id INT UNSIGNED NOT NULL,
  room_id    INT UNSIGNED NOT NULL,
  starts_at  DATETIME NOT NULL,
  ends_at    DATETIME NOT NULL,
  status     ENUM('open','removed') NOT NULL DEFAULT 'open',
  created_at DATETIME NOT NULL,
  PRIMARY KEY (slot_id),
  KEY ix_slots_tutor (tutor_id, starts_at),
  KEY ix_slots_room (room_id, starts_at),
  KEY ix_slots_subject (subject_id, starts_at),
  CONSTRAINT ck_slots_order  CHECK (ends_at > starts_at),
  CONSTRAINT fk_slots_tutor   FOREIGN KEY (tutor_id)   REFERENCES tutors (user_id),
  CONSTRAINT fk_slots_subject FOREIGN KEY (subject_id) REFERENCES subjects (subject_id),
  CONSTRAINT fk_slots_room    FOREIGN KEY (room_id)    REFERENCES rooms (room_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- One row per student per slot. Cancelling and booking again reuses the row.
CREATE TABLE reservations (
  reservation_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  slot_id        INT UNSIGNED NOT NULL,
  student_id     INT UNSIGNED NOT NULL,
  status         ENUM('booked','cancelled') NOT NULL DEFAULT 'booked',
  reserved_at    DATETIME NOT NULL,
  cancelled_at   DATETIME NULL,
  PRIMARY KEY (reservation_id),
  UNIQUE KEY uq_reservation (slot_id, student_id),
  KEY ix_reservations_student (student_id, status),
  CONSTRAINT fk_res_slot    FOREIGN KEY (slot_id)    REFERENCES slots (slot_id),
  CONSTRAINT fk_res_student FOREIGN KEY (student_id) REFERENCES users (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Login sessions. Only a hash of the token is stored, and each lasts 24 hours.
CREATE TABLE sessions (
  token_hash CHAR(64) NOT NULL,
  user_id    INT UNSIGNED NOT NULL,
  expires_at DATETIME NOT NULL,
  PRIMARY KEY (token_hash),
  KEY ix_sessions_expiry (expires_at),
  CONSTRAINT fk_sessions_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- CAPTCHA pictures that were handed out and not answered yet.
CREATE TABLE captchas (
  captcha_id  CHAR(32) NOT NULL,
  answer_hash CHAR(64) NOT NULL,
  expires_at  DATETIME NOT NULL,
  PRIMARY KEY (captcha_id),
  KEY ix_captchas_expiry (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Proof that an email address exists, collected before the account is created.
-- ticket_hash is set once the emailed code was typed in correctly.
CREATE TABLE email_checks (
  email       VARCHAR(190) NOT NULL,
  code_hash   VARCHAR(255) NOT NULL,
  attempts    TINYINT UNSIGNED NOT NULL DEFAULT 0,
  sent_at     DATETIME NOT NULL,
  expires_at  DATETIME NOT NULL,
  ticket_hash CHAR(64) NULL,
  PRIMARY KEY (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO subjects (code, name) VALUES
  ('CSCI250', 'Introduction to Programming'),
  ('CSCI300', 'Intermediate Programming with Objects'),
  ('CSCI335', 'Database Systems'),
  ('CSCI410', 'Mobile Applications'),
  ('MATH210', 'Calculus II'),
  ('MATH225', 'Linear Algebra'),
  ('PHYS220', 'Physics for Engineers'),
  ('ENGL201', 'Composition and Research Skills');

INSERT INTO rooms (name, building, capacity) VALUES
  ('Room 104', 'Library', 2),
  ('Room 112', 'Library', 4),
  ('Lab 203', 'Science Block', 8),
  ('Room 301', 'Main Building', 6),
  ('Seminar 5', 'Main Building', 12);
