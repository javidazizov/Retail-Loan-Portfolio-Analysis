-- İlkin iş faylındakı məntiq əsasında 5 000 sintetik kreditin yaradılması.
-- Bu skriptin icrasından əvvəl 1 000 müştəri və 10 filial cədvəllərə əlavə edilməlidir.
-- Kredit məbləğləri layihənin ilkin məntiqinə uyğun olaraq ən yaxın 100 AZN-ə yuvarlaqlaşdırılır.
-- Bağlanma tarixi ilkin SQL faylında istifadə edilmiş qayda əsasında sintetik yaradılır.
-- Son hesabat tarixindən sonrakı bağlanma tarixi olan kreditlər ACTIVE statusuna keçirilir.
-- Yaradılmış kreditlərin status və bağlanma tarixlərinin yoxlanılması.

INSERT INTO loans (
    loan_id, client_id, branch_id, loan_amount, interest_rate,
    loan_date, term_months, status
)
SELECT
    loan_seq,
    TRUNC(DBMS_RANDOM.VALUE(1, 1001)),
    TRUNC(DBMS_RANDOM.VALUE(1, 11)),
    ROUND(DBMS_RANDOM.VALUE(500, 40000), 2),
    ROUND(DBMS_RANDOM.VALUE(10, 30), 2),
    DATE '2023-01-01' + TRUNC(DBMS_RANDOM.VALUE(0, 1431)),
    TRUNC(DBMS_RANDOM.VALUE(3, 60)),
    CASE
        WHEN random_status < 0.75 THEN 'ACTIVE'
        WHEN random_status < 0.95 THEN 'CLOSED'
        ELSE 'DEFAULTED'
    END
FROM (
    SELECT LEVEL AS loan_seq, DBMS_RANDOM.VALUE(0, 1) AS random_status
    FROM dual
    CONNECT BY LEVEL <= 5000
);

COMMIT;

-- Kredit məbləğlərinin ilkin iş faylındakı qaydaya uyğun standartlaşdırılması.
UPDATE loans
SET loan_amount = ROUND(loan_amount, -2);
COMMIT;

-- İlkin SQL faylında saxlanılmış yekun CLOSED_DATE qaydası.
UPDATE loans
SET closed_date =
    ADD_MONTHS(
        loan_date,
        TRUNC(
            DBMS_RANDOM.VALUE(
                1,
                LEAST(
                    term_months,
                    GREATEST(
                        2,
                        FLOOR(MONTHS_BETWEEN(DATE '2026-11-01', loan_date)) + 1
                    )
                )
            )
        )
    )
WHERE status = 'CLOSED';
COMMIT;

-- Son hesabat tarixindən sonrakı bağlanma tarixi olan kreditlərin yenidən təsnif edilməsi.
UPDATE loans
SET status = 'ACTIVE',
    closed_date = NULL
WHERE status = 'CLOSED'
  AND closed_date > DATE '2026-11-01';
COMMIT;

SELECT
    status,
    COUNT(*) AS loan_count,
    COUNT(closed_date) AS loans_with_close_date,
    MIN(closed_date) AS first_closed_date,
    MAX(closed_date) AS last_closed_date
FROM loans
GROUP BY status
ORDER BY status;
