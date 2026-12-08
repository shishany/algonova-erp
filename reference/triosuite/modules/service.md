# Triosuite module: Service

Tables: 112 · procedures: 152

## ServiceAssetsJournalStatus  (rows in demo: 6, SetupTableFlag)
Screens: Service Assets Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceCheckListDetailTemplates  (rows in demo: 0)
Screens: Service Check List Template Deatails / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Note varchar(500), PeriodType varchar(255), ServiceCheckListID int, DateRequired bit, ValueRequired bit

## ServiceCheckListTemplates  (rows in demo: 7, SetupTableFlag)
Screens: Service Check List Templates / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Note varchar(500), CreatedUser int, CreatedDate datetime

## ServiceCheckListTrans  (rows in demo: 0)
Screens: Service Check List Trans / 
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, EquipmentID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), Notes nvarchar(510), Yes bit, No bit, PeriodTypeID varchar(50), ServiceCheckListTemplateID int, ServiceCheckListDetailsTemplateID int, ServiceJobOrderID int, CheckValue varchar(255), UOMID int, CheckDate datetime, NotApplicable bit

## ServiceClosing  (rows in demo: 0)
Screens: Service Closing / اغلاق الخدمات
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, Code varchar(50), VoucherDate datetime, ClosingStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TotalServiceAmount decimal(18,6), TotalInvoiceAmount decimal(18,6), TotalServiceCost decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), LedgerVoucherID varchar(50), Note nvarchar(3000), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## ServiceClosingStatus  (rows in demo: 4, SetupTableFlag)
Screens: Service Closing Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## ServiceContractDetails  (rows in demo: 0)
Screens: Service Contract Details / تفاصيل عقد الصيانه
Columns: ID int NOT NULL, CompanyID int, ServiceContractID int, ProductID int, EquipmentID int, DescriptionEn nvarchar(1000), DescriptionAr nvarchar(500), SerialNumber varchar(250), SN varchar(250), WarrantyMonthPeriod int, WarrantyEndDate datetime, SalesInvoiceID int, SalesInvoiceDate datetime, ReferenceTransID int
Links: ServiceContractID -> ServiceContracts.ID

## ServiceContractDetailsOdometer  (rows in demo: 0)
Screens: Service Contract Details Odometer / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, ServiceContractDetailsID int, EquipmentID int, OdometerTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CheckEveryValue decimal(18,6), ServiceTemplateID int, LastValue decimal(18,6), Note nvarchar(510)

## ServiceContractStatus  (rows in demo: 2, SetupTableFlag)
Screens: Service Contract Status / حالة عقود الصيانة
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## ServiceContracts  (rows in demo: 0, MasterTableFlag)
Screens: Service Contracts / عقود الخدمات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ContractStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ServiceContractDate datetime, CustID int, ProjectID int, Tel varchar(50), StartDate datetime, EndDate datetime, WarrantyTypeID int, MaterialDiscountPercentage decimal(18,6), ExpensesDiscountPercentage decimal(18,6), ResourceDiscountPercentage decimal(18,6), FixedAssetsDiscountPercentage decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## ServiceCustReceiptTrans  (rows in demo: 0)
Screens: ServiceCustReceiptTrans / 
Columns: ID int NOT NULL, CompanyID int, ServiceCustReceiptID int, CustID int, CustPostingProfileID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), Note nvarchar(500)
Links: CustPostingProfileID -> CustPostingProfiles.ID; ServiceCustReceiptID -> ServiceCustReceipts.ID

## ServiceCustReceiptTransDetails  (rows in demo: 0)
Screens: ServiceCustReceiptTransDetails / 
Columns: ID int NOT NULL, CompanyID int, ServiceCustReceiptID int, ServiceCustReceiptTransID int, CustID int, ServiceInvoiceID varchar(60), InvoiceDate datetime, InvoiceDueDate datetime, ServiceOrderID int, ServiceOrderDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), InvoiceAmount decimal(18,6), ServiceOrderAmount decimal(18,6), Settled decimal(18,6), PrePaymentPaid decimal(18,6), Remaining decimal(18,6), ReceiptAmount decimal(18,6), InvoiceExchangeRate decimal(18,6), MainCurrencyInvoiceAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), CurrentExchangeRate decimal(18,6), MainCurrencyCurrentReceiptAmount decimal(18,6), CustPostingProfileID int, ReferenceDocument varchar(50), ReferenceDate datetime, IsSettled bit
Links: CustPostingProfileID -> CustPostingProfiles.ID; ServiceCustReceiptTransID -> ServiceCustReceiptTrans.ID

## ServiceCustReceipts  (rows in demo: 0)
Screens: ServiceCustReceipts / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VoucherDate datetime, ReceiptStatusID varchar(50), TotalAmount decimal(18,6), MainCurrencyTotalAmount decimal(18,6), CurrencyID varchar(4), ReferenceDocument varchar(50), ReferenceDate datetime, CashierID int, CashBookID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## ServiceEquipmentGroupOdometers  (rows in demo: 0, SetupTableFlag)
Screens: ServiceEquipmentGroupOdometers / 
Columns: ID int NOT NULL, CompanyID int, EquipmentGroupID int, OdometerTypeID int, Note nvarchar(500)

## ServiceEquipmentGroupSchedule  (rows in demo: 0)
Screens: Service Equipment Group Schedule / 
Columns: ID int NOT NULL, CompanyID int, EquipmentGroupID int, ServiceTemplateID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OdometerTypeID int, CheckEveryOdometerValue decimal(18,6), PeriodTypeID varchar(50), CheckEveryPeriodValue int, Note nvarchar(500)

## ServiceEquipmentGroups  (rows in demo: 0, MasterTableFlag)
Screens: Service Equipment Groups / مجموعات معدات الصيانه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EquipmentTypeID varchar(50), EquipmentSeqID int, ServiceCheckListTemplateID int, Note nvarchar(500), ProcurementOfficer int, ProcurementManager int, Step1 int, Step2 int, Step3 int, Step4 int, Step5 int, PR1 int, PR2 int, PR3 int, MOSRef int, AbcRef int

