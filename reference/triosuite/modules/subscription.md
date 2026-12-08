# Triosuite module: Subscription

Tables: 222 · procedures: 354

## EdFamilyMembersOrder  (rows in demo: 6, SetupTableFlag)
Screens: Family Members Order / ترتيب أفراد الأسرة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SalesCouponJournalTypes  (rows in demo: 4, SetupTableFlag)
Screens: Coupon Journal Type / انواع حساب الكوبون
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, SalesLedgerAccountID int

## SalesCouponPriningStatus  (rows in demo: 5, SetupTableFlag)
Screens: SalesCouponPriningStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionActivation  (rows in demo: 0, MasterTableFlag)
Screens: Activation / التفعيل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransDate datetime, CustID int, ContractID int, TransStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), ApplyOnSubscriptions bit, SubscriptionNameID int, PackageTypeID varchar(50), TransactionTypeID varchar(50), PreviousStartDate datetime, PreviousEndDate datetime, StartDate datetime, EndDate datetime, WarrantyMonthPeriod int, MachineNumber nvarchar(510), FetchAutomatic bit, SubscriptionsSelectAll bit, SubscriptionsUnSelectAll bit, WorkOrderID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; SubscriptionNameID -> InvProducts.ID; TransStatusID -> SubscriptionActivationStatus.ID; ContractID -> SubscriptionContracts.ID; PackageTypeID -> SubscriptionPackageTypes.ID; TransactionTypeID -> SubscriptionTransactionTypes.ID; WorkOrderID -> SubscriptionWorkOrders.ID

## SubscriptionActivationStatus  (rows in demo: 6, SetupTableFlag)
Screens: Subscription Activation Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510)

## SubscriptionActivationSubscriptions  (rows in demo: 0)
Screens: Subscription Activation Subscriptions / 
Columns: ID int NOT NULL, CompanyID int, ActivationID int, ContractID int, SubscriptionID int, SelectFlag bit, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SubscriptionStatusID varchar(50), SubscriptionInstallationStatusID varchar(50), MachineNumber int, ChassisNumber int, PreviousStartDate datetime, PreviousEndDate datetime, StartDate date, EndDate date, PreviousWarrantyMonthPeriod int, WarrantyMonthPeriod int, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; ActivationID -> SubscriptionActivation.ID; ContractID -> SubscriptionContracts.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionAdditionStatus  (rows in demo: 11, SetupTableFlag)
Screens: Addition Status / حالة الاضافه
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionAdditionSubscriptionDeviceAccessories  (rows in demo: 0)
Screens: Addition Trans Details / تفاصيل حركات الاضافه
Columns: ID int NOT NULL, CompanyID int, AdditionID int, AdditionSubscriptionID int, AdditionTransID int, AdditionDeviceID int, SubscriptionID int, SubscriptionDeviceID int, SubscriptionAccessoriesID int, SelectFlag bit, ProductTemplateID int, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Amount decimal(18,6), ParentID int, Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionDeviceID -> SubscriptionAdditionSubscriptionDevices.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; AdditionTransID -> SubscriptionAdditionTrans.ID; SubscriptionAccessoriesID -> SubscriptionDeviceDetails.ID; SubscriptionDeviceID -> SubscriptionDevices.ID; MachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionAdditionSubscriptionDeviceAccessoriesAddition  (rows in demo: 0)
Screens: Subscription Addition Subcription Device Accessories Addition / 
Columns: ID int NOT NULL, CompanyID int, AdditionID int, AdditionSubscriptionID int, AdditionDeviceID int, AdditionDeviceAccessoriesID int, SubscriptionID int, SubscriptionDeviceID int, SubscriptionAccessoriesID int, SubscriptionAccessoriesAdditionID int, SelectFlag bit, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Amount decimal(18,6), ParentID int, Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; AdditionID -> SubscriptionAdditions.ID; AdditionDeviceAccessoriesID -> SubscriptionAdditionSubscriptionDeviceAccessories.ID; AdditionDeviceID -> SubscriptionAdditionSubscriptionDevices.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; SubscriptionAccessoriesID -> SubscriptionDeviceDetails.ID; SubscriptionAccessoriesAdditionID -> SubscriptionDeviceDetailsAddition.ID; SubscriptionDeviceID -> SubscriptionDevices.ID; MachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionAdditionSubscriptionDeviceAddition  (rows in demo: 0)
Screens: Subscription Addition Subcription Device Addition / 
Columns: ID int NOT NULL, CompanyID int, AdditionID int, AdditionSubscriptionID int, AdditionDeviceID int, SubscriptionID int, SubscriptionDeviceID int, SubscriptionDeviceAdditionID int, SelectFlag bit, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Amount decimal(18,6), ParentID int, Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; AdditionID -> SubscriptionAdditions.ID; AdditionDeviceID -> SubscriptionAdditionSubscriptionDevices.ID; SubscriptionDeviceAdditionID -> SubscriptionDeviceAdditions.ID; SubscriptionDeviceID -> SubscriptionDevices.ID; MachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionAdditionSubscriptionDevices  (rows in demo: 0)
Screens: Addition Trans Devices / حركات اضافات الاجهزة
Columns: ID int NOT NULL, CompanyID int, AdditionID int, AdditionSubscriptionID int, AdditionTransID int, SubscriptionID int, SubscriptionDeviceID int, SelectFlag bit, ProductTemplateID int, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Amount decimal(18,6), ParentID int, Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionTransID -> SubscriptionAdditionTrans.ID; SubscriptionDeviceID -> SubscriptionDevices.ID; MachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionAdditionSubscriptionServices  (rows in demo: 0)
Screens: Addition Trans Services / خدمات حركات الاضافه
Columns: ID int NOT NULL, CompanyID int, AdditionID int, AdditionSubscriptionID int, AdditionTransID int, SubscriptionID int, SubscriptionServiceID int, SelectFlag bit, VisitFlag bit, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ActiveOnNotification bit, ActiveOnSms bit, MachineNumber int, ChassisNumber int, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Amount decimal(18,6), CurrencyID varchar(4), Details varchar(255), ParentID int, Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionTransID -> SubscriptionAdditionTrans.ID; MachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; SubscriptionServiceID -> SubscriptionServices.ID

## SubscriptionAdditionSubscriptions  (rows in demo: 0)
Screens: Subscription Addition Subcriptions / 
Columns: ID int NOT NULL, CompanyID int, AdditionID int, ContractID int, SelectFlag bit, SubscriptionID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Amount decimal(18,6), SalesQuotationID int, SalesQuotationTransID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; SalesQuotationID -> SalesQuotations.ID; SalesQuotationTransID -> SalesQuotationTrans.ID; AdditionID -> SubscriptionAdditions.ID; ContractID -> SubscriptionContracts.ID; MachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionAdditionTrans  (rows in demo: 0)
Screens: Addition Trans / حركات الاضافه
Columns: ID int NOT NULL, CompanyID int, AdditionID int, ContractID int, SalesQuotationID int, SalesQuotationTransID int, BOQID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), EnteredQty decimal(18,6), BOQQty decimal(18,6), AllocatedQty decimal(18,6), RemainingQty decimal(18,6), UOMID int, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), WarrantyMonthPeriod int, AmountPerUnit decimal(18,6), TotalAmount decimal(18,6), CurrencyID varchar(4), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, AvailableQty decimal(18,6), Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; SalesQuotationID -> SalesQuotations.ID; SalesQuotationTransID -> SalesQuotationTrans.ID; AdditionID -> SubscriptionAdditions.ID; ContractID -> SubscriptionContracts.ID; PackageTypeID -> SubscriptionPackageTypes.ID

## SubscriptionAdditionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Subscription Addition Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionAdditions  (rows in demo: 0)
Screens: Additions / اضافات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransDate datetime, TransStatusID varchar(50), CustID int, CustCode varchar(50), ContractID int, SubscriptionNameID int, AdditionTypeID varchar(50), SalesQuotationID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber nvarchar(510), CurrencyID varchar(4), SubscriptionSelectAll bit, SubscriptionUnSelectAll bit, DeviceSelectAll bit, DeviceUnSelectAll bit, AccessorieSelectAll bit, AccessorieUnSelectAll bit, ServiceSelectAll bit, ServiceUnselectAll bit, Qty int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; SubscriptionNameID -> InvProducts.ID; SalesQuotationID -> SalesQuotations.ID; TransStatusID -> SubscriptionAdditionStatus.ID; AdditionTypeID -> SubscriptionAdditionTypes.ID; ContractID -> SubscriptionContracts.ID

## SubscriptionAppointmentChangeResourceStatus  (rows in demo: 6, SetupTableFlag)
Screens: Appointment Change Resource Status / حالة تغير مورد الموعد
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionAppointmentChangeResources  (rows in demo: 0)
Screens: Appointment Change Resources / تغير المورد للموعد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ChangeStatusID varchar(50), FromResources int, ToResources int, CustID int, AppointmentDate datetime, Date datetime, AppointmentID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## SubscriptionAppointmentChangeResourcesTrans  (rows in demo: 0)
Screens: Appointment Change Resources Trans / حركات تغير المورد للموعد
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, AppointmentDate datetime, AppointmentTime datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromResourceID int, ToResourceID int, MapUrl varchar(-1), MachineNumber varchar(50), ChassisNumber varchar(250), Note nvarchar(1000), CreatedUser int, CreatedDate datetime, CustName varchar(250), WorkOrderID int, WorkOrderTransID int, AppointmentChangeResourcesID int, AppointmentID int, AppointmentTransID int, SubscriptionID int

## SubscriptionAppointmentDeviceRpt  (rows in demo: 0)
Screens: Subscription Appointment Device Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Products varchar(250), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), Resources varchar(250), ResourcesDescriptionEn nvarchar(-1), ResourcesDescriptionAr nvarchar(-1)

## SubscriptionAppointmentDeviceTemp  (rows in demo: 0)
Screens: Subscription Appointment Device / 
Columns: ID int NOT NULL, CompanyID int, RptID int, AppointmentDate datetime, AppointmentTime datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ResourceID int, ResourceDescriptionAr nvarchar(500), ResourceDescriptionEn nvarchar(500), CustID int, CustDescriptionAr nvarchar(500), CustDescriptionEn nvarchar(500), ProductID int, ProductDescriptionAr nvarchar(500), ProduuctDescriptionEn nvarchar(500), Qty int, WorkOrderID int, WorkOrderTransID int

## SubscriptionAppointmentNonCompletedReasonType  (rows in demo: 1, SetupTableFlag)
Screens: Appointment Non Completed Reason Type / انواع اسباب عدم اكتمال الموعد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NonCompleteActionID varchar(50), CreatedUser int, CreatedDate datetime

## SubscriptionAppointmentStatus  (rows in demo: 7, SetupTableFlag)
Screens: Appointment Status / حالة الموعد
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionAppointmentTrans  (rows in demo: 0)
Screens: Training Appointments / مواعيد التدريب; Work Order Appointment Trans / حركات مواعيد طلب العمل
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderTransID int, AppointmentID int, SubscriptionID int, CustCode varchar(50), CustID int, CustName nvarchar(510), OrderTypeID varchar(50), ResourceID int, ResourceName varchar(250), MapUrl varchar(-1), Address nvarchar(500), InCompany bit, SelectFlag bit, MachineNumber int, PlateNumber varchar(50), ChassisNumber int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AppointmentDate datetime, AppointmentTime datetime, AppointmentTransStatusID varchar(50), ProgressionID varchar(50), NonCompletedReasonTypeID int, Training bit, TrainingFormID int, TrainingSiteID varchar(255), ClientApproveReplacement bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SubscriptionAppointmentTransStatus  (rows in demo: 8, SetupTableFlag)
Screens: Appointment Trans Status / حالة حركات الموعد
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionAppointmentTransWages  (rows in demo: 0)
Screens: SubscriptionAppointmentTransWages / 
Columns: ID int NOT NULL, CompanyID int, AppointmentTransID int, SelectFlag bit, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), ProductTemplateID int

## SubscriptionAppointments  (rows in demo: 0)
Screens: Work Order Appointments / مواعيد طلب العمل
Columns: ID int NOT NULL, CompanyID int, CustID int, CustCode varchar(50), WorkOrderID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AppointmentStatusID varchar(50), ProgressionID varchar(50), ResourceID int, AidedResources varchar(250), AppointmentDate datetime, AppointmentTime datetime, MapUrl varchar(-1), Address nvarchar(500), InCompany bit, ClientApproveReplacement bit, ConfirmedAppointment bit, ConfirmNonCompletedTrans bit, NonCompletedReasonTypeID int, SelectAll bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SubscriptionAuthorizedContacts  (rows in demo: 0)
Screens: Subscription Authorization Contacts / 
Columns: ID int NOT NULL, CompanyID int, ContractID int, WorkOrderID int, WorkOrderTransID int, SubscriptionID int, ModificationWorkOrderID int, ModificationAuthorizationID int, CustID int, ContactTypeID int, AuthorizedContacts varchar(250), CreatedUser int, CreatedDate datetime

## SubscriptionAuthorizedContactsTypes  (rows in demo: 2, SetupTableFlag)
Screens: Authorization Contacts Types / انواع جهات التفويض
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## SubscriptionBackUpBatteryStatus  (rows in demo: 0, SetupTableFlag)
Screens: BackUp Battery Status / حالة البطاريه الاحتياطيه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SubscriptionCancelReasons  (rows in demo: 5, SetupTableFlag)
Screens: Cancel Reasons / اسباب الالغاء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SubscriptionCancelationStatus  (rows in demo: 6, SetupTableFlag)
Screens: Cancelation Status / حالة إلغاء الاشتراك
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionCancelationSubscriptions  (rows in demo: 0)
Screens: Subscription Cancelation Subscriptions / 
Columns: ID int NOT NULL, CompanyID int, CancelationID int, ContractID int, SubscriptionID int, SelectFlag bit, ProductTemplateID int, ProductID int, SubscriptionStatusID varchar(50), SubscriptionInstallationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; CancelationID -> SubscriptionCancelations.ID; ContractID -> SubscriptionContracts.ID; ContractTypeID -> SubscriptionContractTypes.ID; MachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionCancelations  (rows in demo: 0)
Screens: Cancellation / إلغاء الاشتراك
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransDate datetime, TransStatusID varchar(50), CustID int, ContractID int, SubscriptionNameID int, PackageTypeID varchar(50), CancelReasonID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber nvarchar(510), CreateWorkOrder bit, CreateModificationWorkOrder bit, FetchAutomatic bit, SubscriptionsSelectAll bit, SubscriptionsUnSelectAll bit, WorkOrderID int, DirectWorkOrderID int, ModificationID int, MatchingID int, CancelContract bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; SubscriptionNameID -> InvProducts.ID; ContractID -> SubscriptionContracts.ID; PackageTypeID -> SubscriptionPackageTypes.ID; WorkOrderID -> SubscriptionWorkOrders.ID

## SubscriptionCauseOfVisit  (rows in demo: 2, SetupTableFlag)
Screens: Cause Of Visit / سبب الزياره
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SubscriptionClosedContractRPT  (rows in demo: 0)
Screens: Subscription Closed Contract Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, FromDate datetime, ToDate datetime, PeriodRange varchar(255), Companies varchar(255), CompaniesDescriptionEn nvarchar(500), CompaniesDescriptionAr nvarchar(500), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), SalesMan decimal(18,0), SalesManIDDescriptionEn nvarchar(500), SalesManIDDescriptionAr nvarchar(500), Customers varchar(250), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500)

