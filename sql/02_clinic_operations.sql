SET search_path TO vet_clinic, public;

-- 02. Relational analysis: one visit per record.
-- 1. Pet, veterinarian, appointment date.
SELECT p.name AS pet_name, ve.full_name AS vet_name, v.visit_date
FROM visits v
JOIN pets p ON v.pet_id = p.id
JOIN vets ve ON v.vet_id = ve.id
ORDER BY v.visit_date, v.id;

-- 2. Owner, pet and appointment in November 2024.
SELECT o.full_name AS owner_name, p.name AS pet_name, v.visit_date
FROM visits v
JOIN pets p ON v.pet_id = p.id
JOIN owners o ON p.owner_id = o.id
WHERE v.visit_date >= DATE '2024-11-01'
  AND v.visit_date < DATE '2024-12-01'
ORDER BY v.visit_date, v.id;

-- 3. Pets never seen by the clinic (anti-join).
SELECT p.id, p.name
FROM pets p
LEFT JOIN visits v ON p.id = v.pet_id
WHERE v.id IS NULL
ORDER BY p.id;

-- 4. Workload and paid revenue for every veterinarian, including zero visits.
SELECT ve.id, ve.full_name, ve.specialty,
       COUNT(v.id) AS visit_count,
       COALESCE(SUM(v.cost) FILTER (WHERE v.paid), 0) AS paid_revenue
FROM vets ve
LEFT JOIN visits v ON ve.id = v.vet_id
GROUP BY ve.id, ve.full_name, ve.specialty
ORDER BY paid_revenue DESC, ve.id;

-- 5. Veterinarians with no appointments.
SELECT ve.id, ve.full_name, ve.specialty
FROM vets ve
LEFT JOIN visits v ON ve.id = v.vet_id
WHERE v.id IS NULL
ORDER BY ve.id;

-- 6. Moscow owners: recovered chat query with English aliases.
SELECT o.full_name,
       COUNT(DISTINCT p.id) AS pets,
       COUNT(v.id) AS visits
FROM owners o
LEFT JOIN pets p ON o.id = p.owner_id
LEFT JOIN visits v ON p.id = v.pet_id
WHERE o.city = 'Москва'
GROUP BY o.id, o.full_name
ORDER BY visits DESC, o.full_name ASC;

-- 7. Specialty workload and average charge (recovered query pattern).
-- Dermatologist average is rounded to two decimals; no visits -> NULL average.
SELECT v.specialty,
       COUNT(DISTINCT v.id) AS veterinarians,
       COUNT(vst.id) AS visits,
       ROUND(AVG(vst.cost), 2) AS avg_visit_cost
FROM vets v
LEFT JOIN visits vst ON v.id = vst.vet_id
GROUP BY v.specialty
ORDER BY visits DESC, v.specialty;

-- 8. Owners with unpaid charges; pets counted only once.
SELECT o.id, o.full_name,
       COUNT(DISTINCT p.id) AS pet_count,
       COUNT(v.id) AS visit_count,
       SUM(v.cost) FILTER (WHERE NOT v.paid) AS outstanding_balance
FROM owners o
LEFT JOIN pets p ON o.id = p.owner_id
LEFT JOIN visits v ON p.id = v.pet_id
GROUP BY o.id, o.full_name
HAVING SUM(v.cost) FILTER (WHERE NOT v.paid) > 0
ORDER BY outstanding_balance DESC, o.id;
