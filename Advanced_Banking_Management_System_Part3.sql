USE banking_management_system;
DESCRIBE account;

CREATE VIEW vw_customer_account_details AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone,
    a.account_id,
    a.account_type,
    a.balance,
    b.branch_id,
    b.branch_name,
    b.city
FROM customer c
JOIN account a
ON c.customer_id = a.customer_id
JOIN branch b
ON a.branch_id = b.branch_id;
SELECT * FROM vw_customer_account_details;

-- View 2 – Employee Branch Details
CREATE VIEW vw_employee_branch_details AS
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.designation,
    e.salary,
    e.status,
    b.branch_name,
    b.city
FROM employee e
JOIN branch b
ON e.branch_id = b.branch_id;
SELECT * FROM vw_employee_branch_details;

DESCRIBE transaction_details;

-- View 3 – Transaction History
CREATE VIEW vw_transaction_history AS
SELECT
    td.transaction_id,
    a.account_number,
    td.transaction_type,
    td.amount,
    td.transaction_date,
    td.transaction_status,
    td.remarks
FROM transaction_details td
JOIN account a
ON td.account_id = a.account_id;
SELECT * FROM vw_transaction_history;

DESCRIBE loan;

-- View 4 – Loan Details
CREATE VIEW vw_loan_details AS
SELECT
    l.loan_id,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    l.loan_type,
    l.loan_amount,
    l.interest_rate,
    l.tenure_months,
    l.emi,
    l.loan_status,
    l.applied_date
FROM loan l
JOIN customer c
ON l.customer_id = c.customer_id;
SELECT * FROM vw_loan_details;

DESCRIBE card;

-- View 5 – Card Details
CREATE VIEW vw_card_details AS
SELECT
    cd.card_id,
    a.account_number,
    cd.card_number,
    cd.card_type,
    cd.expiry_date,
    cd.card_status,
    cd.issue_date
FROM card cd
JOIN account a
ON cd.account_id = a.account_id;
SELECT * FROM vw_card_details;

-- Procedure 1 – Deposit Money
DELIMITER //

CREATE PROCEDURE sp_deposit_money(
    IN p_account_id INT,
    IN p_amount DECIMAL(12,2)
)
BEGIN
    -- Update account balance
    UPDATE account
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    -- Record the transaction
    INSERT INTO transaction_details (
        account_id,
        transaction_type,
        amount,
        transaction_status,
        remarks
    )
    VALUES (
        p_account_id,
        'Deposit',
        p_amount,
        'Success',
        'Cash Deposit'
    );
END //

DELIMITER ;
CALL sp_deposit_money(1, 5000);
SELECT * FROM account WHERE account_id = 1;
SELECT * FROM transaction_details
ORDER BY transaction_id DESC
LIMIT 1;

-- Procedure 2 – Withdraw Money
DELIMITER //

CREATE PROCEDURE sp_withdraw_money(
    IN p_account_id INT,
    IN p_amount DECIMAL(12,2)
)
BEGIN
    DECLARE current_balance DECIMAL(12,2);

    SELECT balance
    INTO current_balance
    FROM account
    WHERE account_id = p_account_id;

    IF current_balance >= p_amount THEN

        UPDATE account
        SET balance = balance - p_amount
        WHERE account_id = p_account_id;

        INSERT INTO transaction_details(
            account_id,
            transaction_type,
            amount,
            transaction_status,
            remarks
        )
        VALUES(
            p_account_id,
            'Withdrawal',
            p_amount,
            'Success',
            'Cash Withdrawal'
        );

    ELSE

        INSERT INTO transaction_details(
            account_id,
            transaction_type,
            amount,
            transaction_status,
            remarks
        )
        VALUES(
            p_account_id,
            'Withdrawal',
            p_amount,
            'Failed',
            'Insufficient Balance'
        );

    END IF;

END //

DELIMITER ;
CALL sp_withdraw_money(1,1000);
SELECT balance
FROM account
WHERE account_id = 1;
SELECT *
FROM transaction_details
ORDER BY transaction_id DESC
LIMIT 1;

-- Procedure 3 – Transfer Money
DELIMITER //

CREATE PROCEDURE sp_transfer_money(
    IN p_sender_account INT,
    IN p_receiver_account INT,
    IN p_amount DECIMAL(12,2)
)
BEGIN
    DECLARE sender_balance DECIMAL(12,2);

    -- Get sender balance
    SELECT balance
    INTO sender_balance
    FROM account
    WHERE account_id = p_sender_account;

    IF sender_balance >= p_amount THEN

        -- Deduct from sender
        UPDATE account
        SET balance = balance - p_amount
        WHERE account_id = p_sender_account;

        -- Add to receiver
        UPDATE account
        SET balance = balance + p_amount
        WHERE account_id = p_receiver_account;

        -- Sender transaction
        INSERT INTO transaction_details(
            account_id,
            transaction_type,
            amount,
            transaction_status,
            remarks
        )
        VALUES(
            p_sender_account,
            'Transfer',
            p_amount,
            'Success',
            'Amount Sent'
        );

        -- Receiver transaction
        INSERT INTO transaction_details(
            account_id,
            transaction_type,
            amount,
            transaction_status,
            remarks
        )
        VALUES(
            p_receiver_account,
            'Transfer',
            p_amount,
            'Success',
            'Amount Received'
        );

    ELSE

        INSERT INTO transaction_details(
            account_id,
            transaction_type,
            amount,
            transaction_status,
            remarks
        )
        VALUES(
            p_sender_account,
            'Transfer',
            p_amount,
            'Failed',
            'Insufficient Balance'
        );

    END IF;

