SET search_path TO vet_clinic, public;

-- 04. Timestamp analysis.
-- 1. Corrected historical chat query: December 2024 weekend appointments.
SELECT v.id, p.name, v.visit_date, v.reason
FROM visits v
JOIN pets p ON v.pet_id = p.id
WHERE v.visit_date >= DATE '2024-12-01'
  AND v.visit_date < DATE '2025-01-01'
  AND EXTRACT(ISODOW FROM v.visit_date) IN (6, 7)
ORDER BY v.visit_date, v.id;

-- 2. December visits charged above RUB 3,000.
SELECT id, visit_date, pet_id, cost
FROM visits
WHERE visit_date >= DATE '2024-12-01'
  AND visit_date < DATE '2025-01-01'
  AND cost > 3000
ORDER BY visit_date, id;

-- 3. Monthly appointments and charges in 2024.
SELECT DATE_TRUNC('month', visit_date)::date AS month,
       COUNT(*) AS appointments,
       SUM(cost) AS total_charges,
       COALESCE(SUM(cost) FILTER (WHERE paid), 0) AS paid_revenue,
       ROUND(AVG(cost), 2) AS avg_charge
FROM visits
WHERE visit_date >= DATE '2024-01-01'
  AND visit_date < DATE '2025-01-01'
GROUP BY 1
ORDER BY 1;

-- 4. Hourly appointment volume.
SELECT EXTRACT(HOUR FROM visit_date)::int AS hour_of_day,
       COUNT(*) AS appointments
FROM visits
GROUP BY 1
ORDER BY 1;

-- 5. Visits strictly after 16:30.
SELECT id, visit_date, reason
FROM visits
WHERE visit_date::time > TIME '16:30'
ORDER BY visit_date, id;

-- 6. Most expensive visit in each quarter; return all ties.
SELECT v.id, v.visit_date, DATE_TRUNC('quarter', v.visit_date)::date AS quarter,
       v.cost
FROM visits v
WHERE v.cost = (
    SELECT MAX(v2.cost)
    FROM visits v2
    WHERE DATE_TRUNC('quarter', v2.visit_date) = DATE_TRUNC('quarter', v.visit_date)
)
ORDER BY quarter, v.id;

-- 7. Formatted visit report and age at appointment.
SELECT p.name, TO_CHAR(v.visit_date, 'DD.MM.YYYY HH24:MI') AS appointment,
       AGE(v.visit_date::date, p.birth_date) AS age_at_visit
FROM visits v
JOIN pets p ON p.id = v.pet_id
ORDER BY v.visit_date, v.id;

-- 8. Staff tenure relative to a fixed reference date for reproducibility.
SELECT id, full_name, AGE(DATE '2025-01-01', hired_at) AS tenure,
       DATE '2025-01-01' - hired_at AS days_employed
FROM vets
ORDER BY id;
