Q1. Write a funds-transfer script using START TRANSACTION, COMMIT and ROLLBACK; validate the balance and account status before debiting.
CREATE DATABASE BankDB;
USE BankDB;

CREATE TABLE Accounts (
    AccountID INT PRIMARY KEY,
    AccountHolder VARCHAR(50),
    Balance DECIMAL(10,2),
    Status VARCHAR(20)
);

INSERT INTO Accounts VALUES
(101, 'Arun', 10000, 'ACTIVE'),
(102, 'Bala', 5000, 'ACTIVE'),
(103, 'Kumar', 2000, 'INACTIVE');

DELIMITER //

CREATE PROCEDURE TransferFunds(
    IN sender INT,
    IN receiver INT,
    IN amount DECIMAL(10,2)
)
BEGIN
    DECLARE senderBalance DECIMAL(10,2);
    DECLARE senderStatus VARCHAR(20);
    DECLARE receiverStatus VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Balance, Status
    INTO senderBalance, senderStatus
    FROM Accounts
    WHERE AccountID = sender
    FOR UPDATE;

    SELECT Status
    INTO receiverStatus
    FROM Accounts
    WHERE AccountID = receiver
    FOR UPDATE;

    IF senderStatus <> 'ACTIVE'
       OR receiverStatus <> 'ACTIVE'
       OR senderBalance < amount
       OR amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid account or insufficient balance';
    END IF;

    UPDATE Accounts
    SET Balance = Balance - amount
    WHERE AccountID = sender;

    UPDATE Accounts
    SET Balance = Balance + amount
    WHERE AccountID = receiver;

    COMMIT;
END //

DELIMITER ;

CALL TransferFunds(101, 102, 2000);

SELECT * FROM Accounts;


Q2. Demonstrate a deliberate failure after the debit and show that the rollback leaves balances unchanged.
START TRANSACTION;

UPDATE Accounts
SET Balance = Balance - 1000
WHERE AccountID = 101;

SELECT * FROM Accounts;

ROLLBACK;

SELECT * FROM Accounts;


Output:
Before Transaction:
Account 101 = 10000
Account 102 = 5000

After Debit:
Account 101 = 9000

After ROLLBACK:
Account 101 = 10000
Account 102 = 5000


Q3. Use a SAVEPOINT and ROLLBACK TO SAVEPOINT to undo only the fee-posting step and retain the transfer.
START TRANSACTION;

UPDATE Accounts
SET Balance = Balance - 1000
WHERE AccountID = 101;

UPDATE Accounts
SET Balance = Balance + 1000
WHERE AccountID = 102;

SAVEPOINT TransferCompleted;

UPDATE Accounts
SET Balance = Balance - 100
WHERE AccountID = 101;

ROLLBACK TO SAVEPOINT TransferCompleted;

COMMIT;

SELECT * FROM Accounts;


Result: Transfer is completed, but the fee deduction is cancelled.
Q4. Rewrite the monthly statement with a CTE and use ROW_NUMBER and LAG to show every transaction with the previous balance.
CREATE TABLE BankTransactions (
    TransactionID INT PRIMARY KEY,
    AccountID INT,
    TransactionDate DATE,
    TransactionType VARCHAR(20),
    Amount DECIMAL(10,2),
    Balance DECIMAL(10,2)
);

INSERT INTO BankTransactions VALUES
(1, 101, '2026-12-01', 'CREDIT', 2000, 12000),
(2, 101, '2026-12-05', 'DEBIT', 1000, 11000),
(3, 101, '2026-12-10', 'CREDIT', 3000, 14000),
(4, 101, '2026-12-15', 'DEBIT', 2000, 12000);

WITH MonthlyStatement AS (
    SELECT
        TransactionID,
        AccountID,
        TransactionDate,
        TransactionType,
        Amount,
        Balance,
        ROW_NUMBER() OVER (
            PARTITION BY AccountID
            ORDER BY TransactionDate
        ) AS RowNumber,
        LAG(Balance) OVER (
            PARTITION BY AccountID
            ORDER BY TransactionDate
        ) AS PreviousBalance
    FROM BankTransactions
    WHERE MONTH(TransactionDate) = 12
      AND YEAR(TransactionDate) = 2026
)
SELECT *
FROM MonthlyStatement
ORDER BY TransactionDate;


Q5. Show the effect of autocommit and compare READ COMMITTED and REPEATABLE READ with a two-session experiment on InnoDB.
Session 1:
USE BankDB;

SET autocommit = 0;

START TRANSACTION;

UPDATE Accounts
SET Balance = Balance + 500
WHERE AccountID = 101;

SELECT * FROM Accounts;

COMMIT;

SET autocommit = 1;


Autocommit Example:
SET autocommit = 1;

UPDATE Accounts
SET Balance = Balance + 500
WHERE AccountID = 101;

SELECT * FROM Accounts;


READ COMMITTED – Session 1:
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;

SELECT Balance
FROM Accounts
WHERE AccountID = 101;

SELECT SLEEP(10);

SELECT Balance
FROM Accounts
WHERE AccountID = 101;

COMMIT;


Session 2:
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;

UPDATE Accounts
SET Balance = Balance + 1000
WHERE AccountID = 101;

COMMIT;


REPEATABLE READ – Session 1:
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;

START TRANSACTION;

SELECT Balance
FROM Accounts
WHERE AccountID = 101;

SELECT SLEEP(10);

SELECT Balance
FROM Accounts
WHERE AccountID = 101;

COMMIT;


Session 2:
START TRANSACTION;

UPDATE Accounts
SET Balance = Balance + 1000
WHERE AccountID = 101;

COMMIT;


Comparison:
Feature	READ COMMITTED	REPEATABLE READ
Repeated SELECT	May show updated data	Shows same snapshot
Non-repeatable read	Possible	Prevented
Default InnoDB isolation	No	Yes
