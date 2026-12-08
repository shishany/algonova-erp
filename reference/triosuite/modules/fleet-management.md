# Triosuite module: Fleet Management

Tables: 126 · procedures: 125

## FleetAccidentsStatus  (rows in demo: 4, SetupTableFlag)
Screens: Fleet Accidents Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note varchar(-1), ColorID int

## FleetActionReasons  (rows in demo: 1, SetupTableFlag)
Screens: Fleet Action Reasons / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## FleetActionType  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Action Type / انواع اجراء الاسطول
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DeductionTypeID int

## FleetBooking  (rows in demo: 0)
Screens: Booking / الحجوزات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), BookingDate datetime, BookingStatusID varchar(50), BookingCategoryID int, CustID int, BookingReference varchar(50), BookingTemplateID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), NumberOfPassengers int, NationalityID varchar(5), BookingClassificationID int, CurrencyID varchar(4), FleetInvoiceID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## FleetBookingAreaDistances  (rows in demo: 25, SetupTableFlag)
Screens: Fleet Booking Area Distances / 
Columns: ID int NOT NULL, CompanyID int, BookingAreaID int, AreaID int NOT NULL, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Distance decimal(18,6)

## FleetBookingAreas  (rows in demo: 8, SetupTableFlag)
Screens: Booking Areas / مناطق الحجز
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MapUrl varchar(-1)

## FleetBookingCategories  (rows in demo: 1, SetupTableFlag)
Screens: Booking Categories / جهات الحجز
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(500)

## FleetBookingClassifications  (rows in demo: 2, SetupTableFlag)
Screens: Booking Classifications / تصنيفات الحجز
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## FleetBookingRpt  (rows in demo: 0)
Screens: Fleet Booking Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Bookings int, Customers varchar(205), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), BookingStatusID varchar(50)

## FleetBookingStatus  (rows in demo: 7, SetupTableFlag)
Screens: Fleet Booking Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(500)

## FleetBookingTemp  (rows in demo: 0)
Screens: Booking / الحجوزات
Columns: ID int NOT NULL, RptID int, CompanyID int, BookingID int, BookingCode varchar(50), BookingDate datetime, BookingStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BookingCategoryID int, CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), BookingReference varchar(50), CreatedUser int, CreatedDate datetime

## FleetBookingTemplateDetails  (rows in demo: 11, SetupTableFlag)
Screens: Fleet Booking Template Details / 
Columns: ID int NOT NULL, CompanyID int, BookingTemplateID int, RateTypeID int, BookingStartTime datetime, BookingEndTime datetime, FromAreaID int, ToArea1ID int, ToArea2ID int, ToArea3ID int, ToArea4ID int, ToArea5ID int, ToArea6ID int, ToArea7ID int, ToArea8ID int

## FleetBookingTemplates  (rows in demo: 2, SetupTableFlag)
Screens: Booking Templates / قالب الحجز
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Active bit

## FleetBookingTrans  (rows in demo: 0)
Screens: Booking Transactions / حركات الحجز
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingDate datetime, BookingStartTime datetime, BookingEndTime datetime, FromAreaID int, ToArea1ID int, ToArea2ID int, ToArea3ID int, ToArea4ID int, ToArea5ID int, ToArea6ID int, ToArea7ID int, ToArea8ID int, Distance decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: BookingID -> FleetBooking.ID

## FleetBookingVehicleDriverTrans  (rows in demo: 0)
Screens: Fleet Booking Vehicles Driver Trans / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingTransID int, BookingVehicleDriverID int, FromDate datetime, ToDate datetime, VehicleSizeID int, VehicleModelID int, VehicleID int, PlateNo varchar(50), DriverID int, StatusID varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: BookingID -> FleetBooking.ID; BookingTransID -> FleetBookingTrans.ID; BookingVehicleDriverID -> FleetBookingVehicleDrivers.ID

## FleetBookingVehicleDriverTransDetails  (rows in demo: 0)
Screens: Fleet Booking Vehicle Driver Trans Details / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingTransID int, BookingVehicleID int, BookingVehicleTransID int, BookingVehicleDriverID int, BookingVehicleDriverTransID int, BookingDate datetime, VehicleSizeID int, VehicleModelID int, StatusID varchar(50), VehicleID int, DriverID int, PlateNo varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: BookingID -> FleetBooking.ID; BookingTransID -> FleetBookingTrans.ID; BookingVehicleDriverID -> FleetBookingVehicleDrivers.ID; BookingVehicleDriverTransID -> FleetBookingVehicleDriverTrans.ID

## FleetBookingVehicleDriverTransStatus  (rows in demo: 2, SetupTableFlag)
Screens: Fleet Booking Vehicles Trans Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(500)

## FleetBookingVehicleDrivers  (rows in demo: 0)
Screens: Fleet Booking Vehicle Drivers / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: BookingID -> FleetBooking.ID

## FleetBookingVehicleTrans  (rows in demo: 0)
Screens: Fleet Booking Vehicles Trans / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingTransID int, BookingVehicleID int, VehicleSizeID int, VehicleCategoryID int, VehicleModelID int, Qty int, TotalQty int, WaitingQty int, ConfirmedQty int, AvailableQty int, NumberOfPassengers int, CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## FleetBookingVehicles  (rows in demo: 0)
Screens: Fleet Booking Vehicles / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingTransID int, FleetInvoiceID int, FleetInvoiceTransID int, BookingDate datetime, CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## FleetClosingReason  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Closing Reson / اسباب اغلاق الاسطول
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetDriverRpt  (rows in demo: 0)
Screens: Fleet Drivers Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(250), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), Drivers varchar(250), DriversDescriptionEn nvarchar(-1), DriversDescriptionAr nvarchar(-1), LicensePeriodRangeID varchar(50), LicenseFromDate datetime, LicenseToDate datetime, DriverStatus varchar(250), DriverStatusDescriptionEn nvarchar(-1), DriverStatusDescriptionAr nvarchar(-1)

