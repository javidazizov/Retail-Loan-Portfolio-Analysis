-- Layihədə istifadə olunan 10 filial haqqında məlumatların əlavə edilməsi.
-- İlkin iş faylında istifadə edilmiş məntiq əsasında 1 000 sintetik müştərinin yaradılması.

INSERT ALL
    INTO branches VALUES (1, 'Baku Central', 'BAKU')
    INTO branches VALUES (2, 'Baku Azneft', 'BAKU')
    INTO branches VALUES (3, 'Baku Nesimi', 'BAKU')
    INTO branches VALUES (4, 'Sumgait Branch', 'SUMGAIT')
    INTO branches VALUES (5, 'Ganja Branch', 'GANJA')
    INTO branches VALUES (6, 'Mingachevir Branch', 'MINGACHEVIR')
    INTO branches VALUES (7, 'Shaki Branch', 'SHAKI')
    INTO branches VALUES (8, 'Lankaran Branch', 'LANKARAN')
    INTO branches VALUES (9, 'Shamakhi Branch', 'SHAMAKHI')
    INTO branches VALUES (10, 'Absheron Branch', 'ABSHERON')
SELECT 1 FROM dual;
COMMIT;

-- İlkin iş faylındakı məntiq əsasında 1 000 sintetik müştərinin yaradılması.
INSERT INTO clients (client_id, age, gender, income, region)
SELECT
    LEVEL,
    TRUNC(DBMS_RANDOM.VALUE(18, 71)),
    CASE WHEN DBMS_RANDOM.VALUE(0, 1) < 0.55 THEN 'MALE' ELSE 'FEMALE' END,
    ROUND(DBMS_RANDOM.VALUE(400, 5001), 2),
    CASE TRUNC(DBMS_RANDOM.VALUE(1, 11))
        WHEN 1 THEN 'BAKU'
        WHEN 2 THEN 'SUMGAIT'
        WHEN 3 THEN 'GANJA'
        WHEN 4 THEN 'MINGACHEVIR'
        WHEN 5 THEN 'SHAKI'
        WHEN 6 THEN 'LANKARAN'
        WHEN 7 THEN 'SHAMAKHI'
        WHEN 8 THEN 'ABSHERON'
        WHEN 9 THEN 'GUBA'
        ELSE 'OTHER'
    END
FROM dual
CONNECT BY LEVEL <= 1000;
COMMIT;
