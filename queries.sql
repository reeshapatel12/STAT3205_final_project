/* At least six correct, commented queries with the required JOINs, GROUP BYs, and subquery (9). 
Parameterized lookup function, with no SQL built by pasting strings together (3).
Two indexes, with EXPLAIN QUERY PLAN output before and after (3). */

/* 
INCLUDE:
- two JOINs, two GROUP BY aggregations, and one subquery
- write one function (in Python or R) that lets a user look up events by a value they
supply (for example, a state, a county, or an event type) using a parameterized query;
- create at least two indexes, and use EXPLAIN QUERY PLAN on one query, before and after the index, 
to show that the index is used.
*/

-- Event-related queries

-- 1. Does the frequency of certain events change over the 5-year period from 2010-2014?

-- 2. Are there any seasonal patterns for certain event types?


-- Damage- and casualty-related queries

-- 3. How does storm severity affect damages?

-- 3a. For storms with magnitude, how does each magnitude type affect damages?

-- 3b. For tornados, how do different intensity levels, using the Fujita scale, affect damages?

-- 4. How does the event type affect the type of damages?

-- 5. How does the magnitude casualties vary by event type?

-- 6. How does the length of a storm affect the resulting damages or casualties?


-- Location-related queries

-- 7. Which events are more common in certain locations

-- 7a. Which events are more common in specific US regions (east, west, north, south)

-- 7b. Which events are more common in US states, territories, or in bodies of water

-- 8. Where were people when they died and does it depend on the event type?