## FleetDriverStatus  (rows in demo: 5, SetupTableFlag)
Screens: Fleet Driver Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetDriverTemp  (rows in demo: 0)
Screens: Drivers Inquiries / استعلام السائقين
Columns: ID int NOT NULL, CompanyID int, RptID int, DriverID int, DriverCode varchar(50), DriverDescriptionEn nvarchar(510), DriverDescriptionAr nvarchar(500), EmpID int, EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(510), OrgDescriptionAr nvarchar(500), DriverStatusID varchar(50), DriverStatusDescriptionEn nvarchar(510), DriverStatusDescriptionAr nvarchar(500), PhoneNumber int, LicenseType varchar(50), LicenseTypeDescriptionEn nvarchar(510), LicenseTypeDescriptionAr nvarchar(500), LicenseNo varchar(50), LicenseStartDate datetime, LicenseEndDate datetime, ProjectID int, VehicleID int, VehicleStatusID varchar(50)
Links: RptID -> FleetDriverRpt.ID

## FleetDrivers  (rows in demo: 0, MasterTableFlag)
Screens: Drivers / السائقين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DriverStatusID varchar(50), EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrgID int, PhoneNumber int, LicenseType varchar(50), LicenseNo varchar(50), LicenseStartDate datetime, LicenseEndDate datetime, CreatedUser int, CreatedDate datetime, ProjectID int

## FleetDurationTypes  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Duration Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetFuelIntakes  (rows in demo: 0)
Screens: Fuel Intakes / تعبئة الوقود
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransactionDate datetime, TransactionStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleID int, StationID int, VendID int, FuelTypeID int, InvoiceNo varchar(50), Amount decimal(18,6), CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## FleetFuelIntakesStatus  (rows in demo: 6, SetupTableFlag)
Screens: Fleet Fuel Intakes Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note varchar(-1), ColorID int, Color int

## FleetFuelTypes  (rows in demo: 7, SetupTableFlag)
Screens: Fleet Fuel Types / انواع وقود المركبات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetIdleRentedVehiclesRpt  (rows in demo: 0)
Screens: Fleet Idle Rented Vehicles Prerequisite / المتطلب السابق للمركبات الخامنه
Columns: ID int NOT NULL, CompanyID int, ReportDescription varchar(250), Vendors varchar(250), RentAgreements varchar(250), VendorDescriptionEn nvarchar(500), VendorDescriptionAr nvarchar(500), RentAgreementDescriptionEn nvarchar(500), RentAgreementDescriptionAr nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Organizations varchar(255), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), OrganizationsDescriptionEn varchar(255), OrganizationsDescriptionAr varchar(255), Vehicles varchar(250), VehiclesDescriptionEn nvarchar(500), VehiclesDescriptionAr nvarchar(500)

## FleetIdleRentedVehiclesTemp  (rows in demo: 0)
Screens: Idle Rented Vehicles / المركبات المستأجرة الخاملة
Columns: ID int NOT NULL, CompanyID int, RptID int, RentAgreementID int, CityID int, CityDescriptionEn nvarchar(510), CityDescriptionAr nvarchar(510), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), VehicleID int, VehicleDescriptionEn nvarchar(510), VehicleDescriptionAr nvarchar(510), VehicleStatus nvarchar(510), DriverID int, IqamaEntryNo varchar(50), DriverDescriptionEn nvarchar(510), DriverDescriptionAr nvarchar(510), VehicleBrandID int, VehicleBrandDescriptionEn nvarchar(510), VehicleBrandDescriptionAr nvarchar(510), VehicleModelID int, VehicleModelDescriptionEn nvarchar(510), VehicleModelDescriptionAr nvarchar(510), VehicleColorID int, VehicleColorDescriptionEn nvarchar(510), VehicleColorDescriptionAr nvarchar(510), PlateNo varchar(50), VendID int, OrgID int, OrgDescriptionEn nvarchar(510), OrgDescriptionAr nvarchar(510), ContractID int, ContractDescriptionEn nvarchar(510), ContractDescriptionAr nvarchar(510), RentAmount decimal(18,6), ContractStartDate datetime, ContractEndDate datetime, DeliveryToDriverDate datetime, ReceiptFromDriverDate datetime, IdleDaysSinceStopped int, IdleDaysSinceContract int, IdleCostAmount decimal(18,6), EmpCode varchar(255)

## FleetInsuranceCompanies  (rows in demo: 0, SetupTableFlag)
Screens: Fleet Insurance Companies / شركات تأمين الاسطول
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetInsuranceTypes  (rows in demo: 1, SetupTableFlag)
Screens: Fleet Insurace Types / انواع تأمين الاسطول
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetInvoiceReceipts  (rows in demo: 0)
Screens: Fleet Invoice Receipts / 
Columns: ID int NOT NULL, CompanyID int, FleetInvoiceID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CurrencyID varchar(4), ReceiptAmount decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), Note nvarchar(1000)
Links: FleetInvoiceID -> FleetInvoices.ID

## FleetInvoiceStatus  (rows in demo: 11, SetupTableFlag)
Screens: Fleet Invoice Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## FleetInvoiceTrans  (rows in demo: 0)
Screens: Fleet Invoice Trans / 
Columns: ID int NOT NULL, CompanyID int, FleetInvoiceID int, BookingID int, BookingCode varchar(50), BookingTransID int, CustID int, BookingDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Distance decimal(18,6), RateTypeID int, Amount decimal(18,6), KMAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTypeID int, DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), KMDistanceDifference decimal(18,6), PricingCurrencyAmount decimal(18,6), PricingCurrencyKMAmount decimal(18,6), PricingCurrencyNetTotalAmount decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(1000)

## FleetInvoiceVehicleTrans  (rows in demo: 0)
Screens: Fleet Invoice Vehicle Trans / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingTransID int, BookingVehicleID int, BookingVehicleTransID int, FleetInvoiceID int, FleetInvoiceTransID int, FleetInvoiceVehicleID int, BookingDate datetime, VehicleSizeID int, VehicleCategoryID int, VehicleModelID int, Qty int

