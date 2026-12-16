# Pərakəndə Kredit Portfelinin Təhlili
### Oracle SQL & Power BI

## Layihə haqqında

Bu layihə Oracle SQL və Power BI vasitəsilə sintetik pərakəndə kredit portfelinin təhlilini əhatə edir.

Layihənin əsas məqsədi kredit portfelinin strukturunu, dinamikasını və keyfiyyətini təhlil etmək, filiallar üzrə kredit riskini qiymətləndirmək və əsas biznes göstəricilərini interaktiv dashboard vasitəsilə təqdim etməkdir.

Layihə çərçivəsində:
- Oracle SQL vasitəsilə verilənlər bazası yaradılıb və sintetik məlumatlar generasiya edilib;
- Məlumatların keyfiyyəti və tamlığı yoxlanılıb;
- Kredit portfeli və filiallar üzrə təhlillər aparılıb;
- DPD, Default Rate, PAR30, PAR60 və PAR90 göstəriciləri hesablanıb;
- Power BI vasitəsilə interaktiv dashboard hazırlanıb.

**Qeyd:** Layihədəki bütün məlumatlar sintetikdir. Real müştərilərə və ya bank portfelinə aid deyil.

## İstifadə olunan texnologiyalar

- **Oracle SQL** — verilənlər bazasının yaradılması, məlumatların generasiyası, yoxlanılması və analitik sorğular;
- **Power BI Desktop** — məlumatların vizuallaşdırılması, KPI-ların və interaktiv dashboard-ların hazırlanması;
- **DAX** — biznes göstəricilərinin və ölçülərin hesablanması.

## Verilənlər bazasının strukturu

| Cədvəl | Təyinatı |
|---|---|
| `CLIENTS` | Müştərilərin yaş, cins, gəlir və region məlumatları |
| `BRANCHES` | Filiallar və onların yerləşdiyi regionlar |
| `LOANS` | Kredit məbləği, faiz dərəcəsi, verilmə tarixi, status, müddət və bağlanma tarixi |
| `LOAN_SNAPSHOT` | Aylıq qalıq borc və gecikmə günləri (DPD) məlumatları |

Cədvəllər arasındakı əlaqələr:

- `CLIENTS` 1:N `LOANS`
- `BRANCHES` 1:N `LOANS`
- `LOANS` 1:N `LOAN_SNAPSHOT`

## Mövcud verilənlər bazasının həcmi

İşçi Oracle bazasında aparılmış yoxlamalar nəticəsində aşağıdakı göstəricilər əldə edilmişdir:

| Cədvəl | Qeyd sayı |
|---|---:|
| CLIENTS | 1 000 |
| BRANCHES | 10 |
| LOANS | 5 000 |
| LOAN_SNAPSHOT | 51 370 |

Snapshot cədvəlində 12 hesabat tarixi üzrə 4 883 fərqli kredit təmsil olunur. Qalan 117 kreditin snapshot qeydi yoxdur, çünki həmin kreditlər son hesabat tarixindən — 1 noyabr 2026-cı ildən — sonra verilib.

## Əsas portfel göstəriciləri

| KPI | Əldə edilmiş nəticə |
|---|---:|
| Ümumi kredit sayı | 5 000 |
| Aktiv kreditlər | 3 818 |
| Bağlanmış kreditlər | 938 |
| Defolt statuslu kreditlər | 244 |
| İlkin kredit portfelinin məbləği | 101 808 100 AZN |
| Orta kredit məbləği | 20 361,62 AZN |
| Defolt səviyyəsi (kredit sayına görə) | 4,88% |
| Ən son snapshot üzrə qalıq borc | 29 919 304,07 AZN |
| PAR30 | 19,14% |
| PAR60 | 14,62% |
| PAR90 | 11,36% |

**PAR hesablaması ilə bağlı qeyd:** PAR30, PAR60 və PAR90 göstəriciləri `LOAN_SNAPSHOT` cədvəlində ən son snapshot qeydi olan 4 883 kredit üzrə hesablanır. Snapshot qeydi olmayan 117 kredit bu hesablamaların həm surətinə, həm də məxrəcinə daxil edilmir.

