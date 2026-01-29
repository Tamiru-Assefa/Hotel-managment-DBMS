CREATE DATABASE HotelReservationDB2;

USE HotelReservationDB;

CREATE TABLE RoomType (
    room_type_id INT IDENTITY PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    base_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT CHK_RoomType_BasePrice CHECK (base_price > 0)
);

INSERT INTO RoomType (type_name, description, base_price)
VALUES 
('Single', 'Single bed room', 100.00),
('Double', 'Double bed room', 150.00);

CREATE TABLE Room (
    room_id INT IDENTITY PRIMARY KEY,
    room_number VARCHAR(10) NOT NULL UNIQUE,
    floor INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Available',
    max_occupancy INT NOT NULL,
    room_type_id INT NOT NULL,

    CONSTRAINT CHK_Room_MaxOccupancy CHECK (max_occupancy > 0),
    FOREIGN KEY (room_type_id)
    REFERENCES RoomType(room_type_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);

INSERT INTO Room (room_number, floor, status, max_occupancy, room_type_id)
VALUES
('101', 1, 'Available', 1, 1),
('102', 1, 'Available', 2, 2);

CREATE TABLE [User] (
    user_id INT IDENTITY PRIMARY KEY,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL,
    account_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    last_login DATETIME
);

INSERT INTO [User] (password, role)
VALUES ('Admin@123', 'Admin'),
       ('Staff@123', 'Staff');



CREATE TABLE Employee (
    employee_id INT IDENTITY PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    user_id INT NOT NULL UNIQUE,

    CONSTRAINT CHK_Employee_Salary CHECK (salary > 0),
    FOREIGN KEY (user_id) REFERENCES [User](user_id)
);


INSERT INTO Employee (first_name, last_name, hire_date, salary, user_id)
VALUES
('Alice', 'Smith', '2025-01-01', 2000.00, 1),
('Bob', 'Johnson', '2025-02-01', 1800.00, 2);

CREATE TABLE Guest (
    guest_id INT IDENTITY PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20),
    email VARCHAR(100),
    id_number VARCHAR(50) NOT NULL UNIQUE,
    registration_date DATE NOT NULL DEFAULT GETDATE()
);


INSERT INTO Guest (first_name, last_name, phone_number, email, id_number)
VALUES
('John', 'Doe', '0912345678', 'john@example.com', 'ID12345'),
('Jane', 'Doe', '0918765432', 'jane@example.com', 'ID67890');


CREATE TABLE Address (
    address_id INT IDENTITY PRIMARY KEY,
    street VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50),
    zipcode VARCHAR(20),
    country VARCHAR(50) NOT NULL,

    guest_id INT NULL UNIQUE,
    employee_id INT NULL UNIQUE,

    FOREIGN KEY (guest_id) REFERENCES Guest(guest_id) ON DELETE CASCADE,
    FOREIGN KEY (employee_id) REFERENCES Employee(employee_id) ON DELETE CASCADE
);


INSERT INTO Address 
    (street, city, state, zipcode, country, guest_id, employee_id)
VALUES
('123 Main St', 'Addis Ababa', 'Addis Ababa', '1000', 'Ethiopia', 1, NULL),
('456 Maple Ave', 'Addis Ababa', 'Addis Ababa', '1001', 'Ethiopia', 2, NULL);



CREATE TABLE Reservation (
    reservation_id INT IDENTITY PRIMARY KEY,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    reservation_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    room_id INT NOT NULL,
    guest_id INT NOT NULL,
    employee_id INT NOT NULL,

    CONSTRAINT CHK_Reservation_Dates CHECK (check_out_date > check_in_date),
    FOREIGN KEY (room_id) REFERENCES Room(room_id),
    FOREIGN KEY (guest_id) REFERENCES Guest(guest_id),
    FOREIGN KEY (employee_id) REFERENCES Employee(employee_id)
);


INSERT INTO Reservation (check_in_date, check_out_date, reservation_status, room_id, guest_id, employee_id)
VALUES
('2026-01-10', '2026-01-12', 'Confirmed', 1, 1, 1),
('2026-01-15', '2026-01-18', 'Pending', 2, 2, 2);


CREATE TABLE Service (
    service_id INT IDENTITY PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    current_price DECIMAL(10,2) NOT NULL,
    category VARCHAR(50),
    CONSTRAINT CHK_Service_Price CHECK (current_price > 0)
);

INSERT INTO Service (service_name, description, current_price, category)
VALUES
('Room Cleaning', 'Daily room cleaning', 20.00, 'Housekeeping'),
('Breakfast', 'Buffet breakfast', 15.00, 'Food');