## SubscriptionClosedContractTemp  (rows in demo: 0)
Screens: Closed Contract / 
Columns: ID int NOT NULL, CompanyID int, RPTID int, CustID int, CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), ContractDate datetime, Code varchar(255), Account varchar(255), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), SalesManID int, SalesManIDDescriptionEn nvarchar(500), SalesManIDDescriptionAr nvarchar(500), SubscriptionsQty int, AdditionQty int, NetQty int, FullNameEn varchar(255)

## SubscriptionConfigurationDeviceExcel  (rows in demo: 0)
Screens: Configuration Device Excel / 
Columns: ID int NOT NULL, CompanyID int, ConfigurationID int, ProductSN varchar(255), MacAddress varchar(250), SimNumber varchar(100), SimSN varchar(100)
Links: ConfigurationID -> SubscriptionConfigurationDevices.ID

## SubscriptionConfigurationDevices  (rows in demo: 0)
Screens: Configuration Devices / تعريف الاجهزه
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ConfigurationStatus varchar(50), ConfigurationDate datetime, ConfigurationTypeID int, ProductID int, FirmwareID int, BarcodesList varchar(1500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EngineerID varchar(255), SiteID int, StoreID int, CustID int, ValidationNote varchar(255), TestDevicesID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SubscriptionConfigurationDevicesIgnoredSerials  (rows in demo: 0)
Screens: Configuration Devices Ignored Serials / 
Columns: ID int NOT NULL, CompanyID int, ConfigurationID int, ProductID int, ProductSN varchar(50), IgnoringReason nvarchar(510)

## SubscriptionConfigurationDevicesStatus  (rows in demo: 7, SetupTableFlag)
Screens: Configuration Device Status / حالة تعريف الجهاز
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionConfigurationDevicesTrans  (rows in demo: 0)
Screens: Configuration Devices Trans / حركات تعريف الاجهزه
Columns: ID int NOT NULL, CompanyID int, ConfigurationID int, Seq int, ConfigDate datetime, SimProviderID varchar(50), SimNumber int, ProductName nvarchar(510), SimOwnerID varchar(50), ProductID int, SerialID int, ProductSN varchar(100), MacAddress varchar(250), ConfigurationTypeID int, FirmwareID int, EngineerID int

## SubscriptionConfigurationTypes  (rows in demo: 14, SetupTableFlag)
Screens: Configuration Types / انواع التعريف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Products nvarchar(500), Customers varchar(250), ConfigurationCode varchar(1500), ActiveFlag bit

## SubscriptionContractBOQ  (rows in demo: 0)
Screens: Subscription Contract BOQ / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionContractID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Qty decimal(18,6), AllocatedQty decimal(18,6), RemainingQty decimal(18,6), UOMID int, AmountPerUnit decimal(18,6), TotalAmount decimal(18,6), InvoicedAmount decimal(18,6), RemainingAmount decimal(18,6), WarrantyMonthPeriod int, SalesQuotationID int, SalesQuotationTransID int, ContractWizardID int, ContractWizardTransBOQID int, WizardSalesQuotationID int, WizardSalesQuotationBOQID int, AdditionID int, AdditionTransID int, CurrencyID varchar(4), Note nvarchar(3000), CreatedUser int, CreatedDate datetime
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; SalesQuotationID -> SalesQuotations.ID; SalesQuotationTransID -> SalesQuotationTrans.ID; AdditionID -> SubscriptionAdditions.ID; AdditionTransID -> SubscriptionAdditionTrans.ID; SubscriptionContractID -> SubscriptionContracts.ID; ContractTypeID -> SubscriptionContractTypes.ID; ContractWizardID -> SubscriptionContractWizard.ID; ContractWizardTransBOQID -> SubscriptionContractWizardTransBOQ.ID; PackageTypeID -> SubscriptionPackageTypes.ID; WizardSalesQuotationBOQID -> SubscriptionWizardSalesQuotationBOQ.ID; WizardSalesQuotationID -> SubscriptionWizardSalesQuotations.ID

## SubscriptionContractDiscounts  (rows in demo: 0)
Screens: Subscription Contract Discounts / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionContractID int, SubscriptionNames varchar(200), DiscountTypeID int, DiscountPercentage decimal(18,6), FromDate date, ToDate date, Continually bit, CreatedUser int, CreatedDate datetime
Links: SubscriptionContractID -> SubscriptionContracts.ID; DiscountTypeID -> SubscriptionDiscountType.ID

## SubscriptionContractStatus  (rows in demo: 8, SetupTableFlag)
Screens: Contract  Status / حالة العقد
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionContractStatusRpt  (rows in demo: 0)
Screens: Subscription Contract Status Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Contracts int, ContractsDescriptionEn varchar(-1), ContractsDescriptionAr varchar(-1), Subscriptions int, SubscriptionsDescriptionEn varchar(-1), SubscriptionsDescriptionAr varchar(-1), Customers int, CustomersDescriptionEn varchar(-1), CustomersDescriptionAr varchar(-1), ContractTypeID int, PeriodTypeID varchar(50), SubscriptionStatusID varchar(50)

## SubscriptionContractStatusTemp  (rows in demo: 0)
Screens: Contract Status / حالة العقد
Columns: ID int NOT NULL, CompanyID int, RptID int, ContractID int, ContractDescriptionEn nvarchar(500), ContractDescriptionAr nvarchar(500), CustID int, CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), SubscriptionID int, SubscriptionDescriptionEn nvarchar(500), SubscriptionDescriptionAr nvarchar(500), ProductID int, ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), SubscriptionStatusID varchar(50), SubscriptionStatusDescriptionEn nvarchar(500), SubscriptionStatusDescriptionAr nvarchar(500), LastInvoiceDate datetime, StartDate datetime, EndDate datetime, ActualStartDate datetime, ActualEndDate datetime, Amount decimal(18,6), DetailsAmount decimal(18,6), TotalAmount decimal(18,6), Indicator varbinary
Links: RptID -> SubscriptionContractStatusRpt.ID

## SubscriptionContractTypes  (rows in demo: 2, SetupTableFlag)
Screens: Contract Types / انواع العقد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IntermediateLedgerAccountID int, SalesAccountID int, Note nvarchar(1000)

## SubscriptionContractWizard  (rows in demo: 0)
Screens: Subscription Contract Wizard / معالج عقود الاشتراكات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransDate datetime, TransStatusID varchar(50), CustID int, WizardSalesQuotationID int, SalesQuotationID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), PlanTypeID int, PlanTypeValue int, DemoFlag bit, ValidDemoDate datetime, SalesDivisionID int, SalesManID int, CurrencyID varchar(4), SimCardOwnerID varchar(50), SimProviderID varchar(50), SimStatusID varchar(50), SimInstallStatusID varchar(50), ActivationDate datetime, SimPackageID varchar(50), SimPeriodTypeID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; SalesQuotationID -> SalesQuotations.ID; ContractTypeID -> SubscriptionContractTypes.ID; TransStatusID -> SubscriptionContractWizardStatus.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SimCardOwnerID -> SubscriptionSimCardOwner.ID; SimPackageID -> SubscriptionSimCardPackages.ID; SimInstallStatusID -> SubscriptionSimInstallStatus.ID; SimProviderID -> SubscriptionSimProvider.ID; SimStatusID -> SubscriptionSimStatus.ID; WizardSalesQuotationID -> SubscriptionWizardSalesQuotations.ID

## SubscriptionContractWizardQuotations  (rows in demo: 0)
Screens: Subscription Contract Wizard Quotations / 
Columns: ID int NOT NULL, CompanyID int, ContractWizardID int, WizardSalesQuotationID int, WizardSalesQuotationBOQID int, SalesQuotationID int, SalesQuotationTransID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, QoutationQty decimal(18,6), QoutationAllocatedQty decimal(18,6), QoutationRemainingQty decimal(18,6), Qty decimal(18,6), UOMID int, AmountPerUnit decimal(18,6), TotalAmount decimal(18,6), WarrantyMonthPeriod int, CurrencyID varchar(4), Note nvarchar(1000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; SalesQuotationID -> SalesQuotations.ID; SalesQuotationTransID -> SalesQuotationTrans.ID; ContractTypeID -> SubscriptionContractTypes.ID; ContractWizardID -> SubscriptionContractWizard.ID; PackageTypeID -> SubscriptionPackageTypes.ID; WizardSalesQuotationBOQID -> SubscriptionWizardSalesQuotationBOQ.ID; WizardSalesQuotationID -> SubscriptionWizardSalesQuotations.ID

## SubscriptionContractWizardSimCard  (rows in demo: 0)
Screens: Subscription Contract Wizard Sim card / 
Columns: ID int NOT NULL, CompanyID int, ContractWizardID int, ContractWizardTransID int, DuplicateFlag bit, AllowDuplicate bit, CustID int, AccountID int, SimCardOwnerID varchar(50), SimProviderID varchar(50), SimCardID int, SimNumber varchar(250), SimSN varchar(250), SimStatusID varchar(50), SimInstallStatusID varchar(50), ActivationDate datetime, TerminationDate datetime, SimPrice decimal(18,6), SimPackageID varchar(50), SimPeriodTypeID varchar(50), CustName nvarchar(500), Telephone varchar(30), Mobile varchar(30), MachineNumber varchar(50), ValidateCheck bit, ValidateNote nvarchar(-1)
Links: AccountID -> CRMAccounts.ID; CustID -> CustTable.ID; ContractWizardID -> SubscriptionContractWizard.ID; ContractWizardTransID -> SubscriptionContractWizardTrans.ID; SimCardID -> SubscriptionSimCard.ID; SimCardOwnerID -> SubscriptionSimCardOwner.ID; SimPackageID -> SubscriptionSimCardPackages.ID; SimInstallStatusID -> SubscriptionSimInstallStatus.ID; SimProviderID -> SubscriptionSimProvider.ID; SimStatusID -> SubscriptionSimStatus.ID

## SubscriptionContractWizardSimCardExcel  (rows in demo: 0)
Screens: Contract Wizard Sim Card Excel / 
Columns: ImportID int, CustName nvarchar(500), Mobile varchar(30), Telephone varchar(30), MachineNumber varchar(50), SimNumber varchar(255), SimSN varchar(255), SimPrice decimal(18,16)

## SubscriptionContractWizardStatus  (rows in demo: 8, SetupTableFlag)
Screens: SubscriptionContractWizardStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionContractWizardTrans  (rows in demo: 0)
Screens: Subscription Contract Wizard Trans / 
Columns: ID int NOT NULL, CompanyID int, ContractWizardID int, SalesQuotationID int, SubscriptionContractID int, ContractDate datetime, ContractStatusID varchar(50), NewContractFlag bit, CustID int, LegalName nvarchar(500), AccountID int, SubscriptionCustContractID int, InvoiceCustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), PlanTypeID int, PlanTypeValue int, Qty int, AmountPerUnit decimal(18,6), TotalAmount decimal(18,6), CurrencyID varchar(4), StartDate date, EndDate date, SalesDivisionID int, SalesManID int, TaxGroupID int, CustPostingProfileID int, SimCardOwnerID varchar(50), SimProviderID varchar(50), SimStatusID varchar(50), SimInstallStatusID varchar(50), ActivationDate datetime, SimPackageID varchar(50), SimPeriodTypeID varchar(50), ValidateCheck bit, ValidateNote nvarchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: AccountID -> CRMAccounts.ID; CustID -> CustTable.ID; InvoiceCustID -> CustTable.ID; SalesQuotationID -> SalesQuotations.ID; SubscriptionContractID -> SubscriptionContracts.ID; SubscriptionCustContractID -> SubscriptionContracts.ID; ContractTypeID -> SubscriptionContractTypes.ID; ContractWizardID -> SubscriptionContractWizard.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SimCardOwnerID -> SubscriptionSimCardOwner.ID; SimPackageID -> SubscriptionSimCardPackages.ID; SimInstallStatusID -> SubscriptionSimInstallStatus.ID; SimProviderID -> SubscriptionSimProvider.ID; SimStatusID -> SubscriptionSimStatus.ID

## SubscriptionContractWizardTransBOQ  (rows in demo: 0)
Screens: Subscription Contract Wizard Trans BOQ / 
Columns: ID int NOT NULL, CompanyID int, ContractWizardID int, ContractWizardTransID int, WizardSalesQuotationID int, WizardSalesQuotationBOQID int, SalesQuotationID int, SalesQuotationTransID int, SubscriptionContractID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), WarrantyMonthPeriod int, ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Qty decimal(18,6), UOMID int, AmountPerUnit decimal(18,6), TotalAmount decimal(18,6), CurrencyID varchar(4), Note nvarchar(3000)
Links: ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; SalesQuotationID -> SalesQuotations.ID; SalesQuotationTransID -> SalesQuotationTrans.ID; SubscriptionContractID -> SubscriptionContracts.ID; ContractTypeID -> SubscriptionContractTypes.ID; ContractWizardID -> SubscriptionContractWizard.ID; ContractWizardTransID -> SubscriptionContractWizardTrans.ID; PackageTypeID -> SubscriptionPackageTypes.ID; WizardSalesQuotationBOQID -> SubscriptionWizardSalesQuotationBOQ.ID; WizardSalesQuotationID -> SubscriptionWizardSalesQuotations.ID

## SubscriptionContracts  (rows in demo: 4, MasterTableFlag)
Screens: Contracts / العقود
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ContractDate datetime, ContractStatusID varchar(50), CustID int, CustCode varchar(50), LegalName nvarchar(510), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvoiceCustID int, InvoiceTypeID varchar(50), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), PlanTypeID int, PlanTypeValue int, Qty int, AdditionQty int, CanceledQty int, NetQty int, CurrencyID varchar(4), StartDate date, EndDate date, ActualStartDate datetime, ActualEndDate datetime, DiscountTypeID int, DiscountPercentage decimal(18,6), DiscountEndDate date, TempDeInstallDiscountPercentage decimal(18,6), SalesDivisionID int, SalesManID int, DemoFlag bit, ISPContract bit, ValidDemoDate datetime, ApproveBelowBudget bit, LastCalculationDate date, TaxGroupID int, CustPostingProfileID int, SalesQuotationID int, ContractWizardID int, ContractWizardTransID int, ValidationSimCardFlag bit, TrainingID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; InvoiceCustID -> CustTable.ID; SalesQuotationID -> SalesQuotations.ID; ContractTypeID -> SubscriptionContractTypes.ID; InvoiceTypeID -> SubscriptionInvoiceTypes.ID; PackageTypeID -> SubscriptionPackageTypes.ID

## SubscriptionContractsLogs  (rows in demo: 0)
Screens: Subscription Contracts Logs / 
Columns: ID int NOT NULL, CompanyID int, ContractID int, LogDate datetime, ContractStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceTable varchar(250), ReferenceRecord int, CreatedUser int, CreatedDate datetime
Links: ContractID -> SubscriptionContracts.ID; ContractStatusID -> SubscriptionContractStatus.ID

## SubscriptionContractsPaymentTypes  (rows in demo: 2, SetupTableFlag)
Screens: Subscription Contracts Payment Type / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SubscriptionConvertType  (rows in demo: 3, SetupTableFlag)
Screens: Convert Types / انواع التحويل
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionCustomerProductBulk  (rows in demo: 0)
Screens: Customer Product Bulk / حزمة مواد العميل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, ProductID int, StatusID varchar(50), SiteID int, StoreID int, SerialsList nvarchar(-1), Qty int, ReceivedQty int, IsConfigured bit, Received bit, BulkDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; ProductID -> InvProducts.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; StatusID -> SubscriptionCustomerProductStatus.ID

## SubscriptionCustomerProductBulkExcel  (rows in demo: 0)
Screens: Customer Product Bulk Excel / 
Columns: ImportID int, ProductSN varchar(255), IsConfigured bit, Received bit, MacAddress varchar(250)

