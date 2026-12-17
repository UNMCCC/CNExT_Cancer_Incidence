/* =====================================================================
   CCSG Data Table 3 (DT3) - running report, newly registered cases
   UNM_CNExTCases (SQL Server)                    Production version, Dec 2026

   Replaces incidenceGeneric.sql (Lilla). Same population rules, validated
   12/9/2026 against the official 2025 DT3 (07/06/2026): 2,188 vs 2,174,
   differences consistent with registry updates since July.

   Population (eData Guide / official DT3 header):
     - First date of contact at UNM in @year           HSP.f00024
     - Behavior 2 and 3; Cervix Uteri behavior 3 only  TUM.f02504
     - Class of case 00-22 and 32                      HSP.f00026
     - Diagnostic confirmation 1-4 (local rule)        TUM.f00129

   Grouping (validated):
     Heme histologies (lymphoma, leukemia, myeloma, other hematopoietic)
     are tallied first when coded to C42.1 or C77.x; Kaposi sarcoma (9140)
     and mycosis fungoides (9700) when coded to skin C44.x. Elsewhere these
     histologies stay in their anatomic site group. This matches the
     official counts (histology-first at ANY site gave NHL 68 vs 43).

   Fixes vs. the original script:
     - Missing parenthesis in the Lip/Oral block; report_count column
       referenced but defined in only 2 of 42 blocks.
     - Year is a parameter; date window [Jan 1, Jan 1 next year) so partial
       dates such as 'YYYY1299' are not dropped.
     - Newer ICD-O-3.2 codes missing from the official lists are placed:
       9819 -> Lymphoid Leukemia; 9877-9879 -> Myeloid Leukemia.
     - Keeps tumor ID and the real MRN (HSP.f00006); the old
       "patient_id_number" (PEX.f00003) is the CNEXT system ID.
   ===================================================================== */

DECLARE @year char(4) = '2020';                 -- reporting year
DECLARE @legacy_only bit = 1;                   -- 1 = return ONLY output 4 (legacy Tableau layout)
DECLARE @from char(8) = @year + '0101';

-- this should be this year when we are in August one, and the next year after august one.
DECLARE @to CHAR(8);

SET @to = CAST(
    (YEAR(GETDATE()) + CASE WHEN MONTH(GETDATE()) >= 8 THEN 1 ELSE 0 END) * 10000 + 101 
    AS CHAR(8)
);  -- SELECT @to; -- On 2026, it returns '20260101' before Aug 1, '20270101' on/after Aug 1



IF OBJECT_ID('tempdb..#groups') IS NOT NULL DROP TABLE #groups;
IF OBJECT_ID('tempdb..#dt3')    IS NOT NULL DROP TABLE #dt3;
IF OBJECT_ID('tempdb..#legacy_names') IS NOT NULL DROP TABLE #legacy_names;

