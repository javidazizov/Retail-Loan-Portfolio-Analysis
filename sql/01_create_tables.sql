-- Pərakəndə kredit portfelinin təhlili
-- Oracle SQL | Layihənin cədvəl strukturu
-- Bu skripti yalnız boş Oracle sxemində icra edin.

CREATE TABLE clients (
    client_id NUMBER PRIMARY KEY,
    age NUMBER(3),
    gender VARCHAR2(10),
    income NUMBER(12,2),
    region VARCHAR2(50),
    CONSTRAINT chk_client_age CHECK (age BETWEEN 18 AND 100),
    CONSTRAINT chk_client_gender CHECK (gender IN ('MALE', 'FEMALE')),
    CONSTRAINT chk_client_income CHECK (income >= 0)
);

CREATE TABLE branches (
    branch_id NUMBER PRIMARY KEY,
    branch_name VARCHAR2(100) NOT NULL,
    region VARCHAR2(50) NOT NULL
);

CREATE TABLE loans (
    loan_id NUMBER PRIMARY KEY,
    client_id NUMBER NOT NULL,
    branch_id NUMBER NOT NULL,
    loan_amount NUMBER(12,2) NOT NULL,
    interest_rate NUMBER(5,2),
    loan_date DATE NOT NULL,
    status VARCHAR2(20),
    term_months NUMBER(2),
    closed_date DATE,
    CONSTRAINT fk_loan_client FOREIGN KEY (client_id) REFERENCES clients(client_id),
    CONSTRAINT fk_loan_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT chk_loan_amount CHECK (loan_amount BETWEEN 500 AND 40000),
    CONSTRAINT chk_interest_rate CHECK (interest_rate BETWEEN 10 AND 30),
    CONSTRAINT chk_loan_term CHECK (term_months BETWEEN 3 AND 59)
);

CREATE TABLE loan_snapshot (
    loan_id NUMBER NOT NULL,
    report_date DATE NOT NULL,
    outstanding_balance NUMBER(12,2),
    days_past_due NUMBER(5),
    CONSTRAINT pk_loan_snapshot PRIMARY KEY (loan_id, report_date),
    CONSTRAINT fk_snapshot_loan FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    CONSTRAINT chk_outstanding CHECK (outstanding_balance >= 0),
    CONSTRAINT chk_days_past_due CHECK (days_past_due >= 0)
);
