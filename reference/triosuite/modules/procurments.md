# Triosuite module: Procurments

Tables: 105 · procedures: 240

## PurchaseAcknowledge  (rows in demo: 0)
Screens: Purchase Acknowledge / اعتماد الشراء
Columns: ID int NOT NULL, CompanyID int, PurchaseAcknowledgeStatusID varchar(50), CRPONo varchar(50), ContractNo varchar(50), Contractor varchar(50), TransactionDate datetime, RFQID int, MaterialRequisitionID int, TitleOfWork varchar(250), BreifDescriptionEn nvarchar(1000), BreifDescriptionAr nvarchar(1000), StartDate datetime, ProposedCompletionDate datetime, TotalCost decimal(18,6), Note nvarchar(1000), PurchaseOrderID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## PurchaseAcknowledgeCheckList  (rows in demo: 0)
Screens: Acknowledge Check List / قائمة الاخطار بالاستلام
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## PurchaseAcknowledgeCheckListTrans  (rows in demo: 0)
Screens: Purchase Acknowledge CheckList Transactions / حركات قائمة الاخطار بالشراء
Columns: ID int NOT NULL, CompanyID int, AcknowledgeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), YES bit, NO bit, Notes nvarchar(500)

## PurchaseAcknowledgeStatus  (rows in demo: 4, SetupTableFlag)
Screens: PurchaseAcknowledgeStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseBudgetIndication  (rows in demo: 3, SetupTableFlag)
Screens: PurchaseBudgetIndication / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseBudgetPeriods  (rows in demo: 0)
Screens: Purchase Budget Periods / فترات موازنة الشراء
Columns: ID int NOT NULL, CompanyID int, PurchBudgetID int, BudgetStatusID varchar(50), FromDate datetime, ToDate datetime, BudgetControlTypeID varchar(50), BudgetControlLayerID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, ProductID int, OrgID int, SiteID int, StoreID int, PeriodBudgetCode nvarchar(100), BudgetAmount decimal(18,6), TransferredInAmount decimal(18,6), TransferredOutAmount decimal(18,6), TotalBudgetAmount decimal(18,6), PendingAmount decimal(18,6), ActualAmount decimal(18,6), RemainingAmount decimal(18,6), ActualRemainingAmount decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1)
Links: PurchBudgetID -> PurchaseBudgets.ID

## PurchaseBudgetRpt  (rows in demo: 0)
Screens: Purchase Budgets Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), PurchBudgets varchar(250), PurchBudgetsCode nvarchar(-1)

## PurchaseBudgetTemp  (rows in demo: 0)
Screens: Purchase Budgets Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, PurchStatusID varchar(50), PurchDate datetime, PurchBudgetID int, BudgetCode varchar(50), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BudgetAmount decimal(18,6), TransferredInAmount decimal(18,6), TransferredOutAmount decimal(18,6), TotalBudgetAmount decimal(18,6), PendingAmount decimal(18,6), ActualAmount decimal(18,6), RemainingAmount decimal(18,6), ActualRemainingAmount decimal(18,6), TransAmount decimal(18,6), ReservedAmount decimal(18,6), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500)
Links: RptID -> PurchaseBudgetRpt.ID

## PurchaseBudgetTransferStatus  (rows in demo: 4, SetupTableFlag)
Screens: PurchaseBudgetTransferStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseBudgetTransfers  (rows in demo: 0)
Screens: Purchase Budget Transfer / مناقلات موازنة المشتريات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransferStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransferDate datetime, FromBudgetPeriodID int, ToBudgetPeriodID int, Amount decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## PurchaseBudgetValidation  (rows in demo: 4, SetupTableFlag)
Screens: PurchaseBudgetValidation / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## PurchaseBudgets  (rows in demo: 0)
Screens: Purchase Budget / موازنة الشراء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BudgetStatusID varchar(50), LedgerPeriodYearID int, BudgetControlTypeID varchar(50), BudgetControlLayerID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, ProductID int, OrgID int, SiteID int, StoreID int, BudgetAmount decimal(18,6), TransferredInAmount decimal(18,6), TransferredOutAmount decimal(18,6), TotalBudgetAmount decimal(18,6), PendingAmount decimal(18,6), ActualAmount decimal(18,6), RemainingAmount decimal(18,6), ActualRemainingAmount decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## PurchaseContractStatus  (rows in demo: 5, SetupTableFlag)
Screens: Purchase Contract Status / حالة عقود المشتريات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseContractTrans  (rows in demo: 0)
Screens: Purchase Contract Trans / حركات عقود المشتريات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PurchContractID int, ProductID int, QtyControl bit, AmountControl bit, DiscountControl bit, Qty decimal(18,6), DeliveredQty decimal(18,6), UOMID int, Amount decimal(18,6), Bonus bit, BonusAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: PurchContractID -> PurchaseContracts.ID

## PurchaseContracts  (rows in demo: 0)
Screens: Purchase Contracts / عقود المشتربات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PurchContractDate datetime, PurchContractStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendID int, ApplyOnVendorChilds bit, VendContactID int, ValidUntil datetime, PaymentMethodID int, PaymentTermID int, ProjectID int, DeliveryDate datetime, ProductControl bit, QtyControl bit, AmountControl bit, DiscountControl bit, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), SiteID int, StoreID int, DelivaryAddress nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## PurchaseDelivery  (rows in demo: 0)
Screens: Deliveries / تسليم البضائع; Receive / استلام
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PurchDeliveryDate datetime, PurchDeliveryStatusID varchar(50), VendID int, InvoiceVendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DeliveryNo varchar(50), PurchOrderID int, PurchContractID int, ProjectID int, ClosePO bit, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), NetTotalAfterReturnQty decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), TotalStatisticalUnit decimal(18,6), SiteID int, StoreID int, DeliveryTermID int, DeliveryMethodID int, DelivaryAddress nvarchar(500), NumberOfContainers int, BayanNumber varchar(50), GrossWeight decimal(18,2), CubicMeasurment decimal(18,2), BankReferenceNumber varchar(250), BLNumber varchar(250), InspectedDate datetime, TransportationOrdersPaperID int, VehicleID int, DriverID int, TransporterID int, TransporterVehicleID int, TransporterDriverID int, TransporterCurrencyID varchar(4), TransporterAmount decimal(18,6), TransporterExchangeRate decimal(18,6), TransporterMainCurrencyAmount decimal(18,6), TransporterNote nvarchar(500), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PurchDeliveryStatusID -> PurchaseDeliveryStatus.ID; PurchOrderID -> PurchaseOrders.ID

## PurchaseDeliveryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Receive Prerequisite / متطلبات استلام المشتريات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), PurchOrderID int, PurchDeliveryID int, PurchDeliveryStatus varchar(250), PurchDeliveryStatusDescriptionEn nvarchar(-1), PurchDeliveryStatusDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime
Links: CurrencyID -> Currencies.ID

## PurchaseDeliveryStatus  (rows in demo: 7, SetupTableFlag)
Screens: Purchase Receive Status / حالة استلام المشتريات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseDeliverySummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Receive Summary Prerequisite / متطلبات ملخص استلام المشتريات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), PurchOrderID int, PurchDeliveryID int, PurchDeliveryStatus varchar(250), PurchDeliveryStatusDescriptionEn nvarchar(-1), PurchDeliveryStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime

## PurchaseDeliverySummaryTemp  (rows in demo: 0)
Screens: Purchase Delivery Summary Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionAr nvarchar(510), VendGroupDescriptionEn nvarchar(510), VendID int, VendCode varchar(50), VendDescriptionEn varchar(250), VendDescriptionAr varchar(250), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), TaxNumber varchar(50), PurchDeliveryID int, PurchDeliveryCode varchar(50), PurchDeliveryDate datetime, PurchDeliveryStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(510)
Links: RptID -> PurchaseDeliverySummaryRpt.ID