CREATE TABLE ServiceUsage (
    usage_id INT IDENTITY PRIMARY KEY,
    usage_date DATE NOT NULL DEFAULT GETDATE(),
    quantity INT NOT NULL,
    price_at_time DECIMAL(10,2) NOT NULL,
    reservation_id INT NOT NULL,
    service_id INT NOT NULL,
    CONSTRAINT CHK_ServiceUsage_Quantity CHECK (quantity > 0),
    FOREIGN KEY (reservation_id) REFERENCES Reservation(reservation_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES Service(service_id)
);

-
INSERT INTO ServiceUsage (usage_date, quantity, price_at_time, reservation_id, service_id)
VALUES
('2026-01-10', 1, 20.00, 1, 1),
('2026-01-15', 2, 30.00, 2, 2);


CREATE TABLE ReservationAudit (
    audit_id INT IDENTITY PRIMARY KEY,
    reservation_id INT,
    action_type VARCHAR(10),
    action_date DATETIME DEFAULT GETDATE(),
    performed_by VARCHAR(50),
    old_check_in DATE NULL,
    old_check_out DATE NULL,
    new_check_in DATE NULL,
    new_check_out DATE NULL
);

INSERT INTO ReservationAudit (reservation_id, action_type, performed_by, old_check_in, old_check_out, new_check_in, new_check_out)
VALUES
(1, 'INSERT', 'admin1', NULL, NULL, '2026-01-10', '2026-01-12'),
(2, 'INSERT', 'staff1', NULL, NULL, '2026-01-15', '2026-01-18');


SELECT * FROM RoomType;
SELECT * FROM Room;
SELECT * FROM [User];
SELECT * FROM Employee;
SELECT * FROM Guest;
SELECT * FROM Address;
SELECT * FROM Reservation;
SELECT * FROM Service;
SELECT * FROM ServiceUsage;
SELECT * FROM ReservationAudit;


BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Reservation 
        (check_in_date, check_out_date, reservation_status, room_id, guest_id, employee_id)
    VALUES 
        ('2026-01-20','2026-01-25','Confirmed', 1, 2, 1);

    UPDATE Room 
    SET status = 'Reserved' 
    WHERE room_id = 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
END CATCH;


CREATE ROLE AdminRole;
CREATE ROLE ReceptionistRole;
CREATE ROLE GuestRole;

GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO AdminRole;
GRANT SELECT, INSERT, UPDATE ON Guest TO ReceptionistRole;
GRANT SELECT, INSERT, UPDATE ON Reservation TO ReceptionistRole;
GRANT SELECT ON Room TO GuestRole;

CREATE PROCEDURE sp_CreateReservation
    @CheckIn DATE,
    @CheckOut DATE,
    @RoomID INT,
    @GuestID INT,
    @EmployeeID INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO Reservation (check_in_date, check_out_date, reservation_status, room_id, guest_id, employee_id)
        VALUES (@CheckIn, @CheckOut, 'Confirmed', @RoomID, @GuestID, @EmployeeID);

        UPDATE Room SET status='Reserved' WHERE room_id=@RoomID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW; 
    END CATCH;
END;

EXEC sp_CreateReservation @CheckIn='2026-06-20', @CheckOut='2026-06-25', @RoomID=1, @GuestID=2, @EmployeeID=2;


CREATE TRIGGER trg_PreventDoubleBooking
ON Reservation
AFTER INSERT
AS
BEGIN
    IF EXISTS (SELECT * FROM Reservation r JOIN inserted i
        ON r.room_id=i.room_id
        WHERE i.check_in_date<r.check_out_date
          AND i.check_out_date>r.check_in_date)
    BEGIN
        ROLLBACK;
        RAISERROR('Room already booked',16,1);
    END
END;


CREATE TRIGGER trg_Reservation_Insert_Audit
ON Reservation
AFTER INSERT
AS
BEGIN
    INSERT INTO ReservationAudit (reservation_id, action_type, new_check_in, new_check_out)
    SELECT reservation_id, 'INSERT', check_in_date, check_out_date
    FROM inserted;
END;

CREATE TRIGGER trg_Reservation_Update_Audit
ON Reservation
AFTER UPDATE
AS
BEGIN
    INSERT INTO ReservationAudit 
        (reservation_id, action_type, old_check_in, old_check_out, new_check_in, new_check_out)
    SELECT 
        i.reservation_id,
        'UPDATE',
        d.check_in_date,
        d.check_out_date,
        i.check_in_date,
        i.check_out_date
    FROM inserted i
    JOIN deleted d ON i.reservation_id = d.reservation_id;
END;

CREATE TRIGGER trg_Reservation_Delete_Audit
ON Reservation
AFTER DELETE
AS
BEGIN
    INSERT INTO ReservationAudit (reservation_id, action_type, old_check_in, old_check_out)
    SELECT reservation_id, 'DELETE', check_in_date, check_out_date
    FROM deleted;
END;




/*	-----------------St. Mary’s University--------------------
		      Department of Computer Science 
			        Advanced Database 
 
          Hotel Reservation Database Management System 
                      


					Section: E (RCD/E/2016) 
 
      Name                                  ID No.  
 
   
5. Hussam Hussein                     RCD/1132/2016 
6. Kiram Tewodros                     RCD/1136/2016   
7. Bamlak Tadele                      RCD/1202/2016  
8. Tamiru Assefa                      RCD/1153/2016 
 
 
					Submission Date: Jan-03-2026 
					Submitted to :  Mr. Addisu Anbessa 

                    */