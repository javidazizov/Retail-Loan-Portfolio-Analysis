-- Cədvəllər üzrə qeydlərin sayının yoxlanılması.
-- Məhdudiyyətlərin və onların aktivlik statusunun yoxlanılması.
-- Kredit məbləği, faiz dərəcəsi və müddət üzrə keyfiyyət yoxlamaları.
-- Snapshot məlumatlarının tamlığının yoxlanılması.
-- Snapshot qeydi olmayan kreditlərin status üzrə müəyyən edilməsi.

SELECT 'CLIENTS' AS table_name, COUNT(*) AS total_rows FROM clients
UNION ALL SELECT 'BRANCHES', COUNT(*) FROM branches
UNION ALL SELECT 'LOANS', COUNT(*) FROM loans
UNION ALL SELECT 'LOAN_SNAPSHOT', COUNT(*) FROM loan_snapshot;

-- Məhdudiyyətlərin və onların aktivlik statusunun yoxlanılması.
SELECT table_name, constraint_name, constraint_type, status
FROM user_constraints
WHERE table_name IN ('CLIENTS', 'BRANCHES', 'LOANS', 'LOAN_SNAPSHOT')
ORDER BY table_name, constraint_type, constraint_name;

-- Kredit məbləği, faiz dərəcəsi və müddət üzrə yoxlamalar.
SELECT
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_amount < 500 OR loan_amount > 40000 THEN 1 ELSE 0 END)
        AS incorrect_amounts,
    SUM(CASE WHEN MOD(loan_amount, 100) <> 0 THEN 1 ELSE 0 END)
        AS amounts_not_rounded,
    SUM(CASE WHEN interest_rate < 10 OR interest_rate > 30 THEN 1 ELSE 0 END)
        AS incorrect_rates,
    SUM(CASE WHEN term_months < 3 OR term_months > 59 THEN 1 ELSE 0 END)
        AS incorrect_terms
FROM loans;

-- Snapshot məlumatlarının tamlığının yoxlanılması.
SELECT
    COUNT(*) AS total_snapshots,
    COUNT(DISTINCT loan_id) AS loans_with_snapshot,
    COUNT(DISTINCT report_date) AS reporting_dates,
    SUM(CASE WHEN outstanding_balance IS NULL THEN 1 ELSE 0 END) AS null_balances,
    SUM(CASE WHEN days_past_due IS NULL THEN 1 ELSE 0 END) AS null_dpd
FROM loan_snapshot;

-- Snapshot qeydi olmayan kreditlərin status üzrə bölgüsü.
SELECT
    l.status,
    COUNT(*) AS loans_without_snapshot,
    SUM(l.loan_amount) AS original_loan_amount
FROM loans l
LEFT JOIN loan_snapshot s ON l.loan_id = s.loan_id
WHERE s.loan_id IS NULL
GROUP BY l.status
ORDER BY loans_without_snapshot DESC;
