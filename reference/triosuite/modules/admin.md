# Triosuite module: Admin

Tables: 61 · procedures: 46

## AdminParameter  (rows in demo: 1, SetupTableFlag)
Screens: Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, LedgerAccountID int, JournalNameID int, DeductionTypeID varchar(255), AdminSimInvoiceSeqID int, AdminSimRequestSeqID int, SIMRequestRelatedExpenseTypeID int, ToolsRequestSeqID int, LeasingContractSeqID int, LeasingTransactionSeqID int, LeasingInvoiceSeqID int, LeasingDeliverySeqID int, LeasingReceiveSeqID int, LeasingTimeSheetJournalSeqID int, LeasingBillingSeq int

## AdminSimAccounts  (rows in demo: 0)
Screens: Sim Accounts / حسابات الشرائح
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendID int, LastInvoiceDate datetime, Note nvarchar(500)

## AdminSimCardLogs  (rows in demo: 0)
Screens: Sim Logs / حركات شريحة اتصال
Columns: ID int NOT NULL, CompanyID int, SimCardID int, ActivityDate datetime, SimCardStatusID varchar(50), SimCardInstallStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, OrgID int, TicketID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: SimCardID -> AdminSimCards.ID

## AdminSimCardPrices  (rows in demo: 0)
Screens: Admin Sim Card Prices / اسعار الشرائح
Columns: ID int NOT NULL, CompanyID int, SimCardID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, MaxCompanyAmount decimal(18,6), MainCurrencyMaxCompanyAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6)
Links: SimCardID -> AdminSimCards.ID

## AdminSimCards  (rows in demo: 0)
Screens: Sim Cards / شريحة اتصال
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SimCardStatusID varchar(50), SimCardInstallStatusID varchar(50), VendID int, SimAccountID int, SimPackageID int, SN varchar(50), EmpID int, OrgID int, DimensionSourceID varchar(50), ActivationDate datetime, TerminationDate datetime, TempDisconnectDate datetime, LastInvoiceDate datetime, SimRequestID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## AdminSimCardsRequests  (rows in demo: 0)
Screens: Sim Request / طلب شريحة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RequestDate datetime, RequisitionStatusID varchar(50), SimCardID int, EmpID int, EmpCode nvarchar(100), OrgID int, ProjectID int, SimPackageID varchar(50), Amount decimal(18,0), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), RequestReasonID varchar(50), OtherRequestReason nvarchar(100), AllowOverBudget bit, Notes varchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## AdminSimInstallStatus  (rows in demo: 6, SetupTableFlag)
Screens: Admin Sim Install Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## AdminSimInvoiceConfirmation  (rows in demo: 0)
Screens: Sim Invoices Confirmation / اعتماد فواتير الشرائح
Columns: ID int NOT NULL, CompanyID int, ConfirmationStatusID varchar(50), VendorID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, SimInvoices varchar(250), OrgID int, ProjectID int, ExceededMaxCompAmount bit, ExceededMaxCompAmountAndIgnored bit, NetTotalCompanyAmount decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## AdminSimInvoiceConfirmationStatus  (rows in demo: 12, SetupTableFlag)
Screens: AdminSimInvoiceConfirmationStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## AdminSimInvoiceConfirmationTrans  (rows in demo: 0)
Screens: Sim Invoice Confirmation Trans / 
Columns: ID int NOT NULL, CompanyID int, ConfirmationID int, SimInvoiceID int, SimInvoiceTransID int, Approved bit, SimID int, SimAccountNumID varchar(50), SimAccountNumber nvarchar(100), SimServiceNumber nvarchar(100), VendID int, VendDescriptionEn nvarchar(100), VendDescriptionAr nvarchar(100), EmpID int, EmpDescriptionEn nvarchar(100), EmpDescriptionAr nvarchar(100), OrgID int, OrgDescriptionEn nvarchar(100), OrgDescriptionAr nvarchar(100), ProjectID varchar(50), ProjectDescriptionEn nvarchar(100), ProjectDescriptionAr nvarchar(100), CompanyAmount decimal(18,6), CurrencyID varchar(50), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyCompanyAmount decimal(18,6), Note nvarchar(500)

