-- ============================================================================
--  BookMyShow - Problem Solving Case
--  P1 : Schema (DDL)
--  Target : MySQL 8.x  (also runs on MariaDB 10.x)
--
--  Design goal: a theatre exposes the next 7 dates; picking a date lists every
--  show running in that theatre with its show timing. The schema below is
--  normalised up to BCNF (see docs/database_design.md for the proof).
-- ============================================================================

DROP DATABASE IF EXISTS bookmyshow;
CREATE DATABASE bookmyshow CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bookmyshow;

-- ----------------------------------------------------------------------------
-- city : a movie-going city (Bengaluru, Mumbai ...)
-- ----------------------------------------------------------------------------
CREATE TABLE city (
    city_id     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    city_name   VARCHAR(80)   NOT NULL,
    state       VARCHAR(80)   NOT NULL,
    PRIMARY KEY (city_id),
    UNIQUE KEY uq_city_name (city_name, state)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- theatre : a physical multiplex. Belongs to exactly one city.
-- ----------------------------------------------------------------------------
CREATE TABLE theatre (
    theatre_id    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    theatre_name  VARCHAR(150)  NOT NULL,
    address       VARCHAR(255)  NOT NULL,
    city_id       INT UNSIGNED  NOT NULL,
    PRIMARY KEY (theatre_id),
    UNIQUE KEY uq_theatre (theatre_name, city_id),
    CONSTRAINT fk_theatre_city
        FOREIGN KEY (city_id) REFERENCES city (city_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- screen : an audi inside a theatre. Carries its own sound system + capacity.
--          (4K Atmos, Dolby 7.1, PlayHouse ... are properties of the screen.)
-- ----------------------------------------------------------------------------
CREATE TABLE screen (
    screen_id     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    theatre_id    INT UNSIGNED  NOT NULL,
    screen_name   VARCHAR(50)   NOT NULL,          -- 'Audi 1', 'Audi 2' ...
    sound_system  VARCHAR(50)   NOT NULL,          -- '4K Dolby Atmos', 'Dolby 7.1'
    total_seats   SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (screen_id),
    UNIQUE KEY uq_screen (theatre_id, screen_name),
    CONSTRAINT fk_screen_theatre
        FOREIGN KEY (theatre_id) REFERENCES theatre (theatre_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- movie : the film itself. Language & format are NOT here because the same
--         film can run dubbed in several languages / in 2D & 3D.
-- ----------------------------------------------------------------------------
CREATE TABLE movie (
    movie_id          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    title             VARCHAR(150)  NOT NULL,
    certification     ENUM('U','UA','A','S') NOT NULL,   -- CBFC rating
    duration_minutes  SMALLINT UNSIGNED NOT NULL,        -- run-time
    PRIMARY KEY (movie_id),
    UNIQUE KEY uq_movie (title, certification)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- language : lookup. Avoids repeating 'Hindi' / 'Telugu' as free text.
-- ----------------------------------------------------------------------------
CREATE TABLE language (
    language_id    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    language_name  VARCHAR(50)   NOT NULL,
    PRIMARY KEY (language_id),
    UNIQUE KEY uq_language (language_name)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- format : lookup. 2D / 3D / IMAX / 4DX ...
-- ----------------------------------------------------------------------------
CREATE TABLE format (
    format_id    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    format_name  VARCHAR(20)   NOT NULL,
    PRIMARY KEY (format_id),
    UNIQUE KEY uq_format (format_name)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- movie_show : one scheduled screening.
--   A show = (this movie) in (this language + format) on (this screen)
--            at (this date + start time).
--   end_time is intentionally NOT stored: it is derivable from
--   start_time + movie.duration_minutes, so storing it would be redundant.
--
--   Candidate keys:
--     1) show_id                                  (surrogate PK)
--     2) (screen_id, show_date, start_time)       (a screen can't run two
--                                                  shows at the same instant)
--   Both are keys; no other attribute determines anything -> BCNF.
-- ----------------------------------------------------------------------------
CREATE TABLE movie_show (
    show_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    screen_id    INT UNSIGNED    NOT NULL,
    movie_id     INT UNSIGNED    NOT NULL,
    language_id  INT UNSIGNED    NOT NULL,
    format_id    INT UNSIGNED    NOT NULL,
    show_date    DATE            NOT NULL,
    start_time   TIME            NOT NULL,
    PRIMARY KEY (show_id),
    UNIQUE KEY uq_show_slot (screen_id, show_date, start_time),
    KEY idx_show_lookup (show_date, screen_id),     -- speeds up the P2 query
    CONSTRAINT fk_show_screen   FOREIGN KEY (screen_id)   REFERENCES screen   (screen_id),
    CONSTRAINT fk_show_movie    FOREIGN KEY (movie_id)    REFERENCES movie    (movie_id),
    CONSTRAINT fk_show_language FOREIGN KEY (language_id) REFERENCES language (language_id),
    CONSTRAINT fk_show_format   FOREIGN KEY (format_id)   REFERENCES format   (format_id)
) ENGINE=InnoDB;
