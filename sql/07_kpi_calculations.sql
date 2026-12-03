-- Kredit portfelinin əsas KPI göstəriciləri və PAR30 / PAR60 / PAR90 hesablamaları.
-- PAR göstəriciləri yalnız ən son snapshot qeydi mövcud olan kreditlər əsasında hesablanır.
-- Snapshot qeydi olmayan kreditlər ayrıca əhatə dairəsi yoxlamasında göstərilir.

WITH latest_snapshot AS (
    SELECT
        loan_id,
        outstanding_balance,
        days_past_due,
        ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY report_date DESC) AS rn
    FROM loan_snapshot
),
loan_kpis AS (
    SELECT
        COUNT(*) AS total_loans,
        SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END) AS active_loans,
        SUM(CASE WHEN status = 'CLOSED' THEN 1 ELSE 0 END) AS closed_loans,
        SUM(CASE WHEN status = 'DEFAULTED' THEN 1 ELSE 0 END) AS defaulted_loans,
        SUM(loan_amount) AS total_portfolio,
        ROUND(AVG(loan_amount), 2) AS avg_loan_amount,
        ROUND(
            SUM(CASE WHEN status = 'DEFAULTED' THEN 1 ELSE 0 END)
            * 100 / COUNT(*), 2
        ) AS default_rate_pct
    FROM loans
),
snapshot_kpis AS (
    SELECT
        COUNT(*) AS loans_with_snapshot,
        SUM(outstanding_balance) AS total_outstanding_balance,
        SUM(CASE WHEN days_past_due >= 30 THEN outstanding_balance ELSE 0 END)
            AS par30_balance,
        SUM(CASE WHEN days_past_due >= 60 THEN outstanding_balance ELSE 0 END)
            AS par60_balance,
        SUM(CASE WHEN days_past_due >= 90 THEN outstanding_balance ELSE 0 END)
            AS par90_balance
    FROM latest_snapshot
    WHERE rn = 1
)
SELECT
    l.total_loans,
    l.active_loans,
    l.closed_loans,
    l.defaulted_loans,
    l.total_portfolio,
    l.avg_loan_amount,
    l.default_rate_pct,
    s.loans_with_snapshot,
    s.total_outstanding_balance,
    s.par30_balance,
    s.par60_balance,
    s.par90_balance,
    ROUND(s.par30_balance * 100 / NULLIF(s.total_outstanding_balance, 0), 2)
        AS par30_pct,
    ROUND(s.par60_balance * 100 / NULLIF(s.total_outstanding_balance, 0), 2)
        AS par60_pct,
    ROUND(s.par90_balance * 100 / NULLIF(s.total_outstanding_balance, 0), 2)
        AS par90_pct
FROM loan_kpis l
CROSS JOIN snapshot_kpis s;