## Power BI Dashboard

Power BI hesabatı üç əsas səhifədən ibarətdir.

### 1. Portfolio Overview

Portfelin ümumi vəziyyətini və əsas göstəricilərini əks etdirir:
- Ümumi, aktiv, bağlanmış və defolt kreditlərin sayı;
- İlkin kredit portfelinin məbləği və orta kredit məbləği;
- Defolt səviyyəsi;
- Regionlar üzrə aktiv kredit portfeli;
- Aylıq qalıq borc dinamikası;
- PAR30, PAR60 və PAR90 göstəriciləri və məbləğləri.

![Portfolio Overview](screenshots/01_Portfolio_Overview.png)

### 2. Credit Risk Analysis

Kredit riskinin və gecikmələrin təhlilinə həsr olunub:
- PAR30, PAR60 və PAR90 göstəriciləri;
- PAR göstəricilərinin aylıq dinamikası;
- Filiallar üzrə 30 gün və daha çox gecikməsi olan kreditlərin qalıq borcu;
- Region və filial üzrə interaktiv filtrlər.

![Credit Risk Analysis](screenshots/02_Credit_Risk_Analysis.png)

### 3. Branch Risk Analysis

Filiallar üzrə kredit riskinin müqayisəli təhlilini təqdim edir:
- Filiallar üzrə PAR30 göstəricisi;
- Filiallar üzrə Default Rate;
- Göstəricilərin azalan sıra ilə müqayisəsi;
- Region və filial üzrə interaktiv filtrlər.

![Branch Risk Analysis](screenshots/03_Branch_Risk_Analysis.png)

