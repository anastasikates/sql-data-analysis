SET search_path TO vet_clinic, public;

-- 01. Basic exploration and data quality (course-based practice).
-- 1. Pet profile and raw species labels.
SELECT name, species, weight_kg, weight_kg * 1000 AS weight_g
FROM pets
ORDER BY id;

SELECT DISTINCT species FROM pets ORDER BY species;

-- 2. Dogs above 20 kg.
SELECT id, name, breed, weight_kg
FROM pets
WHERE species = 'Собака' AND weight_kg > 20
ORDER BY weight_kg DESC, id;

-- 3. Owners in Moscow or Kazan; no contact data required.
SELECT id, city, registered
FROM owners
WHERE city IN ('Москва', 'Казань')
ORDER BY city, id;

-- 4. Visits without a recorded diagnosis.
SELECT id, pet_id, visit_date, reason
FROM visits
WHERE diagnosis IS NULL
ORDER BY visit_date, id;

-- 5. Species with at least two pets: average weight.
SELECT species, COUNT(*) AS pet_count,
       ROUND(AVG(weight_kg), 2) AS avg_weight_kg
FROM pets
GROUP BY species
HAVING COUNT(*) >= 2
ORDER BY pet_count DESC, species;

-- 6. Top three diagnosis categories by highest individual appointment charge.
SELECT diagnosis, MAX(cost) AS max_visit_cost
FROM visits
WHERE diagnosis IS NOT NULL
GROUP BY diagnosis
ORDER BY max_visit_cost DESC, diagnosis
LIMIT 3;

-- 7. Unpaid visit count, total paid charges and average visit charge.
SELECT COUNT(*) FILTER (WHERE NOT paid) AS unpaid_visits,
       COALESCE(SUM(cost) FILTER (WHERE paid), 0) AS paid_revenue,
       ROUND(AVG(cost), 2) AS avg_visit_cost
FROM visits;

-- 8. Historical exercise: names/phones containing 900 but not 111.
-- First-name list is a fixture-specific approximation, not a gender field.
-- Run only on an authorised dataset; do not export original phone records.
SELECT full_name, phone
FROM owners
WHERE split_part(full_name, ' ', 1) IN
      ('Мария','Ольга','Анна','Екатерина','Полина','Алина','Вера','Ксения','Юлия','Дарья')
  AND phone LIKE '%900%'
  AND phone NOT LIKE '%111%'
ORDER BY id;

SELECT COUNT(*) AS matching_owners
FROM owners
WHERE split_part(full_name, ' ', 1) IN
      ('Мария','Ольга','Анна','Екатерина','Полина','Алина','Вера','Ксения','Юлия','Дарья')
  AND phone LIKE '%900%'
  AND phone NOT LIKE '%111%';
