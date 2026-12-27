Q1. Solve ten questions such as products with a return rate above 10 percent, customers with returns but no refund, stores with highest refund value and employees with their managers.
CREATE DATABASE RetailReturnsDB;
USE RetailReturnsDB;

CREATE TABLE Stores (
    StoreID INT PRIMARY KEY,
    StoreName VARCHAR(50),
    Region VARCHAR(50)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(50),
    Price DECIMAL(10,2)
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(50),
    ManagerID INT,
    FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID)
);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    StoreID INT,
    CustomerID INT,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (StoreID) REFERENCES Stores(StoreID),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

CREATE TABLE Returns (
    ReturnID INT PRIMARY KEY,
    SaleID INT,
    ProductID INT,
    CustomerID INT,
    StoreID INT,
    ReturnQuantity INT,
    ReturnDate DATE,
    FOREIGN KEY (SaleID) REFERENCES Sales(SaleID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (StoreID) REFERENCES Stores(StoreID)
);

CREATE TABLE Refunds (
    RefundID INT PRIMARY KEY,
    ReturnID INT,
    RefundAmount DECIMAL(10,2),
    RefundDate DATE,
    FOREIGN KEY (ReturnID) REFERENCES Returns(ReturnID)
);

INSERT INTO Stores VALUES
(1, 'Chennai Store', 'South'),
(2, 'Salem Store', 'South'),
(3, 'Bangalore Store', 'South'),
(4, 'Mumbai Store', 'West'),
(5, 'Pune Store', 'West');

INSERT INTO Customers VALUES
(101, 'Arun'),
(102, 'Bala'),
(103, 'Kumar'),
(104, 'Ravi'),
(105, 'Vijay');

INSERT INTO Products VALUES
(201, 'Laptop', 50000),
(202, 'Mobile', 20000),
(203, 'Keyboard', 1000),
(204, 'Mouse', 500),
(205, 'Monitor', 12000);

INSERT INTO Employees VALUES
(1, 'Manager A', NULL),
(2, 'Manager B', 1),
(3, 'Employee C', 1),
(4, 'Employee D', 2);

INSERT INTO Sales VALUES
(1001, 1, 101, 201, 10, '2026-12-01'),
(1002, 1, 102, 202, 20, '2026-12-02'),
(1003, 2, 103, 203, 50, '2026-12-03'),
(1004, 2, 101, 204, 30, '2026-12-04'),
(1005, 3, 104, 201, 15, '2026-12-05'),
(1006, 3, 105, 205, 10, '2026-12-06'),
(1007, 4, 102, 202, 25, '2026-12-07'),
(1008, 5, 103, 203, 40, '2026-12-08');

INSERT INTO Returns VALUES
(1, 1001, 201, 101, 1, 2, '2026-12-10'),
(2, 1002, 202, 102, 1, 3, '2026-12-11'),
(3, 1003, 203, 103, 2, 8, '2026-12-12'),
(4, 1004, 204, 101, 2, 2, '2026-12-13'),
(5, 1005, 201, 104, 3, 3, '2026-12-14'),
(6, 1007, 202, 102, 4, 5, '2026-12-15');

INSERT INTO Refunds VALUES
(1, 1, 100000, '2026-12-11'),
(2, 2, 60000, '2026-12-12'),
(3, 3, 8000, '2026-12-13'),
(4, 5, 150000, '2026-12-15');

-- Q1(a). Find products with a return rate above 10%.

SELECT
    p.ProductID,
    p.ProductName,
    SUM(s.Quantity) AS TotalSold,
    COALESCE(SUM(r.ReturnQuantity), 0) AS TotalReturned,
    (COALESCE(SUM(r.ReturnQuantity), 0) * 100.0
        / SUM(s.Quantity)) AS ReturnRate
FROM Products p
INNER JOIN Sales s
ON p.ProductID = s.ProductID
LEFT JOIN Returns r
ON s.SaleID = r.SaleID
GROUP BY p.ProductID, p.ProductName
HAVING ReturnRate > 10;

-- Q1(b). Find customers with returns but no refund.

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
INNER JOIN Returns r
ON c.CustomerID = r.CustomerID
LEFT JOIN Refunds rf
ON r.ReturnID = rf.ReturnID
WHERE rf.RefundID IS NULL;

-- Q1(c). Find stores with the highest refund value.

SELECT
    s.StoreID,
    s.StoreName,
    SUM(rf.RefundAmount) AS TotalRefund
FROM Stores s
INNER JOIN Returns r
ON s.StoreID = r.StoreID
INNER JOIN Refunds rf
ON r.ReturnID = rf.ReturnID
GROUP BY s.StoreID, s.StoreName
HAVING SUM(rf.RefundAmount) = (
    SELECT MAX(StoreRefund)
    FROM (
        SELECT SUM(rf2.RefundAmount) AS StoreRefund
        FROM Returns r2
        INNER JOIN Refunds rf2
        ON r2.ReturnID = rf2.ReturnID
        GROUP BY r2.StoreID
    ) AS RefundTotals
);

-- Q1(d). Display employees with their managers using SELF JOIN.

SELECT
    e.EmployeeName AS Employee,
    m.EmployeeName AS Manager
FROM Employees e
LEFT JOIN Employees m
ON e.ManagerID = m.EmployeeID;

-- Q1(e). Find total sales quantity for each product.

SELECT
    p.ProductID,
    p.ProductName,
    SUM(s.Quantity) AS TotalSold
FROM Products p
INNER JOIN Sales s
ON p.ProductID = s.ProductID
GROUP BY p.ProductID, p.ProductName;

-- Q1(f). Find total returns for each store.

SELECT
    st.StoreID,
    st.StoreName,
    COALESCE(SUM(r.ReturnQuantity), 0) AS TotalReturns
FROM Stores st
LEFT JOIN Returns r
ON st.StoreID = r.StoreID
GROUP BY st.StoreID, st.StoreName;

-- Q1(g). Find customers who have never returned products.

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
LEFT JOIN Returns r
ON c.CustomerID = r.CustomerID
WHERE r.ReturnID IS NULL;

-- Q1(h). Display return details with customer and product names.

SELECT
    r.ReturnID,
    c.CustomerName,
    p.ProductName,
    r.ReturnQuantity,
    r.ReturnDate
FROM Returns r
INNER JOIN Customers c
ON r.CustomerID = c.CustomerID
INNER JOIN Products p
ON r.ProductID = p.ProductID;

-- Q1(i). Find total refund amount for each region.

SELECT
    s.Region,
    SUM(rf.RefundAmount) AS TotalRefund
FROM Stores s
INNER JOIN Returns r
ON s.StoreID = r.StoreID
INNER JOIN Refunds rf
ON r.ReturnID = rf.ReturnID
GROUP BY s.Region;

-- Q1(j). Display all stores and their refund details.

SELECT
    s.StoreID,
    s.StoreName,
    r.ReturnID,
    rf.RefundAmount
FROM Stores s
LEFT JOIN Returns r
ON s.StoreID = r.StoreID
LEFT JOIN Refunds rf
ON r.ReturnID = rf.ReturnID;


Q2. Demonstrate the NULL pitfall with NOT IN and correct it with NOT EXISTS.
-- NOT IN: Demonstrate NULL problem.

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE c.CustomerID NOT IN (
    SELECT CustomerID
    FROM Returns
    UNION
    SELECT NULL
);

-- NOT EXISTS: Correct approach.

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Returns r
    WHERE r.CustomerID = c.CustomerID
);


