# Triosuite module: HMIS

Tables: 27 · procedures: 13

## HmisAdmissionStatus  (rows in demo: 3, SetupTableFlag)
Screens: Admission Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510), Color int

## HmisAdmissionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Admission Type / نوع الادخال
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## HmisAdmissions  (rows in demo: 0)
Screens: Patient Admissions / قبولات المرضى
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AdmissionStatusID varchar(50), AdmissionDate datetime, PatientVisitFlag bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), PatientVisitID int, PatientID int, RoomID int, BedID int, DoctorID int, PatientInsuranceID int, MedicalRecordID int, PatientAdmissionTypeID varchar(50), InsuranceNumber varchar(255), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: PatientID -> CustTable.ID; PatientInsuranceID -> CustTable.ID; PatientAdmissionTypeID -> HmisAdmissionTypes.ID; BedID -> HmisBeds.ID; RoomID -> HmisHospitalStructure.ID; MedicalRecordID -> HmisMedicalRecords.ID; PatientVisitID -> HmisPatientVisits.ID; DoctorID -> HrEmpTable.ID

## HmisAnesthetics  (rows in demo: 0, MasterTableFlag)
Screens: Anesthetics / العقاقير المخدرة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## HmisBedStatus  (rows in demo: 2, SetupTableFlag)
Screens: Beds Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## HmisBeds  (rows in demo: 0, MasterTableFlag)
Screens: Beds / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), BedStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RoomID int, RoomBedsID int, CreatedUser int, CreatedDate datetime, Note varchar(255)

## HmisDischargeStatus  (rows in demo: 3, SetupTableFlag)
Screens: Discharge Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## HmisDischarges  (rows in demo: 0)
Screens: Discharges / تسجيلات خروج المريض
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DischargeStatusID varchar(50), DischargeDate date, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), PatientID int, AdmissionID int, VisitID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## HmisDivisionTypes  (rows in demo: 4, SetupTableFlag)
Screens: Division Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note varchar(255)

## HmisDoctorServices  (rows in demo: 0, MasterTableFlag)
Screens: Doctor Services / خدمات الطبيب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255)

## HmisHospitalLabs  (rows in demo: 0, MasterTableFlag)
Screens: Hospital Labs / مختبرات المستشفى
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note varchar(255)

## HmisHospitalStructure  (rows in demo: 0, MasterTableFlag)
Screens: Hospital Structure / الهيكل التنظيمي للمستشفى
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), ParentID int, DivisionTypeID varchar(50), SiteID int, StoreID int, Note varchar(255)

## HmisInsuranceClasses  (rows in demo: 0, MasterTableFlag)
Screens: Insurance Class / فئة التأمين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), PatientPercent int, InsurancePercent int, ContractID int NOT NULL, ServiceID int, ServiceOriginalPrice decimal(18,0), ServiceInsurancePrice decimal(18,0)

## HmisInsuranceContracts  (rows in demo: 0, MasterTableFlag)
Screens: Insurance Contracts / 
Columns: ID int NOT NULL, CompanyID int, ContractStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InsuranceCompanyID int, InsuranceCompanyPercentege decimal(18,4), PatientPercentege decimal(18,4), ConsiderOriginalPrice bit, StartDate datetime, EndDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## HmisInsuranceServices  (rows in demo: 0)
Screens: Hospital Services / ; Insurance Services / خدمات التأمين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255)

## HmisMedicalItems  (rows in demo: 0, MasterTableFlag)
Screens: Medical Items / المعدات الطبية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## HmisMedicalRecords  (rows in demo: 0)
Screens: Medical Records / السجلات الطبية
Columns: ID int NOT NULL, Code varchar(50), CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), EntryDate datetime, BirthDate datetime, PatientID int, PatientInsuranceID int, GenderID int, MaritalStatusID int, ReligionID int, BloodTypeID int, Weight decimal(18,2), Height decimal(18,2), PulseRate decimal(18,2), BreathRate decimal(18,2), Smoking bit, NonSmoking bit, ChronicDeseases varchar(255), RecentMedecine varchar(255), BloodPressure decimal(18,2), CreatedUser int, CreatedDate datetime, Note nvarchar(-1), InsuranceContractID int
Links: PatientID -> CustTable.ID; PatientInsuranceID -> CustTable.ID; GenderID -> SysLookUpDetails.ID; MaritalStatusID -> SysLookUpDetails.ID; ReligionID -> SysLookUpDetails.ID; BloodTypeID -> SysLookUpDetails.ID

## HmisParameter  (rows in demo: 1, SetupTableFlag)
Screens: Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, HmisPostingProfileID int, HmisGroupID int, HmisReceiptMethodID int, HmisPaymentTermID int, AdmissionSeqID int, MedicalRecordSeqID int, DischargeSeqID int, PatientVisitSeqID int, ServiceJournalSeqID int, ServiceJournalID int

## HmisPatientEntryRpt  (rows in demo: 0, MasterTableFlag)
Screens: HmisPatientEntryRpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EntryID int

## HmisPatientEntryTemp  (rows in demo: 0)
Screens: HmisPatientEntryTemp / 
Columns: ID int NOT NULL, RptID int, EntryID int, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), EntryDate datetime, EntryStatus varchar(50), PatientInsurance int, RoomNo int, BedNo int, PatientEntryType int, Gender int, BloodType int, BirthDate datetime, MaritalStatus int, Religion int, Address varchar(255), MobilePhone decimal(18,0), Email varchar(255), Doctor varchar(255)
Links: RptID -> HmisPatientEntryRpt.ID

## HmisPatientVisits  (rows in demo: 0)
Screens: Patient Visits / زيارات المرضى
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VisitStatusID varchar(50), VisitDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), VisitTime datetime, PatientID int, DoctorID int, VisitTypeID varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: PatientID -> CustTable.ID; VisitStatusID -> HmisVisitStatus.ID; VisitTypeID -> HmisVisitTypes.ID; DoctorID -> HrEmpTable.ID

## HmisRadiologyType  (rows in demo: 5, SetupTableFlag)
Screens: Radiology Type / نوع الأشعة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## HmisServiceJournal  (rows in demo: 0)
Screens: Service Journal / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ServiceJournalStatusID varchar(50), ServiceJournalDate datetime, PatientID int, VisitID int, AdmissionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, StoreID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## HmisServiceJournalTrans  (rows in demo: 0)
Screens: Service Journal Transactions / 
Columns: ID int NOT NULL, CompanyID int, ServiceJournalID int, ServiceID int, DischargeID int, VisitID int, AdmissionID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,0), OriginalAmount decimal(18,0), Amount decimal(18,4), InsurancePercentage decimal(18,4), InsuranceTotalAmount decimal(18,4), PatientPercentage decimal(18,4), PatientTotalAmount decimal(18,4), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## HmisStatus  (rows in demo: 4, SetupTableFlag)
Screens: Hmis Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## HmisVisitStatus  (rows in demo: 4, SetupTableFlag)
Screens: Visit Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## HmisVisitTypes  (rows in demo: 2, SetupTableFlag)
Screens: Visit Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## Procedures
HmisAdmissions_Create
HmisDischarges_Create
HmisDischarges_FinalApprove
HmisDischarges_Validate
HmisMedicalRecords_Create
HmisPatientVisits_ConvertToAdmission
HmisPatientVisits_Create
HmisPatients_Create
HmisPatients_FinalApprove
HmisServiceJournalTrans_Create
HmisServiceJournal_Create
HmisServiceJournal_FinalApprove
HmisServiceJournal_Validate