## ServiceEquipmentIndicators  (rows in demo: 3, SetupTableFlag)
Screens: ServiceEquipmentIndicators / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## ServiceEquipmentLocations  (rows in demo: 0)
Screens: Service Equipment Locations / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceEquipmentLogs  (rows in demo: 0)
Screens: Equipment Logs / سجلات المعدات
Columns: ID int NOT NULL, CompanyID int, SystemLog bit, EquipmentID int, ServiceJobOrderID int, ServiceOrderID int, StatusID varchar(250), OdometerTypeID int, OdometerValue decimal(18,6), PeriodTypeID varchar(50), LogDate datetime, DescriptionEn varchar(250), DescriptionAr varchar(250), CreatedUser int, CreatedDate datetime

## ServiceEquipmentOdometerLogDetails  (rows in demo: 0)
Screens: Service Equipment Odometer Logs / 
Columns: ID int NOT NULL, CompanyID int, OdometerLogID int, EquipmentID int, FAID int, LogDate datetime, OdometerTypeID int, OdometerValue decimal(18,6), ProposalID int, ScheduleID int, Note nvarchar(500)
Links: OdometerLogID -> ServiceEquipmentOdometerLogs.ID

## ServiceEquipmentOdometerLogs  (rows in demo: 0)
Screens: Odometer Logs / سجل العدادات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LogDate datetime, LogStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EquipmentTypes varchar(250), EquipmentGroups varchar(250), Equipments varchar(250), FAs varchar(255), FAClassifications varchar(250), FAGroups varchar(250), FACategories varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## ServiceEquipmentOdometers  (rows in demo: 0, MasterTableFlag)
Screens: ServiceEquipmentOdometers / 
Columns: ID int NOT NULL, CompanyID int, EquipmentID int, OdometerTypeID int, Note nvarchar(500)

## ServiceEquipmentSchedule  (rows in demo: 0)
Screens: Equipment Schedule / جدولة المعده
Columns: ID int NOT NULL, CompanyID int, EquipmentID int, VehicleID int, FAID int, ServiceTemplateID int, ServiceCheckListTemplateID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OdometerTypeID int, CheckEveryOdometerValue decimal(18,6), LastOdometerValue decimal(18,6), NextOdometerValue decimal(18,6), PeriodTypeID varchar(50), NextServiceDate datetime, CheckEveryPeriodValue int, LastServiceDate datetime, DevImportTransID int, DevImportID int, Note nvarchar(500)

## ServiceEquipmentScheduleDetails  (rows in demo: 0)
Screens: Equipment Schedule Details / تفاصيل جدولة المعده
Columns: ID int NOT NULL, CompanyID int, EquipmentID int, EquipmentScheduleID int, ValueFrom decimal(18,6), ValueTo decimal(18,6), NextStep int, ServiceTemplateID int, Note nvarchar(500)
Links: EquipmentScheduleID -> ServiceEquipmentSchedule.ID

## ServiceEquipmentStatus  (rows in demo: 2, SetupTableFlag)
Screens: Service Equipment Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceEquipmentTypes  (rows in demo: 6, SetupTableFlag)
Screens: Service Equipment Types / انواع معدات الصيانه
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EquipmentSeqID int, Note nvarchar(510)

## ServiceEquipments  (rows in demo: 0, MasterTableFlag)
Screens: Service Equipments / معدات الصيانه
Columns: ID int NOT NULL, CompanyID int, ParentEquipmentID int, Code varchar(50), StatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EquipmentTypeID varchar(50), EquipmentGroupID int, ProductID int, CustID int, DealerCustID int, DealerInvoiceNo varchar(250), DealerInvoiceDate datetime, Barcode varchar(250), SN varchar(250), PeriodTypeID varchar(50), WarrantyPeriod decimal(18,0), WarrantyExpirationDate datetime, EquipmentLocationID int, Address nvarchar(500), ServiceContractID int, EquipmentIndicatorID varchar(50), ModelNumber varchar(255), EquipmentImage varbinary, SortField varchar(255), LastServiceDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## ServiceEquipmentsLogsStatus  (rows in demo: 0, SetupTableFlag)
Screens: ServiceEquipmentsLogsStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceExpenseJournalStatus  (rows in demo: 6, SetupTableFlag)
Screens: Service Expense Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceExpenseJournalTrans  (rows in demo: 0)
Screens: Service Expense Journal Trans / 
Columns: ID int NOT NULL, CompanyID int, ExpenseJournalID int, JobOrderExpenseTransID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), OriginalQty decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), CurrencyID varchar(4), CostPricePerUnit decimal(18,6), CostNetTotal decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), Note nvarchar(-1)
Links: ExpenseJournalID -> ServiceExpenseJournals.ID

## ServiceExpenseJournals  (rows in demo: 0, MasterTableFlag)
Screens: Expense Journals / دفتر المصاريف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ExpenseJournalDate datetime, ExpenseJournalStatusID varchar(50), ServiceOrderID int, ServiceJobOrderID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NetTotal decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: ServiceOrderID -> ServiceOrders.ID

## ServiceExpenseTypes  (rows in demo: 3, SetupTableFlag)
Screens: Service Expense Types / انواع المصاريف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), UnitCostPrice decimal(18,6), UnitSalesPrice decimal(18,6), LedgerAccountID int, CostLedgerAccountID int, ProductID int, TaxGroupID int

## ServiceFixedAssetsJournalTrans  (rows in demo: 0)
Screens: Service Fixed Assets Journal Trans / 
Columns: ID int NOT NULL, CompanyID int, AssetsJournalID int, JobOrderAssetsTransID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EstimatedHours int, ActualHours int, CurrencyID varchar(4), HourlyCostPrise decimal(18,6), CostNetTotal decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyHourlyCost decimal(18,6), MainCurrencyCostTotal decimal(18,6), Note nvarchar(-1)

## ServiceFixedAssetsJournals  (rows in demo: 0, MasterTableFlag)
Screens: Assets Journals / دفتر الاصول
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AssetsJournalDate datetime, AssetsJournalStatusID varchar(50), ServiceOrderID int, ServiceJobOrderID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TotalCostPrice decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## ServiceInvoiceAnalysisRpt  (rows in demo: 0, MasterTableFlag)
Screens: Service Sales Invoice Analysis - Branch / ملخص فاتورة مبيعات الصيانه - فروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), CustID int, SalesManID int, SiteID int, StoreID int, FromDate date, ToDate date

