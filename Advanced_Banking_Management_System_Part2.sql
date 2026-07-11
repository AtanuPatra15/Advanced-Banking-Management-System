USE banking_management_system;

-- TRANSACTION TABLE
CREATE TABLE Transaction_Details (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    transaction_type ENUM('Deposit','Withdrawal','Transfer') NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    transaction_status ENUM('Success','Pending','Failed') DEFAULT 'Success',
    remarks VARCHAR(100),

    CONSTRAINT fk_transaction_account
        FOREIGN KEY (account_id)
        REFERENCES Account(account_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);
SELECT account_id FROM Account;

-- TRANSACTION DATA
INSERT INTO Transaction_Details
(account_id, transaction_type, amount, transaction_status, remarks)
VALUES
(1, 'Deposit',    50000.00, 'Success', 'Salary Credit'),
(2, 'Withdrawal',  5000.00, 'Success', 'ATM Cash Withdrawal'),
(3, 'Transfer',   12000.00, 'Success', 'NEFT Transfer'),
(4, 'Deposit',    25000.00, 'Success', 'Cash Deposit'),
(5, 'Withdrawal',  2000.00, 'Pending', 'ATM Withdrawal'),
(6, 'Transfer',    8000.00, 'Success', 'UPI Transfer'),
(7, 'Deposit',    15000.00, 'Success', 'Cheque Deposit'),
(8, 'Withdrawal', 10000.00, 'Failed',  'Insufficient Balance'),
(9, 'Transfer',    5500.00, 'Success', 'IMPS Transfer'),
(10,'Deposit',    30000.00, 'Success', 'Bonus Credit'),
(1, 'Withdrawal',  7000.00, 'Success', 'Shopping Payment'),
(2, 'Transfer',    4000.00, 'Success', 'Mobile Banking Transfer'),
(3, 'Deposit',    18000.00, 'Success', 'Interest Credit'),
(4, 'Withdrawal',  3500.00, 'Success', 'Restaurant Payment'),
(5, 'Transfer',    9000.00, 'Pending', 'RTGS Transfer');
SELECT * FROM Transaction_Details;

-- BENEFICIARY TABLE
CREATE TABLE Beneficiary (
    beneficiary_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    beneficiary_name VARCHAR(100) NOT NULL,
    beneficiary_account_no BIGINT NOT NULL,
    bank_name VARCHAR(100) NOT NULL,
    ifsc_code VARCHAR(20) NOT NULL,
    nickname VARCHAR(50),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_beneficiary_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
DESCRIBE Beneficiary;

-- BENEFICIARY DATA
INSERT INTO Beneficiary
(customer_id, beneficiary_name, beneficiary_account_no, bank_name, ifsc_code, nickname)
VALUES
(1, 'Rahul Sharma', 987654321001, 'State Bank of India', 'SBIN0001001', 'Rahul'),
(2, 'Priya Das', 987654321002, 'HDFC Bank', 'HDFC0002002', 'Priya'),
(3, 'Amit Roy', 987654321003, 'ICICI Bank', 'ICIC0003003', 'Amit'),
(4, 'Sneha Paul', 987654321004, 'Axis Bank', 'UTIB0004004', 'Sneha'),
(5, 'Arjun Singh', 987654321005, 'Punjab National Bank', 'PUNB0005005', 'Arjun'),
(6, 'Neha Gupta', 987654321006, 'Bank of Baroda', 'BARB0006006', 'Neha'),
(7, 'Rohit Sen', 987654321007, 'Canara Bank', 'CNRB0007007', 'Rohit'),
(8, 'Ananya Bose', 987654321008, 'Union Bank of India', 'UBIN0008008', 'Ananya'),
(9, 'Vikram Patel', 987654321009, 'Indian Bank', 'IDIB0009009', 'Vikram'),
(10, 'Pooja Verma', 987654321010, 'Kotak Mahindra Bank', 'KKBK0010010', 'Pooja');
SELECT * FROM Beneficiary;

-- LOAN TABLE
CREATE TABLE Loan (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    loan_type ENUM('Home','Personal','Education','Vehicle') NOT NULL,
    loan_amount DECIMAL(12,2) NOT NULL CHECK (loan_amount > 0),
    interest_rate DECIMAL(5,2) NOT NULL,
    tenure_months INT NOT NULL,
    emi DECIMAL(12,2) NOT NULL,
    loan_status ENUM('Approved','Pending','Rejected','Closed') DEFAULT 'Pending',
    applied_date DATE DEFAULT (CURRENT_DATE),

    CONSTRAINT fk_loan_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);
DESCRIBE Loan;

-- LOAN DATA
INSERT INTO Loan
(customer_id, loan_type, loan_amount, interest_rate, tenure_months, emi, loan_status)
VALUES
(1, 'Home',      2500000.00, 8.50, 240, 21696.00, 'Approved'),
(2, 'Personal',   500000.00, 11.00, 60, 10871.00, 'Approved'),
(3, 'Education',  800000.00, 9.25, 84, 12925.00, 'Pending'),
(4, 'Vehicle',    700000.00, 9.75, 60, 14772.00, 'Approved'),
(5, 'Personal',   300000.00, 12.00, 48, 7900.00, 'Rejected'),
(6, 'Home',      3500000.00, 8.25, 300, 27978.00, 'Approved'),
(7, 'Education', 1000000.00, 8.75, 96, 14250.00, 'Pending'),
(8, 'Vehicle',    900000.00, 9.50, 72, 16450.00, 'Approved'),
(9, 'Personal',   400000.00, 10.75, 36, 13060.00, 'Closed'),
(10,'Home',      1800000.00, 8.40, 180, 17540.00, 'Approved');
SELECT * FROM Loan;

-- CARD TABLE
CREATE TABLE card (
    card_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    card_number CHAR(16) NOT NULL UNIQUE,
    card_type ENUM('Debit','Credit') NOT NULL,
    expiry_date DATE NOT NULL,
    cvv CHAR(3) NOT NULL,
    card_status ENUM('Active','Blocked','Expired') DEFAULT 'Active',
    issue_date DATE DEFAULT (CURRENT_DATE),

    CONSTRAINT fk_card_account
        FOREIGN KEY (account_id)
        REFERENCES Account(account_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);
DESCRIBE Card;

-- CARD DATA
INSERT INTO Card
(account_id, card_number, card_type, expiry_date, cvv, card_status)
VALUES
(1, '4567123412341001', 'Debit',  '2030-12-31', '123', 'Active'),
(2, '4567123412341002', 'Credit', '2029-11-30', '234', 'Active'),
(3, '4567123412341003', 'Debit',  '2031-06-30', '345', 'Active'),
(4, '4567123412341004', 'Credit', '2028-09-30', '456', 'Blocked'),
(5, '4567123412341005', 'Debit',  '2032-03-31', '567', 'Active'),
(6, '4567123412341006', 'Credit', '2030-08-31', '678', 'Active'),
(7, '4567123412341007', 'Debit',  '2029-05-31', '789', 'Expired'),
(8, '4567123412341008', 'Credit', '2031-10-31', '890', 'Active'),
(9, '4567123412341009', 'Debit',  '2030-01-31', '901', 'Blocked'),
(10,'4567123412341010', 'Credit', '2032-07-31', '112', 'Active');
SELECT * FROM Card;