END //

DELIMITER ;
CALL sp_transfer_money(1, 2, 2000);
SELECT account_id, account_number, balance
FROM account
WHERE account_id = 1;
SELECT account_id, account_number, balance
FROM account
WHERE account_id = 2;
SELECT *
FROM transaction_details
ORDER BY transaction_id DESC
LIMIT 2;

-- Procedure 4 – Apply Loan
DELIMITER //

CREATE PROCEDURE sp_apply_loan(
    IN p_customer_id INT,
    IN p_loan_type VARCHAR(50),
    IN p_loan_amount DECIMAL(12,2),
    IN p_interest_rate DECIMAL(5,2),
    IN p_tenure_months INT,
    IN p_emi DECIMAL(12,2)
)
BEGIN

    INSERT INTO loan(
        customer_id,
        loan_type,
        loan_amount,
        interest_rate,
        tenure_months,
        emi,
        loan_status,
        applied_date
    )
    VALUES(
        p_customer_id,
        p_loan_type,
        p_loan_amount,
        p_interest_rate,
        p_tenure_months,
        p_emi,
        'Pending',
        CURDATE()
    );

END //

DELIMITER ;
CALL sp_apply_loan(1, 'Home', 500000, 8.5, 60, 10258.75);
SELECT *
FROM loan
ORDER BY loan_id DESC
LIMIT 1;

-- Procedure 5 – Block Card
DELIMITER //

CREATE PROCEDURE sp_block_card(
    IN p_card_id INT
)
BEGIN
    UPDATE card
    SET card_status = 'Blocked'
    WHERE card_id = p_card_id;
END //

DELIMITER ;
CALL sp_block_card(1);
SELECT
    card_id,
    card_number,
    card_status
FROM card
WHERE card_id = 1;

-- Function 1 – Get Account Balance
DELIMITER //

CREATE FUNCTION fn_get_balance(
    p_account_id INT
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN

    DECLARE v_balance DECIMAL(12,2);

    SELECT balance
    INTO v_balance
    FROM account
    WHERE account_id = p_account_id;

    RETURN v_balance;

END //

DELIMITER ;
SELECT fn_get_balance(1) AS Account_Balance;
CALL sp_deposit_money(1,500);
SELECT fn_get_balance(1);

-- Function 2 – Total Transactions
DELIMITER //

CREATE FUNCTION fn_total_transactions(
    p_account_id INT
)
RETURNS INT
DETERMINISTIC
BEGIN

    DECLARE v_total INT;

    SELECT COUNT(*)
    INTO v_total
    FROM transaction_details
    WHERE account_id = p_account_id;

    RETURN v_total;

END //

DELIMITER ;
SELECT fn_total_transactions(1) AS Total_Transactions;

DESCRIBE customer;

-- Function 3 – Customer Age
DELIMITER //

CREATE FUNCTION fn_customer_age(
    p_customer_id INT
)
RETURNS INT
DETERMINISTIC
BEGIN

    DECLARE v_age INT;

    SELECT TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE())
    INTO v_age
    FROM customer
    WHERE customer_id = p_customer_id;

    RETURN v_age;

END //

DELIMITER ;
SELECT fn_customer_age(1) AS Customer_Age;

-- Function 4 – Calculate Interest
DELIMITER //