## FleetInvoiceVehicleTransDetails  (rows in demo: 0)
Screens: Fleet Invoice Vehicle Trans Details / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingTransID int, BookingVehicleID int, BookingVehicleTransID int, FleetInvoiceID int, FleetInvoiceTransID int, FleetInvoiceVehicleID int, FleetInvoiceVehicleTransID int, BookingDate datetime, VehicleSizeID int, VehicleModelID int, VehicleID int, DriverID int, PlateNo varchar(50), Amount decimal(18,6), KMAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTypeID int, DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), PricingCurrencyAmount decimal(18,6), PricingCurrencyKMAmount decimal(18,6), PricingCurrencyNetTotalAmount decimal(18,6), CurrencyID varchar(4)

## FleetInvoiceVehicles  (rows in demo: 0)
Screens: Fleet Invoice Vehicles / 
Columns: ID int NOT NULL, CompanyID int, BookingID int, BookingTransID int, FleetInvoiceID int, FleetInvoiceTransID int, BookingDate datetime, CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## FleetInvoices  (rows in demo: 0)
Screens: Booking Invoices / فواتير الحجوزات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), FleetInvoiceDate datetime, FleetInvoiceStatusID varchar(50), BookingID int, CustID int, PricingRateID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, PaymentTermID int, TaxGroupID int, NetTotalBeforeDiscount decimal(18,6), DiscountTypeID int, DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), PricingCurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), PricingExchangeRate decimal(18,6), ExchangeRateManual decimal(18,6), PricingExchangeRateManual decimal(18,6), PricingCurrencyAmount decimal(18,6), PricingCurrencyKMAmount decimal(18,6), PricingCurrencyNetTotalAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReceiptAmount decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CashierID int, CashBookID int, CustContactID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## FleetJournalTrans  (rows in demo: 0)
Screens: Fleet Journal Trans / حركات قيود الاسطول
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, FleetJournalID int, ExpenseTypeID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountName nvarchar(500), LedgerAccountID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, InclusiveTax bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(1000)

## FleetLicenceTypes  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Licence Types / انواع تراخيص الاسطول
Columns: ID varchar(255) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetOperators  (rows in demo: 0, MasterTableFlag)
Screens: Operators / المشغليين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LicenseType varchar(50), LicenseNo varchar(50), LicenseStartDate datetime, LicenseEndDate datetime, CreatedUser int, CreatedDate datetime

## FleetParameter  (rows in demo: 1, SetupTableFlag)
Screens: Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, FleetTransporterContractSeqID int, FleetBookingSeqID int, FleetDriverSeqID int, FleetVehicleSeqID int, FleetInvoiceSeqID int, FleetInvoiceJN int, FleetInvoiceLedgerAccountID int, FleetRentContractSeqID int, FleetContractClosingSeqID int, FleetRentRequestSeqID int, FleetRentAgreementsSeqID int, FleetVehicleRequestSeqID int, FleetViolationsSeqID int, FleetViolationWizardSeqID int, FleetVehicleShipmentsSeqID int, FleetTransactionsSeqID int, FleetFuelIntakesSeqID int, FleetRentInvoicesSeqID int, MonthDaysAsID varchar(50), VehicleRequestRelatedExpenseTypeID int, VehicleRequestRelatedExpenseLedgerAccountID int

## FleetPostingProfile  (rows in demo: 2, SetupTableFlag)
Screens: Fleet Posting Profile / ملفات ترحيل الاسطول
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleTypeID varchar(50), FuelLedgerAccountID int, ExpenseLedgerAccountID int, ViolationLedgerAccountID int, TransLedgerAccountID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## FleetPricingGroups  (rows in demo: 0, SetupTableFlag)
Screens: Fleet Pricing Groups / مجموعات تسعير الاسطول
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(250), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## FleetPricingRateDetails  (rows in demo: 0)
Screens: Fleet Pricing Rate Details / 
Columns: ID int NOT NULL, CompanyID int, PricingRateID int, RateTypeID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), VehicleSizeID int, VehicleCategoryID int, Amount decimal(18,6), ExtraKMAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## FleetPricingRateTemplateDetails  (rows in demo: 0)
Screens: Fleet Pricing Rate Template Details / 
Columns: ID int NOT NULL, CompanyID int, TemplateID int, RateTypeID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), VehicleSizeID int, VehicleCategoryID int

## FleetPricingRateTemplates  (rows in demo: 1, SetupTableFlag)
Screens: Pricing Rate Templates / قالب تسعير التعرفة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Active bit

## FleetPricingRates  (rows in demo: 1, SetupTableFlag)
Screens: Pricing Rates / تسعير التعرفة
Columns: ID int NOT NULL, CompanyID int, Active bit, KMFlag bit, PricingRateDate datetime, DescriptionEn varchar(250), DescriptionAr nvarchar(500), PricingRateTemplateID int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## FleetRateTypes  (rows in demo: 6, SetupTableFlag)
Screens: Rate Types / أنواع التعرفة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Fixed bit, KMDistance decimal(18,6), NumberOfHours int, Note nvarchar(500)

## FleetReceiveReasons  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Receive Reasons / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetRentAgreements  (rows in demo: 0, MasterTableFlag)
Screens: Rent Agreements / اتفاقيات الاستئجار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RentRequestID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AgreementDate datetime, AgreementStatusID varchar(50), VendID int, PaymentMethodID int, PaymentTermID int, ProjectID int, TaxGroupID int, TotalQty int, TotalAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## FleetRentAgreementsStatus  (rows in demo: 5, SetupTableFlag)
Screens: Fleet Rent Agreements Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color int

## FleetRentAgreementsTerms  (rows in demo: 0)
Screens: Rent Agreements Terms / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), CancellationYears decimal(18,0), PenaltyMonths decimal(18,0), RentAgreementID int

## FleetRentAgreementsVehicles  (rows in demo: 0)
Screens: Rent Agreements Vehicles / 
Columns: ID int NOT NULL, CompanyID int, RentAgreementID int, RentAgreementTransID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), VehicleSizeID int, FuelTypeID int, VehicleBrandID int, VehicleModelID int, VehicleColorID int, PeriodTypeID varchar(50), RentPeriod decimal(18,6), Qty int, Amount decimal(18,6), CurrencyID varchar(4), TotalAmount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6)

