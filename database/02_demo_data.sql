-- Independent synthetic fixture; all names, labels and events are fictional.
-- Phone tokens are deliberately non-dialable. Seed only into a fresh schema.
BEGIN;
SET search_path TO vet_clinic, public;
INSERT INTO owners (full_name,phone,city,registered) VALUES
('Анна Demo-A','DEMO-900-001','Москва','2023-01-01'),
('Иван Demo-B','DEMO-900-111','Москва','2023-03-12'),
('Мария Demo-C','DEMO-901-003','Казань','2024-01-15'),
('Ольга Demo-D','DEMO-900-004','Санкт-Петербург','2024-03-05'),
('Алексей Demo-E','DEMO-902-005','Москва','2024-06-01'),
('Вера Demo-F','DEMO-900-111-6','Казань','2024-07-01');

INSERT INTO vets (full_name,specialty,experience,hired_at) VALUES
('Clinician A','Терапевт',10,'2015-09-01'),
('Clinician B','Хирург',6,'2019-03-15'),
('Clinician C','Дерматолог',4,'2021-06-01'),
('Clinician D','Дерматолог',2,'2023-01-01'),
('Clinician E','Кардиолог',5,'2020-03-01');

INSERT INTO pets (owner_id,name,species,breed,birth_date,weight_kg) VALUES
(1,'Pet A','Кошка','Demo breed','2020-12-01',4.00),
(1,'Pet B','Собака','Немецкая овчарка','2019-01-15',30.00),
(2,'Pet C','Собака','Demo breed','2020-06-10',10.00),
(3,'Pet D','Попугай','Demo breed','2022-10-11',0.10),
(4,'Pet E','Кошка','Demo breed','2021-05-01',6.00),
(4,'Pet F','Кролик','Demo breed','2023-02-01',1.50),
(5,'Pet G','Кот','Demo breed','2020-03-01',5.00),
(5,'Pet H','Попугай','Demo breed','2022-12-10',0.90);

INSERT INTO visits (pet_id,vet_id,visit_date,reason,cost,diagnosis,paid) VALUES
(1,1,'2024-06-01 09:00','Checkup',1000,'Здоров',TRUE),
(2,2,'2024-08-03 11:00','Consultation',4000,'Растяжение',TRUE),
(3,1,'2024-09-15 10:00','Consultation',2000,'Бронхит',FALSE),
(4,1,'2024-11-01 10:00','Checkup',1500,'Стресс',TRUE),
(5,3,'2024-11-30 17:45','Skin review',2500,'Дерматит',TRUE),
(1,1,'2024-12-01 09:30','Follow-up',1200,'Здоров',TRUE),
(2,2,'2024-12-07 11:00','Follow-up',3500,'Растяжение',TRUE),
(3,3,'2024-12-08 16:40','Consultation',3000,'Аллергия',FALSE),
(5,1,'2024-12-15 18:00','Review',1800,NULL,FALSE),
(4,1,'2024-12-16 12:00','Checkup',1000,'Здоров',TRUE),
(6,1,'2024-12-31 23:59','Checkup',900,'Здоров',TRUE),
(7,2,'2025-01-04 10:00','Consultation',2800,'Бронхит',TRUE);
COMMIT;
