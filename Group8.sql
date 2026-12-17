CREATE DATABASE IF NOT EXISTS mikes_motorboats_group_draft
    CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE mikes_motorboats_group_draft;
-- Zhengyu Shi-21909284
DROP TABLE IF EXISTS PartDelivery;
DROP TABLE IF EXISTS OrderLine;
DROP TABLE IF EXISTS Rental;
DROP TABLE IF EXISTS MaintenancePart;
DROP TABLE IF EXISTS PurchaseOrder;
DROP TABLE IF EXISTS Enquiry;
DROP TABLE IF EXISTS Reservation;
DROP TABLE IF EXISTS MaintenanceJob;
DROP TABLE IF EXISTS Part;
DROP TABLE IF EXISTS Boat;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Dealer;
DROP TABLE IF EXISTS Supplier;
DROP TABLE IF EXISTS BoatCategory;

-- Junwei Hu-21909294
CREATE TABLE BoatCategory (
    CategoryID INT PRIMARY KEY,
    Classification VARCHAR(15) NOT NULL,
    Size VARCHAR(15) NOT NULL,
    FullDayRate DECIMAL(10,2) NOT NULL,
    HalfDayRate DECIMAL(10,2) NOT NULL,
    UNIQUE (Classification, Size),
    CHECK (Classification IN ('Sailboat', 'Motorboat', 'Rowing boat')),
    CHECK (Size IN ('Very large', 'Large', 'Standard', 'Small')),
    CHECK (FullDayRate > 0 AND HalfDayRate > 0 AND HalfDayRate <= FullDayRate)
);

-- Junwei Hu-21909294
CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(25) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Postcode VARCHAR(12),
    Email VARCHAR(150) NOT NULL UNIQUE,
    IsManufacturer TINYINT NOT NULL,
    UNIQUE (SupplierID, IsManufacturer),
    CHECK (IsManufacturer IN (0, 1))
);

-- Zhengyu Shi-21909284
CREATE TABLE Dealer (
    DealerID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(25) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Postcode VARCHAR(12),
    Email VARCHAR(150) NOT NULL UNIQUE
);

-- Zhengyu Shi-21909284
CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(60) NOT NULL,
    LastName VARCHAR(60) NOT NULL,
    Phone VARCHAR(25) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Postcode VARCHAR(12),
    Email VARCHAR(150) NOT NULL UNIQUE,
    CHECK (CHAR_LENGTH(TRIM(Email)) > 0)
);

-- Liyang Chen-21909308
CREATE TABLE Boat (
    BoatID INT PRIMARY KEY,
    ManufacturerID INT NOT NULL,
    ManufacturerRequired TINYINT GENERATED ALWAYS AS (1) STORED,
    CategoryID INT NOT NULL,
    Model VARCHAR(100) NOT NULL,
    PurchaseDate DATE NOT NULL,
    PurchasePrice DECIMAL(10,2) NOT NULL,
    LastServiceDate DATE,
    DealerID INT,
    SaleDate DATE,
    SalePrice DECIMAL(10,2),
    FOREIGN KEY (ManufacturerID, ManufacturerRequired)
        REFERENCES Supplier (SupplierID, IsManufacturer),
    FOREIGN KEY (CategoryID) REFERENCES BoatCategory (CategoryID),
    FOREIGN KEY (DealerID) REFERENCES Dealer (DealerID),
    CHECK (PurchasePrice >= 0 AND (SalePrice IS NULL OR SalePrice >= 0)),
    CHECK (SaleDate IS NULL OR SaleDate >= PurchaseDate)
);

-- Liyang Chen-21909308
CREATE TABLE Part (
    PartID INT PRIMARY KEY,
    PartName VARCHAR(100) NOT NULL,
    ManufacturerID INT NOT NULL,
    ManufacturerRequired TINYINT GENERATED ALWAYS AS (1) STORED,
    AlternativeSupplierID INT,
    StockQuantity INT UNSIGNED NOT NULL DEFAULT 0,
    ReorderLevel INT UNSIGNED NOT NULL DEFAULT 0,
    FOREIGN KEY (ManufacturerID, ManufacturerRequired)
        REFERENCES Supplier (SupplierID, IsManufacturer),
    FOREIGN KEY (AlternativeSupplierID) REFERENCES Supplier (SupplierID),
    CHECK (AlternativeSupplierID IS NULL OR AlternativeSupplierID <> ManufacturerID)
);

-- Zhengyu Shi-21909284
CREATE TABLE MaintenanceJob (
    JobID INT PRIMARY KEY,
    BoatID INT NOT NULL,
    JobType VARCHAR(10) NOT NULL,
    Priority TINYINT NOT NULL DEFAULT 2,
    FaultDate DATE,
    FaultDetails VARCHAR(250),
    StartDate DATE,
    ActionDate DATE,
    ActionTaken VARCHAR(250),
    FOREIGN KEY (BoatID) REFERENCES Boat (BoatID),
    CHECK (JobType IN ('Repair', 'Service')),
    CHECK (Priority BETWEEN 1 AND 3),
    CHECK (StartDate IS NULL OR ActionDate IS NULL OR StartDate <= ActionDate)
);

-- Zhengyu Shi-21909284
CREATE TABLE Reservation (
    ReservationID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    CategoryID INT NOT NULL,
    HireDate DATE NOT NULL,
    HireDays DECIMAL(4,1) NOT NULL,
    QuotedPrice DECIMAL(10,2) NOT NULL,
    AmountPrepaid DECIMAL(10,2) NOT NULL DEFAULT 0,
    UNIQUE (ReservationID, CustomerID),
    FOREIGN KEY (CustomerID) REFERENCES Customer (CustomerID),
    FOREIGN KEY (CategoryID) REFERENCES BoatCategory (CategoryID),
    CHECK (HireDays > 0 AND MOD(HireDays, 0.5) = 0),
    CHECK (QuotedPrice >= 0 AND AmountPrepaid >= 0)
);

-- Zhehao Li-21909423
CREATE TABLE Enquiry (
    EnquiryID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    EnquiryDate DATE NOT NULL,
    ContactMethod VARCHAR(20) NOT NULL,
    Details VARCHAR(250) NOT NULL,
    FollowUpDate DATE,
    Status VARCHAR(20) NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customer (CustomerID),
    CHECK (FollowUpDate IS NULL OR FollowUpDate >= EnquiryDate)
);

-- Zhehao Li-21909423
CREATE TABLE PurchaseOrder (
    OrderID INT PRIMARY KEY,
    SupplierID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status VARCHAR(20) NOT NULL,
    FOREIGN KEY (SupplierID) REFERENCES Supplier (SupplierID)
);

-- Lang Qin-21909449
CREATE TABLE MaintenancePart (
    JobID INT NOT NULL,
    PartID INT NOT NULL,
    QuantityUsed INT UNSIGNED NOT NULL,
    PRIMARY KEY (JobID, PartID),
    FOREIGN KEY (JobID) REFERENCES MaintenanceJob (JobID),
    FOREIGN KEY (PartID) REFERENCES Part (PartID),
    CHECK (QuantityUsed > 0)
);

