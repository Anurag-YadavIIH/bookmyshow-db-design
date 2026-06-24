# BookMyShow — Database Design (Problem Solving Case)

A theatre exposes the **next 7 dates**. Picking a date returns **every show running in
that theatre on that date, with its show timing**. This document lists the entities,
their attributes, the table structures (normalised to **BCNF**), sample rows, and the
SQL for **P1** (schema + data) and **P2** (the show-listing query).

> Runnable SQL lives in [`/sql`](../sql). Files are numbered in execution order and were
> validated end-to-end on MySQL/MariaDB.

---

## 1. Entities

| # | Entity | What it represents |
|---|--------|--------------------|
| 1 | **city** | A city where theatres operate (Bengaluru, …). |
| 2 | **theatre** | A physical multiplex; belongs to one city. |
| 3 | **screen** | An audi inside a theatre. Owns its sound system + capacity. |
| 4 | **movie** | The film itself (title, rating, run-time). |
| 5 | **language** | Lookup of languages (Hindi, Telugu, English…). |
| 6 | **format** | Lookup of projection formats (2D, 3D, IMAX…). |
| 7 | **movie_show** | One scheduled screening: a movie, in a language + format, on a screen, at a date + start time. |

**Key modelling decisions**

- **Language & format live on the *show*, not the movie.** The same film can run dubbed
  in several languages and in both 2D & 3D, so attaching them to the movie would force
  duplicate movie rows. Putting them on the show keeps one movie row and lets each
  screening choose its own language/format (exactly what the screenshot shows: the same
  *Kisi Ka Bhai Kisi Ka Jaan* listed across multiple timings).
- **Sound system belongs to the *screen*.** “4K Atmos”, “Dolby 7.1”, “PlayHouse” are
  properties of the audi, not of an individual show — so they are stored once per screen.
- **`end_time` is not stored.** It is fully derivable as
  `start_time + movie.duration_minutes`. Storing it would be redundant data, so it is
  computed in queries instead (see P2).

---

## 2. ER diagram

```mermaid
erDiagram
    CITY      ||--o{ THEATRE    : has
    THEATRE   ||--o{ SCREEN     : contains
    SCREEN    ||--o{ MOVIE_SHOW : hosts
    MOVIE     ||--o{ MOVIE_SHOW : scheduled_as
    LANGUAGE  ||--o{ MOVIE_SHOW : in
    FORMAT    ||--o{ MOVIE_SHOW : in

    CITY {
        int     city_id PK
        varchar city_name
        varchar state
    }
    THEATRE {
        int     theatre_id PK
        varchar theatre_name
        varchar address
        int     city_id FK
    }
    SCREEN {
        int     screen_id PK
        int     theatre_id FK
        varchar screen_name
        varchar sound_system
        smallint total_seats
    }
    MOVIE {
        int      movie_id PK
        varchar  title
        enum     certification
        smallint duration_minutes
    }
    LANGUAGE {
        int     language_id PK
        varchar language_name
    }
    FORMAT {
        int     format_id PK
        varchar format_name
    }
    MOVIE_SHOW {
        bigint  show_id PK
        int     screen_id FK
        int     movie_id FK
        int     language_id FK
        int     format_id FK
        date    show_date
        time    start_time
    }
```

---

## 3. Attributes & table structures

### city
| Column | Type | Constraint | Notes |
|--------|------|-----------|-------|
| city_id | INT UNSIGNED | **PK**, auto | surrogate key |
| city_name | VARCHAR(80) | NOT NULL | |
| state | VARCHAR(80) | NOT NULL | |
| | | UNIQUE (city_name, state) | natural key |

### theatre
| Column | Type | Constraint | Notes |
|--------|------|-----------|-------|
| theatre_id | INT UNSIGNED | **PK**, auto | |
| theatre_name | VARCHAR(150) | NOT NULL | |
| address | VARCHAR(255) | NOT NULL | |
| city_id | INT UNSIGNED | **FK → city** | |
| | | UNIQUE (theatre_name, city_id) | natural key |

### screen
| Column | Type | Constraint | Notes |
|--------|------|-----------|-------|
| screen_id | INT UNSIGNED | **PK**, auto | |
| theatre_id | INT UNSIGNED | **FK → theatre** | |
| screen_name | VARCHAR(50) | NOT NULL | 'Audi 1' … |
| sound_system | VARCHAR(50) | NOT NULL | '4K Dolby Atmos' … |
| total_seats | SMALLINT UNSIGNED | NOT NULL | |
| | | UNIQUE (theatre_id, screen_name) | natural key |