CREATE FUNCTION fn_calculate_interest(
    p_principal DECIMAL(12,2),
    p_rate DECIMAL(5,2),
    p_years INT
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN

    DECLARE v_interest DECIMAL(12,2);

    SET v_interest = (p_principal * p_rate * p_years) / 100;

    RETURN v_interest;

END //

DELIMITER ;
SELECT fn_calculate_interest(500000, 8.5, 5) AS Interest_Amount;

-- Function 5 – Active Loans
DELIMITER //

CREATE FUNCTION fn_active_loans(
    p_customer_id INT
)
RETURNS INT
DETERMINISTIC
BEGIN

    DECLARE v_total INT;

    SELECT COUNT(*)
    INTO v_total
    FROM loan
    WHERE customer_id = p_customer_id
      AND loan_status = 'Approved';

    RETURN v_total;

END //

DELIMITER ;
SELECT fn_active_loans(1) AS Active_Loans;

-- Trigger 1 – Prevent Negative Balance
DELIMITER //

CREATE TRIGGER trg_prevent_negative_balance
BEFORE UPDATE ON account
FOR EACH ROW
BEGIN

    IF NEW.balance < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient Balance';
    END IF;

END //

DELIMITER ;
UPDATE account
SET balance = -500
WHERE account_id = 1;

-- Trigger 2 – Log Card Status Changes
CREATE TABLE card_status_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    card_id INT,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER trg_card_status_log
AFTER UPDATE ON card
FOR EACH ROW
BEGIN
    IF OLD.card_status <> NEW.card_status THEN
        INSERT INTO card_status_log (
            card_id,
            old_status,
            new_status
        )
        VALUES (
            OLD.card_id,
            OLD.card_status,
            NEW.card_status
        );
    END IF;
END //

DELIMITER ;
UPDATE card
SET card_status = 'Blocked'
WHERE card_id = 2;
SELECT * FROM card_status_log;

-- Trigger 3 – Loan Approval Log
CREATE TABLE loan_approval_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT,
    customer_id INT,
    approved_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER trg_loan_approval_log
AFTER UPDATE ON loan
FOR EACH ROW
BEGIN
    IF OLD.loan_status <> 'Approved'
       AND NEW.loan_status = 'Approved' THEN

        INSERT INTO loan_approval_log(
            loan_id,
            customer_id
        )
        VALUES(
            NEW.loan_id,
            NEW.customer_id
        );

    END IF;
END //

DELIMITER ;
UPDATE loan
SET loan_status = 'Approved'
WHERE loan_id = 1;
SELECT * FROM loan_approval_log;
SELECT loan_id, customer_id, loan_status
FROM loan;
UPDATE loan
SET loan_status = 'Approved'
WHERE loan_id = 3;

-- Trigger 4 – Transaction Status Log
CREATE TABLE transaction_status_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER trg_transaction_status_log
AFTER UPDATE ON transaction_details
FOR EACH ROW
BEGIN
    IF OLD.transaction_status <> NEW.transaction_status THEN
        INSERT INTO transaction_status_log (
            transaction_id,
            old_status,
            new_status
        )
        VALUES (
            OLD.transaction_id,
            OLD.transaction_status,
            NEW.transaction_status
        );
    END IF;
END //

DELIMITER ;

UPDATE transaction_details
SET transaction_status = 'Success'
WHERE transaction_id = 11;
SELECT * FROM transaction_status_log;
UPDATE transaction_details
SET transaction_status = 'Success'
WHERE transaction_id = 5;
SELECT transaction_id, transaction_status
FROM transaction_details;

-- Trigger 5 – Account Status Log
CREATE TABLE account_status_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DELIMITER //

CREATE TRIGGER trg_account_status_log
AFTER UPDATE ON account
FOR EACH ROW
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO account_status_log (
            account_id,
            old_status,
            new_status
        )
        VALUES (
            OLD.account_id,
            OLD.status,
            NEW.status
        );
    END IF;
END //

DELIMITER ;
SELECT account_id, status
FROM account;
UPDATE account
SET status = 'Frozen'
WHERE account_id = 3;
SELECT * FROM account_status_log;

-- Advanced Query 1 – Top 5 Highest Balance Accounts
SELECT
    account_id,
    account_number,
    balance
FROM account
ORDER BY balance DESC
LIMIT 5;

-- Advanced Query 2 – Total Balance by Branch
SELECT
    b.branch_name,
    SUM(a.balance) AS total_balance
FROM account a
JOIN branch b
ON a.branch_id = b.branch_id
GROUP BY b.branch_name;

-- Advanced Query 3 – Total Transactions by Account
SELECT
    account_id,
    COUNT(*) AS total_transactions
FROM transaction_details
GROUP BY account_id
ORDER BY total_transactions DESC;

-- Advanced Query 4 – Customers Having More Than One Account
SELECT
    customer_id,
    COUNT(account_id) AS total_accounts
FROM account
GROUP BY customer_id
HAVING COUNT(account_id) > 1;

-- Advanced Query 5 – Pending Loans
SELECT
    loan_id,
    customer_id,
    loan_amount,
    loan_status
FROM loan
WHERE loan_status = 'Pending';

-- Query 6 – Highest Loan Amount
SELECT
    loan_id,
    customer_id,
    loan_amount
FROM loan
ORDER BY loan_amount DESC
LIMIT 1;

-- Query 7 – Total Balance of Each Customer
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(a.balance) AS total_balance
FROM customer c
JOIN account a
ON c.customer_id = a.customer_id
GROUP BY c.customer_id, customer_name;

-- Query 8 – Employees Working in Each Branch
SELECT
    b.branch_name,
    COUNT(e.employee_id) AS total_employees
FROM branch b
LEFT JOIN employee e
ON b.branch_id = e.branch_id
GROUP BY b.branch_name;

-- Query 9 – Successful Transactions Only
SELECT
    transaction_id,
    account_id,
    transaction_type,
    amount
FROM transaction_details
WHERE transaction_status = 'Success';

-- Query 10 – Customers Without Loans
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name
FROM customer c
LEFT JOIN loan l
ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL;