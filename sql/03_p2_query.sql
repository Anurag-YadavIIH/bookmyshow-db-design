-- ============================================================================
--  BookMyShow - P2
--  "List all shows on a given date at a given theatre along with their
--   respective show timings."
--
--  Parameters to change:   @theatre  and  @show_date
--  Run after 01_schema.sql + 02_sample_data.sql.
-- ============================================================================
USE bookmyshow;

SET @theatre   = 'PVR: Nexus (Forum Mall), Koramangala';
SET @show_date = '2023-04-25';

-- ---- P2 main query ----------------------------------------------------------
SELECT
    m.title                                            AS movie,
    m.certification                                    AS rating,
    l.language_name                                    AS language,
    f.format_name                                      AS format,
    sc.screen_name                                     AS screen,
    sc.sound_system                                    AS sound,
    TIME_FORMAT(s.start_time, '%h:%i %p')              AS show_time,
    -- end_time is derived, not stored: start_time + run-time
    TIME_FORMAT(
        ADDTIME(s.start_time, SEC_TO_TIME(m.duration_minutes * 60)),
        '%h:%i %p')                                    AS ends_at
FROM movie_show s
JOIN screen   sc ON sc.screen_id   = s.screen_id
JOIN theatre  t  ON t.theatre_id   = sc.theatre_id
JOIN movie    m  ON m.movie_id     = s.movie_id
JOIN language l  ON l.language_id  = s.language_id
JOIN format   f  ON f.format_id    = s.format_id
WHERE t.theatre_name = @theatre
  AND s.show_date    = @show_date
ORDER BY m.title, s.start_time;

-- ----------------------------------------------------------------------------
--  Same query, parameterised by IDs instead of names (what an app would run,
--  using the theatre_id chosen in the UI and the date the user tapped).
-- ----------------------------------------------------------------------------
-- SELECT m.title, l.language_name, f.format_name,
--        sc.screen_name, TIME_FORMAT(s.start_time,'%h:%i %p') AS show_time
-- FROM movie_show s
-- JOIN screen   sc ON sc.screen_id  = s.screen_id
-- JOIN movie    m  ON m.movie_id    = s.movie_id
-- JOIN language l  ON l.language_id = s.language_id
-- JOIN format   f  ON f.format_id   = s.format_id
-- WHERE sc.theatre_id = 1            -- :theatre_id
--   AND s.show_date   = '2023-04-25' -- :show_date
-- ORDER BY m.title, s.start_time;