## FleetRentContractClosing  (rows in demo: 0)
Screens: Rent Contract Closing / اغلاق عقود الاستئجار
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), ClosingDate datetime, ClosingStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr varchar(255), VendID int, VendInvoiceNo varchar(255), ContractID int, VehicleID int, LastDriverID int, ClosingReson varchar(255), ActionTypeID varchar(50), ResponsibilityTypeID varchar(50), ContractStartDate datetime, ContractEndDate datetime, DamagesCharges decimal(18,6), PenaltyAmount decimal(18,6), DeductionTypeID int, CurrencyID varchar(50), Note varchar(255), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), EmpTransID int, LedgerVoucherID varchar(50), PostedUser int, PostedDate datetime, CreatedDate varchar(255), CreatedUser varchar(255)

## FleetRentContractClosingRpt  (rows in demo: 0)
Screens: Fleet Rent Contract Closing prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Contracts varchar(250), Companies varchar(250), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), Vendors varchar(255), VendDescriptionEn varchar(255), VendDescriptionAr varchar(255), ExpectedClosingDate datetime

## FleetRentContractClosingTemp  (rows in demo: 0)
Screens: Rent Contract Closing / اغلاق عقود الايجار
Columns: ID int NOT NULL, CompanyID int, RptID int, VendID int, RentAgreementID int, ContractID int, VehicleID int, ContractStartDate datetime, ContractEndDate datetime, ExpectedClosingDate datetime, RemainingContractMonths int, RentAmount decimal(18,3), PenaltyAmount decimal(18,0), CurrencyID varchar(50), CancellationYears decimal(18,0), PenaltyMonths decimal(18,0)
Links: RptID -> FleetRentContractClosingRpt.ID

## FleetRentContractReplacement  (rows in demo: 0)
Screens: Rent Contract Replacement / استبدال عقود الاستئجار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), ReplacementDate datetime, VendID int, VehicleID int, OriginalPlateNo varchar(50), ToVehicleID int, CurrentPlateNo varchar(50), ReplacementStatusID varchar(50), ReplacementReasonID int, CreatedDate datetime, CreatedUser int, ContractID int

## FleetRentContractStatementRpt  (rows in demo: 0)
Screens: Contract Statement Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Contracts varchar(250), Companies varchar(250), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), Vendors varchar(255), VendDescriptionEn varchar(255), VendDescriptionAr varchar(255), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, RentContractStatusID varchar(50)

## FleetRentContractStatementTemp  (rows in demo: 0)
Screens: Contract Statement / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Code varchar(255), ContractDate datetime, RentContractStatusID varchar(50), VendID int, VendDescriptionEn varchar(255), VendDescriptionAr varchar(255), RentAgreementID int, VehicleID int, OriginalVehicleID int, StartDate datetime, EndDate datetime, Amount decimal(18,0), LastInvoiceDate datetime, RptID int

## FleetRentContractlogs  (rows in demo: 0)
Screens: Fleet Rent Contract logs / 
Columns: ID int NOT NULL, CompanyID int, LogDate datetime, ContractStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), RentContractID int, CreatedUser int, CreatedDate datetime

## FleetRentContracts  (rows in demo: 0)
Screens: Rent Contracts / عقود الاستئجار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Code varchar(255), ContractDate datetime, RentContractStatusID varchar(50), VendID int, RentAgreementID int, VehicleID int, OriginalVehicleID int, StartDate datetime, EndDate datetime, Amount decimal(18,0), CurrencyID varchar(50), TaxGroupID int, NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), LastInvoiceDate datetime, CreatedUser int, CreatedDate datetime

## FleetRentInvoiceConfirmation  (rows in demo: 0, MasterTableFlag)
Screens: Rent Invoice Confirmation / تأكيد فاتورة الإيجار
Columns: ID int NOT NULL, CompanyID int, TransactionDate datetime, TransactionStatus varchar(50), VendorID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, OrgID int, ProjectID int, CountryID varchar(5), CityID int, NetTotal decimal(18,6), InvoiceID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## FleetRentInvoiceConfirmationTrans  (rows in demo: 0)
Screens: FleetRentInvoiceConfirmationTrans / 
Columns: ID int NOT NULL, CompanyID int, ConfirmationID int, Approved bit, CityID int, ProjectID int, ProjectCode varchar(255), VehicleID int, DriverID int, EmpCode varchar(50), IqamaEntryNo varchar(50), DriverNameEn nvarchar(510), DriverNameAr nvarchar(510), VehicleBrandID int, VehicleModelID int, VehicleSizeID int, PlateNo varchar(50), VendID int, OrgID int, RentAmountBeforeTax decimal(18,6), Note nvarchar(500)

## FleetRentInvoices  (rows in demo: 0)
Screens: Rent Invoices / الفواتير
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvoiceDate datetime, InvoiceStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), VendID int, InvoiceNo varchar(50), PaymentTermID int, TaxGroups nvarchar(500), Amount decimal(18,6), CurrencyID varchar(50), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## FleetRentInvoicesDetailsRpt  (rows in demo: 0)
Screens: Fleet Rent Invoices Details Prerequisite / متطلب سابق للفاتورة المفصله
Columns: ID int NOT NULL, CompanyID int, ReportDescription varchar(250), Vendors varchar(250), RentAgreements varchar(250), VendorDescriptionEn nvarchar(500), VendorDescriptionAr nvarchar(500), RentAgreementDescriptionEn nvarchar(500), RentAgreementDescriptionAr nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Organizations varchar(255), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), OrganizationsDescriptionEn varchar(255), OrganizationsDescriptionAr varchar(255)

## FleetRentInvoicesDetailsTemp  (rows in demo: 0)
Screens: Rent Invoices Details / تفاصيل فواتير الايجار
Columns: ID int NOT NULL, CompanyID int, RptID int, RentAgreementID int, CityID int, CityDescriptionEn nvarchar(510), CityDescriptionAr nvarchar(510), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), VehicleID int, DriverID int, IqamaEntryNo varchar(50), DriverDescriptionEn nvarchar(510), DriverDescriptionAr nvarchar(510), VehicleBrandID int, VehicleBrandDescriptionEn nvarchar(510), VehicleBrandDescriptionAr nvarchar(510), VehicleModelID int, VehicleModelDescriptionEn nvarchar(510), VehicleModelDescriptionAr nvarchar(510), PlateNo varchar(50), VendID int, OrgID int, OrgDescriptionEn nvarchar(510), OrgDescriptionAr nvarchar(510), RentAmount decimal(18,6)

