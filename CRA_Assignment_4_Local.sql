
USE [CRA];
GO



-- TASK 1: Add discount column


IF COL_LENGTH('dbo.Subscriber', 'discount') IS NULL
BEGIN
    ALTER TABLE dbo.Subscriber
    ADD discount DECIMAL(3,2) NOT NULL
        CONSTRAINT DF_Subscriber_discount
        DEFAULT (0.00) WITH VALUES;
END;
GO



-- TASK 2: Add email column


IF COL_LENGTH('dbo.Person', 'email') IS NULL
BEGIN
    ALTER TABLE dbo.Person
    ADD email VARCHAR(50) NULL;
END;
GO



-- TASK 3: Create Domain table


IF OBJECT_ID('dbo.DomainMH', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Domain
    (
        domainID INT IDENTITY(1,1) PRIMARY KEY,
        domainName VARCHAR(15)
    );
END;
GO



-- TASK 4: Insert domains and remove duplicates


INSERT INTO dbo.DomainMH (domainName)
SELECT v.domainName
FROM
(
    VALUES
        ('gmail.com'),
        ('yahoo.com'),
        ('hotmail.com'),
        ('eif.viko.lt')
) AS v(domainName)
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.DomainMH AS d
    WHERE d.domainName = v.domainName
);
GO



WITH DuplicateDomains AS
(
    SELECT
        domainID,
        ROW_NUMBER() OVER
        (
            PARTITION BY domainName
            ORDER BY domainID
        ) AS RowNum
    FROM dbo.DomainMH
)
DELETE FROM DuplicateDomains
WHERE RowNum > 1;
GO



-- TASK 5: Generate random email addresses


UPDATE p
SET email = LOWER(
    LTRIM(RTRIM(p.firstName)) + '.' +
    LTRIM(RTRIM(p.lastName)) + '@' +
    (
        SELECT TOP (1) d.domainName
        FROM dbo.DomainMH AS d
        ORDER BY CHECKSUM(
            NEWID(),
            p.personID,
            d.domainID
        )
    )
)
FROM dbo.Person AS p
WHERE p.email IS NULL;
GO



-- TASK 6: Create MobilePhone table


IF OBJECT_ID('dbo.MobilePhone', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.MobilePhone
    (
        mobTelID INT IDENTITY(1,1) PRIMARY KEY,
        manufacturer VARCHAR(15),
        model VARCHAR(30),
        price FLOAT,
        monthlyPrice FLOAT
    );
END;
GO



-- TASK 7: Add mobTelID to Subscriber


IF COL_LENGTH('dbo.Subscriber', 'mobTelID') IS NULL
BEGIN
    ALTER TABLE dbo.Subscriber
    ADD mobTelID INT NULL;
END;
GO



-- TASK 8: Create foreign key relationship


IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_Subscriber_MobilePhone'
      AND parent_object_id = OBJECT_ID('dbo.Subscriber')
)
BEGIN
    ALTER TABLE dbo.Subscriber
    ADD CONSTRAINT FK_Subscriber_MobilePhoneMH
        FOREIGN KEY (mobTelID)
        REFERENCES dbo.MobilePhoneMH (mobTelID);
END;
GO



-- TASK 9: Import phone records
    

BULK INSERT MobilePhone
FROM '"C:\Users\abdul\Downloads\mobile-phones.txt"'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a'
);



-- TASK 10: Assign random phones to subscribers


IF EXISTS
(
    SELECT 1
    FROM dbo.MobilePhone
)
BEGIN

    UPDATE s
    SET mobTelID =
    (
        SELECT TOP (1) m.mobTelID
        FROM dbo.MobilePhone AS m
        ORDER BY CHECKSUM(
            NEWID(),
            s.subscriberID,
            m.mobTelID
        )
    )
    FROM dbo.Subscriber AS s
    WHERE s.contractEndDate IS NULL
      AND s.mobTelID IS NULL;

    PRINT 'TASK 10: Phone assignments completed.';

END
ELSE
BEGIN
    PRINT 'TASK 10: Skipped. No mobile phones available.';
END;
GO










-- emails
SELECT TOP 10
    personID,
    firstName,
    lastName,
    email
FROM dbo.Person;
GO


-- domains
SELECT
    domainID,
    domainName
FROM dbo.DomainMH
ORDER BY domainID;
GO


-- mobile phones
SELECT *
FROM dbo.MobilePhone
ORDER BY mobTelID;
GO


-- foreign key
SELECT
    name AS ForeignKeyName
FROM sys.foreign_keys
WHERE name = 'FK_Subscriber_MobilePhone';
GO


-- subscriber assignments
SELECT TOP 10
    s.subscriberID,
    s.contractEndDate,
    s.mobTelID,
    m.manufacturer,
    m.model
FROM dbo.Subscriber AS s
LEFT JOIN dbo.MobilePhone AS m
    ON s.mobTelID = m.mobTelID
WHERE s.contractEndDate IS NULL
ORDER BY s.subscriberID;
GO

-- subscriber assignments
SELECT TOP 10
    s.subscriberID,
    s.contractEndDate,
    s.mobTelID,
    m.manufacturer,
    m.model
FROM dbo.Subscriber AS s
LEFT JOIN dbo.MobilePhone AS m
    ON s.mobTelID = m.mobTelID
WHERE s.contractEndDate IS NULL
ORDER BY s.subscriberID;
GO