/* Official DT3 site groups, in report order */
CREATE TABLE #groups (site_order int PRIMARY KEY, site_group varchar(60), icdo3_codes varchar(400));
INSERT INTO #groups VALUES
 ( 1,'Lip, Oral Cavity and Pharynx','C000-C006, C008-C009, C019-C024, C028-C029, C030-C031, C039-C041, C048-C052, C058-C062, C068-C069, C079-C081, C088-C089, C090-C091, C098-C104, C108-C109, C110-C113, C118-C119, C129-C132, C138-C139, C140, C142, C148'),
 ( 2,'Esophagus','C150-C155, C158-C159'),
 ( 3,'Stomach','C160-C166, C168-C169'),
 ( 4,'Small Intestine','C170-C173, C178-C179'),
 ( 5,'Colon','C180-C189, C199'),
 ( 6,'Rectum','C209'),
 ( 7,'Anus','C210-C212, C218'),
 ( 8,'Liver','C220'),
 ( 9,'Pancreas','C250-C254, C257-C259'),
 (10,'Other Digestive Organ','C221, C239; C240-C249; C260, C268, C269; C422'),
 (11,'Larynx','C320-C323, C328-C329'),
 (12,'Lung','C340-C343, C348-C349'),
 (13,'Other Respiratory and Intrathoracic Organs','C300, C301; C310-C313, C318-C319; C339; C379; C380, C381-C384, C388; C390, C398-C399'),
 (14,'Bones and Joints','C400-C403, C408-C414, C418-C419'),
 (15,'Soft Tissue','C470-C476, C478-C479; C480-C482, C488; C490-C496, C498-C499'),
 (16,'Melanoma, Skin','C440-C449 (histology 8720-8790 only)'),
 (17,'Kaposi''s Sarcoma','9140'),
 (18,'Mycosis Fungoides','9700'),
 (19,'Other Skin','C440-C449 (excludes histology 8720-8790)'),
 (20,'Breast - Female & Male','C500-C506, C508-C509'),
 (21,'Cervix Uteri*','C530-C531, C538-C539 (behavior 3 only)'),
 (22,'Corpus Uteri','C540-C543, C548-C549, C559'),
 (23,'Ovary','C569'),
 (24,'Other Female Genital','C510-C512, C518-C519, C529, C570-C574, C577-C579, C589'),
 (25,'Prostate','C619'),
 (26,'Other Male Genital','C600-C602, C608-C609, C620-C621, C629-C632, C637-C639'),
 (27,'Bladder','C670-C679'),
 (28,'Kidney','C649'),
 (29,'Other Urinary','C659, C669, C680-C681, C688-C689'),
 (30,'Eye and Orbit','C690-C699'),
 (31,'Brain and Nervous System**','C700-C701, C709-C725, C728-C729'),
 (32,'Thyroid','C739'),
 (33,'Other Endocrine System','C740-C741, C749; C750-C755, C758-C759'),
 (34,'Non-Hodgkin Lymphoma','9590, 9591, 9596, 9597, 9670, 9671, 9673, 9675, 9678-9680, 9684, 9687-9691, 9695, 9698, 9699, 9701, 9702, 9705, 9708, 9709, 9712, 9714, 9716-9719, 9725-9729, 9735, 9737, 9738'),
 (35,'Hodgkin Lymphoma','9650-9655, 9659, 9663-9665, 9667'),
 (36,'Multiple Myeloma','9732'),
 (37,'Lymphoid Leukemia','9811-9818, 9819 (added), 9820, 9823, 9826, 9827, 9831-9837'),
 (38,'Myeloid and Monocytic Leukemia','9860-9861, 9863, 9865-9867, 9869, 9871-9876, 9877-9879 (added), 9891, 9895-9898, 9911, 9920, 9930, 9931, 9945, 9946, 9965-9967'),
 (39,'Leukemia, Other','9733, 9742, 9800, 9801, 9805-9809, 9840, 9870, 9910, 9940, 9948, 9964'),
 (40,'Other Hematopoietic','9724, 9731, 9734, 9740, 9741, 9751, 9754-9759, 9760-9762, 9764, 9950, 9960-9962, 9963, 9971, 9975, 9980, 9982, 9983, 9985-9987, 9989, 9991, 9992'),
 (41,'Unknown Sites','C809'),
 (42,'Ill-Defined Sites','C760-C768'),
 (-1,'EXCLUDED: cervix in situ',NULL),
 (99,'UNMAPPED: check codes',NULL);


/* Site-group names exactly as the legacy script wrote them (Tableau keys on these) */
CREATE TABLE #legacy_names (site_order int PRIMARY KEY, legacy_name nvarchar(60));
INSERT INTO #legacy_names VALUES
 ( 1,N'Lip, Oral Cavity and Pharynx'), ( 2,N'Esophagus'), ( 3,N'Stomach'), ( 4,N'Small Intestine'),
 ( 5,N'Colon'), ( 6,N'Rectum'), ( 7,N'Anus'), ( 8,N'Liver'), ( 9,N'Pancreas'), (10,N'Other Digestive Organ'),
 (11,N'Larynx'), (12,N'Lung'), (13,N'Other Respiratory and Intrathoracic Organs'), (14,N'Bones and Joints'),
 (15,N'Soft Tissue'), (16,N'Melanoma, Skin'), (17,N'Kaposi’s Sarcoma'), (18,N'Mycosis Fungoides'),
 (19,N'Other Skin'), (20,N'Breast – Female & Male'), (21,N'Cervix Uteri*'), (22,N'Corpus Uteri*'),
 (23,N'Ovary'), (24,N'Other Female Genital'), (25,N'Prostate'), (26,N'Other Male Genital'), (27,N'Bladder'),
 (28,N'Kidney'), (29,N'Other Urinary'), (30,N'Eye and Orbit'), (31,N'Brain and Nervous System**'),
 (32,N'Thyroid'), (33,N'Other Endocrine System'), (34,N'Non-Hodgkin Lymphoma'), (35,N'Hodgkin Lymphoma'),
 (36,N'Multiple Myeloma'), (37,N'Lymphoid Leukemia'), (38,N'Myeloid and Monocytic Leukemia'),
 (39,N'Leukemia, Other'), (40,N'Other Hematopoietic'), (41,N'Unknown Sites'), (42,N'Ill-Defined Sites');


