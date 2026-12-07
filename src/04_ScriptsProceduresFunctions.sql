-- 04 Scripts, Stored Procedures and Functions

--Script
--Monthly Report Script
DECLARE @ClinicName VARCHAR(50) = 'Riverbend Lodi',
	@Year INT = 2026,
	@Month INT = 10;

SET NOCOUNT ON;

IF NOT EXISTS (SELECT 1 FROM Clinic WHERE ClinicName = @ClinicName)
BEGIN
	PRINT 'The ' + @ClinicName + ' Clinic does not exist in this Database.';
	RETURN
END

DROP TABLE IF EXISTS #MonthReport;

DROP TABLE IF EXISTS #appoints;

SELECT AppointID, VetID, AppStatus
INTO #appoints
FROM Appointment
WHERE ClinicID = (SELECT ClinicID FROM Clinic WHERE ClinicName = @ClinicName)
	AND Year(AppointDate) = @Year
	AND Month(AppointDate) = @Month
	AND AppStatus = 'Completed'

IF EXISTS (SELECT 1 FROM #appoints WHERE AppStatus = 'Completed')
BEGIN
	SELECT v.VetID,
		CONCAT(v.FirstName, ' ', v.LastName) AS VetName,
		COUNT(a.AppointID) AS ApptCounts,
		SUM(i.InvoiceTotal) AS TotalRevenue
	INTO #MonthReport
	FROM #appoints a
	JOIN Vets v
		ON a.VetID = v.VetID
	JOIN Invoice i
		ON a.AppointID = i.AppointID
	GROUP BY v.VetID, CONCAT(v.FirstName, ' ', v.LastName);

	SELECT *
	FROM #MonthReport
	ORDER BY ApptCounts DESC, TotalRevenue DESC;

	DECLARE @AppCounts INT,
		@RevenueTotal MONEY;

	SET @AppCounts = (SELECT SUM(ApptCounts) FROM #MonthReport)
	SET @RevenueTotal = (SELECT SUM(TotalRevenue) FROM #MonthReport)

	PRINT @ClinicName + ' — ' 
		+ DATENAME(MONTH, DATEFROMPARTS(@Year, @Month, 1)) + ' '
		+ CAST(@Year AS VARCHAR(4)) + ': '
		+ CAST(@AppCounts AS VARCHAR(10)) + ' completed appointments, $'
		+ FORMAT(@RevenueTotal, 'N2') + ' total revenue.';
END

ELSE
BEGIN
	PRINT 'No Completed Appointments found.';
END

DROP TABLE IF EXISTS #MonthReport;

DROP TABLE IF EXISTS #appoints;
GO


--Stored Procedures
--Today Schedule
CREATE OR ALTER PROC spTodaysSchedule
AS

SET NOCOUNT ON;

SELECT a.AppointID, c.ClinicName,
	CONCAT(v.FirstName, ' ', v.LastName) AS VetName,
	CAST(AppointDate AS Time) AS AppointmentTime
FROM Appointment a
JOIN CLinic c
	ON a.ClinicID = c.ClinicID
JOIN Vets v
	ON a.VetID = v.VetID
WHERE CAST(AppointDate AS DATE) = CAST(GETDATE() AS DATE)
	AND a.AppStatus = 'Scheduled'
ORDER BY c.ClinicName, AppointmentTime;
GO

-- Book an Appointment
GO

-- Owner's Statement

-- *** Use the below function in this prcoedure ***
GO


-- Functions
-- Balance Invoice
CREATE OR ALTER FUNCTION fnInvoiceBalance
	(@InvoiceID INT)
RETURNS MONEY

AS

BEGIN
	DECLARE @Balance MONEY;

	SELECT @Balance = i.InvoiceTotal -  COALESCE(SUM(p.PaymentAmount), 0)
	FROM Invoice i
	LEFT JOIN Payments p
		ON i.InvoiceID = p.InvoiceID
	WHERE i.InvoiceID = @InvoiceID
	GROUP BY i.InvoiceID, i.InvoiceTotal;

	RETURN @Balance
END;
GO

-- Vet's Schedule
GO