## PurchaseDeliveryTemp  (rows in demo: 0)
Screens: Purchase Delivery Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionEn nvarchar(500), VendGroupDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), TaxNumber varchar(50), PurchOrderID int, PurchOrderTransID int, PurchOrderCode varchar(50), PurchDeliveryID int, PurchDeliveryTransID int, PurchDeliveryCode varchar(50), PurchDeliveryDate datetime, PurchDeliveryStatusID varchar(50), SalesInquiryID int, SalesInquiryTransID int, ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), QtyOrdered decimal(18,6), Qty decimal(18,6), ReturnQty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), FAGroupID int, FAID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), TransporterID int, TransporterVendID int, TransporterDescriptionEn nvarchar(500), TransporterDescriptionAr nvarchar(500), TransporterAmount decimal(18,6), TransporterNetTotal decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: RptID -> PurchaseDeliveryRpt.ID

## PurchaseDeliveryTrans  (rows in demo: 0)
Screens: Material Delivery Trans / حركات تسليم البضائع; Purchase Receive Trans / حركات استلام المشتريات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PurchDeliveryID int, PurchOrderID int, PurchOrderTransID int, PurchContractID int, PurchContractTransID int, ProductID int, ProductCode varchar(50), InvDimensionID int, QtyControl bit, UOMID int, QtyOrdered decimal(18,6), QtyDelivered decimal(18,6), QtyReturned decimal(18,6), QtyRemaining decimal(18,6), Qty decimal(18,6), SecondaryUOMID int, SecondaryUOMQty decimal(18,6), PercentageOfTotalVolume decimal(18,6), Amount decimal(18,6), Bonus bit, BonusAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), ReturnQty decimal(18,6), NetTotalAfterReturnQty decimal(18,6), FACategoryID int, FAGroupID int, FAClassificationID int, FAID int, SiteID_PO int, StoreID_PO int, LocationID_PO int, RackID_PO int, ShelfID_PO int, BinID_PO int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterReturnQty decimal(18,6), TransporterAmount decimal(18,6), TransporterNetTotal decimal(18,6), CreatedJournal bit, DelivaryAddress nvarchar(500), Note nvarchar(500)
Links: PurchDeliveryID -> PurchaseDelivery.ID; PurchOrderID -> PurchaseOrders.ID

## PurchaseExtraCostAllocationTrans  (rows in demo: 0)
Screens: Purchase Extra Cost Allocation Trans / حركات تخصيص تكاليف المشتريات الإضافية
Columns: ID int NOT NULL, CompanyID int, ExtraCostAllocationID int, ExtraCostID int, ExtraCostDetailsID int, PurchOrderID int, PurchOrderTransID int, PurchDeliveryID int, PurchDeliveryTransID int, PurchInvoiceID int, PurchInvoiceTransID int, StockQtyTransID int, ProductID int, Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), PurchReturnedQty decimal(18,6), PurchReturnedAmount decimal(18,6), AllocatedExpenseAmount decimal(18,6)
Links: ProductID -> InvProducts.ID; StockQtyTransID -> InvProductStockQtyTrans.ID; PurchDeliveryID -> PurchaseDelivery.ID; PurchDeliveryTransID -> PurchaseDeliveryTrans.ID; ExtraCostAllocationID -> PurchaseExtraCostAllocations.ID; ExtraCostID -> PurchaseExtraCosts.ID; PurchOrderID -> PurchaseOrders.ID; PurchOrderTransID -> PurchaseOrderTrans.ID

## PurchaseExtraCostAllocations  (rows in demo: 0)
Screens: AllocationGRD / تخصيص
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AllocationDate datetime, AllocationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ExtraCostID int, LedgerVoucherID varchar(50), Reversed bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ExtraCostID -> PurchaseExtraCosts.ID

## PurchaseExtraCostProducts  (rows in demo: 0)
Screens: Purchase Extra Cost Products / مواد تكلفة المشتريات الاضافيه
Columns: ID int NOT NULL, CompanyID int, ExtraCostID int, PurchOrderID int, PurchOrderTransID int, PurchDeliveryID int, PurchDeliveryTransID int, PurchInvoiceID int, PurchInvoiceTransID int, ProductID int, Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), AllocatedAmount decimal(18,6), AllocatedExpenseAmount decimal(18,6), RemainingAmount decimal(18,6), RemainingQty decimal(18,6)
Links: ProductID -> InvProducts.ID; PurchDeliveryID -> PurchaseDelivery.ID; PurchDeliveryTransID -> PurchaseDeliveryTrans.ID; ExtraCostID -> PurchaseExtraCosts.ID; PurchOrderID -> PurchaseOrders.ID; PurchOrderTransID -> PurchaseOrderTrans.ID

## PurchaseExtraCostStatus  (rows in demo: 7, SetupTableFlag)
Screens: Purchase Extra Cost Status / حالة التكاليق الإضافية للمشتريات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseExtraCostTrans  (rows in demo: 0)
Screens: Purchase Extra Cost Trans / حركات تكاليف المشتريات الإضافية
Columns: ID int NOT NULL, CompanyID int, ExtraCostID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), Amount decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), AmountAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyAmountAfterTax decimal(18,6), InvoiceNo varchar(50), CustPostingProfileID int, VendPostingProfileID int, PaymentMethodID int, ReceiptMethodID int, PaymentTermID int, PurchOrderID int, PurchDeliveryID int, PurchInvoiceID int, Note nvarchar(500)
Links: ExtraCostID -> PurchaseExtraCosts.ID

## PurchaseExtraCostTransDetails  (rows in demo: 0)
Screens: Purchase Extra Cost Trans Details / تفاصيل التكاليف الإضافية للمشتريات
Columns: ID int NOT NULL, CompanyID int, ExtraCostID int, ExtraCostTransID int, PurchOrderID int, PurchOrderTransID int, PurchDeliveryID int, PurchDeliveryTransID int, PurchInvoiceID int, PurchInvoiceTransID int, ProductID int, Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), AllocatedAmount decimal(18,6), AllocatedExpenseAmount decimal(18,6), RemainingAmount decimal(18,6), RemainingQty decimal(18,6)
Links: ProductID -> InvProducts.ID; PurchDeliveryID -> PurchaseDelivery.ID; PurchDeliveryTransID -> PurchaseDeliveryTrans.ID; ExtraCostID -> PurchaseExtraCosts.ID; PurchOrderID -> PurchaseOrders.ID; PurchOrderTransID -> PurchaseOrderTrans.ID

## PurchaseExtraCosts  (rows in demo: 0)
Screens: Purchase Extra Costs / التكاليف الإضافية للمشتريات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ExtraCostDate datetime, ExtraCostStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PurchOrders varchar(250), PurchDeliveries varchar(250), PurchInvoiceID int, ProductClassifications varchar(250), ProductGroups varchar(250), ProductCategories varchar(250), ProductTypes varchar(250), InvoiceNo varchar(50), DistributionTypeID varchar(50), AllocationTypeID varchar(50), MainCurrencyID varchar(4), MainCurrencyNetTotal decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), Settled bit, LedgerVoucherID varchar(50), AutomaticExtraCost bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PurchInvoiceID -> PurchaseInvoices.ID

## PurchaseExtraCostsRpt  (rows in demo: 0)
Screens: PurchaseExtraCostsRpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), PurchaseOrders varchar(250), PurchaseDeliveries varchar(250), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime

## PurchaseExtraCostsTemp  (rows in demo: 0)
Screens: PurchaseExtraCostsTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionEn nvarchar(500), VendGroupDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), PurchOrderID int, PurchOrderCode varchar(50), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), NetTotalAfterDiscount decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), PurchDeliveryID int, PurchDeliveryCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ExtraCostID int, ExtraCostCode varchar(50), ExtraCostDate datetime, ExtraCostTransID int, ExtraCostExpenseTypeID int, ExtraCostExpenseAmount decimal(18,6), ProductID int, ProductCode varchar(50), Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), AllocatedTotalAmount decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500)