## AdminSimInvoiceStatus  (rows in demo: 5, SetupTableFlag)
Screens: Admin Sim Invoice Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## AdminSimInvoiceTrans  (rows in demo: 0)
Screens: Admin Sim Invoice Trans / 
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, InvoiceDate datetime, VendID int, SimAccountID int, PaymentTermID int, VendPostingProfileID int, TaxGroupID int, InvoiceNo varchar(50), TaxExemptionNumber varchar(50), LastInvoiceDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CompanyAmount decimal(18,6), CompanyTaxAmount decimal(18,6), CompanyNetTotalAfterTax decimal(18,6), EmployeeAmount decimal(18,6), EmployeeTaxAmount decimal(18,6), EmployeeNetTotalAfterTax decimal(18,6), CurrencyID varchar(50), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyCompanyAmount decimal(18,6), MainCurrencyCompanyTaxAmount decimal(18,6), MainCurrencyCompanyNetTotalAfterTax decimal(18,6), MainCurrencyEmployeeAmount decimal(18,6), MainCurrencyEmployeeTaxAmount decimal(18,6), MainCurrencyEmployeeNetTotalAfterTax decimal(18,6), Note nvarchar(500)
Links: InvoiceID -> AdminSimInvoices.ID; VendID -> VendTable.ID

## AdminSimInvoiceTransDetails  (rows in demo: 0)
Screens: AdminSimInvoiceTransDetails / ; Admin Sim Invoice Trans Details / Admin Sim Invoice Trans Details
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, InvoiceTransID int, VendID int, SimAccountID int, SimAccountCode varchar(50), InvoiceNo nvarchar(100), SimCardID int, SimCardCode varchar(50), SimCardSN varchar(50), SimCardStatusID varchar(50), SimCardInstallStatusID varchar(50), SimPackageID int, LastInvoiceDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, OrgID int, ProjectID int, IgnoreMaximumCompanyAmount bit, Amount decimal(18,6), InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MaxCompanyAmount decimal(18,6), CompanyAmount decimal(18,6), CompanyTaxAmount decimal(18,6), CompanyNetTotalAfterTax decimal(18,6), EmployeeAmount decimal(18,6), EmployeeTaxAmount decimal(18,6), EmployeeNetTotalAfterTax decimal(18,6), CurrencyID varchar(50), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyMaxCompanyAmount decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyCompanyAmount decimal(18,6), MainCurrencyEmployeeAmount decimal(18,6), MainCurrencyCompanyNetTotalAfterTax decimal(18,6), MainCurrencyEmployeeNetTotalAfterTax decimal(18,6), EmpTransID int, Note nvarchar(500)
Links: InvoiceID -> AdminSimInvoices.ID; InvoiceTransID -> AdminSimInvoiceTrans.ID; VendID -> VendTable.ID

## AdminSimInvoiceTransDetailsImport  (rows in demo: 0)
Screens: Admin Sim Invoice Trans Details Import / 
Columns: ID int NOT NULL, CompanyID int, InvoiceID int, VendID int, VendCode varchar(50), SimAccountID int, SimAccountCode varchar(50), SimCardID int, SimCardCode varchar(50), InvoiceNo nvarchar(100), SimCardSN varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IgnoreMaximumCompanyAmount bit, Amount decimal(18,6), InclusiveTax bit, MaxCompanyAmount decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)

## AdminSimInvoices  (rows in demo: 0)
Screens: Sim Invoices / فاتورة شريحة اتصال
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvoiceDate datetime, InvoiceStatusID varchar(50), Vendors varchar(250), SimCards varchar(250), SimAccounts varchar(250), SimPackages varchar(250), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NetTotal decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CompanyNetTotal decimal(18,6), CompanyTotalTax decimal(18,6), CompanyNetTotalAfterTax decimal(18,6), EmployeeNetTotal decimal(18,6), EmployeeTotalTax decimal(18,6), EmployeeNetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotal decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyCompanyNetTotal decimal(18,0), MainCurrencyCompanyTotalTax decimal(18,6), MainCurrencyCompanyNetTotalAfterTax decimal(18,6), MainCurrencyEmployeeNetTotal decimal(18,6), MainCurrencyEmployeeTotalTax decimal(18,6), MainCurrencyEmployeeNetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## AdminSimInvoicesDimensionsRpt  (rows in demo: 0)
Screens: Sim Invoices Dimensions Rpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, DimensionsGroupDescriptionEn nvarchar(-1), DimensionsGroupDescriptionAr nvarchar(-1), Companies nvarchar(500), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), Employees nvarchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), Vendors nvarchar(500), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), Projects nvarchar(500), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), Organizations nvarchar(500), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), SimPackages nvarchar(500), PackagesDescriptionAr nvarchar(-1), PackagesDescriptionEn nvarchar(-1), SimInvoices nvarchar(500), InvoicesDescriptionEn nvarchar(-1), InvoicesDescriptionAr nvarchar(-1), Sims nvarchar(500), ExceededMaxCompAmount bit, ExceededMaxCompAmountAndIgnored bit, SimAccountNumbers varchar(50)