## SubscriptionCustomerProductBulkTrans  (rows in demo: 0)
Screens: Customer Product Bulk Trans / حركات حزمة المواد للعميل
Columns: ID int NOT NULL, CompanyID int, BulkID int, Seq int, CustID int, ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, SN varchar(255), SerialID int, MacAddress varchar(250), BarCode varchar(250), SerialStatusID varchar(50), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, IsConfigured bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: CustID -> CustTable.ID; ProductID -> InvProducts.ID; SerialID -> InvProductSerials.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; UOMID -> InvUOM.ID; BulkID -> SubscriptionCustomerProductBulk.ID

## SubscriptionCustomerProductStatus  (rows in demo: 6, SetupTableFlag)
Screens: SubscriptionCustomerProductStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## SubscriptionCustomerTickets  (rows in demo: 0, MasterTableFlag)
Screens: Customer Tickets / تذاكر العملاء
Columns: ID int NOT NULL, CompanyID int, CustID int, CustomerName nvarchar(510), AccountManagerID int, SubscriptionID int, MachineNumber nvarchar(510), ChassisNumber nvarchar(510), TicketTypeID int, TicketTypeTransID int, TicketSourceID varchar(50), CustActionTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TicketStatusID varchar(50), TicketDate datetime, TicketNote nvarchar(3000), ActionStatusID varchar(50), ContractID int, CustomerFeedback varchar(255), EditDate datetime, SubscriptionBulkTicketID varchar(255), SubscriptionTicketID varchar(255), SupportTeamFeedback varchar(255), LastRepliedDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## SubscriptionCustomerTicketsFeedback  (rows in demo: 0)
Screens: SubscriptionCustomerTicketsFeedback / 
Columns: ID int NOT NULL, CompanyID int, CustTicketID int, FeedbackDate datetime, CustFeedbackNote nvarchar(3000), FeedbackNote nvarchar(3000), TicketID varchar(255), BulkTicketID varchar(255), CreatedUser varchar(255)

## SubscriptionCustomerTicketsRpt  (rows in demo: 0)
Screens: Subscription Customer Tickets Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(2000), FromDate datetime, ToDate datetime, Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), Customers nvarchar(2000), CustomersDescriptionEn nvarchar(2000), CustomersDescriptionAr nvarchar(2000), PeriodRangeID varchar(50)

## SubscriptionCustomerTicketsTemp  (rows in demo: 0)
Screens: Subscription Customer Tickets / 
Columns: ID int NOT NULL, CompanyID int, RptID int, TicketID int, TicketDescriptionEn nvarchar(2000), TicketDescriptionAr nvarchar(2000), CustID int, CustCode varchar(255), CustDescriptionEn nvarchar(2000), CustDescriptionAr nvarchar(2000), CreatedDate datetime, ReplyDate datetime, Duration int

## SubscriptionDailyTicketsRpt  (rows in demo: 0)
Screens: Subscription Daily Tickets Prerequisites / 
Columns: ID int NOT NULL, CompanyID int, PeriodRangeID varchar(50), ToDate datetime, FromDate datetime, Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1)

## SubscriptionDailyTicketsTemp  (rows in demo: 0)
Screens: Daily Tickets / البطاقات اليوميه
Columns: ID int NOT NULL, CompanyID int, CustID int, CustomerName nvarchar(510), CustomersDescriptionEn nvarchar(-1), CustDescriptionAr nvarchar(500), TicketID int, TicketTypeID int, TicketTypeDescriptionEn nvarchar(510), TicketTypeDescriptionAr nvarchar(510), TicketTypeTransID int, TicketTypeTransDescriptionEn nvarchar(510), TicketTypeTransDescriptionAr nvarchar(510), TicketDescriptionEn nvarchar(510), TicketDescriptionAr nvarchar(510), TicketStatusID varchar(50), AssignedToEmpID int, EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), CurrentEmployee nvarchar(510), TicketDate datetime, RptID int

## SubscriptionDataCorrection  (rows in demo: 0, MasterTableFlag)
Screens: Data Correction / تصحيح البيانات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr varchar(250), StatusID varchar(255), CreatedDate datetime, CreatedUser varchar(50)

## SubscriptionDataCorrectionContractDetails  (rows in demo: 0)
Screens: SubscriptionDataCorrectionContractDetails / 
Columns: ID int NOT NULL, CompanyID int, CorrectionID int, ContractID int, ContractCode varchar(250), Qty int, AdditionQty int, CanceledQty int, NetQty int, StartDate date, EndDate date, ActualStartDate datetime, BOQProductID int, BOQProductTemplateID int, AmountPerUnit decimal(18,6), TotalAmount decimal(18,6)
Links: ContractID -> SubscriptionContracts.ID; CorrectionID -> SubscriptionDataCorrection.ID

## SubscriptionDataCorrectionDeletion  (rows in demo: 0)
Screens: SubscriptionDataCorrectionDeletion / 
Columns: ID int NOT NULL, CompanyID int, CorrectionID int, DeleteSubscriptionID int, DeleteContractID int, DeleteDeviceID int, WithContractChild bit, WithSubscriptionChild bit, WithDeviceChild bit

## SubscriptionDataCorrectionTrans  (rows in demo: 0)
Screens: SubscriptionDataCorrectionTrans / 
Columns: ID int NOT NULL, CompanyID int, CorrectionID int, OldContractID int, NewContractID int, OldContractCode varchar(250), NewContractCode varchar(250), OldSubscriptionID int, NewSubscriptionID int, OldPlateNumber varchar(250), NewPlateNumber varchar(250), OldMachineID int, NewMachineID int, OldCustID int, NewCustID int, OldCustCode varchar(250), NewCustCode varchar(250), OldCustName varchar(250), NewCustName varchar(250), OldProductSN varchar(250), NewProductSN varchar(250), OldProductSerialID int, NewProductSerialID int, OldSIMNumber varchar(250), NewSIMNumber varchar(250), OldSimID int, NewSimID int, ValidateCheck bit, ValidateNote nvarchar(-1), OldSubDeviceID int, NewSubDeviceID int, OldDeviceStatusID varchar(250), NewDeviceStatusID varchar(250), OldSubscriptionStatusID varchar(250), NewSubscriptionStatusID varchar(250), OldSubscriptionInstallationStatusID varchar(250), NewSubscriptionInstallationStatusID varchar(250)

## SubscriptionDeviceAdditions  (rows in demo: 0)
Screens: Subscription Device Additions / 
Columns: ID int NOT NULL, CompanyID int, ContractID int, SubscriptionID int, DeviceID int, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StatusID varchar(50), Qty decimal(18,6), Amount decimal(18,6), MachineNumber int, ChassisNumber int, AdditionID int, AdditionSubscriptionID int, AdditionDeviceAdditionID int, DevSubscriptionID int, DevDeviceID int
Links: ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; AdditionID -> SubscriptionAdditions.ID; AdditionDeviceAdditionID -> SubscriptionAdditionSubscriptionDeviceAddition.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; ContractID -> SubscriptionContracts.ID; DeviceID -> SubscriptionDevices.ID; ChassisNumber -> SubscriptionMachines.ID; MachineNumber -> SubscriptionMachines.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionDeviceDetails  (rows in demo: 0)
Screens: Subscription Device Details / 
Columns: ID int NOT NULL, CompanyID int, ContractCode varchar(50), ContractID int, SubscriptionID int, DeviceID int, ProductTemplateID int, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, StatusID varchar(50), PackageTypeID varchar(50), PeriodTypeID varchar(50), Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), StartDate datetime, EndDate datetime, WarrantyMonthPeriod int, WarrantyEndDate datetime, AuthorizationNumber nvarchar(510), AdditionID int, AdditionSubscriptionID int, AdditionAccessoriesID int, DevSubscriptionID int, DevDeviceID int, DevDeviceDetailsID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: PeriodTypeID -> GenPeriodTypes.ID; ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionAccessoriesID -> SubscriptionAdditionSubscriptionDeviceAccessories.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; ContractID -> SubscriptionContracts.ID; DeviceID -> SubscriptionDevices.ID; ChassisNumber -> SubscriptionMachines.ID; MachineNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionDeviceDetailsAddition  (rows in demo: 0)
Screens: Subscription Device Details Additions / 
Columns: ID int NOT NULL, CompanyID int, ContractID int, SubscriptionID int, SubscriptionDetailsID int, DeviceID int, SelectFlag bit, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StatusID varchar(50), Qty int, Amount decimal(18,6), MachineNumber int, ChassisNumber int, AdditionID int, AdditionSubscriptionID int, AdditionAccessoriesAdditionID int, DevSubscriptionID int, DevDeviceID int, DevDeviceDetailsID int
Links: ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; AdditionID -> SubscriptionAdditions.ID; AdditionAccessoriesAdditionID -> SubscriptionAdditionSubscriptionDeviceAccessoriesAddition.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; ContractID -> SubscriptionContracts.ID; SubscriptionDetailsID -> SubscriptionDeviceDetails.ID; DeviceID -> SubscriptionDevices.ID; ChassisNumber -> SubscriptionMachines.ID; MachineNumber -> SubscriptionMachines.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionDeviceFirmwearsType  (rows in demo: 3, SetupTableFlag)
Screens: Device Firmwares  Type / انواع البرنامج الثابت
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Products nvarchar(500)

## SubscriptionDevices  (rows in demo: 0)
Screens: Subscription Devices / 
Columns: ID int NOT NULL, CompanyID int, ContractCode varchar(50), ContractID int, SubscriptionID int, ProductTemplateID int, ProductID int, ProductSN int, SimOwnerID varchar(50), SimProviderID varchar(50), SimNumber int, MachineNumber int, ChassisNumber int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StatusID varchar(50), PackageTypeID varchar(50), PeriodTypeID varchar(50), Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), StartDate datetime, EndDate datetime, WarrantyMonthPeriod int, WarrantyEndDate datetime, InstallPlace int, AuthorizationNumber nvarchar(510), AdditionID int, AdditionSubscriptionID int, AdditionDeviceID int, DevSubscriptionID int, DevDeviceID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: PeriodTypeID -> GenPeriodTypes.ID; ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionDeviceID -> SubscriptionAdditionSubscriptionDevices.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; ContractID -> SubscriptionContracts.ID; ChassisNumber -> SubscriptionMachines.ID; MachineNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; SimNumber -> SubscriptionSimCard.ID; SimOwnerID -> SubscriptionSimCardOwner.ID; SimProviderID -> SubscriptionSimProvider.ID

## SubscriptionDiscountType  (rows in demo: 1, SetupTableFlag)
Screens: Discount Type / انواع الخصم
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), DiscountPercentage decimal(18,6), DicountLeadgerAccountID int, CreatedUser int, CreatedDate datetime

## SubscriptionFirstRecallPrerequisite  (rows in demo: 0)
Screens: Subscription First Recall Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), CustID varchar(255), CustCode varchar(50), SubscriptionID int, PeriodValue int, CustomersDescriptionEn varchar(255), CustomersDescriptionAr varchar(255)

## SubscriptionFirstRecallTemp  (rows in demo: 0)
Screens: Subscription First Recall / 
Columns: ID int NOT NULL, CompanyID int, RptID int, DescriptionEn varchar(255), CustID varchar(255), CustCode varchar(50), CreatedDate datetime, TransDate datetime, SubscriptionID int, Difference int, SubscriptionStatusID varchar(255), CustomersDescriptionEn varchar(255), CustomersDescriptionAr varchar(255)

## SubscriptionInitialExaminationType  (rows in demo: 15, SetupTableFlag)
Screens: Initial Examination Type / انواع الفحص المبدئي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionInstallationStatus  (rows in demo: 8, SetupTableFlag)
Screens: Subscription Instullaltion Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionInvoiceProposalContractSubscriptionDetails  (rows in demo: 0)
Screens: Invoice proposal Trans Details / تفاصيل حركات مقترح الفواتير
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, InvoiceContractID int, InvoiceSubscriptionID int, SubscripitonDeviceID int, SubscripitonServiceID int, SubscripitonDeviceDetailsID int, CustID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PackageTypeID varchar(50), PeriodTypeID varchar(50), Amount decimal(18,6), UOMID int, Qty decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(1000)
Links: InvoiceContractID -> SubscriptionInvoiceProposalContracts.ID; InvoiceSubscriptionID -> SubscriptionInvoiceProposalContractSubscriptions.ID; InvoiceID -> SubscriptionInvoiceProposals.ID

## SubscriptionInvoiceProposalContractSubscriptionSlices  (rows in demo: 0)
Screens: Invoice Proposal Trans Slices / تفاصيل حركات مقترح الفواتير
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, InvoiceContractID int, InvoiceSubscriptionID int, CustID int, ContractID int, SubscriptionID int, FromDate date, ToDate date, SubscriptionAmount decimal(18,6), ServiceAmount decimal(18,6), TotalAmount decimal(18,6), NumberOfDays int, AmountPerDay decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), MainCurrencyTotalAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6)
Links: InvoiceContractID -> SubscriptionInvoiceProposalContracts.ID; InvoiceSubscriptionID -> SubscriptionInvoiceProposalContractSubscriptions.ID; InvoiceID -> SubscriptionInvoiceProposals.ID

## SubscriptionInvoiceProposalContractSubscriptions  (rows in demo: 0)
Screens: Subscription Invoice Proposal Subscriptions / 
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, InvoiceContractID int, ContractID int, CustID int, TaxGroupID int, CustPostingProfileID int, SubscriptionID int, ProductTemplateID int, ProductID int, ProductGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, PackageTypeID varchar(50), PeriodTypeID varchar(50), SubscriptionStatusID varchar(50), SubscriptionInstallationStatusID varchar(50), SubscriptionAmount decimal(18,6), ServiceAmount decimal(18,6), TotalAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyTotalAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; ContractID -> SubscriptionContracts.ID; InvoiceContractID -> SubscriptionInvoiceProposalContracts.ID; InvoiceID -> SubscriptionInvoiceProposals.ID; SubscriptionID -> Subscriptions.ID

## SubscriptionInvoiceProposalContracts  (rows in demo: 0)
Screens: Invoice Proposal Contracts / عقود مقترح الفواتير
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, CustID int, TaxGroupID int, ContractID int, ContractCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), InvoiceStatusID varchar(50), CustPostingProfileID int, PeriodTypeID varchar(50), PackageTypeID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; ContractID -> SubscriptionContracts.ID; InvoiceID -> SubscriptionInvoiceProposals.ID

## SubscriptionInvoiceProposalStatus  (rows in demo: 8, SetupTableFlag)
Screens: Invoice proposal Status / حالة مقترح الفواتير
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionInvoiceProposals  (rows in demo: 0)
Screens: Invoice Proposal / مقترح الفواتير
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvoiceDate date, InvoiceStatusID varchar(50), TransactionDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, ContractID int, InvoiceCustID int, PackageTypeID varchar(500), IncludeISPContracts bit, FixedPeriodFlag bit, MainCurrencyNetTotal decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SubscriptionInvoiceTrans  (rows in demo: 0)
Screens: SubscriptionInvoicesTrans / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionInvoiceID int, SubscriptionContractID int, BOQID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PackageTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Qty decimal(18,6), UOMID int, Amount decimal(18,6), TotalAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; SubscriptionContractID -> SubscriptionContracts.ID; SubscriptionInvoiceID -> SubscriptionInvoices.ID

