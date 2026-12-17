set nocount on;
/*
UNM HSC COMPREHENSIVE CANCER CENTER CANCER REGISTRY DATA TABLE 3

This code is an attempt to recreate the UNM HSC Comprehensive Cancer Center Cancer Registry DT 3 table's
information, which is published annually. This information is pulled from the CNExT server and the 
UNM_CNExTCases database.

Because the data in CNExT is continually being updated as more becomes known about a cancer case, the 
numbers pulled by this script may not match the information on a year's DT3 report exactly.

Please read the DT3 report's opening text to understand what cases are reported and what counts as a
malignancy. The reports are located under P:\DEPS\CC Informatics\CNExT\DT 3\Published Rpts.

The table in the DT3 report shows the histology and cancer codes queried. It is possible this could change.
The codes in this query reflect those used in the 2023, 2022, and 2020 reports.

The report states: Since each malignancy can only be counted once, totals for categories [in the report] 
defined by histology codes [are] run first; these categories are [Skin Cancers: Melanoma, Skin; Kaposi’s
Sarcoma; Mycosis Fungoides; Other Skin and Lymphomas & Leukemias: Non-Hodgkin Lymphoma; Hodgkin Lymphoma;
Multiple Myeloma; Lymphoid Leukemia; Myeloid and Monocytic Leukemia; Leukemia, Other; and Other Hematopoi-
etic]; and these cases were excluded from their corresponding site group categories.  Since melanomas are
broken out only for the primary site of skin, melanomas of other primary sites are included by site code.

Per Auvergne, the above skin cancers are only to include skin cancers, C440-C449, and the histology codes
listed in their respective predicates. The lymphomas and leukemias are to include cancer codes C421 and 
C770-C779 and the histology codes listed in their respective predicates.

The queries to identify the skin cancers and lymphomas and leukemias are at the top of the script
followed by the other cancers/categories.

Not all cancer codes and histology codes in some categories are included because they are not reported on.
*/

--Melanoma, Skin
select distinct 16 as site_order  --numbered in the order seen on report for sorting
       ,'"Melanoma, Skin"' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'                           -- diagnostic confirmation
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')  -- class of case: at dig fac, phys office or elsewhere
   and TUM.f02502 between '8720' and '8790'                     -- Histologic_Type_ICD_0_3
   and TUM.f00152 between 'C440' and 'C449'                     -- site_primary_icd_o_3
   and HSP.f00024 >= '20200101')                                -- Date First Contact
UNION
--Kaposi’s Sarcoma:
select distinct 17 as site_order
       ,'Kaposi’s Sarcoma' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and TUM.f02502 = '9140'                   -- kaposi sarcoma
   and TUM.f00152 between 'C440' and 'C449'  -- melanoma, skin
   and HSP.f00024 >= '20200101')
UNION
--Mycosis Fungoides:
select distinct 18 as site_order
       ,'Mycosis Fungoides' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and TUM.f02502 = '9700'                    -- histology: mycosis fungoides
   and TUM.f00152 between 'C440' and 'C449'   -- melanoma, skin
   and HSP.f00024 >= '20200101')
UNION
--Other Skin:
select distinct 19 as site_order
       ,'Other Skin' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (f02502 not between '8720' and '8790' -- other skin
   and  f02502 <> '9140'                     -- NOT kaposi  sarc.
   and  f02502 <> '9700')                    -- NOT mycosis fung.
   and TUM.f00152 between 'C440' and 'C449'  -- melanoma, skin
   and HSP.f00024 >= '20200101')
UNION
--Non-Hodgkin Lymphoma:
select  34 as site_order
        ,'Non-Hodgkin Lymphoma' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (f02502 in ('9590', '9591', '9596', '9597', '9670',  -- all this block are non-hodgkin lymph histo codes
                   '9671', '9673', '9675', '9684', '9695',
				   '9698', '9699', '9701', '9702', '9705',
				   '9708', '9709', '9712', '9714', '9735', 
				   '9737', '9738')
    or  f02502 between '9678' and '9680'
    or  f02502 between '9687' and '9691'
	or  f02502 between '9716' and '9719'
	or  f02502 between '9725' and '9729')                   -- up to here, block non-hodgkin lymph histo codes
   and (TUM.f00152 = 'C421' or TUM.f00152 between 'C770' and 'C779') -- 
   and HSP.f00024 >= '20200101')