-- Lang Qin-21909449
CREATE TABLE Rental (
    RentalID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    BoatID INT NOT NULL,
    ReservationID INT UNIQUE,
    RentDate DATE NOT NULL,
    HireDays DECIMAL(4,1) NOT NULL,
    DueBackDate DATE NOT NULL,
    ActualBackDate DATE,
    HireCharge DECIMAL(10,2) NOT NULL,
    AmountPaidOnHire DECIMAL(10,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (CustomerID) REFERENCES Customer (CustomerID),
    FOREIGN KEY (BoatID) REFERENCES Boat (BoatID),
    FOREIGN KEY (ReservationID, CustomerID)
        REFERENCES Reservation (ReservationID, CustomerID),
    CHECK (HireDays > 0 AND MOD(HireDays, 0.5) = 0),
    CHECK (DueBackDate >= RentDate),
    CHECK (ActualBackDate IS NULL OR ActualBackDate >= RentDate),
    CHECK (HireCharge >= 0 AND AmountPaidOnHire >= 0)
);

-- Kaiyue Zhao-21909307
CREATE TABLE OrderLine (
    OrderID INT NOT NULL,
    LineNo INT NOT NULL,
    PartID INT NOT NULL,
    QuantityOrdered INT UNSIGNED NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (OrderID, LineNo),
    FOREIGN KEY (OrderID) REFERENCES PurchaseOrder (OrderID),
    FOREIGN KEY (PartID) REFERENCES Part (PartID),
    CHECK (LineNo > 0 AND QuantityOrdered > 0 AND UnitPrice >= 0)
);

-- Kaiyue Zhao-21909307
CREATE TABLE PartDelivery (
    DeliveryID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    LineNo INT NOT NULL,
    DeliveryDate DATE NOT NULL,
    QuantityReceived INT UNSIGNED NOT NULL,
    FOREIGN KEY (OrderID, LineNo) REFERENCES OrderLine (OrderID, LineNo),
    CHECK (QuantityReceived > 0)
);


-- Junwei Hu-21909294
INSERT INTO BoatCategory (CategoryID, Classification, Size, FullDayRate, HalfDayRate) VALUES
    (1, 'Sailboat', 'Very large', 240, 170),
    (2, 'Motorboat', 'Very large', 280, 175),
    (3, 'Rowing boat', 'Very large', 160, 100),
    (4, 'Sailboat', 'Large', 180, 120),
    (5, 'Motorboat', 'Large', 240, 150),
    (6, 'Rowing boat', 'Large', 140, 90),
    (7, 'Sailboat', 'Standard', 160, 100),
    (8, 'Motorboat', 'Standard', 200, 125),
    (9, 'Rowing boat', 'Standard', 120, 80),
    (10, 'Sailboat', 'Small', 140, 90),
    (11, 'Motorboat', 'Small', 170, 110),
    (12, 'Rowing boat', 'Small', 110, 70)
ON DUPLICATE KEY UPDATE CategoryID = BoatCategory.CategoryID;

-- Junwei Hu-21909294
INSERT INTO Supplier (SupplierID, Name, Phone, Address, Postcode, Email, IsManufacturer) VALUES
    (1, 'SuperBoat', '01772459666', 'Unit 7 Centurion Court, Leyland', NULL, 'admin@superboat.co.uk', 1),
    (2, 'Explorer Boats UK', '01704807654', 'Meadow Lane, Burscough', NULL, 'admin@explorerboats.co.uk', 1),
    (3, 'The Northwich Boat Company', '01270160160', 'Unit 1 Kings Lock Boatyard Booth Lane, Middlewich', NULL, 'admin@northwichboats.co.uk', 1),
    (4, 'Collingwood Boat Builders', '01513742985', '29 Townsend Street', NULL, 'admin@collingwoodboats.co.uk', 1),
    (5, 'Elton Moss Boat Builders', '01270760160', 'Unit 4 Kings Lock Boatyard Booth Lane, Middlewich', NULL, 'admin@eltonmossboats.co.uk', 1),
    (6, 'Aintree Boat Company Ltd', '01515239000', 'Brookfield Drive, Liverpool', NULL, 'admin@aintreeboats.co.uk', 1),
    (7, 'Braidbar Boats Ltd', '01625873471', 'Lord Vernons Wharf Lyme Road Higher, Poynton', NULL, 'admin@braidbarboats.co.uk', 1),
    (8, 'Bourne Boat Builders Ltd', '01785714692', 'Teddesley Road, Penkridge', NULL, 'admin@bourneboats.co.uk', 1),
    (9, 'Stoke on Trent Boat Building Co Ltd', '01782813831', 'Longport Wharf Station Street, Stoke-on-Trent', NULL, 'admin@stokeboats.co.uk', 1),
    (10, 'MGM Boats Narrowboat Builders', '01162640009', '27 Mill Lane, Leicester', NULL, 'admin@mgmboats.co.uk', 1)
ON DUPLICATE KEY UPDATE SupplierID = Supplier.SupplierID;

-- Junwei Hu-21909294
INSERT INTO Supplier (SupplierID, Name, Phone, Address, Postcode, Email, IsManufacturer) VALUES
    (11, 'Test Parts Supplier 11', '07000002011', 'Training sample address', NULL, 'supplier11@example.com', 0),
    (12, 'Test Parts Supplier 12', '07000002012', 'Training sample address', NULL, 'supplier12@example.com', 0),
    (13, 'Test Parts Supplier 13', '07000002013', 'Training sample address', NULL, 'supplier13@example.com', 0),
    (14, 'Test Parts Supplier 14', '07000002014', 'Training sample address', NULL, 'supplier14@example.com', 0),
    (15, 'Test Parts Supplier 15', '07000002015', 'Training sample address', NULL, 'supplier15@example.com', 0)
ON DUPLICATE KEY UPDATE SupplierID = Supplier.SupplierID;

-- Liyang Chen-21909308
INSERT INTO Dealer (DealerID, Name, Phone, Address, Postcode, Email) VALUES
    (1, 'Dalis Vannoort', '07574137463', '77 A828, Appin', NULL, 'dvannoort0@salon.com'),
    (2, 'Joe''s Junk', '07365534221', '15 Back Lane, Buxton', NULL, 'JoesJunk@zdnet.com'),
    (3, 'Hoebart Kubera', '07874051869', '4 Finedon House, Marine Parade, Littlestone', NULL, 'hkubera2@who.int'),
    (4, 'Eva Iacomettii', '07880072148', '9 Hartlands, Onslow Road, Newent', NULL, 'eiacomettii3@admin.ch'),
    (5, 'Alley Pate', '07822040557', '07610 Arizona Alley', NULL, 'apate4@gnu.org'),
    (6, 'Korrie Legge', '07380018233', '1076 Evesham Road, Astwood Bank', NULL, 'klegge5@reference.com'),
    (7, 'Minne Hinkens', '07978390430', '53 Balby Road, Balby', NULL, 'mhinkens6@smh.com.au'),
    (8, 'Inigo MacAllaster', '07893419552', '1910 Farwell Plaza', NULL, 'imacallaster7@blogspot.com'),
    (9, 'Linell Skeeles', '07532931207', '57 Great Russell Street, London', NULL, 'lskeeles8@goo.gl'),
    (10, 'Sioux Drogan', '07417098738', '75 Thomas Parsons Square, Ely', NULL, 'sdrogan9@dropbox.com')
ON DUPLICATE KEY UPDATE DealerID = Dealer.DealerID;

-- Liyang Chen-21909308
INSERT INTO Dealer (DealerID, Name, Phone, Address, Postcode, Email) VALUES
    (11, 'Test Dealer 11', '07000003011', 'Training sample address', NULL, 'dealer11@example.com'),
    (12, 'Test Dealer 12', '07000003012', 'Training sample address', NULL, 'dealer12@example.com'),
    (13, 'Test Dealer 13', '07000003013', 'Training sample address', NULL, 'dealer13@example.com'),
    (14, 'Test Dealer 14', '07000003014', 'Training sample address', NULL, 'dealer14@example.com'),
    (15, 'Test Dealer 15', '07000003015', 'Training sample address', NULL, 'dealer15@example.com')
ON DUPLICATE KEY UPDATE DealerID = Dealer.DealerID;

-- Liyang Chen-21909308
INSERT INTO Customer (CustomerID, FirstName, LastName, Phone, Address, Postcode, Email) VALUES
    (1, 'Dion', 'Brodnecke', '07174826351', '9 Oak Street, Liverpool', NULL, 'dbroes1d@who.int'),
    (2, 'Scarlett', 'Galley', '03260476982', '886 Northport Parkway, Liverpool', NULL, 'scargr1c@imgur.com'),
    (3, 'Sissy', 'Gadson', '04924556740', '95 Putney Road, Liverpool', NULL, 'sgadson1b@ucoz.com'),
    (4, 'Tabby', 'Minichi', '07795213673', '6 Amoth Court, Warrington', NULL, 'minitabc@imgur.com'),
    (5, 'Nellie', 'Greenmon', '03816078215', '40 Graceland Crossing, Liverpool', NULL, 'nelliegreen12@patch.com'),
    (6, 'Hanny', 'Marsters', '07075576685', '2 Almo Trail, Liverpool', NULL, 'hmarsters@netlog.com'),
    (7, 'Oswell', 'Aspinell', '09931348133', '64 Jackson Road, Liverpool', NULL, 'OsAspinell@digg.com'),
    (8, 'Florance', 'Baston', '07315082134', '40 Magdeline Lane, Warrington', NULL, 'FloBar@dirtg.com'),
    (9, 'Candice', 'Tumilson', '016398246574', '1 Farragut Parkway, Liverpool', NULL, 'canditum15@bloomberg.com'),
    (10, 'Clair', 'Bavin', '06245985897', '87 Toban Drive, Liverpool', NULL, 'clairBav@sprog.it')
ON DUPLICATE KEY UPDATE CustomerID = Customer.CustomerID;

-- Zhengyu Shi-21909284
INSERT INTO Customer (CustomerID, FirstName, LastName, Phone, Address, Postcode, Email) VALUES
    (11, 'Amelia', 'Sample', '07000004011', 'Training sample address', NULL, 'customer11@example.com'),
    (12, 'Ben', 'Sample', '07000004012', 'Training sample address', NULL, 'customer12@example.com'),
    (13, 'Cara', 'Sample', '07000004013', 'Training sample address', NULL, 'customer13@example.com'),
    (14, 'Dev', 'Sample', '07000004014', 'Training sample address', NULL, 'customer14@example.com'),
    (15, 'Ellie', 'Sample', '07000004015', 'Training sample address', NULL, 'customer15@example.com')
ON DUPLICATE KEY UPDATE CustomerID = Customer.CustomerID;

-- Zhengyu Shi-21909284
INSERT INTO Boat (BoatID, ManufacturerID, CategoryID, Model, PurchaseDate, PurchasePrice, LastServiceDate, DealerID, SaleDate, SalePrice) VALUES
    (1, 1, 8, 'Explorer', '2010-11-22', 3910, '2020-10-22', 2, '2020-01-02', 1500),
    (2, 2, 1, 'TurboSail', '2009-10-12', 3840, '2019-10-08', 2, '2019-10-10', 1600),
    (3, 2, 4, 'MasterSail', '2015-10-12', 3240, '2020-10-12', NULL, NULL, NULL),
    (4, 3, 10, 'SmallSailor', '2015-11-12', 2040, '2020-10-14', NULL, NULL, NULL),
    (5, 3, 10, 'SmallSailor', '2015-11-12', 2040, '2020-10-13', NULL, NULL, NULL),
    (6, 5, 5, 'Grande', '2015-01-14', 5440, '2020-10-15', NULL, NULL, NULL),
    (7, 5, 5, 'Grande', '2015-01-14', 5440, '2020-09-13', NULL, NULL, NULL),
    (8, 2, 8, 'Turbo Mid', '2015-01-14', 5440, '2020-09-13', NULL, NULL, NULL),
    (9, 3, 6, 'RowStream', '2015-01-12', 440, '2020-08-10', NULL, NULL, NULL),
    (10, 4, 9, 'RowerX', '2015-01-12', 320, '2020-09-22', NULL, NULL, NULL),
    (11, 1, 4, 'Explorer', '2016-01-10', 3320, '2020-03-03', NULL, NULL, NULL),
    (12, 1, 7, 'Navigator', '2016-01-10', 3320, '2020-04-03', NULL, NULL, NULL),
    (13, 2, 8, 'Turbo Mid', '2018-02-14', 4440, '2020-09-14', NULL, NULL, NULL),
    (14, 2, 8, 'Turbo Mid', '2018-02-14', 4440, '2020-09-13', NULL, NULL, NULL),
    (15, 7, 5, 'MasterBlaster', '2018-01-14', 5440, '2019-10-14', NULL, NULL, NULL),
    (16, 8, 12, 'HappyRower', '2018-01-10', 340, '2020-10-02', NULL, NULL, NULL),
    (17, 8, 12, 'HappyRower', '2018-01-10', 340, '2020-10-02', NULL, NULL, NULL),
    (18, 3, 3, 'Streamer', '2017-01-09', 640, '2020-10-07', NULL, NULL, NULL),
    (19, 4, 3, 'Great Row', '2019-01-19', 650, '2020-09-12', NULL, NULL, NULL),
    (20, 7, 2, 'SuperBlaster', '2018-01-14', 7440, '2020-08-07', NULL, NULL, NULL),
    (21, 6, 9, 'Lizard', '2017-01-09', 340, '2020-10-04', NULL, NULL, NULL),
    (22, 5, 5, 'Grande', '2018-02-14', 5440, '2020-09-13', NULL, NULL, NULL),
    (23, 2, 4, 'MasterSail', '2015-10-12', 3240, '2020-01-27', NULL, NULL, NULL)
ON DUPLICATE KEY UPDATE BoatID = Boat.BoatID;

-- Zhengyu Shi-21909284
INSERT INTO Boat (BoatID, ManufacturerID, CategoryID, Model, PurchaseDate, PurchasePrice, LastServiceDate, DealerID, SaleDate, SalePrice) VALUES
    (24, 1, 8, 'Harbour Runner', '2020-10-01', 4100, '2020-10-21', NULL, NULL, NULL),
    (25, 2, 4, 'Westwind', '2021-01-05', 4200, '2022-05-20', NULL, NULL, NULL),
    (26, 3, 10, 'Breeze', '2021-01-07', 2500, '2022-06-10', NULL, NULL, NULL),
    (27, 4, 9, 'River Runner', '2021-02-01', 560, NULL, NULL, NULL, NULL),
    (28, 5, 5, 'Tide Rider', '2021-03-10', 6450, NULL, 11, '2025-05-12', 3000)
ON DUPLICATE KEY UPDATE BoatID = Boat.BoatID;

-- Zhengyu Shi-21909284
INSERT INTO Part (PartID, PartName, ManufacturerID, AlternativeSupplierID, StockQuantity, ReorderLevel) VALUES
    (1, 'Propeller', 1, 11, 7, 3),
    (2, 'Cleat', 2, 12, 11, 4),
    (3, 'Rudder fitting', 3, NULL, 4, 2),
    (4, 'Fuel filter', 4, 13, 18, 6),
    (5, 'Bilge pump', 5, 14, 5, 2)
ON DUPLICATE KEY UPDATE PartID = Part.PartID;

-- Zhengyu Shi-21909284
INSERT INTO MaintenanceJob (JobID, BoatID, JobType, FaultDate, FaultDetails, StartDate, ActionDate, ActionTaken) VALUES
    (1, 1, 'Repair', '2015-02-15', 'Chipped propeller', NULL, '2015-02-27', 'Replace Propeller'),
    (2, 1, 'Repair', '2015-07-10', 'Bilge pumps gone', NULL, '2015-08-27', 'New bilge pumps'),
    (3, 1, 'Repair', NULL, NULL, NULL, '2015-08-15', 'New head pumps'),
    (4, 1, 'Service', NULL, NULL, NULL, '2016-03-20', 'Normal Service'),
    (5, 1, 'Repair', '2016-12-02', 'Cutless bearing worn through', NULL, '2017-01-27', 'Fit new bearing')
ON DUPLICATE KEY UPDATE JobID = MaintenanceJob.JobID;

-- Zhengyu Shi-21909284
INSERT INTO MaintenanceJob (JobID, BoatID, JobType, FaultDate, FaultDetails, StartDate, ActionDate, ActionTaken) VALUES
    (101, 24, 'Repair', '2020-10-18', 'Damaged propeller', '2020-10-19', '2020-10-21', 'Replace propeller'),
    (102, 25, 'Service', NULL, NULL, '2022-05-20', '2022-05-20', 'Normal service'),
    (103, 26, 'Repair', '2022-06-08', 'Loose rudder fitting', '2022-06-10', '2022-06-10', 'Replace fitting'),
    (104, 28, 'Service', NULL, NULL, '2022-07-07', '2022-07-07', 'Replace fuel filter'),
    (105, 28, 'Repair', '2022-08-08', 'Pump stopped', '2022-08-09', '2022-08-10', 'Replace pump')
ON DUPLICATE KEY UPDATE JobID = MaintenanceJob.JobID;

-- Zhehao Li-21909423
INSERT INTO Reservation (ReservationID, CustomerID, CategoryID, HireDate, HireDays, QuotedPrice, AmountPrepaid) VALUES
    (5341, 4, 5, '2019-10-20', 1, 240, 0),
    (5342, 1, 4, '2020-04-27', 1, 180, 180),
    (5343, 2, 5, '2019-12-09', 1, 240, 240),
    (5344, 1, 6, '2020-10-20', 1, 280, 280),
    (5345, 2, 12, '2020-10-20', 1, 220, 220),
    (5346, 4, 5, '2020-10-20', 1, 240, 240),
    (5347, 9, 5, '2020-10-20', 1, 240, 240),
    (5348, 6, 5, '2020-10-20', 1, 240, 240),
    (5349, 7, 6, '2020-10-20', 1, 140, 140),
    (5350, 2, 4, '2020-10-20', 1, 180, 180),
    (5351, 2, 4, '2020-10-20', 1, 180, 0),
    (5352, 5, 12, '2020-10-20', 1, 110, 110),
    (5353, 5, 12, '2020-10-20', 1, 110, 110),
    (5354, 9, 8, '2020-10-20', 2, 400, 400),
    (5355, 9, 8, '2020-10-20', 2, 400, 400),
    (5356, 1, 8, '2020-10-20', 1, 200, 200),
    (5357, 6, 8, '2020-10-20', 1, 200, 200),
    (5358, 7, 9, '2020-10-20', 1, 120, 120),
    (5359, 10, 7, '2020-10-20', 1, 160, 0),
    (5360, 4, 2, '2020-10-20', 1, 280, 280),
    (5361, 8, 1, '2020-10-20', 1, 240, 240),
    (5362, 3, 3, '2020-10-20', 1, 100, 0),
    (5363, 3, 3, '2020-10-20', 1, 100, 0),
    (5364, 8, 10, '2020-10-20', 1, 110, 110),
    (5365, 3, 9, '2020-10-20', 1, 120, 0),
    (5366, 10, 9, '2020-10-20', 0.5, 80, 80)
ON DUPLICATE KEY UPDATE ReservationID = Reservation.ReservationID;

-- Zhehao Li-21909423
INSERT INTO Reservation (ReservationID, CustomerID, CategoryID, HireDate, HireDays, QuotedPrice, AmountPrepaid) VALUES
    (9001, 11, 4, '2022-06-01', 1, 180, 180),
    (9002, 12, 10, '2022-06-02', 0.5, 90, 0),
    (9003, 13, 9, '2022-06-03', 1, 120, 120),
    (9004, 14, 5, '2022-06-04', 2, 480, 0),
    (9005, 15, 4, '2022-06-06', 1, 180, 0)
ON DUPLICATE KEY UPDATE ReservationID = Reservation.ReservationID;

-- Zhehao Li-21909423
INSERT INTO Enquiry (EnquiryID, CustomerID, EnquiryDate, ContactMethod, Details, FollowUpDate, Status) VALUES
    (1, 11, '2022-05-01', 'Phone', 'Ask about large sailboat prices', '2022-05-06', 'Completed'),
    (2, 12, '2022-05-02', 'In person', 'Ask about a half-day hire', NULL, 'Completed'),
    (3, 13, '2022-05-03', 'Writing', 'Ask about rowing boat availability', '2022-05-08', 'Open'),
    (4, 14, '2022-05-04', 'Phone', 'Ask about two-day motorboat hire', '2022-05-09', 'Open'),
    (5, 15, '2022-05-05', 'In person', 'Ask how to book a sailboat', NULL, 'Completed')
ON DUPLICATE KEY UPDATE EnquiryID = Enquiry.EnquiryID;

-- Lang Qin-21909449
INSERT INTO PurchaseOrder (OrderID, SupplierID, OrderDate, Status) VALUES
    (1, 11, '2022-04-01', 'Received'),
    (2, 12, '2022-04-02', 'Received'),
    (3, 3, '2022-04-03', 'Received'),
    (4, 13, '2022-04-04', 'Part received'),
    (5, 14, '2022-04-05', 'Open')
ON DUPLICATE KEY UPDATE OrderID = PurchaseOrder.OrderID;

-- Lang Qin-21909449
INSERT INTO MaintenancePart (JobID, PartID, QuantityUsed) VALUES
    (101, 1, 1),
    (102, 2, 2),
    (103, 3, 1),
    (104, 4, 1),
    (105, 5, 1)
ON DUPLICATE KEY UPDATE JobID = MaintenancePart.JobID, PartID = MaintenancePart.PartID;

-- Lang Qin-21909449
INSERT INTO Rental (RentalID, CustomerID, BoatID, ReservationID, RentDate, HireDays, DueBackDate, ActualBackDate, HireCharge, AmountPaidOnHire) VALUES
    (5341, 4, 6, 5341, '2019-10-20', 1, '2019-10-20', NULL, 240, 0),
    (5342, 1, 16, 5342, '2020-04-27', 1, '2020-04-27', NULL, 180, 0),
    (5343, 2, 6, 5343, '2019-12-09', 1, '2019-12-09', NULL, 240, 0),
    (5344, 1, 9, 5344, '2020-10-20', 1, '2020-10-20', NULL, 280, 0),
    (5345, 2, 16, 5345, '2020-10-20', 1, '2020-10-20', NULL, 220, 0),
    (5346, 4, 6, 5346, '2020-10-20', 1, '2020-10-20', NULL, 240, 0),
    (5347, 9, 7, 5347, '2020-10-20', 1, '2020-10-20', NULL, 240, 0),
    (5348, 6, 15, 5348, '2020-10-20', 1, '2020-10-20', NULL, 240, 0),
    (5349, 7, 9, 5349, '2020-10-20', 1, '2020-10-20', NULL, 140, 0),
    (5350, 2, 9, 5350, '2020-10-20', 1, '2020-10-20', NULL, 180, 0),
    (5351, 2, 11, 5351, '2020-10-20', 1, '2020-10-20', NULL, 180, 0),
    (5352, 5, 16, 5352, '2020-10-20', 1, '2020-10-20', NULL, 110, 0),
    (5353, 5, 17, 5353, '2020-10-20', 1, '2020-10-20', NULL, 110, 0),
    (5354, 9, 14, 5354, '2020-10-20', 2, '2020-10-21', NULL, 400, 0),
    (5355, 9, 13, 5355, '2020-10-20', 2, '2020-10-21', NULL, 400, 0),
    (5356, 1, 8, 5356, '2020-10-20', 1, '2020-10-20', NULL, 200, 0),
    (5357, 6, 1, 5357, '2020-10-20', 1, '2020-10-20', NULL, 200, 0),
    (5358, 7, 10, 5358, '2020-10-20', 1, '2020-10-20', NULL, 120, 0),
    (5360, 4, 20, 5360, '2020-10-20', 1, '2020-10-20', NULL, 280, 0),
    (5361, 8, 2, 5361, '2020-10-20', 1, '2020-10-20', NULL, 240, 0),
    (5364, 8, 4, 5364, '2020-10-20', 1, '2020-10-20', NULL, 110, 0),
    (5366, 10, 21, 5366, '2020-10-20', 0.5, '2020-10-20', NULL, 80, 0)
ON DUPLICATE KEY UPDATE RentalID = Rental.RentalID;

-- Kaiyue Zhao-21909307
INSERT INTO Rental (RentalID, CustomerID, BoatID, ReservationID, RentDate, HireDays, DueBackDate, ActualBackDate, HireCharge, AmountPaidOnHire) VALUES
    (9001, 11, 25, 9001, '2022-06-01', 1, '2022-06-01', '2022-06-01', 180, 0),
    (9002, 12, 26, 9002, '2022-06-02', 0.5, '2022-06-02', '2022-06-02', 90, 90),
    (9003, 13, 27, 9003, '2022-06-03', 1, '2022-06-03', '2022-06-03', 120, 0),
    (9004, 14, 28, 9004, '2022-06-04', 2, '2022-06-05', '2022-06-05', 480, 480),
    (9005, 15, 25, NULL, '2022-06-08', 1, '2022-06-08', '2022-06-08', 180, 180)
ON DUPLICATE KEY UPDATE RentalID = Rental.RentalID;

-- Kaiyue Zhao-21909307
INSERT INTO OrderLine (OrderID, LineNo, PartID, QuantityOrdered, UnitPrice) VALUES
    (1, 1, 1, 6, 50),
    (2, 1, 2, 12, 8),
    (3, 1, 3, 3, 29),
    (4, 1, 4, 20, 10),
    (5, 1, 5, 4, 40)
ON DUPLICATE KEY UPDATE OrderID = OrderLine.OrderID, LineNo = OrderLine.LineNo;

-- Kaiyue Zhao-21909307
INSERT INTO PartDelivery (DeliveryID, OrderID, LineNo, DeliveryDate, QuantityReceived) VALUES
    (1, 1, 1, '2022-04-06', 2),
    (2, 1, 1, '2022-04-08', 4),
    (3, 2, 1, '2022-04-06', 12),
    (4, 3, 1, '2022-04-07', 3),
    (5, 4, 1, '2022-04-09', 8)
ON DUPLICATE KEY UPDATE DeliveryID = PartDelivery.DeliveryID;


USE mikes_motorboats_group_draft;
SELECT * FROM BoatCategory;
SELECT * FROM Supplier;
SELECT * FROM Dealer;
SELECT * FROM Customer;
SELECT * FROM Boat;
SELECT * FROM Part;
SELECT * FROM MaintenanceJob;
SELECT * FROM Reservation;
SELECT * FROM Enquiry;
SELECT * FROM PurchaseOrder;
SELECT * FROM MaintenancePart;
SELECT * FROM Rental;
SELECT * FROM OrderLine;
SELECT * FROM PartDelivery;
-- Q1a | Author: Junwei Hu | MMU ID: 21909294
SELECT
    r.ReservationID,
    r.CustomerID,
    r.HireDate AS `Rental Date`,
    bc.Classification,
    bc.Size
FROM Reservation AS r
JOIN BoatCategory AS bc ON bc.CategoryID = r.CategoryID
WHERE r.HireDate BETWEEN '2020-10-20' AND '2020-10-21'
ORDER BY r.CustomerID, r.HireDate, r.ReservationID;

-- Query code
-- Q1B Zhehao Li 21909423
-- Completed maintenance work between 28/04/2016 and 20/10/2020.
SELECT
    mj.BoatID AS `Boat ID`,
    mj.FaultDate AS `Fault Date`,
    mj.ActionDate AS `Maintenance Date`,
    mj.FaultDetails AS `Fault Description`,
    mj.ActionTaken AS `Maintenance Action`
FROM MaintenanceJob AS mj
WHERE mj.ActionDate BETWEEN '2016-04-28' AND '2020-10-20'
ORDER BY mj.ActionDate DESC, mj.JobID DESC;

-- ---------------------------------------------------------------------
--  Q1c  |  Section 1  |  Reservations 19-25/10/2020 that have NOT been paid for
--  Student: Chen Liyang     MMU ID: 21909308     Group: 8
-- ---------------------------------------------------------------------
SELECT r.ReservationID                  AS `Reservation No`,
       r.CustomerID                     AS `Customer No`,
       r.HireDate                       AS `Rental Date`,
       c.Classification                 AS `Class`,
       c.Size                           AS `Size`
FROM   Reservation  AS r
JOIN   BoatCategory AS c ON c.CategoryID = r.CategoryID
WHERE  r.HireDate BETWEEN '2020-10-19' AND '2020-10-25'
  AND  r.AmountPrepaid = 0
ORDER  BY r.CustomerID ASC, r.HireDate ASC;

-- ---------------------------------------------------------------------
--  Q1d  |  Section 1  |  Reservations 19-25/10/2020 where the boat was
--         never actually picked up (never converted into a rental)
--  Student: Chen Liyang      MMU ID: 21909308     Group: 8
-- ---------------------------------------------------------------------
SELECT r.ReservationID                  AS `Reservation No`,
       r.CustomerID                     AS `Customer No`,
       r.HireDate                       AS `Rental Date`,
       c.Classification                 AS `Class`,
       c.Size                           AS `Size`
FROM   Reservation  AS r
JOIN   BoatCategory AS c ON c.CategoryID = r.CategoryID
WHERE  r.HireDate BETWEEN '2020-10-19' AND '2020-10-25'
  AND  NOT EXISTS (SELECT 1
                   FROM   Rental AS t
                   WHERE  t.ReservationID = r.ReservationID)
ORDER  BY r.CustomerID ASC, r.HireDate ASC;

-- ---------------------------------------------------------------------
--  Q1e  |  Section 1  |  Unpaid rentals before 2020 that
--         were picked up
--  Student: Lang Qin     MMU ID: 21909449     Group: 8
-- ---------------------------------------------------------------------
SELECT
    res.ReservationID              AS `Reservation Number`,
    res.CustomerID                 AS `Customer Number`,
    DATE_FORMAT(rent.RentDate, '%d/%m/%Y')
                                   AS `Rental Date`,
    category.Classification        AS `Boat Class`,
    category.Size                  AS `Boat Size`
FROM Rental AS rent
INNER JOIN Reservation AS res
    ON res.ReservationID = rent.ReservationID
   AND res.CustomerID = rent.CustomerID
INNER JOIN BoatCategory AS category
    ON category.CategoryID = res.CategoryID
WHERE rent.RentDate < '2020-01-01'
  AND res.AmountPrepaid = 0
  AND rent.AmountPaidOnHire = 0
ORDER BY rent.RentDate, res.CustomerID, res.ReservationID;

-- Q1f | Author: Junwei Hu | MMU ID: 21909294
SELECT
    JobID,
    JobType,
    Priority,
    FaultDate AS `Fault Date`,
    FaultDetails,
    StartDate,
    ActionDate,
    ActionTaken
FROM MaintenanceJob
WHERE BoatID = 1
ORDER BY ActionDate DESC, JobID DESC;

-- Databases 1CWK100 — Mike's Motorboats
-- Part 3 SQL Queries — Q1g to Q7d
-- Zhao-Kaiyue  |  MMU ID 21909307  |  Student E  |  MySQL 8.0 in DataGrip
-- Q1g
-- Q1g Zhao-Kaiyue 21909307
SELECT b.BoatID,
       b.LastServiceDate AS `Last Service Date`,
       c.Classification,
       c.Size,
       b.ManufacturerID
FROM Boat AS b
JOIN BoatCategory AS c ON c.CategoryID = b.CategoryID
WHERE b.PurchaseDate <= '2020-12-01'
  AND (b.SaleDate IS NULL OR b.SaleDate > '2020-12-01')
  AND (b.LastServiceDate IS NULL OR b.LastServiceDate < '2020-10-01')
ORDER BY b.LastServiceDate, b.BoatID;

-- Q1h Zhengyu Shi 21909284
SELECT BoatID, Classification, Size, ManufacturerID, PurchasePrice,
       PurchaseDate AS `Boat Purchase Date`
FROM Boat
JOIN BoatCategory ON Boat.CategoryID = BoatCategory.CategoryID
WHERE PurchaseDate < '2015-11-12'
  AND (SaleDate IS NULL OR SaleDate > '2025-11-12')
ORDER BY PurchaseDate, BoatID;

-- ---------------------------------------------------------------------
--  Q2a  |  Section 2  |  Normal maintenance services
--         completed in 2020
--  Student: Lang Qin     MMU ID: 21909449     Group: 8
-- ---------------------------------------------------------------------
SELECT
    CONCAT(m.JobID, ' ', m.ActionTaken)
        AS `Maintenance ID and Action`,
    m.ActionDate AS `Maintenance Date`
FROM MaintenanceJob AS m
WHERE m.JobType = 'Service'
  AND m.ActionDate >= '2020-01-01'
  AND m.ActionDate < '2021-01-01'
ORDER BY m.ActionDate, m.JobID;

-- Q2b Zhengyu Shi 21909284
SELECT CONCAT(BoatID, ' ', Model) AS `Boat ID and Model`,
       PurchasePrice
FROM Boat
WHERE LOWER(Model) LIKE '%blaster%'
   OR LOWER(Model) LIKE '%turbo%'
ORDER BY BoatID;

-- ---------------------------------------------------------------------
--  Q2c  |  Section 2  |  All reservations for sailboats in October 2020
--  Student: Chen Liyang      MMU ID: 21909308     Group: 8
-- ---------------------------------------------------------------------
SELECT CONCAT(r.ReservationID, ' ', c.Classification, ' ', c.Size)
                                        AS `Reservation / Class & Size`,
       r.HireDate                       AS `Rental Date`
FROM   Reservation  AS r
JOIN   BoatCategory AS c ON c.CategoryID = r.CategoryID
WHERE  c.Classification = 'Sailboat'
  AND  r.HireDate >= '2020-10-01'
  AND  r.HireDate <  '2020-11-01'
ORDER  BY r.HireDate, r.ReservationID;

-- Q2D Zhehao Li 21909423
-- Propeller-related maintenance during January-March 2015.
SELECT
    mj.BoatID AS `Boat ID`,
    CONCAT(mj.JobID, ' ', mj.ActionTaken) AS `Maintenance ID and Action`,
    mj.ActionDate AS `Maintenance Date`
FROM MaintenanceJob AS mj
WHERE mj.ActionDate BETWEEN '2015-01-01' AND '2015-03-31'
  AND LOWER(CONCAT(COALESCE(mj.FaultDetails, ''), ' ', COALESCE(mj.ActionTaken, ''))) LIKE '%propeller%'
ORDER BY mj.ActionDate, mj.JobID;

-- Q2e | Author: Junwei Hu | MMU ID: 21909294
SELECT
    CustomerID,
    CONCAT(FirstName, ' ', LastName) AS `Customer Name`
FROM Customer
WHERE LastName LIKE 'T%' OR LastName LIKE 'A%'
ORDER BY LastName, FirstName, CustomerID;

-- Q2f
-- Q2f Zhao-Kaiyue 21909307
SELECT COUNT(DISTINCT BoatID) AS `Number of Boats Being Repaired`
FROM MaintenanceJob
WHERE JobType = 'Repair'
  AND COALESCE(StartDate, ActionDate) <= '2019-07-08'
  AND (ActionDate IS NULL OR ActionDate >= '2019-07-08');

-- ---------------------------------------------------------------------
--  Q3a  |  Section 3  |  Number of unpaid rentals prior to
--         22/10/2020
--  Student: Lang Qin     MMU ID: 21909449     Group: 8
-- ---------------------------------------------------------------------
SELECT
    COUNT(*) AS `Unpaid Rentals Before 22/10/2020`
FROM Rental AS rent
INNER JOIN Reservation AS res
    ON res.ReservationID = rent.ReservationID
   AND res.CustomerID = rent.CustomerID
WHERE rent.RentDate < '2020-10-22'
  AND res.AmountPrepaid = 0
  AND rent.AmountPaidOnHire = 0;

-- ---------------------------------------------------------------------
--  Q3b  |  Section 3  |  Average price paid for a rental in 2020 (2 d.p.)
--  Student: Chen Liyang     MMU ID: 21909308     Group: 8
-- ---------------------------------------------------------------------
SELECT ROUND(AVG(COALESCE(res.AmountPrepaid, 0) + r.AmountPaidOnHire), 2)
                                        AS `Average Price Paid 2020`
FROM   Rental AS r
LEFT   JOIN Reservation AS res ON res.ReservationID = r.ReservationID
WHERE  r.RentDate >= '2020-01-01'
  AND  r.RentDate <  '2021-01-01'
  AND  (COALESCE(res.AmountPrepaid, 0) + r.AmountPaidOnHire) > 0;

-- Q3c | Author: Junwei Hu | MMU ID: 21909294
SELECT
    COUNT(*) AS `October Reservations`,
    ROUND(COUNT(*) * 7.0 / DAY(LAST_DAY('2020-10-01')), 2)
        AS `Average Reservations Per Week`
FROM Reservation
WHERE HireDate >= '2020-10-01'
  AND HireDate < '2020-11-01';

-- Q3d Zhengyu Shi 21909284
SELECT COUNT(*) AS NumberOfReservations
FROM Reservation
JOIN BoatCategory
  ON Reservation.CategoryID = BoatCategory.CategoryID
WHERE BoatCategory.Classification = 'Motorboat'
  AND Reservation.HireDate >= '2019-01-01'
  AND Reservation.HireDate < '2020-01-01';

-- Q3E Zhehao Li 21909423
-- Count pump-related maintenance completed by the end of October 2015.
SELECT
    COUNT(*) AS `Number of Pump Maintenance Jobs`
FROM MaintenanceJob AS mj
WHERE mj.ActionDate >= '2015-01-01'
  AND mj.ActionDate < '2015-11-01'
  AND (
      LOWER(COALESCE(mj.FaultDetails, '')) LIKE '%pump%'
      OR LOWER(COALESCE(mj.ActionTaken, '')) LIKE '%pump%'
  );

-- Q3e
-- Q3e Zhao-Kaiyue 21909307
SELECT m.JobID,
       m.BoatID,
       b.Model,
       m.JobType,
       m.FaultDate,
       m.ActionDate,
       m.ActionTaken
FROM MaintenanceJob m
JOIN Boat b ON b.BoatID = m.BoatID
WHERE m.ActionDate >= '2015-01-01'
  AND m.ActionDate < '2015-11-01'
  AND (
      LOWER(COALESCE(m.FaultDetails, '')) LIKE '%pump%'
      OR LOWER(COALESCE(m.ActionTaken, '')) LIKE '%pump%'
  )
ORDER BY m.ActionDate, m.JobID;

-- Q3e (summary count)
-- Q3e count Zhao-Kaiyue 21909307
SELECT COUNT(*) AS PumpJobs
FROM MaintenanceJob m
WHERE m.ActionDate >= '2015-01-01'
  AND m.ActionDate < '2015-11-01'
  AND (
      LOWER(COALESCE(m.FaultDetails, '')) LIKE '%pump%'
      OR LOWER(COALESCE(m.ActionTaken, '')) LIKE '%pump%'
  );

-- Q4a
-- Q4a Zhao-Kaiyue 21909307
SELECT c.Classification,
       c.Size,
       COUNT(r.RentalID) AS `Number of completed Boat Hires`
FROM BoatCategory AS c
LEFT JOIN Boat AS b ON b.CategoryID = c.CategoryID
LEFT JOIN Rental AS r
    ON r.BoatID = b.BoatID
   AND r.RentDate >= '2020-10-01'
   AND r.RentDate < '2020-11-01'
GROUP BY c.Classification, c.Size
ORDER BY COUNT(r.RentalID) DESC, c.Classification, c.Size;

-- ---------------------------------------------------------------------
--  Q4b  |  Section 4  |  Class and size combinations most and least popular
--         for reservations in 2020, most popular first
--  Student: Chen Liyang      MMU ID: 21909308     Group: 8
-- ---------------------------------------------------------------------
SELECT c.Classification                 AS `Class`,
       c.Size                           AS `Size`,
       COUNT(*)                         AS `Number of Reservations`
FROM   Reservation  AS r
JOIN   BoatCategory AS c ON c.CategoryID = r.CategoryID
WHERE  r.HireDate >= '2020-01-01'
  AND  r.HireDate <  '2021-01-01'
GROUP  BY c.CategoryID, c.Classification, c.Size
ORDER  BY COUNT(*) DESC, c.Classification, c.Size;

-- ---------------------------------------------------------------------
--  Q4c  |  Section 4  |  Most and least common hire periods
--         for reservations since 2018
--  Student: Lang Qin     MMU ID: 21909449     Group: 8
-- ---------------------------------------------------------------------
SELECT
    r.HireDays AS `Hire Period Length`,
    COUNT(*) AS `Reservation Count`
FROM Reservation AS r
WHERE r.HireDate >= '2018-01-01'
GROUP BY r.HireDays
ORDER BY `Reservation Count` DESC, r.HireDays;

-- Q4D Zhehao Li 21909423
-- Most popular hire prices for completed (picked-up) rentals, most common first.
SELECT
    r.HireCharge AS `Rental Price`,
    COUNT(*) AS `Number of Completed Rentals`
FROM Rental AS r
GROUP BY r.HireCharge
ORDER BY COUNT(*) DESC, r.HireCharge ASC;

-- Q4e | Authors: Junwei Hu (21909294)
WITH StockByCategory AS (
    SELECT
        bc.Classification,
        bc.Size,
        COUNT(*) AS BoatsInStock
    FROM Boat AS b
    JOIN BoatCategory AS bc ON bc.CategoryID = b.CategoryID
    WHERE b.SaleDate IS NULL
    GROUP BY bc.Classification, bc.Size
)
SELECT Classification, Size, BoatsInStock
FROM StockByCategory
WHERE BoatsInStock = (SELECT MAX(BoatsInStock) FROM StockByCategory)
ORDER BY Classification, Size;

-- Q4e Zhengyu Shi 21909284
WITH StockByCategory AS (
    SELECT Classification, Size, COUNT(*) AS NumberOfBoats
    FROM Boat
    JOIN BoatCategory ON Boat.CategoryID = BoatCategory.CategoryID
    WHERE SaleDate IS NULL
    GROUP BY Classification, Size
)
SELECT Classification, Size, NumberOfBoats
FROM StockByCategory
WHERE NumberOfBoats = (SELECT MAX(NumberOfBoats) FROM StockByCategory)
ORDER BY Classification, Size;

-- ---------------------------------------------------------------------
--  Q5a  |  Section 5  |  Unpaid picked-up rentals with
--         customer and boat details
--  Student: Lang Qin     MMU ID: 21909449     Group: 8
-- ---------------------------------------------------------------------
SELECT
    res.ReservationID AS `Reservation ID`,
    DATE_FORMAT(rent.RentDate, '%d/%m/%Y') AS `Rental Date`,
    category.Classification AS `Boat Class`,
    category.Size AS `Boat Size`,
    rent.HireCharge AS `Rental Price`,
    cust.CustomerID AS `Customer Number`,
    cust.FirstName AS `Customer First Name`,
    cust.LastName AS `Customer Last Name`
FROM Rental AS rent
INNER JOIN Reservation AS res
    ON res.ReservationID = rent.ReservationID
   AND res.CustomerID = rent.CustomerID
INNER JOIN BoatCategory AS category
    ON category.CategoryID = res.CategoryID
INNER JOIN Customer AS cust
    ON cust.CustomerID = rent.CustomerID
WHERE res.AmountPrepaid = 0
  AND rent.AmountPaidOnHire = 0
ORDER BY rent.RentDate, res.ReservationID;

-- Q5b
-- Q5b Zhao-Kaiyue 21909307
SELECT
    b.BoatID,
    bc.Classification,
    bc.Size,
    b.Model
FROM Boat AS b
JOIN BoatCategory AS bc
    ON bc.CategoryID = b.CategoryID
WHERE NOT EXISTS (
    SELECT 1
    FROM Rental AS r
    WHERE r.BoatID = b.BoatID
)
ORDER BY b.BoatID;

-- Q5c Zhengyu Shi 21909284
SELECT BoatID, Classification, Size, Model, Name AS Manufacturer
FROM Boat
JOIN BoatCategory ON Boat.CategoryID = BoatCategory.CategoryID
JOIN Supplier ON Boat.ManufacturerID = Supplier.SupplierID
ORDER BY BoatID;

-- Q5D Zhehao Li 21909423
-- Boats with no maintenance history. LastServiceDate is deliberately ignored.
SELECT
    b.BoatID AS `Boat ID`,
    bc.Classification AS `Class`,
    bc.Size,
    b.Model
FROM Boat AS b
JOIN BoatCategory AS bc
    ON bc.CategoryID = b.CategoryID
WHERE NOT EXISTS (
    SELECT 1
    FROM MaintenanceJob AS mj
    WHERE mj.BoatID = b.BoatID
)
ORDER BY b.BoatID;

-- ---------------------------------------------------------------------
--  Q5e  |  Section 5  |  Details of the reservations for 20/10/2020
--  Student: Chen Liyang      MMU ID: 21909308     Group: 8
-- ---------------------------------------------------------------------
SELECT CONCAT(c.Classification, ' ', c.Size)
                                        AS `Class & Size`,
       r.HireDays                       AS `Reservation Period (days)`,
       r.CustomerID                     AS `Customer ID`,
       CONCAT(cu.FirstName, ' ', cu.LastName)
                                        AS `Customer Name`
FROM   Reservation  AS r
JOIN   BoatCategory AS c  ON c.CategoryID  = r.CategoryID
JOIN   Customer     AS cu ON cu.CustomerID = r.CustomerID
WHERE  r.HireDate = '2020-10-20'
ORDER  BY c.Classification ASC, c.Size ASC;

-- Q5f | Author: Junwei Hu | MMU ID: 21909294
SELECT
    r.BoatID,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`,
    c.Email,
    r.RentDate,
    bc.Classification,
    bc.Size
FROM Rental AS r
JOIN Customer AS c ON c.CustomerID = r.CustomerID
JOIN Boat AS b ON b.BoatID = r.BoatID
JOIN BoatCategory AS bc ON bc.CategoryID = b.CategoryID
WHERE r.ActualBackDate IS NULL
ORDER BY r.RentDate, r.RentalID;

-- Q6a | Author: Junwei Hu | MMU ID: 21909294
SELECT
    r.BoatID,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`,
    c.Email,
    r.RentDate,
    bc.Classification,
    bc.Size,
    b.Model
FROM Rental AS r
JOIN Customer AS c ON c.CustomerID = r.CustomerID
JOIN Boat AS b ON b.BoatID = r.BoatID
JOIN BoatCategory AS bc ON bc.CategoryID = b.CategoryID
WHERE r.ActualBackDate IS NULL
ORDER BY r.RentDate, r.RentalID;

-- Q6B Zhehao Li 21909423
-- Customers with rentals longer than one day, for the promotional email.
SELECT
    r.ReservationID AS `Reservation ID`,
    CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`,
    c.Email,
    r.RentDate AS `Rental Date`,
    b.Model AS `Boat Model`,
    CONCAT(bc.Classification, ' - ', bc.Size) AS `Class + Size`,
    r.HireDays AS `Days`
FROM Rental AS r
JOIN Customer AS c
    ON c.CustomerID = r.CustomerID
JOIN Boat AS b
    ON b.BoatID = r.BoatID
JOIN BoatCategory AS bc
    ON bc.CategoryID = b.CategoryID
WHERE r.HireDays > 1
ORDER BY c.LastName, c.FirstName, r.RentDate, r.ReservationID;

-- Q6c
-- Q6c Zhao-Kaiyue 21909307
SELECT
    bc.Classification,
    bc.Size,
    COUNT(*) AS `Number of Maintenance Jobs`
FROM MaintenanceJob AS m
JOIN Boat AS b
    ON b.BoatID = m.BoatID
JOIN BoatCategory AS bc
    ON bc.CategoryID = b.CategoryID
WHERE m.ActionDate >= '2015-01-01'
  AND m.ActionDate < '2021-01-01'
  AND m.JobType = 'Repair'
GROUP BY bc.Classification, bc.Size
ORDER BY COUNT(*) DESC, bc.Classification, bc.Size;

-- Q6d Zhengyu Shi 21909284
SELECT Size, COUNT(*) AS NumberOfJobs
FROM MaintenanceJob
JOIN Boat ON MaintenanceJob.BoatID = Boat.BoatID
JOIN BoatCategory ON Boat.CategoryID = BoatCategory.CategoryID
WHERE Classification = 'Sailboat'
  AND ActionDate >= '2015-01-01'
GROUP BY Size
ORDER BY NumberOfJobs DESC;

-- ---------------------------------------------------------------------
--  Q6e  |  Section 6  |  Reservations for a boat model containing
--         "Blaster" made by a customer whose first name starts with T
--  Student: Chen Liyang      MMU ID: 21909308     Group: 8
-- ---------------------------------------------------------------------
SELECT r.ReservationID                  AS `Reservation ID`,
       cu.FirstName                     AS `First Name`,
       cu.LastName                      AS `Last Name`,
       cu.Phone                         AS `Telephone`,
       b.Model                          AS `Boat Model`
FROM   Reservation AS r
JOIN   Customer    AS cu ON cu.CustomerID = r.CustomerID
JOIN   Rental      AS t  ON t.ReservationID = r.ReservationID
JOIN   Boat        AS b  ON b.BoatID = t.BoatID
WHERE  b.Model LIKE '%Blaster%'
  AND  cu.FirstName LIKE 'T%'
ORDER  BY r.ReservationID;

-- ---------------------------------------------------------------------
--  Q6e  |  Section 6  |  Reservations for a boat model
--         containing Blaster, customer first name starts with T
--  Shared with B
--  D contribution: joins Reservation, Rental, Customer and Boat;
--                  filters Boat.Model
--  B contribution: customer first-name filter and output fields
--  Student: Lang Qin     MMU ID: 21909449     Group: 8
-- ---------------------------------------------------------------------
SELECT
    res.ReservationID AS `Reservation ID`,
    cust.FirstName AS `Customer First Name`,
    cust.LastName AS `Customer Last Name`,
    cust.Phone AS `Customer Telephone`,
    boat.Model AS `Boat Model`
FROM Reservation AS res
INNER JOIN Customer AS cust
    ON cust.CustomerID = res.CustomerID
INNER JOIN Rental AS rent
    ON rent.ReservationID = res.ReservationID
   AND rent.CustomerID = res.CustomerID
INNER JOIN Boat AS boat
    ON boat.BoatID = rent.BoatID
WHERE cust.FirstName LIKE 'T%'
  AND boat.Model LIKE '%Blaster%'
ORDER BY res.ReservationID;

-- ---------------------------------------------------------------------
--  Q7a  |  Section 7  |  Percentage of picked-up reservations
--         that were not paid for, to 2 decimal places
--  Student: Lang Qin     MMU ID: 21909449     Group: 8
-- ---------------------------------------------------------------------
SELECT
    ROUND(
        100.0 * (
            SELECT COUNT(*)
            FROM Reservation AS res
            INNER JOIN Rental AS rent
                ON rent.ReservationID = res.ReservationID
               AND rent.CustomerID = res.CustomerID
            WHERE res.AmountPrepaid = 0
              AND rent.AmountPaidOnHire = 0
        ) / NULLIF((
            SELECT COUNT(DISTINCT rent2.ReservationID)
            FROM Rental AS rent2
            WHERE rent2.ReservationID IS NOT NULL
        ), 0),
        2
    ) AS `Unpaid Reservation Percentage`;

-- ---------------------------------------------------------------------
--  Q7b  |  Section 7  |  Percentage of reservations that were never picked
--         up (never converted into a rental), to 2 decimal places
--  Student: Chen Liyang     MMU ID: 21909308     Group: 8
-- ---------------------------------------------------------------------
SELECT ROUND(100.0 * SUM(CASE WHEN t.RentalID IS NULL THEN 1 ELSE 0 END)
             / COUNT(*), 2)             AS `% Never Picked Up`
FROM   Reservation AS r
LEFT   JOIN Rental AS t ON t.ReservationID = r.ReservationID;

-- ---------------------------------------------------------------------
--  Q7c  |  Section 7  |  Customers with rentals from
--         20-25/10/2020 and unpaid rentals before 2020
--  Student: Lang Qin     MMU ID: 21909449     Group: 8
-- ---------------------------------------------------------------------
SELECT
    current_res.ReservationID AS `Reservation ID`,
    current_res.CustomerID AS `Customer ID`,
    DATE_FORMAT(current_rent.RentDate, '%d/%m/%Y')
        AS `Rental Date`
FROM Rental AS current_rent
INNER JOIN Reservation AS current_res
    ON current_res.ReservationID = current_rent.ReservationID
   AND current_res.CustomerID = current_rent.CustomerID
WHERE current_rent.RentDate
    BETWEEN '2020-10-20' AND '2020-10-25'
  AND current_res.CustomerID IN (
      SELECT old_res.CustomerID
      FROM Rental AS old_rent
      INNER JOIN Reservation AS old_res
          ON old_res.ReservationID = old_rent.ReservationID
         AND old_res.CustomerID = old_rent.CustomerID
      WHERE old_rent.RentDate < '2020-01-01'
        AND old_res.AmountPrepaid = 0
        AND old_rent.AmountPaidOnHire = 0
  )
ORDER BY current_res.CustomerID,
         current_rent.RentDate,
         current_res.ReservationID;

-- Q7d
-- Q7d Zhao-Kaiyue 21909307
SELECT DISTINCT
    b.BoatID,
    bc.Classification,
    bc.Size,
    b.Model
FROM Boat AS b
JOIN BoatCategory AS bc
    ON bc.CategoryID = b.CategoryID
WHERE NOT EXISTS (
    SELECT 1
    FROM MaintenanceJob AS m
    WHERE m.BoatID = b.BoatID
      AND m.JobType = 'Service'
      AND m.ActionDate >= '2018-01-01'
);

-- Q7e | Author: Junwei Hu | MMU ID: 21909294
SELECT
    r.ReservationID,
    c.CustomerID,
    c.FirstName,
    c.LastName,
    c.Phone,
    r.RentDate
FROM Rental AS r
JOIN Customer AS c ON c.CustomerID = r.CustomerID
WHERE r.ReservationID IS NOT NULL
  AND r.RentDate BETWEEN '2020-10-20' AND '2020-10-25'
  AND EXISTS (
      SELECT 1
      FROM Rental AS earlier
      WHERE earlier.CustomerID = r.CustomerID
        AND earlier.RentDate < '2020-10-20'
        AND earlier.DueBackDate < '2020-10-20'
        AND earlier.ActualBackDate IS NULL
  )
ORDER BY c.CustomerID, r.RentDate, r.ReservationID;

-- Q7f Zhengyu Shi 21909284
SELECT
    (
        SELECT COUNT(*)
        FROM Boat
        JOIN BoatCategory ON Boat.CategoryID = BoatCategory.CategoryID
        WHERE Classification = 'Motorboat'
          AND Size = 'Standard'
          AND PurchaseDate <= '2020-10-20'
          AND (SaleDate IS NULL OR SaleDate > '2020-10-20')
    ) AS Stock,
    (
        SELECT COUNT(*)
        FROM Reservation
        JOIN BoatCategory ON Reservation.CategoryID = BoatCategory.CategoryID
        WHERE Classification = 'Motorboat'
          AND Size = 'Standard'
          AND HireDate <= '2020-10-20'
          AND DATEDIFF('2020-10-20', HireDate) < HireDays
    ) AS Booked,
    (
        SELECT COUNT(DISTINCT Boat.BoatID)
        FROM MaintenanceJob
        JOIN Boat ON MaintenanceJob.BoatID = Boat.BoatID
        JOIN BoatCategory ON Boat.CategoryID = BoatCategory.CategoryID
        WHERE Classification = 'Motorboat'
          AND Size = 'Standard'
          AND PurchaseDate <= '2020-10-20'
          AND (SaleDate IS NULL OR SaleDate > '2020-10-20')
          AND StartDate <= '2020-10-20'
          AND (ActionDate IS NULL OR ActionDate >= '2020-10-20')
    ) AS `Under Maintenance`;

-- Q7G Zhehao Li 21909423
-- Large sailboats available on 20/10/2020 after excluding stock that is
-- sold, reserved for an overlapping period, or under maintenance.
WITH LargeSailboatStock AS (
    SELECT COUNT(*) AS StockCount
    FROM Boat AS b
    JOIN BoatCategory AS bc
        ON bc.CategoryID = b.CategoryID
    WHERE bc.Classification = 'Sailboat'
      AND bc.Size = 'Large'
      AND b.PurchaseDate <= '2020-10-20'
      AND (b.SaleDate IS NULL OR b.SaleDate > '2020-10-20')
),
LargeSailboatBookings AS (
    SELECT COUNT(*) AS BookedCount
    FROM Reservation AS r
    JOIN BoatCategory AS bc
        ON bc.CategoryID = r.CategoryID
    WHERE bc.Classification = 'Sailboat'
      AND bc.Size = 'Large'
      AND r.HireDate <= '2020-10-20'
      AND DATE_ADD(r.HireDate, INTERVAL CEIL(r.HireDays) DAY) > '2020-10-20'
),
LargeSailboatMaintenance AS (
    SELECT COUNT(DISTINCT mj.BoatID) AS UnderMaintenanceCount
    FROM MaintenanceJob AS mj
    JOIN Boat AS b
        ON b.BoatID = mj.BoatID
    JOIN BoatCategory AS bc
        ON bc.CategoryID = b.CategoryID
    WHERE bc.Classification = 'Sailboat'
      AND bc.Size = 'Large'
      AND b.PurchaseDate <= '2020-10-20'
      AND (b.SaleDate IS NULL OR b.SaleDate > '2020-10-20')
      AND mj.StartDate <= '2020-10-20'
      AND (mj.ActionDate IS NULL OR mj.ActionDate >= '2020-10-20')
)
SELECT
    GREATEST(
        s.StockCount - bk.BookedCount - m.UnderMaintenanceCount,
        0
    ) AS `Available Large Sailboats`
FROM LargeSailboatStock AS s
CROSS JOIN LargeSailboatBookings AS bk
CROSS JOIN LargeSailboatMaintenance AS m;