/* ---------------------------------------------------------------------
   Tumor-level DT3 file: one row per newly registered case
   --------------------------------------------------------------------- */
WITH base AS (
    SELECT  TUM.UK                                                  AS tumor_id,
            RIGHT(REPLICATE('0',12) + LTRIM(RTRIM(HSP.f00006)), 12) AS mrn12,
            TUM.f00152 AS site, TUM.f02502 AS hist, TUM.f02504 AS behavior,
            TUM.f00129 AS dxc,  HSP.f00026 AS class_of_case,
            HSP.f00024 AS first_contact, TUM.f00029 AS dx_dt,
            TUM.f00020 AS age_at_dx, HEX.f00084 AS last_changed,
            PEX.f00003 AS cnext_patient_id, RTRIM(HSP.f00006) AS mrn_raw,
            TUM.f00089 AS site_desc, TUM.f00090 AS hist_desc, TUM.f00285 AS seer_group
    FROM    UNM_CNExTCases.dbo.Tumor TUM
    JOIN    UNM_CNExTCases.dbo.Hospital     HSP ON TUM.UK  = HSP.FK2
    JOIN    UNM_CNExTCases.dbo.HospExtended HEX ON HSP.UK  = HEX.UK
    JOIN    UNM_CNExTCases.dbo.Patient      PAT ON TUM.FK1 = PAT.UK
    JOIN    UNM_CNExTCases.dbo.PatExtended  PEX ON PAT.UK  = PEX.UK
    WHERE   TUM.f02504 IN ('2','3')
      AND   TUM.f00129 BETWEEN '1' AND '4'
      AND  (HSP.f00026 BETWEEN '00' AND '22' OR HSP.f00026 = '32')
      AND   HSP.f00024 >= @from AND HSP.f00024 < @to
),
cls AS (
    SELECT b.*,
      CASE
        WHEN hist IN ('9590','9591','9596','9597','9670','9671','9673','9675','9684','9695',
                      '9698','9699','9701','9702','9705','9708','9709','9712','9714','9735',
                      '9737','9738')
          OR hist BETWEEN '9678' AND '9680' OR hist BETWEEN '9687' AND '9691'
          OR hist BETWEEN '9716' AND '9719' OR hist BETWEEN '9725' AND '9729'        THEN 34
        WHEN hist IN ('9659','9667') OR hist BETWEEN '9650' AND '9655'
          OR hist BETWEEN '9663' AND '9665'                                         THEN 35
        WHEN hist = '9732'                                                          THEN 36
        WHEN hist IN ('9819','9820','9823','9826','9827') OR hist BETWEEN '9811' AND '9818'
          OR hist BETWEEN '9831' AND '9837'                                         THEN 37
        WHEN hist IN ('9863','9869','9891','9911','9920','9930','9931','9945','9946')
          OR hist BETWEEN '9860' AND '9861' OR hist BETWEEN '9865' AND '9867'
          OR hist BETWEEN '9871' AND '9879' OR hist BETWEEN '9895' AND '9898'
          OR hist BETWEEN '9965' AND '9967'                                         THEN 38
        WHEN hist IN ('9733','9742','9800','9801','9840','9870','9910','9940','9948','9964')
          OR hist BETWEEN '9805' AND '9809'                                         THEN 39
        WHEN hist IN ('9724','9731','9734','9740','9741','9751','9764','9950','9963','9971',
                      '9975','9980','9982','9983','9989','9991','9992')
          OR hist BETWEEN '9754' AND '9762' OR hist BETWEEN '9960' AND '9962'
          OR hist BETWEEN '9985' AND '9987'                                         THEN 40
      END AS heme_grp,
      CASE
        WHEN site IN ('C140','C142','C148')
          OR site BETWEEN 'C000' AND 'C006' OR site BETWEEN 'C008' AND 'C009'
          OR site BETWEEN 'C019' AND 'C024' OR site BETWEEN 'C028' AND 'C029'
          OR site BETWEEN 'C030' AND 'C031' OR site BETWEEN 'C039' AND 'C041'
          OR site BETWEEN 'C048' AND 'C052' OR site BETWEEN 'C058' AND 'C062'
          OR site BETWEEN 'C068' AND 'C069' OR site BETWEEN 'C079' AND 'C081'
          OR site BETWEEN 'C088' AND 'C089' OR site BETWEEN 'C090' AND 'C091'
          OR site BETWEEN 'C098' AND 'C104' OR site BETWEEN 'C108' AND 'C109'
          OR site BETWEEN 'C110' AND 'C113' OR site BETWEEN 'C118' AND 'C119'
          OR site BETWEEN 'C129' AND 'C132' OR site BETWEEN 'C138' AND 'C139'      THEN 1
        WHEN site BETWEEN 'C150' AND 'C155' OR site BETWEEN 'C158' AND 'C159'      THEN 2
        WHEN site BETWEEN 'C160' AND 'C166' OR site BETWEEN 'C168' AND 'C169'      THEN 3
        WHEN site BETWEEN 'C170' AND 'C173' OR site BETWEEN 'C178' AND 'C179'      THEN 4
        WHEN site BETWEEN 'C180' AND 'C189' OR site = 'C199'                       THEN 5
        WHEN site = 'C209'                                                         THEN 6
        WHEN site BETWEEN 'C210' AND 'C212' OR site = 'C218'                       THEN 7
        WHEN site = 'C220'                                                         THEN 8
        WHEN site BETWEEN 'C250' AND 'C254' OR site BETWEEN 'C257' AND 'C259'      THEN 9
        WHEN site IN ('C221','C239','C260','C268','C269','C422')
          OR site BETWEEN 'C240' AND 'C249'                                        THEN 10
        WHEN site BETWEEN 'C320' AND 'C323' OR site BETWEEN 'C328' AND 'C329'      THEN 11
        WHEN site BETWEEN 'C340' AND 'C343' OR site BETWEEN 'C348' AND 'C349'      THEN 12
        WHEN site IN ('C300','C301','C339','C379','C380','C388','C390')
          OR site BETWEEN 'C310' AND 'C313' OR site BETWEEN 'C318' AND 'C319'
          OR site BETWEEN 'C381' AND 'C384' OR site BETWEEN 'C398' AND 'C399'      THEN 13
        WHEN site BETWEEN 'C400' AND 'C403' OR site BETWEEN 'C408' AND 'C414'
          OR site BETWEEN 'C418' AND 'C419'                                        THEN 14
        WHEN site BETWEEN 'C470' AND 'C476' OR site BETWEEN 'C478' AND 'C479'
          OR site BETWEEN 'C480' AND 'C482' OR site = 'C488'
          OR site BETWEEN 'C490' AND 'C496' OR site BETWEEN 'C498' AND 'C499'      THEN 15
        WHEN site BETWEEN 'C440' AND 'C449' AND hist BETWEEN '8720' AND '8790'     THEN 16
        WHEN site BETWEEN 'C440' AND 'C449'                                        THEN 19
        WHEN site BETWEEN 'C500' AND 'C506' OR site BETWEEN 'C508' AND 'C509'      THEN 20
        WHEN site BETWEEN 'C530' AND 'C531' OR site BETWEEN 'C538' AND 'C539'
             THEN CASE WHEN behavior = '3' THEN 21 ELSE -1 END
        WHEN site BETWEEN 'C540' AND 'C543' OR site BETWEEN 'C548' AND 'C549'
          OR site = 'C559'                                                         THEN 22
        WHEN site = 'C569'                                                         THEN 23
        WHEN site BETWEEN 'C510' AND 'C512' OR site BETWEEN 'C518' AND 'C519'
          OR site = 'C529' OR site BETWEEN 'C570' AND 'C574'
          OR site BETWEEN 'C577' AND 'C579' OR site = 'C589'                       THEN 24
        WHEN site = 'C619'                                                         THEN 25
        WHEN site BETWEEN 'C600' AND 'C602' OR site BETWEEN 'C608' AND 'C609'
          OR site BETWEEN 'C620' AND 'C621' OR site BETWEEN 'C629' AND 'C632'
          OR site BETWEEN 'C637' AND 'C639'                                        THEN 26
        WHEN site BETWEEN 'C670' AND 'C679'                                        THEN 27
        WHEN site = 'C649'                                                         THEN 28
        WHEN site IN ('C659','C669') OR site BETWEEN 'C680' AND 'C681'
          OR site BETWEEN 'C688' AND 'C689'                                        THEN 29
        WHEN site BETWEEN 'C690' AND 'C699'                                        THEN 30
        WHEN site BETWEEN 'C700' AND 'C701' OR site BETWEEN 'C709' AND 'C725'
          OR site BETWEEN 'C728' AND 'C729'                                        THEN 31
        WHEN site = 'C739'                                                         THEN 32
        WHEN site BETWEEN 'C740' AND 'C741' OR site = 'C749'
          OR site BETWEEN 'C750' AND 'C755' OR site BETWEEN 'C758' AND 'C759'      THEN 33
        WHEN site = 'C809'                                                         THEN 41
        WHEN site BETWEEN 'C760' AND 'C768'                                        THEN 42
        ELSE 99
      END AS topo_grp
    FROM base b
)
SELECT  c.*,
        CASE WHEN heme_grp IS NOT NULL AND (site = 'C421' OR site BETWEEN 'C770' AND 'C779') THEN heme_grp
             WHEN hist = '9140' AND site BETWEEN 'C440' AND 'C449' THEN 17
             WHEN hist = '9700' AND site BETWEEN 'C440' AND 'C449' THEN 18
             ELSE topo_grp END AS site_order
