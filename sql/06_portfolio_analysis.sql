-- Aktiv kredit portfelinin regionlar üzrə təhlili.
-- Aktiv portfelin 10%-dən az payına malik filialların müəyyən edilməsi.
-- Filiallar üzrə defolt səviyyəsinin hesablanması.
-- Hər kredit üzrə mövcud olan ən son snapshot əsasında DPD kateqoriyalarının təhlili.

SELECT
    b.region,
    COUNT(*) AS loan_count,
    SUM(l.loan_amount) AS total_amount,
    ROUND(AVG(l.loan_amount), 2) AS avg_amount,
    ROUND(SUM(l.loan_amount) * 100 / SUM(SUM(l.loan_amount)) OVER (), 2)
        AS portfolio_share_pct
FROM branches b
JOIN loans l ON b.branch_id = l.branch_id
WHERE l.status = 'ACTIVE'
GROUP BY b.region
ORDER BY total_amount DESC;

-- Aktiv portfelin 10%-dən az payına malik filialların müəyyən edilməsi.
WITH branch_portfolio AS (
    SELECT
        b.branch_id,
        b.branch_name,
        b.region,
        COUNT(*) AS loan_count,
        SUM(l.loan_amount) AS total_amount,
        ROUND(
            SUM(l.loan_amount) * 100 / SUM(SUM(l.loan_amount)) OVER (),
            2
        ) AS portfolio_share_pct
    FROM branches b
    JOIN loans l ON b.branch_id = l.branch_id
    WHERE l.status = 'ACTIVE'
    GROUP BY b.branch_id, b.branch_name, b.region
)
SELECT branch_name, region, loan_count, total_amount, portfolio_share_pct
FROM branch_portfolio
WHERE portfolio_share_pct < 10
ORDER BY portfolio_share_pct ASC;

-- Filiallar üzrə defolt səviyyəsinin hesablanması.
SELECT
    b.branch_name,
    COUNT(l.loan_id) AS total_loans,
    SUM(CASE WHEN l.status = 'DEFAULTED' THEN 1 ELSE 0 END) AS defaulted_loans,
    ROUND(
        SUM(CASE WHEN l.status = 'DEFAULTED' THEN 1 ELSE 0 END)
        * 100 / COUNT(l.loan_id),
        2
    ) AS default_rate_pct
FROM branches b
JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_name
ORDER BY default_rate_pct DESC;

-- Hər kredit üzrə ən son snapshot əsasında DPD kateqoriyasının müəyyən edilməsi.
WITH latest_snapshot AS (
    SELECT loan_id, days_past_due,
           ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY report_date DESC) AS rn
    FROM loan_snapshot
)
SELECT
    CASE
        WHEN days_past_due = 0 THEN 'No overdue'
        WHEN days_past_due BETWEEN 1 AND 29 THEN 'DPD 1-29'
        WHEN days_past_due BETWEEN 30 AND 59 THEN 'DPD 30-59'
        WHEN days_past_due BETWEEN 60 AND 89 THEN 'DPD 60-89'
        ELSE 'DPD 90+'
    END AS overdue_category,
    COUNT(*) AS loan_count
FROM latest_snapshot
WHERE rn = 1
GROUP BY
    CASE
        WHEN days_past_due = 0 THEN 'No overdue'
        WHEN days_past_due BETWEEN 1 AND 29 THEN 'DPD 1-29'
        WHEN days_past_due BETWEEN 30 AND 59 THEN 'DPD 30-59'
        WHEN days_past_due BETWEEN 60 AND 89 THEN 'DPD 60-89'
        ELSE 'DPD 90+'
    END
ORDER BY overdue_category;