## SubscriptionInvoiceTypes  (rows in demo: 2, SetupTableFlag)
Screens: Subscription Invoice Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## SubscriptionInvoices  (rows in demo: 0, MasterTableFlag)
Screens: Subscription Invoices / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvoiceDate datetime, InvoiceStatusID varchar(50), CustID int, ContractID int, WorkOrderID int, WorkOrderTransID int, InvoiceTypeID varchar(50), InvoiceNo varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, PaymentTermID int, ProjectID int, TaxGroupID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; ContractID -> SubscriptionContracts.ID

## SubscriptionMachineImport  (rows in demo: 0)
Screens: Subscription Machine Import / استيراد مركبات الاشتراكات
Columns: ID int NOT NULL, CompanyID int, TransDate datetime, TransStatusID varchar(50), Brand int, Model int, BatteryType int, BatteryStatus int, FuelType int, CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## SubscriptionMachineImportTrans  (rows in demo: 0)
Screens: Subscription Machine Import Trans / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, PlateNumber varchar(100), ChassisNumber varchar(100), Brand int, Model int, BatteryType int, BatteryStatus int, FuelType int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: ImportID -> SubscriptionMachineImport.ID

## SubscriptionMachines  (rows in demo: 7)
Screens: Subscription Machines / مركبات الاشتراكات
Columns: ID int NOT NULL, CompanyID int, PlateNumber nvarchar(500), ChassisNumber varchar(250), Brand int, Model int, BatteryType int, BatteryStatus int, FuelType int, CreatedUser int, CreatedDate datetime, Year decimal(18,0)

## SubscriptionMachinesBrands  (rows in demo: 0, MasterTableFlag)
Screens: Machines Brands / العلامة التجارية للالة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## SubscriptionMachinesModel  (rows in demo: 0, MasterTableFlag)
Screens: Machines Model / نوع الالة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), BrandID int

## SubscriptionMachinesTransHistoryRpt  (rows in demo: 0)
Screens: Subscription Machines Trans History Prerequisites / 
Columns: ID int NOT NULL, CompanyID int, MachineNumber int, FromDate varchar(255), ToDate datetime, PeriodRangeID varchar(255), Companies varchar(255), CompaniesDescriptionEn varchar(255), CompaniesDescriptionAr varchar(255), CustID varchar(255), OrderTypeID varchar(255), CustomersDescriptionEn varchar(255), CustomersDescriptionAr varchar(255)

## SubscriptionMachinesTransHistoryTemp  (rows in demo: 0)
Screens: Subscription Machines Trans History / تاريخ حركات مركبات الاشتراكات
Columns: ID int NOT NULL, CompanyID int, RptID int, ContractID int, SubscriptionID int, WorkOrderID int, WorkOrderTransID int, OrderTypeID varchar(50), CustID int, CustCode varchar(50), CustNameEn nvarchar(500), CustNameAr nvarchar(500), LegalName nvarchar(500), TransStatusID varchar(50), TransDate datetime, ProductTemplateID int, ProductID int, MachineNumber int, ToMachineNumber int, ChassisNumber int, ToChassisNumber int, PlateNo nvarchar(200), ToPlateNo nvarchar(200), BatteryType int, BatteryStatus int, FuelType int, PackageTypeID varchar(50), SiteID int, StoreID int, EngineerID int, EngineerCompletedDate datetime, CompletedDate datetime, ServerName int, ResourceID int, ResourceName nvarchar(500), TechincalReportID int, CancelationID int, CancelationTransID int, AdditionID int, AdditionTransID int, Note nvarchar(1000)
Links: RptID -> SubscriptionMachinesTransHistoryRpt.ID

## SubscriptionMatching  (rows in demo: 0)
Screens: ISP Subscriptions Matching / مطابقة الاشتراكات مع مزود الخدمه
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), InvoiceDate datetime, InvoiceStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), SimProviderID varchar(50), TotalAmount decimal(18,0), TotalTax decimal(18,0), NetTotalAfterTax int, CurrencyID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes nvarchar(510), LedgerVoucherID int

## SubscriptionMatchingCompare  (rows in demo: 0)
Screens: Subscription Matching Compaire / 
Columns: ID int NOT NULL, CompanyID int, MatchingID int, MatchingTransID int, SubscriptionID int, DeviceID int, SimStatusID varchar(50), ISPDeviceStatusID varchar(50), SimProviderID varchar(50), SimID int, SimNumber varchar(50), TerminationDate datetime, ActiveOnSms bit

## SubscriptionMatchingStatus  (rows in demo: 7, SetupTableFlag)
Screens: SubscriptionMatchingStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionMatchingTrans  (rows in demo: 0)
Screens: Subscription Matching Trans / 
Columns: ID int NOT NULL, CompanyID int, MatchingID int, SimProviderID varchar(50), SimID int, SimNumber varchar(255), Availability varchar(50), ISPDeviceStatusID varchar(50), InvoiceDate datetime, InvoiceAmount decimal(18,3)

## SubscriptionModificationSubscriptions  (rows in demo: 0)
Screens: Subscription Modification Subscriptions / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, ModificationWorkOrderID int, SubscriptionID int, MachineNumber int, ChassisNumber int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransStatusID varchar(50), TransDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SubscriptionModificationUsers  (rows in demo: 0)
Screens: Subscription Modification Users / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, Block bit, Completed bit, ModificationWorkOrderID int, CustID int, ContractID int, SubscriptionID int, SubscripitonUserID int, UserName varchar(250), ToUserName varchar(250), UserAccess varchar(250), ToUserAccess varchar(250)

## SubscriptionModificationWorkOrderAuthorization  (rows in demo: 0)
Screens: Subscription Modification Work Order Authorization / 
Columns: ID int NOT NULL, CompanyID int, ModificationWorkOrderID int, ContractID int, SubscriptionID int, AuthorizedID int, SelectFlag bit, Completed bit, MachineNumber int, ChassisNumber int, ContactTypeID int, ToContactTypeID int, AuthorizedContacts varchar(250), ToAuthorizedContacts varchar(250), Note varchar(1000)
Links: ModificationWorkOrderID -> SubscriptionModificationWorkOrders.ID

## SubscriptionModificationWorkOrderDisconnects  (rows in demo: 0)
Screens: Subscription Modification Work Order Disconnects / 
Columns: ID int NOT NULL, CompanyID int, ModificationWorkOrderID int, Disconnect bit, SelectFlag bit, SubscriptionID int, MachineNumber int, ChassisNumber int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SimOwnerID varchar(50), SimProviderID varchar(50), SimNumber int

## SubscriptionModificationWorkOrderNotifications  (rows in demo: 0)
Screens: Subscription Modification Work Order Notifications / 
Columns: ID int NOT NULL, CompanyID int, ModificationWorkOrderID int, SelectFlag bit, Completed bit, SubscriptionID int, SubscriptionServicesID int, MachineNumber int, ChassisNumber int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ActiveOnNotification bit, ActiveOnSms bit, NewActiveOnNotification bit, NewActiveOnSms bit, Details varchar(255), NewDetails varchar(255), ProductTemplateID int, ServicesStatus varchar(50), NewServicesStatus varchar(50)

## SubscriptionModificationWorkOrderPlateNumbers  (rows in demo: 0)
Screens: Subscription Modification Work Order Change Plate Numbers / 
Columns: ID int NOT NULL, CompanyID int, ModificationWorkOrderID int, SelectFlag bit, Completed bit, CustID int, ContractID int, SubscriptionID int, MachineNumber int, ChassisNumber int, ToMachineNumber int, ToChassisNumber int

## SubscriptionModificationWorkOrderSimCards  (rows in demo: 0)
Screens: Subscription Modification Work Order Sim Cards / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, Completed bit, Terminate bit, Disconnect bit, ContractID int, ModificationWorkOrderID int, SubscriptionID int, SubscriptionDeviceID int, ProductTemplateID int, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SimOwnerID varchar(50), SimProviderID varchar(50), SimNumber int, ToSimNumber int, MachineNumber int, ChassisNumber int

## SubscriptionModificationWorkOrderStatus  (rows in demo: 8, SetupTableFlag)
Screens: Modification Work Order Status / حالة طلب العمل للتعديل
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## SubscriptionModificationWorkOrderTransStatus  (rows in demo: 7, SetupTableFlag)
Screens: Modification WorkOrder Trans Status / حالة حركات طلب العمل للتعديل
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## SubscriptionModificationWorkOrderTypeTasks  (rows in demo: 0, SetupTableFlag)
Screens: Modification Work Order Type Tasks / مهام نوع طلب العمل للتعديل
Columns: ID int NOT NULL, CompanyID int, ModificationWorkOrderTypeID int, ResourceTypeID varchar(50), ResourceID int, EstimatedTimeType varchar(50), EstimatedTime int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SubscriptionModificationWorkOrderTypes  (rows in demo: 6, SetupTableFlag)
Screens: Modification Work Order Types / انواع طلب عمل التعديل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SubscriptionModificationWorkOrders  (rows in demo: 0)
Screens: Modification Work Orders / طلب عمل للتعديل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationOrderDate datetime, ModificationOrderStatusID varchar(50), ModificationWorkOrderTypes varchar(250), CustID int, CustCode varchar(50), ContractID int, SubscriptionNameID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ToContractID int, ToSubscriptionNameID int, ToServerName int, SiteID int, StoreID int, OnSys bit, Finance bit, MachineNumber nvarchar(510), TicketID int, CancelationID varchar(255), TicketTransID int, SubscriptionSelectAll bit, SubscriptionUnSelectAll bit, PlateNumberSelectAll bit, PlateNumberUnSelectAll bit, PlateNumberCompleteAll bit, PlateNumberUnCompleteAll bit, AuthorizedSelectAll bit, AuthorizedUnSelectAll bit, AuthorizedCompleteAll bit, AuthorizedUnCompleteAll bit, NotificationSelectAll bit, NotificationUnSelectAll bit, NotificationCompleteAll bit, NotificationUnCompleteAll bit, SimCardSelectAll bit, SimCardUnSelectAll bit, SimCardCompleteAll bit, SimCardUnCompleteAll bit, UserSelectAll bit, UserUnSelectAll bit, UserCompleteAll bit, UserUnCompleteAll bit, MatchingID int, MatchingTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SubscriptionNonCompletedActionType  (rows in demo: 2, SetupTableFlag)
Screens: Non Completed Action Type / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionNonCompletedReasonType  (rows in demo: 2, SetupTableFlag)
Screens: NonCompleted Reason Types / انواع سبب عدم اكتمال
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NonCompleteActionID varchar(50), CreatedUser int, CreatedDate datetime

## SubscriptionPackageTypes  (rows in demo: 3, SetupTableFlag)
Screens: Package Types / انواع الحزم
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## SubscriptionParameters  (rows in demo: 1, SetupTableFlag)
Screens: Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, ContractSeqID int, ContractInvoiceTypeID varchar(50) NOT NULL, ContractWizardSeqID int, WorkOrderSeqID int, DirectWorkOrderSeqID int, InvoiceProposalSeqID int, InvoiceProposalJN int, InvoiceProposalContractSeqID int, AccrualTypeID int, SubscriptionAdditionSeqID int, SubscriptionCancelationSeqID int, ModificationWorkOrderSeqID int, SubscriptionMaterialJN int, SubscriptionProductClassificationID int, SubscriptionApplicationVisitGroupID int, SubscriptionApplicationNoVisitGroupID int, SubscriptionGenericVisitGroupID int, SubscriptionGenericNoVisitGroupID int, SubscriptionWithDevicesGroupID int, DeviceProductClassificationID int, SubscriptionServiceNoVisitGroupID int, SubscriptionServiceVisitGroupID int, SubscriptionServiceAlertVisitGroupID int, SubscriptionServiceAlertNoVisitGroupID int, WagesServiceProductGroupID int, SubscriptionConfigurationDevicesSeqID int, SubscriptionTechnicalReportSeqID int, TrainingSeqID int, SubscriptionMatchingSeqID int, SubscriptionActivationSeqID int, SubscriptionInvoiceSeqID int, RentUnderWarranty bit
Links: ContractInvoiceTypeID -> SubscriptionInvoiceTypes.ID

## SubscriptionPlanTypes  (rows in demo: 3, SetupTableFlag)
Screens: Plan Types / انواع الخطه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SubscriptionPostingProfile  (rows in demo: 2, SetupTableFlag)
Screens: Subscription Posting Profile / ملف ترحيل الاشتراكات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PackageTypeID varchar(50), PeriodTypeID varchar(50), SalesLedgerAccountID int, UnderDeliveryLedgerAccountID int, Note nvarchar(500)

## SubscriptionProblemsTypes  (rows in demo: 0, SetupTableFlag)
Screens: Problems Types / انواع المشاكل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SubscriptionProgressions  (rows in demo: 11, SetupTableFlag)
Screens: Subscription Progressions / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionSalesActionType  (rows in demo: 4, SetupTableFlag)
Screens: Sales Action Type / انواع الاجراء للمبيعات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionSalesQuotationGroup  (rows in demo: 7, SetupTableFlag)
Screens: Subscription Sales Quotation Group / مجموعة اشتراك عرض السعر
Columns: ID int NOT NULL, CompanyID int, SalesQuotationID int, StatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SubscriptionSalesQuotationGroupStatus  (rows in demo: 0)
Screens: SubscriptionSalesQuotationGroupStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100)

## SubscriptionSalesQuotationGroupTrans  (rows in demo: 0)
Screens: Subscription Sales Quotation Group Trans / مجموعة اشتراك عرض السعر
Columns: ID int NOT NULL, CompanyID int, RelatedSalesQuotationID int, SalesQuotationRelationID int, ValidateCheck bit, ValidateNote nvarchar(500)

## SubscriptionServerNames  (rows in demo: 2, SetupTableFlag)
Screens: Subscription Server Names / اسماء خوادم الاشتراكات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SubscriptionServices  (rows in demo: 0)
Screens: Subscription Services / 
Columns: ID int NOT NULL, CompanyID int, ContractID int, SubscriptionID int, ModificationWorkOrderID int, ModificationNotificationID int, VisitFlag bit, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, TransStatusID varchar(50), ActiveOnNotification bit, ActiveOnSms bit, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), Amount decimal(18,6), Details varchar(255), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, ContractCode varchar(50), CustID int, CustCode varchar(50), CustomerName nvarchar(510), CurrencyID varchar(4), AdditionID int, AdditionSubscriptionID int, AdditionServiceID int, DevSubscriptionID int, LastCalculationDate date, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SubscriptionSimCard  (rows in demo: 0, MasterTableFlag)
Screens: Sim Card / شريحة جوال
Columns: ID int NOT NULL, CompanyID int, OwnerCustID int, SimCardOwnerID varchar(50), SimProviderID varchar(50), SimNumber varchar(100), SimSN varchar(50), SimStatusID varchar(50), SimInstallStatusID varchar(50), ActivationDate datetime, TerminationDate datetime, CustodyByEmpID int, SimPrice decimal(18,6), SimPackageID varchar(50), SimPeriodTypeID varchar(50), ProductID int, ProductSN int, SubscriptionContractID int, CreatedUser int, CreatedDate datetime
Links: OwnerCustID -> CustTable.ID; CustodyByEmpID -> HrEmpTable.ID; ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; SubscriptionContractID -> SubscriptionContracts.ID; SimCardOwnerID -> SubscriptionSimCardOwner.ID; SimPackageID -> SubscriptionSimCardPackages.ID; SimInstallStatusID -> SubscriptionSimInstallStatus.ID; SimProviderID -> SubscriptionSimProvider.ID; SimStatusID -> SubscriptionSimStatus.ID

