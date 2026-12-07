USE [master];
GO

DROP DATABASE IF EXISTS [RiverBend];
GO

CREATE DATABASE [RiverBend];
GO

USE [RiverBend];
GO

/* OBJECT: Table [dbo].[Clinic] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Clinic] (
    [ClinicID] [int] IDENTITY(1,1) NOT NULL,
	[ClinicName] [varchar](255) NOT NULL,
    [Phone] [varchar](20) NULL,
    [Email] [varchar](255) NULL,
    [Street] [varchar](255) NULL,
    [City] [varchar](255) NOT NULL,
    [Zip] [varchar](10) NULL,

    CONSTRAINT [PK_Clinic]
        PRIMARY KEY CLUSTERED ([ClinicID] ASC),

	CONSTRAINT [UQ_Clinic_ClinicName]
		UNIQUE ([ClinicName])
);
GO

/* OBJECT: Table [dbo].[Vets] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Vets] (
    [VetID] [int] IDENTITY(1,1) NOT NULL,
    [FirstName] [varchar](50) NOT NULL,
    [LastName] [varchar](50) NOT NULL,
    [LicenseNumber] [varchar](50) NOT NULL,
    [HireDate] [date] NOT NULL,
    [Email] [varchar](255) NULL,
    [Phone] [varchar](20) NULL,
    [IsActive] [bit] NOT NULL DEFAULT (1),

    CONSTRAINT [PK_Vets]
        PRIMARY KEY CLUSTERED ([VetID] ASC),

    CONSTRAINT [UQ_Vets_LicenseNumber]
        UNIQUE ([LicenseNumber])
);
GO

/* OBJECT: Table [dbo].[Speciality] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Speciality] (
    [SpecialityID] [int] IDENTITY(1,1) NOT NULL,
    [Speciality] [varchar](255) NOT NULL,

    CONSTRAINT [PK_Speciality]
        PRIMARY KEY CLUSTERED ([SpecialityID] ASC),

    CONSTRAINT [UQ_Speciality_Name]
        UNIQUE ([Speciality])
);
GO

/* OBJECT: Table [dbo].[VetsSpecialities] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[VetsSpecialities] (
    [VetID] [int] NOT NULL,
    [SpecialityID] [int] NOT NULL,

    CONSTRAINT [PK_VetsSpecialities]
        PRIMARY KEY CLUSTERED ([VetID] ASC, [SpecialityID] ASC),

    CONSTRAINT [FK_VetsSpecialities_Vets]
        FOREIGN KEY ([VetID])
        REFERENCES [dbo].[Vets] ([VetID]),

    CONSTRAINT [FK_VetsSpecialities_Speciality]
        FOREIGN KEY ([SpecialityID])
        REFERENCES [dbo].[Speciality] ([SpecialityID])
);
GO

/* OBJECT: Table [dbo].[VetClinic] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[VetClinic] (
    [VetID] [int] NOT NULL,
    [ClinicID] [int] NOT NULL,
    [WorkDate] [date] NOT NULL,

    CONSTRAINT [PK_VetClinic]
        PRIMARY KEY CLUSTERED
        ([VetID] ASC, [ClinicID] ASC, [WorkDate] ASC),

    CONSTRAINT [FK_VetClinic_Vets]
        FOREIGN KEY ([VetID])
        REFERENCES [dbo].[Vets] ([VetID]),

    CONSTRAINT [FK_VetClinic_Clinic]
        FOREIGN KEY ([ClinicID])
        REFERENCES [dbo].[Clinic] ([ClinicID]),

	CONSTRAINT UQ_VetClinic_Vet_WorkDate
    UNIQUE (VetID, WorkDate)
);
GO

/* OBJECT: Table [dbo].[Clients] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Clients] (
    [ClientID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [varchar](255) NOT NULL,
    [Phone] [varchar](20) NULL,
    [Email] [varchar](255) NULL,
    [Street] [varchar](255) NULL,
    [City] [varchar](255) NOT NULL,
    [Zip] [varchar](10) NULL,
    [ClientType] [varchar](50) NOT NULL,

    CONSTRAINT [PK_Clients]
        PRIMARY KEY CLUSTERED ([ClientID] ASC),

	CONSTRAINT CK_Clients_ClientType
    CHECK (ClientType IN ('Individual', 'Shelter'))
);
GO

/* OBJECT: Table [dbo].[Pets] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Pets] (
    [PetID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [varchar](50) NOT NULL,
    [Species] [varchar](50) NOT NULL,
    [Breed] [varchar](50) NULL,
    [Sex] [varchar](25) NULL,
    [BirthDate] [date] NULL,
    [EstimatedAgeAsOf] [date] NULL,
    [EstimatedAgeMonths] [int] NULL,
    [MicrochipNumber] [varchar](50) NULL,

    CONSTRAINT [PK_Pets]
        PRIMARY KEY CLUSTERED ([PetID] ASC),

    CONSTRAINT [CK_Pets_Species]
        CHECK ([Species] IN
        ('Dog', 'Cat', 'Bird', 'Rabbit', 'Reptile', 'Other')),

	CONSTRAINT CK_Pets_AgeInformation
	CHECK (
		(BirthDate IS NOT NULL
			AND EstimatedAgeAsOf IS NULL
			AND EstimatedAgeMonths IS NULL)
		OR
		(BirthDate IS NULL
			AND EstimatedAgeAsOf IS NOT NULL
			AND EstimatedAgeMonths IS NOT NULL
			AND EstimatedAgeMonths >= 0)
	)
);
GO

CREATE UNIQUE INDEX UX_Pets_MicrochipNumber
	ON Pets (MicrochipNumber)
	WHERE MicrochipNumber IS NOT NULL;

/* OBJECT: Table [dbo].[ClientPet] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[ClientPet] (
    [PetID] [int] NOT NULL,
    [ClientID] [int] NOT NULL,
    [IsPrimaryContact] [bit] NOT NULL DEFAULT (0),

    CONSTRAINT [PK_ClientPet]
        PRIMARY KEY CLUSTERED ([PetID] ASC, [ClientID] ASC),

    CONSTRAINT [FK_ClientPet_Pets]
        FOREIGN KEY ([PetID])
        REFERENCES [dbo].[Pets] ([PetID]),

    CONSTRAINT [FK_ClientPet_Clients]
        FOREIGN KEY ([ClientID])
        REFERENCES [dbo].[Clients] ([ClientID])
);
GO

CREATE INDEX [IX_ClientPet_ClientID]
ON [dbo].[ClientPet] ([ClientID]);
GO

/* At most one primary contact per pet */
CREATE UNIQUE INDEX [UX_ClientPet_PrimaryContact]
ON [dbo].[ClientPet] ([PetID])
WHERE [IsPrimaryContact] = 1;
GO

