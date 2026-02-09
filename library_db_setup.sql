-- University Library Database Implementation
-- Student: Nour Ezzat

-- Create and use the database
DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db;
USE library_db;

-- 1. Author Table
CREATE TABLE Author (
    AuthorID INT AUTO_INCREMENT PRIMARY KEY,
    AuthorName VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Book Table
CREATE TABLE Book (
    ISBN VARCHAR(20) PRIMARY KEY,
    Title VARCHAR(255) NOT NULL,
    Edition VARCHAR(50),
    PublicationYear INT CHECK (PublicationYear >= 1000 AND PublicationYear <= 2100)
);

-- 3. BookAuthor Table (Many-to-Many)
CREATE TABLE BookAuthor (
    ISBN VARCHAR(20),
    AuthorID INT,
    PRIMARY KEY (ISBN, AuthorID),
    FOREIGN KEY (ISBN) REFERENCES Book(ISBN) ON DELETE CASCADE,
    FOREIGN KEY (AuthorID) REFERENCES Author(AuthorID) ON DELETE CASCADE
);

-- 4. Copy Table
CREATE TABLE Copy (
    CopyID INT AUTO_INCREMENT PRIMARY KEY,
    ISBN VARCHAR(20) NOT NULL,
    Status ENUM('Available', 'Loaned', 'Maintenance', 'Lost') DEFAULT 'Available',
    FOREIGN KEY (ISBN) REFERENCES Book(ISBN) ON DELETE CASCADE
);

-- 5. Member Table
CREATE TABLE Member (
    MemberID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Address VARCHAR(255),
    ContactDetails VARCHAR(100),
    Email VARCHAR(100) UNIQUE NOT NULL,
    RegistrationDate DATE DEFAULT (CURRENT_DATE)
);

-- 6. Staff Table
CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    ContactDetails VARCHAR(100)
);

-- 7. Loan Table
CREATE TABLE Loan (
    LoanID INT AUTO_INCREMENT PRIMARY KEY,
    CopyID INT NOT NULL,
    MemberID INT NOT NULL,
    StaffID INT NOT NULL,
    BorrowDate DATE NOT NULL DEFAULT (CURRENT_DATE),
    DueDate DATE NOT NULL,
    ReturnDate DATE,
    FineAmount DECIMAL(10, 2) DEFAULT 0.00,
    FOREIGN KEY (CopyID) REFERENCES Copy(CopyID),
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID),
    CONSTRAINT chk_dates CHECK (DueDate >= BorrowDate)
);

-- 8. Fine Table
CREATE TABLE Fine (
    FineID INT AUTO_INCREMENT PRIMARY KEY,
    LoanID INT NOT NULL,
    Amount DECIMAL(10, 2) NOT NULL,
    PaymentStatus ENUM('Unpaid', 'Paid') DEFAULT 'Unpaid',
    FOREIGN KEY (LoanID) REFERENCES Loan(LoanID)
);

-- INSERT SAMPLE DATA
INSERT INTO Author (AuthorName) VALUES 
('F. Scott Fitzgerald'), ('George Orwell'), ('J.R.R. Tolkien'), ('Harper Lee'), ('Jane Austen');

INSERT INTO Book (ISBN, Title, Edition, PublicationYear) VALUES 
('978-01', 'The Great Gatsby', '1st', 1925),
('978-02', '1984', 'Reprint', 1949),
('978-03', 'The Hobbit', 'Revised', 1937),
('978-04', 'To Kill a Mockingbird', '50th Anniv', 1960),
('978-05', 'Pride and Prejudice', 'Classic', 1813);

INSERT INTO BookAuthor (ISBN, AuthorID) VALUES 
('978-01', 1), ('978-02', 2), ('978-03', 3), ('978-04', 4), ('978-05', 5);

INSERT INTO Copy (ISBN, Status) VALUES 
('978-01', 'Available'), ('978-01', 'Loaned'), ('978-02', 'Loaned'), 
('978-03', 'Available'), ('978-04', 'Available'), ('978-05', 'Available');

INSERT INTO Member (Name, Address, ContactDetails, Email, RegistrationDate) VALUES 
('Alice Smith', '123 Maple St', '555-0101', 'alice@email.com', '2023-01-15'),
('Charlie Brown', '555 Pine Ave', '555-0202', 'charlie@email.com', '2023-03-20'),
('Diana Prince', '789 Oak Rd', '555-0303', 'diana@email.com', '2023-05-10'),
('John Doe', '321 Elm St', '555-0404', 'john@email.com', '2023-08-05');

INSERT INTO Staff (Name, Role, ContactDetails) VALUES 
('Bob Jones', 'Librarian', 'Ext 10'),
('Sarah Lee', 'Assistant', 'Ext 11'),
('Mike Ross', 'Manager', 'Ext 12');

INSERT INTO Loan (CopyID, MemberID, StaffID, BorrowDate, DueDate, ReturnDate, FineAmount) VALUES 
(2, 1, 1, '2023-10-01', '2023-10-15', NULL, 5.50),
(3, 2, 2, '2023-09-01', '2023-09-15', '2023-09-14', 0.00),
(1, 3, 1, '2023-11-01', '2023-11-15', '2023-11-20', 2.00);

INSERT INTO Fine (LoanID, Amount, PaymentStatus) VALUES 
(1, 5.50, 'Unpaid'),
(3, 2.00, 'Paid');

-- SAMPLE QUERIES
-- 1. Retrieve book titles along with their authors
SELECT b.Title, a.AuthorName, b.ISBN
FROM Book b
JOIN BookAuthor ba ON b.ISBN = ba.ISBN
JOIN Author a ON ba.AuthorID = a.AuthorID
ORDER BY b.Title;

-- 2. List active loans with member and book details
SELECT l.LoanID, m.Name AS MemberName, b.Title, l.DueDate
FROM Loan l
JOIN Member m ON l.MemberID = m.MemberID
JOIN Copy c ON l.CopyID = c.CopyID
JOIN Book b ON c.ISBN = b.ISBN
WHERE l.ReturnDate IS NULL;

-- 3. Combine lists of members and staff contact details
SELECT Name, ContactDetails, 'Member' AS Category FROM Member
UNION
SELECT Name, ContactDetails, 'Staff' AS Category FROM Staff;

-- 4. Identify members who have never borrowed a book
SELECT Name FROM Member
WHERE MemberID NOT IN (SELECT DISTINCT MemberID FROM Loan);

-- 5. Count copies per book
SELECT b.Title, COUNT(c.CopyID) AS TotalCopies
FROM Book b
JOIN Copy c ON b.ISBN = c.ISBN
GROUP BY b.Title
HAVING TotalCopies > 1;

-- 6. Calculate total and average fine amounts
SELECT SUM(FineAmount) AS TotalFines, AVG(FineAmount) AS AverageFine
FROM Loan
WHERE FineAmount > 0;

-- 7. List books by publication year
SELECT Title, PublicationYear
FROM Book
ORDER BY PublicationYear DESC;

-- 8. Find members with the highest total fines
SELECT m.Name, SUM(l.FineAmount) AS TotalOwed
FROM Member m
JOIN Loan l ON m.MemberID = l.MemberID
GROUP BY m.Name
ORDER BY TotalOwed DESC;