## PurchaseInvoiceDeliveries  (rows in demo: 0)
Screens: Purchase Invoice Receive / تسليم فواتير الشراء
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, PurchInvoiceID int, PurchContractID int, PurchOrderID int, PurchDeliveryID int, PurchDeliveryDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendID int, InvoiceVendID int, PaymentTermID int, OrgID int, ProjectID int, CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), NetTotalAfterReturnQty decimal(18,6)
Links: PaymentTermID -> CashPaymentTerms.ID; PurchDeliveryID -> PurchaseDelivery.ID; PurchInvoiceID -> PurchaseInvoices.ID; PurchOrderID -> PurchaseOrders.ID

## PurchaseInvoicePayments  (rows in demo: 0)
Screens: Purchase Invoice Payment / دفع فواتير الشراء
Columns: ID int NOT NULL, CompanyID int, PurchInvoiceID int, PaymentTypeID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, BeneficiaryName nvarchar(500), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, CurrencyID varchar(4), PaymentAmount decimal(18,6), DescriptionEn varchar(250), DescriptionAr nvarchar(500), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), Note nvarchar(500)
Links: PurchInvoiceID -> PurchaseInvoices.ID

## PurchaseInvoicePrePayment  (rows in demo: 0)
Screens: Purchase Invoice Pre Payment Inquiry / 
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), PurchInvoiceID int, PurchOrderID int, VendID int, PrePaymentAmount decimal(18,6), PrePaymentRemaining decimal(18,6), PrePaymentSettlement decimal(18,6)
Links: PurchInvoiceID -> PurchaseInvoices.ID; PurchOrderID -> PurchaseOrders.ID

## PurchaseInvoiceStatus  (rows in demo: 11, SetupTableFlag)
Screens: Purchase Invoice Status / حالة فاتورة المشتريات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseInvoiceTrans  (rows in demo: 0)
Screens: Invoice Trans / حركات الفواتير; Purchase Invoice Trans / حركات فواتير الشراء; Local Purchase Trans / حركات المشتريات المحلية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), PurchInvoiceID int, PurchOrderID int, PurchOrderTransID int, PurchDeliveryID int, PurchDeliveryTransID int, PurchContractID int, PurchContractTransID int, SalesInquiryID int, SalesInquiryTransID int, VendID int, InvoiceVendID int, ProductID int, InvDimensionID int, UOMID int, Qty decimal(18,6), ReturnQty decimal(18,6), SecondaryUOMID int, SecondaryUOMQty decimal(18,6), Amount decimal(18,6), BonusQty decimal(18,6), Bonus bit, BonusAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), AdditionalDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), ProjectID int, FACategoryID int, FAGroupID int, FAClassificationID int, FAID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), LastPurchaseAmount decimal(18,6), AvgCost decimal(18,6), TransporterAmount decimal(18,6), TransporterNetTotal decimal(18,6), TransporterTaxAmount decimal(18,6), TransporterNetTotalAfterTax decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, CountingTypeID varchar(50), CreatedJournal bit, Note nvarchar(500)
Links: CountingTypeID -> InvCountingTypes.ID; PurchInvoiceID -> PurchaseInvoices.ID; PurchOrderID -> PurchaseOrders.ID

## PurchaseInvoiceTransporters  (rows in demo: 0)
Screens: Invoice Transporters / فواتير الناقلات
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510), PurchInvoiceID int, PurchOrderID int, PurchDeliveryID int, TransporterID int, TransporterDriverID int, TransporterVehicleID int, TransporterNote varchar(250), VendID int, PaymentTermID int, TaxGroupID int, TransporterContractID int, ProjectID int, CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6)
Links: PaymentTermID -> CashPaymentTerms.ID; PurchDeliveryID -> PurchaseDelivery.ID; PurchInvoiceID -> PurchaseInvoices.ID; PurchOrderID -> PurchaseOrders.ID

## PurchaseInvoiceTransportersRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Invoice Transporters Prerequisite / متطلبات فواتير الشراء للناقلات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, Todate datetime, VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), VendGroupID int, VendGroupDescriptionEn nvarchar(500), VendGroupDescriptionAr nvarchar(500), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255)

## PurchaseInvoiceTransportersTemp  (rows in demo: 0)
Screens: Purchase Invoice Transporters Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendID int, VendorCode varchar(50), VendorDescriptionEn varchar(250), VendorDescriptionAr varchar(250), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), PurchInvoiceID int, PurchInvoiceCode varchar(50), PurchOrderID int, PurchOrderCode varchar(50), PurchDeliveryID int, PurchDeliveryCode varchar(50), TransporterID int, TransporterNameEn varchar(250), TransporterNameAr varchar(250), TransporterDriverID int, TransporterDriverNameEn varchar(250), TransporterDriverNameAr varchar(250), TransporterVehicleID int, TransporterVehicleNameEn varchar(250), TransporterVehicleNameAr varchar(250), TransporterContractID int, TransporterContractCode varchar(50), TransporterNote varchar(250), ProductID int, ProductCode varchar(50), ProductDescriptionEn varchar(250), ProductDescriptionAr varchar(250), Qty decimal(18,6), TransporterAmount decimal(18,6), TransporterNetTotal decimal(18,6), CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6)
Links: RptID -> PurchaseInvoiceTransportersRpt.ID

## PurchaseInvoices  (rows in demo: 0)
Screens: Invoices / الفواتير; Purchase Invoice / فاتورة مشتريات; All Purchase Invoices / جميع فواتير الشراء; Direct Invoice / فاتورة مباشرة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PurchInvoiceDate datetime, PurchInvoiceStatusID varchar(50), PurchTypeID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvoiceNo varchar(50), PurchOrderID int, PurchContractID int, VendContactID int, VendPostingProfileID int, PaymentTermID int, PurchInvoiceDueDate datetime, TaxGroupID int, TaxExemptionNumber varchar(50), OrgID int, ProjectID int, DiscountPercentage decimal(18,3), ManualDiscountAmount decimal(18,6), ManualDiscountAllocationTypeID varchar(50), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), SiteID int, StoreID int, DeliveryTermID int, DeliveryMethodID int, ProductCode varchar(50), ExtraCostID int, ExtraCostAllocationTypeID varchar(50), PaymentAmount decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), PaymentTypeID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), BeneficiaryName nvarchar(500), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, CashierID int, CashBookID int, DirectPurchInvoice bit, RetailPurchInvoice bit, AutomaticPurchInvoice bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CashBookID -> CashBooks.ID; CashierID -> Cashiers.ID; PaymentMethodID -> CashPaymentMethods.ID; CurrencyID -> Currencies.ID; PurchContractID -> PurchaseContracts.ID; ExtraCostID -> PurchaseExtraCosts.ID; PurchInvoiceStatusID -> PurchaseInvoiceStatus.ID; PurchOrderID -> PurchaseOrders.ID; VendPostingProfileID -> VendPostingProfiles.ID

## PurchaseInvoicesRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Invoices Prerequisite / متطلبات فواتير الشراء
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvoiceNo varchar(50), VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), PurchOrderID int, PurchDeliveryID int, PurchInvoiceID int, PurchInvoiceStatus varchar(250), PurchInvoiceStatusDescriptionEn nvarchar(-1), PurchInvoiceStatusDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), OrgID int, CreatedUser int, CreatedDate datetime
Links: CurrencyID -> Currencies.ID

## PurchaseInvoicesSummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Invoices Summary Prerequisite / متطلبات ملخص فواتير المشتريات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvoiceNo varchar(50), VendGroups varchar(250), VendGroupsDescriptionEn varchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn varchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn varchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), PaymentTerms varchar(250), PaymentTermsDescriptionEn varchar(-1), PaymentTermsDescriptionAr nvarchar(-1), PurchOrderID int, PurchDeliveryID int, PurchInvoiceID int, PurchInvoiceStatus varchar(250), PurchInvoiceStatusDescriptionEn varchar(-1), PurchInvoiceStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4), OrgID int, CreatedUser int, CreatedDate datetime

## PurchaseInvoicesSummaryTemp  (rows in demo: 0)
Screens: Purchase Invoices Summary Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionAr varchar(250), VendGroupDescriptionEn nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn varchar(250), VendDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), TaxNumber varchar(50), InvoiceNo varchar(50), PurchInvoiceID int, PurchInvoiceCode varchar(50), PurchInvoiceDate datetime, PurchInvoiceStatusID varchar(50), InvoiceStatusDescriptionEn varchar(250), InvoiceStatusDescriptionAr nvarchar(500), PurchInvoiceDueDate datetime, DescriptionEn varchar(250), DescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(510)
Links: RptID -> PurchaseInvoicesSummaryRpt.ID

