Q1. Solve ten questions including overdue loans, customers with loans in multiple branches, guarantors who are also borrowers and branches with no loans.
CREATE DATABASE BankLoanDB;
USE BankLoanDB;

CREATE TABLE Branches (
    BranchID INT PRIMARY KEY,
    BranchName VARCHAR(50)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50)
);

CREATE TABLE Loans (
    LoanID INT PRIMARY KEY,
    CustomerID INT,
    BranchID INT,
    GuarantorID INT,
    LoanAmount DECIMAL(12,2),
    LoanDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (BranchID) REFERENCES Branches(BranchID),
    FOREIGN KEY (GuarantorID) REFERENCES Customers(CustomerID)
);

CREATE TABLE Repayments (
    RepaymentID INT PRIMARY KEY,
    LoanID INT,
    DueDate DATE,
    PaymentDate DATE,
    Amount DECIMAL(10,2),
    FOREIGN KEY (LoanID) REFERENCES Loans(LoanID)
);

INSERT INTO Branches VALUES
(1, 'Chennai Branch'),
(2, 'Salem Branch'),
(3, 'Coimbatore Branch'),
(4, 'Madurai Branch'),
(5, 'Trichy Branch');

INSERT INTO Customers VALUES
(101, 'Arun'),
(102, 'Bala'),
(103, 'Kumar'),
(104, 'Ravi'),
(105, 'Vijay'),
(106, 'Suresh');

INSERT INTO Loans VALUES
(1001, 101, 1, 102, 500000, '2026-01-01'),
(1002, 101, 2, 103, 300000, '2026-02-01'),
(1003, 102, 1, 101, 400000, '2026-03-01'),
(1004, 103, 2, 104, 600000, '2026-04-01'),
(1005, 104, 3, 101, 200000, '2026-05-01'),
(1006, 105, 1, 106, 700000, '2026-06-01');

INSERT INTO Repayments VALUES
(1, 1001, '2026-01-10', '2026-01-10', 10000),
(2, 1001, '2026-02-10', NULL, 10000),
(3, 1001, '2026-03-10', NULL, 10000),
(4, 1001, '2026-04-10', NULL, 10000),
(5, 1001, '2026-05-10', NULL, 10000),
(6, 1002, '2026-03-10', '2026-03-10', 15000),
(7, 1003, '2026-04-10', NULL, 12000),
(8, 1004, '2026-05-10', NULL, 20000),
(9, 1005, '2026-06-10', '2026-06-10', 8000);

-- Q1(a). Display loan details with customer names.

SELECT
    l.LoanID,
    c.CustomerName,
    l.LoanAmount
FROM Loans l
INNER JOIN Customers c
ON l.CustomerID = c.CustomerID;

-- Q1(b). Find loans overdue by more than three instalments.

SELECT
    l.LoanID,
    c.CustomerName,
    COUNT(r.RepaymentID) AS OverdueInstallments
FROM Loans l
INNER JOIN Customers c
ON l.CustomerID = c.CustomerID
INNER JOIN Repayments r
ON l.LoanID = r.LoanID
WHERE r.PaymentDate IS NULL
AND r.DueDate < CURDATE()
GROUP BY l.LoanID, c.CustomerName
HAVING COUNT(r.RepaymentID) > 3;

-- Q1(c). Find customers having loans in more than one branch.

SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(DISTINCT l.BranchID) AS TotalBranches
FROM Customers c
INNER JOIN Loans l
ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(DISTINCT l.BranchID) > 1;

-- Q1(d). Find guarantors who are also borrowers using SELF JOIN.

SELECT DISTINCT
    g.CustomerID AS GuarantorID,
    g.CustomerName AS GuarantorName,
    b.CustomerID AS BorrowerID,
    b.CustomerName AS BorrowerName
FROM Loans l
INNER JOIN Customers g
ON l.GuarantorID = g.CustomerID
INNER JOIN Loans bl
ON g.CustomerID = bl.CustomerID
INNER JOIN Customers b
ON bl.CustomerID = b.CustomerID;

-- Q1(e). Find branches with no loans.

SELECT
    b.BranchID,
    b.BranchName
FROM Branches b
LEFT JOIN Loans l
ON b.BranchID = l.BranchID
WHERE l.LoanID IS NULL;

-- Q1(f). Display each branch with its total loan amount.

SELECT
    b.BranchName,
    COALESCE(SUM(l.LoanAmount), 0) AS TotalLoanAmount
FROM Branches b
LEFT JOIN Loans l
ON b.BranchID = l.BranchID
GROUP BY b.BranchID, b.BranchName;

-- Q1(g). Find customers who have not taken any loan.

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
LEFT JOIN Loans l
ON c.CustomerID = l.CustomerID
WHERE l.LoanID IS NULL;