Difference:
- NOT IN can return no rows when its subquery contains NULL.
- NOT EXISTS checks matching records individually.
- NOT EXISTS avoids the NULL comparison problem.
Result: NOT EXISTS correctly displays customers who have never returned any product.
Q3. Use ANY and ALL to compare each store's refund with the refunds of the other stores in its region.
-- ANY: Find stores whose refund is greater than
-- at least one other store in the same region.

SELECT
    s.StoreID,
    s.StoreName,
    SUM(rf.RefundAmount) AS TotalRefund
FROM Stores s
INNER JOIN Returns r
ON s.StoreID = r.StoreID
INNER JOIN Refunds rf
ON r.ReturnID = rf.ReturnID
GROUP BY s.StoreID, s.StoreName, s.Region
HAVING SUM(rf.RefundAmount) > ANY (
    SELECT SUM(rf2.RefundAmount)
    FROM Stores s2
    INNER JOIN Returns r2
    ON s2.StoreID = r2.StoreID
    INNER JOIN Refunds rf2
    ON r2.ReturnID = rf2.ReturnID
    WHERE s2.Region = s.Region
    AND s2.StoreID <> s.StoreID
    GROUP BY s2.StoreID
);

-- ALL: Find stores whose refund is greater than
-- every other store in the same region.