## PurchaseInvoicesTemp  (rows in demo: 0)
Screens: Purchase Invoices Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionEn nvarchar(500), VendGroupDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), InvoiceNo varchar(50), PurchInvoiceID int, PurchInvoiceCode varchar(50), PurchInvoiceDate datetime, PurchInvoiceStatusID varchar(50), PurchInvoiceDueDate datetime, PurchInvoiceTransID int, PurchOrderID int, PurchOrderTransID int, PurchOrderCode varchar(50), PurchDeliveryID int, PurchDeliveryTransID int, PurchDeliveryCode varchar(50), SalesInquiryID int, SalesInquiryTransID int, ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), ReturnQty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, FAGroupID int, FAID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), TransporterAmount decimal(18,6), TransporterNetTotal decimal(18,6), TransporterTaxAmount decimal(18,6), TransporterNetTotalAfterTax decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: RptID -> PurchaseInvoicesRpt.ID

## PurchaseOrderApprovalDetails  (rows in demo: 0)
Screens: Purchase Order Approval Details / تفاصيل موافقات أمر الشراء
Columns: ID int NOT NULL, CompanyID int, ApprovalID int, FromAmount decimal(18,6), ToAmount decimal(18,6), JobRoleID int, Note nvarchar(500)

## PurchaseOrderApprovals  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Order Approvals / موافقات أوامر الشراء
Columns: ID int NOT NULL, CompanyID int, ApprovalType varchar(50), SalesDivisionID int, SiteID int, StoreID int, VendorType varchar(50), VendGroupID int, VendID int, Status varchar(50), Companies varchar(250), Note nvarchar(500)

## PurchaseOrderClose  (rows in demo: 0)
Screens: Purchase Order Close / اغلاق امر الشراء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PurchOrderCloseDate datetime, PurchOrderCloseStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PurchOrderID int, VendGroupID int, VendID int, PurchOrderDate datetime, PurchOrderStatusID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## PurchaseOrderCloseDetails  (rows in demo: 0)
Screens: Purchase Order Close Details / تفاصيل اغلاق امر الشراء
Columns: ID int NOT NULL, CompanyID int, PurchOrderCloseID int, Selected bit, PurchOrderID int, PurchOrderDate datetime, PurchOrderStatusID varchar(50), VendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: PurchOrderCloseID -> PurchaseOrderClose.ID

## PurchaseOrderCloseStatus  (rows in demo: 3, SetupTableFlag)
Screens: Purchase Order Close Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Sequence int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseOrderStatus  (rows in demo: 9, SetupTableFlag)
Screens: Purchase Order Status / حالة أمر المشتريات
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseOrderTrans  (rows in demo: 0)
Screens: PO Trans / حركات طلبات المشتريات; Purchase Order Trans / حركات أوامر المشتريات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PurchOrderID int, PurchContractID int, PurchContractTransID int, ProductID int, BudgetPeriodID int, InvDimensionID int, OriginalQty decimal(18,6), Qty decimal(18,6), UOMID int, Amount decimal(18,6), BonusQty decimal(18,6), Bonus bit, BonusAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), WantedDeliveryDate datetime, DeliveryDate datetime, FAGroupID int, FAID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, SalesOrderTransID int, CreatedJournal bit, Note nvarchar(500)
Links: PurchOrderID -> PurchaseOrders.ID

## PurchaseOrders  (rows in demo: 0)
Screens: Purchase Orders / أوامر المشتريات; Purchase Orders / طلبات المشتريات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PurchOrderStatusID varchar(50), PurchOrderDate datetime, VendID int, InvoiceVendID int, VendContactID int, TaxGroupID int, PaymentMethodID int, PaymentTermID int, PurchRFQID int, PurchRFQVendID int, PurchContractID int, ProjectMRPID int, MaterialRequisitionID int, OrgID int, ProjectID int, SalesOrderID int, SalesQuotationID int, SalesDivisionID int, ValidUntil datetime, PriorityID int, DeliveryDate datetime, AllocationDiscountTypeID varchar(50), AllocatedDiscount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), PrePaymentAmount decimal(18,6), PrePaymentSettled decimal(18,6), UpdateLines bit, SiteID int, StoreID int, DeliveryMethodID int, DeliveryTermID int, DelivaryAddress nvarchar(500), LCID varchar(250), PIReceivedDate datetime, PortOfLoading varchar(250), PortOfDischarge varchar(250), TicketID int, PurchRequestID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CurrencyID -> Currencies.ID; PurchOrderStatusID -> PurchaseOrderStatus.ID; PurchRFQID -> PurchaseRFQ.ID

## PurchaseOrdersRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Orders Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), PurchOrderID int, PurchOrderStatus varchar(250), PurchOrderStatusDescriptionEn nvarchar(-1), PurchOrderStatusDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime

## PurchaseOrdersSummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Orders Summary Prerequisite / متطلبات ملخص اوامر الشراء
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PurchOrderID int, PurchOrderStatus varchar(250), PurchOrderStatusDescriptionEn nvarchar(-1), PurchOrderStatusDescriptionAr nvarchar(-1), VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesDivisions varchar(250), SalesDivisionsDescriptionEn nvarchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), CurrencyID varchar(4), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime

## PurchaseOrdersSummaryTemp  (rows in demo: 0)
Screens: Purchase Orders Summary / ملخص الطلبات
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionAr nvarchar(500), VendGroupDescriptionEn nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(50), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), TaxNumber varchar(50), PurchOrderID int, PurchOrderCode varchar(50), PurchOrderDate datetime, PurchOrderStatusID varchar(50), PurchOrderStatusDescriptionEn nvarchar(500), PurchOrderStatusDescriptionAr nvarchar(500), PaymentMethodID int, PaymentMethodDescriptionEn nvarchar(500), PaymentMethodDescriptionAr nvarchar(500), PaymentTermID int, PaymentTermDescriptionEn nvarchar(500), PaymentTermDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), SalesDivisionID int, SalesDivisionDescriptionEn nvarchar(500), SalesDivisionDescriptionAr nvarchar(500), ReferenceDocument varchar(50), ReferenceDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(500)
Links: RptID -> PurchaseOrdersSummaryRpt.ID

## PurchaseOrdersTemp  (rows in demo: 0)
Screens: Purchase Orders Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionEn nvarchar(500), VendGroupDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), TaxNumber varchar(50), PurchOrderID int, PurchOrderTransID int, PurchOrderCode varchar(50), PurchOrderDate datetime, PurchOrderStatusID varchar(50), SalesInquiryID int, SalesInquiryTransID int, ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), FAGroupID int, FAID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: RptID -> PurchaseOrdersRpt.ID

## PurchaseParameter  (rows in demo: 1, SetupTableFlag)
Screens: Purchase Parameters / متغيرات المشتريات
Columns: ID int NOT NULL, CompanyID int, PurchContractSeqID int, PurchRFQSeqID int, PurchOrderSeqID int, PurchOrderCloseSeqID int, PurchDeliverySeqID int, PurchDeliveryJN int, PurchInvoiceSeqID int, PurchInvoiceDirectSeqID int, PurchInvoiceJN int, PurchReturnSeqID int, PurchReturnJN int, ExtraCostSeqID int, ExtraCostJN int, ExtraCostIntermediateAccountID int, ExtraCostAllocationSeqID int, TransportationOrdersBookSeqID int, TransportationOrdersPaperMandatory bit, TransporterMandatory bit, TransportationOrdersBookPaperTransSeqID int, PurchseRequestSeqID int, AcknowledgeProcessInforcment bit, CommitteeRFQVendorApproval bit, RestrictInvoiceForPO bit, CRPONoSeqID int, BudgetValidationID varchar(50), PurchaseBudgetTransferSeq int, TenderOpeningSeq int, RFQDeadlinesExtensionSeq int