## FleetRentInvoicesRpt  (rows in demo: 0)
Screens: Fleet Rent Invoices Prerequisite / المتطلب السابق للفوترة
Columns: ID int NOT NULL, CompanyID int, ReportDescription varchar(250), Vendors varchar(250), RentAgreements varchar(250), VendorDescriptionEn nvarchar(500), VendorDescriptionAr nvarchar(500), RentAgreementDescriptionEn nvarchar(500), RentAgreementDescriptionAr nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Organizations varchar(255), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), OrganizationsDescriptionEn varchar(255), OrganizationsDescriptionAr varchar(255)

## FleetRentInvoicesTemp  (rows in demo: 0)
Screens: Fleet Rent Invoices / فواتير الاستأجار
Columns: ID int NOT NULL, CompanyID int, RptID int, CityID int, CityDescriptionEn nvarchar(510), CityDescriptionAr nvarchar(510), ProjectID int, ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), NumberOfVehicles int, TotalAmount decimal(18,6), TotalCityAmount decimal(18,6)

## FleetRentInvoicesTrans  (rows in demo: 0)
Screens: Rent Invoices Trans / 
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, VendID int, RentAgreementID int, ContractID int, ContractCode varchar(50), ContractDate datetime, SelectFlag bit, RentContractStatusID varchar(50), ContractStartDate datetime, ContractEndDate datetime, DescriptionEn varchar(255), DescriptionAr varchar(255), VehicleID int, VehicleStatusID varchar(50), OriginalPlateNo varchar(50), CurrentPlateNo varchar(50), DriverID int, DriverName varchar(250), OrgID int, ProjectID int, FromDate date, ToDate date, ActualDays int, OrginalAmount decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(50), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyOrginalAmount decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6)
Links: ContractID -> FleetRentContracts.ID; InvoiceID -> FleetRentInvoices.ID

## FleetRentInvoicesTransDetails  (rows in demo: 0)
Screens: Fleet Rent Invoices Trans Details / FleetRentInvoicesTransDetails
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, InvoiceTransID int, ContractID int, FromDate date, ToDate date, Amount decimal(18,6), AmountPerday decimal(18,6), ActualDays int, TotalAmount decimal(18,6), CurrencyID varchar(50), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyTotalAmount decimal(18,6)
Links: InvoiceID -> FleetRentInvoices.ID; InvoiceTransID -> FleetRentInvoicesTrans.ID

## FleetRentRequest  (rows in demo: 0, MasterTableFlag)
Screens: Rent Request / طلب الايجار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), RentRequestDate datetime, RentRequestStatusID varchar(50), ProjectID int, OrgID int, ApprovedVendorID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## FleetRentRequestTrans  (rows in demo: 0)
Screens: Rent Request Trans / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), VehicleSizeID int, FuelTypeID int, VehicleBrandID int, VehicleModelID int, VehicleColorID int, Qty int, RentRequestID int

## FleetRentRequestVendorVehicles  (rows in demo: 0)
Screens: Rent Request Vendor Vehicles / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), RentRequestVendorID int, VehicleSizeID int, FuelTypeID int, VehicleBrandID int, VehicleModelID int, VehicleColorID int, Qty int, RentPeriod int, PeriodTypeID varchar(50), Amount decimal(18,6), TotalAmount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), RentRequestID varchar(255)

## FleetRentRequestVendors  (rows in demo: 0)
Screens: Rent Request Vendors / 
Columns: ID int NOT NULL, CompanyID int, VendID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DelivaryPeriod varchar(50), RentRequestID int

## FleetReplacementReasons  (rows in demo: 0)
Screens: Fleet Replacement Reasons / اسباب تبديل الاسطول
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetRequestActionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Request Action Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## FleetRequestTypes  (rows in demo: 2, SetupTableFlag)
Screens: Fleet  Request Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetResponsibilityTypes  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Responsibility Type / انواع مسؤولية الاسطول
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetServiceStations  (rows in demo: 0)
Screens: Fleet Service Stations / محطات خدمة الاسطول
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendID int, FuelTypes varchar(50), Address nvarchar(500)

## FleetTransTypes  (rows in demo: 2, SetupTableFlag)
Screens: Fleet Trans Types / انواع حركات الاسطول
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int

## FleetTransactionStatus  (rows in demo: 7, SetupTableFlag)
Screens: Fleet Transaction Status / 
Columns: ID varchar(255) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color int

## FleetTransactions  (rows in demo: 0)
Screens: Transactions / الحركات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransactionDate datetime, TransactionStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleID int, VendID int, DriverID int, EmpID int, ActionTypeID varchar(50), TransactionTypeID varchar(50), ResponsibilityTypeID varchar(50), DeductionTypeID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, MistakePercentage decimal(18,3), AccidentRegistrar varchar(250), Country varchar(5), City int, Amount decimal(18,6) NOT NULL, CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), EmpTransID int, VendInvoiceNo varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## FleetTransactionsTypes  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Transactions Type / انواع حركات الاسطول
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetTransporterContractTrans  (rows in demo: 0)
Screens: Transporter Contract Trans / حركات عقود الناقل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransporterContractID int, TransporterVehicleID int, ProductID int, VehicleTypeID int, MainUOMID int, MainUOMQty decimal(18,6), Amount decimal(18,6), CurrencyID varchar(4), SiteID int, StoreID int, DelivaryAddress nvarchar(500), Note nvarchar(500)

