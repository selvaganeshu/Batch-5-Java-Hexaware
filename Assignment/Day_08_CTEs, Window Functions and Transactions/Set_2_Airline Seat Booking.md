Q1. Write the booking transaction: check the seat with SELECT ... FOR UPDATE, insert the booking and update the seat status.
CREATE DATABASE AirlineDB;
USE AirlineDB;

CREATE TABLE Flights (
    FlightID INT PRIMARY KEY,
    FlightName VARCHAR(50)
);

CREATE TABLE Passengers (
    PassengerID INT PRIMARY KEY,
    PassengerName VARCHAR(50)
);

CREATE TABLE Seats (
    FlightID INT,
    SeatNo VARCHAR(10),
    Status VARCHAR(20) DEFAULT 'AVAILABLE',
    PRIMARY KEY (FlightID, SeatNo),
    FOREIGN KEY (FlightID) REFERENCES Flights(FlightID)
);

CREATE TABLE Bookings (
    BookingID INT PRIMARY KEY AUTO_INCREMENT,
    FlightID INT,
    PassengerID INT,
    SeatNo VARCHAR(10),
    Fare DECIMAL(10,2),
    BookingDate DATE,
    FOREIGN KEY (FlightID, SeatNo)
        REFERENCES Seats(FlightID, SeatNo),
    FOREIGN KEY (PassengerID)
        REFERENCES Passengers(PassengerID)
);

INSERT INTO Flights VALUES
(1, 'Chennai Express'),
(2, 'Bangalore Express');

INSERT INTO Passengers VALUES
(101, 'Arun'),
(102, 'Bala'),
(103, 'Kumar');

INSERT INTO Seats VALUES
(1, 'A1', 'AVAILABLE'),
(1, 'A2', 'AVAILABLE'),
(1, 'A3', 'AVAILABLE'),
(2, 'B1', 'AVAILABLE');

DELIMITER //

CREATE PROCEDURE BookSeat(
    IN p_FlightID INT,
    IN p_PassengerID INT,
    IN p_SeatNo VARCHAR(10),
    IN p_Fare DECIMAL(10,2)
)
BEGIN
    DECLARE seatStatus VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Status
    INTO seatStatus
    FROM Seats
    WHERE FlightID = p_FlightID
      AND SeatNo = p_SeatNo
    FOR UPDATE;

    IF seatStatus <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Seat is already booked';
    END IF;

    INSERT INTO Bookings
    (FlightID, PassengerID, SeatNo, Fare, BookingDate)
    VALUES
    (p_FlightID, p_PassengerID, p_SeatNo, p_Fare, CURDATE());

    UPDATE Seats
    SET Status = 'BOOKED'
    WHERE FlightID = p_FlightID
      AND SeatNo = p_SeatNo;

    COMMIT;
END //

DELIMITER ;

CALL BookSeat(1, 101, 'A1', 2500);

SELECT * FROM Seats;
SELECT * FROM Bookings;


Q2. Simulate two simultaneous bookings for the same seat from two sessions and explain the locking behaviour.
Session 1:
USE AirlineDB;

START TRANSACTION;

SELECT Status
FROM Seats
WHERE FlightID = 1
AND SeatNo = 'A2'
FOR UPDATE;

UPDATE Seats
SET Status = 'BOOKED'
WHERE FlightID = 1
AND SeatNo = 'A2';

SELECT SLEEP(10);

INSERT INTO Bookings
(FlightID, PassengerID, SeatNo, Fare, BookingDate)
VALUES
(1, 101, 'A2', 3000, CURDATE());

COMMIT;


Session 2:
USE AirlineDB;

START TRANSACTION;

SELECT Status
FROM Seats
WHERE FlightID = 1
AND SeatNo = 'A2'
FOR UPDATE;

SELECT * FROM Seats
WHERE FlightID = 1
AND SeatNo = 'A2';

COMMIT;


Result:
- Session 1 locks the selected seat using FOR UPDATE.
- Session 2 waits until Session 1 completes.
- After Session 1 commits, Session 2 reads the updated seat status.
- Session 2 cannot book the already booked seat.
Conclusion: Row-level locking prevents two customers from booking the same seat simultaneously.
Q3. Produce a ranked report of passengers by fare per flight using RANK and DENSE_RANK and explain the difference with tied fares.
INSERT INTO Bookings
(FlightID, PassengerID, SeatNo, Fare, BookingDate)
VALUES
(1, 102, 'A3', 3000, CURDATE()),
(2, 103, 'B1', 4000, CURDATE());

SELECT
    b.FlightID,
    p.PassengerName,
    b.Fare,

    RANK() OVER (
        PARTITION BY b.FlightID
        ORDER BY b.Fare DESC
    ) AS FareRank,

    DENSE_RANK() OVER (
        PARTITION BY b.FlightID
        ORDER BY b.Fare DESC
    ) AS DenseRank

FROM Bookings b
JOIN Passengers p
ON b.PassengerID = p.PassengerID
ORDER BY b.FlightID, b.Fare DESC;


Difference:
RANK():
1, 1, 3

DENSE_RANK():
1, 1, 2


RANK skips the next rank after tied values. DENSE_RANK does not skip ranks.
Q4. Rewrite the report as a CTE and add a running total of revenue per flight using SUM() OVER (PARTITION BY ... ORDER BY ...).
WITH FlightRevenue AS (
    SELECT
        b.BookingID,
        b.FlightID,
        p.PassengerName,
        b.Fare,
        b.BookingDate
    FROM Bookings b
    JOIN Passengers p
    ON b.PassengerID = p.PassengerID
)
SELECT
    BookingID,
    FlightID,
    PassengerName,
    Fare,

    SUM(Fare) OVER (
        PARTITION BY FlightID
        ORDER BY BookingDate, BookingID
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS RunningRevenue

FROM FlightRevenue
ORDER BY FlightID, BookingDate, BookingID;


Q5. Use a correlated subquery to list passengers whose fare is above the average fare of their flight.
SELECT
    p.PassengerID,
    p.PassengerName,
    b.FlightID,
    b.Fare
FROM Passengers p
JOIN Bookings b
ON p.PassengerID = b.PassengerID
WHERE b.Fare > (
    SELECT AVG(b2.Fare)
    FROM Bookings b2
    WHERE b2.FlightID = b.FlightID
);
