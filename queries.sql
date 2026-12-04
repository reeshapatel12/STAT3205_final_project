/* At least six correct, commented queries with the required JOINs, GROUP BYs, and subquery (9). 
Parameterized lookup function, with no SQL built by pasting strings together (3).
Two indexes, with EXPLAIN QUERY PLAN output before and after (3). */

/* 
INCLUDE:
and one subquery
- write one function (in Python or R) that lets a user look up events by a value they
supply (for example, a state, a county, or an event type) using a parameterized query;
- create at least two indexes, and use EXPLAIN QUERY PLAN on one query, before and after the index, 
to show that the index is used.
*/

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
     END AS season
FROM events e JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type, season ORDER BY t.event_type, season;

-- Damage- and casualty-related queries

-- 3. How does storm severity affect damages?

-- 3a. For storms with magnitude, what is the total damage for each magnitude type and level?
SELECT t.event_type, e.magnitude, e.magnitude_type, SUM(COALESCE(damage_property, 0) + COALESCE(damage_crops, 0)) AS total_damage
FROM events e JOIN event_types t ON e.type_id = t.type_id WHERE e.magnitude IS NOT NULL
GROUP BY t.event_type, e.magnitude_type, e.magnitude ORDER BY total_damage DESC;

-- 3b. For tornados, how do different intensity levels, using the Fujita scale, affect damages?
SELECT t.event_type, e.tor_f_scale, SUM(COALESCE(damage_property, 0) + COALESCE(damage_crops, 0)) AS total_damage
FROM events e JOIN event_types t ON e.type_id = t.type_id WHERE t.event_type = "Tornado" 
ORDER BY e.tor_f_scale;

-- 4. What is the impact of event types on the type of damages?
SELECT t.event_type, SUM(damage_property) AS total_damage_property, SUM(damage_crops) AS total_damage_crops
FROM events e JOIN event_types t ON e.type_id = t.type_id
GROUP BY t.event_type ORDER BY t.event_type;

-- 5. How does the magnitude casualties vary by event type?

-- 6. How does the length of a storm affect the resulting damages or casualties?


-- Location-related queries

-- 7. Which events are more common in certain locations

-- 7a. Which events are more common in specific US regions (east, west, north, south)

-- 7b. Which events are more common in US states, territories, or in bodies of water

-- 8. Where were people when they died and does it depend on the event type?