Q1. Write a transaction that decrements stock, inserts the order and inserts the order lines; prove the rollback when stock is insufficient.
CREATE DATABASE RetailDB;
USE RetailDB;

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(50),
    Category VARCHAR(50),
    Stock INT,
    Price DECIMAL(10,2)
);

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    OrderDate DATE,
    CustomerName VARCHAR(50)
);

CREATE TABLE OrderLines (
    OrderLineID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    Price DECIMAL(10,2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

INSERT INTO Products VALUES
(101, 'Laptop', 'Electronics', 10, 50000),
(102, 'Mobile', 'Electronics', 20, 20000),
(103, 'Keyboard', 'Accessories', 15, 1000),
(104, 'Mouse', 'Accessories', 5, 500),
(105, 'Chair', 'Furniture', 8, 3000);

DELIMITER //

CREATE PROCEDURE PlaceOrder(
    IN p_ProductID INT,
    IN p_Quantity INT,
    IN p_CustomerName VARCHAR(50)
)
BEGIN
    DECLARE availableStock INT;
    DECLARE newOrderID INT;
    DECLARE productPrice DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Stock, Price
    INTO availableStock, productPrice
    FROM Products
    WHERE ProductID = p_ProductID
    FOR UPDATE;

    IF availableStock < p_Quantity OR p_Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient Stock';
    END IF;

    UPDATE Products
    SET Stock = Stock - p_Quantity
    WHERE ProductID = p_ProductID;

    INSERT INTO Orders (OrderDate, CustomerName)
    VALUES (CURDATE(), p_CustomerName);

    SET newOrderID = LAST_INSERT_ID();

    INSERT INTO OrderLines
    (OrderID, ProductID, Quantity, Price)
    VALUES
    (newOrderID, p_ProductID, p_Quantity, productPrice);

    COMMIT;
END //

DELIMITER ;

CALL PlaceOrder(101, 2, 'Arun');

SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM OrderLines;


Rollback Demonstration:
CALL PlaceOrder(104, 100, 'Bala');


Expected Output:
ERROR: Insufficient Stock


SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM OrderLines;


Result: The transaction is rolled back. Stock remains unchanged and no order or order line is inserted.
Q2. Use a correlated subquery to list products whose stock is below the average for their category.
SELECT
    ProductID,
    ProductName,
    Category,
    Stock
FROM Products p
WHERE Stock < (
    SELECT AVG(p2.Stock)
    FROM Products p2
    WHERE p2.Category = p.Category
);


Result: Displays products whose stock is below the average stock of their category.
Q3. Build a CTE-based report that ranks products by sales within each category with ROW_NUMBER and PARTITION BY and returns the top three.
WITH ProductSales AS (
    SELECT
        p.ProductID,
        p.ProductName,
        p.Category,
        COALESCE(SUM(ol.Quantity), 0) AS TotalSales
    FROM Products p
    LEFT JOIN OrderLines ol
    ON p.ProductID = ol.ProductID
    GROUP BY
        p.ProductID,
        p.ProductName,
        p.Category
),
RankedProducts AS (
    SELECT
        ProductID,
        ProductName,
        Category,
        TotalSales,

        ROW_NUMBER() OVER (
            PARTITION BY Category
            ORDER BY TotalSales DESC, ProductID
        ) AS RowNumber

    FROM ProductSales
)
SELECT
    ProductID,
    ProductName,
    Category,
    TotalSales,
    RowNumber
FROM RankedProducts
WHERE RowNumber <= 3
ORDER BY Category, RowNumber;


Q4. Use LEAD and LAG to show the month-on-month change in sales for each product.
CREATE TABLE MonthlySales (
    SalesID INT PRIMARY KEY AUTO_INCREMENT,
    ProductID INT,
    SalesMonth DATE,
    TotalSales DECIMAL(10,2)
);

INSERT INTO MonthlySales
(ProductID, SalesMonth, TotalSales)
VALUES
(101, '2026-01-01', 50000),
(101, '2026-02-01', 60000),
(101, '2026-03-01', 70000),
(102, '2026-01-01', 30000),
(102, '2026-02-01', 40000),
(102, '2026-03-01', 35000);

SELECT
    ProductID,
    SalesMonth,
    TotalSales,

    LAG(TotalSales) OVER (
        PARTITION BY ProductID
        ORDER BY SalesMonth
    ) AS PreviousMonthSales,

    LEAD(TotalSales) OVER (
        PARTITION BY ProductID
        ORDER BY SalesMonth
    ) AS NextMonthSales,

    TotalSales - LAG(TotalSales) OVER (
        PARTITION BY ProductID
        ORDER BY SalesMonth
    ) AS MonthOnMonthChange

FROM MonthlySales
ORDER BY ProductID, SalesMonth;


Q5. Explain ACID with one concrete example from this scenario for each property and show one case where a table using a non-transactional design would break it.
ACID Properties:
Property	Explanation	Retail Example
Atomicity	All operations succeed or fail together.	Stock deduction and order insertion must happen together.
Consistency	Database remains valid after a transaction.	Stock should never become negative.
Isolation	Transactions do not interfere with each other.	Two customers cannot reserve the same available stock simultaneously.
Durability	Committed changes are permanently saved.	Once an order is committed, it remains saved even after a system restart.
Non-Transactional Table Example:
CREATE TABLE NonTransactionalStock (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(50),
    Stock INT
) ENGINE = MyISAM;

INSERT INTO NonTransactionalStock
VALUES (201, 'Laptop', 10);

UPDATE NonTransactionalStock
SET Stock = Stock - 2
WHERE ProductID = 201;

INSERT INTO Orders (OrderDate, CustomerName)
VALUES (CURDATE(), 'Arun');

ROLLBACK;

SELECT * FROM NonTransactionalStock;
SELECT * FROM Orders;
