SET search_path TO vet_clinic, public;

-- 05. AI-assisted portfolio extension: business reporting.
-- Charges are assigned to appointment date, not actual payment date.
SELECT COUNT(*) AS visits,
       COUNT(DISTINCT pet_id) AS active_pets,
       COUNT(DISTINCT vet_id) AS active_vets,
       COALESCE(SUM(cost), 0) AS total_charges,
       COALESCE(SUM(cost) FILTER (WHERE paid), 0) AS paid_charges,
       COALESCE(SUM(cost) FILTER (WHERE NOT paid), 0) AS outstanding_charges,
       ROUND(100.0 * COUNT(*) FILTER (WHERE paid) / NULLIF(COUNT(*), 0), 2) AS paid_visit_rate_pct,
       ROUND(AVG(cost), 2) AS avg_visit_charge
FROM visits;

-- Compare actual observed volume and revenue by month; missing months not imputed.
SELECT DATE_TRUNC('month', visit_date)::date AS month,
       COUNT(*) AS visits,
       COUNT(DISTINCT pet_id) AS active_pets,
       COALESCE(SUM(cost) FILTER (WHERE paid), 0) AS paid_charges,
       COALESCE(SUM(cost) FILTER (WHERE NOT paid), 0) AS outstanding_charges,
       ROUND(100.0 * COUNT(*) FILTER (WHERE paid) / NULLIF(COUNT(*), 0), 2) AS paid_visit_rate_pct
FROM visits
GROUP BY 1
ORDER BY 1;

-- Specialty performance, including specialties with no activity.
SELECT ve.specialty, COUNT(DISTINCT ve.id) AS clinicians,
       COUNT(v.id) AS visits,
       ROUND(COUNT(v.id)::numeric / NULLIF(COUNT(DISTINCT ve.id), 0), 2) AS visits_per_clinician,
       COALESCE(SUM(v.cost) FILTER (WHERE v.paid), 0) AS paid_charges,
       COALESCE(SUM(v.cost) FILTER (WHERE NOT v.paid), 0) AS outstanding_charges,
       ROUND(AVG(v.cost), 2) AS average_visit_charge
FROM vets ve
LEFT JOIN visits v ON v.vet_id = ve.id
GROUP BY ve.specialty
ORDER BY paid_charges DESC, ve.specialty;