## PurchasePaymentTermsTrans  (rows in demo: 0)
Screens: Purchase Payment Terms Trans / حركات شروط دفع الشراء
Columns: ID int NOT NULL, CompanyID int, PaymentTermID int, PurchOrderID int, PurchInvoiceID int, DueDate datetime, Percentage decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: PaymentTermID -> CashPaymentTerms.ID; PurchInvoiceID -> PurchaseInvoices.ID; PurchOrderID -> PurchaseOrders.ID

## PurchaseRFQ  (rows in demo: 0)
Screens: RFQ / استدراج العروض
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PurchRFQDate datetime, PurchRFQStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, StoreID int, DelivaryAddress nvarchar(500), AskForSubmittals bit, SubmittionDeadLineDate datetime, SubmittionDeadLineTime datetime, AllowVendorQuestions bit, QuestionsDeadLineDate datetime, QuestionsDeadLineTime datetime, TendersOpeningTypeID varchar(50), SalesQuotationID int, SalesOrderID int, ProjectID int, ProjectMRPID int, MaterialRequisitionID int, AcknowledgeID int, DelivaryPeriod nvarchar(500), DelivaryPeriodValue decimal(18,6), TargetReplyDate datetime, PurchRequestID int, TenderOpeningID int, CostsheetID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: PurchRFQStatusID -> PurchaseRFQStatus.ID

## PurchaseRFQDeadlinesExtension  (rows in demo: 0)
Screens: RFQ Deadlines Extension / تمديد مواعيد طلبات العروض
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ExtensionDate datetime, DescriptionEn varchar(50), DescriptionAr nvarchar(100), RFQExtensionStatusID varchar(50), RFQID int, OldSubmittionDeadLineDate datetime, OldSubmittionDeadLineTime datetime, OldQuestionsDeadLineDate datetime, OldQuestionsDeadLineTime datetime, NewSubmittionDeadLineDate datetime, NewSubmittionDeadLineTime datetime, NewQuestionsDeadLineDate datetime, NewQuestionsDeadLineTime datetime, CreatedUser int, CreatedDate datetime

## PurchaseRFQDeadlinesExtensionStatus  (rows in demo: 4, SetupTableFlag)
Screens: PurchaseRFQDeadlinesExtensionStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseRFQStatus  (rows in demo: 6, SetupTableFlag)
Screens: RFQ Status / حالة استدارج العرض
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseRFQTrans  (rows in demo: 0)
Screens: RFQ Trans / حركات استدراج العروض
Columns: ID int NOT NULL, CompanyID int, PurchRFQID int, ProductID int, BudgetPeriodID int, ProductClassificationID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, LastPurchase decimal(18,6), Vendors varchar(100), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, DelivaryAddress nvarchar(500), SalesQuotationTransID int, Note nvarchar(500)
Links: PurchRFQID -> PurchaseRFQ.ID

## PurchaseRFQVendQuestions  (rows in demo: 0)
Screens: RFQ Vendor Questions / اسئلة الموردين الخاصة بطلب السعر
Columns: ID int NOT NULL, CompanyID int, RFQVendorID int, SelectFlag bit, Question nvarchar(500), Answer nvarchar(500)

## PurchaseRFQVendStatus  (rows in demo: 9, SetupTableFlag)
Screens: RFQ Vendor Status / حالة استدراج عروض الموردين
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## PurchaseRFQVendorExtraCost  (rows in demo: 0)
Screens: RFQ Vendors Costs / تكاليف عروض الموردين
Columns: ID int NOT NULL, CompanyID int, PurchRFQVendID int, PurchRFQID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), CurrencyID varchar(4), Amount decimal(18,6), NetTotal decimal(18,6), RFQVendCurrencyID varchar(4), RFQVendAmount decimal(18,6), RFQVendNetTotal decimal(18,6), RFQVendExchangeRate decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotal decimal(18,6), Percentage decimal(18,6), Note nvarchar(500)

## PurchaseRFQVendorRpt  (rows in demo: 0, MasterTableFlag)
Screens: RFQ By Vendor Prerequisite / متطلبات طلب الاسعار
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1)

## PurchaseRFQVendorTemp  (rows in demo: 0)
Screens: RFQ Vendors Summary / ملخص عروض اسعار المورد
Columns: ID int NOT NULL, CompanyID int, RptID int, RFQID int, RFQCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), RequestedDate datetime, Qty decimal(18,6), UOMID int, Amount decimal(18,0), UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), Note nvarchar(500)
Links: RptID -> PurchaseRFQVendorRpt.ID

## PurchaseRFQVendorTrans  (rows in demo: 0)
Screens: RFQ Trans / حركات طلب تقديم العروض; RFQ Vendor Trans / حركات مورد استدارج العروض
Columns: ID int NOT NULL, CompanyID int, PurchRFQID int, PurchRFQTransID int, PurchRFQVendID int, VendID int, PurchRFQVendStatusID varchar(50), SelectFlag bit, ProductID int, BudgetPeriodID int, ProductClassificationID int, AlternativeProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), RequestedQty decimal(18,6), RepliedQty decimal(18,6), ConfirmedQty decimal(18,6), UOMID int, Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,3), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), ProductCost decimal(18,6), ExtraCost decimal(18,6), TotalCost decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalBeforeDiscount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), LastPurchase decimal(18,6), MainUOM int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, DeliveryDays int, DelivaryAddress nvarchar(500), SalesQuotationTransID int, PurchOrderID int, PurchOrderTransID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; PurchRFQVendID -> PurchaseRFQVendors.ID

## PurchaseRFQVendors  (rows in demo: 0)
Screens: RFQ Vendors / عروض الموردين; RFQ Vendors / عروض الموردين; RFQ's / طلبات العروض
Columns: ID int NOT NULL, CompanyID int, PurchRFQID int, AllocationTypeID varchar(50), VendID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ProjectID int, NetTotal decimal(18,6), CurrencyID varchar(50), DeliveryDate datetime, PurchRFQVendStatusID varchar(50), PaymentMethodID int, SubmittionDeadLineDate datetime, SubmittionDeadLineTime datetime, QuestionsDeadLineDate datetime, QuestionsDeadLineTime datetime, ProductsCost decimal(18,6), TotalExtraCost decimal(18,6), DelivaryPeriod varchar(255), LeadTime decimal(18,6), LocalTransportDays decimal(18,6), DeliveryMethodID int, DeliveryTermID int, DelivaryPeriodValue decimal(18,6), PurchOrderID int, OldRFQID int, Note nvarchar(500)
Links: PaymentMethodID -> CashPaymentMethods.ID; PurchOrderID -> PurchaseOrders.ID; PurchRFQID -> PurchaseRFQ.ID; PurchRFQVendStatusID -> PurchaseRFQVendStatus.ID

## PurchaseRequestBudgetIndication  (rows in demo: 3, SetupTableFlag)
Screens: PurchaseRequestBudgetIndication / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int, Sequence int, Note nvarchar(500)

## PurchaseRequestCommittee  (rows in demo: 0)
Screens: Purchase Request Committee / لجنة طلب الشراء
Columns: ID int NOT NULL, CompanyID int NOT NULL, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100)

## PurchaseRequestCommitteeUsers  (rows in demo: 0)
Screens: Committee Users / مستخدمو اللجنة
Columns: ID int NOT NULL, CompanyID int NOT NULL, EmpID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), UserID int, CommitteeID int

## PurchaseRequestPurchaseMethod  (rows in demo: 3, SetupTableFlag)
Screens: PurchaseRequestPurchaseMethod / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## PurchaseRequestPurchaseReason  (rows in demo: 1, SetupTableFlag)
Screens: Purchase Reason / سبب الشراء
Columns: ID int NOT NULL, CompanyID int, DescriptionEN nvarchar(100), DescriptionAr nvarchar(100)

## PurchaseRequestStatus  (rows in demo: 10, SetupTableFlag)
Screens: Purchase Request Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int, Sequence int, Note nvarchar(500)