## AdminSimInvoicesDimensionsTemp  (rows in demo: 0)
Screens: Sim  Invoices Dimensions / كشف توزيع كلف فواتير الشرائح
Columns: ID int NOT NULL, CompanyID int, RptID int, SimID int, EmpID int, EmpDescriptionEn nvarchar(100), EmpDescriptionAr nvarchar(100), VendID int, VendDescriptionEn nvarchar(100), VendDescriptionAr nvarchar(100), ProjectID varchar(50), ProjectDescriptionEn nvarchar(100), ProjectDescriptionAr nvarchar(100), SimPackageID int, PackageDescriptionEn nvarchar(100), PackageDescriptionAR nvarchar(100), OrgID int, OrgDescriptionEn nvarchar(100), OrgDescriptionAr nvarchar(100), SimInvoiceID int, SimAccountNumID varchar(50), SimAccountNumber nvarchar(100), SimServiceNumber nvarchar(100), LedgerAccountID int, CompanyAmount decimal(18,6)
Links: RptID -> AdminSimInvoicesDimensionsRpt.ID

## AdminSimJournalStatus  (rows in demo: 4, SetupTableFlag)
Screens: Admin Sim Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## AdminSimJournalTrans  (rows in demo: 0)
Screens: Admin Sim Journal Trans / حركات الشرائح
Columns: ID int NOT NULL, CompanyID int, SimCardJournalID varchar(255), SimJournalTypeID varchar(50), SimCardID int, VendID int, SimCardPackageID varchar(50), SimCardStatusID varchar(50), SimCardInstallStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), ProjectID varchar(50), EmpID int, OrgID int, ToEmpID int, EmpCode nvarchar(100), ToOrgID int, LastInvoiceDate datetime, SimCardRequestID int, ValidateCheck bit, ValidateNote nvarchar(-1), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## AdminSimJournalTypes  (rows in demo: 9, SetupTableFlag)
Screens: Sim Journal Types / نوع قيد شريحة اتصال
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## AdminSimJournals  (rows in demo: 0)
Screens: Sim Journals / حركات الشرائح
Columns: ID int NOT NULL, CompanyID int, JournalDate datetime, JournalStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), SimRequestID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## AdminSimPackages  (rows in demo: 7, SetupTableFlag)
Screens: Sim Packages / حزم الشرائح
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## AdminSimRequestReasons  (rows in demo: 4, SetupTableFlag)
Screens: Sim Request Reason / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## AdminSimStatus  (rows in demo: 4, SetupTableFlag)
Screens: Admin Sim Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## GenAvailabilityStatus  (rows in demo: 5, SetupTableFlag)
Screens: GenAvailabilityStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## GenCostSheetProductExpensesDetails  (rows in demo: 0)
Screens: CostSheet Product Expenses Details / 
Columns: ID int NOT NULL, CostsheetID int, CostCode varchar(50), ReferenceCostheetID int, WBSCode varchar(50), ExpenseTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TotalExtraCost decimal(18,6), CurrencyID varchar(4), ProductCostSheetID int, ProductCostSheetDetailsID int

## GenCostSheetResourceOverheadCostDetails  (rows in demo: 0)
Screens: Resource Overhead Cost Details / 
Columns: ID int NOT NULL, CompanyID int, RankID int, CostSheetResourceID int, CostSheetResourceDetailsID int, CostSheetID int, WBSCode varchar(50), ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IssuedFor varchar(50), MonthlyAmount decimal(18,6), AllocatedAmount decimal(18,6), TotalResourceCount int, TotalAllocatedAmount decimal(18,6), Notes nvarchar(500)

