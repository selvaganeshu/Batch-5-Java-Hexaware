Q1. Create AFTER INSERT, AFTER UPDATE and AFTER DELETE triggers on account_transaction that write audit rows.
CREATE DATABASE BankGuardDB;
USE BankGuardDB;

CREATE TABLE accounts (
    AccountID INT PRIMARY KEY,
    AccountHolder VARCHAR(50),
    AccountType VARCHAR(20),
    Balance DECIMAL(12,2),
    Last_Txn_Date DATE
);

CREATE TABLE account_transaction (
    TransactionID INT PRIMARY KEY AUTO_INCREMENT,
    AccountID INT,
    TransactionType VARCHAR(20),
    Amount DECIMAL(12,2),
    TransactionDate DATE,
    FOREIGN KEY (AccountID) REFERENCES accounts(AccountID)
);

CREATE TABLE transaction_audit (
    AuditID INT PRIMARY KEY AUTO_INCREMENT,
    TransactionID INT,
    AccountID INT,
    ActionType VARCHAR(20),
    OldAmount DECIMAL(12,2),
    NewAmount DECIMAL(12,2),
    ChangedAt DATETIME
);

INSERT INTO accounts VALUES
(101, 'Arun', 'SAVINGS', 10000, NULL),
(102, 'Bala', 'SAVINGS', 15000, NULL),
(103, 'Kumar', 'SAVINGS', 20000, NULL),
(104, 'Ravi', 'CURRENT', 25000, NULL),
(105, 'Vijay', 'SAVINGS', 12000, NULL);

DELIMITER //

CREATE TRIGGER trg_transaction_insert
AFTER INSERT ON account_transaction
FOR EACH ROW
BEGIN
    INSERT INTO transaction_audit
    (TransactionID, AccountID, ActionType,
     OldAmount, NewAmount, ChangedAt)
    VALUES
    (NEW.TransactionID, NEW.AccountID, 'INSERT',
     NULL, NEW.Amount, NOW());
END //

CREATE TRIGGER trg_transaction_update
AFTER UPDATE ON account_transaction
FOR EACH ROW
BEGIN
    INSERT INTO transaction_audit
    (TransactionID, AccountID, ActionType,
     OldAmount, NewAmount, ChangedAt)
    VALUES
    (NEW.TransactionID, NEW.AccountID, 'UPDATE',
     OLD.Amount, NEW.Amount, NOW());
END //

CREATE TRIGGER trg_transaction_delete
AFTER DELETE ON account_transaction
FOR EACH ROW
BEGIN
    INSERT INTO transaction_audit
    (TransactionID, AccountID, ActionType,
     OldAmount, NewAmount, ChangedAt)
    VALUES
    (OLD.TransactionID, OLD.AccountID, 'DELETE',
     OLD.Amount, NULL, NOW());
END //

DELIMITER ;

-- INSERT Test

INSERT INTO account_transaction
(AccountID, TransactionType, Amount, TransactionDate)
VALUES
(101, 'CREDIT', 2000, CURDATE());

-- UPDATE Test

UPDATE account_transaction
SET Amount = 3000
WHERE TransactionID = 1;

-- DELETE Test

DELETE FROM account_transaction
WHERE TransactionID = 1;

SELECT * FROM transaction_audit;


Result: Three triggers record INSERT, UPDATE and DELETE operations in the transaction_audit table.
Q2. Create a BEFORE UPDATE trigger on accounts that blocks an update which would make a savings balance negative.
DELIMITER //

CREATE TRIGGER trg_before_account_update
BEFORE UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF NEW.AccountType = 'SAVINGS'
       AND NEW.Balance < 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Savings account balance cannot be negative';

    END IF;
END //

DELIMITER ;

-- Valid Update

UPDATE accounts
SET Balance = 12000
WHERE AccountID = 101;

-- Invalid Update

UPDATE accounts
SET Balance = -500
WHERE AccountID = 101;

SELECT * FROM accounts;


Expected Output:
ERROR 1644 (45000):
Savings account balance cannot be negative


Result: The trigger prevents savings account balances from becoming negative.
Q3. Test with a batch update of five accounts where one violates the rule and explain what happens to the other four rows within a transaction.
START TRANSACTION;

UPDATE accounts
SET Balance = CASE AccountID
    WHEN 101 THEN 11000
    WHEN 102 THEN 16000
    WHEN 103 THEN 21000
    WHEN 104 THEN 26000
    WHEN 105 THEN -500
END
WHERE AccountID IN (101, 102, 103, 104, 105);

-- Check the balances

SELECT * FROM accounts;

ROLLBACK;

-- Verify the original balances

SELECT * FROM accounts;


Expected Output:
ERROR 1644 (45000):
Savings account balance cannot be negative


Explanation:
- The UPDATE statement processes five accounts.
- Account 105 violates the savings balance rule.
- The trigger raises an error.
- InnoDB rolls back the entire failed UPDATE statement.
- The other four accounts are also unchanged.
- The transaction remains active after the statement error; ROLLBACK ends the transaction.
Result: All five account balances remain unchanged.
Q4. Explain why MySQL has no INSTEAD OF trigger and how a BEFORE trigger and a constraint cover the need.
INSTEAD OF Trigger:
- MySQL does not support INSTEAD OF triggers.
- INSTEAD OF triggers are commonly used to handle modifications made through views.
- MySQL supports BEFORE and AFTER triggers on tables.
BEFORE Trigger Example:
DELIMITER //

CREATE TRIGGER trg_check_balance
BEFORE UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF NEW.Balance < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Balance cannot be negative';
    END IF;
END //

DELIMITER ;


CHECK Constraint Example:
ALTER TABLE accounts
ADD CONSTRAINT chk_account_balance
CHECK (
    AccountType <> 'SAVINGS'
    OR Balance >= 0
);


Difference:
BEFORE Trigger	CHECK Constraint
Supports custom validation logic.	Checks a specified condition.
Can raise custom error messages.	Rejects invalid values.
Useful for complex business rules.	Useful for simple data validation.
Result: BEFORE triggers and CHECK constraints provide validation without requiring INSTEAD OF triggers.
Q5. Demonstrate a derived-column maintenance trigger that keeps accounts.last_txn_date current.
DELIMITER //

CREATE TRIGGER trg_update_last_txn_date
AFTER INSERT ON account_transaction
FOR EACH ROW
BEGIN
    UPDATE accounts
    SET Last_Txn_Date = NEW.TransactionDate
    WHERE AccountID = NEW.AccountID
    AND (
        Last_Txn_Date IS NULL
        OR Last_Txn_Date < NEW.TransactionDate
    );
END //

DELIMITER ;

-- Insert Transaction

INSERT INTO account_transaction
(AccountID, TransactionType, Amount, TransactionDate)
VALUES
(101, 'CREDIT', 5000, CURDATE());

-- Check Updated Date

SELECT
    AccountID,
    AccountHolder,
    Balance,
    Last_Txn_Date
FROM accounts;