/* OBJECT: Table [dbo].[Appointment] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Appointment] (
    [AppointID] [int] IDENTITY(1,1) NOT NULL,
    [VetID] [int] NOT NULL,
    [PetID] [int] NOT NULL,
    [ClinicID] [int] NOT NULL,
    [BroughtByClientID] [int] NOT NULL,
    [AppointDate] [datetime2](0) NOT NULL,
    [Reason] [varchar](500) NOT NULL,
    [AppStatus] [varchar](25) NOT NULL DEFAULT ('Scheduled'),

    CONSTRAINT [PK_Appointment]
        PRIMARY KEY CLUSTERED ([AppointID] ASC),

    CONSTRAINT [FK_Appointment_Vets]
        FOREIGN KEY ([VetID])
        REFERENCES [dbo].[Vets] ([VetID]),

    CONSTRAINT [FK_Appointment_Pets]
        FOREIGN KEY ([PetID])
        REFERENCES [dbo].[Pets] ([PetID]),

    CONSTRAINT [FK_Appointment_Clinic]
        FOREIGN KEY ([ClinicID])
        REFERENCES [dbo].[Clinic] ([ClinicID]),

    CONSTRAINT [FK_Appointment_ClientPet]
        FOREIGN KEY ([PetID], [BroughtByClientID])
        REFERENCES [dbo].[ClientPet] ([PetID], [ClientID]),

    CONSTRAINT [CK_Appointment_Status]
        CHECK ([AppStatus] IN
        ('Scheduled', 'Completed', 'Cancelled', 'No-show')),

    CONSTRAINT [CK_Appointment_StartTime]
        CHECK (
            DATEPART(MINUTE, [AppointDate]) IN (0, 30)
            AND DATEPART(SECOND, [AppointDate]) = 0
        )
);
GO

/* Prevent double-booking of scheduled appointments */
CREATE UNIQUE INDEX [UX_Appointment_VetSchedule]
ON [dbo].[Appointment] ([VetID], [AppointDate])
WHERE [AppStatus] = 'Scheduled';
GO