## GenCostSheetRisksDetails  (rows in demo: 0)
Screens: Risk Analysis Details / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, CostSheetRisksID int, ReferenceCostheetID int, WBSCode varchar(50), EstimatedStartDate datetime, EstimatedEndDate datetime, IdentifiedByID int, OwnerID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ImpactDescription nvarchar(510), Response nvarchar(510), Propability decimal(18,6), Impact decimal(18,6), RiskRating decimal(18,6), Cost decimal(18,6), RiskTime decimal(18,6), ExpectedMonitoryValueCost decimal(18,6), ExpectedMonitoryValueTime decimal(18,6), CurrencyID varchar(4), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetAssetsDetails  (rows in demo: 0)
Screens: Cost sheet Assets Details / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, CostsheetAssetID int, WBSCode varchar(50), JobRoleID int, EstimatedStartDate datetime, EstimatedEndDate datetime, FAID int, ReferenceCostheetID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), UnitCost decimal(18,6), TotalCost decimal(18,6), EstimatedHours decimal(18,2), EstimatedDays decimal(18,6), Usage decimal(18,2), DepreciationCost decimal(18,6), TotalAllocatedCost decimal(18,6), AssetCode varchar(50), UOMID int, DeliveryLocation nvarchar(500), Specefications varchar(50), RemainingQty decimal(18,6), RemainingAmount decimal(18,6), ConsumedQty decimal(18,6), ConsumedAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyTotalAllocatedCost decimal(18,6), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetBOQDetails  (rows in demo: 0)
Screens: SOW Costsheet Details / 
Columns: ID int NOT NULL, CompanyID int, CostSheetID int, CostsheetBOQID int, ReferenceCostheetID int, WBSCode varchar(50), EstimatedStartDate datetime, EstimatedEndDate datetime, ProductGroupID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LongDescription varchar(255), BOQCategoryID int, Qty int, ProductCost decimal(18,6), NetTotalCost decimal(18,6), SaleAmount decimal(18,6), NetTotalSales decimal(18,6), MarkupPercentage decimal(18,6), MarkupAmount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalSalesAfterDiscount decimal(18,6), MarginPercentage decimal(18,6), SalesMarginAmount decimal(18,6), ManualMarkup bit, AvailableQty decimal(18,6), UOMID int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalSalesAfterDiscount decimal(18,6), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetCashFlowCategories  (rows in demo: 5, SetupTableFlag)
Screens: CashFlow Categories / فئات التدفق النقدي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## GenCostsheetControlTypes  (rows in demo: 3, SetupTableFlag)
Screens: Costsheet Control Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(510)

## GenCostsheetControllayersTypes  (rows in demo: 2, SetupTableFlag)
Screens: Control layers Types / أنواع طبقات التحكم
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(510)

## GenCostsheetConvertTo  (rows in demo: 2, SetupTableFlag)
Screens: GenCostsheetConvertTo / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GenCostsheetExpensesDetails  (rows in demo: 0)
Screens: Expenses Cost Sheet Details / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, WBSCode varchar(50), CostsheetExpenseID int, ReferenceCostheetID int, EstimatedStartDate datetime, EstimatedEndDate datetime, CostCode varchar(50), ExpenseTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotal decimal(18,6), AllocateCostOnProducts bit, RemainingQty decimal(18,6), RemainingAmount decimal(18,6), ConsumedQty decimal(18,6), ConsumedAmount decimal(18,6), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetProductsDetails  (rows in demo: 0)
Screens: Products Cost Sheet Details / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, CostsheetProductID int, ReferenceCostheetID int, WBSCode varchar(50), EstimatedStartDate datetime, EstimatedEndDate datetime, CostCode varchar(50), ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LongDescription varchar(255), Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), ExtraCost decimal(18,6), RFQExtraCost decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), AvailableQty decimal(18,6), UOMID int, SelectForRFQ bit, RFQTransID int, RemainingQty decimal(18,6), RemainingAmount decimal(18,6), ConsumedQty decimal(18,6), ConsumedAmount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotal decimal(18,6), ProductCategoryID int, DeliveryLocation nvarchar(3000), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetResourceAllowancesDetails  (rows in demo: 0)
Screens: Costsheet Resource Allowances Details / 
Columns: ID int NOT NULL, CompanyID int, RankID int, CostSheetResourceID int, CostSheetResourceDetailsID int, WBSCode varchar(50), CostSheetID int, AllowanceTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), Amount decimal(18,6), AllocatedAmount decimal(18,6), TotalResourceCount int, TotalAllocatedAmount decimal(18,6), Note nvarchar(500)

