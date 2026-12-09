SET search_path TO vet_clinic, public;

-- 03. Nested queries and cross-entity comparisons.
-- 1. Recovered chat query: pets heavier than their raw species average.
SELECT p.name, p.species, p.weight_kg
FROM pets p
WHERE p.weight_kg > (
    SELECT AVG(p2.weight_kg)
    FROM pets p2
    WHERE p2.species = p.species
)
ORDER BY p.weight_kg DESC, p.id;

-- 2. Visits above the average visit charge.
SELECT id, visit_date, diagnosis, cost
FROM visits
WHERE cost > (SELECT AVG(cost) FROM visits)
ORDER BY cost DESC, id;

-- 3. Owner paid spending above average across all owners, including zero spend.
WITH owner_spend AS (
    SELECT o.id, o.full_name,
           COALESCE(SUM(v.cost) FILTER (WHERE v.paid), 0) AS paid_spend
    FROM owners o
    LEFT JOIN pets p ON p.owner_id = o.id
    LEFT JOIN visits v ON v.pet_id = p.id
    GROUP BY o.id, o.full_name
)
SELECT id, full_name, paid_spend
FROM owner_spend
WHERE paid_spend > (SELECT AVG(paid_spend) FROM owner_spend)
ORDER BY paid_spend DESC, id;

-- 4. Date and cost of each pet's latest visit; retain unvisited pets.
SELECT p.id, p.name,
       (SELECT v.visit_date FROM visits v WHERE v.pet_id = p.id
        ORDER BY v.visit_date DESC, v.id DESC LIMIT 1) AS last_visit,
       (SELECT v.cost FROM visits v WHERE v.pet_id = p.id
        ORDER BY v.visit_date DESC, v.id DESC LIMIT 1) AS last_visit_cost
FROM pets p
ORDER BY p.id;

-- 5. Repeat appointments more than 120 days after the immediately preceding visit.
-- Timestamp difference rather than calendar-month or date-only difference.
-- The inner query locates the most recent prior visit, including a tie on time.
WITH repeat_visits AS (
    SELECT v.id AS visit_id, p.id AS pet_id, p.name AS pet_name,
           v.reason, v.visit_date,
           (SELECT prev.visit_date
            FROM visits prev
            WHERE prev.pet_id = v.pet_id
              AND (prev.visit_date, prev.id) < (v.visit_date, v.id)
            ORDER BY prev.visit_date DESC, prev.id DESC
            LIMIT 1) AS previous_visit
    FROM visits v
    JOIN pets p ON p.id = v.pet_id
)
SELECT visit_id, pet_id, pet_name, reason,
       previous_visit, visit_date,
       visit_date - previous_visit AS elapsed
FROM repeat_visits
WHERE visit_date - previous_visit > INTERVAL '120 days'
ORDER BY visit_date, visit_id;

-- Count unique animals, not repeat appointments.
SELECT COUNT(DISTINCT v.pet_id) AS pets_with_long_gap
FROM visits v
WHERE v.visit_date - (
    SELECT prev.visit_date
    FROM visits prev
    WHERE prev.pet_id = v.pet_id
      AND (prev.visit_date, prev.id) < (v.visit_date, v.id)
    ORDER BY prev.visit_date DESC, prev.id DESC
    LIMIT 1
) > INTERVAL '120 days';

-- 6. Veterinarians who treated both cats and dogs (INTERSECT).
SELECT v.vet_id
FROM visits v JOIN pets p ON v.pet_id = p.id
WHERE p.species IN ('Кот','Кошка')
INTERSECT
SELECT v.vet_id
FROM visits v JOIN pets p ON v.pet_id = p.id
WHERE p.species = 'Собака'
ORDER BY vet_id;

-- 7. Vets with recorded visits but no unpaid appointments.
-- EXISTS avoids treating a vet with no appointments as a perfect payer record.
SELECT ve.id, ve.full_name
FROM vets ve
WHERE EXISTS (SELECT 1 FROM visits v WHERE v.vet_id = ve.id)
  AND NOT EXISTS (
      SELECT 1 FROM visits v WHERE v.vet_id = ve.id AND NOT v.paid
  )
ORDER BY ve.id;

-- 8. Pets whose latest appointment remains unpaid.
SELECT p.id, p.name
FROM pets p
WHERE FALSE = (
    SELECT v.paid FROM visits v WHERE v.pet_id = p.id
    ORDER BY v.visit_date DESC, v.id DESC LIMIT 1
)
ORDER BY p.id;

-- 9. Month with highest paid revenue; ALL keeps ties.
WITH monthly AS (
    SELECT EXTRACT(YEAR FROM visit_date) AS year,
           EXTRACT(MONTH FROM visit_date) AS month,
           SUM(cost) AS paid_revenue
    FROM visits
    WHERE paid
    GROUP BY 1, 2
)
SELECT year, month, paid_revenue
FROM monthly
WHERE paid_revenue >= ALL (SELECT paid_revenue FROM monthly)
ORDER BY year, month;
