CREATE DATABASE banking_management_system;

USE banking_management_system;
SHOW DATABASES;

-- BRANCH TABLE
CREATE TABLE branch (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    ifsc_code VARCHAR(20) NOT NULL UNIQUE,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    address VARCHAR(255),
    phone VARCHAR(15),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
SHOW CREATE TABLE branch;
DESCRIBE branch;

-- BRANCH DATA
INSERT INTO branch
(branch_name, ifsc_code, city, state, address, phone)
VALUES
('Durgapur Branch', 'NEXU0001001', 'Durgapur', 'West Bengal', 'City Center, Durgapur', '9876543210'),

('Kolkata Branch', 'NEXU0001002', 'Kolkata', 'West Bengal', 'Salt Lake, Kolkata', '9876543211'),

('Asansol Branch', 'NEXU0001003', 'Asansol', 'West Bengal', 'GT Road, Asansol', '9876543212'),

('Siliguri Branch', 'NEXU0001004', 'Siliguri', 'West Bengal', 'Hill Cart Road, Siliguri', '9876543213'),

('Delhi Branch', 'NEXU0001005', 'New Delhi', 'Delhi', 'Connaught Place, New Delhi', '9876543214');
SELECT * FROM branch;

-- CUSTOMER TABLE
CREATE TABLE customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male','Female','Other') NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE,
    house_no VARCHAR(20) NOT NULL,
    street VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    pin_code CHAR(6) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ACCOUNT TABLE
CREATE TABLE account (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_number BIGINT NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_type ENUM('Savings','Current','Fixed Deposit') NOT NULL,
    balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    status ENUM('Active','Frozen','Closed') DEFAULT 'Active',
    opened_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_account_customer
        FOREIGN KEY (customer_id)
        REFERENCES customer(customer_id),

    CONSTRAINT fk_account_branch
        FOREIGN KEY (branch_id)
        REFERENCES branch(branch_id),

    CONSTRAINT chk_balance
        CHECK (balance >= 0)
);

-- EMPLOYEE TABLE
CREATE TABLE employee (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    designation ENUM(
        'Branch Manager',
        'Assistant Manager',
        'Cashier',
        'Loan Officer',
        'Customer Service Executive',
        'Accountant'
    ) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE,
    hire_date DATE NOT NULL,
    status ENUM('Active','On Leave','Resigned') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_employee_branch
        FOREIGN KEY (branch_id)
        REFERENCES branch(branch_id),

    CONSTRAINT chk_salary
        CHECK (salary > 0)
);
SHOW CREATE TABLE employee;

-- CUSTOMER DATA
INSERT INTO customer
(first_name, last_name, date_of_birth, gender, phone, email, house_no, street, city, state, pin_code)
VALUES
('Rahul', 'Sharma', '1998-05-12', 'Male', '9876543201', 'rahul.sharma@nexusbank.com', '101', 'Park Street', 'Durgapur', 'West Bengal', '713201'),

('Priya', 'Das', '1999-08-21', 'Female', '9876543202', 'priya.das@nexusbank.com', '22A', 'Salt Lake Road', 'Kolkata', 'West Bengal', '700091'),

('Arjun', 'Roy', '1997-11-10', 'Male', '9876543203', 'arjun.roy@nexusbank.com', '56', 'GT Road', 'Asansol', 'West Bengal', '713301'),

('Sneha', 'Sen', '2000-02-18', 'Female', '9876543204', 'sneha.sen@nexusbank.com', '14B', 'Hill Cart Road', 'Siliguri', 'West Bengal', '734001'),

('Vikram', 'Singh', '1995-07-30', 'Male', '9876543205', 'vikram.singh@nexusbank.com', '89', 'MG Road', 'New Delhi', 'Delhi', '110001'),

('Ananya', 'Paul', '1998-09-14', 'Female', '9876543206', 'ananya.paul@nexusbank.com', '45', 'Bidhan Nagar', 'Durgapur', 'West Bengal', '713212'),

('Rohit', 'Gupta', '1996-04-09', 'Male', '9876543207', 'rohit.gupta@nexusbank.com', '78', 'College Street', 'Kolkata', 'West Bengal', '700073'),

('Megha', 'Roy', '2001-01-25', 'Female', '9876543208', 'megha.roy@nexusbank.com', '11', 'Burnpur Road', 'Asansol', 'West Bengal', '713304'),

('Karan', 'Mehta', '1994-06-16', 'Male', '9876543209', 'karan.mehta@nexusbank.com', '201', 'Sevoke Road', 'Siliguri', 'West Bengal', '734005'),

('Pooja', 'Verma', '1999-12-05', 'Female', '9876543215', 'pooja.verma@nexusbank.com', '302', 'Janpath', 'New Delhi', 'Delhi', '110001');
SELECT * FROM customer;

-- ACCOUNT DATA
INSERT INTO account
(account_number, customer_id, branch_id, account_type, balance, status, opened_date)
VALUES
(100000001, 1, 1, 'Savings', 25000.00, 'Active', '2026-01-15'),
(100000002, 2, 2, 'Savings', 18000.00, 'Active', '2026-02-10'),
(100000003, 3, 3, 'Current', 75000.00, 'Active', '2026-01-20'),
(100000004, 4, 4, 'Savings', 12000.00, 'Active', '2026-03-05'),
(100000005, 5, 5, 'Current', 150000.00, 'Active', '2026-02-18'),
(100000006, 6, 1, 'Savings', 35000.00, 'Active', '2026-04-01'),
(100000007, 7, 2, 'Savings', 22000.00, 'Active', '2026-03-12'),
(100000008, 8, 3, 'Current', 98000.00, 'Active', '2026-05-08'),
(100000009, 9, 4, 'Savings', 41000.00, 'Active', '2026-06-15'),
(100000010, 10, 5, 'Savings', 28000.00, 'Active', '2026-04-25');
SELECT * FROM account;
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    a.account_number,
    a.account_type,
    a.balance,
    b.branch_name
FROM customer c
JOIN account a
    ON c.customer_id = a.customer_id
JOIN branch b
    ON a.branch_id = b.branch_id;
SELECT * FROM employee;

-- EMPLOYEE DATA
INSERT INTO employee
(branch_id, first_name, last_name, designation, salary, phone, email, hire_date, status)
VALUES

-- Durgapur Branch
(1, 'Amit', 'Mukherjee', 'Branch Manager', 75000.00, '9000000001', 'amit.m@nexusbank.com', '2023-01-15', 'Active'),
(1, 'Neha', 'Roy', 'Cashier', 35000.00, '9000000002', 'neha.r@nexusbank.com', '2024-03-10', 'Active'),
(1, 'Suman', 'Das', 'Customer Service Executive', 32000.00, '9000000003', 'suman.d@nexusbank.com', '2024-06-12', 'Active'),

-- Kolkata Branch
(2, 'Sourav', 'Ghosh', 'Branch Manager', 76000.00, '9000000004', 'sourav.g@nexusbank.com', '2022-07-20', 'Active'),
(2, 'Priyanka', 'Sen', 'Cashier', 36000.00, '9000000005', 'priyanka.s@nexusbank.com', '2023-09-14', 'Active'),
(2, 'Pallavi', 'Das', 'Loan Officer', 45000.00, '9000000006', 'pallavi.d@nexusbank.com', '2023-11-05', 'Active'),

-- Asansol Branch
(3, 'Rakesh', 'Singh', 'Branch Manager', 78000.00, '9000000007', 'rakesh.s@nexusbank.com', '2021-09-12', 'Active'),
(3, 'Ankit', 'Roy', 'Cashier', 34000.00, '9000000008', 'ankit.r@nexusbank.com', '2024-01-22', 'Active'),
(3, 'Madhuri', 'Sen', 'Accountant', 42000.00, '9000000009', 'madhuri.s@nexusbank.com', '2023-08-14', 'Active'),

-- Siliguri Branch
(4, 'Vivek', 'Sharma', 'Branch Manager', 77000.00, '9000000010', 'vivek.s@nexusbank.com', '2022-04-25', 'Active'),
(4, 'Riya', 'Paul', 'Cashier', 34500.00, '9000000011', 'riya.p@nexusbank.com', '2024-02-18', 'Active'),
(4, 'Anjali', 'Paul', 'Customer Service Executive', 32500.00, '9000000012', 'anjali.p@nexusbank.com', '2024-05-11', 'Active'),

-- Delhi Branch
(5, 'Kunal', 'Verma', 'Branch Manager', 79000.00, '9000000013', 'kunal.v@nexusbank.com', '2020-12-01', 'Active'),
(5, 'Rohit', 'Mehta', 'Cashier', 35500.00, '9000000014', 'rohit.m@nexusbank.com', '2023-07-18', 'Active'),
(5, 'Pooja', 'Sharma', 'Loan Officer', 46000.00, '9000000015', 'pooja.s@nexusbank.com', '2022-10-09', 'Active');
