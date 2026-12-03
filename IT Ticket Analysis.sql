CREATE DATABASE IT_Ticket;
USE IT_Ticket;

-- Create table for storing the dataset
CREATE TABLE tickets (
  `ID Ticket` VARCHAR(50),
  `Date` DATE,
  `Employee ID` INT,
  `Agent ID` INT,
  `Request Category` VARCHAR(100),
  `Issue Type` VARCHAR(100),
  `Severity` VARCHAR(50),
  `Priority` VARCHAR(50),
  `Resolution Time (Days)` DECIMAL(10,2),
  `Satisfaction Rate` DECIMAL(5,2)
);

SET SESSION sql_mode ='';

LOAD DATA INFILE 
'C:/8.-IT-Tickets-Analysis_Challenge-8.csv'
INTO TABLE tickets
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

Select * from tickets;

SET sql_mode = 'STRICT_ALL_TABLES';

SELECT date FROM tickets LIMIT 20;

-- 1. Average Resolution Time
SELECT AVG(`Resolution Time (Days)`) AS avg_resolution_days FROM tickets;

-- 2. Total Tickets Raised
SELECT COUNT(*) AS total_tickets FROM tickets;

-- 3. Total Tickets Per Agent
SELECT `Agent ID`, COUNT(*) AS tickets_handled
FROM tickets
GROUP BY `Agent ID`
ORDER BY tickets_handled DESC;

-- 4. Average Satisfaction Rate
SELECT AVG(`Satisfaction Rate`) AS avg_satisfaction
FROM tickets
WHERE `Satisfaction Rate` IS NOT NULL;

-- 5. Highest Satisfaction Rate Per Agent
SELECT `Agent ID`, MAX(`Satisfaction Rate`) AS max_satisfaction
FROM tickets
GROUP BY `Agent ID`
ORDER BY max_satisfaction DESC;

-- 6. Total Resolution Days by Agent
SELECT `Agent ID`, SUM(`Resolution Time (Days)`) AS total_resolution_days
FROM tickets
GROUP BY `Agent ID`
ORDER BY total_resolution_days DESC;

-- 7. Max Resolution Time Overall
SELECT MAX(`Resolution Time (Days)`) AS max_resolution_days FROM tickets;

-- 8. Min Resolution Time
SELECT MIN(`Resolution Time (Days)`) AS min_resolution_days FROM tickets;

-- 9. Tickets by Category
SELECT `Request Category`, COUNT(*) AS total_tickets
FROM tickets
GROUP BY `Request Category`
ORDER BY total_tickets DESC;

-- 10. Resolution Efficiency Score (Satisfaction per resolution day)
SELECT `Agent ID`,
       SUM(`Satisfaction Rate`) AS total_satisfaction,
       SUM(`Resolution Time (Days)`) AS total_days,
       SUM(`Satisfaction Rate`) / SUM(`Resolution Time (Days)`) AS efficiency_score
FROM tickets
WHERE `Satisfaction Rate` IS NOT NULL
GROUP BY `Agent ID`
ORDER BY efficiency_score DESC;

-- 11. Top Performing Agent by Satisfaction
SELECT `Agent ID`, AVG(`Satisfaction Rate`) AS avg_satisfaction
FROM tickets
GROUP BY `Agent ID`
ORDER BY avg_satisfaction DESC
LIMIT 1;

-- 12. Lowest Performing Agent by Satisfaction
SELECT `Agent ID`, AVG(`Satisfaction Rate`) AS avg_satisfaction
FROM tickets
GROUP BY `Agent ID`
ORDER BY avg_satisfaction ASC
LIMIT 1;

-- 13. Average Resolution Time by Category
SELECT `Request Category`, AVG(`Resolution Time (Days)`) AS avg_resolution_days
FROM tickets
GROUP BY `Request Category`
ORDER BY avg_resolution_days;

-- 14. Tickets Resolved in Less Than a Day
SELECT COUNT(*) AS tickets_less_than_a_day
FROM tickets
WHERE `Resolution Time (Days)` < 1;

-- 15. High Priority Tickets
SELECT `Priority`, COUNT(*) AS total_tickets
FROM tickets
GROUP BY `Priority`
ORDER BY total_tickets DESC;

-- 16. IT Errors vs Requests
SELECT `Issue Type`, COUNT(*) AS total_tickets
FROM tickets
GROUP BY `Issue Type`;

-- 17. Tickets per Month
SELECT DATE_FORMAT(`Date`, '%Y-%m') AS month, COUNT(*) AS total_tickets
FROM tickets
GROUP BY month
ORDER BY month;

-- 18. Running Total of Tickets
SELECT DATE(`Date`) AS day,
       COUNT(*) AS tickets_on_day,
       SUM(COUNT(*)) OVER (ORDER BY DATE(`Date`)) AS running_total