## FleetTransporterContractTypes  (rows in demo: 1, SetupTableFlag)
Screens: Fleet Transporter Contract Types / انواع عقود الناقل
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetTransporterContracts  (rows in demo: 0)
Screens: Transporter Contracts / عقود الناقل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ContractDate datetime, ContractStatusID varchar(50), ContractTypeID varchar(50), TransporterID int, VendID int, VendContactID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ValidUntil datetime, DeliveryDate datetime, VendPostingProfileID int, PaymentTermID int, TaxGroupID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), PaymentAmount decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), BeneficiaryName nvarchar(500), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, CashierID int, CashBookID int, ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## FleetTransporterDrivers  (rows in demo: 0, MasterTableFlag)
Screens: Transporter Drivers / سائقي الناقل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DriverStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LicenseType varchar(50), LicenseNo varchar(50), LicenseStartDate datetime, LicenseEndDate datetime, CreatedUser int, CreatedDate datetime

## FleetTransporterStatus  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Transporter Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetTransporterTypes  (rows in demo: 1, SetupTableFlag)
Screens: Transporter Types / أنواع الناقلات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## FleetTransporterVehicles  (rows in demo: 0, MasterTableFlag)
Screens: Transporter Vehicles / مركبات الناقل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransporterID int, TransporterDriverID int, VehicleTypeID int, VehicleSizeID int, VehicleCategoryID int, VehicleStatusID varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), PlateNo varchar(50), VehicleBrandID int, VehicleModelID int, VehicleColorID int, LicenseNo varchar(50), LicenseStartDate datetime, LicenseEndDate datetime, InsurancePolicyNo varchar(50), InsuranceType varchar(50), InsuranceStartDate datetime, InsuranceEndDate datetime, ChassisNo varchar(50), Year int, CreatedUser int, CreatedDate datetime, Note varchar(250), VehicleID int

## FleetTransporters  (rows in demo: 0, MasterTableFlag)
Screens: Transporters / الناقلات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), TransporterStatusID varchar(50), TransporterTypeID int, VendID int, CreatedUser int, CreatedDate datetime
Links: TransporterTypeID -> FleetTransporterTypes.ID

## FleetUseTypes  (rows in demo: 2, SetupTableFlag)
Screens: Fleet Use Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetVehicleAccessories  (rows in demo: 0)
Screens: Fleet Vehicle Accessories / 
Columns: ID int NOT NULL, CompanyID int, AccessoryTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty int, VehicleID int, Note nvarchar(500)

## FleetVehicleAccessoriesTypes  (rows in demo: 3, SetupTableFlag)
Screens: Vehicle Accessories Types / انواع اكسسوارات المركبة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetVehicleBrands  (rows in demo: 6, SetupTableFlag)
Screens: Vehicle Brands / ماركة المركبات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetVehicleCategories  (rows in demo: 0, SetupTableFlag)
Screens: Vehicle Categories / فئات المركبات
Columns: ID int NOT NULL, CompanyID int, VehicleSizeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleNumberOfSeats int, Note nvarchar(500)

## FleetVehicleChickList  (rows in demo: 17, SetupTableFlag)
Screens: Vehicle Check List / عناصر فحص السيارة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetVehicleChickListTrans  (rows in demo: 0)
Screens: Vehicle Check List Trans / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Notes varchar(255), Good bit, Bad bit, VehicleID int, ClosingID int, ContractID int, ReceiveID int, DeliveryID int, TransactionID varchar(255)

## FleetVehicleColors  (rows in demo: 4, SetupTableFlag)
Screens: Vehicle Colors / الوان المركبات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetVehicleContractStatus  (rows in demo: 12, SetupTableFlag)
Screens: Fleet Vehicle Contract Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## FleetVehicleDeliveries  (rows in demo: 0)
Screens: Vehicle Deliveries / تسليم المركبات
Columns: ID int NOT NULL, CompanyID int, DeliveryStatusID varchar(50), DeliveryDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleID int, VehicleTypeID varchar(50), DriverID int, CountryID varchar(5), VehicleRequestID int, CityID int, ProjectID int, OrgID int, KMReading varchar(255), LastDriverID int, VehicleReceiveID int, CreatedUser int, CreatedDate datetime

## FleetVehicleMaintenanceSchedule  (rows in demo: 0, MasterTableFlag)
Screens: Vehicle Maintenance Schedule / جدول صيانة المركبات
Columns: ID int NOT NULL, CompanyID int, VehicleID int, MaintenanceDate datetime, MaintenanceType varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), OdometerID int, Value decimal(18,0)
Links: VehicleID -> FleetVehicles.ID

## FleetVehicleMaintenanceTypes  (rows in demo: 5, SetupTableFlag)
Screens: Maintenance Types / أنواع الصيانة
Columns: ID varchar(255) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## FleetVehicleManagementStatus  (rows in demo: 7, SetupTableFlag)
Screens: Fleet Vehicle Management Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note varchar(255)

## FleetVehicleModel  (rows in demo: 11, SetupTableFlag)
Screens: Vehicle Model / موديل المركبات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetVehicleReceive  (rows in demo: 0)
Screens: Vehicle Receive / استلام المركبات
Columns: ID int NOT NULL, CompanyID int, ReceiveStatusID varchar(50), ReceiveDate datetime, DescriptionEn varchar(255), DescriptionAr varchar(255), ReceiveReasonID varchar(50), VehicleID int, DriverID int, VehicleTypeID varchar(50), CountryID varchar(5), CityID int, KMReading varchar(255), LastDriverID int, VehicleRequestID varchar(255), VehicleDeliveryID int, CreatedUser int, CreatedDate datetime

## FleetVehicleRequest  (rows in demo: 0, MasterTableFlag)
Screens: Vehicle Request / طلب المركبات
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), RequestDate datetime, RequestStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(510), EmpID int, CountryID varchar(50), CityID int, ProjectID int, RequestTypeID varchar(50), VehicleSizeID int, UseTypeID varchar(50), Duration int, DurationTypeID varchar(50), ActionTypeID varchar(50), Reason int, AllowOverBudget bit, VehicleDeliveryID int, CreatedUser int, CreatedDate datetime, EmpCode varchar(255)

## FleetVehicleRequestStatus  (rows in demo: 6, SetupTableFlag)
Screens: Fleet Vehicle Request Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int