SELECT
    s.StoreID,
    s.StoreName,
    SUM(rf.RefundAmount) AS TotalRefund
FROM Stores s
INNER JOIN Returns r
ON s.StoreID = r.StoreID
INNER JOIN Refunds rf
ON r.ReturnID = rf.ReturnID
GROUP BY s.StoreID, s.StoreName, s.Region
HAVING SUM(rf.RefundAmount) > ALL (
    SELECT SUM(rf2.RefundAmount)
    FROM Stores s2
    INNER JOIN Returns r2
    ON s2.StoreID = r2.StoreID
    INNER JOIN Refunds rf2
    ON r2.ReturnID = rf2.ReturnID
    WHERE s2.Region = s.Region
    AND s2.StoreID <> s.StoreID
    GROUP BY s2.StoreID
);


Difference:
ANY	ALL
Greater than at least one value.	Greater than every value.
Checks one or more matching values.	Checks all matching values.
Returns comparatively more matching rows.	Returns only rows exceeding every comparison value.
Result: Both queries compare store refund amounts within the same region.
Q4. Write two nested subqueries and include the execution results.
-- Nested Subquery 1:
-- Find products whose price is greater than
-- the average product price.

SELECT
    ProductID,
    ProductName,
    Price
FROM Products
WHERE Price > (
    SELECT AVG(Price)
    FROM Products
);

-- Nested Subquery 2:
-- Find customers whose total refund value
-- is greater than the average customer refund.

SELECT
    c.CustomerID,
    c.CustomerName,
    SUM(rf.RefundAmount) AS TotalRefund
FROM Customers c
INNER JOIN Returns r
ON c.CustomerID = r.CustomerID
INNER JOIN Refunds rf
ON r.ReturnID = rf.ReturnID
GROUP BY c.CustomerID, c.CustomerName
HAVING SUM(rf.RefundAmount) > (
    SELECT AVG(CustomerRefund)
    FROM (
        SELECT
            SUM(rf2.RefundAmount) AS CustomerRefund
        FROM Returns r2
        INNER JOIN Refunds rf2
        ON r2.ReturnID = rf2.ReturnID
        GROUP BY r2.CustomerID
    ) AS AverageRefund
);


Expected Results:
- Query 1: Displays products whose price is above the average product price.
- Query 2: Displays customers whose total refund is above the average refund per customer.
Q5. Explain how each of the ten solutions would change if the data volume grew a hundred times.
Query	Optimization
Q1(a)	Add indexes on ProductID in Sales and Returns.
Q1(b)	Add indexes on CustomerID and ReturnID.
Q1(c)	Index StoreID and ReturnID.
Q1(d)	Index ManagerID in Employees.
Q1(e)	Index ProductID in Sales.
Q1(f)	Index StoreID in Returns.
Q1(g)	Use NOT EXISTS with an index on CustomerID.
Q1(h)	Index CustomerID and ProductID in Returns.
Q1(i)	Index Region and StoreID for reporting.
Q1(j)	Index StoreID, ReturnID and RefundID.