UNION
--Hodgkin Lymphoma:
select  35 as site_order
        ,'Hodgkin Lymphoma' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (f02502 in ('9659', '9667')
    or  f02502 between '9650' and '9655'
	or  f02502 between '9663' and '9665')
   and (TUM.f00152 = 'C421' or TUM.f00152 between 'C770' and 'C779')
   and HSP.f00024 >= '20200101')
UNION
--Multiple Myeloma:
select  36 as site_order
        ,'Multiple Myeloma' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and f02502 = '9732'
   and (TUM.f00152 = 'C421' or TUM.f00152 between 'C770' and 'C779')
   and HSP.f00024 >= '20200101')
UNION
--Lymphoid Leukemia:
select  37 as site_order
        ,'Lymphoid Leukemia' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (f02502 in ('9820', '9823', '9826', '9827')
    or  f02502 between '9811' and '9818'
	or  f02502 between '9831' and '9837')
   and (TUM.f00152 = 'C421' or TUM.f00152 between 'C770' and 'C779')
   and HSP.f00024 >= '20200101')
UNION
--Myeloid and Monocytic Leukemia:
select  38 as site_order
        ,'Myeloid and Monocytic Leukemia' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (f02502 in ('9863', '9869', '9891', '9911',
                   '9920', '9930', '9931', '9945',
				   '9946')
    or  f02502 between '9860' and '9861'
	or  f02502 between '9865' and '9867'
    or  f02502 between '9871' and '9876'
	or  f02502 between '9895' and '9898'
	or  f02502 between '9965' and '9967')
   and (TUM.f00152 = 'C421' or TUM.f00152 between 'C770' and 'C779')
   and HSP.f00024 >= '20200101')
UNION
--Leukemia, Other:
select  39 as site_order
        ,'"Leukemia, Other"' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (f02502 in ('9733', '9742', '9800', '9801', '9840',
                   '9870', '9910', '9940', '9948', '9964')
    or  f02502 between '9805' and '9809')
   and (TUM.f00152 = 'C421' or TUM.f00152 between 'C770' and 'C779')
   and HSP.f00024 >= '20200101')
UNION
--Other Hematopoietic:
select  40 as site_order
        ,'Other Hematopoietic' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (f02502 in ('9724', '9731', '9734', '9740', 
                   '9741', '9751', '9764', '9950',
                   '9963', '9971', '9975', '9980',
				   '9982', '9983', '9989', '9991',
				   '9992')
	or  f02502 between '9754' and '9759'
	or  f02502 between '9760' and '9762'
	or  f02502 between '9960' and '9962'
	or  f02502 between '9985' and '9987')
   and (TUM.f00152 = 'C421' or TUM.f00152 between 'C770' and 'C779')
   and HSP.f00024 >= '20200101')
UNION
--Lip, Oral Cavity and Pharynx:
select   1 as site_order
        ,'"Lip, Oral Cavity and Pharynx"' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 in('C140', 'C142', 'C148')
    or TUM.f00152 between 'C000' and 'C006'
	or TUM.f00152 between 'C008' and 'C009'
	or TUM.f00152 between 'C019' and 'C024'
	or TUM.f00152 between 'C028' and 'C029'
	or TUM.f00152 between 'C030' and 'C031'
	or TUM.f00152 between 'C039' and 'C041'
	or TUM.f00152 between 'C048' and 'C052'
	or TUM.f00152 between 'C058' and 'C062' 
	or TUM.f00152 between 'C068' and 'C069'
	or TUM.f00152 between 'C079' and 'C081'
	or TUM.f00152 between 'C088' and 'C089'
	or TUM.f00152 between 'C090' and 'C091'
	or TUM.f00152 between 'C098' and 'C104'
	or TUM.f00152 between 'C108' and 'C109'
	or TUM.f00152 between 'C110' and 'C113'
	or TUM.f00152 between 'C118' and 'C119'
	or TUM.f00152 between 'C129' and 'C132'
	or TUM.f00152 between 'C138' and 'C139')
   and HSP.f00024 >= '20200101')
UNION
--Esophagus:
select   2 as site_order
        ,'Esophagus' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C150' and 'C155'
	or  TUM.f00152 between 'C158' and 'C159')
   and HSP.f00024 >= '20200101')