## GenCostsheetResourceDetails  (rows in demo: 0)
Screens: Resources Cost Sheet Details / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, WBSCode varchar(50), CostsheetResourceID int, ReferenceCostheetID int, EstimatedStartDate datetime, EstimatedEndDate datetime, JobRoleID int, JobRoleRankID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), OnJobCount int, RecruitmentCount int, BuyOutCount int, TotalResourceCount int, ContractDurationFrom int, ContractDurationTo int, NumberOfWifes int, NumberOfChildren int, Nationalities nvarchar(500), EOSType nvarchar(100), SponsorTransfereApplicable bit, BasicSalaryAmount decimal(18,6), TotalBasicSalaryAmount decimal(18,6), TotalAllowancesAmount decimal(18,6), TotalOverheadAmount decimal(18,6), TotalPackageAmount decimal(18,6), EstimatedHours decimal(18,2), TotalEstimatedHours decimal(18,2), EstimatedDays decimal(18,6), TotalAllocatedCost decimal(18,6), ActualDaysInMonth decimal(18,6), TotalAllocatedBasicSalaryAmount decimal(18,6), TotalAllocatedAllowancesAmount decimal(18,6), TotalAllocatedOverheadAmount decimal(18,6), BasicSalaryDailyCost decimal(18,6), AllowancesDailyCost decimal(18,6), OverheadDailyCost decimal(18,6), CurrencyID varchar(4), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetSubcontractDetails  (rows in demo: 0)
Screens: Subcontract Cost Sheet Details / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, SubcontractID int, ReferenceCostheetID int, WBSCode varchar(50), EstimatedStartDate datetime, EstimatedEndDate datetime, VendID int, EffortTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), TotalDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), TotalAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotal decimal(18,6), RemainingQty decimal(18,6), RemainingAmount decimal(18,6), ConsumedQty decimal(18,6), ConsumedAmount decimal(18,6), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetSubcontractServices  (rows in demo: 0)
Screens: GenCostsheetSubcontractServices / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, ReferenceCostheetID int, CostsheetSubcontractID int, VendID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, Amount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), NetTotal decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6)

## GenCostsheetSubcontractServicesDetails  (rows in demo: 0)
Screens: GenCostsheetSubcontractServicesDetails / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, WBSCode varchar(50), CostsheetSubcontractID int, CostsheetSubcontractDetailsID int, VendID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, Amount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), NetTotal decimal(18,6), TotalDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6)

## GenCostsheetsTemp  (rows in demo: 0)
Screens: GenCostsheetsTemp / 
Columns: ID int NOT NULL, CostsheetID int, CostsheetResourceID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Amount decimal(18,6), AllocatedAmount decimal(18,6), TotalAllocatedAmount decimal(18,6), Temp int, TotalResourceCount int

