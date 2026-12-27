Q1. Solve ten business questions using INNER, LEFT, RIGHT and self joins.
CREATE DATABASE LogisticsDB;
USE LogisticsDB;

CREATE TABLE Hubs (
    HubID INT PRIMARY KEY,
    HubName VARCHAR(50)
);

CREATE TABLE Carriers (
    CarrierID INT PRIMARY KEY,
    CarrierName VARCHAR(50)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50)
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(50),
    ManagerID INT,
    FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID)
);

CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    CustomerID INT,
    CarrierID INT,
    OriginHubID INT,
    DestinationHubID INT,
    ShippingCost DECIMAL(10,2),
    ShipDate DATE,
    ExpectedDate DATE,
    DeliveredDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (CarrierID) REFERENCES Carriers(CarrierID),
    FOREIGN KEY (OriginHubID) REFERENCES Hubs(HubID),
    FOREIGN KEY (DestinationHubID) REFERENCES Hubs(HubID)
);

CREATE TABLE DeliveryEvents (
    EventID INT PRIMARY KEY,
    ShipmentID INT,
    EventStatus VARCHAR(30),
    EventDate DATE,
    FOREIGN KEY (ShipmentID) REFERENCES Shipments(ShipmentID)
);

INSERT INTO Hubs VALUES
(1, 'Chennai'),
(2, 'Salem'),
(3, 'Coimbatore'),
(4, 'Bangalore'),
(5, 'Madurai');

INSERT INTO Carriers VALUES
(1, 'BlueDart'),
(2, 'DTDC'),
(3, 'Delhivery');

INSERT INTO Customers VALUES
(101, 'Arun'),
(102, 'Bala'),
(103, 'Kumar'),
(104, 'Ravi'),
(105, 'Vijay');

INSERT INTO Employees VALUES
(1, 'Manager A', NULL),
(2, 'Manager B', 1),
(3, 'Employee C', 1),
(4, 'Employee D', 2);

INSERT INTO Shipments VALUES
(1001, 101, 1, 1, 2, 500, '2026-12-01', '2026-12-03', '2026-12-07'),
(1002, 102, 2, 2, 3, 700, '2026-12-02', '2026-12-04', '2026-12-05'),
(1003, 103, 1, 1, 4, 900, '2026-12-03', '2026-12-05', '2026-12-09'),
(1004, 104, 3, 3, 2, 400, '2026-12-04', '2026-12-06', '2026-12-06'),
(1005, 101, 2, 2, 4, 600, '2026-12-05', '2026-12-07', '2026-12-10'),
(1006, 105, 3, 4, 1, 800, '2026-12-06', '2026-12-08', '2026-12-08');

INSERT INTO DeliveryEvents VALUES
(1, 1001, 'PICKED_UP', '2026-12-01'),
(2, 1001, 'DELIVERED', '2026-12-07'),
(3, 1002, 'DELIVERED', '2026-12-05'),
(4, 1003, 'IN_TRANSIT', '2026-12-07'),
(5, 1004, 'DELIVERED', '2026-12-06'),
(6, 1005, 'DELIVERED', '2026-12-10'),
(7, 1006, 'DELIVERED', '2026-12-08');

-- Q1(a). Display shipment details with customer names.

SELECT
    s.ShipmentID,
    c.CustomerName,
    s.ShippingCost
FROM Shipments s
INNER JOIN Customers c
ON s.CustomerID = c.CustomerID;

-- Q1(b). Display shipments with carrier names.

SELECT
    s.ShipmentID,
    c.CarrierName,
    s.ShippingCost
FROM Shipments s
INNER JOIN Carriers c
ON s.CarrierID = c.CarrierID;

-- Q1(c). Find shipments delayed by more than two days.

SELECT
    s.ShipmentID,
    c.CarrierName,
    s.ExpectedDate,
    s.DeliveredDate,
    DATEDIFF(s.DeliveredDate, s.ExpectedDate) AS DelayDays
FROM Shipments s
INNER JOIN Carriers c
ON s.CarrierID = c.CarrierID
WHERE DATEDIFF(s.DeliveredDate, s.ExpectedDate) > 2;

-- Q1(d). Find hubs with no outbound shipments.

SELECT
    h.HubID,
    h.HubName
FROM Hubs h
LEFT JOIN Shipments s
ON h.HubID = s.OriginHubID
WHERE s.ShipmentID IS NULL;

-- Q1(e). Display all hubs and their outbound shipments using RIGHT JOIN.

SELECT
    h.HubName,
    s.ShipmentID
FROM Shipments s
RIGHT JOIN Hubs h
ON s.OriginHubID = h.HubID;

-- Q1(f). Display customer shipment count.

SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(s.ShipmentID) AS TotalShipments
FROM Customers c
LEFT JOIN Shipments s
ON c.CustomerID = s.CustomerID
GROUP BY c.CustomerID, c.CustomerName;

-- Q1(g). Find shipments with origin and destination hub names.

SELECT
    s.ShipmentID,
    h1.HubName AS OriginHub,
    h2.HubName AS DestinationHub
