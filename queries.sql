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



-- Damage- and casualty-related queries

-- 3. How does storm severity affect damages?

-- 3a. For storms with magnitude, what is the total damage for each magnitude type and level?
SELECT t.event_type, e.magnitude, e.magnitude_type, SUM(COALESCE(damage_property, 0) + COALESCE(damage_crops, 0)) AS total_damage
FROM events e JOIN event_types t ON e.type_id = t.type_id WHERE e.magnitude IS NOT NULL
GROUP BY t.event_type, e.magnitude_type, e.magnitude ORDER BY total_damage DESC;

-- 3b. For tornados, what are the damages for different levels of intensity as measured by the Fujita scale?
SELECT t.event_type, e.tor_f_scale, SUM(COALESCE(damage_property, 0) + COALESCE(damage_crops, 0)) AS total_damage
FROM events e JOIN event_types t ON e.type_id = t.type_id WHERE t.event_type = "Tornado" 
GROUP BY e.tor_f_scale ORDER BY e.tor_f_scale;

-- 4. What is the impact of event types on the type of damages?
SELECT t.event_type, SUM(damage_property) AS total_damage_property, SUM(damage_crops) AS total_damage_crops
FROM events e JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type ORDER BY t.event_type;

-- 5. What is the amount of casualties by each event type (using scan and index)?
EXPLAIN QUERY PLAN 
SELECT t.event_type, COUNT(*) AS casualties FROM fatalities f
JOIN events e ON f.event_id = e.event_id JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type ORDER BY casualties DESC;

CREATE INDEX IF NOT EXISTS idx_events_type_id on events(type_id);

EXPLAIN QUERY PLAN
SELECT t.event_type, COUNT(*) AS casualties FROM fatalities f
JOIN events e ON f.event_id = e.event_id JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type ORDER BY casualties DESC;

-- 6. Wnat is the average number of fatalities per storm type?
    SELECT t.event_type, AVG(fatal_count) AS avg_fatal 
    FROM (
        SELECT t.event_type, COUNT(f.fatality_id) AS fatal_count FROM fatalities f
        JOIN events e ON f.event_id = e.event_id JOIN event_types t ON e.type_id = t.type_id
        GROUP BY t.event_type
    ) AS fatal_counts GROUP BY t.event_type ORDER BY avg_fatal DESC;

-- 7. What are the damages and casualties for storms of different lengths?
SELECT julianday(e.end_date_time) - julianday(e.begin_date_time) AS storm_length_days,
       SUM(COALESCE(damage_property, 0) + COALESCE(damage_crops, 0)) AS total_damage,
       COUNT(f.fatality_id) AS casualties
FROM events e JOIN event_types t ON e.type_id = t.type_id LEFT JOIN fatalities f ON e.event_id = f.event_id
GROUP BY storm_length_days ORDER BY storm_length_days;



-- Location-related queries

-- 8. What is the frequency of each event type in US states, territories, and in bodies of water?
SELECT s.location_type, t.event_type, COUNT(*) AS event_frequency FROM events e 
JOIN event_types t ON e.type_id = t.type_id JOIN states s ON e.state_id = s.state_id
GROUP BY s.location_type, t.event_type;

-- 9. Where were people when they died and does it depend on the event type?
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