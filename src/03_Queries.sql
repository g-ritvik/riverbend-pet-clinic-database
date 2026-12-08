-- Part 3 Queries for Dr Marsh

-- Q1. Every scheduled appointment for today and the next 6 days: date and time, clinic, pet, species, main contact’s name and phone, and vet, in time order.
SELECT a.AppointID, CAST(a.AppointDate AS DATE) AS AppointmentDate,
	CAST(a.AppointDate AS TIME) AS AppointmentTime,
	c.ClinicName, p.Name AS PetName, p.Species, 
	cl.Name AS MainContact,
	cl.Phone, CONCAT(v.FirstName, ' ', v.LastName) AS VetName
FROM Appointment a
JOIN Clinic c
	ON a.ClinicID = c.ClinicID
JOIN Pets p
	ON a.PetID =  p.PetID
JOIN ClientPet cp
	ON p.PetID = cp.PetID
JOIN Clients cl
	ON cp.ClientID = cl.ClientID
JOIN Vets v
	ON a.VetID = v.VetID
WHERE CAST(AppointDate AS DATE) BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(day, 6, CAST(GETDATE() AS DATE))
	AND a.AppStatus = 'Scheduled'
	AND cp.IsPrimaryContact = 1
ORDER BY AppointDate, AppointmentTime;
GO

--Q2. Pets that have never had a completed appointment.
SELECT
    p.PetID,
    p.Name AS PetName,
    p.Species,
    c.Name AS PrimaryClientName
FROM Pets p
JOIN ClientPet cp
    ON cp.PetID = p.PetID
    AND cp.IsPrimaryContact = 1
JOIN Clients c
    ON c.ClientID = cp.ClientID
LEFT JOIN Appointment a
    ON a.PetID = p.PetID
GROUP BY p.PetID, p.Name, p.Species, c.Name
HAVING COUNT(CASE WHEN a.AppStatus = 'Completed' THEN 1 END) = 0;
GO

-- Q3. Revenue by service category for each month, based on what clients were actually charged.
SELECT sc.CategoryID, sc.CategoryName,
	YEAR(a.AppointDate) AS [Year],
    MONTH(a.AppointDate) AS [Month],
	SUM(sp.UnitPriceCharged * (1-sp.DiscountPercent)) AS Revenue
FROM ServiceCategory sc
JOIN ServiceTypes st
	ON sc.CategoryID = st.CategoryID
JOIN ServiceProvided sp
	ON st.ServiceID = sp.ServiceID
JOIN Appointment a
	ON sp.AppointID = a.AppointID
WHERE a.AppStatus = 'Completed'
GROUP BY sc.CategoryID,
	sc.CategoryName, 
	YEAR(a.AppointDate),
    MONTH(a.AppointDate)
ORDER BY [Year], [Month], sc.CategoryName;
GO 

--Q4. Vets who completed more than 10 appointments in the last 30 days (adjust the number to fit your data), with their count.
SELECT
    a.VetID,
    CONCAT(v.FirstName, ' ', v.LastName) AS VetName,
    COUNT(a.AppointID) AS CompletedAppointmentCount
FROM Appointment a
JOIN Vets v
    ON a.VetID = v.VetID
WHERE a.AppStatus = 'Completed'
    AND a.AppointDate >= DATEADD(DAY, -30, GETDATE())
    AND a.AppointDate <= GETDATE()
GROUP BY
    a.VetID,
    v.FirstName,
    v.LastName
HAVING COUNT(a.AppointID) > 10
ORDER BY CompletedAppointmentCount DESC;
GO

--Q5. Owners with more than one pet: name, number of pets, and the total amount they’ve been billed.
-- ASSUMPTION:
-- "Total amount billed" means the total of invoices specifically
-- billed to that client (BilledToClientID), not all invoices
-- associated with pets they co-own. For shared pets, each owner
-- is only credited with invoices addressed to them.
SELECT
    c.ClientID,
    c.Name AS ClientName,
    COUNT(DISTINCT cp.PetID) AS PetCount,
    COALESCE(SUM(i.InvoiceTotal), 0) AS AmountBilled
FROM ClientPet cp
JOIN Clients c
    ON cp.ClientID = c.ClientID
LEFT JOIN Appointment a
    ON a.PetID = cp.PetID
LEFT JOIN Invoice i
    ON i.AppointID = a.AppointID
    AND i.BilledToClientID = c.ClientID
GROUP BY c.ClientID, c.Name
HAVING COUNT(DISTINCT cp.PetID) > 1
ORDER BY PetCount DESC, AmountBilled DESC;
GO

--Q6. Dogs and cats with no vaccination in the last 12 months, with the date of their last vaccination (if any).
SELECT p.PetID,
	p.Name,
	p.Species,
	MAX(v.AppointDate) AS LatestVaccination