CREATE UNIQUE INDEX [UX_Appointment_PetSchedule]
ON [dbo].[Appointment] ([PetID], [AppointDate])
WHERE [AppStatus] = 'Scheduled';
GO

/* OBJECT: Table [dbo].[ServiceCategory] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[ServiceCategory] (
    [CategoryID] [int] IDENTITY(1,1) NOT NULL,
    [CategoryName] [varchar](100) NOT NULL,

    CONSTRAINT [PK_ServiceCategory]
        PRIMARY KEY CLUSTERED ([CategoryID] ASC),

    CONSTRAINT [UQ_ServiceCategory_Name]
        UNIQUE ([CategoryName])
);
GO

/* OBJECT: Table [dbo].[ServiceTypes] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[ServiceTypes] (
    [ServiceID] [int] IDENTITY(1,1) NOT NULL,
    [CategoryID] [int] NOT NULL,
    [Service] [varchar](255) NOT NULL,
    [ListPrice] [decimal](10,2) NOT NULL,
    [IsVaccination] [bit] NOT NULL DEFAULT (0),

    CONSTRAINT [PK_ServiceTypes]
        PRIMARY KEY CLUSTERED ([ServiceID] ASC),

    CONSTRAINT [FK_ServiceTypes_ServiceCategory]
        FOREIGN KEY ([CategoryID])
        REFERENCES [dbo].[ServiceCategory] ([CategoryID]),

    CONSTRAINT [CK_ServiceTypes_ListPrice]
        CHECK ([ListPrice] >= 0)
);
GO

/* OBJECT: Table [dbo].[ServiceProvided] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[ServiceProvided] (
    [ServiceProvidedID] [int] IDENTITY(1,1) NOT NULL,
    [ServiceID] [int] NOT NULL,
    [AppointID] [int] NOT NULL,
    [UnitPriceCharged] [decimal](10,2) NOT NULL,
    [DiscountPercent] [decimal](5,2) NOT NULL DEFAULT (0),

    CONSTRAINT [PK_ServiceProvided]
        PRIMARY KEY CLUSTERED ([ServiceProvidedID] ASC),

    CONSTRAINT [FK_ServiceProvided_ServiceTypes]
        FOREIGN KEY ([ServiceID])
        REFERENCES [dbo].[ServiceTypes] ([ServiceID]),

    CONSTRAINT [FK_ServiceProvided_Appointment]
        FOREIGN KEY ([AppointID])
        REFERENCES [dbo].[Appointment] ([AppointID]),

    CONSTRAINT [CK_ServiceProvided_Price]
        CHECK ([UnitPriceCharged] >= 0),

    CONSTRAINT [CK_ServiceProvided_Discount]
        CHECK ([DiscountPercent] BETWEEN 0 AND 1)
);
GO

/* OBJECT: Table [dbo].[MedicineCategory] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[MedicineCategory] (
    [CategoryID] [int] IDENTITY(1,1) NOT NULL,
    [CategoryName] [varchar](50) NOT NULL,

    CONSTRAINT [PK_MedicineCategory]
        PRIMARY KEY CLUSTERED ([CategoryID] ASC)
);
GO

/* OBJECT: Table [dbo].[Medications] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Medications] (
    [MedID] [int] IDENTITY(1,1) NOT NULL,
    [CategoryID] [int] NOT NULL,
    [Name] [varchar](255) NOT NULL,

    CONSTRAINT [PK_Medications]
        PRIMARY KEY CLUSTERED ([MedID] ASC),

    CONSTRAINT [FK_Medications_MedicineCategory]
        FOREIGN KEY ([CategoryID])
        REFERENCES [dbo].[MedicineCategory] ([CategoryID])
);
GO

/* OBJECT: Table [dbo].[Prescriptions] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Prescriptions] (
    [PrescriptionID] [int] IDENTITY(1,1) NOT NULL,
    [AppointID] [int] NOT NULL,
    [MedID] [int] NOT NULL,
    [Instructions] [varchar](500) NOT NULL,
    [Quantity] [decimal](10,2) NOT NULL,
    [Refills] [int] NOT NULL DEFAULT (0),

    CONSTRAINT [PK_Prescriptions]
        PRIMARY KEY CLUSTERED ([PrescriptionID] ASC),

    CONSTRAINT [FK_Prescriptions_Appointment]
        FOREIGN KEY ([AppointID])
        REFERENCES [dbo].[Appointment] ([AppointID]),

    CONSTRAINT [FK_Prescriptions_Medications]
        FOREIGN KEY ([MedID])
        REFERENCES [dbo].[Medications] ([MedID]),

    CONSTRAINT [CK_Prescriptions_Quantity]
        CHECK ([Quantity] > 0),

    CONSTRAINT [CK_Prescriptions_Refills]
        CHECK ([Refills] >= 0)
);
GO

/* OBJECT: Table [dbo].[Invoice] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Invoice] (
    [InvoiceID] [int] IDENTITY(1,1) NOT NULL,
    [AppointID] [int] NOT NULL,
    [BilledToClientID] [int] NOT NULL,
    [InvoiceTotal] [decimal](10,2) NOT NULL,

    CONSTRAINT [PK_Invoice]
        PRIMARY KEY CLUSTERED ([InvoiceID] ASC),

    CONSTRAINT [UQ_Invoice_Appointment]
        UNIQUE ([AppointID]),

    CONSTRAINT [FK_Invoice_Appointment]
        FOREIGN KEY ([AppointID])
        REFERENCES [dbo].[Appointment] ([AppointID]),

    CONSTRAINT [FK_Invoice_Clients]
        FOREIGN KEY ([BilledToClientID])
        REFERENCES [dbo].[Clients] ([ClientID]),

    CONSTRAINT [CK_Invoice_Total]
        CHECK ([InvoiceTotal] >= 0)
);
GO

/* OBJECT: Table [dbo].[Payments] */
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [dbo].[Payments] (
    [PaymentID] [int] IDENTITY(1,1) NOT NULL,
    [InvoiceID] [int] NOT NULL,
    [PaymentAmount] [decimal](10,2) NOT NULL,
    [PaymentDate] [date] NOT NULL,
    [PaymentMethod] [varchar](50) NOT NULL,

    CONSTRAINT [PK_Payments]
        PRIMARY KEY CLUSTERED ([PaymentID] ASC),

    CONSTRAINT [FK_Payments_Invoice]
        FOREIGN KEY ([InvoiceID])
        REFERENCES [dbo].[Invoice] ([InvoiceID]),

    CONSTRAINT [CK_Payments_Amount]
        CHECK ([PaymentAmount] > 0),

    CONSTRAINT [CK_Payments_Method]
        CHECK ([PaymentMethod] IN
        ('Cash', 'Card', 'Pet Insurance'))
);
GO