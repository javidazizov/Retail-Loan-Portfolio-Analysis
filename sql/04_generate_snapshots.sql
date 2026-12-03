-- 2025-ci ilin dekabrından 2026-cı ilin noyabrınadək aylıq snapshot məlumatlarının yaradılması.
-- Snapshot yalnız kreditin verilmə tarixi hesabat tarixindən əvvəl və ya ona bərabər olduqda yaradılır.
-- Qalıq borc sadələşdirilmiş model əsasında hesablanır; real amortizasiya qrafiki deyil.
-- Skripti yalnız LOAN_SNAPSHOT cədvəli boş olduqda bir dəfə icra edin.
-- Mövcud snapshot məlumatlarını avtomatik silən DELETE əmri qəsdən daxil edilməyib.

INSERT INTO loan_snapshot (
    loan_id,
    report_date,
    outstanding_balance,
    days_past_due
)
WITH report_dates AS (
    SELECT
        ADD_MONTHS(DATE '2025-12-01', LEVEL - 1) AS report_date
    FROM dual
    CONNECT BY LEVEL <= 12
),
snapshot_source AS (
    SELECT
        l.loan_id,
        l.loan_amount,
        l.term_months,
        l.status,
        rd.report_date,
        TRUNC(
            MONTHS_BETWEEN(rd.report_date, l.loan_date)
        ) AS months_elapsed
    FROM loans l
    CROSS JOIN report_dates rd
    WHERE l.loan_date <= rd.report_date
)
SELECT
    loan_id,
    report_date,

    CASE
        WHEN status = 'CLOSED'
             AND months_elapsed >= LEAST(6, term_months)
        THEN 0

        WHEN status = 'DEFAULTED'
             AND months_elapsed >= LEAST(6, term_months - 1)
        THEN ROUND(
            loan_amount *
            (term_months - LEAST(6, term_months - 1))
            / term_months,
            2
        )

        WHEN months_elapsed >= term_months
        THEN 0

        ELSE ROUND(
            loan_amount *
            (term_months - months_elapsed)
            / term_months,
            2
        )
    END AS outstanding_balance,

    CASE
        WHEN status = 'DEFAULTED'
             AND months_elapsed >= LEAST(6, term_months - 1)
        THEN 90 + MOD(loan_id, 91)
        ELSE 0
    END AS days_past_due

FROM snapshot_source;

COMMIT;

-- Aktiv kreditlər üzrə DPD göstəricisinin deterministik simulyasiyası.
-- CLOSED kreditlər üçün DPD 0, DEFAULTED kreditlər üçün 90+ gün təyin edilir.
-- Bu yenilənmə yalnız DAYS_PAST_DUE sahəsinə təsir edir.

UPDATE loan_snapshot s
SET days_past_due = (
    SELECT
        CASE
            WHEN l.status = 'CLOSED'
            THEN 0

            WHEN l.status = 'DEFAULTED'
            THEN 90 + MOD(l.loan_id, 91)

            WHEN l.status = 'ACTIVE'
            THEN
                CASE
                    WHEN MOD(
                        l.loan_id * 17 +
                        MONTHS_BETWEEN(
                            s.report_date,
                            DATE '2025-12-01'
                        ) * 13,
                        100
                    ) < 85
                    THEN 0

                    WHEN MOD(
                        l.loan_id * 17 +
                        MONTHS_BETWEEN(
                            s.report_date,
                            DATE '2025-12-01'
                        ) * 13,
                        100
                    ) < 91
                    THEN 1 + MOD(l.loan_id, 29)

                    WHEN MOD(
                        l.loan_id * 17 +
                        MONTHS_BETWEEN(
                            s.report_date,
                            DATE '2025-12-01'
                        ) * 13,
                        100
                    ) < 96
                    THEN 30 + MOD(l.loan_id, 30)

                    ELSE 60 + MOD(l.loan_id, 30)
                END

            ELSE 0
        END
    FROM loans l
    WHERE l.loan_id = s.loan_id
);

COMMIT;

-- Snapshot sayının, əhatə dairəsinin və NULL dəyərlərin yoxlanılması.
SELECT
    COUNT(*) AS total_snapshots,
    COUNT(DISTINCT loan_id) AS loans_with_snapshot,
    COUNT(DISTINCT report_date) AS reporting_dates,
    SUM(
        CASE
            WHEN outstanding_balance IS NULL THEN 1
            ELSE 0
        END
    ) AS null_balances,
    SUM(
        CASE
            WHEN days_past_due IS NULL THEN 1
            ELSE 0
        END
    ) AS null_dpd
FROM loan_snapshot;

-- Snapshot olmayan kreditlərin sayının və status üzrə bölgüsünün yoxlanılması.
SELECT
    l.status,
    COUNT(*) AS loans_without_snapshot,
    SUM(l.loan_amount) AS original_loan_amount
FROM loans l
LEFT JOIN loan_snapshot s
    ON s.loan_id = l.loan_id
WHERE s.loan_id IS NULL
GROUP BY l.status
ORDER BY l.status;