-- Q1(h). Display loan details with branch names.

SELECT
    l.LoanID,
    c.CustomerName,
    b.BranchName,
    l.LoanAmount
FROM Loans l
INNER JOIN Customers c
ON l.CustomerID = c.CustomerID
INNER JOIN Branches b
ON l.BranchID = b.BranchID;

-- Q1(i). Find total repayments for each loan.

SELECT
    l.LoanID,
    COALESCE(SUM(r.Amount), 0) AS TotalRepayment
FROM Loans l
LEFT JOIN Repayments r
ON l.LoanID = r.LoanID
GROUP BY l.LoanID;

-- Q1(j). Display loan customers and their guarantors.

SELECT
    l.LoanID,
    b.CustomerName AS Borrower,
    g.CustomerName AS Guarantor
FROM Loans l
INNER JOIN Customers b
ON l.CustomerID = b.CustomerID
LEFT JOIN Customers g
ON l.GuarantorID = g.CustomerID;


Q2. Use correlated and uncorrelated subqueries to find customers whose total loan exposure exceeds the branch average.
-- Correlated Subquery

SELECT
    c.CustomerID,
    c.CustomerName,
    l.BranchID,
    SUM(l.LoanAmount) AS TotalLoanExposure
FROM Customers c
INNER JOIN Loans l
ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID, c.CustomerName, l.BranchID
HAVING SUM(l.LoanAmount) > (
    SELECT AVG(branch_total.TotalAmount)
    FROM (
        SELECT
            BranchID,
            SUM(LoanAmount) AS TotalAmount
        FROM Loans
        GROUP BY BranchID
    ) AS branch_total
    WHERE branch_total.BranchID = l.BranchID
);

-- Uncorrelated Subquery

SELECT
    c.CustomerID,
    c.CustomerName,
    SUM(l.LoanAmount) AS TotalLoanExposure
FROM Customers c
INNER JOIN Loans l
ON c.CustomerID = l.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING SUM(l.LoanAmount) > (
    SELECT AVG(LoanAmount)
    FROM Loans
);


Result: Displays customers whose total loan exposure is above the respective comparison average.
Q3. Use EXISTS and NOT EXISTS to find customers with a loan but no repayment in the last 60 days.
-- EXISTS: Customers having at least one loan.

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Loans l
    WHERE l.CustomerID = c.CustomerID
);

-- NOT EXISTS: Customers having loans but
-- no repayment in the last 60 days.

SELECT
    c.CustomerID,
    c.CustomerName
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Loans l
    WHERE l.CustomerID = c.CustomerID
)
AND NOT EXISTS (
    SELECT 1
    FROM Loans l
    INNER JOIN Repayments r
    ON l.LoanID = r.LoanID
    WHERE l.CustomerID = c.CustomerID
    AND r.PaymentDate >= DATE_SUB(CURDATE(), INTERVAL 60 DAY)
    AND r.PaymentDate <= CURDATE()
);


Result: Displays customers who have loans but have not made any repayment during the last 60 days.
Q4. Write a nested subquery that finds branches whose highest loan is greater than the average of all branch maximums.
SELECT
    b.BranchID,
    b.BranchName,
    MAX(l.LoanAmount) AS HighestLoan
FROM Branches b
INNER JOIN Loans l
ON b.BranchID = l.BranchID
GROUP BY b.BranchID, b.BranchName
HAVING MAX(l.LoanAmount) > (
    SELECT AVG(branch_max.HighestLoan)
    FROM (
        SELECT MAX(LoanAmount) AS HighestLoan
        FROM Loans
        GROUP BY BranchID
    ) AS branch_max
);


Result: Displays branches whose highest loan amount is greater than the average of all branch maximum loan amounts.
Q5. Document the reason for each join and subquery chosen.
Query	Join / Subquery	Reason
Q1(a)	INNER JOIN	Match loans with customers.
Q1(b)	INNER JOIN	Retrieve overdue loan and repayment details.
Q1(c)	INNER JOIN	Find customers with loans in multiple branches.
Q1(d)	SELF JOIN	Identify guarantors who are also borrowers.
Q1(e)	LEFT JOIN	Find branches without loans.
Q1(f)	LEFT JOIN	Include branches even without loans.
Q1(g)	LEFT JOIN	Find customers without loans.
Q1(h)	INNER JOIN	Combine loan, customer and branch details.
Q1(i)	LEFT JOIN	Include loans without repayments.
Q1(j)	SELF JOIN	Display borrower and guarantor details.
Q2	Correlated and uncorrelated subqueries	Compare customer exposure with branch and overall averages.
Q3	EXISTS and NOT EXISTS	Check loan and repayment existence.
Q4	Nested subquery	Compare branch maximum loans with the overall average.