FROM tickets
GROUP BY day
ORDER BY day;

-- 19. Rank Agents by Avg Satisfaction
SELECT `Agent ID`, AVG(`Satisfaction Rate`) AS avg_satisfaction,
       RANK() OVER (ORDER BY AVG(`Satisfaction Rate`) DESC) AS rank_by_satisfaction
FROM tickets
GROUP BY `Agent ID`;

-- 20. Tickets Per Day
SELECT DATE(`Date`) AS day, COUNT(*) AS tickets
FROM tickets
GROUP BY day
ORDER BY day;

-- 21. % of Tickets Resolved Within SLA (≤ 3 days)
SELECT 
  SUM(CASE WHEN `Resolution Time (Days)` <= 3 THEN 1 ELSE 0 END) / COUNT(*) * 100 AS pct_within_sla
FROM tickets;

-- 22. % of Satisfied Customers (Satisfaction ≥ 4)
SELECT 
  SUM(CASE WHEN `Satisfaction Rate` >= 4 THEN 1 ELSE 0 END) / COUNT(*) * 100 AS pct_satisfied
FROM tickets
WHERE `Satisfaction Rate` IS NOT NULL;

-- 23. Average Resolution Time by Issue Type (SWITCH equivalent)
SELECT `Issue Type`, AVG(`Resolution Time (Days)`) AS avg_resolution_days
FROM tickets
GROUP BY `Issue Type`;

-- 24. Tickets Closed Faster Than Agent’s Average
WITH agent_avg AS (
  SELECT `Agent ID`, AVG(`Resolution Time (Days)`) AS avg_res
  FROM tickets
  GROUP BY `Agent ID`
)
SELECT t.`ID Ticket`, t.`Agent ID`, t.`Resolution Time (Days)`, a.avg_res
FROM tickets t
JOIN agent_avg a ON t.`Agent ID` = a.`Agent ID`
WHERE t.`Resolution Time (Days)` < a.avg_res;

-- 25. Agent Ticket Load %
SELECT `Agent ID`, COUNT(*) AS tickets_handled,
       COUNT(*) / (SELECT COUNT(*) FROM tickets) * 100 AS ticket_load_pct
FROM tickets
GROUP BY `Agent ID`
ORDER BY ticket_load_pct DESC;

-- 26. Standard Deviation of Resolution Time
SELECT STDDEV_POP(`Resolution Time (Days)`) AS stddev_resolution_time
FROM tickets;

-- 27. Cumulative Satisfaction Score
SELECT DATE(`Date`) AS day,
       SUM(`Satisfaction Rate`) AS daily_satisfaction,
       SUM(SUM(`Satisfaction Rate`)) OVER (ORDER BY DATE(`Date`)) AS cumulative_satisfaction
FROM tickets
WHERE `Satisfaction Rate` IS NOT NULL
GROUP BY day
ORDER BY day;

-- 28. Average Satisfaction by Category & Severity
SELECT `Request Category`, `Severity`,
       AVG(`Satisfaction Rate`) AS avg_satisfaction,
       COUNT(*) AS total_tickets
FROM tickets
GROUP BY `Request Category`, `Severity`
ORDER BY `Request Category`, `Severity`;

-- 29. Tickets Resolved Per Working Day (Excludes weekends)
SELECT DATE_ADD(`Date`, INTERVAL CAST(`Resolution Time (Days)` AS SIGNED) DAY) AS resolved_day,
       COUNT(*) AS tickets_resolved
FROM tickets
WHERE DAYOFWEEK(DATE_ADD(`Date`, INTERVAL CAST(`Resolution Time (Days)` AS SIGNED) DAY)) NOT IN (1,7)
GROUP BY resolved_day
ORDER BY resolved_day;

-- 30. Agent Effectiveness Score (Weighted Composite Metric)
WITH agent_stats AS (
  SELECT `Agent ID`,
         AVG(`Satisfaction Rate`) AS avg_satisfaction,
         COUNT(*) AS tickets_handled,
         AVG(`Resolution Time (Days)`) AS avg_resolution_days
  FROM tickets
  GROUP BY `Agent ID`
),
max_stats AS (
  SELECT MAX(tickets_handled) AS max_tickets FROM agent_stats
)
SELECT a.`Agent ID`,
       a.avg_satisfaction,
       a.tickets_handled,
       a.avg_resolution_days,
       (a.avg_satisfaction * 0.5) +
       ((a.tickets_handled / m.max_tickets) * 0.3) +
       ((1 / (1 + a.avg_resolution_days)) * 0.2) AS effectiveness_score
FROM agent_stats a
CROSS JOIN max_stats m
ORDER BY effectiveness_score DESC;