## SubscriptionSimCardBulkTermination  (rows in demo: 0, MasterTableFlag)
Screens: Sim Card Bulk Termination / 
Columns: ID int NOT NULL, CompanyID int, TransDate datetime, TerminationDate datetime, TransStatusID varchar(50), SimProviderID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(510), Note varchar(255), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## SubscriptionSimCardBulkTerminationExcel  (rows in demo: 0)
Screens: SubscriptionSimCardBulkTerminationExcel / 
Columns: ImportID int, SimNumber varchar(255), SimSN varchar(255)

## SubscriptionSimCardBulkTerminationStatus  (rows in demo: 4, SetupTableFlag)
Screens: SubscriptionSimCardBulkTerminationStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionSimCardBulkTerminationTrans  (rows in demo: 0)
Screens: SubscriptionSimCardBulkTerminationTrans / 
Columns: ID int NOT NULL, CompanyID int, TerminationID int, SimCardID int, OwnerCustID int, SimCardOwnerID varchar(50), SimProviderID varchar(50), SimNumber varchar(255), SimSN varchar(255), SimStatusID varchar(50), SimInstallStatusID varchar(50), TerminationDate datetime

## SubscriptionSimCardCustodyTransactions  (rows in demo: 0, MasterTableFlag)
Screens: Sim Card Custody Transactions / حركات عهدة الخطوط
Columns: ID int NOT NULL, CompanyID int, TransactionDate datetime, TransactionStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), ReceivedFromEmpID int, DeliveredToEmpID int, SimProviderID varchar(50), SimCardOwnerID varchar(50), SimSN varchar(255), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## SubscriptionSimCardCustodyTransactionsStatus  (rows in demo: 3, SetupTableFlag)
Screens: Sim Card Custody Transactions Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionSimCardCustodyTransactionsTrans  (rows in demo: 0)
Screens: Subscription Sim Card Custody Transactions Trans / 
Columns: ID int NOT NULL, CompanyID int, CustodyTransID int, SelectFlag bit, ReceivedFromEmpID int, DeliveredToEmpID int, SimProviderID varchar(50), SimCardOwnerID varchar(50), OwnerCustID int, SimCardID int, SimNumber varchar(50), SimSN varchar(50), SimStatusID varchar(50), SimInstallStatusID varchar(50)

## SubscriptionSimCardExcel  (rows in demo: 0)
Screens: Sim Card Excel / 
Columns: ImportID int, SimNumber varchar(255), SimSN varchar(255)

## SubscriptionSimCardImport  (rows in demo: 0)
Screens: Sim Card Import / استيراد شرائح
Columns: ID int NOT NULL, CompanyID int, OwnerCustID int, SimCardOwnerID varchar(50), SimInstallStatusID varchar(50), TransStatusID varchar(50), TransDate datetime, SimProviderID varchar(50), SimStatusID varchar(50), ActivationDate datetime, SimPackageID varchar(50), SimPeriodTypeID varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## SubscriptionSimCardLogs  (rows in demo: 0)
Screens: Subscription Sim Card Logs / 
Columns: ID int NOT NULL, CompanyID int, SystemLog bit, SimCardID int, SimStatusID varchar(250), SimInstallStatusID varchar(50), ActivityDate datetime, CustodyByEmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: SimCardID -> SubscriptionSimCard.ID

## SubscriptionSimCardOwner  (rows in demo: 2, SetupTableFlag)
Screens: Subscription Sim Card Owner / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SubscriptionSimCardPackages  (rows in demo: 3, SetupTableFlag)
Screens: Sim Packages / مجموعات الخطوط
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## SubscriptionSimCardTerminated  (rows in demo: 0)
Screens: Sim Card Termination / انهاء بطاقات الشرائح
Columns: ID int NOT NULL, CompanyID int, TransDate datetime, TransStatusID varchar(50), SimProvider varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(510), Note varchar(255), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## SubscriptionSimCardTerminatedStatus  (rows in demo: 6, SetupTableFlag)
Screens: SubscriptionSimCardTerminatedStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionSimCardTerminatedTrans  (rows in demo: 0)
Screens: Subscription Sim Card Terminated Trans / 
Columns: ID int NOT NULL, CompanyID int, TerminatedID int, SimCardID int, OwnerCustID int, SimCardOwnerID varchar(50), SimProviderID varchar(50), SimNumber varchar(255), SimSN varchar(255), SimStatusID varchar(50), SimInstallStatusID varchar(50), ActivationDate datetime, TerminationDate datetime, SimPrice decimal(18,6), SimPackageID varchar(50), SimPeriodTypeID varchar(50), ProductSN int

## SubscriptionSimInstallStatus  (rows in demo: 4, SetupTableFlag)
Screens: SubscriptionSimInstallStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionSimProvider  (rows in demo: 3, SetupTableFlag)
Screens: Subscription Sim Provider / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Prefix varchar(50)

## SubscriptionSimStatus  (rows in demo: 4, SetupTableFlag)
Screens: Sim Status / حالة الشريحة
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionSimcardImportTrans  (rows in demo: 0)
Screens: Sim card Import Trans / حركات استيراد شرائح
Columns: ID int NOT NULL, CompanyID int, ImportID int, OwnerCustID int, SimCardOwnerID varchar(50), SimProviderID varchar(50), SimNumber varchar(255), SimSN varchar(255), SimStatusID varchar(50), SimInstallStatusID varchar(50), ActivationDate datetime, TerminationDate datetime, SimPrice decimal(18,6), SimPackageID varchar(50), SimPeriodTypeID varchar(50), ProductID int, ProductSN varchar(255)

## SubscriptionStatus  (rows in demo: 5, SetupTableFlag)
Screens: Subscriptions Status / حالة الاشتراكات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionStatusDetailsRpt  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, Companies varchar(50), CompaniesDescriptionEn nvarchar(450), CompaniesDescriptionAr nvarchar(450), PeriodRangeID varchar(50), ToDate datetime, FromDate datetime, CustID int, ContractID int, CustomersDescriptionEn varchar(255), CustomersDescriptionAr varchar(255), CustCode varchar(50)

## SubscriptionStatusDetailsTemp  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, RptID int, ContractID int, ContractCode varchar(50), SubscriptionID nchar(20), CustID int, CustCode varchar(50), CustomerName nvarchar(510), ProductTemplateID int, ProductID int, DescriptionEn varchar(255), DescriptionAr varchar(255), MachineNumber int, ChassisNumber int, SubscriptionStatusID varchar(50), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), SimNumber int, SimSN varchar(50), InstalledDate datetime, ParentID int, CustomersDescriptionEn varchar(255), CustomersDescriptionAr varchar(255)

## SubscriptionTakenActionTypes  (rows in demo: 0, SetupTableFlag)
Screens: Maintenance Taken Action Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionTechnicalReport  (rows in demo: 0)
Screens: Technical Report / تقرير الفني
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderTransID int, WorkOrderCode varchar(50), CustID int, CustName nvarchar(500), Code varchar(50), ReportDate datetime, ReportStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, TechnicianID int, WarrantyMonthPeriod int, WarrantyEndDate datetime, Address nvarchar(500), CurrencyID varchar(4), TotalAmount decimal(18,6), TechnicianNote nvarchar(1000), ClientNote nvarchar(1000), SignName nvarchar(510), ClientSignature varchar(500), Email varchar(500), CSDate datetime, CSNote nvarchar(1000), CSDetails nvarchar(1000), SalesActionTypeID varchar(255), DiscountPercentage decimal(18,3), SalesDate datetime, SalesNote nvarchar(1000), TechnicianDepartmentDate datetime, TechnicianDepartmentNote nvarchar(1000), InvoiceID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## SubscriptionTechnicalReportStatus  (rows in demo: 9, SetupTableFlag)
Screens: SubscriptionTechnicalReportStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionTechnicalReportTrans  (rows in demo: 0)
Screens: Technical Report Trans / حركات تقرير الفني
Columns: ID int NOT NULL, CompanyID int, TechnicianReportID int, WorkOrderID int, WorkOrderTransID int, WorkOrderTransDeviceID int, WorkOrderTransDeviceDetailsID int, SubscriptionID int, DetailsType varchar(50), SelectFlag bit, ProductTemplateID int, ProductID int, ProductSN int, ReplaceToProductID int, ReplaceToProductSN int, WarrantyMonthPeriod int, WarrantyEndDate datetime, UnderWarranty bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), OriginalAmount decimal(18,6), SalesPrice decimal(18,6), SalesDiscountPercentage decimal(18,6), SalesAfterDiscount decimal(18,6)

## SubscriptionTechnicalReportTransExaminations  (rows in demo: 0)
Screens: Subscription Technical Report Trans Examinations / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(250), InitialExaminationTypeID int, SubscriptionActionTypeID varchar(250), DisconnectedByClient bit, TransID int, Note nvarchar(500)

## SubscriptionTechnicalReportWages  (rows in demo: 0)
Screens: Subscription Technical Report Wages / 
Columns: ID int NOT NULL, CompanyID int, TechnicianReportID int, WorkOrderID int, WorkOrderTransID int, WorkOrderTransWagesID int, SelectFlag bit, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), SalesDiscountPercentage decimal(18,6), SalesAfterDiscount decimal(18,6)

## SubscriptionTechniciansTransactionsRpt  (rows in demo: 0)
Screens: Subscription Technicians Transactions Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Resources varchar(250), ResourcesDescriptionEn nvarchar(-1), ResourcesDescriptionAr nvarchar(-1), WorkOrderTypeID varchar(50)

## SubscriptionTechniciansTransactionsTemp  (rows in demo: 0)
Screens: Subscription Technicians Transactions / 
Columns: ID int NOT NULL, CompanyID int, RptID int, ResourceID int, ResourceNameEn varchar(255), ResourceNameAr nvarchar(510), InCompany bit, NewInQty int, NewOutQty int, TempInstallInQty int, TempInstallOutQty int, ReInstallInQty int, ReInstallOutQty int, MaintenanceInQty int, MaintenanceOutQty int, DeInstallInQty int, DeInstallOutQty int, TotalQty int

## SubscriptionTestDeviceSerialActionStatus  (rows in demo: 2, SetupTableFlag)
Screens: SubscriptionTestDeviceSerialActionStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionTestDeviceStatus  (rows in demo: 7, SetupTableFlag)
Screens: Test Device Status / حالة فحص الجهاز
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionTestDevices  (rows in demo: 0)
Screens: Test Device / فحص الجهاز
Columns: ID int NOT NULL, CompanyID int, ConfigurationID int, ConfigurationTransID int, TestDate datetime, TestStatusID varchar(50), LastTransactionDate datetime, ProductID int, ProductSN int, FirmwareBeforeID int, FirmwareAfterID int, ProductName nvarchar(510), BackUpBatteryStatus int, BackUpBatteryStatusAfter int, Problems nvarchar(-1), Solutions nvarchar(-1), SerialActionStatus varchar(50), NoteAfterTest varchar(500), TechnicianID int, LastOrderTypeID varchar(50), EngineerID int, ConfigurationTypeID int, ConfigurationTypeAfter int, CauseOfReplacementID int, SimProviderID varchar(50), SimNumber int, SimOwnerID varchar(50), SerialID int, MacAddress varchar(250), PreviousSimProviderID varchar(50), PreviousSimNumber int, PreviousSimOwnerID varchar(50), SiteID int, StoreID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## SubscriptionTestDevicesProblems  (rows in demo: 0, SetupTableFlag)
Screens: Subscription Test Devices Problems / مشاكل أجهزة اختبار الاشتراك
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510)

## SubscriptionTestDevicesSolutions  (rows in demo: 0, SetupTableFlag)
Screens: Subscription Test Devices Solutions / حلول أجهزة اختبار الاشتراك
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510)

## SubscriptionTestDevicesTrans  (rows in demo: 0)
Screens: Subscription Test Devices Trans / 
Columns: ID int NOT NULL, CompanyID int, TestDeviceID int, RecallDate datetime, LastOrderTypeID varchar(50), CauseOfVisit int, TechnicianID int, EngineerID int, FirmwareBefore int, FirmwareAfter int, BackUpBatteryStatus int, Problems int, Solution varchar(255), SerialActionStatus varchar(50), NoteAfterTest varchar(500), ConfigurationTypeID int, CauseofReplace varchar(255), Warranty varchar(255), WarrantyStartDate datetime, WarrantyEndDate datetime

## SubscriptionTicketActionType  (rows in demo: 4, SetupTableFlag)
Screens: Ticket Action Type / انواع القرارت لبطاقة المشكله
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionTicketBulk  (rows in demo: 0)
Screens: Bulk Tickets / حزمة بطاقات مشاكل
Columns: ID int NOT NULL, CompanyID int, CustomerTicketID int, CustID int, CustomerName nvarchar(510), AccountManagerID int, SubscriptionID int, MachineNumber nvarchar(510), TicketTypeID int, TicketTypeTransID int, TicketSourceID varchar(50), TicketStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TicketNote varchar(-1), TicketPriorityID varchar(50), TicketBulkDate datetime, ActionTypeID varchar(50), AssignedToOrgID int, AssignedToEmpID int, CCOrganizaions nvarchar(500), CCEmployees nvarchar(500), CustomerFeedback varchar(255), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, CustTicketFeedback varchar(255)

## SubscriptionTicketStatus  (rows in demo: 11, SetupTableFlag)
Screens: Ticket Status / حالة بطاقة المشكله
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionTicketTypeTrans  (rows in demo: 31, SetupTableFlag)
Screens: Ticket Action Type Trans / حركات  انواع القرارت لبطاقة المشكله
Columns: ID int NOT NULL, CompanyID int, TicketTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500), ActiveFlag bit

## SubscriptionTicketTypes  (rows in demo: 3, SetupTableFlag)
Screens: Ticket Types / انواع التذاكر
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AssignedToOrgID int, AssignedToUserID int, CreatedUser int, CreatedDate datetime, TemplateNote varchar(-1), Note nvarchar(500)

## SubscriptionTickets  (rows in demo: 0)
Screens: Ticket / بطاقة المشكله
Columns: ID int NOT NULL, CompanyID int, BulkTicketTransID int, BulkTicketID int, CustomerTicketID int, CustID int, CustomerName nvarchar(510), AccountManagerID int, ReferenceTicketID int, SubscriptionID int, MachineNumber nvarchar(510), ChassisNumber nvarchar(510), ProductID int, TicketTypeID int, TicketTypeTransID int, TicketSourceID varchar(50), ActionTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TicketStatusID varchar(50), TicketDate datetime, TicketNote nvarchar(3000), ActionStatusID varchar(50), AssignedToOrgID int, AssignedToEmpID int, CCOrganizaions nvarchar(500), CCEmployees nvarchar(500), CurrentEmployee nvarchar(510), WorkOrderID int, ModificationWorkOrderID int, ContractID int, CustomerFeedback varchar(255), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, EditDate datetime, CustTicketFeedback varchar(255)

## SubscriptionTraining  (rows in demo: 0)
Screens: Training Form / نموذج التدريب
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), CustID int, ContractID int, TrainingDate datetime, TrainingStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr varchar(250), Qty int, ContractDate datetime, ContractTypeID varchar(255), PackageTypeID varchar(50), AssignedTo int, SalesManID int, Address varchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(255), AppointmentTime datetime, MapUrl varchar(255)

## SubscriptionTrainingSites  (rows in demo: 3, SetupTableFlag)
Screens: Subscription Training  Sites / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510)

## SubscriptionTrainingStatus  (rows in demo: 7, SetupTableFlag)
Screens: Training Status / حالة التدريب
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## SubscriptionTransactionTypes  (rows in demo: 4, SetupTableFlag)
Screens: Transaction Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510)

