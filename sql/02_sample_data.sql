-- ============================================================================
--  BookMyShow - P1 : Sample data
--  Mirrors the screenshot: PVR Nexus (Forum Mall), Koramangala on 25-Apr-2023.
--  A few extra rows (a 2nd date + a 2nd theatre) are added so the P2 filters
--  can be seen actually filtering.
--  Run after 01_schema.sql.
-- ============================================================================
USE bookmyshow;

-- ---- city -------------------------------------------------------------------
INSERT INTO city (city_id, city_name, state) VALUES
    (1, 'Bengaluru', 'Karnataka');

-- ---- theatre ----------------------------------------------------------------
INSERT INTO theatre (theatre_id, theatre_name, address, city_id) VALUES
    (1, 'PVR: Nexus (Forum Mall), Koramangala', '21, Hosur Rd, Koramangala, Bengaluru', 1),
    (2, 'PVR: Orion Mall, Brigade Gateway',     '26/1, Dr Rajkumar Rd, Malleshwaram, Bengaluru', 1);

-- ---- screen -----------------------------------------------------------------
-- Theatre 1 (PVR Nexus) has four audis with different sound systems.
INSERT INTO screen (screen_id, theatre_id, screen_name, sound_system, total_seats) VALUES
    (1, 1, 'Audi 1', '4K Dolby Atmos', 220),
    (2, 1, 'Audi 2', 'Dolby 7.1',      180),
    (3, 1, 'Audi 3', 'PlayHouse 4K',   140),
    (4, 1, 'Audi 4', '2K Digital',     160),
    (5, 2, 'Audi 1', '4K Dolby Atmos', 200);   -- belongs to theatre 2

-- ---- movie ------------------------------------------------------------------
INSERT INTO movie (movie_id, title, certification, duration_minutes) VALUES
    (1, 'Dasara',                       'UA', 156),
    (2, 'Kisi Ka Bhai Kisi Ka Jaan',    'UA', 145),
    (3, 'Tu Jhoothi Main Makkaar',      'UA', 145),
    (4, 'Avatar: The Way of Water',     'UA', 192);

-- ---- language ---------------------------------------------------------------
INSERT INTO language (language_id, language_name) VALUES
    (1, 'Telugu'),
    (2, 'Hindi'),
    (3, 'English');

-- ---- format -----------------------------------------------------------------
INSERT INTO format (format_id, format_name) VALUES
    (1, '2D'),
    (2, '3D');

-- ---- movie_show -------------------------------------------------------------
-- (screen_id, movie_id, language_id, format_id, show_date, start_time)
-- 25-Apr-2023 @ PVR Nexus  -> exactly what the screenshot shows
INSERT INTO movie_show
    (show_id, screen_id, movie_id, language_id, format_id, show_date, start_time) VALUES
    -- Dasara (Telugu, 2D)  12:15 PM
    ( 1, 1, 1, 1, 1, '2023-04-25', '12:15:00'),
    -- Tu Jhoothi Main Makkaar (Hindi, 2D)  12:00 PM
    ( 2, 2, 3, 2, 1, '2023-04-25', '12:00:00'),
    -- Avatar: The Way of Water (English, 3D)  12:30 PM
    ( 3, 3, 4, 3, 2, '2023-04-25', '12:30:00'),
    -- Kisi Ka Bhai Kisi Ka Jaan (Hindi, 2D)  16:10 / 17:20 / 19:00 / 20:20
    ( 4, 1, 2, 2, 1, '2023-04-25', '16:10:00'),   -- 4K Atmos (Audi 1)
    ( 5, 3, 2, 2, 1, '2023-04-25', '17:20:00'),   -- premium    (Audi 3)
    ( 6, 1, 2, 2, 1, '2023-04-25', '19:00:00'),   -- 4K Atmos (Audi 1)
    ( 7, 2, 2, 2, 1, '2023-04-25', '20:20:00'),   -- Dolby 7.1 (Audi 2)

    -- 26-Apr-2023 @ PVR Nexus  -> different date, must NOT appear for the 25th
    ( 8, 1, 1, 1, 1, '2023-04-26', '12:15:00'),
    ( 9, 2, 3, 2, 1, '2023-04-26', '15:30:00'),

    -- 25-Apr-2023 @ PVR Orion  -> different theatre, must NOT appear for Nexus
    (10, 5, 4, 3, 2, '2023-04-25', '13:00:00');