INTO    #dt3
FROM    cls c;


IF @legacy_only = 0
BEGIN

/* =====================================================================
   1. THE REPORT  (same layout as the official DT3)
   ===================================================================== */
SELECT  site_order, site_group AS [Primary Disease Site], icdo3_codes AS [ICD-O-3 Codes], cases AS [Newly Registered]
FROM (
    SELECT g.site_order, g.site_group, g.icdo3_codes, COUNT(d.tumor_id) AS cases
    FROM   #groups g
    LEFT JOIN #dt3 d ON d.site_order = g.site_order
    WHERE  g.site_order BETWEEN 1 AND 42
    GROUP BY g.site_order, g.site_group, g.icdo3_codes
    UNION ALL
    SELECT 43, 'TOTALS', NULL, COUNT(*) FROM #dt3 WHERE site_order BETWEEN 1 AND 42
) r
ORDER BY site_order;


/* =====================================================================
   2. SAME, WITH IN SITU / INVASIVE SPLIT (internal use)
   ===================================================================== */
SELECT  g.site_order, g.site_group,
        SUM(CASE WHEN d.behavior = '3' THEN 1 ELSE 0 END) AS invasive,
        SUM(CASE WHEN d.behavior = '2' THEN 1 ELSE 0 END) AS in_situ,
        COUNT(d.tumor_id)                                  AS total