### movie
| Column | Type | Constraint | Notes |
|--------|------|-----------|-------|
| movie_id | INT UNSIGNED | **PK**, auto | |
| title | VARCHAR(150) | NOT NULL | |
| certification | ENUM('U','UA','A','S') | NOT NULL | CBFC rating |
| duration_minutes | SMALLINT UNSIGNED | NOT NULL | run-time |
| | | UNIQUE (title, certification) | natural key |

### language
| Column | Type | Constraint |
|--------|------|-----------|
| language_id | INT UNSIGNED | **PK**, auto |
| language_name | VARCHAR(50) | NOT NULL, UNIQUE |

### format
| Column | Type | Constraint |
|--------|------|-----------|
| format_id | INT UNSIGNED | **PK**, auto |
| format_name | VARCHAR(20) | NOT NULL, UNIQUE |

### movie_show
| Column | Type | Constraint | Notes |
|--------|------|-----------|-------|
| show_id | BIGINT UNSIGNED | **PK**, auto | surrogate key |
| screen_id | INT UNSIGNED | **FK → screen** | |
| movie_id | INT UNSIGNED | **FK → movie** | |
| language_id | INT UNSIGNED | **FK → language** | |
| format_id | INT UNSIGNED | **FK → format** | |
| show_date | DATE | NOT NULL | the tapped date |
| start_time | TIME | NOT NULL | show timing |
| | | UNIQUE (screen_id, show_date, start_time) | a screen can't run two shows at once |

---

## 4. Normalisation analysis

**1NF — atomic columns, no repeating groups.**
Every column holds a single atomic value and every table has a primary key. The
screenshot's `"Hindi, 2D"` blob is split into separate `language_id` and `format_id`
references rather than a multi-valued text field. No comma-lists, no repeating
`time1, time2, time3` columns — each timing is its own `movie_show` row.

**2NF — no partial dependency on part of a key.**
Every table uses a single-column surrogate primary key, so no non-key attribute can
depend on *part* of a composite key. (2NF is only at risk under composite primary keys,
which none of these tables use.) Every non-key attribute depends on the whole key.

**3NF — no transitive dependency (non-key → non-key).**
Attributes are stored against the entity they actually describe:
- `sound_system` lives on **screen**, not on **movie_show** — otherwise it would
  transitively depend on the show via its screen and be duplicated across every show on
  that screen.
- `city_name` lives on **city**, not copied into **theatre**.
- `theatre_name` is *not* stored on **movie_show**; it is reached via
  `screen → theatre`.
- `duration_minutes` lives on **movie**, so `end_time` is never stored against a show.

**BCNF — every determinant is a candidate key.**
Check the only table with more than one candidate key, **movie_show**:
- Candidate key 1: `show_id` (surrogate PK).
- Candidate key 2: `(screen_id, show_date, start_time)` — a screen can host only one
  show at a given date/time (enforced by `UNIQUE`).
- No other attribute determines any other attribute. Both determinants are candidate
  keys ⇒ **BCNF holds**. All lookup/parent tables are trivially BCNF (single-attribute
  keys, no non-trivial FDs among non-keys).

---

## 5. Example rows

**theatre**

| theatre_id | theatre_name | city_id |
|---|---|---|
| 1 | PVR: Nexus (Forum Mall), Koramangala | 1 |
| 2 | PVR: Orion Mall, Brigade Gateway | 1 |

**screen** (theatre 1)

| screen_id | screen_name | sound_system | total_seats |
|---|---|---|---|
| 1 | Audi 1 | 4K Dolby Atmos | 220 |
| 2 | Audi 2 | Dolby 7.1 | 180 |
| 3 | Audi 3 | PlayHouse 4K | 140 |

**movie**

| movie_id | title | certification | duration_minutes |
|---|---|---|---|
| 1 | Dasara | UA | 156 |
| 2 | Kisi Ka Bhai Kisi Ka Jaan | UA | 145 |
| 3 | Tu Jhoothi Main Makkaar | UA | 145 |
| 4 | Avatar: The Way of Water | UA | 192 |