## SubscriptionUserAccess  (rows in demo: 3, SetupTableFlag)
Screens: Subscription User Access / انواع وصول مستخدم الاشتراك
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SubscriptionUsers  (rows in demo: 0)
Screens: Subscription Users / 
Columns: ID int NOT NULL, CompanyID int, ContractID int, SubscriptionID int, WorkOrderID int, WorkOrderTransID int, WorkOrderTransUserID int, WorkOrderDirectTransID int, WorkOrderDirectTransUserID int, ModificationUserID int, ModificationWorkOrderID int, CustID int, UserName varchar(50), UserAccess varchar(250), Blocked bit

## SubscriptionWizardSalesQuotationBOQ  (rows in demo: 0)
Screens: Subscriptiont Wizard Sales Quotation BOQ / 
Columns: ID int NOT NULL, CompanyID int, WizardSalesQuotationID int, SalesQuotationID int, SalesQuotationTransID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, QoutationQty decimal(18,6), QoutationAllocatedQty decimal(18,6), QoutationRemainingQty decimal(18,6), UOMID int, AmountPerUnit decimal(18,6), TotalAmount decimal(18,6), WarrantyMonthPeriod int, CurrencyID varchar(4), Note nvarchar(1000)
Links: WizardSalesQuotationID -> SubscriptionWizardSalesQuotations.ID

## SubscriptionWizardSalesQuotations  (rows in demo: 0)
Screens: Wizard Sales Quotations / عروض أسعار المبيعات
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), SalesQuotationID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## SubscriptionWorkOrderAccessories  (rows in demo: 0)
Screens: Subscription New Work Order Accessories / ; Subscription Work Order Accessories / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, SelectFlag bit, ProductTemplateID int, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PackageTypeID varchar(50), PeriodTypeID varchar(50), AgreedQty decimal(18,6), AllocatedQty decimal(18,6), RemainingQty decimal(18,6), QtyPerDevice decimal(18,6), SubscriptionID int, SubscriptionDeviceID int, SubscriptionDetailsID int, AccessoriesStatusID varchar(50), ChassisNumber int, MachineNumber int, ParentID int, AdditionID int, AdditionSubscriptionID int, WarrantyEndDate datetime, WarrantyMonthPeriod int, AuthorizationNumber nvarchar(510), Note nvarchar(1000)
Links: ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; SubscriptionDetailsID -> SubscriptionDeviceDetails.ID; SubscriptionDeviceID -> SubscriptionDevices.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; WorkOrderID -> SubscriptionWorkOrders.ID

## SubscriptionWorkOrderActionType  (rows in demo: 7, SetupTableFlag)
Screens: Work Order Action Type / انواع الاوامر في طلب العمل
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrderTypeID varchar(50), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## SubscriptionWorkOrderAuthorizedContacts  (rows in demo: 0, MasterTableFlag)
Screens: Subscription Work Order Authorized Contacts / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, CustID int, ContractID int, SubscriptionID int, ContactTypeID int, AuthorizedContacts varchar(-1), SelectFlag bit, CreatedUser int, CreatedDate datetime

## SubscriptionWorkOrderBatteryStatus  (rows in demo: 4, SetupTableFlag)
Screens: Work Order Battery Status / حالة البطاريه طلب العمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## SubscriptionWorkOrderBatteryType  (rows in demo: 3, SetupTableFlag)
Screens: Work Order Battery Type / انواع البطاريه طلب العمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionWorkOrderCauseOfReplacements  (rows in demo: 3, SetupTableFlag)
Screens: Causes Of Replacements / اسباب الاستبدال
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SubscriptionWorkOrderDeinstallReinstallMachines  (rows in demo: 0)
Screens: SubscriptionWorkOrderDeinstallReinstallMachines / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, SubscriptionTypeID int, Brand int, Model int, PlateNumber varchar(250), ChassisNumber varchar(250), BatteryType int, BatteryStatus int, FuelType int, SelectFlag bit, SubscriptionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrderTypeID varchar(50), ProductID int, ProductTemplateID int, MachineNumber varchar(50), PackageTypeID varchar(50), PeriodTypeID varchar(50), Indicator varbinary, ValidationIndicator varbinary, ValidationNote nvarchar(1000), CreatedUser int, CreatedDate datetime
Links: ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; WorkOrderID -> SubscriptionWorkOrders.ID; OrderTypeID -> SubscriptionWorkOrderTypes.ID

## SubscriptionWorkOrderDeviceRpt  (rows in demo: 0)
Screens: Subscription WorkOrder Device Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Products varchar(250), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), WorkOrderTypeID varchar(250)

## SubscriptionWorkOrderDeviceTemp  (rows in demo: 0)
Screens: Subscription WorkOrder Device / طلبات اوامر اجهزة الاشتراكات
Columns: ID int NOT NULL, CompanyID int, RptID int, ProductID int, ProductNameEn varchar(255), ProductNameAr nvarchar(510), InCompany bit, NewInQty int, NewOutQty int, TempInstallInQty int, TempInstallOutQty int, ReInstallInQty int, ReInstallOutQty int, MaintenanceInQty int, MaintenanceOutQty int, DeInstallInQty int, DeInstallOutQty int, TotalQty int

## SubscriptionWorkOrderDevices  (rows in demo: 0)
Screens: Subscription New Work Order Devices / ; Subscription Work Order Devices / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, SelectFlag bit, ProductTemplateID int, ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DeviceStatusID varchar(50), PackageTypeID varchar(50), PeriodTypeID varchar(50), MachineNumber int, ChassisNumber int, QtyPerMachine decimal(18,6), AgreedQty decimal(18,6), AllocatedQty decimal(18,6), RemainingQty decimal(18,6), AuthorizationNumber nvarchar(510), SimOwnerID varchar(50), SimProviderID varchar(50), SimNumber int, SubscriptionID int, SubscriptionDeviceID int, AdditionID int, AdditionSubscriptionID int, WarrantyEndDate datetime, WarrantyMonthPeriod int, Note nvarchar(1000)
Links: ProductID -> InvProducts.ID; ProductSN -> InvProductSerials.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; SubscriptionDeviceID -> SubscriptionDevices.ID; MachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; SimNumber -> SubscriptionSimCard.ID; SimOwnerID -> SubscriptionSimCardOwner.ID; SimProviderID -> SubscriptionSimProvider.ID; WorkOrderID -> SubscriptionWorkOrders.ID

## SubscriptionWorkOrderDirectSubscriptions  (rows in demo: 0)
Screens: Subscription Work Order Direct Subscriptions / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, CustID int, ContractID int, SubscriptionID int, SelectFlag bit, OrderTypeID varchar(50), ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SubscriptionStatusID varchar(50), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; ContractID -> SubscriptionContracts.ID; ContractTypeID -> SubscriptionContractTypes.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; WorkOrderID -> SubscriptionWorkOrders.ID

## SubscriptionWorkOrderDirectTrans  (rows in demo: 0)
Screens: Subscription Work Order Direct Trans / ; My Work Order Direct Trans / حركات طلب العمل المباشر الخاص بي
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, ContractID int, SubscriptionID int, CustID int, CustCode varchar(50), SelectFlag bit, Completed bit, OrderTypeID varchar(50), TransStatusID varchar(50), TransDate datetime, ProductID int, ProductTemplateID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), EngineerID int, EngineerCompletedDate datetime, CompletedDate datetime, ServerName int, Amount decimal(18,6), CurrencyID varchar(4), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; EngineerID -> HrEmpTable.ID; ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; ContractID -> SubscriptionContracts.ID; ContractTypeID -> SubscriptionContractTypes.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; WorkOrderID -> SubscriptionWorkOrders.ID

## SubscriptionWorkOrderDirectTransServices  (rows in demo: 0, MasterTableFlag)
Screens: Subscription Work Order Direct Trans Services / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderDirectTransID int, ContractID int, CustID int, SubscriptionID int, SubscriptionServiceID int, SelectFlag bit, Completed bit, VisitFlag bit, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ActiveOnNotification bit, ActiveOnSms bit, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Amount decimal(18,6), CurrencyID varchar(4), Details varchar(255), Note nvarchar(1000)
Links: CustID -> CustTable.ID; ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; ContractID -> SubscriptionContracts.ID; ContractTypeID -> SubscriptionContractTypes.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; SubscriptionServiceID -> SubscriptionServices.ID; WorkOrderDirectTransID -> SubscriptionWorkOrderDirectTrans.ID; WorkOrderID -> SubscriptionWorkOrders.ID

## SubscriptionWorkOrderDirectTransUsers  (rows in demo: 0, MasterTableFlag)
Screens: Subscription Work Order Direct Trans Users / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderDirectTransID int, WorkOrderUserID int, SubscriptionID int, CustID int, UserName varchar(50), UserAccess varchar(250)
Links: CustID -> CustTable.ID; SubscriptionID -> Subscriptions.ID; WorkOrderDirectTransID -> SubscriptionWorkOrderDirectTrans.ID; WorkOrderID -> SubscriptionWorkOrders.ID; WorkOrderUserID -> SubscriptionWorkOrderUsers.ID

## SubscriptionWorkOrderDirectTransWages  (rows in demo: 0)
Screens: Subscription Work Order Direct Trans Wages / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderDirectTransID int, SelectFlag bit, FixedFlag bit, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6)
Links: ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; WorkOrderDirectTransID -> SubscriptionWorkOrderDirectTrans.ID; WorkOrderID -> SubscriptionWorkOrders.ID

## SubscriptionWorkOrderFuelType  (rows in demo: 4, SetupTableFlag)
Screens: Work Order Fuel Type / انواع الوقود طلب العمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## SubscriptionWorkOrderInstallPlace  (rows in demo: 0)
Screens: Work Order Install Place / مكان التركيب طلب العمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## SubscriptionWorkOrderMachines  (rows in demo: 0)
Screens: Subscription De-Reinstall Work Order Machines / ; Subscription Work Order Machines / ; Subscription New Work Order Machines / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderDeinstallReinstallID int, SubscriptionID int, ActualSubscriptionID int, ContractID int, SelectFlag bit, OrderTypeID varchar(50), ProductID int, ProductTemplateID int, PlateNumber varchar(250), MachineNumber int, ChassisNumber int, MachineID int, Brand int, Model int, BatteryType int, BatteryStatus int, FuelType int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PackageTypeID varchar(50), PeriodTypeID varchar(50), ValidationIndicator varbinary, ValidationNote nvarchar(1000), WarrantyEndDate datetime, WarrantyMonthPeriod int, AllowDuplicate bit, CreatedUser int, CreatedDate datetime
Links: ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; ContractID -> SubscriptionContracts.ID; MachineID -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; ActualSubscriptionID -> Subscriptions.ID; WorkOrderID -> SubscriptionWorkOrders.ID; WorkOrderDeinstallReinstallID -> SubscriptionWorkOrders.ID; OrderTypeID -> SubscriptionWorkOrderTypes.ID

## SubscriptionWorkOrderMachinesExcel  (rows in demo: 0)
Screens: Subscription Work Order Machines Excel / 
Columns: ID int, PlateNumber varchar(100), ChassisNumber varchar(100), Brand int, Model int, Note nvarchar(500)

## SubscriptionWorkOrderServices  (rows in demo: 0)
Screens: Subscription New Work Order Services / ; Subscription Work Order Services / ; Subscription Direct Work Order Services / ; Subscription Disconnect Direct Work Order Services / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, SelectFlag bit, VisitFlag bit, ServiceStatusID varchar(50), ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, ActiveOnNotification bit, ActiveOnSms bit, Details varchar(255), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), AgreedQty decimal(18,6), AllocatedQty decimal(18,6), RemainingQty decimal(18,6), QtyPerSubscription decimal(18,6), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, SubscriptionID int, SubscriptionServiceID int, AdditionID int, AdditionSubscriptionID int, CurrencyID varchar(4), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## SubscriptionWorkOrderSimCards  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, SubscriptionContractID int, OwnerCustID int, SimCardID int, SimCardOwnerID varchar(50), SimProviderID varchar(50), SimNumber varchar(50), SimSN varchar(255), SimStatusID varchar(50), SelectFlag bit

## SubscriptionWorkOrderStatus  (rows in demo: 14, SetupTableFlag)
Screens: Workorder Status / حالة طلب العمل
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionWorkOrderTrans  (rows in demo: 0)
Screens: My Work Order Trans / حركات طلب العمل الخاص بي; Work Order Transactions / حركات اوامر عمل
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, Completed bit, TransStatusID varchar(50), ServicesStatusID varchar(50), TransDate datetime, WorkOrderID int, SubscriptionID int, ContractID int, OrderTypeID varchar(50), CustID int, CustCode varchar(50), ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PackageTypeID varchar(50), PeriodTypeID varchar(50), ProgressionID varchar(50), MachineNumber int, ToMachineNumber int, ChassisNumber int, ToChassisNumber int, BatteryType int, BatteryStatus int, FuelType int, EngineerID int, AidedResources varchar(250), EngineerCompletedDate datetime, CompletedDate datetime, TechnicianStartTime datetime, EngineerStartTime datetime, EngineerEndTime datetime, ServerName int, CurrencyID varchar(4), TotalSalesAmount decimal(18,6), NetTotal decimal(18,6), SiteID int, StoreID int, CityID int, DistrictID int, InCompany bit, Round bit, NotCompletedTransaction int, NonCompletedReason int, NonCompleteActionID varchar(50), ReceivedCustProduct bit, AutomaticMaterialJournal bit, ValidationSimCardFlag bit, ResourceID int, DirectReceiveFromCustomer bit, DelieverToCustomer bit, ConfirmDirectReceiveFromCustomer bit, ConfirmDelieverToCustomer bit, ClientApproveReplacement bit, MatchingID int, WarrantyEndDate datetime, WarrantyMonthPeriod int, InvJournalID int, InvJournalTransID int, LedgerVoucherID varchar(50), CancelationID int, CancelationTransID int, AdditionID int, AdditionSubscriptionID int, TicketTransID int, TechincalReportID int, SubscriptionInvoiceID int, FADisposalSalesID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; FADisposalSalesID -> FADisposalsSales.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; StoreID -> InvStores.ID; AdditionID -> SubscriptionAdditions.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; CancelationID -> SubscriptionCancelations.ID; ContractID -> SubscriptionContracts.ID; SubscriptionInvoiceID -> SubscriptionInvoices.ID; MachineNumber -> SubscriptionMachines.ID; ToChassisNumber -> SubscriptionMachines.ID; ToMachineNumber -> SubscriptionMachines.ID; ChassisNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; WorkOrderID -> SubscriptionWorkOrders.ID; OrderTypeID -> SubscriptionWorkOrderTypes.ID

## SubscriptionWorkOrderTransAuthorizedContacts  (rows in demo: 0, MasterTableFlag)
Screens: Subscription Work Order Trans Authorized Contacts / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderTransID int, CustID int, ContractID int, SubscriptionID int, ContactTypeID int, AuthorizedContacts varchar(-1), CreatedUser int, CreatedDate datetime

## SubscriptionWorkOrderTransCheckList  (rows in demo: 0)
Screens: Work Order Trans CheckList / قائمة تحقق حركات طلب العمل
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EstimatedTimeType varchar(50), EstimatedTime int, Note nvarchar(1000)