FROM    #groups g
LEFT JOIN #dt3 d ON d.site_order = g.site_order
WHERE   g.site_order BETWEEN 1 AND 42
GROUP BY g.site_order, g.site_group
ORDER BY g.site_order;


/* =====================================================================
   3. CHECKS  (expect no rows in a and b)
   ===================================================================== */
-- a. Codes that fit no group (new ICD-O codes, typos): place them, then rerun
SELECT site, hist, behavior, COUNT(*) AS n FROM #dt3 WHERE site_order = 99
GROUP BY site, hist, behavior ORDER BY n DESC;

-- b. Tumors appearing twice (more than one Hospital row)
SELECT tumor_id, COUNT(*) AS n FROM #dt3 GROUP BY tumor_id HAVING COUNT(*) > 1;

-- c. Cervix in situ excluded per DT3 rules (information only)
SELECT COUNT(*) AS cervix_in_situ_excluded FROM #dt3 WHERE site_order = -1;


END;


/* =====================================================================
   4. LEGACY LAYOUT for the current Tableau workbook
      One row per case, same columns, names and quoting as the legacy
      script, but with the corrected logic. Contains patient identifiers:
      internal use only.
   ===================================================================== */
SELECT  d.site_order,
        '"' + n.legacy_name + '"'                  AS primary_disease_site,
        d.cnext_patient_id                         AS patient_id_number,
        d.mrn_raw                                  AS MRN,
        d.site                                     AS primary_site_code,
        QUOTENAME(RTRIM(d.site_desc), '"')         AS primary_site_desc,
        d.hist                                     AS histology_code,
        QUOTENAME(RTRIM(d.hist_desc), '"')         AS histology_code_desc,
        d.behavior                                 AS behavior_code,
        d.seer_group                               AS SEER_group,
        d.first_contact                            AS firstContact,
        d.last_changed                             AS mostRctCaseChange
FROM    #dt3 d
JOIN    #legacy_names n ON n.site_order = d.site_order
ORDER BY d.site_order, d.site, d.hist;