-- Toronto 311 Service Requests: 2025 volume, outcomes and seasonal demand
-- Author: Gautham Krishna Radhakrishnan Nair
--
-- Source: City of Toronto Open Data, "311 Service Requests - Customer Initiated"
--         https://open.toronto.ca/dataset/311-service-requests-customer-initiated/
-- Engine: SQLite
-- Tables: sr2025 (500,269 rows, calendar year 2025)
--         sr2026 (partial year, used only in Q9)
--
-- Load the data with sqlite_load.py before running these queries.


-- Q1. What period does the 2025 extract actually cover, and how many requests?
SELECT COUNT(*) AS total_rows,
       MIN("Creation Date") AS earliest,
       MAX("Creation Date") AS latest
FROM sr2025;


-- Q2. Data quality: is the field we group on ever missing?
SELECT COUNT(*) AS null_type_count
FROM sr2025
WHERE "Service Request Type" IS NULL
   OR TRIM("Service Request Type") = '';


-- Q3. Data quality: what status values does the file actually contain?
SELECT "Status" AS status,
       COUNT(*) AS request_count
FROM sr2025
GROUP BY "Status"
ORDER BY request_count DESC;


-- Q4. Which service request types generate the most volume?
SELECT "Service Request Type" AS request_type,
       COUNT(*) AS request_count
FROM sr2025
GROUP BY "Service Request Type"
ORDER BY request_count DESC
LIMIT 10;


-- Q5. How does total request volume move across the year?
SELECT SUBSTR("Creation Date", 1, 7) AS month,
       COUNT(*) AS request_count
FROM sr2025
GROUP BY month
ORDER BY month;


-- Q6. Which wards generate the most request volume?
SELECT "Ward" AS ward,
       COUNT(*) AS request_count
FROM sr2025
GROUP BY "Ward"
ORDER BY request_count DESC;


-- Q7. What share of requests reach a resolved state, by division?
--     Resolution is defined as Status in ('Completed', 'Closed').
SELECT "Division" AS division,
       COUNT(*) AS total_requests,
       SUM(CASE WHEN "Status" IN ('Completed', 'Closed') THEN 1 ELSE 0 END) AS resolved_requests,
       ROUND(100.0 * SUM(CASE WHEN "Status" IN ('Completed', 'Closed') THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS resolved_pct
FROM sr2025
GROUP BY "Division"
ORDER BY total_requests DESC;


-- Q8. The Environment division resolves well below the others. Which types drive that?
SELECT "Service Request Type" AS request_type,
       COUNT(*) AS total_requests,
       SUM(CASE WHEN "Status" IN ('Completed', 'Closed') THEN 1 ELSE 0 END) AS resolved_requests,
       ROUND(100.0 * SUM(CASE WHEN "Status" IN ('Completed', 'Closed') THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS resolved_pct
FROM sr2025
WHERE "Division" = 'Environment'
GROUP BY "Service Request Type"
ORDER BY total_requests DESC;


-- Q9. What drove the February volume spike? Top types within that month.
SELECT "Service Request Type" AS request_type,
       COUNT(*) AS request_count
FROM sr2025
WHERE SUBSTR("Creation Date", 1, 7) = '2025-02'
GROUP BY "Service Request Type"
ORDER BY request_count DESC
LIMIT 10;


-- Q10. How large is seasonal snow demand, and does the pattern repeat in 2026?
--     Monthly snow-related counts per year, joined on month number.
WITH m25 AS (
  SELECT SUBSTR("Creation Date", 6, 2) AS month_num, COUNT(*) AS requests
  FROM sr2025
  WHERE "Service Request Type" LIKE '%Snow%'
     OR "Service Request Type" LIKE '%Plow%'
     OR "Service Request Type" LIKE '%Icy%'
  GROUP BY month_num
),
m26 AS (
  SELECT SUBSTR("Creation Date", 6, 2) AS month_num, COUNT(*) AS requests
  FROM sr2026
  WHERE "Service Request Type" LIKE '%Snow%'
     OR "Service Request Type" LIKE '%Plow%'
     OR "Service Request Type" LIKE '%Icy%'
  GROUP BY month_num
)
SELECT m25.month_num AS month,
       m25.requests AS snow_2025,
       m26.requests AS snow_2026
FROM m25
LEFT JOIN m26 ON m25.month_num = m26.month_num
ORDER BY m25.month_num;