## ServiceInvoiceAnalysisTemp  (rows in demo: 0)
Screens: ServiceInvoiceAnalysisTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, Code varchar(50), ServiceInvoiceDate datetime, ServiceInvoiceStatusID varchar(50), CustID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTransTotal decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ServiceInvoiceDueDate datetime, SiteID int, SiteNameEn nvarchar(510), SiteNameAr nvarchar(510), StoreID int, StoreNameEn nvarchar(500), StoreNameAr nvarchar(500), SalesManID int, SalesManEn varchar(250), SalesManAr varchar(250), PaymentAmount decimal(18,6), Qty decimal(18,6), TotalAmount decimal(18,6), MainCurrencyTotalAmount decimal(18,6), ReturnAmount decimal(18,6), TotalCost decimal(18,6), Margin decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: RptID -> ServiceInvoiceAnalysisRpt.ID

## ServiceInvoiceReceipts  (rows in demo: 0)
Screens: Service Invoice Receipts / إيصالات فواتير الصيانة
Columns: ID int NOT NULL, CompanyID int, ServiceInvoiceID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CurrencyID varchar(4), ReceiptAmount decimal(18,6), DescriptionEn varchar(250), DescriptionAr nvarchar(500), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), Note nvarchar(500)
Links: ReceiptBankNameID -> BankNames.ID; ServiceInvoiceID -> ServiceInvoices.ID

## ServiceInvoiceStatus  (rows in demo: 11, SetupTableFlag)
Screens: ServiceInvoiceStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceInvoiceTrans  (rows in demo: 0)
Screens: Service Invoice Trans / حركات فاتورة الصيانه
Columns: ID int NOT NULL, CompanyID int, ServiceInvoiceID int, ServiceOrderID int, ServiceJobOrderID int, JobOrderTransID int, JobOrderExpenseTransID int, JobOrderResourceTransID int, JobOrderAssetsTransID int, CustID int, ProductID int, ExpenseTypeID int, ResourceID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UOMID int, Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), AdditionalDiscountPercentage decimal(18,6), WarrantyDiscountPercentage decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), InstallmentCount int, InstallmentFeePercentage decimal(18,4), InstallmentFeeAmount decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), DelivaryAddress nvarchar(500), InvoiceCustID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, ReferenceTableName varchar(50), ReferenceTableTransName varchar(250), CountingTypeID varchar(50), JobOrderTransTypeID varchar(50), Note nvarchar(500)
Links: ServiceInvoiceID -> ServiceInvoices.ID; ServiceOrderID -> ServiceOrders.ID

## ServiceInvoiceTransTotal  (rows in demo: 0)
Screens: Service Invoice Trans Total / مجموع حركات فاتورة الصيانه
Columns: ID int NOT NULL, CompanyID int, ServiceInvoiceID int, ServiceOrderID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), ServiceTotalAmount decimal(18,6), WarrantyAmount decimal(18,6), CustomerAmount decimal(18,6), PrePaymentAmount decimal(18,6), RemainingAmount decimal(18,6), NetCustomerAmount decimal(18,6)
Links: ServiceInvoiceID -> ServiceInvoices.ID

## ServiceInvoices  (rows in demo: 0)
Screens: Service Invoice / فاتورة الصيانة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ServiceInvoiceDate datetime, ServiceInvoiceStatusID varchar(50), ServiceOrderID int, CustID int, InvoiceCustID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), CustPostingProfileID int, PaymentTermID int, TaxGroupID int, TaxExemptionNumber varchar(50), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTransTotal decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), TotalStatisticalUnit decimal(18,6), ServiceInvoiceDueDate datetime, SiteID int, StoreID int, SalesManID int, ReceiptAmount decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CashierID int, CashBookID int, LedgerVoucherID varchar(50), MaxAdditionalDiscount float, OrgID int, ProjectID int, SalesDivisionID int, SalesCommisionProposalID int, CustInstallmentTypeID int, CustPO varchar(50), ReferenceTableName varchar(250), ReferenceTableTransName varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CustPostingProfileID -> CustPostingProfiles.ID; ServiceInvoiceStatusID -> ServiceInvoiceStatus.ID; ServiceOrderID -> ServiceOrders.ID

## ServiceJobOrderAssetsTrans  (rows in demo: 0)
Screens: Service Job Order Assets Trans / 
Columns: ID int NOT NULL, CompanyID int, ServiceJobOrderID int, ServiceOrderID int, SelectFlag bit, FAID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), TotalEstimatedHours decimal(18,2), TotalActualHours decimal(18,2), RemainingHours decimal(18,2), HourlySalesPrice decimal(18,6), HourlyCost decimal(18,6), CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), AdditionalDiscountTypeID int, AdditionalDiscount decimal(18,6), WarrantyDiscountPercentage decimal(18,6), TotalDiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ServiceTemplateID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## ServiceJobOrderExpenseTrans  (rows in demo: 0)
Screens: Service Job Order Expense Trans / 
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, ServiceJobOrderID int, SelectFlag bit, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), CostPricePerUnit decimal(18,6), SalesPricePerUnit decimal(18,6), NetTotalBeforeDiscount decimal(18,6), AdditionalDiscountTypeID int, AdditionalDiscount decimal(18,6), WarrantyDiscountPercentage decimal(18,6), TotalDiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), ServiceTemplateID int, Note nvarchar(-1)

## ServiceJobOrderResourceTrans  (rows in demo: 0)
Screens: Service Job Order Resource Trans / 
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, ServiceJobOrderID int, SelectFlag bit, ResourceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TotalEstimatedHours decimal(18,2), TotalActualHours decimal(18,2), RemainingHours decimal(18,2), HourlySalesPrice decimal(18,6), HourlyCost decimal(18,6), NetTotalBeforeDiscount decimal(18,6), AdditionalDiscountTypeID int, AdditionalDiscount decimal(18,6), WarrantyDiscountPercentage decimal(18,6), TotalDiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ServiceTemplateID int, Notes varchar(1500), Supervisor bit