## PurchaseRequestTrans  (rows in demo: 0)
Screens: Purchase Request Transaction / معاملة طلب الشراء
Columns: ID int NOT NULL, CompanyID int, RequisitionID int, RequisitionType varchar(50), ProductID int, BudgetPeriodID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, EstimatedAmount decimal(18,6), CompanyStock decimal(18,0), Amount decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotal decimal(18,6), ArrivalDate date, BudgetIndicationID varchar(50), Note nvarchar(500)
Links: RequisitionID -> PurchaseRequests.ID

## PurchaseRequestType  (rows in demo: 2, SetupTableFlag)
Screens: PurchaseRequestType / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## PurchaseRequests  (rows in demo: 0)
Screens: Purchase Requests / طلبات الشراء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RequestDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DueDate datetime, RequisitionStatusID varchar(50), RequestTypeID varchar(50), EmpID int, DepartmentID int, OnBehalfOfDepartmentID int, RequestReasonID int, EstimatedAmount decimal(18,6), ServiceOrderID int, Note nvarchar(500), SiteID int, StoreID int, CommitteeID int, Tender bit, RFQ bit, DirectPurchase bit, PurchaseOrder bit, Vendors varchar(250), VendID int, RFQID int, PurchaseOrderID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes varchar(-1)
Links: RequestReasonID -> PurchaseRequestPurchaseReason.ID

## PurchaseRequestsStatusSummaryTemp  (rows in demo: 0)
Screens: Purchase Requests Status Summary / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RequestStatus varchar(50), Status varchar(50), RequestDate datetime, RFQDate datetime, PODate datetime, Description nvarchar(500), Site nvarchar(100), Department nvarchar(100), PRID int, RFQID int, POID int, PRAmount decimal(18,6), POAmount decimal(18,6)

## PurchaseRequestsSummaryRpt  (rows in demo: 0)
Screens: Purchase Requests Summary Prerequisite / Purchase Requests Summary Prerequisite
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PurchRequestID varchar(50), RequisitionStatus varchar(250), PurchRequestStatusDescriptionEn nvarchar(-1), PurchRequestStatusDescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime, Sites varchar(255), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(255), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), Organizations varchar(50), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1)

## PurchaseRequestsSummaryStatus  (rows in demo: 0)
Screens: PurchaseRequestsSummaryStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int, Sequence int, Note nvarchar(500)

## PurchaseRequestsSummaryTemp  (rows in demo: 0)
Screens: Purchase Requests Summary / ملخص طلبات الشراء
Columns: ID int NOT NULL, CompanyID int, RptID int, PurchRequestID int, PurchRequestCode varchar(50), PurchRequestDate datetime, RequisitionStatusID varchar(50), PurchRequestStatusDescriptionEn nvarchar(-1), PurchRequestStatusDescriptionAr nvarchar(-1), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), EstimatedAmount decimal(18,6), Note nvarchar(510), SiteID int, SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), StoreID int, StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), OrgID int, OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1)
Links: RptID -> PurchaseRequestsSummaryRpt.ID

## PurchaseReturnStatus  (rows in demo: 5, SetupTableFlag)
Screens: Purchase Return Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseReturnTrans  (rows in demo: 0)
Screens: Purchase Return Trans / حركات مردود المشتريات; Purchase Return Trans / حركة مرتجع المشتربات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PurchReturnID int, PurchOrderID int, PurchOrderTransID int, PurchDeliveryID int, PurchDeliveryTransID int, PurchInvoiceID int, PurchInvoiceTransID int, ProductID int, InvDimensionID int, QtyOrigional decimal(18,6), AmountOrigional decimal(18,6), DiscountPerUnitOrigional decimal(18,6), DiscountTotalOrigional decimal(18,6), QtyReturned decimal(18,6), QtyRemaining decimal(18,6), Qty decimal(18,6), UOMID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), ProjectID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, CountingTypeID varchar(50), CreatedJournal bit, Note nvarchar(500)
Links: PurchReturnID -> PurchaseReturns.ID

## PurchaseReturns  (rows in demo: 0)
Screens: Purchase Return / عائد المشتريات; Purchase Returns / مرتجع المشتريات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PurchReturnDate datetime, PurchReturnStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvoiceNo varchar(50), VendPostingProfileID int, PaymentTermID int, PurchDeliveryID int, PurchInvoiceID int, ProjectID int, SiteID int, StoreID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReceiptAmount decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CashierID int, CashBookID int, LedgerVoucherID varchar(50), CreatedDate datetime, CreatedUser int, PostedDate datetime, PostedUser int, Note nvarchar(500)
Links: PurchDeliveryID -> PurchaseDelivery.ID; PurchInvoiceID -> PurchaseInvoices.ID; VendPostingProfileID -> VendPostingProfiles.ID

## PurchaseReturnsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Returns Prerequisite / متطلبات مرتجع المشتريات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvoiceNo varchar(50), VendGroups varchar(250), VendGroupsDescriptionEn varchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn varchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn varchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), PaymentTerms varchar(250), PaymentTermsDescriptionEn varchar(-1), PaymentTermsDescriptionAr nvarchar(-1), PurchOrderID int, PurchDeliveryID int, PurchInvoiceID int, PurchReturnID int, PurchReturnStatus varchar(250), PurchReturnStatusDescriptionEn varchar(-1), PurchReturnStatusDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn varchar(-1), ProductGroupsDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), OrgID int, CreatedUser int, CreatedDate datetime

## PurchaseReturnsSummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Returns Summary Prerequisite / متطلبات ملخص مرتجع المشتريات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn varchar(-1), VendGroupsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn varchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn varchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), Projects varchar(255), ProjectsDescriptionEn varchar(255), ProjectsDescriptionAr varchar(255), PaymentTerms varchar(250), PaymentTermsDescriptionEn varchar(-1), PaymentTermsDescriptionAr nvarchar(-1), PurchOrderID int, PurchDeliveryID int, PurchInvoiceID int, PurchReturnID int, PurchReturnStatus varchar(250), PurchReturnStatusDescriptionEn varchar(-1), PurchReturnStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime

## PurchaseReturnsSummaryTemp  (rows in demo: 0)
Screens: Purchase Returns Summary Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionAr varchar(250), VendGroupDescriptionEn nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn varchar(250), VendDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), TaxNumber varchar(50), InvoiceNo varchar(50), PurchReturnID int, PurchReturnCode varchar(50), PurchReturnDate datetime, PurchReturnStatusID varchar(50), ReturnStatusDescriptionEn varchar(250), ReturnStatusDescriptionAr nvarchar(500), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(510)
Links: RptID -> PurchaseReturnsSummaryRpt.ID

## PurchaseReturnsTemp  (rows in demo: 0)
Screens: Purchase Returns Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionEn nvarchar(500), VendGroupDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), InvoiceNo varchar(50), PurchInvoiceID int, PurchInvoiceTransID int, PurchInvoiceCode varchar(50), PurchReturnID int, PurchReturnTransID int, PurchReturnCode varchar(50), PurchReturnDate datetime, PurchReturnStatusID varchar(50), PurchOrderID int, PurchOrderTransID int, PurchOrderCode varchar(50), PurchDeliveryID int, PurchDeliveryTransID int, PurchDeliveryCode varchar(50), SalesInquiryID int, SalesInquiryTransID int, ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), FAGroupID int, FAID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: RptID -> PurchaseReturnsRpt.ID

## PurchaseTenderOpeningActionTypes  (rows in demo: 0)
Screens: Tender Opening Action Types / انواع اجراءات فتح العروض
Columns: ID int NOT NULL, CompanyID int, Description nvarchar(510), DescriptionAr varchar(255)

## PurchaseTenderOpeningActions  (rows in demo: 0)
Screens: PurchaseTenderOpeningActions / 
Columns: ID int NOT NULL, CompanyID int, ActionID int, ActionDate datetime, Description nvarchar(510), OpeningID int, CreatedUser int, CreatedDate datetime, Users varchar(255)