## FleetVehicleRpt  (rows in demo: 0)
Screens: Fleet Vehicle Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(250), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), LicensePeriodRangeID varchar(50), LicenseFromDate datetime, LicenseToDate datetime, InsurancePeriodRangeID varchar(50), InsuranceFromDate datetime, InsuranceToDate datetime, PeriodicInspectionPeriodRangeID varchar(50), PeriodicInspectionFromDate datetime, PeriodicInspectionToDate datetime, WeightCardPeriodRangeID varchar(50), WeightCardFromDate datetime, WeightCardToDate datetime, VehicleTypes varchar(250), VehicleTypeDescriptionEn nvarchar(-1), VehicleTypeDescriptionAr nvarchar(-1), VehicleModels varchar(250), VehicleModelsDescriptionEn nvarchar(-1), VehicleModelsDescriptionAr nvarchar(-1), VehicleBrands varchar(250), VehicleBrandDescriptionEn nvarchar(-1), VehicleBrandDescriptionAr nvarchar(-1), VehicleStatus varchar(250), VehicleStatusDescriptionEn nvarchar(-1), VehicleStatusDescriptionAr nvarchar(-1)

## FleetVehicleShipments  (rows in demo: 0)
Screens: Vehicle shipments / شحن المركبات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ShipmentDate datetime, ShipmentStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleID int, VendID int, FromCity int, ToCity int, FromCountry varchar(10), ToCountry varchar(10), Orgnaization int, Project int, Amount decimal(18,0), CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## FleetVehicleSizes  (rows in demo: 6, SetupTableFlag)
Screens: Fleet Vehicle Sizes / احجام المركبات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetVehicleStatus  (rows in demo: 9, SetupTableFlag)
Screens: Fleet Vehicle Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetVehicleStatusRpt  (rows in demo: 0)
Screens: Fleet Vehicle Status Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VehicleSizes varchar(250), VehicleSizesDescriptionEn nvarchar(-1), VehicleSizesDescriptionAr nvarchar(-1), VehicleModels varchar(250), VehicleModelsDescriptionEn nvarchar(-1), VehicleModelsDescriptionAr nvarchar(-1)

## FleetVehicleStatusTemp  (rows in demo: 0)
Screens: Vehicle Status / حالة المركبات
Columns: ID int NOT NULL, RptID int, CompanyID int, Date datetime, VehicleSizeID int, VehicleModelID int, TotalQty int, WaitingQty int, ConfirmedQty int, AvailableQty int, Indicator varbinary, CreatedUser int, CreatedDate datetime
Links: RptID -> FleetVehicleStatusRpt.ID

## FleetVehicleTemp  (rows in demo: 0)
Screens: Vehicle Inquiries / استعلام المركبات
Columns: ID int NOT NULL, RptID int, CompanyID int, VehicleCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleStatusID varchar(50), VehicleStatusDescriptionEn nvarchar(500), VehicleStatusDescriptionAr nvarchar(500), VehicleTypeID varchar(50), VehicleTypeDescriptionEn nvarchar(500), VehicleTypeDescriptionAr nvarchar(500), VehicleSizeID int, VehicleSizeDescriptionEn nvarchar(500), VehicleSizeDescriptionAr nvarchar(500), VehicleModelID int, VehicleModelDescriptionEn nvarchar(500), VehicleModelDescriptionAr nvarchar(500), VehicleBrandID int, VehicleBrandDescriptionEn nvarchar(500), VehicleBrandDescriptionAr nvarchar(500), VehicleColorID int, VehicleColorDescriptionEn nvarchar(500), VehicleColorDescriptionAr nvarchar(500), FAID int, FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), LastDriverID int, CurrentDriverID int, DriverDescriptionEn nvarchar(500), DriverDescriptionAr nvarchar(500), SerialNo varchar(50), PlateNo varchar(50), ChassisNo varchar(50), FuelTypeID int, FuelTypeDescriptionEn nvarchar(500), FuelTypeDescriptionAr nvarchar(500), LicenseNo varchar(50), LicenseStartDate datetime, LicenseEndDate datetime, InsurancePolicyNo varchar(50), InsuranceType varchar(50), InsuranceTypeDescriptionEn nvarchar(500), InsuranceTypeDescriptionAr nvarchar(500), InsuranceStartDate datetime, InsuranceEndDate datetime, PeriodicInspectionEndDate datetime, VehicleNumberOfSeats int, WeightCard nvarchar(100), WeightCardEndDate datetime, Year int
Links: RptID -> FleetVehicleRpt.ID

## FleetVehicleTypes  (rows in demo: 2, SetupTableFlag)
Screens: Vehicle Types / أنواع المركبات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100)

## FleetVehiclelogs  (rows in demo: 0)
Screens: Fleet Vehicle logs / 
Columns: ID int NOT NULL, CompanyID int, LogDate datetime, VehicleStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), VehicleID int, PlateNo varchar(50), ProjectID int, OrgID int, CurrentDriverID int, CurrentDriverCode varchar(50), LastDriverID int, LastDriverCode varchar(50), RentAgreementID int, DamagesCharges decimal(18,6), PenaltyAmount decimal(18,6), Amount decimal(18,6), CreatedUser int, CreatedDate datetime

## FleetVehicles  (rows in demo: 0, MasterTableFlag)
Screens: Vehicles / المركبات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VehicleStatusID varchar(50), VehicleTypeID varchar(50), VehicleSizeID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PlateNo varchar(50), FuelTypeID int, VehicleBrandID int, VehicleModelID int, VehicleColorID int, TrackingDevice varchar(255), LicenseNo varchar(50), LicenseStartDate datetime, LicenseEndDate datetime, InsuranceCompany int, InsurancePolicyNo varchar(50), InsuranceType varchar(50), InsuranceStartDate datetime, InsuranceEndDate datetime, PeriodicInspectionEndDate datetime, WeightCard nvarchar(100), WeightCardEndDate datetime, ChassisNo varchar(50), VendID int, OrgID int, ProjectID int, CurrentDriverID int, LastDriverID int, RentAgreementID int, RentAgreementTransID int, RentContractID int, CountryID varchar(5), CityID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## FleetViolationStatus  (rows in demo: 7, SetupTableFlag)
Screens: Fleet Violation Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr varchar(250), Color int

