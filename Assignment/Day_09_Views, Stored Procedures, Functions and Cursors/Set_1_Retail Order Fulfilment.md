Q1. Create two views: vw_order_summary (hiding cost price and supplier columns) and vw_low_stock; demonstrate an updatable view with WITH CHECK OPTION.
CREATE DATABASE RetailOrderDB;
USE RetailOrderDB;

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(50),
    SellingPrice DECIMAL(10,2),
    CostPrice DECIMAL(10,2),
    Supplier VARCHAR(50),
    Stock INT,
    ReorderLevel INT
);

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerName VARCHAR(50),
    OrderDate DATE,
    Status VARCHAR(20)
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
(101, 'Laptop', 50000, 40000, 'ABC Suppliers', 5, 10),
(102, 'Mobile', 20000, 15000, 'XYZ Suppliers', 20, 5),
(103, 'Keyboard', 1000, 700, 'ABC Suppliers', 3, 10),
(104, 'Mouse', 500, 300, 'PQR Suppliers', 15, 5);

INSERT INTO Orders VALUES
(1, 'Arun', '2026-12-20', 'PENDING'),
(2, 'Bala', '2026-12-21', 'COMPLETED');

INSERT INTO OrderLines
(OrderID, ProductID, Quantity, Price)
VALUES
(1, 101, 1, 50000),
(2, 102, 2, 20000);

CREATE VIEW vw_order_summary AS
SELECT
    o.OrderID,
    o.CustomerName,
    o.OrderDate,
    o.Status,
    SUM(ol.Quantity * ol.Price) AS TotalAmount
FROM Orders o
JOIN OrderLines ol
ON o.OrderID = ol.OrderID
GROUP BY
    o.OrderID,
    o.CustomerName,
    o.OrderDate,
    o.Status;

CREATE VIEW vw_low_stock AS
SELECT
    ProductID,
    ProductName,
    Stock,
    ReorderLevel
FROM Products
WHERE Stock < ReorderLevel;

CREATE VIEW vw_available_products AS
SELECT
    ProductID,
    ProductName,
    SellingPrice,
    Stock
FROM Products
WHERE Stock > 0
WITH CHECK OPTION;

SELECT * FROM vw_order_summary;
SELECT * FROM vw_low_stock;
SELECT * FROM vw_available_products;

UPDATE vw_available_products
SET Stock = 8
WHERE ProductID = 101;

SELECT * FROM Products;


Q2. Write sp_place_order with IN parameters and an OUT parameter returning the order number; validate stock, insert the order and lines and update the stock in one transaction with a DECLARE ... HANDLER for rollback.
DELIMITER //

CREATE PROCEDURE sp_place_order(
    IN p_OrderID INT,
    IN p_CustomerName VARCHAR(50),
    IN p_ProductID INT,
    IN p_Quantity INT,
    OUT p_OrderNumber INT
)
BEGIN
    DECLARE availableStock INT;
    DECLARE productPrice DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Stock, SellingPrice
    INTO availableStock, productPrice
    FROM Products
    WHERE ProductID = p_ProductID
    FOR UPDATE;

    IF availableStock < p_Quantity OR p_Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient Stock';
    END IF;

    INSERT INTO Orders
    VALUES (
        p_OrderID,
        p_CustomerName,
        CURDATE(),
        'PENDING'
    );

    INSERT INTO OrderLines
    (OrderID, ProductID, Quantity, Price)
    VALUES
    (p_OrderID, p_ProductID, p_Quantity, productPrice);

    UPDATE Products
    SET Stock = Stock - p_Quantity
    WHERE ProductID = p_ProductID;

    SET p_OrderNumber = p_OrderID;

    COMMIT;
END //

DELIMITER ;

CALL sp_place_order(3, 'Kumar', 102, 2, @orderNo);

SELECT @orderNo AS OrderNumber;
SELECT * FROM Orders;
SELECT * FROM OrderLines;
SELECT * FROM Products;


Q3. Create a stored function fn_order_total_with_tax and use it inside a SELECT; compare functions and procedures in a short table.
DELIMITER //

CREATE FUNCTION fn_order_total_with_tax(
    p_OrderID INT
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE totalAmount DECIMAL(12,2);

    SELECT SUM(Quantity * Price)
    INTO totalAmount
    FROM OrderLines
    WHERE OrderID = p_OrderID;

    RETURN COALESCE(totalAmount, 0) * 1.18;
END //

DELIMITER ;

SELECT
    OrderID,
    CustomerName,
    fn_order_total_with_tax(OrderID) AS TotalWithTax
FROM Orders;


Difference between Function and Procedure:
Function	Procedure
Must return a value.	Can return values using OUT parameters.
Called using SELECT.	Called using CALL.
Mainly used for calculations.	Used for performing operations.
Cannot manage transactions directly.	Can manage transactions.
Q4. Write a cursor-based procedure with a NOT FOUND handler that walks orders pending for more than three days and inserts a follow-up row; then rewrite it as a set-based statement.
CREATE TABLE OrderFollowUps (
    FollowUpID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    FollowUpDate DATE,
    Remarks VARCHAR(100)
);

DELIMITER //

CREATE PROCEDURE sp_order_followup_cursor()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_OrderID INT;

    DECLARE order_cursor CURSOR FOR
        SELECT OrderID
        FROM Orders
        WHERE Status = 'PENDING'
        AND OrderDate < DATE_SUB(CURDATE(), INTERVAL 3 DAY);

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = 1;

    OPEN order_cursor;

    read_loop: LOOP
        FETCH order_cursor INTO v_OrderID;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO OrderFollowUps
        (OrderID, FollowUpDate, Remarks)
        VALUES
        (v_OrderID, CURDATE(), 'Order pending for more than 3 days');

    END LOOP;

    CLOSE order_cursor;
END //

DELIMITER ;

CALL sp_order_followup_cursor();

SELECT * FROM OrderFollowUps;


Set-Based Approach:
INSERT INTO OrderFollowUps
(OrderID, FollowUpDate, Remarks)
SELECT
    OrderID,
    CURDATE(),
    'Order pending for more than 3 days'
FROM Orders
WHERE Status = 'PENDING'
AND OrderDate < DATE_SUB(CURDATE(), INTERVAL 3 DAY);

SELECT * FROM OrderFollowUps;


Comparison:
- Cursor processes records one by one.
- Set-based statement processes multiple records together.
- Set-based approach is generally faster and more efficient.
Q5. Raise a business error with SIGNAL SQLSTATE '45000' and show how a caller sees it.
DELIMITER //

CREATE PROCEDURE sp_check_stock(
    IN p_ProductID INT,
    IN p_Quantity INT
)
BEGIN
    DECLARE availableStock INT;

    SELECT Stock
    INTO availableStock
    FROM Products
    WHERE ProductID = p_ProductID;

    IF p_Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid Quantity';
    END IF;

    IF availableStock < p_Quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient Stock';
    END IF;

    SELECT 'Stock Available' AS Message;
END //

DELIMITER ;

CALL sp_check_stock(101, 100);


Expected Output:
ERROR 1644 (45000):
Insufficient Stock