## SubscriptionWorkOrderTransDetailsStatus  (rows in demo: 9, SetupTableFlag)
Screens: Work Order Trans Details Status / حالة تفاصيل حركات طلب العمل
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionWorkOrderTransDeviceDetails  (rows in demo: 0)
Screens: Subscription Work Order Trans Device Details / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionID int, SubscriptionDeviceID int, WorkOrderID int, WorkOrderTransID int, WorkOrderTransDeviceID int, OrderTypeID varchar(50), SelectFlag bit, Completed bit, NotFound bit, Type varchar(50), TransStatusID varchar(50), DetailsStatusID varchar(50), ProductTemplateID int, ProductID int, ProductSN int, ReplaceToProductID int, ReplaceToProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, ChassisNumber int, ToMachineNumber int, ToChassisNumber int, Qty int, SalesAmount decimal(18,6), PackageTypeID varchar(50), PeriodTypeID varchar(50), SerialLocationID varchar(50), SubscriptionActionTypeID varchar(50), CauseOfReplacementID int, AuthorizationNumber nvarchar(510), NotCompletedAccessoriesTransaction int, NotCompletedAccessoriesAdditionTransaction int, NotCompletedAdditionTransaction int, WorkOrderTransDeviceDetailsID int, SubscriptionDeviceAdditionID int, SubscriptionDeviceAccessoriesID int, SubscriptionDeviceAccessoriesAdditionID int, AdditionID int, AdditionSubscriptionID int, AdditionSubscriptionDeviceID int, AdditionSubscriptionDeviceDetailsID int, AdditionSubscriptionDeviceDetailsAdditionID int, AdditionSubscriptionDeviceAdditionID int, CancelationID int, CancelationTransID int, CancelationTransDeviceID int, CancelationTransDeviceAdditionID int, CancelationTransDeviceDetailsID int, CancelationTransDeviceDetailesAdditionID int, ParentID int, WarrantyEndDate datetime, WarrantyMonthPeriod int, TakenActionTypeID varchar(50), Note nvarchar(1000)
Links: PeriodTypeID -> GenPeriodTypes.ID; ProductID -> InvProducts.ID; ReplaceToProductID -> InvProducts.ID; SerialLocationID -> InvProductSerialLocations.ID; ProductSN -> InvProductSerials.ID; ReplaceToProductSN -> InvProductSerials.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionSubscriptionDeviceDetailsID -> SubscriptionAdditionSubscriptionDeviceAccessories.ID; AdditionSubscriptionDeviceDetailsAdditionID -> SubscriptionAdditionSubscriptionDeviceAccessoriesAddition.ID; AdditionSubscriptionDeviceAdditionID -> SubscriptionAdditionSubscriptionDeviceAddition.ID; AdditionSubscriptionDeviceID -> SubscriptionAdditionSubscriptionDevices.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; CancelationID -> SubscriptionCancelations.ID; SubscriptionDeviceAdditionID -> SubscriptionDeviceAdditions.ID; SubscriptionDeviceAccessoriesID -> SubscriptionDeviceDetails.ID; SubscriptionDeviceAccessoriesAdditionID -> SubscriptionDeviceDetailsAddition.ID; SubscriptionDeviceID -> SubscriptionDevices.ID; ChassisNumber -> SubscriptionMachines.ID; MachineNumber -> SubscriptionMachines.ID; ToChassisNumber -> SubscriptionMachines.ID; ToMachineNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; CauseOfReplacementID -> SubscriptionWorkOrderCauseOfReplacements.ID; WorkOrderID -> SubscriptionWorkOrders.ID; WorkOrderTransID -> SubscriptionWorkOrderTrans.ID; WorkOrderTransDeviceID -> SubscriptionWorkOrderTransDevices.ID; OrderTypeID -> SubscriptionWorkOrderTypes.ID

## SubscriptionWorkOrderTransDeviceDetailsTypes  (rows in demo: 3, SetupTableFlag)
Screens: Work Order Trans Device Details Types / انواع تفاصيل حركات الجهاز
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SubscriptionWorkOrderTransDevices  (rows in demo: 0)
Screens: Work Order Trans Devices / حركات اجهزة طلب العمل
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderTransID int, SubscriptionID int, SubscriptionDetailsID int, OrderTypeID varchar(50), TransStatusID varchar(50), SelectFlag bit, Completed bit, DeinstallSim bit, SimNotFound bit, ProductTemplateID int, ProductID int, ProductSN int, ConfigurationType varchar(250), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty int, SalesAmount decimal(18,6), MachineNumber int, ChassisNumber int, ToMachineNumber int, ToChassisNumber int, SimOwnerID varchar(50), SimProviderID varchar(50), SimNumber int, ReplaceToSimProviderID varchar(50), ReplaceToSimNumber int, ReplaceToProductID int, ReplaceToProductSN int, SerialLocationID varchar(50), CauseOfReplacementID int, InstallPlace int, AuthorizationNumber nvarchar(510), PackageTypeID varchar(50), PeriodTypeID varchar(50), SubscriptionActionTypeID varchar(250), NonCompleteDeviceID int, NotCompletedDevicesTransaction int, AdditionID int, AdditionSubscriptionID int, AdditionSubscriptionDeviceID int, CancelationID int, CancelationTransID int, CancelationTransDeviceID int, WarrantyEndDate datetime, WarrantyMonthPeriod int, TakenActionTypeID varchar(50), Note nvarchar(1000)
Links: PeriodTypeID -> GenPeriodTypes.ID; ProductID -> InvProducts.ID; ReplaceToProductID -> InvProducts.ID; SerialLocationID -> InvProductSerialLocations.ID; ProductSN -> InvProductSerials.ID; ReplaceToProductSN -> InvProductSerials.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionSubscriptionDeviceID -> SubscriptionAdditionSubscriptionDevices.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; CancelationID -> SubscriptionCancelations.ID; SubscriptionDetailsID -> SubscriptionDevices.ID; ChassisNumber -> SubscriptionMachines.ID; MachineNumber -> SubscriptionMachines.ID; ToChassisNumber -> SubscriptionMachines.ID; ToMachineNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; SimNumber -> SubscriptionSimCard.ID; ReplaceToSimNumber -> SubscriptionSimCard.ID; SimOwnerID -> SubscriptionSimCardOwner.ID; SimProviderID -> SubscriptionSimProvider.ID; ReplaceToSimProviderID -> SubscriptionSimProvider.ID; CauseOfReplacementID -> SubscriptionWorkOrderCauseOfReplacements.ID; WorkOrderID -> SubscriptionWorkOrders.ID; WorkOrderTransID -> SubscriptionWorkOrderTrans.ID; OrderTypeID -> SubscriptionWorkOrderTypes.ID

## SubscriptionWorkOrderTransServices  (rows in demo: 0)
Screens: Work Order Trans Services / خدمات حركات طلب العمل
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderTransID int, OrderTypeID varchar(50), SelectFlag bit, Completed bit, VisitFlag bit, MachineNumber int, ChassisNumber int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransStatusID varchar(50), SubscriptionID int, SubscriptionServiceID int, ActiveOnNotification bit, ActiveOnSms bit, Details varchar(255), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, NotCompletedServicesTransaction int, CancelationID int, CancelationTransID int, CancelationTransServiceID int, AdditionID int, AdditionSubscriptionID int, AdditionSubscriptionServiceID int, CurrencyID varchar(4), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: PeriodTypeID -> GenPeriodTypes.ID; ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; AdditionID -> SubscriptionAdditions.ID; AdditionSubscriptionID -> SubscriptionAdditionSubscriptions.ID; CancelationID -> SubscriptionCancelations.ID; ChassisNumber -> SubscriptionMachines.ID; MachineNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID; SubscriptionID -> Subscriptions.ID; SubscriptionServiceID -> SubscriptionServices.ID; WorkOrderID -> SubscriptionWorkOrders.ID; WorkOrderTransID -> SubscriptionWorkOrderTrans.ID; OrderTypeID -> SubscriptionWorkOrderTypes.ID

## SubscriptionWorkOrderTransStatus  (rows in demo: 11, SetupTableFlag)
Screens: Work Order Trans Status / حالة حركات طلب العمل
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SubscriptionWorkOrderTransTechnicianStatus  (rows in demo: 2, SetupTableFlag)
Screens: SubscriptionWorkOrderTransTechnicianStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SubscriptionWorkOrderTransTypes  (rows in demo: 7, SetupTableFlag)
Screens: Subscription Work Order Trans Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## SubscriptionWorkOrderTransUsers  (rows in demo: 0)
Screens: Subscription Work Order Trans Users / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionID int, WorkOrderID int, WorkOrderTransID int, CustID int, UserName varchar(50), UserAccess varchar(250)
Links: CustID -> CustTable.ID; SubscriptionID -> Subscriptions.ID; WorkOrderID -> SubscriptionWorkOrders.ID; WorkOrderTransID -> SubscriptionWorkOrderTrans.ID

## SubscriptionWorkOrderTransWages  (rows in demo: 0)
Screens: Subscription Work Order Trans Wages / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, WorkOrderTransID int, SelectFlag bit, FixedFlag bit, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesAmount decimal(18,6)
Links: ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; WorkOrderID -> SubscriptionWorkOrders.ID; WorkOrderTransID -> SubscriptionWorkOrderTrans.ID

## SubscriptionWorkOrderTypeTasks  (rows in demo: 6, SetupTableFlag)
Screens: WorkOrder Type Tasks / مهام نوع طلب العمل
Columns: ID int NOT NULL, CompanyID int, WorkOrderTypeID varchar(50), ResourceTypeID varchar(50), ResourceID int, EstimatedTimeType varchar(50), EstimatedTime int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## SubscriptionWorkOrderTypes  (rows in demo: 7, SetupTableFlag)
Screens: Work Order Types / انواع طلب العمل
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## SubscriptionWorkOrderUsers  (rows in demo: 0)
Screens: Subscription Work Order Users / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionID int, WorkOrderID int, CustID int, UserName varchar(50), UserAccess varchar(250)

## SubscriptionWorkOrderWages  (rows in demo: 0)
Screens: Subscription New Work Order Wages / ; Subscription Work Order Wages / 
Columns: ID int NOT NULL, CompanyID int, WorkOrderID int, ProductTemplateID int, ProductID int, SelectFlag bit, FixedFlag bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6)

## SubscriptionWorkOrders  (rows in demo: 4)
Screens: New Work Orders / طلب عمل جديد; De-Reinstall Work Orders / طلب عمل فك-اعادة تركيب; De-temp-Maintenance Work Orders / طلب عمل فك-فك مؤقت-صيانة; Work Order Without Visits / طلب عمل مباشر; Disconnect Work Orders Without Visits / فصل طلب العمل المباشر
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CustID int, CustCode varchar(50), ContractID int, OrderDate datetime, OrderStatusID varchar(50), ProgressionID varchar(50), OrderTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SimProviderID varchar(50), SimOwnerID varchar(50), SubscriptionNameID int, Qty int, CreateAppointment bit, SubscriptionDevices varchar(500), DeviceAccessories varchar(500), SubscriptionsServices varchar(500), SubscriptionsSelectAll bit, SubscriptionsUnSelectAll bit, DeviceSelectAll bit, DeviceUnSelectAll bit, AccessoriesSelectAll bit, AccessoriesUnSelectAll bit, SubscriptionsServicesSelectAll bit, SubscriptionsServicesUnSelectAll bit, SimCardSelectAll bit, SimCardUnSelectAll bit, AuthorizedContactsSelectAll bit, AuthorizedContactsUnSelectAll bit, DeviceID int, DevicesAdditionID int, DeviceAccessoriesID int, AccessoriesAdditionID int, FetchAutomatic bit, SubscriptionsServiceID int, CancelationID int, AdditionID int, TicketID int, TicketTransID int, EngineerID int, ServerName int, ValidationSimCardFlag bit, DirectReceiveFromCustomer bit, DelieverToCustomer bit, DirectWorkOrder bit, MatchingID int, ActionTypes nvarchar(1000), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; AccessoriesAdditionID -> InvProductAdditions.ID; DevicesAdditionID -> InvProductAdditions.ID; SubscriptionNameID -> InvProducts.ID; AdditionID -> SubscriptionAdditions.ID; CancelationID -> SubscriptionCancelations.ID; ContractID -> SubscriptionContracts.ID; SimOwnerID -> SubscriptionSimCardOwner.ID; SimProviderID -> SubscriptionSimProvider.ID; OrderStatusID -> SubscriptionWorkOrderStatus.ID; OrderTypeID -> SubscriptionWorkOrderTypes.ID

## Subscriptions  (rows in demo: 0)
Screens: Subscriptions / الاشتراكات
Columns: ID int NOT NULL, CompanyID int, ContractID int, ContractCode varchar(50), CustID int, CustCode varchar(50), CustomerName nvarchar(510), ProductTemplateID int, ProductID int, SubscriptionStatusID varchar(50), SubscriptionInstallationStatusID varchar(50), MachineNumber int, ChassisNumber int, BatteryType int, BatteryStatus int, FuelType int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UserAccess varchar(250), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), Amount decimal(18,6), DetailsAmount decimal(18,6), TotalAmount decimal(18,6), CurrencyID varchar(4), StartDate datetime, EndDate datetime, ActualStartDate datetime, ActualEndDate datetime, WarrantyMonthPeriod int, WarrantyEndDate datetime, ServerName int, ProductClassificationID int, ProductGroupID int, ProductCategoryID int, SalesQuotationID int, SalesQuotationTransID int, ContractWizardID int, ContractWizardTransID int, LastCalculationDate date, AdditionID int, AdditionTransID int, DevSubscriptionID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CustID -> CustTable.ID; PeriodTypeID -> GenPeriodTypes.ID; ProductCategoryID -> InvProductCategories.ID; ProductClassificationID -> InvProductClassifications.ID; ProductGroupID -> InvProductGroups.ID; ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID; SalesQuotationID -> SalesQuotations.ID; SalesQuotationTransID -> SalesQuotationTrans.ID; AdditionID -> SubscriptionAdditions.ID; AdditionTransID -> SubscriptionAdditionTrans.ID; ContractID -> SubscriptionContracts.ID; ContractTypeID -> SubscriptionContractTypes.ID; ContractWizardID -> SubscriptionContractWizard.ID; ContractWizardTransID -> SubscriptionContractWizardTrans.ID; ChassisNumber -> SubscriptionMachines.ID; MachineNumber -> SubscriptionMachines.ID; PackageTypeID -> SubscriptionPackageTypes.ID