## ServiceJobOrderStatus  (rows in demo: 5, SetupTableFlag)
Screens: Service Job Order Status / حالة كارت الصيانة
Columns: ID varchar(20) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceJobOrderSubcontractsTrans  (rows in demo: 0)
Screens: Service JobOrder Subcontracts Trans / 
Columns: ID int NOT NULL, CompanyID int, JoborderID int, ServiceOrderID int, DescriptionAr nvarchar(500), VendID int, DescriptionEn varchar(250), StartDate datetime, EndDate datetime, ContractAmount decimal(18,6), CurrencyID varchar(4), HourlyCostAmount decimal(18,6), TotalEstimatedHours decimal(18,2), TotalActualHours decimal(18,2), RemainingHours decimal(18,2), Note nvarchar(500), CreatedUser int, CreatedDate datetime

## ServiceJobOrderSubcontractsTransTerms  (rows in demo: 0)
Screens: ServiceJobOrderSubcontractsTransTerms / 
Columns: ID int NOT NULL, CompanyID int, ServiceID int, JobOrderID int, JoborderSubcontractID int, DeliveryStatusID varchar(50), Seq int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DeliveryDate datetime, Amount decimal(18,6), DeliveryID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## ServiceJobOrderTrans  (rows in demo: 0)
Screens: Service Job Order Transactions / حركات كارت الصيانة
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, ServiceJobOrderID int, SelectFlag bit, ServiceTransDate date, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UOMID int, IsManufacturerDefect bit, SiteID int, StoreID int, AvailableQty decimal(18,6), Qty decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), CostPricePerUnit decimal(18,6), SalesPricePerUnit decimal(18,6), NetTotalBeforeDiscount decimal(18,6), AdditionalDiscountTypeID int, AdditionalDiscount decimal(18,6), WarrantyDiscountPercentage decimal(18,6), TotalDiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), ServiceTemplateID int, ServiceInvoiceID int, InvoicedAmount decimal(18,6), WarrantyDaysPeriod int, AvgSalesQty decimal(18,6), Note nvarchar(3000)
Links: ServiceJobOrderID -> ServiceJobOrders.ID

## ServiceJobOrderTransStatus  (rows in demo: 3, SetupTableFlag)
Screens: ServiceJobOrderTransStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Seq int, Note text

## ServiceJobOrderTransTypes  (rows in demo: 2, SetupTableFlag)
Screens: ServiceJobOrderTransTypes / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note text

## ServiceJobOrders  (rows in demo: 0)
Screens: Job Orders / كروت صيانة
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, ServiceTemplateID int, EquipmentID int, CustID int, DescriptionEn nvarchar(3000), DescriptionAr nvarchar(500), ServiceJobOrderStatusID varchar(50), StartDateTime datetime, EndDateTime datetime, PeriodTypeID varchar(50), ServiceCheckListTemplateID int, SiteID int, StoreID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes varchar(1500), EquipmentOdometerValue varchar(255), EquipmentOdometerTypeID int, EquipmentScheduleID int, FAID int
Links: ServiceTemplateID -> ServiceTemplates.ID; ServiceOrderID -> ServiceOrders.ID

## ServiceLocationTypes  (rows in demo: 2, SetupTableFlag)
Screens: Service Location Types / انواع مواقع الخدمات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ServiceMaterialJournalReturnStatus  (rows in demo: 6, SetupTableFlag)
Screens: Service Material Journal ReturnStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceMaterialJournalReturnTrans  (rows in demo: 0)
Screens: Service Material Journal Return Trans / 
Columns: ID int NOT NULL, CompanyID int, MaterialJournalReturnID int, MaterialJournalID int, MaterialJournalTransID int, JobOrderTransID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OriginalQty decimal(18,6), ReturnedQty decimal(18,6), RemainingQty decimal(18,6), Qty decimal(18,6), UOMID int, CostPricePerUnit decimal(18,6), CostNetTotal decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)

## ServiceMaterialJournalReturns  (rows in demo: 0, MasterTableFlag)
Screens: Material Journal Returns / دفتر ارجاع مواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), MaterialJournalReturnDate datetime, MaterialJournalReturnStatusID varchar(50), ServiceOrderID int, ServiceJobOrderID int, MaterialJournalID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), SiteID int, StoreID int, NetTotal decimal(18,6), DelivaryAddress nvarchar(500), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## ServiceMaterialJournalStatus  (rows in demo: 6, SetupTableFlag)
Screens: Service Material Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceMaterialJournalTrans  (rows in demo: 0)
Screens: Service Material Journal Trans / حركات دفتر مواد الخدمة
Columns: ID int NOT NULL, CompanyID int, MaterialJournalID int, JobOrderTransID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, CostPricePerUnit decimal(18,6), CostNetTotal decimal(18,6), ServiceItemQty decimal(18,6), ConsumedQty decimal(18,6), ReturnedQty decimal(18,6), RemainingQty decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: MaterialJournalID -> ServiceMaterialJournals.ID

## ServiceMaterialJournals  (rows in demo: 0)
Screens: Material Journal / دفتر مواد الخدمة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), MaterialJournalDate datetime, MaterialJournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ServiceOrderID int, ServiceJobOrderID int, CurrencyID varchar(4), NetTotal decimal(18,6), SiteID int, StoreID int, DelivaryAddress nvarchar(500), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ServiceOrderID -> ServiceOrders.ID

## ServiceMaterialTransferRpt  (rows in demo: 0, MasterTableFlag)
Screens: Service Material Transfer Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), UntilDate datetime, ConsiderDetach bit

## ServiceMaterialTransferTemp  (rows in demo: 0)
Screens: Service Material Transfer / نقل المواد
Columns: ID int NOT NULL, CompanyID int, RptID int, Indicator varbinary, ProductID int, MaterialQTY decimal(18,6), DetachQTY decimal(18,6), AvailableQTY decimal(18,6), QTYDeviation decimal(18,6)

