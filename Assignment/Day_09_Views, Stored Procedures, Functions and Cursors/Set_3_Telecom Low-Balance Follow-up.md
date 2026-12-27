Q1. Create vw_prepaid_subscribers and vw_recharge_summary; use a view to hide postpaid users and sensitive columns.
CREATE DATABASE TelecomDB;
USE TelecomDB;

CREATE TABLE Subscribers (
    SubscriberID INT PRIMARY KEY,
    SubscriberName VARCHAR(50),
    PhoneNumber VARCHAR(15),
    AccountType VARCHAR(20),
    Balance DECIMAL(10,2),
    ValidityEnd DATE,
    PlanID INT
);

CREATE TABLE RechargeHistory (
    RechargeID INT PRIMARY KEY AUTO_INCREMENT,
    SubscriberID INT,
    RechargeAmount DECIMAL(10,2),
    RechargeDate DATE,
    FOREIGN KEY (SubscriberID)
        REFERENCES Subscribers(SubscriberID)
);

INSERT INTO Subscribers VALUES
(101, 'Arun', '9876543210', 'PREPAID', 30, DATE_ADD(CURDATE(), INTERVAL 20 DAY), 1),
(102, 'Bala', '9876543211', 'PREPAID', 100, DATE_ADD(CURDATE(), INTERVAL 30 DAY), 2),
(103, 'Kumar', '9876543212', 'POSTPAID', 500, DATE_ADD(CURDATE(), INTERVAL 15 DAY), 3),
(104, 'Ravi', '9876543213', 'PREPAID', 20, DATE_ADD(CURDATE(), INTERVAL 10 DAY), 1);

INSERT INTO RechargeHistory
(SubscriberID, RechargeAmount, RechargeDate)
VALUES
(101, 100, CURDATE()),
(102, 200, CURDATE()),
(104, 50, CURDATE());

CREATE VIEW vw_prepaid_subscribers AS
SELECT
    SubscriberID,
    SubscriberName,
    PhoneNumber,
    Balance,
    ValidityEnd,
    PlanID
FROM Subscribers
WHERE AccountType = 'PREPAID';

CREATE VIEW vw_recharge_summary AS
SELECT
    s.SubscriberID,
    s.SubscriberName,
    COUNT(r.RechargeID) AS TotalRecharges,
    COALESCE(SUM(r.RechargeAmount), 0) AS TotalRechargeAmount
FROM Subscribers s
LEFT JOIN RechargeHistory r
ON s.SubscriberID = r.SubscriberID
WHERE s.AccountType = 'PREPAID'
GROUP BY
    s.SubscriberID,
    s.SubscriberName;

SELECT * FROM vw_prepaid_subscribers;
SELECT * FROM vw_recharge_summary;


Q2. Write sp_recharge with validation of amount and plan, transactional update of the balance and an insert into the recharge history; return the new balance as an OUT parameter.
DELIMITER //

CREATE PROCEDURE sp_recharge(
    IN p_SubscriberID INT,
    IN p_Amount DECIMAL(10,2),
    IN p_PlanID INT,
    OUT p_NewBalance DECIMAL(10,2)
)
BEGIN
    DECLARE v_Balance DECIMAL(10,2);
    DECLARE v_AccountType VARCHAR(20);
    DECLARE v_PlanID INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Balance, AccountType, PlanID
    INTO v_Balance, v_AccountType, v_PlanID
    FROM Subscribers
    WHERE SubscriberID = p_SubscriberID
    FOR UPDATE;

    IF p_Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid Recharge Amount';
    END IF;

    IF v_AccountType <> 'PREPAID' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only prepaid subscribers can recharge';
    END IF;

    IF p_PlanID <> v_PlanID THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid Recharge Plan';
    END IF;

    UPDATE Subscribers
    SET Balance = Balance + p_Amount
    WHERE SubscriberID = p_SubscriberID;

    INSERT INTO RechargeHistory
    (SubscriberID, RechargeAmount, RechargeDate)
    VALUES
    (p_SubscriberID, p_Amount, CURDATE());

    SET p_NewBalance = v_Balance + p_Amount;

    COMMIT;
END //

DELIMITER ;

SET @newBalance = 0;

CALL sp_recharge(101, 100, 1, @newBalance);