## GenLeasingBilling  (rows in demo: 0, MasterTableFlag)
Screens: Leasing Billing / فواتير التأجير
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvoiceDate datetime, InvoiceStatusID varchar(50), TransactionDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, LeasingContractID int, NetTotal decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotal decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## GenLeasingBillingContracts  (rows in demo: 0)
Screens: GenLeasingBillingContracts / 
Columns: ID int NOT NULL, CompanyID int, BillID int, CustID int, TaxGroupID int, LeasingContractID int, ContractCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), InvoiceStatusID varchar(50), CustPostingProfileID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## GenLeasingBillingContractsEquipment  (rows in demo: 0)
Screens: GenLeasingBillingContractsEquipment / 
Columns: ID int NOT NULL, CompanyID int, BillID int, BillContractID int, LeasingContractID int, LeasingContractTransID int, EquipmentTypeID varchar(255), EquipmentCode varchar(255), EquipmentID int, DescriptionEn varchar(255), DescriptionAr varchar(255), NoOfDays int, StartDate datetime, EndDate datetime, TotalAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## GenLeasingBillingContractsEquipmentSlices  (rows in demo: 0)
Screens: GenLeasingBillingContractsEquipmentSlices / 
Columns: ID int NOT NULL, CompanyID int, BillID int, BillContractID int, BillEquipmentID int, LeasingContractID int, FromDate date, ToDate date, NoOfDays int, TotalAmount decimal(18,6), AmountPerDay decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), MainCurrencyTotalAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## GenLeasingBillingTypes  (rows in demo: 2, SetupTableFlag)
Screens: GenLeasingBillingTypes / 
Columns: ID varchar(20) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## GenLeasingContracts  (rows in demo: 0, MasterTableFlag)
Screens: leasing Contracts / عقود التأجير
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Code varchar(255), ContractDate datetime, ContractStatusID varchar(50), CustID int, PaymentTermID int, StartDate datetime, EndDate datetime, ActualStartDate datetime, ActualEndDate datetime, PeriodTypeID varchar(255), PeriodValue int, TaxGroupID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), CurrencyID varchar(50), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), CustomerSigneture varbinary, CustomerConfirmationNote nvarchar(1000), LastInvoiceDate datetime, BillingTypeID varchar(255), OtpCode varchar(255), SalesQuotationID int, CreatedUser int, CreatedDate datetime, PostedDate datetime, PostedUser int

## GenLeasingContractsStatus  (rows in demo: 8, SetupTableFlag)
Screens: GenLeasingContractsStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## GenLeasingContractsTechnicalSpecifications  (rows in demo: 0)
Screens: GenLeasingContractsTechnicalSpecifications / 
Columns: ID int NOT NULL, CompanyID int, LeasingContractID int, LeasingContractTransID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SpecificationValue varchar(255), Note nvarchar(500)

## GenLeasingContractsTrans  (rows in demo: 0)
Screens: GenLeasingContractsTransactions / 
Columns: ID int NOT NULL, CompanyID int, LeasingContractID int, TransStatusID varchar(50), EquipmentTypeID varchar(255), EquipmentCode varchar(255), EquipmentID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Amount decimal(18,6), PeriodTypeID varchar(255), PeriodValue int, TotalAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), LastInvoiceDate datetime, ActualStartDate datetime, ActualEndDate datetime, AvailableToPromiseDate datetime
Links: TransStatusID -> GenLeasingContractsTransStatus.ID

## GenLeasingDelivery  (rows in demo: 0, MasterTableFlag)
Screens: Delivery / التسليم
Columns: ID int NOT NULL, CompanyID int, TransactionStatusID varchar(50), Code varchar(255), TransactionDate datetime, DescriptionEn varchar(255), DescriptionAr varchar(255), LeasingContractID int, DeliveryVehicleID int, DriverID int, CustomerSigneture varbinary, CustomerConfirmationNote nvarchar(1000), OtpCode varchar(255), CreatedUser int, CreatedDate datetime, PostedDate datetime, PostedUser int

## GenLeasingDeliveryTrans  (rows in demo: 0)
Screens: GenLeasingDeliveryTrans / 
Columns: ID int NOT NULL, CompanyID int, DeliveryID int, LeasingContractID int, LeasingContractTransID int, SelectFlag bit, EquipmentTypeID varchar(50), EquipmentCode varchar(50), EquipmentID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510)

## GenLeasingReceive  (rows in demo: 0, MasterTableFlag)
Screens: Receive / الاستلام
Columns: ID int NOT NULL, CompanyID int, TransactionStatusID varchar(50), Code varchar(255), TransactionDate datetime, DescriptionEn varchar(255), DescriptionAr varchar(255), ReceiveVehicleID int, DriverID int, LeasingContractID int, CustomerSigneture varbinary, CustomerConfirmationNote nvarchar(1000), OtpCode varchar(255), CreatedUser int, CreatedDate datetime, PostedDate datetime, PostedUser int