FROM Shipments s
INNER JOIN Hubs h1
ON s.OriginHubID = h1.HubID
INNER JOIN Hubs h2
ON s.DestinationHubID = h2.HubID;

-- Q1(h). Display employees with their supervisors using SELF JOIN.

SELECT
    e.EmployeeName AS Employee,
    m.EmployeeName AS Manager
FROM Employees e
LEFT JOIN Employees m
ON e.ManagerID = m.EmployeeID;

-- Q1(i). Find total shipping cost for each carrier.

SELECT
    c.CarrierName,
    SUM(s.ShippingCost) AS TotalShippingCost
FROM Carriers c
INNER JOIN Shipments s
ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID, c.CarrierName;

-- Q1(j). Display shipment delivery events with shipment details.

SELECT
    s.ShipmentID,
    d.EventStatus,
    d.EventDate
FROM Shipments s
INNER JOIN DeliveryEvents d
ON s.ShipmentID = d.ShipmentID;


Q2. Use IN, EXISTS, ANY and ALL to find customers who shipped to every hub and carriers whose average delay is above the overall average.
-- IN: Find customers who shipped to Chennai or Salem.

SELECT CustomerID, CustomerName
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Shipments
    WHERE OriginHubID IN (
        SELECT HubID
        FROM Hubs
        WHERE HubName IN ('Chennai', 'Salem')
    )
);

-- EXISTS: Find customers who shipped to every hub.

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM Shipments s
        WHERE s.CustomerID = c.CustomerID
        AND s.DestinationHubID = h.HubID
    )
);

-- ANY: Find carriers whose average delay
-- is greater than at least one carrier's average delay.

SELECT
    c.CarrierID,
    c.CarrierName,
    AVG(DATEDIFF(s.DeliveredDate, s.ExpectedDate)) AS AverageDelay
FROM Carriers c
JOIN Shipments s
ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID, c.CarrierName
HAVING AVG(DATEDIFF(s.DeliveredDate, s.ExpectedDate)) > ANY (
    SELECT AVG(DATEDIFF(DeliveredDate, ExpectedDate))
    FROM Shipments
    GROUP BY CarrierID
);

-- ALL: Find carriers whose average delay
-- is greater than every carrier's average delay.

SELECT
    c.CarrierID,
    c.CarrierName,
    AVG(DATEDIFF(s.DeliveredDate, s.ExpectedDate)) AS AverageDelay
FROM Carriers c
JOIN Shipments s
ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierID, c.CarrierName
HAVING AVG(DATEDIFF(s.DeliveredDate, s.ExpectedDate)) > ALL (
    SELECT AVG(DATEDIFF(DeliveredDate, ExpectedDate))
    FROM Shipments
    GROUP BY CarrierID
);


Q3. Rewrite two subqueries as joins and explain which form is more readable and which is faster on your data.
-- Subquery 1: Find customers who have shipments.

SELECT CustomerID, CustomerName
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Shipments
);

-- Rewritten using JOIN.

SELECT DISTINCT
    c.CustomerID,
    c.CustomerName
FROM Customers c
INNER JOIN Shipments s
ON c.CustomerID = s.CustomerID;


-- Subquery 2: Find carriers having shipments.

SELECT CarrierID, CarrierName
FROM Carriers
WHERE CarrierID IN (
    SELECT CarrierID
    FROM Shipments
);

-- Rewritten using JOIN.

SELECT DISTINCT
    c.CarrierID,
    c.CarrierName
FROM Carriers c
INNER JOIN Shipments s
ON c.CarrierID = s.CarrierID;


Comparison:
Subquery	JOIN
Easy to understand for filtering.	Easy to understand for combining tables.
Uses nested SELECT.	Uses matching conditions.
Performance depends on query and indexes.	Performance depends on query and indexes.
Result: JOIN is readable when retrieving columns from multiple tables. Both queries can have similar execution performance because MySQL's optimizer may transform them.
Q4. Write one nested subquery returning the second-highest shipping cost per hub.
SELECT
    h.HubID,
    h.HubName,
    (
        SELECT MAX(s.ShippingCost)
        FROM Shipments s
        WHERE s.OriginHubID = h.HubID
        AND s.ShippingCost < (
            SELECT MAX(s2.ShippingCost)
            FROM Shipments s2
            WHERE s2.OriginHubID = h.HubID
        )
    ) AS SecondHighestShippingCost
FROM Hubs h;


Q5. Explain why each join type was chosen for the ten questions in a short table.
Query	Join Type	Reason
Q1(a)	INNER JOIN	Matching customers and shipments.
Q1(b)	INNER JOIN	Matching carriers and shipments.
Q1(c)	INNER JOIN	Retrieve carrier details for delayed shipments.
Q1(d)	LEFT JOIN	Find hubs without outbound shipments.
Q1(e)	RIGHT JOIN	Display all hubs, including hubs without shipments.
Q1(f)	LEFT JOIN	Include customers without shipments.
Q1(g)	INNER JOIN	Match origin and destination hubs.
Q1(h)	SELF JOIN	Match employees with their managers.
Q1(i)	INNER JOIN	Calculate shipping cost by carrier.
Q1(j)	INNER JOIN	Match delivery events with shipments.