## ServiceOdometerTypes  (rows in demo: 6, SetupTableFlag)
Screens: Service Odometer Types / انواع العدادات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## ServiceOrderDetachSpareParts  (rows in demo: 0)
Screens: Detach Spare Parts / فصل قطع الغيار
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DetachedSpareStatusID varchar(50), TotalSparsAmount decimal(18,6), SiteID int, StoreID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## ServiceOrderDetachSparePartsReturn  (rows in demo: 0)
Screens: Detach Spare Parts Return / ارجاع قطع الغيار المنفصله
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, ServiceOrderDetachedID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DetachedSpareReturnStatusID varchar(50), TotalSparsReturnAmount decimal(18,6), SiteID int, StoreID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## ServiceOrderDetachSparePartsStatus  (rows in demo: 4, SetupTableFlag)
Screens: Service Order Detach Spare Parts Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ServiceOrderDetachedSparePartsReturnTrans  (rows in demo: 0)
Screens: Detach Spare Parts Trans Return / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, ServiceOrderDetachedID int, ServiceOrderDetachedReturnedID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), OriginalQty decimal(18,6), ReturnedQty decimal(18,6), RemainingQty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), UOMID int

## ServiceOrderDetachedSparePartsTrans  (rows in demo: 0)
Screens: Detach Spare Parts Trans / حركات فصل قطع الغيار
Columns: ID int NOT NULL, CompanyID int, ServiceOrderDetachedID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), ReturnedQty decimal(18,6), RemainingQty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), UOMID int, ReturnedID int
Links: ServiceOrderDetachedID -> ServiceOrderDetachSpareParts.ID

## ServiceOrderLogs  (rows in demo: 0)
Screens: Service Order Status Log / سجل حاله طلب الخدمة
Columns: ID int NOT NULL, CompanyID int, SystemLog bit, ServiceOrderID int, ServiceJobOrderID int, StatusID varchar(250), ActivityTypeID varchar(50), ActivityDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(3000), CreatedUser int, CreatedDate datetime
Links: ServiceOrderID -> ServiceOrders.ID

## ServiceOrderMMTStatusRpt  (rows in demo: 0)
Screens: ServiceOrderMMTStatusRpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EquipmentGroups varchar(250), EquipmentGroupsDescriptionEn nvarchar(-1), EquipmentGroupsDescriptionAr nvarchar(-1)

## ServiceOrderMMTStatusTemp  (rows in demo: 0)
Screens: ServiceOrderMMTStatusTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EquipmentGroupID int, EquipmentGroupDescriptionEn nvarchar(500), EquipmentGroupDescriptionAr nvarchar(500), StartedQty int, CreatedQty int, DeliveredQty int, CompletedQty int, ClosedQty int

## ServiceOrderMachineAccessories  (rows in demo: 0)
Screens: Service Order Machine Accessories / اكسسوارات آلة طلب الصيانه
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, ProductID int, Qty decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccessoryStatusID int, Notes varchar(500)
Links: ServiceOrderID -> ServiceOrders.ID

## ServiceOrderMachineAccessoryStatus  (rows in demo: 6, SetupTableFlag)
Screens: Service Machine Accessory Status / حاله اكسسوارات آلة الصيانه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Notes varchar(1500)

## ServiceOrderOdometer  (rows in demo: 0)
Screens: Service Order Odometer / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, ServiceTemplateID int, ServiceOrderID int, EquipmentID int, OdometerTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CheckEveryValue decimal(18,6), LastValue decimal(18,6), Note nvarchar(510)

## ServiceOrderRefTypes  (rows in demo: 0, SetupTableFlag)
Screens: Service Order Ref Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Seq int

## ServiceOrderRpt  (rows in demo: 0, MasterTableFlag)
Screens: Service Orders Summary  Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EquipmentTypeID varchar(50), Equipments varchar(250), EquipmentsDescriptionEn varchar(-1), EquipmentsDescriptionAr varchar(-1), Products varchar(250), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), ServiceOrders varchar(250), ServiceOrdersDescriptionEn varchar(-1), ServiceOrdersDescriptionAr nvarchar(-1), ServiceJobOrders varchar(250), ServiceJobOrdersDescriptionEn varchar(-1), ServiceJobOrdersDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1)

## ServiceOrderStatus  (rows in demo: 11, SetupTableFlag)
Screens: Service Order Status / حالة طلب الخدمة
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceOrderStatusRpt  (rows in demo: 0)
Screens: Service Order Status Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EquipmentGroups varchar(250), EquipmentGroupsDescriptionEn nvarchar(-1), EquipmentGroupsDescriptionAr nvarchar(-1)

## ServiceOrderStatusTemp  (rows in demo: 0)
Screens: Service Order Status / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EquipmentGroupID int, EquipmentGroupDescriptionEn nvarchar(500), EquipmentGroupDescriptionAr nvarchar(500), StartedQty int, CreatedQty int, DeliveredQty int, CompletedQty int, ClosedQty int

## ServiceOrderTechnicianReport  (rows in demo: 0)
Screens: Service OrderTechnician Report / 
Columns: ID int NOT NULL, CompanyID int, ServiceOrderID int, CustomerComplain nvarchar(3000), CauseOfFailure nvarchar(3000), CorrectionDone nvarchar(3000), Recommendations nvarchar(3000), CreatedUser int, CreatedDate datetime

## ServiceOrderTemp  (rows in demo: 0)
Screens: Service Orders Summary / ملخص اوامر الخدمات
Columns: ID int NOT NULL, CompanyID int, RptID int, ServiceOrderID int, ServiceOrderDescriptionEn nvarchar(500), ServiceOrderDescriptionAr nvarchar(500), ServiceContractID int, ServiceContractDescriptionEn nvarchar(500), ServiceContractDescriptionAr nvarchar(500), EquipmentID int, EquipmentDescriptionEn nvarchar(500), EquipmentDescriptionAr nvarchar(500), ServiceJobOrderID int, ServiceJobOrderDescriptionEn varchar(-1), ServiceJobOrderDescriptionAr nvarchar(-1), MaterialCost decimal(18,6), ExpenseCost decimal(18,6), ResourceCost decimal(18,6), AssetsCost decimal(18,0), TotalServiceCost decimal(18,6)
Links: RptID -> ServiceOrderRpt.ID

## ServiceOrderTransSummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Service Orders Trans Summary Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EquipmentTypeID varchar(50), Equipments varchar(250), EquipmentsDescriptionEn varchar(-1), EquipmentsDescriptionAr varchar(-1), Products varchar(250), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), ServiceOrders varchar(250), ServiceOrdersDescriptionEn varchar(-1), ServiceOrdersDescriptionAr nvarchar(-1), ServiceJobOrders varchar(250), ServiceJobOrdersDescriptionEn varchar(-1), ServiceJobOrdersDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1)

## ServiceOrderTransSummaryTemp  (rows in demo: 0)
Screens: Service Orders Trans Summary / ملخص حركات امر الخدمه
Columns: ID int NOT NULL, CompanyID int, RptID int, ServiceOrderID int, ServiceOrderDescriptionEn nvarchar(500), ServiceOrderDescriptionAr nvarchar(500), ServiceContractID int, ServiceContractDescriptionEn nvarchar(500), ServiceContractDescriptionAr nvarchar(500), EquipmentID int, EquipmentDescriptionEn nvarchar(500), EquipmentDescriptionAr nvarchar(500), ServiceJobOrderID int, ServiceJobOrderDescriptionEn varchar(-1), ServiceJobOrderDescriptionAr nvarchar(-1), ReferenceType varchar(250), ReferenceID int, ReferenceDescriptionEn nvarchar(500), ReferenceDescriptionAr nvarchar(500), UOMID int, Qty decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), CostAmount decimal(18,6), SalesAmount decimal(18,6), NetTotal decimal(18,6)

## ServiceOrderTypes  (rows in demo: 4, SetupTableFlag)
Screens: Service Order Types / انواع طلبات الخدمات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(3000)

## ServiceOrders  (rows in demo: 0)
Screens: Service Orders / طلب الخدمة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ServiceOrderDate datetime, ServiceOrderStatusID varchar(50), ServiceOrderTypeID varchar(50), ServiceContractID int, ProductID int, SerialNumber varchar(250), EquipmentID int, EquipmentOdometerValue decimal(18,6), EquipmentOdometerTypeID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ServicePriorityID int, Qty decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), CustomerAmount decimal(18,6), WarrantyAmount decimal(18,6), ManufacturerDefectAmount decimal(18,6), ServiceLocationTypeID varchar(50), ServiceLocation varchar(255), SiteID int, StoreID int, CustomerTelephone varchar(50), TaxGroupID int, CancelReasonID int, CancelReasonNote nvarchar(3000), PeriodTypeID varchar(50), ServiceCheckListTemplateID int, ServiceOrderRefTypeID varchar(50), ReferenceID int, Note nvarchar(3000), TicketID int, EquipmentScheduleID varchar(255), FAID int, ProposalID int, ProposalTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: ServiceContractID -> ServiceContracts.ID; ServiceOrderTypeID -> ServiceOrderTypes.ID; ServicePriorityID -> ServicePriorities.ID

## ServiceOrdersCancelationReasons  (rows in demo: 0, MasterTableFlag)
Screens: Service Orders Cancelation Reasons / اسباب الغاء  طلب الخدمه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(3000)

## ServiceParameters  (rows in demo: 1, SetupTableFlag)
Screens: Service Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, ServiceEquipmentSeqID int, ServiceContractSeqID int, ServiceOrderSeqID int, ServiceProposalSeqID int, ServiceInvoiceSeqID int, ServiceMaterialJournalSeqID int, ServiceMaterialJN int, ServiceMaterialJournalReturnSeqID int, ServiceMaterialJournalReturnJN int, ServiceExpenseJournalSeqID int, ServiceExpenseJN int, ServiceResourceJournalSeqID int, ServiceResourceJN int, ServiceClosingSeqID int, ServiceClosingJN int, WIPServiceLedgerAccount int, ServiceWarrantyAccountID int, ResourceTaxGroupID int, AssetsTaxGroupID int, ExpenseTaxGroupID int, ProductTaxGroupID int, ServiceAssetsJN int, ServiceAssetsJournalSeqID int, ServiceLogSeqID int, ServiceTicketSeqID int, ClenderBased bit

## ServicePaymentTermsTrans  (rows in demo: 0)
Screens: ServicePaymentTermsTrans / 
Columns: ID int NOT NULL, CompanyID int, SalesOrderID int, ServiceInvoiceID int, PaymentTermID int, DueDate datetime, Percentage decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), CreatedBy int, CreatedDate datetime, Note nvarchar(-1)
Links: ServiceInvoiceID -> ServiceInvoices.ID

## ServicePostingProfiles  (rows in demo: 5, SetupTableFlag)
Screens: Service Posting Profiles / ملفات الترحيل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ServiceOrderTypeID varchar(50), EquipmentTypeID varchar(50), WIPAccountMaterial int, WIPAccountExpenses int, WIPAccountFixedAssets int, WIPAccountResources int, CostAccountID int, SalesAccountID int, DetachAccountID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## ServicePriorities  (rows in demo: 4, SetupTableFlag)
Screens: Service Priorities / درجة الأهمية للخدمة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DuePeriodTypeID varchar(50), DuePeriodValue int, Note nvarchar(500)

## ServiceProposalStatus  (rows in demo: 6, SetupTableFlag)
Screens: Service Proposal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceProposalTrans  (rows in demo: 0)
Screens: Service Proposal Trans / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, ProposalID int, EquipmentID int, EquipmentScheduleID int, EquipmentGroupID int, FAID int, FAGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OdometerTypeID int, OdometerValue decimal(18,6), ServiceOrderID int, LogID int, PeriodTypeID varchar(50), Note nvarchar(3000)

## ServiceProposals  (rows in demo: 0, MasterTableFlag)
Screens: Service Proposals / اقتراح الخدمة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProposalDate datetime, ProposalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EquipmentTypes varchar(250), EquipmentGroups varchar(250), Equipments varchar(250), FAs varchar(255), FAClassifications varchar(250), FAGroups varchar(250), FACategories varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000), SelectAll bit, UnSelectAll bit, OneServiceOrderPerEquipment bit

