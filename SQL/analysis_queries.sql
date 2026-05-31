-- ============================================================
-- URBAN MOBILITY INTELLIGENCE — SQL ANALYSIS QUERIES
-- Database: PostgreSQL / MySQL / SQLite compatible
-- Table: bike_share_trips
-- ============================================================


-- ── SETUP: CREATE TABLE ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS bike_share_trips (
    trip_id              VARCHAR(20) PRIMARY KEY,
    start_time           TIMESTAMP,
    end_time             TIMESTAMP,
    start_station_id     INT,
    start_station_name   VARCHAR(100),
    end_station_id       INT,
    end_station_name     VARCHAR(100),
    bike_id              VARCHAR(20),
    user_type            VARCHAR(20),
    gender               VARCHAR(10),
    birth_year           INT,
    trip_duration_sec    INT,
    start_lat            DECIMAL(9,6),
    start_lng            DECIMAL(9,6),
    end_lat              DECIMAL(9,6),
    end_lng              DECIMAL(9,6),
    weather_condition    VARCHAR(20),
    temperature_c        DECIMAL(5,2),
    humidity_pct         INT,
    wind_speed_kmh       INT,
    is_holiday           TINYINT,
    day_of_week          VARCHAR(15)
);


-- ── QUERY 1: KPI DASHBOARD SUMMARY ───────────────────────────
-- Business Use: Executive overview — total trips, avg duration, user mix
SELECT
    COUNT(*)                                           AS total_trips,
    ROUND(AVG(trip_duration_sec / 60.0), 1)           AS avg_duration_min,
    ROUND(SUM(CASE WHEN user_type='Subscriber' THEN 1 ELSE 0 END)*100.0/COUNT(*), 1) AS subscriber_pct,
    ROUND(AVG(temperature_c), 1)                       AS avg_temp_c,
    ROUND(SUM(is_holiday)*100.0/COUNT(*), 1)           AS holiday_trip_pct
FROM bike_share_trips;


-- ── QUERY 2: HOURLY DEMAND PATTERN ───────────────────────────
-- Business Use: Identify peak hours for fleet distribution
SELECT
    HOUR(start_time)                     AS hour_of_day,
    user_type,
    COUNT(*)                             AS trip_count,
    ROUND(AVG(trip_duration_sec/60.0),1) AS avg_duration_min,
    ROUND(COUNT(*)*100.0/SUM(COUNT(*)) OVER (PARTITION BY user_type), 2) AS pct_of_user_trips
FROM bike_share_trips
GROUP BY HOUR(start_time), user_type
ORDER BY hour_of_day, user_type;


-- ── QUERY 3: WEATHER IMPACT ON RIDERSHIP ─────────────────────
-- Business Use: Predictive maintenance & demand forecasting
SELECT
    weather_condition,
    COUNT(*)                             AS total_trips,
    ROUND(AVG(trip_duration_sec/60.0),1) AS avg_duration_min,
    ROUND(AVG(temperature_c), 1)         AS avg_temp_c,
    ROUND(AVG(humidity_pct), 1)          AS avg_humidity,
    ROUND(AVG(wind_speed_kmh), 1)        AS avg_wind_kmh
FROM bike_share_trips
GROUP BY weather_condition
ORDER BY total_trips DESC;


-- ── QUERY 4: STATION NET FLOW ANALYSIS ───────────────────────
-- Business Use: Rebalancing operations — which stations need more bikes?
WITH departures AS (
    SELECT start_station_name AS station, COUNT(*) AS dep_count
    FROM bike_share_trips
    GROUP BY start_station_name
),
arrivals AS (
    SELECT end_station_name AS station, COUNT(*) AS arr_count
    FROM bike_share_trips
    GROUP BY end_station_name
)
SELECT
    d.station,
    d.dep_count                        AS departures,
    a.arr_count                        AS arrivals,
    (a.arr_count - d.dep_count)        AS net_flow,
    ROUND((d.dep_count + a.arr_count)/2.0, 1) AS utilisation_score,
    CASE
        WHEN (a.arr_count - d.dep_count) < -5 THEN 'Needs Restocking'
        WHEN (a.arr_count - d.dep_count) >  5 THEN 'Overflow Risk'
        ELSE 'Balanced'
    END AS rebalance_status
FROM departures d
JOIN arrivals a ON d.station = a.station
ORDER BY net_flow ASC;


-- ── QUERY 5: SUBSCRIBER VS CUSTOMER BEHAVIOUR ────────────────
-- Business Use: Pricing strategy & membership conversion
SELECT
    user_type,
    COUNT(*)                                           AS total_trips,
    ROUND(AVG(trip_duration_sec/60.0), 1)              AS avg_duration_min,
    ROUND(AVG(temperature_c), 1)                        AS avg_temp_when_riding,
    ROUND(SUM(CASE WHEN day_of_week IN ('Saturday','Sunday') THEN 1 ELSE 0 END)*100.0/COUNT(*),1)
                                                        AS weekend_pct,
    ROUND(SUM(CASE WHEN HOUR(start_time) BETWEEN 7 AND 9 THEN 1 ELSE 0 END)*100.0/COUNT(*),1)
                                                        AS morning_peak_pct,
    ROUND(SUM(CASE WHEN HOUR(start_time) BETWEEN 17 AND 19 THEN 1 ELSE 0 END)*100.0/COUNT(*),1)
                                                        AS evening_peak_pct
