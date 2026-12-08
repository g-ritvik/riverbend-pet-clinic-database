/* =====================================================================
   02_SampleData.sql  -  Riverbend Pet Clinic sample data
   Run AFTER 01_CreateTables.sql, on the empty RiverBend database.

   Notes
   - Identity IDs are assigned in insert order (1, 2, 3, ...), so rows
     reference each other by those numbers. This only holds on an empty
     database, which 01_CreateTables.sql guarantees.
   - Appointment dates are RELATIVE to the day the script has been executed
     (negative offset = days ago), so "today / next 6 days / last 30
     days / last 12 months" queries always have data to find.
   - Prices: ServiceTypes.ListPrice holds the CURRENT price. Services
     delivered before January 1 of this year were charged an older price
     (see #OldPrice), so old invoices differ from today's list price.
   ===================================================================== */
USE [RiverBend];
GO
SET NOCOUNT ON;
GO

/* Reset: if the database already has data (from an earlier run), delete it
   all in foreign-key-safe order and restart every identity counter at 1,
   so the IDs used below always line up. */
DELETE FROM Payments;
DELETE FROM Invoice;
DELETE FROM Prescriptions;
DELETE FROM ServiceProvided;
DELETE FROM Appointment;
DELETE FROM ClientPet;
DELETE FROM VetClinic;
DELETE FROM VetsSpecialities;
DELETE FROM Pets;
DELETE FROM Clients;
DELETE FROM Medications;
DELETE FROM MedicineCategory;
DELETE FROM ServiceTypes;
DELETE FROM ServiceCategory;
DELETE FROM Speciality;
DELETE FROM Vets;
DELETE FROM Clinic;
GO