## ServiceResourceJournalStatus  (rows in demo: 6, SetupTableFlag)
Screens: Service Resource Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceResourceJournalTrans  (rows in demo: 0)
Screens: Service Resource Journal Trans / 
Columns: ID int NOT NULL, CompanyID int, ResourceJournalID int, JobOrderResourceTransID int, ResourceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EstimatedHours int, ActualHours int, CurrencyID varchar(4), HourlyCostPrice decimal(18,6), CostNetTotal decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyHourlyCost decimal(18,6), MainCurrencyCostTotal decimal(18,6), Note nvarchar(-1)

## ServiceResourceJournals  (rows in demo: 0, MasterTableFlag)
Screens: Resource Journals / دفترالموارد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ResourceJournalDate datetime, ResourceJournalStatusID varchar(50), ServiceOrderID int, ServiceJobOrderID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TotalCostPrice decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## ServiceResources  (rows in demo: 0)
Screens: Service Resourses / الموارد
Columns: ID int NOT NULL, CompanyID int, ResourceID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), HourlyCostPrice decimal(18,6), HourlySalesPrice decimal(18,6), TaxGroupID int, LedgerAccountID int, WIPAccountID int

## ServiceScheduleTypes  (rows in demo: 2, SetupTableFlag)
Screens: Service Schedule Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## ServiceSubcontractsDeliveries  (rows in demo: 0)
Screens: Subcontract Deliveries / تسليم عقود الفرعيه
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), joborderID int, ServiceSubcontractID int, ServiceSubcontractTermID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DeliveryStatusID varchar(50), DeliveryDate datetime, Amount decimal(18,6), LedgerVoucherID varchar(50), Note nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## ServiceSubcontractsDeliveryStatus  (rows in demo: 0, SetupTableFlag)
Screens: ServiceSubcontractsDeliveryStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## ServiceSubcontractsTerms  (rows in demo: 0)
Screens: Project Subcontract Terms / 
Columns: ID int NOT NULL, CompanyID int, joborderID int, ServiceSubcontractID int, DeliveryStatusID varchar(50), Seq int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DeliveryDate datetime, Amount decimal(18,6), DeliveryID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## ServiceTechnician  (rows in demo: 0, MasterTableFlag)
Screens: ServiceTechnician / 
Columns: ID int NOT NULL, CompanyID int, UserID int, SiteID int, StoreID int, Active bit

## ServiceTemplateExpenses  (rows in demo: 0)
Screens: Service Template Expenses / 
Columns: ID int NOT NULL, CompanyID int, ServiceTemplateID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,0), UnitCost decimal(18,6), SalesPrice decimal(18,6)

## ServiceTemplateFixedAssets  (rows in demo: 0)
Screens: Service Template Assets / 
Columns: ID int NOT NULL, CompanyID int, ServiceTemplateID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TotalEstimatedHours decimal(18,6), HourlySalesPrice decimal(18,6), HourlyCost decimal(18,6)

## ServiceTemplateProductLines  (rows in demo: 0)
Screens: Service Template Lines / خطوط نمط الخدمة
Columns: ID int NOT NULL, CompanyID int, ServiceTemplateID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,0), UOMID int, UnitCost decimal(18,6), SalesPrice decimal(18,6)
Links: ServiceTemplateID -> ServiceTemplates.ID

## ServiceTemplateProducts  (rows in demo: 0)
Screens: Service Template Products / منتجات نمط الخدمة
Columns: ID int NOT NULL, CompanyID int, ServiceTemplateID int, ProductID int, ProductCode varchar(50)
Links: ServiceTemplateID -> ServiceTemplates.ID

## ServiceTemplateResources  (rows in demo: 0)
Screens: Service Template Resources / 
Columns: ID int NOT NULL, CompanyID int, ServiceTemplateID int, ResourceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TotalEstimatedHours decimal(18,6), HourlySalesPrice decimal(18,6), HourlyCost decimal(18,6)

## ServiceTemplates  (rows in demo: 0)
Screens: Service Template / نمط الخدمة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Active bit, AllProducts bit, EstimatedTime int, EstimatedTimeType varchar(50)
Links: ID -> ServiceTemplates.ID

## ServiceTicketActionTypes  (rows in demo: 2, SetupTableFlag)
Screens: ServiceTicketActionTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## ServiceTicketTypes  (rows in demo: 4, SetupTableFlag)
Screens: Ticket Type / انواع التذاكر
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## ServiceTickets  (rows in demo: 0)
Screens: Service Tickets / تذاكر الخدمات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TicketDate datetime, EquipmentTypeID varchar(50), EquipmentCode varchar(50), EquipmentID int, SN varchar(250), CustID int, ProductID int, ServiceContractID int, TicketStatusID varchar(50), TicketTypeID int, TicketSourceID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ServicePriorityID int, DueDate datetime, EstimatedHours decimal(18,2), AssignedToOrgID int, AssignedToUserGroupID int, AssignedToUserID int, Note varchar(-1), ActionTypeID varchar(50), ActionNote varchar(-1), CreatedUser int, CreatedDate datetime, PostedDate datetime, PostedUser int, EquipmentGroupID int
Links: ServicePriorityID -> ServicePriorities.ID

## ServiceTicketsStatus  (rows in demo: 5, SetupTableFlag)
Screens: Service Tickets Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ServiceWarrantyTypes  (rows in demo: 1, SetupTableFlag)
Screens: Service Warranty Types / انواع الكفاله
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), MaterialDiscountPercentage decimal(18,6), ExpensesDiscountPercentage decimal(18,6), ResourceDiscountPercentage decimal(18,6), FixedAssetsDiscountPercentage decimal(18,6), LedgerAccountID int, Note nvarchar(3000)

## ServicesMaping  (rows in demo: 0, MasterTableFlag)
Screens: ServicesMaping / 
Columns: ID int NOT NULL, IFSServiceID int, TRIOServiceID int, Description nvarchar(1000)

