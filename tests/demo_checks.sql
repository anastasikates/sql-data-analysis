SET search_path TO vet_clinic, public;

-- Run only against the public synthetic fixture in a fresh database.
DO $checks$
DECLARE
    n integer;
    amount numeric;
BEGIN
    IF (SELECT COUNT(*) FROM owners) <> 6 OR
       (SELECT COUNT(*) FROM pets) <> 8 OR
       (SELECT COUNT(*) FROM vets) <> 5 OR
       (SELECT COUNT(*) FROM visits) <> 12 THEN
        RAISE EXCEPTION 'Unexpected demo row counts';
    END IF;
    SELECT COUNT(*), SUM(cost) INTO n, amount FROM visits WHERE NOT paid;
    IF n <> 3 OR amount <> 6800 THEN
        RAISE EXCEPTION 'Unpaid count/amount mismatch';
    END IF;
    SELECT SUM(cost) FILTER (WHERE paid) INTO amount FROM visits;
    IF amount <> 18400 THEN
        RAISE EXCEPTION 'Paid charge mismatch: %', amount;
    END IF;
    SELECT COUNT(*) INTO n FROM pets p LEFT JOIN visits v ON p.id=v.pet_id WHERE v.id IS NULL;
    IF n <> 1 THEN RAISE EXCEPTION 'Pet anti-join mismatch'; END IF;
    SELECT COUNT(*) INTO n FROM vets ve LEFT JOIN visits v ON ve.id=v.vet_id WHERE v.id IS NULL;
    IF n <> 2 THEN RAISE EXCEPTION 'Veterinarian anti-join mismatch'; END IF;
    SELECT COUNT(*) INTO n FROM visits v
    WHERE v.visit_date >= DATE '2024-12-01' AND v.visit_date < DATE '2025-01-01'
      AND EXTRACT(ISODOW FROM v.visit_date) IN (6,7);
    IF n <> 4 THEN RAISE EXCEPTION 'Weekend date filter mismatch'; END IF;
    SELECT COUNT(DISTINCT v.pet_id) INTO n FROM visits v
    WHERE v.visit_date - (
        SELECT p.visit_date FROM visits p
        WHERE p.pet_id=v.pet_id AND (p.visit_date,p.id)<(v.visit_date,v.id)
        ORDER BY p.visit_date DESC,p.id DESC LIMIT 1
    ) > INTERVAL '120 days';
    IF n <> 2 THEN RAISE EXCEPTION 'Long-gap count mismatch: %', n; END IF;
    RAISE NOTICE 'Synthetic fixture checks passed';
END
$checks$;