FROM Pets p
LEFT JOIN (
	SELECT a.PetID, a.AppointDate
	FROM Appointment a
	JOIN ServiceProvided sp ON sp.AppointID = a.AppointID
	JOIN ServiceTypes st ON st.ServiceID = sp.ServiceID
	WHERE a.AppStatus = 'Completed' AND st.IsVaccination = 1
) v ON v.PetID = p.PetID
WHERE p.Species IN ('Dog', 'Cat')
GROUP BY p.PetID, p.Name, p.Species
HAVING MAX(v.AppointDate) IS NULL
	OR MAX(v.AppointDate) <= DATEADD(MONTH, -12, GETDATE()) 
ORDER BY p.PetID;
GO

--Q7. Invoices that still have a balance due: invoice, date, who it was billed to, total, amount paid, and balance, largest balance first.
SELECT i.InvoiceID, a.AppointDate AS InvoiceDate, c.Name AS BilledTo, i.InvoiceTotal, ISNULL(SUM(p.PaymentAmount), 0) AS AmountPaid, i.InvoiceTotal - ISNULL(SUM(p.PaymentAmount), 0) AS Balance
FROM Invoice i
JOIN Appointment a
	ON a.AppointID = i.AppointID
JOIN Clients c
	ON c.ClientID = i.BilledToClientID
LEFT JOIN Payments p
	ON p.InvoiceID = i.InvoiceID
GROUP BY i.InvoiceID, a.AppointDate, c.Name, i.InvoiceTotal
HAVING i.InvoiceTotal - ISNULL(SUM(p.PaymentAmount), 0) > 0
ORDER BY Balance DESC;
GO

--Q8. For each species: the number of pets and the number of completed appointments.
SELECT p.Species, COUNT(DISTINCT p.PetID) AS NumberOfPets, COUNT(a.AppointID) AS CompletedAppointments
FROM Pets p
LEFT JOIN Appointment a
	ON a.PetID = p.PetID
    AND a.AppStatus = 'Completed'
GROUP BY p.Species
ORDER BY p.Species;
GO

--Q9. For each clinic: the number of past appointments, how many were cancelled or no-shows, and that as a percentage.
SELECT c.ClinicID,
       c.ClinicName,
       COUNT(a.AppointID) AS PastAppointments,
       SUM(CASE
           WHEN a.AppStatus IN ('Cancelled', 'No-show') THEN 1
           ELSE 0
       END) AS CancelledOrNoShows,
       CAST(
           100.0 * SUM(CASE
               WHEN a.AppStatus IN ('Cancelled', 'No-show') THEN 1
               ELSE 0
           END) / NULLIF(COUNT(a.AppointID), 0)
           AS DECIMAL(5,2)
       ) AS CancelledOrNoShowPercentage
FROM Clinic c
LEFT JOIN Appointment a
	ON a.ClinicID = c.ClinicID
    AND a.AppointDate < GETDATE()
GROUP BY c.ClinicID, c.ClinicName
ORDER BY c.ClinicID;
GO

--Q10. Pets with more than one owner, listing each owner and who is the main contact.
SELECT p.PetID,
       p.Name AS PetName,
       c.ClientID,
       c.Name AS OwnerName,
       CASE
           WHEN cp.IsPrimaryContact = 1 THEN 'Yes'
           ELSE 'No'
       END AS MainContact
FROM Pets p
JOIN ClientPet cp ON cp.PetID = p.PetID
JOIN Clients c ON c.ClientID = cp.ClientID
WHERE p.PetID IN (
    SELECT PetID
    FROM ClientPet
    GROUP BY PetID
    HAVING COUNT(ClientID) > 1
)
ORDER BY p.PetID, cp.IsPrimaryContact DESC;
GO

--Q11. (UPDATE) Dr. Marsh is raising the current price of every vaccination by 5%. Make the change, and explain in a comment why it doesn’t change any old invoices in your design.
UPDATE ServiceTypes
SET ListPrice = ListPrice * 1.05
WHERE IsVaccination = 1;
GO
-- Old invoices are unaffected because ServiceProvided stores UnitPriceCharged
-- at the time of service, preserving the original price.

--Q12. (DELETE) Delete cancelled appointments that are more than 2 years old and have nothing attached to them (no invoice, services or prescriptions).
DELETE a
FROM Appointment a
WHERE a.AppStatus = 'Cancelled'
    AND a.AppointDate < DATEADD(YEAR, -2, GETDATE())
    AND NOT EXISTS (
        SELECT 1
        FROM Invoice i
        WHERE i.AppointID = a.AppointID
    )
    AND NOT EXISTS (
        SELECT 1
        FROM ServiceProvided sp
        WHERE sp.AppointID = a.AppointID
    )
    AND NOT EXISTS (
        SELECT 1
        FROM Prescriptions pr
        WHERE pr.AppointID = a.AppointID
    );
GO