## Procedures
ServiceCheckListTemplates_UpdateServiceOrders
ServiceCheckListTrans_Create
ServiceClosing_Create
ServiceClosing_Delete
ServiceClosing_FinalApprove
ServiceClosing_FirstApprove
ServiceClosing_Reject
ServiceClosing_Validate
ServiceContracts_Create
ServiceContracts_CreateAutomatic
ServiceContracts_Delete
ServiceContracts_FetchInvoice
ServiceContracts_FinalApprove
ServiceContracts_FirstApprove
ServiceContracts_Reject
ServiceContracts_Validate
ServiceEquipmentLogs_CreateAutomatic
ServiceEquipmentOdometerLogs_Clear
ServiceEquipmentOdometerLogs_Create
ServiceEquipmentOdometerLogs_Fetch
ServiceEquipmentOdometerLogs_FinalApprove
ServiceEquipmentOdometerLogs_Import
ServiceEquipmentOdometerLogs_Reject
ServiceEquipments_Create
ServiceEquipments_CreateAutomatic
ServiceEquipments_DefaultSchedule
ServiceExpenseJournalTrans_Create
ServiceExpenseJournals_Clear
ServiceExpenseJournals_Create
ServiceExpenseJournals_Delete
ServiceExpenseJournals_Fetch
ServiceExpenseJournals_FinalApprove
ServiceExpenseJournals_FirstApprove
ServiceExpenseJournals_Reject
ServiceExpenseJournals_Return
ServiceExpenseJournals_ReturnBeginStep
ServiceExpenseJournals_ReturnLastStep
ServiceExpenseJournals_Validate
ServiceFixedAssetsJournals_Clear
ServiceFixedAssetsJournals_Create
ServiceFixedAssetsJournals_Fetch
ServiceFixedAssetsJournals_FinalApprove
ServiceFixedAssetsJournals_Reject
ServiceInvoiceAnalysisRpt_Create
ServiceInvoiceDirectTrans_Create
ServiceInvoiceReceipts_Create
ServiceInvoiceReceipts_FinalApprove
ServiceInvoiceReceipts_Validate
ServiceInvoicesDirect_Clear
ServiceInvoicesDirect_Create
ServiceInvoicesDirect_Fetch
ServiceInvoicesDirect_FinalApprove
ServiceInvoicesDirect_FinalApprove_Backup
ServiceInvoicesDirect_FirstApprove
ServiceInvoicesDirect_Reject
ServiceInvoicesDirect_Return
ServiceInvoicesDirect_Reverse
ServiceInvoicesDirect_Validate
ServiceInvoices_Installments
ServiceInvoices_UpdateAdvanceReceipt
ServiceJobOrderAssetsTrans_Create
ServiceJobOrderExpenseTrans_Create
ServiceJobOrderResourceTrans_Create
ServiceJobOrderTrans_Create
ServiceJobOrderTrans_Delete
ServiceJobOrder_Cancel
ServiceJobOrder_Clear
ServiceJobOrder_Create
ServiceJobOrder_Create_Backup
ServiceJobOrder_End
ServiceJobOrder_Fetch
ServiceJobOrder_FinalApprove
ServiceJobOrder_Start
ServiceMaterialJournalReturnTrans_Create
ServiceMaterialJournalReturns_Clear
ServiceMaterialJournalReturns_Create
ServiceMaterialJournalReturns_Delete
ServiceMaterialJournalReturns_Fetch
ServiceMaterialJournalReturns_FinalApprove
ServiceMaterialJournalReturns_FirstApprove
ServiceMaterialJournalReturns_Reject
ServiceMaterialJournalReturns_Validate
ServiceMaterialJournalTrans_Create
ServiceMaterialJournal_Clear
ServiceMaterialJournal_Create
ServiceMaterialJournal_CreateAutomatic
ServiceMaterialJournal_Delete
ServiceMaterialJournal_Fetch
ServiceMaterialJournal_FinalApprove
ServiceMaterialJournal_FirstApprove
ServiceMaterialJournal_Reject
ServiceMaterialJournal_Return
ServiceMaterialJournal_ReturnBeginStep
ServiceMaterialJournal_ReturnLastStep
ServiceMaterialJournal_Validate
ServiceMaterialTransferRpt_Create
ServiceOrderDetachSparePartsReturn_Clear
ServiceOrderDetachSparePartsReturn_Create
ServiceOrderDetachSparePartsReturn_Fetch
ServiceOrderDetachSparePartsReturn_FinalApprove
ServiceOrderDetachSparePartsReturn_FinalApprove_Backup
ServiceOrderDetachSpareParts_Create
ServiceOrderDetachSpareParts_FinalApprove
ServiceOrderDetachSpareParts_FinalApprove_Backup
ServiceOrderLogs_Create
ServiceOrderMMTStatusRpt_Create
ServiceOrderStatusRpt_Create
ServiceOrderSummaryRpt_Create
ServiceOrderTransSummaryRpt_Create
ServiceOrders_Cancel
ServiceOrders_ClearCheckList
ServiceOrders_Complete
ServiceOrders_Create
ServiceOrders_CustomerApproved
ServiceOrders_Delivered
ServiceOrders_Estimate
ServiceOrders_FetchCheckList
ServiceOrders_FinalApprove
ServiceOrders_FirstApprove
ServiceOrders_Reject
ServiceOrders_Released
ServiceOrders_Return
ServiceOrders_Return_Backup
ServiceOrders_Revoke
ServiceOrders_SendEstimationToCustomer
ServiceOrders_Start
ServiceOrders_WaitingSpareParts
ServicePaymentTermsTrans_CreatAutomatic
ServiceProposal_CheckDuplicate
ServiceProposal_Clear
ServiceProposal_Create
ServiceProposal_DeleteDuplicate
ServiceProposal_Fetch
ServiceProposal_FinalApprove
ServiceProposal_FinalApprove_Backup
ServiceProposal_Reject
ServiceResourceJournalTrans_Create
ServiceResourceJournals_Clear
ServiceResourceJournals_Create
ServiceResourceJournals_Delete
ServiceResourceJournals_Fetch
ServiceResourceJournals_FinalApprove
ServiceResourceJournals_FirstApprove
ServiceResourceJournals_Reject
ServiceResourceJournals_Validate
ServiceTemplate_UpdateProductID
ServiceTickets_Create
ServiceTickets_FinalApprove
ServiceTickets_FirstApprove
ServiceTickets_Reject
ServiceTickets_Return
ServiceTickets_Revoke