## PurchaseTendersOpening  (rows in demo: 0)
Screens: Tenders Openings / فتح العطاءات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransactionDate datetime, TendersOpeningStatusID varchar(50), TendersOpeningTypeID varchar(50), RFQID int, CommitteeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreateRFQ bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## PurchaseTendersOpeningStatus  (rows in demo: 8, SetupTableFlag)
Screens: Purchase Tender Opening Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseTendersOpeningType  (rows in demo: 3, SetupTableFlag)
Screens: PurchaseTendersOpeningType / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseTendersOpeningVendors  (rows in demo: 0)
Screens: Tender Opening Vendors / موردين افتتاح العطاء
Columns: ID int NOT NULL, CompanyID int, OpeningID int, PurchRFQID int, PurchRFQVendID int, PurchRFQVendStatusID varchar(50), VendID int, SelectFlag bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), NetTotal decimal(18,6), CurrencyID varchar(50), SubmittionDeadLineDate datetime, SubmittionDeadLineTime datetime, QuestionsDeadLineDate datetime, QuestionsDeadLineTime datetime, TechnicalApprovedVendor bit, OldRFQID int, PurchOrderID int, AutomaticPurchOrder bit, Note nvarchar(500)
Links: PurchOrderID -> PurchaseOrders.ID; PurchRFQID -> PurchaseRFQ.ID; OpeningID -> PurchaseTendersOpening.ID; VendID -> VendTable.ID

## PurchaseTendersOpeningVendorsTrans  (rows in demo: 0)
Screens: Tender Opening Vendors Trans / حركات موردين افتتاح العطاء
Columns: ID int NOT NULL, CompanyID int, OpeningID int, OpeningVendorID int, PurchRFQID int, PurchRFQVendID int, PurchRFQVendTransID int, PurchRFQVendStatusID varchar(50), VendID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), RequestedQty decimal(18,6), RepliedQty decimal(18,6), UOMID int, Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalBeforeDiscount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainUOMAmount decimal(18,6), PurchOrderID int, PurchOrderTransID int, Note nvarchar(500)
Links: PurchRFQID -> PurchaseRFQ.ID; PurchRFQVendID -> PurchaseRFQVendors.ID; PurchRFQVendTransID -> PurchaseRFQVendorTrans.ID; OpeningID -> PurchaseTendersOpening.ID; OpeningVendorID -> PurchaseTendersOpeningVendors.ID; VendID -> VendTable.ID

## PurchaseTransportationOrdersBookPaperTransactionTypes  (rows in demo: 1, SetupTableFlag)
Screens: Purchase Transportation Orders BookPaper Transaction Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseTransportationOrdersBookPaperTransactions  (rows in demo: 0)
Screens: Transportation Paper Transactions / حركات ورقة وامر النقل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PaperTransactionDate datetime, PaperTransactionStatusID varchar(50), PaperTransactionTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BookID int, PaperID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## PurchaseTransportationOrdersBookPapers  (rows in demo: 0)
Screens: Transportation Orders Books / دفاتر اوامر التحميل
Columns: ID int NOT NULL, CompanyID int, BookID int, PaperNumber int, TransDate datetime, PaperStatusID varchar(50), PurchDeliveryID int, CustodyByEmpID int, CustodyDate datetime, TransCompanyID int, ReferenceJournalID int, ReferenceJournalTransID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## PurchaseTransportationOrdersBookRpt  (rows in demo: 0, MasterTableFlag)
Screens: Purchase Transportation Book Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate date, ToDate date, BookNumber int, PaperNumber int, PaperStatusID varchar(50), PaperStatusDescriptionEn varchar(250), PaperStatusDescriptionAr varchar(250), PurchDeliveryID int, CustodyByEmpID int, CustodyByEmpFullNameEn varchar(250), CustodyByEmpFullNameAr varchar(250), CreatedUser int, CreatedDate datetime

## PurchaseTransportationOrdersBookStatus  (rows in demo: 8, SetupTableFlag)
Screens: Purchase Transportation Orders Book Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## PurchaseTransportationOrdersBookTemp  (rows in demo: 0)
Screens: Purchase Transportation Orders Book Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, BookNumber int, NumberOfActivePapers int, NumberOfInActivePapers int, NumberOfIssuedPapers int, NumberOfCanceledPapers int, PaperNumber int, PaperStatusID varchar(50), PaperStatusDescriptionEn varchar(50), PaperStatusDescriptionAr varchar(50), ProjectID int, ProjectCode varchar(255), ProjectDescriptionEn nvarchar(510), ProjectDescriptionAr nvarchar(510), PurchDeliveryID int, TransDate datetime, CustodyByEmpID int, CustodyByEmployeeDescriptionEn varchar(250), CustodyByEmployeeDescriptionAr varchar(250), CustodyDate datetime, ReferenceJournalID int, ReferenceJournalTransID int, ReferenceTableName varchar(250), ReferenceTableRecordID int
Links: RptID -> PurchaseTransportationOrdersBookRpt.ID

## PurchaseTransportationOrdersBooks  (rows in demo: 0)
Screens: Transportation Orders Books / دفاتر اوامر التحميل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), Date datetime, BookStatusID varchar(50), BookNumber int, PapersStart int, PapersCount int, CustodyByEmpID int, CustodyDate datetime, NumberOfActivePapers int, NumberOfInActivePapers int, NumberOfIssuedPapers int, NumberOfCanceledPapers int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## PurchaseTypes  (rows in demo: 2, SetupTableFlag)
Screens: Purchase Type / نوع الشراء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Purchase bit, Sales bit, Returned bit, AccountTypeID varchar(50), DebitLedgerAccountID int, CreditLedgerAccountID int, InvoiceSeqID int, InvoiceJN int