**Power BI hesabatı:** [Retail Loan Portfolio Analysis — PBIX faylını yüklə](https://github.com/javidazizov/Retail-Loan-Portfolio-Analysis/raw/refs/heads/main/powerbi/Retail_Loan_Portfolio_Analysis.pbix)

*Hesabatı yükləyin və Power BI Desktop proqramında açın.*

## İstifadə olunan SQL bilikləri

- DDL: `CREATE TABLE`, Primary Key, Foreign Key və `CHECK` məhdudiyyətləri;
- DML: `INSERT`, `UPDATE`, `DELETE`, `COMMIT`;
- `DBMS_RANDOM` və `CONNECT BY` vasitəsilə sintetik məlumatların yaradılması;
- `JOIN`, `GROUP BY`, `HAVING` və şərtli aqreqasiya;
- CTE (`WITH`);
- Analitik funksiyalar: `ROW_NUMBER()` və `SUM() OVER()`;
- Portfel payının və defolt səviyyəsinin hesablanması;
- DPD kateqoriyalarının təhlili;
- PAR30, PAR60 və PAR90 göstəricilərinin hesablanması;
- Məlumat keyfiyyətinin və snapshot əhatə dairəsinin yoxlanılması.

## Power BI üzrə görülən işlər

- Oracle verilənlər bazasından məlumatların Power BI-a inteqrasiyası;
- Məlumatların vizuallaşdırılması və interaktiv dashboard-ların hazırlanması;
- KPI Card vizuallarının yaradılması;
- DAX measure-lar vasitəsilə göstəricilərin hesablanması;
- Slicer-lər vasitəsilə region və filial üzrə filtrləmə;
- Bar Chart və Line Chart vizuallarından istifadə;
- Kredit portfelinin dinamikasının və risk göstəricilərinin təqdim edilməsi.

## Layihənin fayl strukturu

```text
Retail-Loan-Portfolio-Analysis/
│
├── README.md
│
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_insert_branches_clients.sql
│   ├── 03_generate_loans.sql
│   ├── 04_generate_snapshots.sql
│   ├── 05_data_quality_checks.sql
│   ├── 06_portfolio_analysis.sql
│   └── 07_kpi_calculations.sql
│
├── powerbi/
│   └── Retail_Loan_Portfolio_Analysis.pbix
│
└── screenshots/
    ├── 01_Portfolio_Overview.png
    ├── 02_Credit_Risk_Analysis.png
    └── 03_Branch_Risk_Analysis.png
```

## SQL skriptlərinin icra ardıcıllığı

Skriptləri yalnız boş və ya ayrıca yaradılmış Oracle sxemində aşağıdakı ardıcıllıqla icra etmək lazımdır:

1. `01_create_tables.sql`
2. `02_insert_branches_clients.sql`
3. `03_generate_loans.sql`
4. `04_generate_snapshots.sql`
5. `05_data_quality_checks.sql`
6. `06_portfolio_analysis.sql`
7. `07_kpi_calculations.sql`

Mövcud işçi sxemdə cədvəllərin yaradılması və məlumatların generasiyası skriptlərini təkrar icra etməyin. `04_generate_snapshots.sql` skripti `LOAN_SNAPSHOT` cədvəlinə məlumat əlavə edir və əvvəlki qeydləri silmir. Buna görə onu yalnız boş `LOAN_SNAPSHOT` cədvəlində bir dəfə icra edin; təkrar icra Primary Key konfliktinə səbəb ola bilər.

Məlumatların yaradılmasında `DBMS_RANDOM` istifadə olunduğu üçün skriptlər yenidən icra edilərsə, yeni sintetik məlumatlar və fərqli KPI nəticələri alınacaq. Yuxarıda göstərilən nəticələr istifadəçinin mövcud işçi bazasında aparılmış yoxlamalara aiddir və hər yeni generasiya zamanı eyni nəticələrin alınacağına zəmanət verilmir.

## Modelin fərziyyələri və məhdudiyyətləri

1. **Sintetik məlumatlar:** müştəri və kredit məlumatları tədris və praktika məqsədilə yaradılıb.
2. **Sadələşdirilmiş qalıq borc hesablaması:** qalıq borc ilkin kredit məbləği və keçən ayların sayı əsasında təxmini hesablanır. Bu, tam amortizasiya və ya real ödəniş qrafiki modeli deyil.
3. **Defolt kreditlər üzrə fərziyyə:** `DEFAULTED` statuslu kreditlər üçün qalıq borc kreditin müddəti və keçən aylar əsasında hesablanır. Hesablama `LEAST(6, term_months - 1)` həddindən istifadə edir; bu, sadələşdirilmiş model fərziyyəsidir.
4. **Bağlanmış kreditlər üzrə fərziyyə:** `CLOSED` statuslu kreditin snapshot balansı faktiki `CLOSED_DATE` ilə deyil, kreditin verilməsindən keçən ayların sayı və kredit müddəti əsasında sıfırlanır. Buna görə bu göstərici faktiki bağlanma tarixini tam əks etdirmir.
5. **DPD simulyasiyası:** snapshot balansları yaradıldıqdan sonra aktiv kreditlər üçün deterministik düsturla gecikmə günləri təyin edilir. Bu yanaşma real aylıq gecikmə miqrasiyasını və ya ödəniş davranışını modelləşdirmir.
6. **Snapshot əhatə dairəsi:** 1 noyabr 2026-cı ildən sonra verilmiş kreditlər üçün snapshot mövcud deyil.
7. **Bağlanma tarixləri:** kreditlərin bağlanma tarixləri sintetik qaydada yaradılır və real ödəniş əməliyyatlarına əsaslanmır.

## Təkrar icra ilə bağlı qeyd

Bu repozitoriya təqdim edilmiş işçi SQL faylındakı sorğuların təmizlənmiş və ardıcıllığa salınmış versiyasıdır. İlkin faylda olan köhnə və təkrarlanan variantlar əvəzinə son istifadə edilmiş məntiq saxlanılıb.

Skriptlər yeni və boş Oracle sxemində başdan sona birlikdə icra edilərək hələ təsdiqlənməyib. Buna görə layihəni tam təkrar icra edilə bilən hesab etməzdən əvvəl ayrıca test sxemində yoxlamaq lazımdır. `04_generate_snapshots.sql` yalnız bir dəfə, boş `LOAN_SNAPSHOT` cədvəlində icra edilməlidir.
