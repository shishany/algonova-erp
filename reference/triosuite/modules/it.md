# Triosuite module: IT

Tables: 7 · procedures: 0

## IT_Activities  (rows in demo: 0, MasterTableFlag)
Screens: IT Activities / نشاطات تكنولوجيا المعلومات
Columns: ID int NOT NULL, CompanyID int, ActivityDate datetime, UserID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DeviceID int, StatusID varchar(50), Note nvarchar(1000), NextAction varchar(500), CreatedUser int, CreatedDate datetime

## IT_DeviceStatus  (rows in demo: 4, SetupTableFlag)
Screens: Device Status / حالة الجهاز
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000), Color int

## IT_DeviceTypes  (rows in demo: 12, SetupTableFlag)
Screens: Device Types / أنواع الأجهزة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## IT_Devices  (rows in demo: 0, MasterTableFlag)
Screens: Devices / الأجهزة
Columns: ID int NOT NULL, CompanyID int, ParentDeviceID int, DeviceTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DeviceStatusID varchar(50), CurrentUserID int, FAID int, Barcode varchar(250), Address nvarchar(500), DeviceCost decimal(18,7), IP_Address varchar(50), AccessInfo varchar(250), InternalAccessNote varchar(250), ExternalAccessNote varchar(250), Note nvarchar(1000), CreatedBy int, CreatedDate datetime

## IT_InstalledLicense  (rows in demo: 0, MasterTableFlag)
Screens: Installed Licenses / التراخيص المثبتة
Columns: ID int NOT NULL, CompanyID int, LicenseID int, DeviceID int, StatusID varchar(50), InstalledBy int, InstalledDate datetime, RemovedDate datetime, Note nvarchar(500)
Links: LicenseID -> IT_Licenses.ID

## IT_Licenses  (rows in demo: 0, MasterTableFlag)
Screens: Licenses / تراخيص
Columns: ID int NOT NULL, CompanyID int, SoftwareID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty int, TotalAmount decimal(18,5), VendID int, StatusID varchar(50), Barcode varchar(250), AquiredDate datetime, ExpiryDate datetime, Note nvarchar(500)

## IT_Softwares  (rows in demo: 0, MasterTableFlag)
Screens: Softwares / برامج
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## Procedures