UNION
--Stomach:
select   3 as site_order
        ,'Stomach' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C160' and 'C166'
	or  TUM.f00152 between 'C168' and 'C169')
   and HSP.f00024 >= '20200101')
UNION
--Small Intestine:
select   4 as site_order
        ,'Small Intestine' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C170' and 'C173'
	or  TUM.f00152 between 'C178' and 'C179')
   and HSP.f00024 >= '20200101')
UNION
--Colon:
select   5 as site_order
        ,'Colon' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C180' and 'C189'
	or  TUM.f00152 = 'C199')
   and HSP.f00024 >= '20200101')
UNION
--Rectum:
select   6 as site_order
        ,'Rectum' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and  TUM.f00152 = 'C209'
   and HSP.f00024 >= '20200101')
UNION
--Anus:
select   7 as site_order
        ,'Anus' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 = 'C218'
    or  TUM.f00152 between 'C210' and 'C212')
   and HSP.f00024 >= '20200101')
UNION
--Liver:
select   8 as site_order
        ,'Liver' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and TUM.f00152 = 'C220'
   and HSP.f00024 >= '20200101')
UNION
--Pancreas:
select   9 as site_order
        ,'Pancreas' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C250' and 'C254'
    or  TUM.f00152 between 'C257' and 'C259')
   and HSP.f00024 >= '20200101')
UNION
--Other Digestive Organ:
select   10 as site_order
        ,'Other Digestive Organ' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 in('C221', 'C239', 'C260', 'C268', 'C269', 'C422')
    or  TUM.f00152 between 'C240' and 'C249')
   and HSP.f00024 >= '20200101')
UNION
--Larynx:
select   11 as site_order
        ,'Larynx' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C320' and 'C323'
    or  TUM.f00152 between 'C328' and 'C329')
   and HSP.f00024 >= '20200101')
UNION
--Lung:
select   12 as site_order
        ,'Lung' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C340' and 'C343'
    or  TUM.f00152 between 'C348' and 'C349')
   and HSP.f00024 >= '20200101')
UNION
--Other Respiratory and Intrathoracic Organs:
select   13 as site_order
        ,'Other Respiratory and Intrathoracic Organs' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 in('C300', 'C301', 'C339', 'C379', 'C380', 'C388', 'C390')
    or  TUM.f00152 between 'C310' and 'C313'
    or  TUM.f00152 between 'C318' and 'C319'
	or  TUM.f00152 between 'C381' and 'C384'
	or  TUM.f00152 between 'C398' and 'C399')
   and HSP.f00024 >= '20200101')
UNION
--Bones and Joints:
select   14 as site_order
        ,'Bones and Joints' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C400' and 'C403'
    or  TUM.f00152 between 'C408' and 'C414'
	or  TUM.f00152 between 'C418' and 'C419')
   and HSP.f00024 >= '20200101')
UNION
--Soft Tissue:
select   15 as site_order
        ,'Soft Tissue' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C470' and 'C476'
    or  TUM.f00152 between 'C478' and 'C479'
	or  TUM.f00152 between 'C480' and 'C482'
	or  TUM.f00152 between 'C490' and 'C496'
	or  TUM.f00152 between 'C498' and 'C499'
	or  TUM.f00152 = 'C488')
   and HSP.f00024 >= '20200101')
UNION
--Breast – Female & Male:
select  20 as site_order
        ,'Breast – Female & Male' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C500' and 'C506'
    or  TUM.f00152 between 'C508' and 'C509')
   and HSP.f00024 >= '20200101')
UNION	
--Cervix Uteri*:
--*Cervix- Behavior Code 2 was EXCLUDED for CIS (carcinoma in situ) of the Cervix; ACOS does not consider this disease reportable.
select  21 as site_order
        ,'Cervix Uteri*' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (f02504 = '3'
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C530' and 'C531'
    or  TUM.f00152 between 'C538' and 'C539')
   and HSP.f00024 >= '20200101')
UNION
--Corpus Uteri:
select  22 as site_order
        ,'Corpus Uteri' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C540' and 'C543'
    or  TUM.f00152 between 'C548' and 'C549'
	or  TUM.f00152 = 'C559')
   and HSP.f00024 >= '20200101')
UNION
--Ovary:
select  23 as site_order
        ,'Ovary' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and  TUM.f00152 = 'C569'
   and HSP.f00024 >= '20200101')
