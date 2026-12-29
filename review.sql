-- SQLite 3. Run in a fresh database using sqlite3 < review.sql
.bail on
.headers on
.mode csv
.import boston.csv boston
.import nj.csv nj
.import camera.csv camera
CREATE UNIQUE INDEX b_date ON boston(date);
CREATE UNIQUE INDEX n_id ON nj(id);
CREATE UNIQUE INDEX c_id ON camera(id);
-- Preserve dates with no camera coverage. Positive gaps mean higher camera counts.
CREATE VIEW departures AS
SELECT n.id, n.game, CAST(n.outbound AS INTEGER) AS riders,
       n.outbound-n.inbound AS extra_out, n.mins AS actual_minutes,
       c.estimate, c.estimate-n.outbound AS camera_gap
FROM nj n LEFT JOIN camera c ON n.id=c.id;
SELECT COUNT(*) AS matches, COUNT(camera_gap) AS paired,
       ROUND(AVG(ABS(camera_gap)),1) AS mean_abs_gap,
       SUM(extra_out) AS extra_out, SUM(actual_minutes<=60) AS observed_within_hour
FROM departures;
-- Compare volume to capacity before rounding displayed times.
WITH rates(rate) AS (VALUES (20000),(22000),(24000),(26000)),
     targets(minutes) AS (VALUES (60),(70),(80))
SELECT rate,minutes,SUM(riders*60<=rate*minutes) AS matches_covered,
       MAX(MAX(0,riders-CAST(rate*minutes/60 AS INTEGER))) AS peak_excess
FROM departures CROSS JOIN rates CROSS JOIN targets
GROUP BY rate,minutes ORDER BY rate,minutes;
-- MM/DD within 2026. June 17 snapshot includes two matches already played.
WITH alerts(pct) AS (VALUES (80),(85),(90),(95),(100))
SELECT pct,SUM(sold*1>=20000*pct/100) AS final_flags,
       SUM(CASE WHEN date>'06/17' AND NULLIF(snapshot,'') IS NOT NULL
           THEN snapshot*1>=20000*pct/100 END) AS june17_flags,
       COUNT(CASE WHEN date>'06/17' THEN NULLIF(snapshot,'') END) AS eligible
FROM boston CROSS JOIN alerts GROUP BY pct;