## Procedures
SubscriptionActivation_Clear
SubscriptionActivation_Create
SubscriptionActivation_Fetch
SubscriptionActivation_FinalApprove
SubscriptionActivation_FirstApprove
SubscriptionActivation_GetSubscription
SubscriptionActivation_Reject
SubscriptionActivation_Return
SubscriptionActivation_Validate
SubscriptionAdditionTrans_Clear
SubscriptionAdditionTrans_Create
SubscriptionAddition_GetSubscription
SubscriptionAdditions_Allocate
SubscriptionAdditions_AllocateDetails
SubscriptionAdditions_Clear
SubscriptionAdditions_Create
SubscriptionAdditions_Delete
SubscriptionAdditions_Fetch
SubscriptionAdditions_FetchSubscriptions
SubscriptionAdditions_FinalApprove
SubscriptionAdditions_FirstApprove
SubscriptionAdditions_Reject
SubscriptionAdditions_Return
SubscriptionAdditions_Revoke
SubscriptionAdditions_Validate
SubscriptionAppointmentChangeResources_Clear
SubscriptionAppointmentChangeResources_Create
SubscriptionAppointmentChangeResources_Fetch
SubscriptionAppointmentChangeResources_FinalApprove
SubscriptionAppointmentChangeResources_FirstApprove
SubscriptionAppointmentChangeResources_Reject
SubscriptionAppointmentDeviceRpt_Create
SubscriptionAppointmentTrans_Cancel
SubscriptionAppointmentTrans_Clear
SubscriptionAppointmentTrans_Create
SubscriptionAppointmentTrans_FirstApprove
SubscriptionAppointmentTrans_Reject
SubscriptionAppointments_Cancel
SubscriptionAppointments_Clear
SubscriptionAppointments_Create
SubscriptionAppointments_CreateAutomatic
SubscriptionAppointments_Fetch
SubscriptionAppointments_FinalApprove
SubscriptionAppointments_FirstApprove
SubscriptionCancelation_Clear
SubscriptionCancelation_Fetch
SubscriptionCancelation_GetSubscription
SubscriptionCancelations_Create
SubscriptionCancelations_CreateAutomatic
SubscriptionCancelations_Delete
SubscriptionCancelations_FinalApprove
SubscriptionCancelations_FinalApprove_OLD
SubscriptionCancelations_FirstApprove
SubscriptionCancelations_Reject
SubscriptionCancelations_Return
SubscriptionCancelations_Validate
SubscriptionClosedContractRpt_Create
SubscriptionConfigurartionDevices_Clear
SubscriptionConfigurartionDevices_Create
SubscriptionConfigurartionDevices_Excel
SubscriptionConfigurartionDevices_Fetch
SubscriptionConfigurartionDevices_FinalApprove
SubscriptionConfigurartionDevices_FirstApprove
SubscriptionConfigurartionDevices_Revoke
SubscriptionConfigurartionDevices_Validate
SubscriptionConfigurationDevicesTrans_CreateAutomatic
SubscriptionConfigurationDevices_Clear
SubscriptionConfigurationDevices_Create
SubscriptionConfigurationDevices_CreateAutomatic
SubscriptionConfigurationDevices_Excel
SubscriptionConfigurationDevices_Fetch
SubscriptionConfigurationDevices_FinalApprove
SubscriptionConfigurationDevices_FirstApprove
SubscriptionConfigurationDevices_Reject
SubscriptionConfigurationDevices_Revoke
SubscriptionConfigurationDevices_Validate
SubscriptionContractStatusRpt_Create
SubscriptionContractWizardSimCardExcel_Create
SubscriptionContractWizardTransSimCardExcel_Create
SubscriptionContractWizardTrans_Clear
SubscriptionContractWizardTrans_Create
SubscriptionContractWizardTrans_Create_Backup
SubscriptionContractWizard_Allocate
SubscriptionContractWizard_Clear
SubscriptionContractWizard_Create
SubscriptionContractWizard_Create_Backup
SubscriptionContractWizard_Fetch
SubscriptionContractWizard_Fetch_Backup
SubscriptionContractWizard_FinalApprove
SubscriptionContractWizard_FinalApprove_Backup
SubscriptionContractWizard_FirstApprove
SubscriptionContractWizard_Reject
SubscriptionContractWizard_Revoke
SubscriptionContractWizard_Validate
SubscriptionContractWizard_Validate_Backup
SubscriptionContract_CreateAutomatic
SubscriptionContractsLogs_CreateAutomatic
SubscriptionContracts_Active
SubscriptionContracts_Cancel
SubscriptionContracts_Clear
SubscriptionContracts_Close
SubscriptionContracts_Create
SubscriptionContracts_Delete
SubscriptionContracts_FinalApprove
SubscriptionContracts_FirstApprove
SubscriptionContracts_GenerateSubscriptions
SubscriptionContracts_Hold
SubscriptionContracts_Reject
SubscriptionContracts_Validate
SubscriptionCustomerProductBulk_Clear
SubscriptionCustomerProductBulk_Create
SubscriptionCustomerProductBulk_Excel
SubscriptionCustomerProductBulk_Fetch
SubscriptionCustomerProductBulk_FinalApprove
SubscriptionCustomerProductBulk_FirstApprove
SubscriptionCustomerProductBulk_Reject
SubscriptionCustomerProductBulk_ReturnBeginStep
SubscriptionCustomerTicketsRpt_Create
SubscriptionCustomerTickets_Batch
SubscriptionCustomerTickets_Create
SubscriptionCustomerTickets_FinalApprove
SubscriptionCustomerTickets_FirstApprove
SubscriptionCustomerTickets_Send
SubscriptionDailyTicketsRpt_Create
SubscriptionDataCorrection_ChangeDeviceStatus
SubscriptionDataCorrection_ChangeSubVehicles
SubscriptionDataCorrection_ChangeSubscriptionStatus
SubscriptionDataCorrection_Clear
SubscriptionDataCorrection_DeleteContracts
SubscriptionDataCorrection_DeleteDevices
SubscriptionDataCorrection_DeleteSubscriptions
SubscriptionDataCorrection_ImportXLS
SubscriptionDataCorrection_RenamePlates
SubscriptionDataCorrection_TransferDeviceToSub
SubscriptionDataCorrection_TransferSubToContract
SubscriptionDataCorrection_UpdateDeviceSIM
SubscriptionDataCorrection_UpdateDeviceSerial
SubscriptionFirstRecallRpt_Create
SubscriptionInvoiceProposals_Clear
SubscriptionInvoiceProposals_Clear_Old
SubscriptionInvoiceProposals_Create
SubscriptionInvoiceProposals_Create_Old
SubscriptionInvoiceProposals_Delete
SubscriptionInvoiceProposals_Delete_Old
SubscriptionInvoiceProposals_Fetch
SubscriptionInvoiceProposals_FinalApprove
SubscriptionInvoiceProposals_FinalApprove_Old
SubscriptionInvoiceProposals_FirstApprove
SubscriptionInvoiceProposals_FirstApprove_Old
SubscriptionInvoiceProposals_Proposal
SubscriptionInvoiceProposals_Proposal_New
SubscriptionInvoiceProposals_Proposal_Old
SubscriptionInvoiceProposals_Reject
SubscriptionInvoiceProposals_Validate
SubscriptionInvoiceTrans_Create
SubscriptionInvoiceTrans_CreateAutomatic
SubscriptionInvoices_Clear
SubscriptionInvoices_Create
SubscriptionInvoices_CreateAutomatic
SubscriptionInvoices_CreateVoucher
SubscriptionInvoices_Fetch
SubscriptionInvoices_FinalApprove
SubscriptionInvoices_FirstApprove
SubscriptionInvoices_Reject
SubscriptionInvoices_ReturnBeginStep
SubscriptionInvoices_Revoke
SubscriptionInvoices_Validate
SubscriptionMachineImport_Clear
SubscriptionMachineImport_Excel
SubscriptionMachineImport_FinalApprove
SubscriptionMachinesTransHistoryRpt_Create
SubscriptionMachines_Create
SubscriptionMatching_Clear
SubscriptionMatching_Compare
SubscriptionMatching_Create
SubscriptionMatching_FinalApprove
SubscriptionMatching_FinalApprove_Old
SubscriptionMatching_Import
SubscriptionMaterialIssuesReturn_FinalApprove
SubscriptionMaterialIssues_FinalApprove
SubscriptionModificationWorkOrder_CreateAutomatic
SubscriptionModificationWorkOrder_FinalApprove
SubscriptionModificationWorkOrder_FinalApprove_OLD
SubscriptionModificationWorkOrder_FirstApprove
SubscriptionModificationWorkOrder_FirstApprove_Old
SubscriptionModificationWorkOrder_Reject
SubscriptionModificationWorkOrders_Clear
SubscriptionModificationWorkOrders_Clear_Old
SubscriptionModificationWorkOrders_Create
SubscriptionModificationWorkOrders_CreateAutomatic
SubscriptionModificationWorkOrders_Create_Old
SubscriptionModificationWorkOrders_Fetch
SubscriptionModificationWorkOrders_FetchTrans
SubscriptionModificationWorkOrders_FetchTrans_Old
SubscriptionModificationWorkOrders_Fetch_Old
SubscriptionModificationWorkOrders_FinalApprove
SubscriptionModificationWorkOrders_FirstApprove
SubscriptionModificationWorkOrders_Reject
SubscriptionModificationWorkOrders_Return
SubscriptionModificationWorkOrders_Revoke
SubscriptionModificationWorkOrders_Validate
SubscriptionSalesQuotationGroup_Approve
SubscriptionSalesQuotationGroup_Create
SubscriptionSalesQuotationGroup_Open
SubscriptionSimCardBulkTermination_Clear
SubscriptionSimCardBulkTermination_Create
SubscriptionSimCardBulkTermination_Excel
SubscriptionSimCardBulkTermination_FinalApprove
SubscriptionSimCardBulkTermination_FirstApprove
SubscriptionSimCardBulkTermination_Reject
SubscriptionSimCardCustodyTransactions_Clear
SubscriptionSimCardCustodyTransactions_Create
SubscriptionSimCardCustodyTransactions_Fetch
SubscriptionSimCardCustodyTransactions_FinalApprove
SubscriptionSimCardCustodyTransactions_FirstApprove
SubscriptionSimCardCustodyTransactions_GetSimSN
SubscriptionSimCardCustodyTransactions_Reject
SubscriptionSimCardCustodyTransactions_Validate
SubscriptionSimCardImport_Clear
SubscriptionSimCardImport_Create
SubscriptionSimCardImport_Excel
SubscriptionSimCardImport_FinalApprove
SubscriptionSimCardImport_Reject
SubscriptionSimCardLogs_CreateAutomatic
SubscriptionSimCardTerminated_Clear
SubscriptionSimCardTerminated_Create
SubscriptionSimCardTerminated_Fetch
SubscriptionSimCardTerminated_Send
SubscriptionStatusDetailsRpt_Create
SubscriptionTechnicalReport_Create
SubscriptionTechnicalReport_FinalApprove
SubscriptionTechnicalReport_GenerateTrans
SubscriptionTechnicalReport_Reject
SubscriptionTechnicalReport_SalesApprove
SubscriptionTechniciansTransactionsRpt_Create
SubscriptionTestDevices_Create
SubscriptionTestDevices_FinalApprove
SubscriptionTestDevices_FirstApprove
SubscriptionTestDevices_Revoke
SubscriptionTestDevices_Validate
SubscriptionTicketBulk_Clear
SubscriptionTicketBulk_Create
SubscriptionTicketBulk_Reject
SubscriptionTicketRpt_Create
SubscriptionTicket_Reject
SubscriptionTickets_Cancel
SubscriptionTickets_CheckActionType
SubscriptionTickets_Create
SubscriptionTickets_CreateAction
SubscriptionTickets_CreateTicket
SubscriptionTickets_CreateUserActionCheck
SubscriptionTickets_FinalApprove
SubscriptionTickets_FirstApprove
SubscriptionTickets_Reverse
SubscriptionTickets_SendToCust
SubscriptionTickets_UPDATEWorkFlowUser
SubscriptionTraining_Cancel
SubscriptionTraining_Confirm
SubscriptionTraining_Create
SubscriptionTraining_FinalApprove
SubscriptionTraining_FinalApprove_CHECK
SubscriptionTraining_FirstApprove
SubscriptionTraining_FirstApprove_CHECK
SubscriptionTraining_Reject
SubscriptionTraining_Reject_CHECK
SubscriptionTraining_Validate
SubscriptionTraining_Validate_CHECK
SubscriptionWizardSalesQuotations_Clear
SubscriptionWizardSalesQuotations_Create
SubscriptionWizardSalesQuotations_Fetch
SubscriptionWizardSalesQuotations_FinalApprove
SubscriptionWizardSalesQuotations_FirstApprove
SubscriptionWizardSalesQuotations_Reject
SubscriptionWorkOrderAccessories_Create
SubscriptionWorkOrderDeInstallReInstall_Confirm
SubscriptionWorkOrderDeInstallReInstall_Excel
SubscriptionWorkOrderDeviceRpt_Create
SubscriptionWorkOrderDirectTrans_Create
SubscriptionWorkOrderDirectTrans_FinalApprove
SubscriptionWorkOrderDirectTrans_FirstApprove
SubscriptionWorkOrderDirectTrans_Validate
SubscriptionWorkOrderNew_Clear
SubscriptionWorkOrderNew_Create
SubscriptionWorkOrderNew_Fetch
SubscriptionWorkOrderTransDevices_DeInstallCreateAutomatic
SubscriptionWorkOrderTransDevices_MaintenanceReplacement
SubscriptionWorkOrderTransDevices_MaintenanceTempDeInstall
SubscriptionWorkOrderTransDevices_NewInstallCreateAutomatic
SubscriptionWorkOrderTransDevices_ReInstallCreateAutomatic
SubscriptionWorkOrderTransDevices_ReInstallReplacement
SubscriptionWorkOrderTransDevices_TempDeInstallCreateAutomatic
SubscriptionWorkOrderTransDevices_Validate
SubscriptionWorkOrderTrans_Cancelation
SubscriptionWorkOrderTrans_DeInstall
SubscriptionWorkOrderTrans_DeInstallReInstall
SubscriptionWorkOrderTrans_DeInstall_Old
SubscriptionWorkOrderTrans_Extra
SubscriptionWorkOrderTrans_FinalApprove
SubscriptionWorkOrderTrans_FirstApprove
SubscriptionWorkOrderTrans_Maintenance
SubscriptionWorkOrderTrans_Maintenance_Old
SubscriptionWorkOrderTrans_NewInstallation
SubscriptionWorkOrderTrans_ReInstall
SubscriptionWorkOrderTrans_Revoke_check
SubscriptionWorkOrderTrans_TechnicalReportCreateAutomatic
SubscriptionWorkOrderTrans_TempDeInstall
SubscriptionWorkOrderTrans_Validate
SubscriptionWorkOrdersDevices_Create
SubscriptionWorkOrdersDirectServices_Create
SubscriptionWorkOrdersDirect_Allocate
SubscriptionWorkOrdersDirect_Clear
SubscriptionWorkOrdersDirect_Confirm
SubscriptionWorkOrdersDirect_Create
SubscriptionWorkOrdersDirect_Fetch
SubscriptionWorkOrdersDirect_FetchSubscripitons
SubscriptionWorkOrdersDirect_FetchTrans
SubscriptionWorkOrdersDirect_FinalApprove
SubscriptionWorkOrdersDirect_FirstApprove
SubscriptionWorkOrdersDirect_Validate
SubscriptionWorkOrdersServices_Create
SubscriptionWorkOrdersTransDeviceAccessoriess_Create
SubscriptionWorkOrdersTransDevice_Create
SubscriptionWorkOrdersTrans_Create
SubscriptionWorkOrders_Acceptance
SubscriptionWorkOrders_Allocate
SubscriptionWorkOrders_Cancelation
SubscriptionWorkOrders_Clear
SubscriptionWorkOrders_Confirm
SubscriptionWorkOrders_Create
SubscriptionWorkOrders_CreateAppointment
SubscriptionWorkOrders_CreateAutomatic
SubscriptionWorkOrders_Delete
SubscriptionWorkOrders_Excel
SubscriptionWorkOrders_ExtraAllocate
SubscriptionWorkOrders_FetchSubscripitons
SubscriptionWorkOrders_FetchTrans
SubscriptionWorkOrders_Fetch_NonComplete
SubscriptionWorkOrders_FinalApprove
SubscriptionWorkOrders_FirstApprove
SubscriptionWorkOrders_Reject
SubscriptionWorkOrders_Return
SubscriptionWorkOrders_ReturnBeginStep
SubscriptionWorkOrders_ReturnLastStep
SubscriptionWorkOrders_Revoke
SubscriptionWorkOrders_TransAutomatic
SubscriptionWorkOrders_TransDevicesAdditionAutomatic
SubscriptionWorkOrders_TransDevicesAutomatic
SubscriptionWorkOrders_TransDevicesDetailsAutomatic
SubscriptionWorkOrders_TransDevicesDetailsadditionAutomatic
SubscriptionWorkOrders_Validate
Subscription_CreateAutomatic
Subscription_CreateInvJournal
Subscriptions_Clear
Subscriptions_Create