## GenLeasingReceiveTechnicalSpecifications  (rows in demo: 0)
Screens: GenLeasingTransactionTechnicalSpecifications / 
Columns: ID int NOT NULL, CompanyID int, LeasingContractID int, LeasingContractTransID int, ReceiveID int, ReceiveTransID int, Note nvarchar(500), DescriptionEn varchar(255), DescriptionAr nvarchar(500), PreviousSpecificationValue varchar(255), CurrentSpecificationValue varchar(255)

## GenLeasingReceiveTrans  (rows in demo: 0)
Screens: GenLeasingReceiveTrans / 
Columns: ID int NOT NULL, CompanyID int, ReceiveID int, LeasingContractID int, LeasingContractTransID int, SelectFlag bit, EquipmentTypeID varchar(255), EquipmentCode varchar(255), EquipmentID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## GenLeasingTechnicalSpecificationTemplateTrans  (rows in demo: 0)
Screens: GenLeasingTechnicalSpecificationTemplateTrans / 
Columns: ID int NOT NULL, CompanyID int, TemplateID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(500)

## GenLeasingTechnicalSpecificationTemplates  (rows in demo: 0, MasterTableFlag)
Screens: Technical Specification Templates / نماذج المواصفات التقنيه
Columns: ID int NOT NULL, EquipmentTypeID varchar(50), CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## GenLeasingTimesheetJournals  (rows in demo: 0, MasterTableFlag)
Screens: Timesheet Journals / دفاتر الجداول الزمنيه
Columns: ID int NOT NULL, CompanyID int, LeasingContractID int, JournalStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr varchar(255), FromDate datetime, ToDate datetime, CreatedUser int, CreatedDate datetime, PostedDate datetime, PostedUser int, TransactionDate datetime, Code varchar(255)

## GenLeasingTimesheetJournalsTrans  (rows in demo: 0)
Screens: GenLeasingTimesheetJournalsTrans / 
Columns: ID int NOT NULL, CompanyID int, JournalID int, LeasingContractID int, LeasingContractTransID int, EquipmentTypeID varchar(255), EquipmentCode varchar(255), EquipmentID int, DescriptionEn varchar(255), DescriptionAr varchar(255), FromDate datetime, ToDate datetime, PeriodValue int, PeriodTypeID varchar(55)

## GenLeasingTransactionStatus  (rows in demo: 8, SetupTableFlag)
Screens: GenLeasingTransactionStatus / 
Columns: ID varchar(20) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## Procedures
AdminSimCardLogs_CreateAutomatic
AdminSimCardPrices_Create
AdminSimCards_Active
AdminSimCards_Create
AdminSimCards_InActive
AdminSimInvoiceConfirmation_Clear
AdminSimInvoiceConfirmation_Create
AdminSimInvoiceConfirmation_Fetch
AdminSimInvoiceConfirmation_FinalApprove
AdminSimInvoiceConfirmation_FirstApprove
AdminSimInvoiceConfirmation_Reject
AdminSimInvoiceConfirmation_Return
AdminSimInvoiceTransDetails_Create
AdminSimInvoiceTrans_Create
AdminSimInvoicesDimensionsRpt_Create
AdminSimInvoicesRpt_Create_BackUp
AdminSimInvoices_Clear
AdminSimInvoices_Create
AdminSimInvoices_CreateVoucher
AdminSimInvoices_Fetch
AdminSimInvoices_FinalApprove
AdminSimInvoices_FirstApprove
AdminSimInvoices_FirstApprove_BackUp
AdminSimInvoices_FirstApprove_OLD
AdminSimInvoices_Import
AdminSimInvoices_Reject
AdminSimInvoices_ReturnBeginStep
AdminSimJournalTrans_Create
AdminSimJournals_Create
AdminSimJournals_FinalApprove
AdminSimJournals_FinalApprove_Backup
AdminSimJournals_FinalApprove_old
AdminSimJournals_FirstApprove
AdminSimJournals_Reject
AdminSimJournals_ReturnBeginStep
AdminSimJournals_Validate
AdminSimRequest_Create
AdminSimRequest_FinalApprove
AdminSimRequest_FirstApprove
AdminSimRequest_Reject
AdminToolsRequestDetails_Create
AdminToolsRequest_Create
AdminToolsRequest_FinalApprove
AdminToolsRequest_FirstApprove
AdminToolsRequest_Reject
AdminToolsRequest_Validate
