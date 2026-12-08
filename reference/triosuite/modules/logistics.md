# Triosuite module: Logistics

Tables: 17 · procedures: 0

## LogAgreementStatus  (rows in demo: 4, SetupTableFlag)
Screens: Log Agreement Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color int, Note varchar(255)

## LogAgreements  (rows in demo: 0, MasterTableFlag)
Screens: Agreements / الاتفاقيات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AgreementDate datetime, AgreementStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, VendID int, AgreementStartDate datetime, AgreementEndDate datetime, ReceiptMethodID int, PaymentTermID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## LogDeliveryCombination  (rows in demo: 1, SetupTableFlag)
Screens: Delivery Combination / فترات التوصيل
Columns: ID int NOT NULL, CompanyID int, DeliveryMethodID int, DeliveryTermID int, CountryID varchar(20), DeliveryDays int, CustomClearanceDays int, TotalDays int, Note nvarchar(1000)

## LogDeliveryMethodDetails  (rows in demo: 0, SetupTableFlag)
Screens: Log Delivery Method Details / 
Columns: ID int NOT NULL, CompanyID int, DeliveryMethodID int, FromSiteID int, FromStoreID int, ToSiteID int, ToStoreID int, LeadTime int

## LogDeliveryMethods  (rows in demo: 6, SetupTableFlag)
Screens: Delivery Methods / 
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, StoreID int, VendID int, ProductID int, Note nvarchar(500)

## LogDeliveryOrderTrans  (rows in demo: 0)
Screens: Log Delivery Order  Trans / 
Columns: ID int NOT NULL, CompanyID int, OrderID int, ShipmentTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## LogDeliveryOrderTransDetails  (rows in demo: 0)
Screens: Log Delivery Order Trans Details / 
Columns: ID int NOT NULL, CompanyID int, OrderID int, OrderTransID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## LogDeliveryOrders  (rows in demo: 0, MasterTableFlag)
Screens: Delivery Orders / أوامر التسليم
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrderStatusID varchar(50), OrderDate datetime, AgreementID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## LogDeliveryTerms  (rows in demo: 11, SetupTableFlag)
Screens: Delivery Terms / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## LogOrderStatus  (rows in demo: 4, SetupTableFlag)
Screens: Log Order Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color int, Note varchar(255)

## LogOrders  (rows in demo: 0, MasterTableFlag)
Screens: Logistics Orders / أوامر النقل والإمداد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrderStatusID varchar(50), OrderDate datetime, OrderTypeID int, AgreementID int, ReceiptMethodID int, PaymentTermID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## LogParameter  (rows in demo: 1, SetupTableFlag)
Screens: Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, AgreementsSeqID int

## LogPickingOrderTransDetails  (rows in demo: 0)
Screens: Log Picking Order Trans Details / 
Columns: ID int NOT NULL, CompanyID int, PickingOrderID int, PickingOrderTransID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## LogPickingOrders  (rows in demo: 0, MasterTableFlag)
Screens: Picking Orders / Picking Orders
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrderStatusID varchar(50), OrderDate datetime, AgreementID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## LogServices  (rows in demo: 0, SetupTableFlag)
Screens: Companies Services / خدمات الشركات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## LogServicesPrices  (rows in demo: 0, SetupTableFlag)
Screens: Companies Services Prices / أسعار خدمات الشركات
Columns: ID int NOT NULL, CompanyID int, ServiceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## LogShipmentTypes  (rows in demo: 2, SetupTableFlag)
Screens: Shipment Types / أنواع الشحنات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## Procedures

