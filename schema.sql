-- turn on foreign keys
PRAGMA foreign_keys = ON;

-- create table schema
CREATE TABLE IF NOT EXISTS episodes (
    episode_id INTEGER PRIMARY KEY,
    episode_narrative TEXT
);

CREATE TABLE IF NOT EXISTS event_types (
    type_id INTEGER PRIMARY KEY AUTOINCREMENT,
    event_type TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS states (
    state_id INTEGER PRIMARY KEY AUTOINCREMENT,
    state_fips INTEGER,
    state TEXT NOT NULL UNIQUE,
    location_type TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS events (
    event_id INTEGER PRIMARY KEY,
    episode_id INTEGER,
    type_id INTEGER NOT NULL,
    state_id INTEGER NOT NULL,
    begin_date_time TEXT NOT NULL,
    end_date_time TEXT NOT NULL,
    cz_timezone TEXT,
    damage_property REAL,
    damage_crops REAL,
    deaths_direct INTEGER NOT NULL,
    deaths_indirect INTEGER NOT NULL,
    injuries_direct INTEGER NOT NULL,
    injuries_indirect INTEGER NOT NULL,
    magnitude REAL,
    magnitude_type NVARCHAR(2),
    tor_f_scale NVARCHAR(3),
    tor_length FLOAT,
    tor_width INTEGER,
    begin_lat REAL,
    begin_lon REAL,
    end_lat REAL,
    end_lon REAL,
    event_narrative TEXT,
    FOREIGN KEY (episode_id) REFERENCES episodes (episode_id),
    FOREIGN KEY (type_id) REFERENCES event_types (type_id),
    FOREIGN KEY (state_id) REFERENCES states (state_id)
);

CREATE TABLE IF NOT EXISTS fatalities (
    fatality_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL,
    fatality_type NVARCHAR(1),
    fatality_date TEXT,
    fatality_age INTEGER,
    fatality_sex NVARCHAR(1),
    fatality_location NVARCHAR(2),
    FOREIGN KEY (event_id) REFERENCES events (event_id)
);

CREATE TABLE IF NOT EXISTS locations (
    location_id INTEGER PRIMARY KEY AUTOINCREMENT,
    event_id INTEGER NOT NULL,
    lat REAL,
    lon REAL,
    location TEXT,
    azimuth TEXT,
    range REAL,
    location_index INTEGER,
    FOREIGN KEY (event_id) REFERENCES events (event_id)
);