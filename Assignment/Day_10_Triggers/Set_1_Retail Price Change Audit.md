Q1. Create an AFTER UPDATE trigger on product_price that records the old price, new price, user and time into price_audit using OLD and NEW.
CREATE DATABASE RetailPriceDB;
USE RetailPriceDB;

CREATE TABLE product_price (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(50),
    CostPrice DECIMAL(10,2),
    SellingPrice DECIMAL(10,2)
);

CREATE TABLE price_audit (
    AuditID INT PRIMARY KEY AUTO_INCREMENT,
    ProductID INT,
    OldPrice DECIMAL(10,2),
    NewPrice DECIMAL(10,2),
    ChangedBy VARCHAR(100),
    ChangedAt DATETIME
);

INSERT INTO product_price VALUES
(101, 'Laptop', 40000, 50000),
(102, 'Mobile', 15000, 20000),
(103, 'Keyboard', 700, 1000),
(104, 'Mouse', 300, 500);

DELIMITER //

CREATE TRIGGER trg_after_price_update
AFTER UPDATE ON product_price
FOR EACH ROW
BEGIN
    IF OLD.SellingPrice <> NEW.SellingPrice THEN
        INSERT INTO price_audit
        (ProductID, OldPrice, NewPrice, ChangedBy, ChangedAt)
        VALUES
        (
            NEW.ProductID,
            OLD.SellingPrice,
            NEW.SellingPrice,
            CURRENT_USER(),
            NOW()
        );
    END IF;
END //

DELIMITER ;

UPDATE product_price
SET SellingPrice = 55000
WHERE ProductID = 101;

SELECT * FROM product_price;
SELECT * FROM price_audit;


Q2. Create a BEFORE UPDATE trigger that rejects any price below cost using SIGNAL SQLSTATE '45000' with a clear message.
DELIMITER //

CREATE TRIGGER trg_before_price_update
BEFORE UPDATE ON product_price
FOR EACH ROW
BEGIN
    IF NEW.SellingPrice < NEW.CostPrice THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Selling price cannot be below cost price';
    END IF;
END //

DELIMITER ;

-- Valid Update
UPDATE product_price
SET SellingPrice = 60000
WHERE ProductID = 101;

-- Invalid Update
UPDATE product_price
SET SellingPrice = 30000
WHERE ProductID = 101;

SELECT * FROM product_price;


Expected Output:
ERROR 1644 (45000):
Selling price cannot be below cost price


Result: The trigger prevents selling prices from being lower than the cost price.
Q3. Test with single-row and multi-row updates and record the evidence; explain that MySQL triggers are row-level.
-- Single Row Update

UPDATE product_price
SET SellingPrice = 52000
WHERE ProductID = 101;

SELECT * FROM price_audit;

-- Multi Row Update

UPDATE product_price
SET SellingPrice = SellingPrice + 500
WHERE ProductID IN (102, 103, 104);

SELECT * FROM product_price;
SELECT * FROM price_audit;

-- Invalid Multi Row Update

UPDATE product_price
SET SellingPrice = 100
WHERE ProductID IN (102, 103, 104);

SELECT * FROM product_price;
SELECT * FROM price_audit;


Expected Result:
- Single-row update creates one audit record.
- Multi-row update creates one audit record for each changed row.
- Invalid update is rejected when a price goes below cost.
- No invalid price change is saved.
Explanation:
- MySQL triggers are row-level triggers.
- FOR EACH ROW executes the trigger for every affected row.
- MySQL does not support statement-level triggers.
Q4. List two risks of triggers (hidden logic, cascading effects) and a case where application code is better.
Two Risks of Triggers:
1. Hidden Logic: Trigger executes automatically, so developers may not know that additional operations are happening.
2. Cascading Effects: One trigger may modify another table and activate additional triggers, making debugging difficult.
Application Code is Better When:
- Complex business rules require multiple steps.
- External API calls or notifications are needed.
- The logic needs easier testing and debugging.
Result: Triggers are useful for automatic auditing and validation, while complex business logic is better handled in application code.
Q5. Show how to list the triggers in the schema from information_schema.
SELECT
    TRIGGER_NAME,
    EVENT_MANIPULATION,
    EVENT_OBJECT_TABLE,
    ACTION_TIMING,
    ACTION_STATEMENT
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'RetailPriceDB';
