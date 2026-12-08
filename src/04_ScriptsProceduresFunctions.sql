-- 04 Scripts, Stored Procedures and Functions

/*===============================================*/
-- Monthly Report Script
DECLARE @ClinicName VARCHAR(255) = 'Riverbend Stockton',
        @Year  INT = YEAR(DATEADD(MONTH, -1, GETDATE())),
        @Month INT = MONTH(DATEADD(MONTH, -1, GETDATE()));

SET NOCOUNT ON;

IF NOT EXISTS (SELECT 1 FROM Clinic WHERE ClinicName = @ClinicName)
BEGIN
    PRINT 'The ' + @ClinicName + ' clinic does not exist in this database.';
    RETURN;
END

DROP TABLE IF EXISTS #MonthReport;
DROP TABLE IF EXISTS #appoints;

SELECT AppointID, VetID
INTO #appoints
FROM Appointment
WHERE ClinicID = (SELECT ClinicID FROM Clinic WHERE ClinicName = @ClinicName)
  AND AppointDate >= DATEFROMPARTS(@Year, @Month, 1)
  AND AppointDate <  DATEADD(MONTH, 1, DATEFROMPARTS(@Year, @Month, 1))
  AND AppStatus = 'Completed';

IF EXISTS (SELECT 1 FROM #appoints)
BEGIN
    SELECT v.VetID,
           CONCAT(v.FirstName, ' ', v.LastName) AS VetName,
           COUNT(a.AppointID) AS ApptCounts,
           ISNULL(SUM(i.InvoiceTotal), 0) AS TotalRevenue
    INTO #MonthReport
    FROM #appoints a
    JOIN Vets v ON a.VetID = v.VetID
    LEFT JOIN Invoice i ON a.AppointID = i.AppointID
    GROUP BY v.VetID, CONCAT(v.FirstName, ' ', v.LastName);

    SELECT * FROM #MonthReport
    ORDER BY ApptCounts DESC, TotalRevenue DESC;

    DECLARE @AppCounts INT = (SELECT SUM(ApptCounts) FROM #MonthReport),
            @RevenueTotal DECIMAL(10,2) = (SELECT SUM(TotalRevenue) FROM #MonthReport);

    PRINT @ClinicName + ' - '
        + DATENAME(MONTH, DATEFROMPARTS(@Year, @Month, 1)) + ' '
        + CAST(@Year AS VARCHAR(4)) + ': '
        + CAST(@AppCounts AS VARCHAR(10)) + ' completed appointments, $'
        + FORMAT(@RevenueTotal, 'N2') + ' total revenue.';
END
ELSE
BEGIN
    PRINT 'No completed appointments found.';
END

DROP TABLE IF EXISTS #MonthReport;
DROP TABLE IF EXISTS #appoints;
GO

/*===============================================*/
-- Stored Procedures
-- 1. Today's Schedule
CREATE OR ALTER PROC spTodaysSchedule
AS
SET NOCOUNT ON;

SELECT a.AppointID, c.ClinicName,
       CONCAT(v.FirstName, ' ', v.LastName) AS VetName,
       CAST(a.AppointDate AS TIME) AS AppointmentTime,
       a.AppStatus
FROM Appointment a
JOIN Clinic c ON a.ClinicID = c.ClinicID
JOIN Vets v ON a.VetID = v.VetID
WHERE CAST(a.AppointDate AS DATE) = CAST(GETDATE() AS DATE)
  AND a.AppStatus = 'Scheduled'
ORDER BY c.ClinicName, AppointmentTime;
GO

-- Execution
EXEC spTodaysSchedule;
GO

/*===============================================*/
-- 2. Book an Appointment
CREATE OR ALTER PROCEDURE spBookAppointment
    @PetID INT,
    @VetID INT,
    @ClinicName VARCHAR(255),
    @AppointDate DATETIME2(0),
    @Reason VARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ClinicID INT, @ClientID INT, @IsActive BIT, @NewID INT;

    IF NOT EXISTS (SELECT 1 FROM Pets WHERE PetID = @PetID)
        THROW 50001, 'Pet does not exist.', 1;

    SELECT @IsActive = IsActive FROM Vets WHERE VetID = @VetID;
    IF @IsActive IS NULL
        THROW 50002, 'Vet does not exist.', 1;

    SELECT @ClinicID = ClinicID FROM Clinic WHERE ClinicName = @ClinicName;
    IF @ClinicID IS NULL
        THROW 50003, 'Clinic does not exist.', 1;

    IF @IsActive = 0
        THROW 50004, 'Vet is not active.', 1;

    IF @AppointDate IS NULL OR @AppointDate <= SYSDATETIME()
        THROW 50005, 'Appointment must be in the future.', 1;

    IF DATEPART(MINUTE, @AppointDate) NOT IN (0, 30)
       OR DATEPART(SECOND, @AppointDate) <> 0
        THROW 50006, 'Appointment time must be on the hour or half-hour.', 1;

    -- Extra check (not in spec): remove if not required
    IF NOT EXISTS (
        SELECT 1 FROM VetClinic
        WHERE VetID = @VetID AND ClinicID = @ClinicID
          AND WorkDate = CAST(@AppointDate AS DATE)
    )
        THROW 50007, 'Vet is not assigned to this clinic on this date.', 1;

    IF EXISTS (
        SELECT 1 FROM Appointment
        WHERE VetID = @VetID AND AppointDate = @AppointDate
          AND AppStatus = 'Scheduled'
    )
        THROW 50008, 'Vet is already booked at this time.', 1;

    IF EXISTS (
        SELECT 1 FROM Appointment
        WHERE PetID = @PetID AND AppointDate = @AppointDate
          AND AppStatus = 'Scheduled'
    )
        THROW 50009, 'Pet is already booked at this time.', 1;

    SELECT @ClientID = ClientID
    FROM ClientPet
    WHERE PetID = @PetID AND IsPrimaryContact = 1;

    IF @ClientID IS NULL
        THROW 50010, 'Pet has no primary contact.', 1;

    INSERT INTO Appointment
        (PetID, VetID, ClinicID, BroughtByClientID, AppointDate, Reason, AppStatus)
    VALUES
        (@PetID, @VetID, @ClinicID, @ClientID, @AppointDate,
         ISNULL(NULLIF(LTRIM(RTRIM(@Reason)), ''), 'General appointment'), 'Scheduled');

    SET @NewID = SCOPE_IDENTITY();

    PRINT 'Appointment ' + CAST(@NewID AS VARCHAR(10)) + ' booked: Pet ' + CAST(@PetID AS VARCHAR(10))
        + ' with Vet ' + CAST(@VetID AS VARCHAR(10)) + ' at ' + @ClinicName
        + ' on ' + CONVERT(VARCHAR(16), @AppointDate, 120) + '.';
END;
GO

-- Executions
DECLARE @d date = DATEADD(DAY, 11, CAST(GETDATE() AS date));
DECLARE @n int = DATEDIFF(DAY, '2000-01-01', @d);
DECLARE @t0800 datetime2(0) = DATEADD(HOUR, 8, CAST(@d AS datetime2(0)));
DECLARE @t0815 datetime2(0) = DATEADD(MINUTE, 15, @t0800);
DECLARE @t0830 datetime2(0) = DATEADD(MINUTE, 30, @t0800);
DECLARE @t0900 datetime2(0) = DATEADD(HOUR, 1, @t0800);
DECLARE @ClinicV1 varchar(255) = (SELECT ClinicName FROM Clinic WHERE ClinicID = 1 + ((1 + @n) % 2));
DECLARE @ClinicV2 varchar(255) = (SELECT ClinicName FROM Clinic WHERE ClinicID = 1 + ((2 + @n) % 2));

PRINT '--- 50001: pet does not exist';
BEGIN TRY EXEC spBookAppointment 999, 1, @ClinicV1, @t0800; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- 50002: vet does not exist';
BEGIN TRY EXEC spBookAppointment 3, 999, @ClinicV1, @t0800; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- 50003: clinic does not exist';
BEGIN TRY EXEC spBookAppointment 3, 1, 'Riverbend Nowhere', @t0800; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- 50004: vet is not active';
BEGIN TRY EXEC spBookAppointment 3, 8, @ClinicV1, @t0800; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- 50005: time in the past';
BEGIN TRY EXEC spBookAppointment 3, 1, @ClinicV1, '2020-01-01 10:00'; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- 50006: not on the hour or half-hour';
BEGIN TRY EXEC spBookAppointment 3, 1, @ClinicV1, @t0815; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- 50007: vet not assigned to this clinic on this date';
BEGIN TRY EXEC spBookAppointment 3, 1, @ClinicV2, @t0800; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- SUCCESS: with reason';
EXEC spBookAppointment 3, 1, @ClinicV1, @t0800, 'Annual exam';

PRINT '--- SUCCESS: without optional reason';
EXEC spBookAppointment 4, 1, @ClinicV1, @t0830;

PRINT '--- 50008: vet already booked';
BEGIN TRY EXEC spBookAppointment 5, 1, @ClinicV1, @t0800; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- 50009: pet already booked';
BEGIN TRY EXEC spBookAppointment 3, 2, @ClinicV2, @t0800; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;

PRINT '--- 50010: pet has no primary contact';
INSERT INTO Pets (Name, Species, BirthDate) VALUES ('NoOwner', 'Dog', '2020-01-01');
DECLARE @TmpPet int = SCOPE_IDENTITY();
BEGIN TRY EXEC spBookAppointment @TmpPet, 1, @ClinicV1, @t0900; END TRY
BEGIN CATCH PRINT CONCAT(ERROR_NUMBER(), ' - ', ERROR_MESSAGE()); END CATCH;
DELETE FROM Pets WHERE PetID = @TmpPet;

-- Verify the two successful bookings, then clean up
SELECT AppointID, PetID, VetID, ClinicID, AppointDate, Reason, AppStatus
FROM Appointment
WHERE CAST(AppointDate AS date) = @d AND PetID IN (3, 4) AND VetID = 1;

DELETE FROM Appointment
WHERE CAST(AppointDate AS date) = @d AND PetID IN (3, 4) AND VetID = 1;
GO

/*===============================================*/
-- Functions
-- 1. Invoice Balance (must exist before spOwnerStatement)
CREATE OR ALTER FUNCTION fnInvoiceBalance
    (@InvoiceID INT)
RETURNS MONEY
AS
BEGIN
    DECLARE @Balance MONEY;

    SELECT @Balance = i.InvoiceTotal - COALESCE(SUM(p.PaymentAmount), 0)
    FROM Invoice i
    LEFT JOIN Payments p ON i.InvoiceID = p.InvoiceID
    WHERE i.InvoiceID = @InvoiceID
    GROUP BY i.InvoiceID, i.InvoiceTotal;

    RETURN @Balance;
END;
GO

-- Executions
SELECT TOP 1 InvoiceID, dbo.fnInvoiceBalance(InvoiceID) AS PaidInFull
FROM Invoice WHERE dbo.fnInvoiceBalance(InvoiceID) = 0;

SELECT TOP 1 InvoiceID, dbo.fnInvoiceBalance(InvoiceID) AS BalanceDue
FROM Invoice WHERE dbo.fnInvoiceBalance(InvoiceID) > 0;

SELECT dbo.fnInvoiceBalance(99999) AS NonexistentInvoice;  -- NULL
GO

-- 2. Vet's Schedule
CREATE OR ALTER FUNCTION fnVetSchedule
    (@VetID INT, @ScheduleDate DATE)
RETURNS TABLE
AS
RETURN (
    SELECT CONCAT(v.FirstName, ' ', v.LastName) AS VetName,
           c.ClinicName,
           a.AppointDate,
           a.AppStatus,
           p.PetID,
           p.Name AS PetName,
           p.Species, p.Breed, p.Sex,
           a.Reason
    FROM Appointment a
    JOIN Vets v ON a.VetID = v.VetID
    JOIN Pets p ON a.PetID = p.PetID
    JOIN Clinic c ON a.ClinicID = c.ClinicID
    WHERE a.VetID = @VetID
      AND CAST(a.AppointDate AS DATE) = @ScheduleDate
);
GO

-- Executions
SELECT * FROM dbo.fnVetSchedule(1, CAST(DATEADD(DAY, 1, GETDATE()) AS DATE)) ORDER BY AppointDate;  -- has rows
SELECT * FROM dbo.fnVetSchedule(1, '2000-01-01');  -- empty
GO

/*===============================================*/
-- 3. Owner's Statement (uses fnInvoiceBalance)
CREATE OR ALTER PROCEDURE spOwnerStatement
    @ClientID INT,
    @StartDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Clients WHERE ClientID = @ClientID)
    BEGIN
        PRINT 'Owner does not exist.';
        RETURN;
    END;

    SELECT I.InvoiceID, A.AppointDate, I.InvoiceTotal,
           I.InvoiceTotal - dbo.fnInvoiceBalance(I.InvoiceID) AS TotalPaid,
           dbo.fnInvoiceBalance(I.InvoiceID) AS Balance
    INTO #Statement
    FROM Invoice I
    JOIN Appointment A ON A.AppointID = I.AppointID
    WHERE I.BilledToClientID = @ClientID
      AND (@StartDate IS NULL OR CAST(A.AppointDate AS DATE) >= @StartDate);

    SELECT InvoiceID, AppointDate, InvoiceTotal, TotalPaid, Balance
    FROM #Statement
    ORDER BY AppointDate;

    DECLARE @TotalBalance DECIMAL(10,2) =
        (SELECT ISNULL(SUM(Balance), 0) FROM #Statement);

    PRINT CONCAT('Total balance due: $', FORMAT(@TotalBalance, 'N2'));

    DROP TABLE #Statement;
END;
GO

-- Executions
DECLARE @Start DATE = DATEADD(MONTH, -3, CAST(GETDATE() AS DATE));
EXEC spOwnerStatement 4;           -- all invoices
EXEC spOwnerStatement 4, @Start;   -- since start date
EXEC spOwnerStatement 2;           -- no invoices billed: empty result, $0.00
EXEC spOwnerStatement 999;         -- prints "Owner does not exist."
GO