**movie_show** (25-Apr-2023 @ PVR Nexus)

| show_id | screen_id | movie_id | language_id | format_id | show_date | start_time |
|---|---|---|---|---|---|---|
| 1 | 1 | 1 | 1 (Telugu) | 1 (2D) | 2023-04-25 | 12:15 |
| 2 | 2 | 3 | 2 (Hindi) | 1 (2D) | 2023-04-25 | 12:00 |
| 3 | 3 | 4 | 3 (English) | 2 (3D) | 2023-04-25 | 12:30 |
| 4 | 1 | 2 | 2 (Hindi) | 1 (2D) | 2023-04-25 | 16:10 |
| 5 | 3 | 2 | 2 (Hindi) | 1 (2D) | 2023-04-25 | 17:20 |
| 6 | 1 | 2 | 2 (Hindi) | 1 (2D) | 2023-04-25 | 19:00 |
| 7 | 2 | 2 | 2 (Hindi) | 1 (2D) | 2023-04-25 | 20:20 |

Full insert script: [`sql/02_sample_data.sql`](../sql/02_sample_data.sql).

---

## 6. P1 — Schema (DDL)

See [`sql/01_schema.sql`](../sql/01_schema.sql) for the complete `CREATE DATABASE` /
`CREATE TABLE` statements (InnoDB, foreign keys, unique constraints, and a covering index
`idx_show_lookup (show_date, screen_id)` for the P2 lookup).

---

## 7. P2 — List all shows for a date + theatre

Full query: [`sql/03_p2_query.sql`](../sql/03_p2_query.sql).

```sql
SET @theatre   = 'PVR: Nexus (Forum Mall), Koramangala';
SET @show_date = '2023-04-25';

SELECT
    m.title                               AS movie,
    l.language_name                       AS language,
    f.format_name                         AS format,
    sc.screen_name                        AS screen,
    sc.sound_system                       AS sound,
    TIME_FORMAT(s.start_time, '%h:%i %p') AS show_time,
    TIME_FORMAT(
        ADDTIME(s.start_time, SEC_TO_TIME(m.duration_minutes * 60)),
        '%h:%i %p')                       AS ends_at
FROM movie_show s
JOIN screen   sc ON sc.screen_id   = s.screen_id
JOIN theatre  t  ON t.theatre_id   = sc.theatre_id
JOIN movie    m  ON m.movie_id     = s.movie_id
JOIN language l  ON l.language_id  = s.language_id
JOIN format   f  ON f.format_id    = s.format_id
WHERE t.theatre_name = @theatre
  AND s.show_date    = @show_date
ORDER BY m.title, s.start_time;
```

**Output** (matches the screenshot; the 26-Apr rows and the Orion theatre row are
correctly excluded):

| movie | language | format | screen | sound | show_time | ends_at |
|---|---|---|---|---|---|---|
| Avatar: The Way of Water | English | 3D | Audi 3 | PlayHouse 4K | 12:30 PM | 03:42 PM |
| Dasara | Telugu | 2D | Audi 1 | 4K Dolby Atmos | 12:15 PM | 02:51 PM |
| Kisi Ka Bhai Kisi Ka Jaan | Hindi | 2D | Audi 1 | 4K Dolby Atmos | 04:10 PM | 06:35 PM |
| Kisi Ka Bhai Kisi Ka Jaan | Hindi | 2D | Audi 3 | PlayHouse 4K | 05:20 PM | 07:45 PM |
| Kisi Ka Bhai Kisi Ka Jaan | Hindi | 2D | Audi 1 | 4K Dolby Atmos | 07:00 PM | 09:25 PM |
| Kisi Ka Bhai Kisi Ka Jaan | Hindi | 2D | Audi 2 | Dolby 7.1 | 08:20 PM | 10:45 PM |
| Tu Jhoothi Main Makkaar | Hindi | 2D | Audi 2 | Dolby 7.1 | 12:00 PM | 02:25 PM |

---

## 8. How to run

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p bookmyshow < sql/02_sample_data.sql
mysql -u root -p bookmyshow --table < sql/03_p2_query.sql
```

> The “next 7 dates” strip in the UI is a presentation concern, not a stored entity:
> the app generates `CURDATE() … CURDATE() + INTERVAL 6 DAY` and runs the P2 query for
> whichever date the user taps.