SELECT @newBalance AS NewBalance;
SELECT * FROM Subscribers;
SELECT * FROM RechargeHistory;


Q3. Create fn_validity_days_left and use it in a query.
DELIMITER //

CREATE FUNCTION fn_validity_days_left(
    p_SubscriberID INT
)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_ValidityEnd DATE;

    SELECT ValidityEnd
    INTO v_ValidityEnd
    FROM Subscribers
    WHERE SubscriberID = p_SubscriberID;

    RETURN GREATEST(
        DATEDIFF(v_ValidityEnd, CURDATE()),
        0
    );
END //

DELIMITER ;

SELECT
    SubscriberID,
    SubscriberName,
    ValidityEnd,
    fn_validity_days_left(SubscriberID)
    AS ValidityDaysLeft
FROM Subscribers
WHERE AccountType = 'PREPAID';


Result: Displays the remaining validity days for each prepaid subscriber.
Q4. Use a cursor with a NOT FOUND handler to insert a notification row for every subscriber below 50 units; then do the same with one INSERT ... SELECT and compare the execution time.
CREATE TABLE Notifications (
    NotificationID INT PRIMARY KEY AUTO_INCREMENT,
    SubscriberID INT,
    Message VARCHAR(100),
    NotificationDate DATE
);

DELIMITER //

CREATE PROCEDURE sp_low_balance_cursor()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_SubscriberID INT;

    DECLARE subscriber_cursor CURSOR FOR
        SELECT SubscriberID
        FROM Subscribers
        WHERE AccountType = 'PREPAID'
        AND Balance < 50;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = 1;

    OPEN subscriber_cursor;

    read_loop: LOOP
        FETCH subscriber_cursor INTO v_SubscriberID;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO Notifications
        (SubscriberID, Message, NotificationDate)
        VALUES
        (v_SubscriberID, 'Your balance is below 50 units. Please recharge.',
         CURDATE());

    END LOOP;

    CLOSE subscriber_cursor;
END //

DELIMITER ;

CALL sp_low_balance_cursor();

SELECT * FROM Notifications;


Set-Based Approach:
INSERT INTO Notifications
(SubscriberID, Message, NotificationDate)
SELECT
    SubscriberID,
    'Your balance is below 50 units. Please recharge.',
    CURDATE()
FROM Subscribers
WHERE AccountType = 'PREPAID'
AND Balance < 50;

SELECT * FROM Notifications;


Execution Time Comparison:
SET @startTime = NOW(6);

CALL sp_low_balance_cursor();

SET @cursorTime = TIMESTAMPDIFF(
    MICROSECOND,
    @startTime,
    NOW(6)
);

SET @startTime = NOW(6);

INSERT INTO Notifications
(SubscriberID, Message, NotificationDate)
SELECT
    SubscriberID,
    'Your balance is below 50 units. Please recharge.',
    CURDATE()
FROM Subscribers
WHERE AccountType = 'PREPAID'
AND Balance < 50;

SET @setTime = TIMESTAMPDIFF(
    MICROSECOND,
    @startTime,
    NOW(6)
);

SELECT
    @cursorTime AS CursorExecutionTimeMicroseconds,
    @setTime AS SetBasedExecutionTimeMicroseconds;


Comparison:
- Cursor processes each subscriber individually.
- INSERT ... SELECT processes all matching subscribers together.
- Set-based approach is generally faster and more efficient.
- Actual execution time depends on the number of records and system performance.
Q5. Show an error handled with DECLARE ... HANDLER FOR SQLEXCEPTION and SIGNAL.
DELIMITER //

CREATE PROCEDURE sp_validate_recharge(
    IN p_SubscriberID INT,
    IN p_Amount DECIMAL(10,2)
)
BEGIN
    DECLARE v_AccountType VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT AccountType
    INTO v_AccountType
    FROM Subscribers
    WHERE SubscriberID = p_SubscriberID;

    IF p_Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Recharge amount must be greater than zero';
    END IF;

    IF v_AccountType <> 'PREPAID' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Recharge is allowed only for prepaid users';
    END IF;

    COMMIT;

    SELECT 'Recharge Validation Successful' AS Message;
END //

DELIMITER ;

CALL sp_validate_recharge(101, -100);


Expected Output:
ERROR 1644 (45000):
Recharge amount must be greater than zero