UNION
--Other Female Genital:
select  24 as site_order
        ,'Other Female Genital' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C510' and 'C512'
    or  TUM.f00152 between 'C518' and 'C519'
    or  TUM.f00152 between 'C570' and 'C574'
    or  TUM.f00152 between 'C577' and 'C579'
	or  TUM.f00152 in('C529', 'C589'))
   and HSP.f00024 >= '20200101')
UNION
--Prostate:
select  25 as site_order
        ,'Prostate' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and  TUM.f00152 = 'C619'
   and HSP.f00024 >= '20200101')
UNION
--Other Male Genital:
select  26 as site_order
        ,'Other Male Genital' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C600' and 'C602'
    or  TUM.f00152 between 'C608' and 'C609'
    or  TUM.f00152 between 'C620' and 'C621'
    or  TUM.f00152 between 'C629' and 'C632'
	or  TUM.f00152 between 'C637' and 'C639')
   and HSP.f00024 >= '20200101')
UNION
--Bladder:
select  27 as site_order
        ,'Bladder' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and TUM.f00152 between 'C670' and 'C679'
   and HSP.f00024 >= '20200101')
UNION
--Kidney:
select  28 as site_order
        ,'Kidney' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and  TUM.f00152 = 'C649'
   and HSP.f00024 >= '20200101')
UNION
--Other Urinary:
select  29 as site_order
        ,'Other Urinary' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C680' and 'C681'
    or  TUM.f00152 between 'C688' and 'C689'
	or  TUM.f00152 in('C659', 'C669'))
   and HSP.f00024 >= '20200101')
UNION
--Eye and Orbit:
select  30 as site_order
        ,'Eye and Orbit' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and  TUM.f00152 between 'C690' and 'C699'
   and HSP.f00024 >= '20200101')
UNION
--Brain and Nervous System**:
--**Brain & Nervous System—Only Behavior Codes 2-3 are included, but this is true
--for every type except Cervix Uteri.
select  31 as site_order
        ,'Brain and Nervous System**' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 between 'C700' and 'C701'
    or  TUM.f00152 between 'C709' and 'C725'
	or  TUM.f00152 between 'C728' and 'C729')
   and HSP.f00024 >= '20200101')
UNION
--Thyroid:
select  32 as site_order
        ,'Thyroid' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and  TUM.f00152 = 'C739'
   and HSP.f00024 >= '20200101')
UNION
--Other Endocrine System:
select  33 as site_order
        ,'Other Endocrine System' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and (TUM.f00152 = 'C749'
    or  TUM.f00152 between 'C740' and 'C741'
	or  TUM.f00152 between 'C750' and 'C755'
	or  TUM.f00152 between 'C758' and 'C759')
   and HSP.f00024 >= '20200101')
UNION
--Unknown Sites:
select  41 as site_order
        ,'Unknown Sites' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and TUM.f00152 = 'C809'
   and HSP.f00024 >= '20200101')
UNION
--Ill-Defined Sites:
select  42 as site_order
        ,'Ill-Defined Sites' as primary_disease_site
       ,PEX.f00003 as patient_id_number
	   ,rtrim(HSP.f00006) as MRN
       ,TUM.f00152 as primary_site_code
	   ,quotename(rtrim(TUM.f00089), '"') as primary_site_desc
	   ,TUM.f02502 as histology_code
	   ,quotename(rtrim(TUM.f00090), '"') as histology_code_desc
	   ,TUM.f02504 as behavior_code
	   ,TUM.f00285 as SEER_group
	   ,HSP.f00024 as firstContact
	   ,HEX.f00084 as mostRctCaseChange	 
  from UNM_CNExTCases.dbo.Tumor TUM
 inner join UNM_CNExTCases.dbo.Hospital HSP
    on TUM.UK = HSP.FK2
 inner join UNM_CNExTCases.dbo.HospExtended HEX
    on HSP.UK = HEX.UK
 inner join UNM_CNExTCases.dbo.Patient PAT
    on TUM.FK1 = PAT.UK
 inner join UNM_CNExTCases.dbo.PatExtended PEX
    on PAT.UK = PEX.UK   
 where (TUM.f02504 in('2', '3')
   and TUM.f00129 between '1' and '4'
   and (HSP.f00026 between '00' and '22' or HSP.f00026 = '32')
   and TUM.f00152 between 'C760' and 'C768'
   and HSP.f00024 >= '20200101')