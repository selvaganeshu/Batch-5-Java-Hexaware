Q1. Create vw_policy_due that lists policies due in 30 days with customer details but without sensitive columns.
CREATE DATABASE InsuranceDB;
USE InsuranceDB;

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50),
    Phone VARCHAR(15),
    AadhaarNumber VARCHAR(20)
);

CREATE TABLE Policies (
    PolicyID INT PRIMARY KEY,
    CustomerID INT,
    PolicyType VARCHAR(50),
    Premium DECIMAL(10,2),
    DueDate DATE,
    Status VARCHAR(20),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

INSERT INTO Customers VALUES
(101, 'Arun', '9876543210', '123456789012'),
(102, 'Bala', '9876543211', '123456789013'),
(103, 'Kumar', '9876543212', '123456789014');

INSERT INTO Policies VALUES
(1, 101, 'Health', 5000, DATE_ADD(CURDATE(), INTERVAL 30 DAY), 'ACTIVE'),
(2, 102, 'Life', 8000, DATE_ADD(CURDATE(), INTERVAL 15 DAY), 'ACTIVE'),
(3, 103, 'Vehicle', 3000, DATE_ADD(CURDATE(), INTERVAL 60 DAY), 'ACTIVE');

CREATE VIEW vw_policy_due AS
SELECT
    p.PolicyID,
    c.CustomerID,
    c.CustomerName,
    c.Phone,
    p.PolicyType,
    p.Premium,
    p.DueDate,
    p.Status
FROM Policies p
JOIN Customers c
ON p.CustomerID = c.CustomerID
WHERE p.DueDate BETWEEN CURDATE()
AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);

SELECT * FROM vw_policy_due;


Q2. Write sp_renew_policy with validation (active policy, no pending claim), premium recalculation and an audit row inside a transaction with an exit handler.
CREATE TABLE Claims (
    ClaimID INT PRIMARY KEY AUTO_INCREMENT,
    PolicyID INT,
    ClaimStatus VARCHAR(20),
    FOREIGN KEY (PolicyID) REFERENCES Policies(PolicyID)
);

CREATE TABLE PolicyAudit (
    AuditID INT PRIMARY KEY AUTO_INCREMENT,
    PolicyID INT,
    OldPremium DECIMAL(10,2),
    NewPremium DECIMAL(10,2),
    AuditDate DATE,
    Remarks VARCHAR(100)
);

INSERT INTO Claims (PolicyID, ClaimStatus)
VALUES
(1, 'APPROVED'),
(2, 'PENDING');

DELIMITER //

CREATE PROCEDURE sp_renew_policy(
    IN p_PolicyID INT
)
BEGIN
    DECLARE v_Status VARCHAR(20);
    DECLARE v_OldPremium DECIMAL(10,2);
    DECLARE v_NewPremium DECIMAL(10,2);
    DECLARE v_PendingClaims INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Status, Premium
    INTO v_Status, v_OldPremium
    FROM Policies
    WHERE PolicyID = p_PolicyID
    FOR UPDATE;

    SELECT COUNT(*)
    INTO v_PendingClaims
    FROM Claims
    WHERE PolicyID = p_PolicyID
    AND ClaimStatus = 'PENDING';

    IF v_Status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Policy is not active';
    END IF;

    IF v_PendingClaims > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pending claim exists';
    END IF;

    SET v_NewPremium = v_OldPremium * 1.10;

    UPDATE Policies
    SET Premium = v_NewPremium,
        DueDate = DATE_ADD(DueDate, INTERVAL 1 YEAR)
    WHERE PolicyID = p_PolicyID;

    INSERT INTO PolicyAudit
    (PolicyID, OldPremium, NewPremium, AuditDate, Remarks)
    VALUES
    (p_PolicyID, v_OldPremium, v_NewPremium,
     CURDATE(), 'Policy renewed successfully');

    COMMIT;
END //

DELIMITER ;

CALL sp_renew_policy(1);

SELECT * FROM Policies;
SELECT * FROM PolicyAudit;


Result: Premium is recalculated, policy due date is extended and the audit record is inserted. If validation fails, the transaction is rolled back.
Q3. Create fn_premium_with_no_claim_discount and use it in a report.
DELIMITER //

CREATE FUNCTION fn_premium_with_no_claim_discount(
    p_PolicyID INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_Premium DECIMAL(10,2);
    DECLARE v_Claims INT DEFAULT 0;

    SELECT Premium
    INTO v_Premium
    FROM Policies
    WHERE PolicyID = p_PolicyID;

    SELECT COUNT(*)
    INTO v_Claims
    FROM Claims
    WHERE PolicyID = p_PolicyID;

    IF v_Claims = 0 THEN
        RETURN v_Premium * 0.90;
    ELSE
        RETURN v_Premium;
    END IF;
END //

DELIMITER ;

SELECT
    PolicyID,
    PolicyType,
    Premium,
    fn_premium_with_no_claim_discount(PolicyID)
    AS DiscountedPremium
FROM Policies;


Result: Policies without claims receive a 10% discount on their premium.
Q4. Write a cursor with a NOT FOUND handler that loops over policies with a lapsed premium, sets the status to 'LAPSED' and logs each update; then rewrite set-based.
CREATE TABLE PolicyStatusLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    PolicyID INT,
    OldStatus VARCHAR(20),
    NewStatus VARCHAR(20),
    LogDate DATE
);

DELIMITER //

CREATE PROCEDURE sp_lapse_policy_cursor()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_PolicyID INT;

    DECLARE policy_cursor CURSOR FOR
        SELECT PolicyID
        FROM Policies
        WHERE DueDate < CURDATE()
        AND Status = 'ACTIVE';

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = 1;

    OPEN policy_cursor;

    read_loop: LOOP
        FETCH policy_cursor INTO v_PolicyID;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO PolicyStatusLog
        (PolicyID, OldStatus, NewStatus, LogDate)
        VALUES
        (v_PolicyID, 'ACTIVE', 'LAPSED', CURDATE());

        UPDATE Policies
        SET Status = 'LAPSED'
        WHERE PolicyID = v_PolicyID;

    END LOOP;

    CLOSE policy_cursor;
END //

DELIMITER ;

CALL sp_lapse_policy_cursor();

SELECT * FROM Policies;
SELECT * FROM PolicyStatusLog;


Set-Based Approach:
INSERT INTO PolicyStatusLog
(PolicyID, OldStatus, NewStatus, LogDate)
SELECT
    PolicyID,
    'ACTIVE',
    'LAPSED',
    CURDATE()
FROM Policies
WHERE DueDate < CURDATE()
AND Status = 'ACTIVE';

UPDATE Policies
SET Status = 'LAPSED'
WHERE DueDate < CURDATE()
AND Status = 'ACTIVE';

SELECT * FROM Policies;
SELECT * FROM PolicyStatusLog;


Comparison:
- Cursor updates policies one by one.
- Set-based query updates all matching policies together.
- Set-based approach generally provides better performance.
Q5. Use an INOUT parameter to pass a running count of processed policies back to the caller.
DELIMITER //

CREATE PROCEDURE sp_count_processed_policies(
    INOUT p_Count INT
)
BEGIN
    SELECT COUNT(*)
    INTO p_Count
    FROM Policies
    WHERE Status = 'ACTIVE';
END //

DELIMITER ;

SET @policyCount = 0;

CALL sp_count_processed_policies(@policyCount);

SELECT @policyCount AS ProcessedPolicies;