## Procedures
ConsignmentSummaryRpt_Create
PurchaseAcknowledge_Create
PurchaseAcknowledge_FinalApprove
PurchaseAcknowledge_FirstApprove
PurchaseAcknowledge_Reject
PurchaseBudgetPeriods_Create
PurchaseBudgetRpt_Create
PurchaseBudgetTransfers_Create
PurchaseBudgetTransfers_FinalApprove
PurchaseBudgetTransfers_FirstApprove
PurchaseBudgetTransfers_Reject
PurchaseBudgetTransfers_ReturnBeginStep
PurchaseBudgets_Clear
PurchaseBudgets_Create
PurchaseBudgets_Fetch
PurchaseBudgets_FinalApprove
PurchaseBudgets_Pending
PurchaseBudgets_Reject
PurchaseBudgets_UpdateAutomatic
PurchaseBudgets_Validate
PurchaseContractTrans_Create
PurchaseContracts_Active
PurchaseContracts_Create
PurchaseContracts_Delete
PurchaseContracts_FinalApprove
PurchaseContracts_FirstApprove
PurchaseContracts_InActive
PurchaseContracts_Reject
PurchaseContracts_Validate
PurchaseDeliveryRpt_Create
PurchaseDeliverySummaryRpt_Create
PurchaseDeliveryTrans_Create
PurchaseDelivery_Clear
PurchaseDelivery_Create
PurchaseDelivery_Delete
PurchaseDelivery_Fetch
PurchaseDelivery_FillQty
PurchaseDelivery_FinalApprove
PurchaseDelivery_FirstApprove
PurchaseDelivery_Reject
PurchaseDelivery_ReturnBeginStep
PurchaseDelivery_Revoke
PurchaseDelivery_ToBeInspected
PurchaseDelivery_Validate
PurchaseExtraCostAllocations_Create
PurchaseExtraCostAllocations_CreateAutomatic
PurchaseExtraCostTransDetails_CreateAutomatic
PurchaseExtraCostTrans_Create
PurchaseExtraCosts_Allocation
PurchaseExtraCosts_Allocation_OLD_NEW
PurchaseExtraCosts_Allocation_Old
PurchaseExtraCosts_Clear
PurchaseExtraCosts_Create
PurchaseExtraCosts_CreateVoucher
PurchaseExtraCosts_Delete
PurchaseExtraCosts_Distribution
PurchaseExtraCosts_FinalApprove
PurchaseExtraCosts_FirstApprove
PurchaseExtraCosts_Reject
PurchaseExtraCosts_Return
PurchaseExtraCosts_ReturnBeginStep
PurchaseExtraCosts_Reverse
PurchaseExtraCosts_Validate
PurchaseInvoiceDirectPayments_Create_check
PurchaseInvoiceDirectTrans_Create
PurchaseInvoicePayments_Create
PurchaseInvoicePayments_CreateVoucher
PurchaseInvoicePayments_FinalApprove
PurchaseInvoicePayments_Validate
PurchaseInvoiceTransportersRpt_Create
PurchaseInvoicesDirectTrans_Create
PurchaseInvoicesDirect_AllocateDiscount
PurchaseInvoicesDirect_Create
PurchaseInvoicesDirect_CreateExtraCost
PurchaseInvoicesDirect_CreateVoucher
PurchaseInvoicesDirect_Create_Backup
PurchaseInvoicesDirect_Delete
PurchaseInvoicesDirect_FinalApprove
PurchaseInvoicesDirect_FirstApprove
PurchaseInvoicesDirect_GetProduct
PurchaseInvoicesDirect_Return
PurchaseInvoicesDirect_ReturnBeginStep
PurchaseInvoicesDirect_Revoke
PurchaseInvoicesDirect_Validate
PurchaseInvoicesRpt_Create
PurchaseInvoicesSummaryRpt_Create
PurchaseInvoices_Clear
PurchaseInvoices_Create
PurchaseInvoices_CreateVoucher
PurchaseInvoices_Delete
PurchaseInvoices_FetchDelivery
PurchaseInvoices_FetchTrans
PurchaseInvoices_FinalApprove
PurchaseInvoices_FirstApprove
PurchaseInvoices_Installments
PurchaseInvoices_Reject
PurchaseInvoices_Return
PurchaseInvoices_ReturnBeginStep
PurchaseInvoices_Revoke
PurchaseInvoices_SelectAllDeliveries
PurchaseInvoices_UpdateTransDimension
PurchaseInvoices_Validate
PurchaseOrderClose_Clear
PurchaseOrderClose_Create
PurchaseOrderClose_Fetch
PurchaseOrderClose_FinalApprove
PurchaseOrderClose_Reject
PurchaseOrderClose_Return
PurchaseOrderClose_Revoke
PurchaseOrderClose_SelectAll
PurchaseOrderClose_UnSelectAll
PurchaseOrderTrans_Create
PurchaseOrderTrans_CreateAutomatic
PurchaseOrdersRpt_Create
PurchaseOrdersSummaryRpt_Create
PurchaseOrders_Approve
PurchaseOrders_Create
PurchaseOrders_CreateAutomatic
PurchaseOrders_Delete
PurchaseOrders_FetchSalesOrderTrans
PurchaseOrders_FetchSalesQuotation
PurchaseOrders_FinalApprove
PurchaseOrders_FirstApprove
PurchaseOrders_Matrix
PurchaseOrders_Prepared
PurchaseOrders_Reject
PurchaseOrders_Return
PurchaseOrders_ReturnBeginStep
PurchaseOrders_ReturnLastStep
PurchaseOrders_Revoke
PurchaseOrders_Validate
PurchasePaymentTermsTrans_CreatAutomatic
PurchaseRFQDeadlinesExtension_ApprovedUser
PurchaseRFQDeadlinesExtension_Create
PurchaseRFQDeadlinesExtension_FinalApprove
PurchaseRFQDeadlinesExtension_FirstApprove
PurchaseRFQDeadlinesExtension_Reject
PurchaseRFQDeadlinesExtension_UserApproval
PurchaseRFQDeadlinesExtension_Validate
PurchaseRFQTrans_Create
PurchaseRFQTrans_Fill
PurchaseRFQTrans_Validate
PurchaseRFQVendQuestions_Create
PurchaseRFQVendTrans_Update
PurchaseRFQVendorRpt_Create
PurchaseRFQVendorTransCosts_Create
PurchaseRFQVendorTrans_Accept
PurchaseRFQVendorTrans_AcceptAll
PurchaseRFQVendorTrans_AcceptAll_All
PurchaseRFQVendorTrans_Accept_AllItems
PurchaseRFQVendorTrans_Accept_Validate
PurchaseRFQVendorTrans_Create
PurchaseRFQVendorTrans_ReCalculate
PurchaseRFQVendorTrans_Reverse
PurchaseRFQVendorTrans_ReverseAll
PurchaseRFQVendorTrans_ReverseAllItems
PurchaseRFQVendorTrans_Reverse_CHECK
PurchaseRFQVendorTrans_Validate
PurchaseRFQVendors_AllocateCost
PurchaseRFQVendors_ConfirmPrices
PurchaseRFQVendors_ConfirmPrices_All
PurchaseRFQVendors_Converted
PurchaseRFQVendors_Create
PurchaseRFQVendors_Delete
PurchaseRFQVendors_Fetch Products
PurchaseRFQVendors_FinalApprove
PurchaseRFQVendors_FirstApprove
PurchaseRFQVendors_Reject
PurchaseRFQVendors_Revoke
PurchaseRFQVendors_Seen
PurchaseRFQVendors_SeenValidate
PurchaseRFQVendors_Send
PurchaseRFQVendors_Validate
PurchaseRFQ_Cancel
PurchaseRFQ_CheckAttachment
PurchaseRFQ_Close
PurchaseRFQ_Create
PurchaseRFQ_CreateAcknowledge
PurchaseRFQ_Delete
PurchaseRFQ_FinalApprove
PurchaseRFQ_FirstApprove
PurchaseRFQ_Reject
PurchaseRFQ_Revoke
PurchaseRFQ_Send
PurchaseRFQ_UpdateCostsheet
PurchaseRFQ_UpdateSalesQuotation
PurchaseRFQ_Validate
PurchaseRFQ_VendRFQUpdate
PurchaseRequestTrans_Create
PurchaseRequest_Open
PurchaseRequest_UserApproval
PurchaseRequestsStatusSummary_Create
PurchaseRequestsSummaryRpt_Create
PurchaseRequests_ApprovedUser
PurchaseRequests_Cancel
PurchaseRequests_Create
PurchaseRequests_FinalApprove
PurchaseRequests_FirstApprove
PurchaseRequests_Reject
PurchaseRequests_Return
PurchaseRequests_Validate
PurchaseReturnTrans_Create
PurchaseReturnsRpt_Create
PurchaseReturnsSummaryRpt_Create
PurchaseReturns_Clear
PurchaseReturns_Create
PurchaseReturns_Delete
PurchaseReturns_Fetch
PurchaseReturns_FinalApprove
PurchaseReturns_FirstApprove
PurchaseReturns_Reject
PurchaseReturns_Validate
PurchaseTenderOpening_ApprovedUser
PurchaseTenderOpening_UserApproval
PurchaseTenderOpening_UserApproval_Second
PurchaseTendersOpening_CheckAttachment
PurchaseTendersOpening_CommitteeApproval
PurchaseTendersOpening_Create
PurchaseTendersOpening_FinalApprove
PurchaseTendersOpening_FirstApprove
PurchaseTendersOpening_Reject
PurchaseTendersOpening_Revoke
PurchaseTendersOpening_Validate
PurchaseTransportationOrdersBookPaperTrans_Create
PurchaseTransportationOrdersBookPaperTrans_Delete
PurchaseTransportationOrdersBookPaperTrans_FinalApprove
PurchaseTransportationOrdersBookPaperTrans_FirstApprove
PurchaseTransportationOrdersBookPaperTrans_Reject
PurchaseTransportationOrdersBookPaperTrans_Validate
PurchaseTransportationOrdersBookPapers_Issue
PurchaseTransportationOrdersBookRpt_Create
PurchaseTransportationOrdersBooks_Clear
PurchaseTransportationOrdersBooks_Create
PurchaseTransportationOrdersBooks_Delete
PurchaseTransportationOrdersBooks_FinalApprove
PurchaseTransportationOrdersBooks_FirstApprove
PurchaseTransportationOrdersBooks_PapersGenerate
PurchaseTransportationOrdersBooks_Reject
PurchaseTransportationOrdersBooks_Validate
PurchaseTypes_Create