FROM bike_share_trips
GROUP BY user_type;


-- ── QUERY 6: MONTHLY SEASONALITY ─────────────────────────────
-- Business Use: Resource planning, marketing calendars
SELECT
    MONTH(start_time)                                   AS month_num,
    DATE_FORMAT(start_time, '%b')                       AS month_name,
    COUNT(*)                                            AS total_trips,
    ROUND(AVG(trip_duration_sec/60.0), 1)               AS avg_duration_min,
    ROUND(AVG(temperature_c), 1)                        AS avg_temp_c,
    ROUND(COUNT(*)*100.0/SUM(COUNT(*)) OVER(), 2)       AS pct_of_annual_trips
FROM bike_share_trips
GROUP BY MONTH(start_time), DATE_FORMAT(start_time, '%b')
ORDER BY month_num;


-- ── QUERY 7: TOP ORIGIN-DESTINATION PAIRS ────────────────────
-- Business Use: Route optimisation & docking expansion
SELECT
    start_station_name                       AS origin,
    end_station_name                         AS destination,
    COUNT(*)                                 AS trip_count,
    ROUND(AVG(trip_duration_sec/60.0), 1)   AS avg_duration_min,
    ROUND(COUNT(*)*100.0/SUM(COUNT(*)) OVER(), 2) AS pct_of_total
FROM bike_share_trips
WHERE start_station_name != end_station_name
GROUP BY start_station_name, end_station_name
ORDER BY trip_count DESC
LIMIT 15;


-- ── QUERY 8: DEMAND HEATMAP DATA (DAY × HOUR) ────────────────
-- Business Use: Staff scheduling & rebalancing windows
SELECT
    day_of_week,
    HOUR(start_time)   AS hour_of_day,
    COUNT(*)           AS trips,
    CASE
        WHEN day_of_week IN ('Saturday','Sunday') THEN 'Weekend'
        ELSE 'Weekday'
    END                AS day_type
FROM bike_share_trips
GROUP BY day_of_week, HOUR(start_time)
ORDER BY
    FIELD(day_of_week,'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'),
    hour_of_day;


-- ── QUERY 9: AGE GROUP ANALYSIS ──────────────────────────────
-- Business Use: Targeted marketing segmentation
SELECT
    CASE
        WHEN (2023 - birth_year) BETWEEN 18 AND 24 THEN '18-24'
        WHEN (2023 - birth_year) BETWEEN 25 AND 34 THEN '25-34'
        WHEN (2023 - birth_year) BETWEEN 35 AND 44 THEN '35-44'
        WHEN (2023 - birth_year) BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END                                                AS age_group,
    user_type,
    COUNT(*)                                           AS trips,
    ROUND(AVG(trip_duration_sec/60.0), 1)              AS avg_duration_min,
    ROUND(SUM(is_holiday)*100.0/COUNT(*), 1)           AS holiday_trip_pct
FROM bike_share_trips
WHERE birth_year IS NOT NULL AND (2023 - birth_year) BETWEEN 18 AND 75
GROUP BY age_group, user_type
ORDER BY age_group, user_type;


-- ── QUERY 10: HOLIDAY EFFECT ──────────────────────────────────
-- Business Use: Holiday staffing and promotional offers
SELECT
    is_holiday,
    CASE WHEN is_holiday=1 THEN 'Holiday' ELSE 'Normal Day' END AS day_type,
    user_type,
    COUNT(*)                                                     AS trips,
    ROUND(AVG(trip_duration_sec/60.0), 1)                       AS avg_duration_min,
    ROUND(AVG(temperature_c), 1)                                  AS avg_temp_c
FROM bike_share_trips
GROUP BY is_holiday, user_type
ORDER BY is_holiday DESC, user_type;


-- ── QUERY 11: ROLLING 4-WEEK DEMAND TREND ────────────────────
-- Business Use: Trend monitoring & anomaly detection
SELECT
    WEEK(start_time)                                      AS week_num,
    COUNT(*)                                              AS weekly_trips,
    ROUND(AVG(COUNT(*)) OVER (
        ORDER BY WEEK(start_time)
        ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
    ), 0)                                                 AS rolling_4wk_avg,
    ROUND(AVG(temperature_c), 1)                           AS avg_temp
FROM bike_share_trips
GROUP BY WEEK(start_time)
ORDER BY week_num;


-- ── QUERY 12: WEATHER × USER TYPE CROSS ANALYSIS ─────────────
-- Business Use: Loyalty segmentation under adverse conditions
SELECT
    weather_condition,
    user_type,
    COUNT(*)                             AS trips,
    ROUND(AVG(trip_duration_sec/60.0),1) AS avg_duration_min,
    ROUND(COUNT(*)*100.0/SUM(COUNT(*)) OVER (PARTITION BY weather_condition), 1)
                                         AS pct_within_weather
FROM bike_share_trips
GROUP BY weather_condition, user_type
ORDER BY weather_condition, trips DESC;
