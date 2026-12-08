# Triosuite module: Diwan

Tables: 15 · procedures: 15

## DiwanDocumentCategories  (rows in demo: 6, SetupTableFlag)
Screens: Diwan Document Categories / فئات وثائق الديوان
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## DiwanDocumentTypes  (rows in demo: 2, SetupTableFlag)
Screens: Diwan Document Types / أنواع مستندات الديوان
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## DiwanEntityTypes  (rows in demo: 5, SetupTableFlag)
Screens: Diwan Entity Types / أنواع جهات الديوان
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IncomingSeqID int, IssuedSeqID int

## DiwanGenericAccounts  (rows in demo: 0)
Screens: Diwan Generic Accounts / الحسابات العامة للديوان
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AccountStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CountryID varchar(5), CityID int, RegistrationNumber varchar(250), RegistrationCityOfIssue int, Telephone varchar(50), Mobile varchar(50), Fax varchar(50), WebSite varchar(250), Address nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## DiwanIncoming  (rows in demo: 0)
Screens: Incoming Transaction / معاملة واردة
Columns: ID int NOT NULL, CompanyID int, IncomingDate datetime, IncomingStatusID varchar(50), IncomingTransTypeID varchar(50), EntityTypeID nvarchar(100), EntityCode nvarchar(100), EntityID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransactionPriorityID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## DiwanIncomingTrans  (rows in demo: 0)
Screens: Diwan Incoming Trans / معاملات الديوان الواردة
Columns: ID int NOT NULL, CompanyID int, IncomingID int, IncomingNumber varchar(50), DocumentCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, OrgID int, ProjectID int, EntityTypeID nvarchar(100), EntityCode nvarchar(100), EntityID int, TransactionCopyID nvarchar(100), DocumentTypeID varchar(50), DocumentID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: IncomingID -> DiwanIncoming.ID

## DiwanIncomingTransTypes  (rows in demo: 2, SetupTableFlag)
Screens: Diwan Incoming Trans Type / نوع المعاملة الواردة عن الديوان
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## DiwanIssued  (rows in demo: 0)
Screens: Issued Transaction / معاملة صادرة
Columns: ID int NOT NULL, CompanyID int, IssuedDate datetime, IssuedStatusID varchar(50), IssuedTransTypeID varchar(50), EntityTypeID nvarchar(100), EntityCode nvarchar(100), EntityID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransactionPriorityID int, IncomingID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## DiwanIssuedEntity  (rows in demo: 0)
Screens: Diwan Issued Entity / جهة صادرة عن الديوان
Columns: ID int NOT NULL, CompanyID int, IssuedID int, EntityTypeID nvarchar(100), EntityCode nvarchar(100), EntityID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500), TransactionCopyID nvarchar(100)

## DiwanIssuedTrans  (rows in demo: 0)
Screens: Diwan Issued Trans / معاملات الديوان الصادره
Columns: ID int NOT NULL, CompanyID int, IssuedID int, IssuedNumber varchar(50), ReferenceNumber varchar(50), DocumentCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, OrgID int, ProjectID int, EntityTypeID nvarchar(100), EntityCode nvarchar(100), EntityID int, TransactionCopyID nvarchar(100), IncomingID int, IncomingTransID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: IssuedID -> DiwanIssued.ID

## DiwanIssuedTransTypes  (rows in demo: 2, SetupTableFlag)
Screens: Diwan Issued Trans Type / نوع المعاملة الصادرة عن الديوان
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## DiwanParameter  (rows in demo: 1, SetupTableFlag)
Screens: Diwan Parameter / معلمة الديوان
Columns: ID int NOT NULL, CompanyID int, GenericAccountSeqID int

## DiwanTransStatus  (rows in demo: 11, SetupTableFlag)
Screens: Diwan Trans Status / حالة المعاملات في الديوان
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color nvarchar(100)

## DiwanTransactionCopy  (rows in demo: 2, SetupTableFlag)
Screens: Diwan Transaction Copy / نسخة من معاملة الديوان
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100)

## DiwanTransactionPriority  (rows in demo: 7, SetupTableFlag)
Screens: Diwan Transaction Priority / أولوية معاملات الديوان
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100)

## Procedures
DiwanGenericAccounts_Create
DiwanIncoming_Clear
DiwanIncoming_Confirm
DiwanIncoming_Create
DiwanIncoming_FinalApprove
DiwanIncoming_Incoming
DiwanIncoming_Issued
DiwanIncoming_Reject
DiwanIssued_Clear
DiwanIssued_Confirm
DiwanIssued_Create
DiwanIssued_FinalApprove
DiwanIssued_Incoming
DiwanIssued_Issued
DiwanIssued_Reject
