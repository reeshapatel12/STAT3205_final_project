-- Event-related queries

-- 1. What is the frequency of each event type per year over the 5-year period from 2010-2014?
SELECT t.event_type, strftime("%Y", e.begin_date_time) AS year, COUNT(*) AS frequency 
FROM events e JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type, year ORDER BY t.event_type, year; 

-- 2. What is the frequency of each event type per season?
SELECT t.event_type,
CASE WHEN strftime("%m", e.begin_date_time) IN ("12", "01", "02") THEN "winter"
     WHEN strftime("%m", e.begin_date_time) IN ("03", "04", "05") THEN "spring"
     WHEN strftime("%m", e.begin_date_time) IN ("06", "07", "08") THEN "summer"
     WHEN strftime("%m", e.begin_date_time) IN ("09", "10", "11") THEN "fall"
     END AS season, COUNT(*) AS event_frequency
FROM events e JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type, season ORDER BY t.event_type, season;



-- Damage- and fatality-related queries

-- 3. How does storm severity affect damages?

-- 3a. For storms with magnitude, what is the total damage for each magnitude type and level?
SELECT t.event_type, e.magnitude, e.magnitude_type, SUM(COALESCE(damage_property, 0) + COALESCE(damage_crops, 0)) AS total_damage
FROM events e JOIN event_types t ON e.type_id = t.type_id WHERE e.magnitude IS NOT NULL
GROUP BY t.event_type, e.magnitude_type, e.magnitude ORDER BY total_damage DESC;

-- 3b. For tornados, what are the damages for different levels of intensity as measured by the Fujita scale?
SELECT t.event_type, e.tor_f_scale, SUM(COALESCE(damage_property, 0) + COALESCE(damage_crops, 0)) AS total_damage
FROM events e JOIN event_types t ON e.type_id = t.type_id WHERE t.event_type = "Tornado" 
GROUP BY t.event_type, e.tor_f_scale ORDER BY e.tor_f_scale;

-- 4. What is the impact of event types on the type of damages?
SELECT t.event_type, SUM(COALESCE(damage_property, 0)) AS total_damage_property, SUM(COALESCE(damage_crops, 0)) AS total_damage_crops
FROM events e JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type ORDER BY t.event_type;

-- 5. What is the amount of fatalities by each event type (using scan and index)?
EXPLAIN QUERY PLAN 
SELECT t.event_type, COUNT(*) AS fatalities FROM fatalities f
JOIN events e ON f.event_id = e.event_id JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type ORDER BY fatalities DESC;

CREATE INDEX IF NOT EXISTS idx_events_type_id on events(type_id);
CREATE INDEX IF NOT EXISTS idx_fatalities_event_id on fatalities(event_id);

EXPLAIN QUERY PLAN
SELECT t.event_type, COUNT(*) AS fatalities FROM fatalities f
JOIN events e ON f.event_id = e.event_id JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type ORDER BY fatalities DESC;

-- 6. What is the average number of fatalities per storm per event type (for storms with fatalities)?
    SELECT t.event_type, AVG(storm_fatality_counts.fatal_count) AS avg_fatal 
    FROM (
        SELECT e.event_id, e.type_id, COUNT(f.fatality_id) AS fatal_count 
        FROM events e JOIN fatalities f on e.event_id = f.event_id
        GROUP BY e.event_id, e.type_id
    ) AS storm_fatality_counts 
    JOIN event_types t on storm_fatality_counts.type_id = t.type_id
    GROUP BY t.event_type ORDER BY avg_fatal DESC;



-- Location-related queries

-- 7. What is the frequency of each event type in US states, territories, and in bodies of water?
SELECT s.location_type, t.event_type, COUNT(*) AS event_frequency FROM events e 
JOIN event_types t ON e.type_id = t.type_id JOIN states s ON e.state_id = s.state_id
GROUP BY s.location_type, t.event_type;

-- 8. Where were people when they died and does it depend on the event type?
EXPLAIN QUERY PLAN
SELECT t.event_type, f.fatality_location, COUNT(*) AS fatality_count FROM fatalities f 
JOIN events e ON f.event_id = e.event_id JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type, f.fatality_location ORDER BY fatality_count DESC;

CREATE INDEX IF NOT EXISTS idx_fatalities_event_id ON fatalities(event_id);
CREATE INDEX IF NOT EXISTS idx_fatalities_location ON fatalities(fatality_location);
CREATE INDEX IF NOT EXISTS idx_events_type_id ON events(type_id);

EXPLAIN QUERY PLAN
SELECT t.event_type, f.fatality_location, COUNT(*) AS fatality_count FROM fatalities f 
JOIN events e ON f.event_id = e.event_id JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type, f.fatality_location ORDER BY fatality_count DESC;

-- Parameterized query function is defined in the analysis notebook