## FleetViolationTypes  (rows in demo: 3, SetupTableFlag)
Screens: Fleet Violation Types / انواع مخالفات الاسطول
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## FleetViolationWizard  (rows in demo: 0)
Screens: Fleet Violation Wizard / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ViolationDate datetime, ViolationStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ViolationTypeID int, ActionTypeID varchar(50), DeductionTypeID int, NetTotal decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotal decimal(18,6), LedgerVoucherID varchar(50), PostedUser int, PostedDate datetime, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## FleetViolationWizardImport  (rows in demo: 0)
Screens: Fleet Violation Wizard Import / 
Columns: ID int NOT NULL, CompanyID int, ViolationWizardID int, VehicleID int, PlateNo varchar(50), Amount decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)

## FleetViolations  (rows in demo: 0)
Screens: Fleet Violations / المخالفات; Fleet Violation Trans / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ViolationDate datetime, ViolationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleID int, DriverID int, ViolationTypeID int, ActionTypeID varchar(50), DeductionTypeID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, VendInvoiceNo varchar(50), CountryID varchar(5), CityID int, Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ViolationWizardID int, EmpTransID int, LedgerVoucherID varchar(50), PostedUser int, PostedDate datetime, CreatedUser int, CreatedDate datetime

## Procedures
FleetBookingRpt_Create
FleetBookingTrans_Create
FleetBookingVehicleDrivers_Create
FleetBookingVehicleDrivers_Fetch
FleetBookingVehicleDrivers_Fetch_old
FleetBookingVehicleDrivers_Open
FleetBookingVehicles_Create
FleetBookingVehicles_Fetch
FleetBookingVehicles_Open
FleetBooking_ClearTrans
FleetBooking_Confirm
FleetBooking_Create
FleetBooking_Invoice
FleetDriverRpt_Create
FleetDrivers_Create
FleetFuelIntakes_Create
FleetFuelIntakes_FinalApprove
FleetFuelIntakes_FirstApprove
FleetFuelIntakes_Reject
FleetIdleRentedVehiclesRpt_Create
FleetInvoiceReceipts_Create
FleetInvoiceReceipts_CreateVoucher
FleetInvoiceReceipts_FinalApprove
FleetInvoiceReceipts_Validate
FleetInvoiceTrans_Create
FleetInvoiceVehicleTransDetails_Create
FleetInvoices_Calculate
FleetInvoices_Clear
FleetInvoices_Create
FleetInvoices_Fetch
FleetInvoices_FinalApprove
FleetInvoices_FirstApprove
FleetInvoices_Reject
FleetInvoices_Validate
FleetPricingRateTemplates_Create
FleetPricingRates_Create
FleetPricingRates_FetchTemplate
FleetRentAgreementsVehicles_Create
FleetRentAgreements_Create
FleetRentAgreements_FinalApprove
FleetRentAgreements_FirstApprove
FleetRentAgreements_Revoke
FleetRentContractClosingRpt_Create
FleetRentContractClosing_Create
FleetRentContractClosing_CreateVoucher
FleetRentContractClosing_FinalApprove
FleetRentContractClosing_FirstApprove
FleetRentContractClosing_Reject
FleetRentContractClosing_ReturnBeginStep
FleetRentContractReplacement_Create
FleetRentContractReplacement_FinalApprove
FleetRentContractStatementRpt_Create
FleetRentContractlogs_CreateAutomatic
FleetRentContracts_Create
FleetRentContracts_FinalApprove
FleetRentInvoiceConfirmation_Clear
FleetRentInvoiceConfirmation_Create
FleetRentInvoiceConfirmation_Fetch
FleetRentInvoiceConfirmation_FinalApprove
FleetRentInvoiceConfirmation_FirstApprove
FleetRentInvoiceConfirmation_Reject
FleetRentInvoiceConfirmation_Return
FleetRentInvoicesDetailsRpt_Create
FleetRentInvoicesRpt_Create
FleetRentInvoicesTrans_Create
FleetRentInvoices_Clear
FleetRentInvoices_Create
FleetRentInvoices_CreateConfirmations
FleetRentInvoices_CreateVoucher
FleetRentInvoices_Fetch
FleetRentInvoices_Fetch_OLD
FleetRentInvoices_FinalApprove
FleetRentInvoices_FirstApprove
FleetRentInvoices_Reject
FleetRentInvoices_ReturnBeginStep
FleetRentRequestVendorVehicles_Create
FleetRentRequestVendors_Create
FleetRentRequest_Create
FleetRentRequest_FinalApprove
FleetTransactions_Create
FleetTransactions_CreateVoucher
FleetTransactions_FinalApprove
FleetTransactions_FirstApprove
FleetTransactions_Reject
FleetTransactions_ReturnBeginStep
FleetTransporterContractTrans_Create
FleetTransporterContracts_Active
FleetTransporterContracts_Create
FleetTransporterContracts_FinalApprove
FleetTransporterContracts_InActive
FleetVehicleDeliveries_Create
FleetVehicleDeliveries_FinalApprove
FleetVehicleDeliveries_Reject
FleetVehicleDeliveries_Return
FleetVehicleDeliveries_Revoke
FleetVehicleReceive_Create
FleetVehicleReceive_FinalApprove
FleetVehicleReceive_Reject
FleetVehicleReceive_Return
FleetVehicleReceive_Revoke
FleetVehicleRequest_Create
FleetVehicleRequest_FinalApprove
FleetVehicleRequest_FirstApprove
FleetVehicleRequest_Reject
FleetVehicleRequest_Return
FleetVehicleRpt_Create
FleetVehicleShipments_Create
FleetVehicleShipments_FinalApprove
FleetVehicleShipments_FirstApprove
FleetVehicleShipments_Reject
FleetVehicleStatusRpt_Create
FleetVehiclelogs_CreateAutomatic
FleetVehicles_Create
FleetViolationWizard_Clear
FleetViolationWizard_Create
FleetViolationWizard_FinalApprove
FleetViolationWizard_FirstApprove
FleetViolationWizard_Import
FleetViolationWizard_Reject
FleetViolations_Create
FleetViolations_CreateVoucher
FleetViolations_FinalApprove
FleetViolations_FirstApprove
FleetViolations_Reject
FleetViolations_ReturnBeginStep