-- Reseed only identity columns that have been used (a never-used one already starts at 1)
DECLARE @sql nvarchar(max) = N'';
SELECT @sql += N'DBCC CHECKIDENT (''' + QUOTENAME(SCHEMA_NAME(t.schema_id)) + N'.' + QUOTENAME(t.name)
             + N''', RESEED, 0) WITH NO_INFOMSGS;'
FROM sys.identity_columns ic
JOIN sys.tables t ON t.object_id = ic.object_id
WHERE ic.last_value IS NOT NULL;
EXEC sp_executesql @sql;
GO

/* ---------- Clinics ---------- */
INSERT INTO Clinic (ClinicName, Phone, Email, Street, City, Zip) VALUES
('Riverbend Stockton', '(209) 555-0100', 'stockton@riverbendvet.example', '2410 Pacific Ave', 'Stockton', '95204'),
('Riverbend Lodi',     '(209) 555-0101', 'lodi@riverbendvet.example',     '118 W Pine St',    'Lodi',     '95240');
GO

/* ---------- Vets (8; Dr. Lindqvist has left = inactive) ---------- */
INSERT INTO Vets (FirstName, LastName, LicenseNumber, HireDate, Email, Phone, IsActive) VALUES
('Amelia',  'Hart',     'VET-CA-10421', '2014-03-10', 'amelia.hart@riverbendvet.example',     '(209) 555-0121', 1),
('Marcus',  'Chen',     'VET-CA-11873', '2016-08-22', 'marcus.chen@riverbendvet.example',     '(209) 555-0122', 1),
('Priya',   'Raman',    'VET-CA-12554', '2018-01-15', 'priya.raman@riverbendvet.example',     '(209) 555-0123', 1),
('Daniel',  'Okafor',   'VET-CA-13209', '2019-06-03', 'daniel.okafor@riverbendvet.example',   '(209) 555-0124', 1),
('Sofia',   'Alvarez',  'VET-CA-14096', '2020-09-14', 'sofia.alvarez@riverbendvet.example',   '(209) 555-0125', 1),
('Ethan',   'Brooks',   'VET-CA-14732', '2021-04-26', 'ethan.brooks@riverbendvet.example',    '(209) 555-0126', 1),
('Hannah',  'Weiss',    'VET-CA-15380', '2022-02-07', 'hannah.weiss@riverbendvet.example',    '(209) 555-0127', 1),
('Robert',  'Lindqvist','VET-CA-09876', '2012-05-18', 'robert.lindqvist@riverbendvet.example','(209) 555-0128', 0);
GO

/* ---------- Specialities (vets 5 and 6 have none; vet 3 has three) ---------- */
INSERT INTO Speciality (Speciality) VALUES
('Surgery'), ('Dentistry'), ('Exotic Animals'), ('Dermatology'), ('Cardiology'), ('Internal Medicine');
GO

INSERT INTO VetsSpecialities (VetID, SpecialityID) VALUES
(1, 1), (1, 5),
(2, 2),
(3, 3), (3, 4), (3, 6),
(4, 1),
(7, 3),
(8, 6);
GO

/* ---------- Clients (12 individuals + 2 shelters) ---------- */
INSERT INTO Clients (Name, Phone, Email, Street, City, Zip, ClientType) VALUES
('Olivia Martinez',            '(209) 555-0111', 'olivia.martinez@example.com', '1425 Oak Park Dr',   'Stockton', '95207', 'Individual'), -- 1
('Diego Martinez',             '(209) 555-0112', 'diego.martinez@example.com',  '1425 Oak Park Dr',   'Stockton', '95207', 'Individual'), -- 2
('James Patterson',            '(209) 555-0113', 'james.patterson@example.com', '310 Elm St',         'Lodi',     '95240', 'Individual'), -- 3
('Emily Nguyen',               '(209) 555-0114', 'emily.nguyen@example.com',    '877 Brookside Rd',   'Stockton', '95210', 'Individual'), -- 4
('Carlos Rivera',              '(209) 555-0115', 'carlos.rivera@example.com',   '59 Cherokee Ln',     'Lodi',     '95242', 'Individual'), -- 5
('Sarah Johnson',              '(209) 555-0116', 'sarah.johnson@example.com',   '2201 Hammer Ln',     'Stockton', '95210', 'Individual'), -- 6
('Michael Thompson',           '(209) 555-0117', 'michael.thompson@example.com','640 Turner Rd',      'Lodi',     '95240', 'Individual'), -- 7
('Ava Kim',                    '(209) 555-0118', 'ava.kim@example.com',         '35 Weber Ave Apt 2', 'Stockton', '95202', 'Individual'), -- 8
('Noah Bennett',               '(209) 555-0119', 'noah.bennett@example.com',    '35 Weber Ave Apt 2', 'Stockton', '95202', 'Individual'), -- 9
('Linda Washington',           '(209) 555-0130', 'linda.washington@example.com','902 Lockeford St',   'Lodi',     '95240', 'Individual'), -- 10
('Tyler Reed',                 '(209) 555-0131', 'tyler.reed@example.com',      '1180 March Ln',      'Stockton', '95207', 'Individual'), -- 11
('Grace Okamoto',              '(209) 555-0132', 'grace.okamoto@example.com',   '77 Sargent Rd',      'Lodi',     '95242', 'Individual'), -- 12
('San Joaquin Animal Rescue',  '(209) 555-0140', 'intake@sjrescue.example.org',  '4500 Industrial Dr', 'Stockton', '95206', 'Shelter'),    -- 13
('Delta Paws Shelter',         '(209) 555-0141', 'info@deltapaws.example.org',  '1600 Harney Ln',     'Lodi',     '95240', 'Shelter');    -- 14
GO

/* ---------- Pets (25) ---------- */
INSERT INTO Pets (Name, Species, Breed, Sex, BirthDate, EstimatedAgeAsOf, EstimatedAgeMonths, MicrochipNumber) VALUES
('Max',     'Dog',     'Golden Retriever',   'Male',   '2019-04-12', NULL,         NULL, '985112001000001'), -- 1
('Luna',    'Cat',     'Domestic Shorthair', 'Female', '2020-09-03', NULL,         NULL, '985112001000002'), -- 2
('Bella',   'Dog',     'Labrador Retriever', 'Female', '2018-07-21', NULL,         NULL, '985112001000003'), -- 3
('Charlie', 'Dog',     'Beagle',             'Male',   '2021-02-14', NULL,         NULL, NULL),              -- 4
('Milo',    'Cat',     'Siamese',            'Male',   '2017-11-30', NULL,         NULL, '985112001000004'), -- 5
('Daisy',   'Dog',     'French Bulldog',     'Female', '2022-05-09', NULL,         NULL, '985112001000005'), -- 6
('Oliver',  'Cat',     'Maine Coon',         'Male',   '2023-01-18', NULL,         NULL, NULL),              -- 7
('Rocky',   'Dog',     'German Shepherd',    'Male',   '2016-10-05', NULL,         NULL, '985112001000006'), -- 8
('Coco',    'Bird',    'Cockatiel',          'Female', '2021-06-25', NULL,         NULL, NULL),              -- 9
('Thumper', 'Rabbit',  'Holland Lop',        'Male',   '2023-03-10', NULL,         NULL, '985112001000007'), -- 10
('Sheldon', 'Reptile', 'Bearded Dragon',     'Male',   '2022-08-15', NULL,         NULL, NULL),              -- 11
('Nala',    'Cat',     'Bengal',             'Female', '2020-12-01', NULL,         NULL, '985112001000008'), -- 12
('Buddy',   'Dog',     'Mixed Breed',        'Male',   NULL,         '2025-12-01', 36,   '985112001000009'), -- 13 rescue
('Pepper',  'Cat',     'Domestic Longhair',  'Female', NULL,         '2025-12-15', 12,   NULL),              -- 14 rescue
('Duke',    'Dog',     'Pit Bull Mix',       'Male',   NULL,         '2025-11-20', 48,   '985112001000010'), -- 15 rescue
('Mittens', 'Cat',     'Domestic Shorthair', 'Female', NULL,         '2026-02-10', 8,    NULL),              -- 16 rescue
('Zeus',    'Dog',     'Boxer',              'Male',   '2020-03-22', NULL,         NULL, '985112001000011'), -- 17
('Ginger',  'Cat',     'Tabby',              'Female', '2015-06-14', NULL,         NULL, NULL),              -- 18
('Kiwi',    'Other',   'Guinea Pig',         'Female', '2024-04-02', NULL,         NULL, NULL),              -- 19
('Hazel',   'Dog',     'Dachshund',          'Female', '2024-09-09', NULL,         NULL, '985112001000012'), -- 20
('Biscuit', 'Dog',     'Corgi',              'Male',   '2022-10-03', NULL,         NULL, '985112001000013'), -- 21
('Pumpkin', 'Cat',     'Domestic Shorthair', 'Female', '2021-10-31', NULL,         NULL, NULL),              -- 22
('Teddy',   'Dog',     'Shih Tzu',           'Male',   '2019-08-19', NULL,         NULL, '985112001000014'), -- 23
('Shadow',  'Cat',     'Domestic Shorthair', 'Male',   NULL,         '2026-03-01', 24,   NULL),              -- 24 rescue
('Scout',   'Dog',     'Border Collie Mix',  'Female', NULL,         '2026-04-10', 10,   '985112001000015'); -- 25 rescue
GO

/* ---------- Pet owners (Max, Nala and Zeus have two owners each;
   Emily has 4 pets, Sarah 3, the San Joaquin shelter 4) ---------- */
INSERT INTO ClientPet (PetID, ClientID, IsPrimaryContact) VALUES
(1, 1, 1), (1, 2, 0),     -- Max: couple
(2, 3, 1),
(3, 4, 1),
(4, 4, 1),
(5, 5, 1),
(6, 6, 1),
(7, 6, 1),
(8, 7, 1),
(9, 10, 1),
(10, 12, 1),
(11, 11, 1),
(12, 8, 1), (12, 9, 0),   -- Nala: roommates
(13, 13, 1),
(14, 13, 1),
(15, 14, 1),
(16, 14, 1),
(17, 7, 1), (17, 10, 0),  -- Zeus: shared
(18, 3, 1),
(19, 12, 1),
(20, 5, 1),
(21, 4, 1), (22, 4, 1),   -- Emily: 4 pets in total (3, 4, 21, 22)
(23, 6, 1),               -- Sarah: 3 pets in total (6, 7, 23)
(24, 13, 1), (25, 13, 1); -- San Joaquin Animal Rescue: 4 pets in total (13, 14, 24, 25)
GO

/* ---------- Service categories and services (ListPrice = current price) ---------- */
INSERT INTO ServiceCategory (CategoryName) VALUES
('Exams'), ('Vaccinations'), ('Dental'), ('Imaging'), ('Laboratory'), ('Surgery');
GO

INSERT INTO ServiceTypes (CategoryID, Service, ListPrice, IsVaccination) VALUES
(1, 'Wellness Exam',          65.00,  0), -- 1
(1, 'Sick Visit Exam',        85.00,  0), -- 2
(2, 'Rabies Vaccine',         28.00,  1), -- 3
(2, 'DHPP Vaccine (Dog)',     38.00,  1), -- 4
(2, 'FVRCP Vaccine (Cat)',    36.00,  1), -- 5
(2, 'Bordetella Vaccine',     32.00,  1), -- 6
(3, 'Dental Cleaning',       285.00,  0), -- 7
(3, 'Tooth Extraction',      150.00,  0), -- 8
(4, 'X-Ray (per view)',      120.00,  0), -- 9
(5, 'Blood Panel',            95.00,  0), -- 10
(5, 'Urinalysis',             55.00,  0), -- 11
(6, 'Spay / Neuter',         340.00,  0), -- 12
(6, 'Mass Removal',          520.00,  0), -- 13
(5, 'Fecal Exam',             40.00,  0); -- 14
GO

/* ---------- Medicines ---------- */
INSERT INTO MedicineCategory (CategoryName) VALUES
('Antibiotics'), ('Pain and Anti-inflammatory'), ('Parasite Control'), ('Allergy and Dermatology'), ('Cardiac');
GO

INSERT INTO Medications (CategoryID, Name) VALUES
(1, 'Amoxicillin'),         -- 1
(1, 'Cephalexin'),          -- 2
(2, 'Carprofen'),           -- 3
(2, 'Meloxicam'),           -- 4
(2, 'Gabapentin'),          -- 5
(4, 'Oclacitinib'),         -- 6
(4, 'Diphenhydramine'),     -- 7
(3, 'Afoxolaner'),          -- 8
(3, 'Ivermectin/Pyrantel'), -- 9
(3, 'Selamectin'),          -- 10
(5, 'Pimobendan'),          -- 11
(5, 'Enalapril'),           -- 12
(1, 'Metronidazole');       -- 13
GO

/* =====================================================================
   Appointments, services, invoices, payments, prescriptions, work schedule
   (one batch because they share @Today and the temp tables)
   ===================================================================== */
DECLARE @Today date = CAST(GETDATE() AS date);

/* Prices charged before January 1 of the current year */
CREATE TABLE #OldPrice (ServiceID int PRIMARY KEY, OldPrice decimal(10,2) NOT NULL);
INSERT INTO #OldPrice (ServiceID, OldPrice) VALUES
(1, 60.00), (2, 80.00), (3, 26.00), (4, 35.00), (5, 33.00), (6, 30.00), (7, 265.00),
(8, 140.00), (9, 110.00), (10, 88.00), (11, 50.00), (12, 320.00), (13, 490.00), (14, 38.00);

/* Staging: ApptNo becomes AppointID (identity inserted in ApptNo order).
   Clinic is derived from vet + date so a vet is never at both clinics on
   one day (matches VetClinic's UNIQUE (VetID, WorkDate)). */
CREATE TABLE #Appt (
    ApptNo int PRIMARY KEY, PetID int, ClientID int, VetID int,
    DayOffset int, StartTime char(5), Reason varchar(500), Status varchar(25)
);

INSERT INTO #Appt (ApptNo, PetID, ClientID, VetID, DayOffset, StartTime, Reason, Status) VALUES
-- Cancelled more than 2 years ago (#1, #2, #4 have nothing attached; #3 has a service and invoice)
(1,   4,  4, 8, -800, '10:00', 'Annual wellness exam', 'Cancelled'),
(2,   3,  4, 8, -795, '14:30', 'Limping on rear leg', 'Cancelled'),
(3,   8,  7, 8, -790, '09:00', 'Skin irritation', 'Cancelled'),
(4,   2,  3, 8, -740, '11:00', 'Vomiting', 'Cancelled'),
-- Older history (before this year's price change at about -333 days)
(5,   8,  7, 8, -410, '09:30', 'Annual exam and vaccines', 'Completed'),
(6,   5,  5, 8, -395, '11:00', 'Annual exam and vaccines', 'Completed'),
(7,   1,  1, 1, -380, '10:30', 'Annual exam and vaccines', 'Completed'),
(8,   3,  4, 8, -372, '13:00', 'Ear infection', 'Completed'),
(9,   2,  3, 2, -360, '14:00', 'Annual exam and vaccines', 'Completed'),
(10, 17,  7, 3, -350, '09:00', 'Limping, suspected sprain', 'Completed'),
(11, 12,  8, 2, -345, '15:30', 'Dental cleaning', 'Completed'),
(12, 10, 12, 3, -338, '10:00', 'Wellness check', 'Completed'),
(13,  6,  6, 1, -330, '09:30', 'Annual exam and vaccines', 'Completed'),
(14,  9, 10, 3, -325, '11:30', 'Annual exam', 'Completed'),
(15, 13, 13, 8, -320, '13:30', 'Shelter intake exam and vaccines', 'Completed'),
(16, 14, 13, 8, -320, '14:00', 'Shelter intake exam and vaccines', 'Completed'),
(17,  1,  2, 1, -290, '10:00', 'Itchy skin', 'Completed'),
(18,  7,  6, 1, -285, '11:00', 'Annual exam and vaccines', 'Completed'),
(19, 15, 14, 8, -280, '09:30', 'Shelter intake exam and vaccines', 'Completed'),
(20, 16, 14, 8, -280, '10:00', 'Shelter intake exam', 'Cancelled'),
(21, 11, 11, 7, -270, '14:00', 'Annual reptile exam', 'Completed'),
(22,  4,  4, 8, -265, '09:00', 'Annual exam and vaccines', 'Completed'),
(23,  3,  4, 8, -265, '09:30', 'Annual exam and vaccines', 'Completed'),
(24, 18,  3, 4, -255, '16:00', 'Senior wellness bloodwork', 'Completed'),
(25, 12,  9, 2, -250, '11:30', 'Annual exam and vaccines', 'Completed'),
(26, 19, 12, 7, -240, '13:00', 'Wellness exam', 'Completed'),
(27, 17, 10, 3, -230, '10:30', 'Annual exam and vaccines', 'Completed'),
(28,  8,  7, 8, -225, '15:00', 'Lameness', 'Completed'),
(29,  2,  3, 2, -220, '09:30', 'Vomiting', 'Cancelled'),
(30, 10, 12, 3, -210, '11:00', 'Not eating', 'No-show'),
(31,  1,  1, 1, -200, '14:30', 'Annual exam and vaccines', 'Completed'),
(32,  5,  5, 2, -190, '10:00', 'Dental cleaning', 'Completed'),
(33,  6,  6, 5, -180, '09:00', 'Skin allergy flare-up', 'Completed'),
(34, 13, 13, 5, -175, '10:30', 'Neuter surgery', 'Completed'),
(35, 15, 14, 4, -170, '11:00', 'Neuter surgery', 'Completed'),
(36, 20,  5, 7, -165, '13:30', 'New patient exam', 'No-show'),
(37, 14, 13, 5, -160, '15:00', 'Spay surgery', 'Completed'),
(38,  9, 10, 7, -150, '09:30', 'Feather plucking', 'Completed'),
(39,  3,  4, 6, -140, '10:00', 'Annual exam and vaccines', 'Completed'),
(40,  7,  6, 6, -135, '14:00', 'Vomiting', 'Completed'),
(41, 12,  8, 4, -128, '11:00', 'Vaccine booster', 'Completed'),
(42,  1,  2, 1, -120, '09:30', 'Follow-up on skin condition', 'Completed'),
(43, 10, 12, 3, -118, '15:30', 'Wellness exam', 'Cancelled'),
(44, 11, 11, 7, -110, '10:00', 'Not eating', 'Completed'),
(45, 17,  7, 3, -105, '13:00', 'Limping', 'Completed'),
(46, 16, 14, 5, -100, '09:30', 'Shelter intake exam', 'Cancelled'),
(47,  2,  3, 2,  -95, '16:00', 'Dental cleaning', 'Completed'),
(48,  5,  5, 2,  -90, '10:30', 'Hip pain', 'Completed'),
(49,  4,  4, 6,  -88, '14:30', 'Not eating', 'No-show'),
(50, 18,  3, 4,  -85, '11:30', 'Blood pressure check', 'Completed'),
(51,  8,  7, 1,  -80, '15:00', 'Cough, suspected heart condition', 'Completed'),
(52, 13, 13, 5,  -70, '10:00', 'Annual exam', 'Completed'),
(53, 15, 14, 6,  -65, '13:00', 'Skin lesions', 'Completed'),
(54,  6,  6, 5,  -60, '09:30', 'Ear infection', 'Completed'),
(55,  9, 10, 7,  -55, '11:00', 'Annual exam', 'Completed'),
(56, 12,  9, 4,  -50, '16:00', 'Vomiting', 'Completed'),
(57, 20,  5, 3,  -45, '10:00', 'New patient exam', 'Cancelled'),
(58, 19, 12, 7,  -42, '14:00', 'Overgrown teeth', 'Completed'),
(59,  1,  1, 1,  -40, '10:00', 'Torn nail', 'Completed'),
(60,  3,  4, 2,  -38, '09:00', 'Dental cleaning', 'Completed'),
(61, 10, 12, 3,  -35, '13:30', 'Wellness exam', 'Completed'),
(62, 14, 13, 5,  -33, '11:00', 'Suture check', 'Completed'),
-- Last 30 days (Dr. Hart has 11 completed, Dr. Chen 6, the others fewer)
(63,  2,  3, 1,  -29, '09:00', 'Annual exam and vaccines', 'Completed'),
(64,  6,  6, 2,  -29, '10:30', 'Limping', 'Completed'),
(65,  4,  4, 1,  -27, '09:30', 'Not eating', 'Completed'),
(66,  5,  5, 3,  -27, '11:00', 'Weight loss check', 'Completed'),
(67, 15, 14, 1,  -24, '10:00', 'Annual exam and vaccines', 'Completed'),
(68,  7,  6, 2,  -24, '14:00', 'Annual exam and vaccines', 'Completed'),
(69, 12,  8, 1,  -22, '15:00', 'Eye discharge', 'Completed'),
(70,  3,  4, 4,  -22, '09:00', 'Limping', 'Completed'),
(71, 13, 13, 1,  -20, '09:30', 'Annual vaccines', 'Completed'),
(72,  1,  2, 1,  -17, '11:30', 'Bordetella booster', 'Completed'),
(73, 17,  7, 1,  -15, '10:00', 'Annual exam and vaccines', 'Completed'),
(74,  8,  7, 1,  -12, '14:00', 'Heart recheck', 'Completed'),
(75, 18,  3, 1,   -9, '09:00', 'Senior wellness bloodwork', 'Completed'),
(76,  6,  6, 1,   -6, '15:30', 'Ear recheck', 'Completed'),
(77,  2,  3, 1,   -3, '10:30', 'Vomiting', 'Completed'),
(78,  9, 10, 2,  -21, '13:00', 'Beak trim and exam', 'Completed'),
(79, 11, 11, 2,  -18, '11:00', 'Annual reptile exam', 'Completed'),
(80, 14, 13, 2,  -16, '09:00', 'Annual exam and vaccines', 'Completed'),
(81, 19, 12, 2,  -13, '14:30', 'Wellness exam', 'Completed'),
(82, 10, 12, 3,  -26, '14:00', 'Ear mites', 'Completed'),
(83,  3,  4, 3,  -10, '13:00', 'Follow-up on limping', 'Completed'),
(84,  4,  4, 3,   -8, '11:00', 'Annual exam and vaccines', 'Completed'),
(85, 15, 14, 4,  -14, '10:30', 'Dental cleaning', 'Completed'),
(86, 12,  8, 4,   -7, '13:00', 'Limping', 'Completed'),
(87, 13, 13, 5,  -23, '10:00', 'Limping', 'Completed'),
(88,  1,  1, 5,  -11, '15:00', 'Lump on side', 'Completed'),
(89,  1,  1, 5,   -5, '09:00', 'Mass removal surgery', 'Completed'),
(90,  7,  6, 6,  -19, '15:00', 'Itchy skin', 'Completed'),
(91, 18,  3, 6,   -4, '13:30', 'Weight check', 'Completed'),
(92,  9, 10, 7,  -28, '10:30', 'Feather plucking follow-up', 'Completed'),
(93, 10, 12, 7,   -2, '14:00', 'Dental check', 'Completed'),
(94, 16, 14, 7,  -21, '09:00', 'Shelter intake exam', 'Cancelled'),
(95,  5,  5, 4,  -10, '15:30', 'Dental check', 'No-show'),
(96,  2,  3, 3,   -1, '09:30', 'Recheck', 'Cancelled'),
-- Today and upcoming (Scheduled)
(97,   1,  1, 5,   0, '13:30', 'Suture removal', 'Scheduled'),
(98,  17,  7, 3,   0, '15:00', 'Limping recheck', 'Scheduled'),
(99,  20,  5, 6,   0, '16:30', 'New patient exam', 'Scheduled'),
(100,  3,  4, 1,   1, '09:00', 'Rabies booster', 'Scheduled'),
(101,  8,  7, 1,   1, '10:30', 'Annual vaccines', 'Scheduled'),
(102,  7,  6, 2,   2, '09:30', 'Recheck', 'Scheduled'),
(103, 16, 14, 5,   2, '11:00', 'Shelter intake exam', 'Scheduled'),
(104, 12,  9, 4,   3, '14:00', 'Dental recheck', 'Scheduled'),
(105,  9, 10, 7,   3, '10:00', 'Annual wellness exam', 'Scheduled'),
(106,  5,  5, 2,   4, '13:30', 'Annual exam and vaccines', 'Scheduled'),
(107, 13, 13, 6,   5, '09:00', 'Vaccine booster', 'Scheduled'),
(108,  6,  6, 3,   5, '15:30', 'Annual exam', 'Scheduled'),
(109, 11, 11, 7,   6, '11:30', 'Annual reptile exam', 'Scheduled'),
(110,  2,  3, 1,   6, '14:00', 'Vaccine booster', 'Scheduled'),
(111, 10, 12, 3,   9, '10:00', 'Wellness exam', 'Scheduled'),
(112, 14, 13, 5,  10, '13:00', 'Annual exam', 'Scheduled'),
(113, 18,  3, 4,  12, '09:30', 'Senior wellness bloodwork', 'Scheduled'),
(114, 15, 14, 6,  14, '11:00', 'Heartworm check', 'Scheduled'),
(115, 19, 12, 7,  16, '15:00', 'Wellness exam', 'Scheduled'),
(116,  4,  4, 2,  18, '10:30', 'Annual exam', 'Scheduled'),
(117, 20,  5, 1,  21, '09:00', 'Rescheduled new patient exam', 'Scheduled'),
(118,  1,  2, 1,  23, '13:00', 'Recheck', 'Scheduled'),
(119, 17, 10, 3,  25, '16:00', 'Annual exam', 'Scheduled'),
(120, 17,  7, 2,   7, '10:00', 'Limping recheck', 'Cancelled'),
-- Added for owners with 3-4 pets (Emily, Sarah, San Joaquin Animal Rescue)
(121, 21,  4, 6, -75, '11:00', 'Annual exam and vaccines', 'Completed'),
(122, 22,  4, 6, -75, '11:30', 'Annual exam and vaccines', 'Completed'),
(123, 23,  6, 2, -48, '09:30', 'Dental cleaning', 'Completed'),
(124, 24, 13, 5, -38, '14:00', 'Shelter intake exam and vaccines', 'Completed'),
(125, 25, 13, 5, -38, '14:30', 'Shelter intake exam and vaccines', 'Completed'),
(126, 21,  4, 3, -18, '14:30', 'Ear infection', 'Completed'),
(127, 22,  4, 7,  -9, '11:00', 'Vomiting', 'Completed'),
(128, 23,  6, 4,  -3, '15:00', 'Annual exam and vaccines', 'Completed'),
(129, 25, 13, 6, -12, '10:00', 'Follow-up exam', 'Completed'),
(130, 21,  4, 2,   3, '09:00', 'Rabies booster', 'Scheduled'),
(131, 23,  6, 5,   4, '10:00', 'Recheck', 'Scheduled'),
(132, 25, 13, 1,   8, '11:00', 'Spay surgery', 'Scheduled'),
(133, 22,  4, 4,   5, '13:00', 'Annual exam', 'Scheduled'),
(134, 24, 13, 3,   7, '10:30', 'Neuter surgery', 'Scheduled');

INSERT INTO Appointment (VetID, PetID, ClinicID, BroughtByClientID, AppointDate, Reason, AppStatus)
SELECT a.VetID, a.PetID,
       1 + ((a.VetID + DATEDIFF(DAY, '2000-01-01', x.ApptDT)) % 2),
       a.ClientID, x.ApptDT, a.Reason, a.Status
FROM #Appt a
CROSS APPLY (SELECT CAST(CAST(DATEADD(DAY, a.DayOffset, @Today) AS varchar(10)) + ' ' + a.StartTime
                         AS datetime2(0)) AS ApptDT) x
ORDER BY a.ApptNo;

/* ---------- Vet work schedule: every date a vet has an appointment, plus the next 14 days for active vets ---------- */
INSERT INTO VetClinic (VetID, ClinicID, WorkDate)
SELECT VetID, ClinicID, CAST(AppointDate AS date) FROM Appointment
UNION
SELECT v.VetID, 1 + ((v.VetID + DATEDIFF(DAY, '2000-01-01', d.WorkDay)) % 2), d.WorkDay
FROM Vets v
CROSS JOIN (SELECT DATEADD(DAY, n, @Today) AS WorkDay
            FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13)) t(n)) d
WHERE v.IsActive = 1;

/* ---------- Services performed (the same service can appear twice in a visit) ---------- */
CREATE TABLE #Svc (SvcRowID int IDENTITY(1,1) PRIMARY KEY, ApptNo int NOT NULL, ServiceID int NOT NULL);
INSERT INTO #Svc (ApptNo, ServiceID) VALUES
(3,2),
(5,1),(5,3),(5,4),
(6,1),(6,3),(6,5),
(7,1),(7,3),(7,4),
(8,2),
(9,1),(9,3),(9,5),
(10,2),(10,9),
(11,7),(11,8),
(12,1),(12,14),
(13,1),(13,3),(13,4),(13,6),
(14,1),
(15,1),(15,3),(15,4),
(16,1),(16,3),(16,5),
(17,2),(17,11),
(18,1),(18,3),(18,5),
(19,1),(19,3),(19,4),
(21,1),(21,14),
(22,1),(22,3),(22,4),(22,6),
(23,1),(23,3),(23,4),
(24,1),(24,10),(24,11),
(25,1),(25,3),(25,5),
(26,1),
(27,1),(27,3),(27,4),(27,6),
(28,2),(28,9),
(31,1),(31,3),(31,4),
(32,7),(32,8),(32,8),
(33,2),
(34,12),(34,10),
(35,12),(35,10),
(37,12),(37,10),
(38,2),(38,14),
(39,1),(39,3),(39,4),(39,6),
(40,2),(40,10),(40,11),
(41,3),(41,5),
(42,1),
(44,2),(44,9),(44,14),
(45,2),(45,9),(45,9),
(47,7),
(48,2),(48,9),
(50,1),(50,10),
(51,2),(51,9),(51,9),(51,10),
(52,1),
(53,2),(53,13),(53,10),
(54,2),
(55,1),
(56,2),(56,11),(56,10),
(58,1),(58,8),
(59,2),
(60,7),(60,8),(60,8),
(61,1),(61,14),
(62,1),
(63,1),(63,3),(63,5),
(64,2),(64,9),
(65,2),(65,11),
(66,1),(66,10),
(67,1),(67,3),(67,4),
(68,1),(68,3),(68,5),
(69,2),
(70,2),(70,9),
(71,3),(71,4),(71,6),
(72,6),
(73,1),(73,3),(73,4),
(74,1),(74,9),(74,9),
(75,1),(75,10),(75,11),
(76,1),
(77,2),(77,10),(77,11),
(78,1),
(79,1),(79,14),
(80,1),(80,3),(80,5),
(81,1),
(82,2),(82,14),
(83,1),
(84,1),(84,3),(84,4),(84,6),
(85,7),(85,8),
(86,2),(86,9),
(87,2),(87,9),
(88,2),(88,10),
(89,13),(89,10),
(90,2),
(91,1),
(92,1),
(93,1),(93,8),
(121,1),(121,3),(121,4),(121,6),
(122,1),(122,3),(122,5),
(123,7),(123,8),
(124,1),(124,3),(124,5),
(125,1),(125,3),(125,4),
(126,2),
(127,2),(127,10),
(128,1),(128,3),(128,4),
(129,1);

/* Price charged = price in force at the time (old price before Jan 1 of this year).
   Shelter clients get a 10% discount (assumption). */
INSERT INTO ServiceProvided (ServiceID, AppointID, UnitPriceCharged, DiscountPercent)
SELECT s.ServiceID, a.AppointID,
       CASE WHEN CAST(a.AppointDate AS date) < DATEFROMPARTS(YEAR(@Today), 1, 1)
            THEN op.OldPrice ELSE st.ListPrice END,
       CASE WHEN c.ClientType = 'Shelter' THEN 0.10 ELSE 0.00 END
FROM #Svc s
JOIN Appointment a ON a.AppointID = s.ApptNo
JOIN ServiceTypes st ON st.ServiceID = s.ServiceID
JOIN #OldPrice op ON op.ServiceID = s.ServiceID
JOIN Clients c ON c.ClientID = a.BroughtByClientID
ORDER BY s.SvcRowID;

/* ---------- Invoices: one per appointment that has services ---------- */
INSERT INTO Invoice (AppointID, BilledToClientID, InvoiceTotal)
SELECT a.AppointID, a.BroughtByClientID,
       CAST(ROUND(SUM(sp.UnitPriceCharged * (1 - sp.DiscountPercent)), 2) AS decimal(10,2))
FROM Appointment a
JOIN ServiceProvided sp ON sp.AppointID = a.AppointID
GROUP BY a.AppointID, a.BroughtByClientID
ORDER BY a.AppointID;

/* Sometimes the co-owner who pays is not the one who brought the pet */
UPDATE Invoice SET BilledToClientID = 1  WHERE AppointID IN (17, 72); -- Olivia pays for Max
UPDATE Invoice SET BilledToClientID = 8  WHERE AppointID IN (25, 56); -- Ava pays for Nala
UPDATE Invoice SET BilledToClientID = 7  WHERE AppointID = 27;        -- Michael pays for Zeus

/* ---------- Payments: full, split over months, partial, or unpaid ---------- */
SELECT i.InvoiceID,
       i.InvoiceTotal AS Total,
       CAST(a.AppointDate AS date) AS ApptDay,
       CASE
         WHEN DATEDIFF(DAY, CAST(a.AppointDate AS date), @Today) <= 7
              THEN CASE WHEN i.InvoiceID % 3 = 0 THEN 'Full' ELSE 'Unpaid' END
         WHEN DATEDIFF(DAY, CAST(a.AppointDate AS date), @Today) <= 45
              THEN CASE i.InvoiceID % 4 WHEN 0 THEN 'Unpaid' WHEN 1 THEN 'Partial' ELSE 'Full' END
         WHEN DATEDIFF(DAY, CAST(a.AppointDate AS date), @Today) <= 120
              THEN CASE i.InvoiceID % 7 WHEN 0 THEN 'Partial' WHEN 1 THEN 'Split2' ELSE 'Full' END
         ELSE CASE WHEN i.InvoiceID % 11 = 0 THEN 'Partial'
                   WHEN i.InvoiceID % 5  = 0 THEN 'Split3'
                   WHEN i.InvoiceID % 4  = 1 THEN 'Split2'
                   ELSE 'Full' END
       END AS PayPlan
INTO #InvPlan
FROM Invoice i
JOIN Appointment a ON a.AppointID = i.AppointID;

-- First payment (at the visit): full amount, half, 40%, or 50% for partial
INSERT INTO Payments (InvoiceID, PaymentAmount, PaymentDate, PaymentMethod)
SELECT InvoiceID,
       CASE PayPlan WHEN 'Full'   THEN Total
                    WHEN 'Split3' THEN ROUND(Total * 0.40, 2)
                    ELSE ROUND(Total * 0.50, 2) END,
       ApptDay,
       CHOOSE(InvoiceID % 3 + 1, 'Card', 'Cash', 'Pet Insurance')
FROM #InvPlan
WHERE PayPlan <> 'Unpaid';

-- Second payment, 30 days later
INSERT INTO Payments (InvoiceID, PaymentAmount, PaymentDate, PaymentMethod)
SELECT InvoiceID,
       CASE PayPlan WHEN 'Split2' THEN Total - ROUND(Total * 0.50, 2)
                    ELSE ROUND(Total * 0.30, 2) END,
       DATEADD(DAY, 30, ApptDay),
       'Card'
FROM #InvPlan
WHERE PayPlan IN ('Split2', 'Split3');

-- Third payment, 75 days after the visit (settles the invoice)
INSERT INTO Payments (InvoiceID, PaymentAmount, PaymentDate, PaymentMethod)
SELECT InvoiceID,
       Total - ROUND(Total * 0.40, 2) - ROUND(Total * 0.30, 2),
       DATEADD(DAY, 75, ApptDay),
       'Cash'
FROM #InvPlan
WHERE PayPlan = 'Split3';

/* ---------- Prescriptions (no separate charge) ---------- */
INSERT INTO Prescriptions (AppointID, MedID, Instructions, Quantity, Refills) VALUES
(8,  1,  'Give 1 tablet by mouth twice daily for 10 days', 20, 0),
(10, 3,  'Give 1 tablet by mouth once daily with food for 14 days', 14, 1),
(17, 6,  'Give 1 tablet by mouth twice daily for 14 days, then once daily', 28, 1),
(28, 4,  'Give 0.5 mL by mouth once daily with food', 30, 2),
(31, 8,  'Give 1 chewable monthly for flea and tick prevention', 3, 2),
(33, 6,  'Give 1 tablet by mouth once daily for 30 days', 30, 1),
(35, 3,  'Give 1 tablet by mouth once daily for 7 days after surgery', 7, 0),
(37, 5,  'Give 1 capsule by mouth every 12 hours for 5 days after surgery', 10, 0),
(45, 3,  'Give 1 tablet by mouth once daily with food for 14 days', 14, 0),
(50, 12, 'Give 1 tablet by mouth once daily', 30, 3),
(51, 11, 'Give 1 capsule by mouth every 12 hours', 60, 3),
(53, 2,  'Give 1 capsule by mouth twice daily for 14 days', 28, 0),
(54, 1,  'Give 1 tablet by mouth twice daily for 10 days', 20, 0),
(56, 13, 'Give 1 tablet by mouth twice daily for 5 days', 10, 0),
(74, 11, 'Give 1 capsule by mouth every 12 hours', 60, 2),
(82, 10, 'Apply 1 tube to the skin at the base of the neck; repeat in 30 days', 2, 1),
(89, 3,  'Give 1 tablet by mouth once daily with food for 10 days', 10, 0),
(89, 5,  'Give 1 capsule by mouth every 12 hours for 7 days', 14, 0),
(90, 2,  'Give 1 capsule by mouth twice daily for 7 days', 14, 0),
(126, 2, 'Give 1 capsule by mouth twice daily for 7 days', 14, 0),
(127, 13, 'Give 1 tablet by mouth twice daily for 5 days', 10, 0);

DROP TABLE #InvPlan;
DROP TABLE #Svc;
DROP TABLE #Appt;
DROP TABLE #OldPrice;
GO