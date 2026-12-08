# Triosuite module: Sales

Tables: 245 · procedures: 391

## InsuranceAgreementSource  (rows in demo: 3, SetupTableFlag)
Screens: Insurance Agreement Source / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InsuranceApplyTypes  (rows in demo: 3, SetupTableFlag)
Screens: Insurance Apply Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InsuranceContracts  (rows in demo: 0)
Screens: InsuranceContract / عقد التأمين
Columns: ID int NOT NULL, CompanyID int, CustID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), CustomerPercentage decimal(6,3), CompanyPercentage decimal(6,3), MaxAmountPaidByCustomer decimal(6,3), StartDate datetime, EndDate datetime, Note nvarchar(1000)

## InsuranceCustGroups  (rows in demo: 3, SetupTableFlag)
Screens: Insurance Cust Groups / مجموعات تأمين العملاء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), AgreementSourceID varchar(50), IntermediateLedgerAccountID int, DiscountLedgerAccountID int, Note nvarchar(1000)

## InsuranceInvoiceStatus  (rows in demo: 5, SetupTableFlag)
Screens: Insurance Invoice Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## InsuranceInvoiceTrans  (rows in demo: 0)
Screens: Insurance Invoice Trans / حركات فاتورة التأمين
Columns: ID int NOT NULL, CompanyID int, SaleInvoiceID int, InsuranceInvoiceID int, DescriptionEn varchar(255), DescriptionAr varchar(255), InvoiceAmount decimal(18,6), CustomerAmount decimal(18,6), CompanyAmount decimal(18,6), ConfirmedAmount decimal(18,6), DifferenceAmount decimal(18,6), MainCurrencyDifferenceAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4)

## InsuranceInvoices  (rows in demo: 8, SetupTableFlag)
Screens: Insurance Invoice / فاتورة التأمين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ToDate datetime, DescriptionEn varchar(255), DescriptionAr varchar(255), CustID int, InvoiceStatusID varchar(50), Note varchar(-1), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## InsuranceProductAgreemnts  (rows in demo: 7, SetupTableFlag)
Screens: Insurance Product Agreemnts / اتفاقيات تأمين المنتج
Columns: ID int NOT NULL, CompanyID int, InsuranceCustGroupID int, CustID int, InsuranceContractID int, ApplyTypeID varchar(50), InsuranceProductGroupID int, ProductID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DiscountCustomerPercentage decimal(6,3), DiscountCompanyPercentage decimal(6,3), Note nvarchar(1000)

## InsuranceProductGroups  (rows in demo: 3, SetupTableFlag)
Screens: Insurance Product Groups / مجموعات منتجات التأمين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SaleMerchandisingVisitActions  (rows in demo: 2, SetupTableFlag)
Screens: SaleMerchandisingVisitActions / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SalesAdvertisment  (rows in demo: 0)
Screens: Sales Advertisement / إعلان المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ButtonTextEn varchar(500), ButtonTextAr varchar(500), Active bit, StartDate datetime, EndDate datetime, AdsImage varbinary, UrlLink varchar(-1)

## SalesCommisionConditions  (rows in demo: 2, SetupTableFlag)
Screens: Sales Commission Conditions / شروط عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ConditionalQuery varchar(-1), OrgID int, Active bit

## SalesCommisionProposalDistributions  (rows in demo: 0)
Screens: Sales Commission Proposal Distributions / توزيعات اقتراح عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, ProposalID int, ProposalTransID int, SalesDivisionID int, PositionID int, SalesManID int, CommissionGroupID int, CollectedAmount decimal(18,6), ConsideredSalesAmount decimal(18,6), TotalCommisionAmount decimal(18,6), PositionCommisionPercentage decimal(18,6), PositionCommisionAmount decimal(18,6), EqualShare bit, Note nvarchar(1000)

## SalesCommisionProposalEmpDistributionStatus  (rows in demo: 4, SetupTableFlag)
Screens: Sales Commision Proposal Emp Distribution Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesCommisionProposalEmpDistributions  (rows in demo: 0)
Screens: Sales Commission Proposal Emp Distributions / اقتراح توزيع عمولة المبيعات للموظفين
Columns: ID int NOT NULL, CompanyID int, ProposalID int, ProposalTransID int, ProposalDistributionID int, PositionID int, SalesDivisionID int, CommissionGroupID int, EmpID int, EmpCode varchar(50), EmpName varchar(250), EmpDistributionStatusID varchar(50), AllowanceTypeID int, TotalPositionCommisionAmount decimal(18,6), EmpCommisionPercentage decimal(18,6), EmpCommisionAmount decimal(18,6), ExpenseLedgerAccountID int, PaymentOrderID int, EmpTransID int, Note varchar(250)

## SalesCommisionProposalRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Commission Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), TargetYears varchar(250), TargetYearsDescriptionEn nvarchar(-1), TargetYearsDescriptionAr nvarchar(-1), TargetPeriodYears varchar(250), TargetPeriodYearsDescriptionEn nvarchar(-1), TargetPeriodYearsDescriptionAr nvarchar(-1), SalesDivisions varchar(250), SalesDivisionsDescriptionEn nvarchar(-1), SalesDivisionsDescriptionAr nvarchar(-1)

## SalesCommisionProposalTemp  (rows in demo: 0)
Screens: SalesCommisionProposalTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, ProposalID int, TargetYearID varchar(50), TargetYearDescriptionEn nvarchar(-1), TargetYearDescriptionAr nvarchar(-1), TargetPeriodYearID int, TargetPeriodYearDescriptionEn nvarchar(-1), TargetPeriodYearDescriptionAr nvarchar(-1), SalesDivisionID varchar(-1), SalesDivisionDescriptionEn nvarchar(-1), SalesDivisionDescriptionAr nvarchar(-1), TargetGroupID int, TargetGroupDescriptionEn nvarchar(-1), TargetGroupDescriptionAr nvarchar(-1), SalesManID int, CommissionGroupID int, CommissionGroupDescriptionEn nvarchar(-1), CommissionGroupDescriptionAr nvarchar(-1), TotalSalesAmount decimal(18,6), TotalSalesQty decimal(18,6), CollectedSalesAmount decimal(18,6), ConsideredSalesAmount decimal(18,6), TotalServiceAmount decimal(18,6), TotalServiceQty decimal(18,6), CollectedServiceAmount decimal(18,6), ConsideredServiceAmount decimal(18,6), TargetAmount decimal(18,6), TargetQty decimal(18,6), TotalSalesPercentage decimal(18,6), SalesCommisionAmount decimal(18,6), ServiceCommisionAmount decimal(18,6), FinalCommisionPercentage decimal(18,6), FinalCommisionAmount decimal(18,6), FinalServiceCommisionPercentage decimal(18,6), FinalServiceCommisionAmount decimal(18,6)
Links: RptID -> SalesCommisionProposalRpt.ID

## SalesCommisionProposalTrans  (rows in demo: 0)
Screens: Sales Commission Proposal Trans / حركات اقتراح عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, ProposalID int, SalesDivisionID int, TargetGroupID int, SalesManID int, CommissionGroupID int, TotalSalesAmount decimal(18,6), TotalSalesQty decimal(18,6), CollectedSalesAmount decimal(18,6), ConsideredSalesAmount decimal(18,6), TotalServiceAmount decimal(18,6), TotalServiceQty decimal(18,6), CollectedServiceAmount decimal(18,6), ConsideredServiceAmount decimal(18,6), TargetAmount decimal(18,6), TargetQty decimal(18,6), TotalSalesPercentage decimal(18,6), SalesCommisionAmount decimal(18,6), ServiceCommisionAmount decimal(18,6), AchievedGroup bit, FinalCommisionPercentage decimal(18,6), FinalCommisionAmount decimal(18,6), FinalServiceCommisionPercentage decimal(18,6), FinalServiceCommisionAmount decimal(18,6), Note nvarchar(1000)

## SalesCommisionProposalTransDetails  (rows in demo: 0)
Screens: Sales Commision Proposal Trans Details / تفاصيل حركات اقتراح عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, ProposalID int, ProposalTransID int, InvoiceID int, ProductID int, InvoiceAmount decimal(18,6), InvoiceQty decimal(18,6), ReturnAmount decimal(18,6), ReturnQty decimal(18,6), SalesDivisionID int, TargetGroupID int, PositionID int, SalesManID int, CommisionGroupID int, SourceTable varchar(100), TransDate datetime, TransDueDate datetime, SettledTransDate datetime, LateDay int, SalesCommisionPercentage decimal(18,6), SalesCommisionAmount decimal(18,6), SalesCommisionGracePeriodPercentage decimal(18,6), SalesCommisionGracePeriodAmount decimal(18,6), ServiceCommisionPercentage decimal(18,6), ServiceCommisionAmount decimal(18,6), ServiceCommisionGracePeriodPercentage decimal(18,6), ServiceCommisionGracePeriodAmount decimal(18,6)

## SalesCommisionProposals  (rows in demo: 0)
Screens: Commission Proposal / اقتراح عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProposalDate datetime, StatusID varchar(50), TargetPeriodYearID int, SalesDivisionID varchar(-1), SalesManID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowanceTypeID int, ConditionID int, CreatedUser int, CreatedDate datetime, LedgerVoucherID varchar(250), LedgerAccountID int, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SalesCommissionCalcTypes  (rows in demo: 3, SetupTableFlag)
Screens: Sales Commission Calculation Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(3000)

## SalesCommissionDayRanges  (rows in demo: 11, SetupTableFlag)
Screens: Sales Commission Day Ranges / نطاقات يوم عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, CommissionGroupID int, DayFrom decimal(18,6), DayTo decimal(18,6), CommissionPercentage decimal(18,6), Note nvarchar(3000)

## SalesCommissionGroups  (rows in demo: 2, SetupTableFlag)
Screens: Sales Commission Groups / مجموعات عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CommissionLedgerAccountID int, ExpenseLedgerAccountID int, CalculationTypeID varchar(50), CommissionRangeTypeID varchar(50), ApplyInvoiceReturn bit, ApplyGracePeriod bit, ConsiderPreviousPeriods decimal(18,0), Note nvarchar(3000)
Links: CalculationTypeID -> SalesCommissionCalcTypes.ID

## SalesCommissionNonPaid  (rows in demo: 0, MasterTableFlag)
Screens: Commission Amount / مبلغ العمولة
Columns: ID int NOT NULL, CompanyID int, ProposalID int, SalesDivisionID int, Note varchar(250), NonPaidAmount decimal(18,6)

## SalesCommissionPositions  (rows in demo: 0, MasterTableFlag)
Screens: Sales Commission Positions / مناصب عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, CommissionGroupID int, PositionID int, CommissionPercentage decimal(18,6), SalesSourceID varchar(50), EqualShare bit, Note nvarchar(3000)

## SalesCommissionProposalStatus  (rows in demo: 5, SetupTableFlag)
Screens: Sales Commission Proposal Status / حاله اقتراح عمولة المبيعات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesCommissionRangeTypes  (rows in demo: 2, SetupTableFlag)
Screens: Sales Commission Range Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SalesCommissionRanges  (rows in demo: 7, SetupTableFlag)
Screens: Sales Commission Ranges / نطاق عمولة المبيعات
Columns: ID int NOT NULL, CompanyID int, CommissionGroupID int, SalesSourceID varchar(50), CustGroupID int, CustID int, TargetAmountFrom decimal(18,6), TargetAmountTo decimal(18,6), TargetQtyFrom decimal(18,6), TargetQtyTo decimal(18,6), CommissionPercentage decimal(18,6), Note nvarchar(1000)
Links: CommissionGroupID -> SalesCommissionGroups.ID

## SalesCompetitors  (rows in demo: 0, MasterTableFlag)
Screens: SalesCompetitors / 
Columns: CompetitorID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), CompetitorGroupID int, AccountStatusID varchar(50), Tel varchar(50), Fax varchar(50), WebSite varchar(50), Logo image, Address nvarchar(500), Note nvarchar(100)

## SalesConsignmentAgreementTrans  (rows in demo: 0)
Screens: Consignment Agreement Transactions / حركات اتفاقية رسوم البيع
Columns: ID int NOT NULL, CompanyID int, ConsignmentAgreementID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UOMID int, Qty decimal(18,6), Amount decimal(18,6), ReceivedQty decimal(18,6), SoldQty decimal(18,6), RemainingQty decimal(18,6), ReturnQty decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), Note nvarchar(500)
Links: ProductID -> InvProducts.ID; ConsignmentAgreementID -> SalesConsignmentAgreements.ID

## SalesConsignmentAgreementTransDetails  (rows in demo: 0)
Screens: Consignment Agreement Transactions Details / تفاصيل حركات اتفاقية البيع بالرسم
Columns: ID int NOT NULL, CompanyID int, ConsignmentAgreementID int, ConsignmentAgreementTransID int, ConsignmentTransTypeID varchar(50), TransDate datetime, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, TransUOMID int, UOMID int, TransQty decimal(18,6), PurchaseAmount decimal(18,6), TotalPurchaseAmount decimal(18,6), SalesAmount decimal(18,6), NetTotalSalesBeforeDiscount decimal(18,6), SalesDiscountTotal decimal(18,6), NetTotalSalesAfterDiscount decimal(18,6), SalesTaxAmount decimal(18,6), NetTotalSalesAfterTax decimal(18,6), PurchaseInvoiceID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; ConsignmentAgreementID -> SalesConsignmentAgreements.ID; ConsignmentAgreementTransID -> SalesConsignmentAgreementTrans.ID; ConsignmentTransTypeID -> SalesConsignmentTransTypes.ID

## SalesConsignmentAgreements  (rows in demo: 0)
Screens: Consignment Agreements / اتفاقيات برسم البيع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ConsignmentDate datetime, ConsignmentStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, PaymentTermID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), NetTotal decimal(18,6), MainCurrencyNetTotal decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## SalesConsignmentProductSummary  (rows in demo: 0)
Screens: Consignment Product Summary / ملخص منتجات الاتفاقيات برسوم البيع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255)

## SalesConsignmentReceive  (rows in demo: 0)
Screens: Consignment Recieve / استلامات الاتفاقية برسم البيع
Columns: ID int NOT NULL, CompanyID int, TransDate datetime, TransStatusID varchar(50), ConsignmentAgreementID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SiteID int, StoreID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## SalesConsignmentReceiveTrans  (rows in demo: 0)
Screens: Consignment Recieve Transactions / حركات استلامات الاتفاقية برسم البيع
Columns: ID int NOT NULL, CompanyID int, ConsignmentReceiveID int, ConsignmentAgreementID int, ConsignmentAgreementTransID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UOMID int, Qty decimal(18,6), AgreementQty decimal(18,6), AgreementReceivedQty decimal(18,6), AgreementReturnQty decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; ConsignmentReceiveID -> SalesConsignmentReceive.ID

## SalesConsignmentReturn  (rows in demo: 0)
Screens: Consignment Returns / مسترجعات الاتفاقية برسم البيع
Columns: ID int NOT NULL, CompanyID int, TransDate datetime, TransStatusID varchar(50), ConsignmentAgreementID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SiteID int, StoreID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## SalesConsignmentReturnTrans  (rows in demo: 0)
Screens: Consignment Returns Transactions / حركات مسترجعات الاتفاقية برسم البيع
Columns: ID int NOT NULL, CompanyID int, ConsignmentReturnID int, ConsignmentAgreementID int, ConsignmentAgreementTransID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UOMID int, Qty decimal(18,6), AgreementQty decimal(18,6), AgreementRemainingQty decimal(18,6), AgreementReturnQty decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; ConsignmentReturnID -> SalesConsignmentReturn.ID

## SalesConsignmentStatus  (rows in demo: 5, SetupTableFlag)
Screens: Consignment Status / حالة رسم البيع
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## SalesConsignmentSummaryRpt  (rows in demo: 0)
Screens: Sales Consignment Prerequisites / المتطلبات المسبقة لمبيعات اتفقيات برسم البيع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), DescriptionAr varchar(250), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), AccountCode varchar(250), AccountType nvarchar(100), Agreements varchar(50), AgreementDescriptionEn nvarchar(-1), AgreementDescriptionAr nvarchar(-1)

## SalesConsignmentSummaryTemp  (rows in demo: 0)
Screens: Consignments Summary / ملخص البضاعة برسم البيع
Columns: ID int NOT NULL, CompanyID int, RptID int, Product nvarchar(100), ProductDescriptionEn varchar(250), ProductDescriptionAr nvarchar(500), AgreementQty int, ReceivedQty int, ReminingQty int, ReturnQty int, SoldQty int, Amount decimal(18,6), Currency varchar(15), MainCurrency varchar(15), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), NetTotalAmount decimal(18,6), AgreementID varchar(255), AccountName nvarchar(100), AccountDescriptionAr varchar(250), AccountDescriptionEn varchar(250), AccountID int, AccountCode nvarchar(100)

## SalesConsignmentTransTypes  (rows in demo: 3, SetupTableFlag)
Screens: SalesConsignmentTransTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## SalesContractModificationTrans  (rows in demo: 0)
Screens: Sales Contract Modification Trans / حركات تعديل عقد المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ModificationID int, ProductID int, ProductSpecificationID int, QtyControl bit, AmountControl bit, DiscountControl bit, Qty decimal(18,6), UOMID int, Amount decimal(18,6), CurrencyID varchar(4), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalBeforeDiscount decimal(18,6), NetTotalAfterDiscount decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), DelivaryAddress nvarchar(500), Note nvarchar(500)

## SalesContractModifications  (rows in demo: 0)
Screens: Contract Modifications / تعديلات عقد المبيعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationStatusID varchar(50), ModificationDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, SalesContractID int, SalesContractDate datetime, SiteID int, StoreID int, QtyControl bit, AmountControl bit, DiscountControl bit, NetTotalBeforeDiscount decimal(18,0), DiscountTotal decimal(18,0), NetTotalAfterDiscount decimal(18,0), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## SalesContractStatus  (rows in demo: 7, SetupTableFlag)
Screens: Sales Contract Status / حالة عقود المبيعات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesContractTrans  (rows in demo: 0)
Screens: Sales Contract Trans / حركات عقود البيع
Columns: ID int NOT NULL, CompanyID int, SalesContractID int, ProductID int, ProductSpecificationID int, ProductKitID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), QtyControl bit, AmountControl bit, DiscountControl bit, Qty decimal(18,6), DeliveredQty decimal(18,6), UOMID int, Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), CustProductCode varchar(50), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, ModificationID int, ModificationTransID int, Note nvarchar(500)
Links: SalesContractID -> SalesContracts.ID

## SalesContractTransExcel  (rows in demo: 0)
Screens: SalesContractTransExcel / 
Columns: ID int NOT NULL, CompanyID int, SalesContractID int, CustProductCode varchar(50), ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, Amount decimal(18,6), DiscountPerUnit decimal(18,6)
Links: SalesContractID -> SalesContracts.ID

## SalesContracts  (rows in demo: 0)
Screens: Sales Contracts / عقود المبيعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SalesContractDate datetime, SalesContractStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ApplyOnCustomerChilds bit, CustID int, CustContactID int, SalesContractID int, SalesManID int, ProjectID int, OrgID int, ValidUntil datetime, ContractStartDate datetime, ContractEndDate datetime, ReceiptMethodID int, PaymentTermID int, DeliveryDate datetime, SiteID int, StoreID int, ProductControl bit, QtyControl bit, AmountControl bit, DiscountControl bit, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), DelivaryAddress nvarchar(500), DelivaryPeriod int, SalesQuotationID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: SalesContractStatusID -> SalesContractStatus.ID

## SalesContractsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Contracts Prerequisite / متطلبات عقد المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesContractID int, SalesContractStatus varchar(-1), SalesContractStatusDescriptionEn nvarchar(-1), SalesContractStatusDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime

## SalesContractsSummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Contracts Summary Prerequisite / متطلبات ملخص عقد المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesContractID int, SalesContractStatus varchar(250), SalesContractStatusDescriptionEn nvarchar(-1), SalesContractStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime

## SalesContractsSummaryTemp  (rows in demo: 0)
Screens: Sales Contracts Summary / ملخص عقود المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(510), CustGroupDescriptionEn nvarchar(510), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(510), CustDescriptionAr nvarchar(510), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(510), SalesManDescriptionAr nvarchar(510), SalesContractID int, SalesContractCode varchar(50), SalesContractDate datetime, SalesContractStatusID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TotalQty decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(510)
Links: RptID -> SalesContractsSummaryRpt.ID

## SalesContractsTemp  (rows in demo: 0)
Screens: Sales Contracts Transactions / حركات عقود المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(500), CustGroupDescriptionEn nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), SalesContractID int, SalesContractTransID int, SalesContractCode varchar(50), SalesContractDate datetime, SalesContractStatusID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ProductSpecificationID int, ProductSpecificationDescriptionEn nvarchar(500), ProductSpecificationDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), ContractModificationID int, ContractModificationTransID int, Note nvarchar(500)
Links: RptID -> SalesContractsRpt.ID

## SalesCoordinators  (rows in demo: 0, MasterTableFlag)
Screens: Sales Coordinators / منسقين مبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SalesManID int, CoordinatorID int, SiteID int, StoreID int, CustGroupID int, CustID int, Status varchar(50), CreatedDate datetime, CreatedUser varchar(50)

## SalesCostCategories  (rows in demo: 0, SetupTableFlag)
Screens: Sales Cost Categories / فئات تكاليف المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MaterialsCost bit, ExpensesCost bit, HoursCost bit, Note nvarchar(3000)

## SalesCouponAdjustment  (rows in demo: 0, MasterTableFlag)
Screens: Coupon Adjustment / تعديل القسيمة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AdjustmentDate datetime, AdjustmentStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CouponID int, ExpiryDate datetime, SiteID int, StoreID int, UserID int, CouponStatusID varchar(50), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SalesCouponAdjustmentTrans  (rows in demo: 0)
Screens: Coupon Adjustment Trans / حركات تعديلات الكوبون
Columns: ID int NOT NULL, CompanyID int, Selected bit, CouponID int, Barcode varchar(255), SiteID int, StoreID int, UserID int, ExpiryDate datetime, CouponStatusID varchar(50), ChargeAmount decimal(18,6), UsedAmount decimal(18,6), RemainingAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyRemainingAmount decimal(18,6), CouponAdjustmentID int

## SalesCouponJournals  (rows in demo: 0, MasterTableFlag)
Screens: Coupon Journal / قيد قسيمة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), JournalDate datetime, JournalStatusID varchar(50), JournalTypeID varchar(50), CouponID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountID int, ReceiptAccountCode varchar(50), PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), CouponPriceAmount decimal(18,6), ChargeAmount decimal(18,6), PaymentAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyCouponPriceAmount decimal(18,6), MainCurrencyChargeAmount decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), CashierID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: JournalTypeID -> SalesCouponJournalTypes.ID; CouponID -> SalesCoupons.ID

## SalesCouponLogs  (rows in demo: 0)
Screens: Sales Coupon Logs / سجلات قسيمة المبيعات
Columns: ID int NOT NULL, CompanyID int, TransDate datetime, TransStatusID varchar(50), CouponID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ExpiryDate datetime, CouponPriceAmount decimal(18,6), ChargeAmount decimal(18,6), UsedAmount decimal(18,6), RemainingAmount decimal(18,6), CurrencyID varchar(4), SiteID int, StoreID int, UserID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime

## SalesCouponPrinting  (rows in demo: 0, MasterTableFlag)
Screens: Coupon Printing / طباعة الكوبون
Columns: ID int NOT NULL, CompanyID int, PrintingDate datetime, PrintingStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BarcodePrefix varchar(250), CouponBarcodeStart int, CouponBarcodeCount int, SiteID int, StoreID int, UserID int, ExpiryDate datetime, CouponPriceAmount decimal(18,6), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SalesCouponStatus  (rows in demo: 4, SetupTableFlag)
Screens: Sales Coupon Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesCouponTransfer  (rows in demo: 0, MasterTableFlag)
Screens: Coupon Transfer / نقل الكوبون
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransferDate datetime, TransferStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CouponID int, FromSiteID int, FromStoreID int, FromUserID int, CouponStatus varchar(250), ToSiteID int, ToStoreID int, ToUserID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## SalesCouponTransferTrans  (rows in demo: 0)
Screens: Coupon Transfer Trans / حركات نقل الكوبون
Columns: ID int NOT NULL, CompanyID int, Selected bit, Barcode varchar(50), CouponID int, CouponStatusID varchar(50), ExpiryDate datetime, FromSiteID int, FromStoreID int, FromUserID int, ToSiteID int, ToStoreID int, ToUserID int, ChargeAmount decimal(18,6), UsedAmount decimal(18,6), RemainingAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyRemainingAmount decimal(18,6), CouponTransferID int

## SalesCoupons  (rows in demo: 0)
Screens: Coupons / كوبون
Columns: ID int NOT NULL, CompanyID int, CouponPrintingID int, CouponStatusID varchar(50), Barcode varchar(255), ExpiryDate datetime, CouponPriceAmount decimal(18,6), ChargeAmount decimal(18,6), UsedAmount decimal(18,6), RemainingAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyChargeAmount decimal(18,6), MainCurrencyCouponPriceAmount decimal(18,6), SiteID int, StoreID int, UserID int, EmpID int, CreatedUser int, CreatedDate datetime
Links: EmpID -> HrEmpTable.ID; CouponPrintingID -> SalesCouponPrinting.ID; CouponStatusID -> SalesCouponStatus.ID

## SalesDelivery  (rows in demo: 0)
Screens: Sales Delivery / تسليم المبيعات; My Receives / استلاماتي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SalesDeliveryDate datetime, SalesDeliveryStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, InvoiceCustID int, PaymentTermID int, SalesOrderID int, MaterialTransferOrderID int, SalesContractID int, CloseSO bit, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), NetTotalAfterReturnQty decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), TotalStatisticalUnit decimal(18,6), SiteID int, StoreID int, SalesManID int, OrgID int, ProjectID int, CODAmount decimal(18,6), SendForOverdueApproval bit, Barcode varchar(250), RejectionReasonID int, DelivaryAddress nvarchar(500), MapUrl varchar(250), DeliveryTermID int, DeliveryMethodID int, VehicleID int, DriverID int, PumpVehicleID int, PumpDriverID int, PumpOperatorID int, MaximumAggregateSize varchar(50), SlumpMm varchar(50), SecretCode varchar(50), PlantID int, LoadingTime time, ArrivalTime time, StartPouringTime time, EndPouringTime time, ReturnTime time, AdmixtureBrand int, AdmixtureType int, AdmixtureVendor int, AdmixtureDose varchar(50), StructureElement int, ShipmentID int, AutomaticInvoice bit, OTPCode varchar(50), DeliveryConfirmationID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CustID -> CustTable.ID; DeliveryConfirmationID -> SalesDeliveryConfirmations.ID; SalesDeliveryStatusID -> SalesDeliveryStatus.ID

## SalesDeliveryBookPapers  (rows in demo: 0)
Screens: SalesDeliveryBookPapers / 
Columns: ID int NOT NULL, CompanyID int, BookID int, PaperNumber varchar(50), TransDate datetime, PaperStatusID varchar(50), CustodyByEmpID int, CustodyDate datetime, SiteID int, StoreID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), TransCompanyID int, SalesDeliveryID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## SalesDeliveryBookPapersBalanceRpt  (rows in demo: 0)
Screens: SalesDeliveryBookPapersBalanceRpt / 
Columns: ID int NOT NULL, CompanyID int, FromDate date, ToDate date, BookID int, BookCode varchar(50), PaperID int, PaperNumber varchar(50), PaperStatusID varchar(50), PaperStatusDescriptionEn varchar(50), PaperStatusDescriptionAr varchar(50), AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr varchar(250), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr varchar(250), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1)

## SalesDeliveryBookPapersBalanceTemp  (rows in demo: 0)
Screens: SalesDeliveryBookPapersBalanceTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), Amount decimal(18,6)
Links: RptID -> SalesDeliveryBookPapersBalanceRpt.ID

## SalesDeliveryBookPapersStatementRpt  (rows in demo: 0)
Screens: SalesDeliveryBookPapersStatementRpt / 
Columns: ID int NOT NULL, CompanyID int, FromDate date, ToDate date, BookID int, BookCode varchar(50), PaperStatusID varchar(50), PaperStatusDescriptionEn varchar(50), PaperStatusDescriptionAr nvarchar(100), PaperID int, PaperNumber int, AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr nvarchar(500), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr nvarchar(500), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr nvarchar(-1)

## SalesDeliveryBookPapersStatementTemp  (rows in demo: 0)
Screens: SalesDeliveryBookPapersStatementTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CollectionBookID int, CollectionBookCode varchar(50), CollectionBookNumber int, CollectionPaperID int, CollectionPaperNumber varchar(50), CollectionPaperStatusID varchar(50), CollectionPaperStatusDescriptionEn varchar(50), CollectionPaperStatusDescriptionAr nvarchar(100), AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr nvarchar(500), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr nvarchar(500), AccountCode varchar(50), TransCompanyID int, TransCompanyDescriptionEn varchar(250), TransCompanyDescriptionAr nvarchar(500), ReferenceJournalID int, ReferenceJournalTransID int, ReferenceVoucherID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, JournalStatusID varchar(50), JournalStatusDescriptionEn varchar(50), JournalStatusDescriptionAr nvarchar(100), TransDate datetime, Amount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), CustodyByEmpID int, CustodyByEmployeeDescriptionEn nvarchar(500), CustodyByEmployeeDescriptionAr nvarchar(500), CustodyDate datetime, CashierID int, CashierCode varchar(50), CashierDescriptionEn varchar(250), CashierDescriptionAr nvarchar(500)
Links: RptID -> SalesDeliveryBookPapersStatementRpt.ID

## SalesDeliveryBooks  (rows in demo: 0)
Screens: SalesDeliveryBooks / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), Date datetime, BookStatusID varchar(50), BookNumber int, PapersStart int, PapersCount int, CustodyByEmpID int, CustodyDate datetime, SiteID int, StoreID int, NumberOfActivePapers int, NumberOfInActivePapers int, NumberOfIssuedPapers int, NumberOfRejectedPapers int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## SalesDeliveryCashClosing  (rows in demo: 0)
Screens: Sales Delivery Cash Closing / اغلاق تسليم المبيعات النقدي
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, SalesDeliveryID int, TotalAmount decimal(18,6), TotalProducts decimal(18,6), SalesDeliveyClosingID int
Links: SalesDeliveyClosingID -> SalesDeliveryClosing.ID

## SalesDeliveryClosing  (rows in demo: 0, MasterTableFlag)
Screens: Sales Delivery Closing / اغلاق تسليم المبيعات
Columns: ID int NOT NULL, CompanyID int, ClosingStatusID varchar(50), ClosingDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesManID int, CashierID int, CreatedDate datetime, CreatedUser int, PostedDate datetime, PostedUser int

## SalesDeliveryClosingActions  (rows in demo: 0)
Screens: SalesDeliveryClosingActions / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), RejectionReasonID int

## SalesDeliveryConfirmations  (rows in demo: 0)
Screens: Sales Delivery Confirmations / موافقات توصيل المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Delivered bit

## SalesDeliveryKitRpt  (rows in demo: 0)
Screens: SalesDeliveryKitRpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(510), Companies nvarchar(510), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), FromDate datetime, ToDate datetime, CustGroups varchar(-1), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(-1), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(-1), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(-1), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesOrderID int, SalesDeliveryID int, SalesDeliveryStatus varchar(-1), SalesDeliveryStatusDescriptionEn nvarchar(-1), SalesDeliveryStatusDescriptionAr nvarchar(-1), ProductGroups varchar(-1), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), SalesMans varchar(-1), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(-1), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(-1), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4)

## SalesDeliveryKitTemp  (rows in demo: 0)
Screens: SalesDeliveryKitTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(500), CustGroupDescriptionEn nvarchar(500), CustID int, CustCode nvarchar(100), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), TaxNumber varchar(50), SalesManID int, SalesManCode nvarchar(100), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), SalesOrderID int, SalesOrderTransID int, SalesOrderCode varchar(50), SalesDeliveryID int, SalesDeliveryCode varchar(50), SalesDeliveryTransID int, SalesDeliveryDate datetime, SalesDeliveryStatusID varchar(50), SalesDeliveryStatusDescriptionEn nvarchar(500), SalesDeliveryStatusDescriptionAr nvarchar(500), SalesInquiryID int, SalesInquiryTransID int, ProductGroupID int, ProductGroupDescriptionEn nvarchar(510), ProductGroupDescriptionAr nvarchar(510), ProductKitID int, ProductKitDescriptionEn nvarchar(500), ProductKitDescriptionAr nvarchar(500), ProductID int, ProductCode nvarchar(100), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), QtyOrdered decimal(18,6), Qty decimal(18,6), ReturnQty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), DelivaryAddress nvarchar(500), KitProductID int, KitProductCode nvarchar(100), KitProductDescriptionEn nvarchar(500), KitProductDescriptionAr nvarchar(500), KitUOMID int, KitUOMDescriptionEn nvarchar(500), KitUOMDescriptionAr nvarchar(500), KitQtyFactor decimal(18,6), KitQtyEstimated decimal(18,6), KitQty decimal(18,6), KitMainCurrencyCostTotal decimal(18,6), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, PlantID int, PlantDescriptionEn nvarchar(500), PlantDescriptionAr nvarchar(500), VehicleID int, VehicleDescriptionEn nvarchar(500), VehicleDescriptionAr nvarchar(500), DriverID int, DriverDescriptionEn nvarchar(500), DriverDescriptionAr nvarchar(500), PumpVehicleID int, PumpVehicleDescriptionEn nvarchar(500), PumpVehicleDescriptionAr nvarchar(500), PumpDriverID int, PumpDriverDescriptionEn nvarchar(500), PumpDriverDescriptionAr nvarchar(500), PumpOperatorID int, PumpOperatorDescriptionEn nvarchar(500), PumpOperatorDescriptionAr nvarchar(500), LoadingTime time, ArrivalTime time, StartPouringTime time, EndPouringTime time, ReturnTime time, AdmixtureBrand int, AdmixtureBrandDescriptionEn nvarchar(500), AdmixtureBrandDescriptionAr nvarchar(500), AdmixtureType int, AdmixtureTypeDescriptionEn nvarchar(500), AdmixtureTypeDescriptionAr nvarchar(500), AdmixtureVendor int, AdmixtureVendorDescriptionEn nvarchar(500), AdmixtureVendorDescriptionAr nvarchar(500), AdmixtureDose varchar(50), StructureElement int, StructureElementDescriptionEn nvarchar(500), StructureElementDescriptionAr nvarchar(500), Temp bit, Note nvarchar(500)

## SalesDeliveryProposal  (rows in demo: 0)
Screens: Sales Delivery Proposal / اقتراح لتوصيل المبيعات
Columns: ID int NOT NULL, CompanyID int, ProposalStatusID varchar(50), ProposalDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SalesDeliveryProposalStatus  (rows in demo: 3, SetupTableFlag)
Screens: SalesDeliveryProposalStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nchar(20)

## SalesDeliveryProposalTrans  (rows in demo: 0)
Screens: Sales Delivery Proposal Trans / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, SalesDeliveryID int, SalesDeliveryDate datetime, SalesDeliveryStatusID varchar(50), CustID int, SalesOrderID int, SalesManID int, PaymentTermID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), NetTotalAfterReturnQty decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), SiteID int, StoreID int, DelivaryAddress nvarchar(500), SalesDeliveryProposalID int
Links: SalesDeliveryProposalID -> SalesDeliveryProposal.ID

## SalesDeliveryProposalTransDetails  (rows in demo: 0)
Screens: Sales Delivery Proposal Trans Details / تفاصيل حركات اقتراح تسليمات المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesDeliveryID int, SalesOrderID int, SalesOrderTransID int, ProductID int, UOMID int, QtyOrdered decimal(18,6), QtyDelivered decimal(18,6), QtyUnderDelivery decimal(18,6), QtyReturned decimal(18,6), QtyRemaining decimal(18,6), Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), ReturnQty decimal(18,6), NetTotalAfterReturnQty decimal(18,6), SiteID int, StoreID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), SalesDeliveryProposalID int, SalesDeliveryProposalTransID int
Links: SalesDeliveryProposalID -> SalesDeliveryProposal.ID; SalesDeliveryProposalTransID -> SalesDeliveryProposalTrans.ID

## SalesDeliveryRejectionReasons  (rows in demo: 2, SetupTableFlag)
Screens: Sales Delivery Rejection Reasons / اسباب رفض استلام المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SalesDeliveryReturnClosing  (rows in demo: 0)
Screens: Sales Delivery Return Closing / اغلاق مسترجعات المبيعات المسلمة
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, SalesDeliveryID int, TotalAmount decimal(18,6), TotalProducts decimal(18,6), SalesDeliveyClosingID int, RejectionReasonID int, ClosingActionID varchar(50), Note varchar(250)
Links: SalesDeliveyClosingID -> SalesDeliveryClosing.ID

## SalesDeliveryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Delivery Prerequisite / متطلبات تسليم المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesOrderID int, SalesDeliveryID int, SalesDeliveryStatus varchar(250), SalesDeliveryStatusDescriptionEn nvarchar(-1), SalesDeliveryStatusDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), ProductClassifications varchar(250), ProductClassificationsDescriptionEn nvarchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn nvarchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Brands varchar(250), BrandsDescriptionEn nvarchar(-1), BrandsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime
Links: CurrencyID -> Currencies.ID

## SalesDeliveryStatus  (rows in demo: 8, SetupTableFlag)
Screens: Sales Delivery Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## SalesDeliverySummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Delivery Summary Prerequisite / متطلبات ملخص تسليم المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesOrderID int, SalesDeliveryID int, SalesDeliveryStatus varchar(250), SalesDeliveryStatusDescriptionEn nvarchar(-1), SalesDeliveryStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime

## SalesDeliverySummaryTemp  (rows in demo: 0)
Screens: Sales Delivery Summary / ملخص تسليم المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(510), CustGroupDescriptionEn nvarchar(510), CustID int, CustCode varchar(50), CustDescriptionEn varchar(250), CustDescriptionAr varchar(250), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(510), SalesManDescriptionAr nvarchar(510), SalesDeliveryID int, SalesDeliveryCode varchar(50), SalesDeliveryDate datetime, SalesDeliveryStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), SalesInvoiceAmount decimal(18,6), SalesReturnAmount decimal(18,6), PaymentAmount decimal(18,6), PaymentRemaining decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), VehicleID int, VehicleDescriptionEn nvarchar(510), VehicleDescriptionAr nvarchar(510), DriverID int, DriverDescriptionEn nvarchar(510), DriverDescriptionAr nvarchar(510), PumpVehicleID int, PumpVehicleDescriptionEn nvarchar(510), PumpVehicleDescriptionAr nvarchar(510), PumpDriverID int, PumpDriverDescriptionEn nvarchar(510), PumpDriverDescriptionAr nvarchar(510), PumpOperatorID int, PumpOperatorDescriptionEn nvarchar(510), PumpOperatorDescriptionAr nvarchar(510), Note nvarchar(510)

## SalesDeliveryTemp  (rows in demo: 0)
Screens: Seles Delivery Trans Summary / ملخص حركات ايصال المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(500), CustGroupDescriptionEn nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), SalesOrderID int, SalesOrderTransID int, SalesOrderCode varchar(50), SalesDeliveryID int, SalesDeliveryTransID int, SalesDeliveryCode varchar(50), SalesDeliveryDate datetime, SalesDeliveryStatusID varchar(50), SalesDeliveryStatusDescriptionEn nvarchar(500), SalesDeliveryStatusDescriptionAr nvarchar(500), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), QtyOrdered decimal(18,6), Qty decimal(18,6), InvoiceQty decimal(18,6), ReturnQty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, PlantID int, PlantDescriptionEn nvarchar(500), PlantDescriptionAr nvarchar(500), VehicleID int, VehicleDescriptionEn nvarchar(500), VehicleDescriptionAr nvarchar(500), DriverID int, DriverDescriptionEn nvarchar(500), DriverDescriptionAr nvarchar(500), PumpVehicleID int, PumpVehicleDescriptionEn nvarchar(500), PumpVehicleDescriptionAr nvarchar(500), PumpDriverID int, PumpDriverDescriptionEn nvarchar(500), PumpDriverDescriptionAr nvarchar(500), PumpOperatorID int, PumpOperatorDescriptionEn nvarchar(500), PumpOperatorDescriptionAr nvarchar(500), LoadingTime time, ArrivalTime time, StartPouringTime time, EndPouringTime time, ReturnTime time, AdmixtureBrand int, AdmixtureBrandDescriptionEn nvarchar(500), AdmixtureBrandDescriptionAr nvarchar(500), AdmixtureType int, AdmixtureTypeDescriptionEn nvarchar(500), AdmixtureTypeDescriptionAr nvarchar(500), AdmixtureVendor int, AdmixtureVendorDescriptionEn nvarchar(500), AdmixtureVendorDescriptionAr nvarchar(500), AdmixtureDose varchar(50), StructureElement int, StructureElementDescriptionEn nvarchar(500), StructureElementDescriptionAr nvarchar(500), SalesInvoiceID int, SalesInvoiceTransID int, Note nvarchar(500)
Links: RptID -> SalesDeliveryRpt.ID

## SalesDeliveryTerms  (rows in demo: 0, SetupTableFlag)
Screens: SalesDeliveryTerms / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesDeliveryTime  (rows in demo: 0, MasterTableFlag)
Screens: SalesDeliveryTime / 
Columns: ID int NOT NULL, CompanyID int, DeliveryTermsID int, DeliveryTermsDescriptionEn nvarchar(500), DeliveryTermsDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ShipViaID int, ShipViaDescriptionEn nvarchar(500), ShipViaDescriptionAr nvarchar(500), CountryID varchar(20), DeliveryDays decimal(18,6), CustomClearanceDays decimal(18,6), Note nvarchar(500)

## SalesDeliveryTrans  (rows in demo: 0)
Screens: Sales Delivery Trans / حركات تسليم المبيعات; My Deliveries Transactions / حركات الاستلامات الخاصة بي
Columns: ID int NOT NULL, CompanyID int, SalesDeliveryID int, SalesOrderID int, SalesOrderTransID int, SalesContractID int, SalesContractTransID int, ProductID int, ProductKitID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvDimensionID int, UOMID int, QtyControl bit, QtyOrdered decimal(18,6), QtyDelivered decimal(18,6), QtyUnderDelivery decimal(18,6), QtyReturned decimal(18,6), QtyRemaining decimal(18,6), ReturnQty decimal(18,6), Qty decimal(18,6), Length decimal(18,6), Width decimal(18,6), SecondaryUOMID int, SecondaryUOMQty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), NetTotalAfterReturnQty decimal(18,6), SiteID_SO int, StoreID_SO int, LocationID_SO int, RackID_SO int, ShelfID_SO int, BinID_SO int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), CreatedJournal bit, DelivaryAddress nvarchar(500), CustProductCode varchar(50), Note nvarchar(500)
Links: UOMID -> InvUOM.ID; MainUOMID -> InvUOM.ID; SalesDeliveryID -> SalesDelivery.ID; SalesOrderID -> SalesOrders.ID

## SalesDeliveryTransExcel  (rows in demo: 0)
Screens: SalesDeliveryTransExcel / 
Columns: ID int NOT NULL, CompanyID int, SalesDeliveryID int, SalesDeliverTransID int, CustProductCode varchar(50), ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6)

## SalesDeliveryTransKits  (rows in demo: 0)
Screens: Sales Delivery Trans Kits / حركة تسليم المبيعات للمكونات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesDeliveryID int, SalesDeliveryTransID int, SalesOrderID int, SalesOrderTransID int, SalesContractID int, SalesContractTransID int, ProductID int, ProductKitID int, SubProductID int, QtyFactor decimal(18,6), QtyEstimated decimal(18,6), Qty decimal(18,6), UOMID int, MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), Note nvarchar(510)
Links: UOMID -> InvUOM.ID; MainUOMID -> InvUOM.ID; SalesDeliveryID -> SalesDelivery.ID; SalesDeliveryTransID -> SalesDeliveryTrans.ID; SalesOrderID -> SalesOrders.ID; SalesOrderTransID -> SalesOrderTrans.ID

## SalesDiscounts  (rows in demo: 0)
Screens: Sales Discounts / 
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), CustGroupID int, CustID int, PaymentTermID int, ProductTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, ProductID int, DiscountTypeID int, DiscountPercentage decimal(4,2), SystemDiscount bit, Note nvarchar(1000), CreatedDate datetime, CreatedUser int

## SalesDivisionPOS  (rows in demo: 0, MasterTableFlag)
Screens: Sales Division POS / نقاط البيع لقسم المبيعات
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesDivisionID int, SiteID int, StoreID int, CashierID int, CustID int, DeviceCode varchar(255), Note nvarchar(500)

## SalesDivisionPOSProducts  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, POSID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr varchar(255)

## SalesDivisionPOSSequences  (rows in demo: 0)
Screens: SalesDivisionPOSSequences / 
Columns: ID int NOT NULL, CompanyID int, POSID int, Year int, LastMask nvarchar(500), LastCounter int
Links: POSID -> SalesDivisionPOS.ID

## SalesDivisionPOSShiftStatus  (rows in demo: 5, SetupTableFlag)
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## SalesDivisionPOSShiftTrans  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, ShiftID int, POSID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OpeningQty decimal(18,6), ClosingQty decimal(18,6), ConsumedQty decimal(18,6), UOMID int, Amount nchar(20), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), Note nvarchar(500)

## SalesDivisionPOSShifts  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, POSID int, ShiftStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, StartTime datetime, EndTime datetime, NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyNetTotalAfterTax decimal(18,6), SalesInvoiceID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## SalesDivisionPeriodSummaryRpt  (rows in demo: 0)
Screens: Sales Division Period Summary Prerequsite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, SalesDivisionID int, SiteID int, StoreID int, CashierID int

## SalesDivisionPeriodSummaryTemp  (rows in demo: 0)
Screens: Sales Division Period Summary / تقرير ملخص مبيعات الافرع
Columns: ID int NOT NULL, RptID int, CompanyID int, Description nvarchar(100), Amount float, TransType varchar(50), LevelNumber int, Count int

## SalesDivisionPositions  (rows in demo: 0, MasterTableFlag)
Screens: Sales Division Positions / مناصب قسم المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesDivisionID int, PositionID int, SalesMan bit, IsManager bit, AllowChangePrice bit
Links: SalesDivisionID -> SalesDivisions.ID

## SalesDivisions  (rows in demo: 0, MasterTableFlag)
Screens: Sales Divisions / اقسام المبيعات
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), OrgID int, ManagerID int, VirtualCompanyID int

## SalesEcommerceParameter  (rows in demo: 1, SetupTableFlag)
Screens: Ecommerce Parameter / 
Columns: ID int NOT NULL, CompanyID int, EditableCashFlag bit, ShowSignupFlag bit, TaxInclusiveFlag bit, AllowSignUpVerification bit

## SalesEndingVisitsReasons  (rows in demo: 2, SetupTableFlag)
Screens: Ending Visits Reasons / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SalesExtraCost  (rows in demo: 0)
Screens: Sales Extra Cost / SalesExtraCost
Columns: ID int NOT NULL, CompanyID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), Amount decimal(18,6), PaidByCustomer bit, TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), AmountAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyAmountAfterTax decimal(18,6), InvoiceNo varchar(50), CustPostingProfileID int, VendPostingProfileID int, SalesOrderID int, SalesInvoiceID int, Note nvarchar(500)

## SalesGroupByInvoiceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Group By SI Prerequisite / متطلبات المجموعة حسب فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustID int, CreatedUser int, CreatedDate datetime

## SalesGroupByInvoiceTemp  (rows in demo: 0)
Screens: SalesGroupByInvoiceTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, SalesInvoiceID int, InvoiceCode varchar(50), CustID int, SalesInvoiceDate datetime, SalesManID int, NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4)
Links: RptID -> SalesGroupByInvoiceRpt.ID

## SalesInvoiceAnalysisRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Invoice Analysis Sheet Prerequisite / متطلبات ورقه تحليل فاتورة مبيعات; Sales Invoice Analysis Prerequisite / متطلبات تحليل فاتورة مبيعات; Branch Sales Invoice Analysis Prerequisite / متطلبات تحليل فاتورة مبيعات الفرع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, OrgCategoryID int, SalesDivisionID int, SalesManID int, CustID int, SiteID int, StoreID int, CreatedUser int, CreatedDate datetime
Links: ID -> SalesInvoiceAnalysisRpt.ID; OrgCategoryID -> HrOrgCategories.ID

## SalesInvoiceAnalysisTemp  (rows in demo: 0)
Screens: SalesInvoiceAnalysisTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, Type varchar(50), Code varchar(50), SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), CustID int, CustCode varchar(50), Telephone varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), OrgCategoryID int, SalesDivisionID int, CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTransTotal decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), SalesInvoiceDueDate datetime, SiteID int, SiteNameEn nvarchar(510), SiteNameAr nvarchar(510), StoreID int, StoreNameEn nvarchar(500), StoreNameAr nvarchar(500), SalesManID int, SalesManEn varchar(250), SalesManAr varchar(250), ReceiptAmount decimal(18,6), Qty decimal(18,6), TotalAmount decimal(18,6), MainCurrencyTotalAmount decimal(18,6), ReturnAmount decimal(18,6), TotalCost decimal(18,6), Margin decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: RptID -> SalesInvoiceAnalysisRpt.ID; OrgCategoryID -> HrOrgCategories.ID

## SalesInvoiceDeliveries  (rows in demo: 0)
Screens: Sales Invoice Deliveries / تسليم فواتير البيع
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, SalesInvoiceID int, SalesContractID int, SalesOrderID int, SalesDeliveryID int, SalesDeliveryDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, InvoiceCustID int, PaymentTermID int, OrgID int, ProjectID int, CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), NetTotalAfterReturnQty decimal(18,6)
Links: PaymentTermID -> CashPaymentTerms.ID; SalesInvoiceID -> SalesInvoices.ID; SalesOrderID -> SalesOrders.ID; SalesDeliveryID -> SalesDelivery.ID

## SalesInvoiceDetailsRpt  (rows in demo: 0)
Screens: Sales Invoices Detials Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), SalesInvoices varchar(250), SalesInvoicesDescriptionEn nvarchar(-1), SalesInvoicesDescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime

## SalesInvoiceDetailsTemp  (rows in demo: 0)
Screens: SalesInvoiceDetailsTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, SalesInvoiceID int

## SalesInvoiceImport  (rows in demo: 0)
Screens: Sales Invoice Import / استيراد فاتورة المبيعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn varchar(100), InvoiceImportStatus varchar(50), CreatedUser int, CreatedDate datetime, FromOrderID varchar(250), ToOrderID varchar(250), FromOrderDate datetime, ToOrderDate datetime, ImportDate datetime, SiteID int, StoreID int, SalesDivisionID int

## SalesInvoiceImportDetails  (rows in demo: 0)
Screens: Sales Invoice Import Details / تفاصيل رفع فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, InvoiceImportID int, InvoiceImportTransID int, TransDate datetime, TransStatusID varchar(50), CustID int, VendID int, ServiceType nvarchar(60), CustName nvarchar(500), CustPaymentTermID int, CustPostingProfileID int, CustNumberOfDays int, VendName nvarchar(500), VendPaymentTermID int, VendPostingProfileID int, VendNumberOfDays int, TotalAfterDiscount decimal(18,6), SalesInvoiceID int, EVoucherCode varchar(50), AccountJournalID int, LedgerVoucherID varchar(50)
Links: InvoiceImportID -> SalesInvoiceImport.ID

## SalesInvoiceImportDetailsProduct  (rows in demo: 0)
Screens: Sales Invoice Import Details Product / 
Columns: ID int NOT NULL, CompanyID int, InvoiceImportID int, InvoiceImportTransID int, InvoiceImportDetailsID int, TransDate datetime, TransStatusID varchar(50), ProductID int, ProductCode varchar(50), ProductNameEn varchar(50), ProductNameAr varchar(50), Quantity decimal(18,6), UnitPriceAfterDiscount decimal(18,6), ServiceType nvarchar(60), CustID int, SalesInvoiceID int, SalesInvoiceTransID int
Links: InvoiceImportID -> SalesInvoiceImport.ID; InvoiceImportDetailsID -> SalesInvoiceImportDetails.ID

## SalesInvoiceImportStatus  (rows in demo: 10, SetupTableFlag)
Screens: SalesInvoiceImportStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## SalesInvoiceImportTrans  (rows in demo: 0)
Screens: Sales Invoice Import Trans / حركات رفع فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, Sequence int, OrderNumber varchar(250), TransDate datetime, VendorReference varchar(50), ItemCode varchar(50), Quantity decimal(18,6), UnitPriceBeforeDiscount decimal(18,6), UnitPriceAfterDiscount decimal(18,6), TaxPerc decimal(18,6), TotalAfterDiscount decimal(18,6), CustomerReference varchar(50), InvoiceType int, CostPrice decimal(18,6), DiscountPercentage decimal(18,6), Unit nvarchar(20), Note nvarchar(500), UserName nvarchar(200), CreationDate datetime, ServiceType nvarchar(60), ValidateCheck bit, ValidateNote nvarchar(500), InvoiceImportID int, InvoiceImportDetailsID int, LedgerVoucherID varchar(50), SalesInvoiceID int, SalesInvoiceTransID int, CustID int, ProductID int, VendID int, TransStatusID varchar(50)
Links: InvoiceImportID -> SalesInvoiceImport.ID

## SalesInvoiceImportTransType  (rows in demo: 5, SetupTableFlag)
Screens: SalesInvoiceImportTransType / 
Columns: ID nvarchar(100) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## SalesInvoiceModifications  (rows in demo: 0)
Screens: Invoice Modifications / تعديل فاتورة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, SalesInvoiceID int, CustLCIDPrevious int, CustLCID int, CustPostingProfileIDPrevious int, CustPostingProfileID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReferenceDocumentPrevious varchar(50), ReferenceDatePrevious datetime, ReferenceDocument varchar(50), ReferenceDate datetime, PaymentTermIDPrevious int, PaymentTermID int, SalesInvoiceDueDatePrevious datetime, SalesInvoiceDueDate datetime, SalesDivisionIDPrevious int, SalesDivisionID int, SalesManIDPrevious int, SalesManID int, CustPOPrevious varchar(250), CustPO varchar(250), TrackingNumberPrevious varchar(250), TrackingNumber varchar(250), TaxGroupIDPrevious int, TaxGroupID int, TaxExemptionNumberPrevious varchar(50), TaxExemptionNumber varchar(50), DirectSalesInvoice bit, RetailSalesInvoice bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CustPostingProfileIDPrevious -> CustPostingProfiles.ID; ModificationStatusID -> SalesInvoiceStatus.ID

## SalesInvoicePrePayments  (rows in demo: 0)
Screens: Sales Invoice PrePayments / المدفوعات المسبقه لفواتير البيع
Columns: ID int NOT NULL, CompanyID int, CustID int, SalesInvoiceID int, SalesOrderID int, SalesOrderDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), SalesOrderAmount decimal(18,6), PrePaymentAmount decimal(18,6), PrePaymentSettled decimal(18,6), PrePaymentRemaining decimal(18,6), SettlementAmount decimal(18,6), MainCurrencyPrePaymentAmount decimal(18,6), MainCurrencyPrePaymentSettled decimal(18,6), MainCurrencyPrePaymentRemaining decimal(18,6), MainCurrencySettlementAmount decimal(18,6), CurrentExchangeRate decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime
Links: SalesInvoiceID -> SalesInvoices.ID

## SalesInvoicePromotions  (rows in demo: 0)
Screens: Sales Invoice Promotions / ترويج فاتوره المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesInvoiceID int, RuleID int, PromotionID int, PromotionTypeID varchar(20), SelectFlag bit, ProductID int, Qty decimal(18,8), Amount decimal(18,8), DiscountPercentage decimal(18,8), DiscountAmount decimal(18,8), BenefitTypeID varchar(50), ProductGroupID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), MinimumQty decimal(18,6), BenefitQty decimal(18,6), PromotionNote varchar(-1)

## SalesInvoiceRebuild  (rows in demo: 0)
Screens: Sales Invocie Rebuild / 
Columns: ID int NOT NULL, CompanyID int, RebuildDate datetime, InvoiceRebuildStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromInvoiceDate datetime, ToInvoiceDate datetime, Companies varchar(250), AccountTypeID varchar(50), AccountCodes varchar(250), SalesInvoices varchar(250), Sites varchar(250), Stores varchar(250), SalesDivisions varchar(250), TaxGroups varchar(250), NewTaxGroupID int, NewPaymentTermID int, CreatedUser int, CreatedDate datetime, Note varchar(500)
Links: InvoiceRebuildStatusID -> SalesInvoiceRebuildStatus.ID

## SalesInvoiceRebuildStatus  (rows in demo: 0)
Screens: SalesInvoiceRebuildStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## SalesInvoiceRebuildTrans  (rows in demo: 0)
Screens: SalesInvoiceRebuildTrans / 
Columns: ID int NOT NULL, CompanyID int, SalesInvoiceRebuildID int, SalesInvoiceID int, Code varchar(50), SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), SalesTypeID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, PaymentTermID int, TaxGroupID int, TaxExemptionNumber varchar(50), SalesDivisionID int, DiscountPercentage decimal(18,3), ManualDiscountAmount decimal(18,6), ManualDiscountAllocationTypeID varchar(50), NetTotalBeforeDiscount decimal(18,6), MaxAdditionalDiscount decimal(18,6), DiscountTransTotal decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), SiteID int, StoreID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: SalesInvoiceRebuildID -> SalesInvoiceRebuild.ID; SalesInvoiceID -> SalesInvoices.ID; SalesInvoiceStatusID -> SalesInvoiceStatus.ID

## SalesInvoiceReceipts  (rows in demo: 0)
Screens: My Receipts / إيصالاتي; Sales Invoice Receipts / ايصالات فوترة المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesInvoiceID int, CustID int, CustPostingProfileID int, ReceiptTypeID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CouponID int, ReceiptAmount decimal(18,6), Remaining decimal(18,6), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyReceiptAmount decimal(18,6), LastCardFourDigits varchar(255), ApprovalNumber varchar(255), AccountJournalTransType varchar(255), AccountJournalTransID int, Note nvarchar(500)
Links: AccountJournalTransID -> AccountJournalTrans.ID; ReceiptBankNameID -> BankNames.ID; CustPostingProfileID -> CustPostingProfiles.ID; SalesInvoiceID -> SalesInvoices.ID

## SalesInvoiceReverse  (rows in demo: 0)
Screens: Invoice Reverse / عكس فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReverseDate datetime, ReverseStatusID varchar(50), CustID int, SalesInvoiceID int, ReverseReason int, LedgerVoucherID varchar(50), Note nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: CustID -> CustTable.ID; SalesInvoiceID -> SalesInvoices.ID

## SalesInvoiceReverseReasons  (rows in demo: 2, SetupTableFlag)
Screens: Sales Invoice Reverse Reasons / اسباب عكس فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(3000)

## SalesInvoiceStatus  (rows in demo: 13, SetupTableFlag)
Screens: Sales Invoice Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesInvoiceTrans  (rows in demo: 0)
Screens: Sales Invoice Trans / حركات فاتورة البيع; My Purchase Invoices Transactions / حركات فواتير الشراء الخاصة بي
Columns: ID int NOT NULL, CompanyID int, SalesInvoiceID int, SalesOrderID int, SalesOrderTransID int, SalesDeliveryID int, SalesDeliveryTransID int, SalesContractID int, SalesContractTransID int, SalesInquiryID int, SalesInquiryTransID int, CustID int, InvoiceCustID int, SalesInvoiceTransTypeID varchar(50), ConsignmentAgreementID int, ProductID int, InvDimensionID int, ProductKitID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UOMID int, Qty decimal(18,6), Length decimal(18,6), Width decimal(18,6), AvailableQty decimal(18,6), ReturnQty decimal(18,6), SecondaryUOMID int, SecondaryUOMQty decimal(18,6), SalesAmount decimal(18,6), Amount decimal(18,6), ManualAmountAfterTax decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTypeID int, DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), AdditionalDiscount decimal(18,6), PromotionDiscount decimal(18,6), PromotionDiscountPercentage decimal(18,6), TotalPromotion decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), ManualNetTotalAfterTax decimal(18,6), PurchaseAmount decimal(18,6), TotalPurchaseAmount decimal(18,6), ReceiptAmount decimal(18,6), InstallmentCount int, InstallmentFeePercentage decimal(18,2), InstallmentFeeAmount decimal(18,6), OriginalAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencySalesAmount decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), AvgSales decimal(18,0), UnitCost decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MarginPercentage decimal(18,6), DelivaryAddress nvarchar(500), SalesDivisionID int, SalesManID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, PromotionReferenceID int, CountingTypeID varchar(50), CreatedJournal bit, RetailSalesInvoiceID int, RetailSalesInvoiceTransID int, ReferenceTableName varchar(250), ReferenceTableTransName varchar(250), InsuranceProductGroupID int, DiscountCustomerPercentage decimal(6,3), DiscountCompanyPercentage decimal(6,3), CustomerAmount decimal(18,6), CompanyAmount decimal(18,6), CustomerDiscountAmount decimal(18,6), CompanyDiscountAmount decimal(18,6), CustProductCode varchar(50), InvoiceImportDetailsProductID int, InsuranceNote nvarchar(500), Note nvarchar(500)
Links: CountingTypeID -> InvCountingTypes.ID; SalesDivisionID -> SalesDivisions.ID; SalesInvoiceID -> SalesInvoices.ID; SalesInvoiceTransTypeID -> SalesInvoiceTransTypes.ID; SalesOrderID -> SalesOrders.ID

## SalesInvoiceTransAllRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Invoice Trans All Prerequisite / متطلبات جميع حركات فاتورة البيع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), SalesDivisionID int, InvoiceType varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime

## SalesInvoiceTransAllTemp  (rows in demo: 0)
Screens: SalesInvoiceTransAllTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, InvoiceType varchar(6), Division varchar(250), Organization varchar(250), SalesDivisionID int, SalesDivision varchar(255), InvoiceNo varchar(50), InvoiceDate datetime, CustomerCode varchar(50), CustomerName nvarchar(510), ProductID int, ProductCode varchar(50), ProductDescription nvarchar(510), Brand varchar(50), ProductCategory varchar(255), CurrencyID varchar(4), Qty decimal(20,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), MainCurrencyID varchar(50), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(37,12), MainCurrencyNetTotalAfterTax decimal(38,11), TotalCost decimal(37,12)
Links: RptID -> SalesInvoiceTransAllRpt.ID

## SalesInvoiceTransKits  (rows in demo: 0)
Screens: Sales Invoice Trans Kits / حركة فوترة المبيعات للمكونات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesInvoiceID int, SalesInvoiceTransID int, SalesOrderID int, SalesOrderTransID int, SalesContractID int, SalesContractTransID int, ProductID int, ProductKitID int, SubProductID int, QtyFactor decimal(18,6), QtyEstimated decimal(18,6), Qty decimal(18,6), UOMID int, MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), Note nvarchar(500)
Links: UOMID -> InvUOM.ID; MainUOMID -> InvUOM.ID; SalesInvoiceID -> SalesInvoices.ID; SalesInvoiceTransID -> SalesInvoiceTrans.ID; SalesOrderID -> SalesOrders.ID; SalesOrderTransID -> SalesOrderTrans.ID

## SalesInvoiceTransTypes  (rows in demo: 2, SetupTableFlag)
Screens: SalesInvoiceTransTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(3000)

## SalesInvoices  (rows in demo: 0)
Screens: Sales Invoice / فاتورة مبيعات; Direct Invoice / فاتورة مباشرة; My Sales Invoice / فواتير المبيعات الخاصة بي; All Sales Invoices / جميع فواتير المبيعات; My Direct Invoices / فواتير شرائي المباشر
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), SalesTypeID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, InvoiceNo varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPO varchar(250), CustLCID int, CustContactID int, CustTelephone varchar(50), CustDepartmentID int, CustPostingProfileID int, PaymentTermID int, DeliveryTermID int, DeliveryMethodID int, CustInstallmentTypeID int, SalesInvoiceDueDate datetime, TaxGroupID int, TaxExemptionNumber varchar(50), SalesDivisionID int, SalesQuotationID int, SalesOrderID int, SalesContractID int, SalesManID int, OrgID int, ProjectID int, DiscountPercentage decimal(18,3), ManualDiscountAmount decimal(18,6), ManualDiscountAllocationTypeID varchar(50), ManualDiscountInclusiveTax bit, NetTotalBeforeDiscount decimal(18,6), MaxAdditionalDiscount decimal(18,6), DiscountTransTotal decimal(18,6), PromoDiscountPercent decimal(18,6), PromoDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), ExtraCostAmount decimal(18,6), ExtraCostTaxAmount decimal(18,6), ExtraCostAmountAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyExtraCostAmount decimal(18,6), MainCurrencyExtraCostTaxAmount decimal(18,6), MainCurrencyExtraCostAmountAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), SiteID int, StoreID int, ProductCode varchar(50), MarginPercentage decimal(18,6), AdjustedSalesInvoiceDueDate datetime, ReceiptTypeID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptAmount decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CardLastFourDigits int, CashierID int, CashBookID int, CPN varchar(50), SubmissionDate datetime, ApprovalNumber varchar(50), SalesCommisionProposalID int, TrackingNumber varchar(250), InsuranceCustID int, InsuranceContractID int, InsuranceMemberNo varchar(250), InsuranceConfirmationNo varchar(250), InsuranceInvoiceID int, CustomerPercentage decimal(18,0), CompanyPercentage decimal(18,0), TotalCompanyAmount decimal(18,6), TotalCustomerAmount decimal(18,6), MainCurrencyTotalCompanyAmount decimal(18,6), MainCurrencyTotalCustomerAmount decimal(18,6), ReferenceTableName varchar(50), ReferenceTableTransName varchar(50), VendID int, PurchInvoiceID int, AutomaticSalesInvoice bit, DirectSalesInvoice bit, RetailSalesInvoice bit, RetailSalesInvoiceID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CustContactID -> CustContacts.ID; CustDepartmentID -> CustDepartments.ID; CustPostingProfileID -> CustPostingProfiles.ID; SalesInvoiceStatusID -> SalesInvoiceStatus.ID; SalesOrderID -> SalesOrders.ID

## SalesInvoicesPrintOut  (rows in demo: 0)
Screens: SalesInvoicesPrintOut / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), DescriptionEn nvarchar(1000), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotalAfterDiscount decimal(18,6), ProductCode varchar(50), StoreName nvarchar(500), Phone varchar(250), Fax varchar(250), StoreCode varchar(50), CustName nvarchar(510), Note nvarchar(1000), FirstNameEn nvarchar(100), LastName nvarchar(100), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), PostedUser varchar(50), FamilyNameEn nvarchar(100), PostedDate datetime, CPN varchar(50), Tel varchar(50), PrintCount int, ReceiptMethodID int, CustPONumber varchar(255), PaymentTerm int, CustCode varchar(50), SerialNumbers varchar(-1)

## SalesInvoicesRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Invoices Prerequisite / متطلبات فواتير المبيعات; Sales Invoices Prerequisites / شاشه تقرير متطلبات فواتير البيع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesOrderID int, SalesDeliveryID int, SalesInvoiceID int, SalesInvoiceStatus varchar(250), SalesInvoiceStatusDescriptionEn nvarchar(-1), SalesInvoiceStatusDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductClassifications varchar(250), ProductClassificationsDescriptionEn nvarchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn nvarchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), SalesDivisions varchar(255), SalesDivisionsDescriptionEn varchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), Brands varchar(250), BrandsDescriptionEn nvarchar(-1), BrandsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), OrgID int, CreatedUser int, CreatedDate datetime
Links: CurrencyID -> Currencies.ID

## SalesInvoicesSummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Invoices Summary Prerequisite / متطلبات ملخص فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(250), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesDivisions varchar(255), SalesDivisionsDescriptionEn varchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesOrderID int, SalesDeliveryID int, SalesInvoiceID int, SalesInvoiceStatus varchar(250), SalesInvoiceStatusDescriptionEn nvarchar(-1), SalesInvoiceStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4), OrgID int, CreatedUser int, CreatedDate datetime

## SalesInvoicesSummaryTemp  (rows in demo: 0)
Screens: Sales Invoices Summary / ملخص فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(510), CustGroupDescriptionEn nvarchar(510), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(510), CustDescriptionAr nvarchar(510), InvoiceNo varchar(50), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(510), SalesManDescriptionAr nvarchar(510), SalesInvoiceID int, SalesInvoiceCode varchar(50), SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), SalesInvoiceDueDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SalesDivisionID varchar(-1), SalesDivisionDescriptionEn nvarchar(-1), SalesDivisionDescriptionAr nvarchar(-1), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), SalesReturnAmount decimal(18,6), PaymentAmount decimal(18,6), PaymentRemaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(510)
Links: RptID -> SalesInvoicesSummaryRpt.ID

## SalesInvoicesTemp  (rows in demo: 0)
Screens: Sales Invoices Trans Summary / ملخص حركات فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(500), CustGroupDescriptionEn nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), InvoiceNo varchar(50), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), SalesInvoiceID int, SalesInvoiceCode varchar(50), SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), SalesInvoiceDueDate datetime, SalesInvoiceTransID int, SalesOrderID int, SalesOrderTransID int, SalesOrderCode varchar(50), SalesDeliveryID int, SalesDeliveryTransID int, SalesDeliveryCode varchar(50), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), SalesDivisionID varchar(-1), SalesDivisionDescriptionEn nvarchar(-1), SalesDivisionDescriptionAr nvarchar(-1), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), ReturnQty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: RptID -> SalesInvoicesRpt.ID

## SalesJobRuleMatrix  (rows in demo: 0, MasterTableFlag)
Screens: Sales Job Rule Matrix / مصفوفة الدور الوظيفي للمبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), JobRoleID varchar(50), AdditionalDiscount decimal(18,6), SalesDivisionID varchar(20), QuotationFromAmount decimal(18,6), QuotationToAmount decimal(18,6), Status varchar(10), RestrictSalesDivision bit, Note nvarchar(510)

## SalesJobRuleMatrixDetails  (rows in demo: 0, MasterTableFlag)
Screens: Sales Job Rule Matrix Details / تفاصيل مصفوفة الدور الوظيفي للمبيعات
Columns: ID int NOT NULL, CompanyID int, SalesGroupID int NOT NULL, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CustGroupID int, CustID int, ProductGroupID int, ProductID int, SiteID int, StoreID int, MaximumDiscountPercentage decimal(18,6), MinimumMarginPercentage decimal(18,6)
Links: SalesGroupID -> SalesJobRuleMatrix.ID

## SalesLoyaltyCardTrans  (rows in demo: 0)
Screens: Loyalty Card Trans / حركات بطاقة الولاء
Columns: ID int NOT NULL, CompanyID int, LoyaltyCardID int NOT NULL, TransactionType varchar(20), Points int, CreatedUser int, CreatedDate datetime

## SalesLoyaltyCards  (rows in demo: 0, MasterTableFlag)
Screens: Loyalty Cards / كروت الولاء
Columns: ID int NOT NULL, CompanyID int, CustID int NOT NULL, CardCode varchar(250) NOT NULL, CardStatusID varchar(20), TotalPoints int, UsedPoints int, RemainingPoints int, ExpiryDate datetime, CreatedUser int, CreatedDate datetime

## SalesLoyaltyCardsStatus  (rows in demo: 2, SetupTableFlag)
Screens: Sales Loyalty Card Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesMarking  (rows in demo: 0)
Screens: Sales Marking / علامات المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesOrderID int, SalesOrderTransID int, SalesDeliveryID int, SalesDeliveryTransID int, SalesInvoiceID int, SalesInvoiceTransID int, StockQtyID int, StockQtyTransID int, StockTransactionTypeID varchar(50), Reference varchar(250), ReferenceID int, ReferenceSeq int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, TransDate datetime, TransEnteredDate datetime, Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), Used decimal(18,6), Remaining decimal(18,6), QtyMarking decimal(18,6)

## SalesMerchandising  (rows in demo: 0, MasterTableFlag)
Screens: Merchandising / ميرشاندايزنج
Columns: ID int NOT NULL, CompanyID int, TransactionDate datetime, SalesMerchandisingStatusID varchar(20), SalesManID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ExpiryDate datetime, LoyaltyPoints int, AssignedToCustomers varchar(255), AssignedToCustGroups varchar(255), Note nvarchar(500), CreatedUser int, CreatedDate datetime

## SalesMerchandisingStatus  (rows in demo: 3, SetupTableFlag)
Screens: Sales Merchandising Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## SalesMerchandisingTrans  (rows in demo: 0)
Screens: Sales Merchandising Trans / حركات مبيعات الميرشاندايزنج
Columns: ID int NOT NULL, CompanyID int, SalesMerchandisingTransStatusID varchar(20), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, SalesMerchandisingID int, Comment nvarchar(-1), locationProofImage varbinary, RackImage varbinary

## SalesMerchandisingTransDetails  (rows in demo: 0)
Screens: SalesMerchandisingTransDetails / 
Columns: ID int NOT NULL, CompanyID int, SalesMerchandisingID int, SalesMerchandisingTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProductID int, Qty int, UOMID int

## SalesMerchandisingTransStatus  (rows in demo: 5, SetupTableFlag)
Screens: Sales Merchandising Trans Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## SalesOrderClose  (rows in demo: 0)
Screens: Sales Order Close / اغلاق أمر المبيعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SalesOrderCloseDate datetime, SalesOrderCloseStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesOrderID int, CustGroupID int, CustID int, SalesOrderDate datetime, SalesOrderStatusID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## SalesOrderCloseDetails  (rows in demo: 0)
Screens: Sales Order Close Details / تفاصيل اغلاق أمر المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesOrderCloseID int, Selected bit, SalesOrderID int, SalesOrderDate datetime, SalesOrderStatusID varchar(50), CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: SalesOrderCloseID -> SalesOrderClose.ID

## SalesOrderCloseStatus  (rows in demo: 3, SetupTableFlag)
Screens: Sales Order Close Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## SalesOrderModifications  (rows in demo: 0)
Screens: Order Modifications / تعديلات أمر المبيعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesOrderID int, CustID int, CustPOPrevious varchar(50), CustPO varchar(50), SalesOrderDatePrevious datetime, SalesOrderDate datetime, ValidUntilPrevious datetime, ValidUntil datetime, DeliveryDatePrevious datetime, DeliveryDate datetime, PaymentTermIDPrevious int, PaymentTermID int, CustLCIDPrevious int, CustLCID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## SalesOrderPayments  (rows in demo: 0)
Screens: Sales Order Payments / مدفوعات اوامر المبيعات
Columns: ID int NOT NULL, CompanyID int, PaymentDate datetime, PaymentType varchar(50), Amount decimal(18,6), ReceiptMethodID int, CardNumber nvarchar(500), CouponID int, LoyalityCardID int, LoyaltyPoints decimal(18,6), SalesOrderID int

## SalesOrderStatus  (rows in demo: 9, SetupTableFlag)
Screens: Sales Order Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Sequence int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesOrderTrans  (rows in demo: 0)
Screens: Sales Order Trans / حركات أوامر المبيعات; My Orders Transactions / حركات طلبات الشراء الخاصة بي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesOrderID int, SalesContractID int, SalesContractTransID int, TransactionTypeID varchar(250), ProductID int, ProductCode varchar(50), InvDimensionID int, ProductSpecificationID int, ProductKitID int, Qty decimal(18,6), Length decimal(18,6), Width decimal(18,6), CompanyAvailableQty decimal(18,6), AvailableQty decimal(18,6), ReserveQty decimal(18,6), OnDemandQty decimal(18,6), ReservationIndicatorID varchar(50), UOMID int, Amount decimal(18,6), ManualAmountAfterTax decimal(18,6), UnitCost decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTypeID int, DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), AdditionalDiscount decimal(18,6), CashDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), ManualNetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMReserveQty decimal(18,6), MainUOMAmount decimal(18,6), SecondaryUOMQty decimal(18,6), SecondaryUOMID int, WantedDeliveryDate datetime, DeliveryDate datetime, DelivaryAddress nvarchar(500), CustProductCode varchar(50), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, CreatedJournal bit, AcceptDecimalsInSecondaryUOM bit, Note nvarchar(500)
Links: SalesOrderID -> SalesOrders.ID

## SalesOrderTransDelivery  (rows in demo: 0)
Screens: Sales Order Trans Delivery / 
Columns: ID int NOT NULL, CompanyID int, SalesOrderID int, SalesOrderTransID int, ProductID int, SalesOrderDate datetime, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, AvailableQty decimal(18,6), Qty decimal(18,6), ReserveQty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), DeliverySiteID int, DeliveryStoreID int
Links: SalesOrderTransID -> SalesOrderTrans.ID

## SalesOrderTransDiscounts  (rows in demo: 0)
Screens: Orders Products Discounts / خصومات اوامر المنتجات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), DiscountAmount decimal(18,6), DiscountPercentage decimal(18,6), CashDiscount bit, SalesOrderID int, SalesOrderTransID int, ReferenceDiscountID int

## SalesOrderTransExcel  (rows in demo: 0)
Screens: SalesOrderTransExcel / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, Amount decimal(18,6), SiteID int, StoreID int

## SalesOrderTransModification  (rows in demo: 0)
Screens: Order Trans Modifications / تعديلات حركات أمر المبيعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesOrderID int, SalesOrderTransID int, ProductIDPrevious int, ProductID int, Qty decimal(18,6), NewQty decimal(18,6), AvailableQty decimal(18,6), ReserveQty decimal(18,6), UOMID int, Amount decimal(18,6), NewAmount decimal(18,6), UnitCost decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), WantedDeliveryDate datetime, DeliveryDate datetime, DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, TaxRate decimal(18,6), TaxAmount decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMReserveQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), StatisticalUnit decimal(18,6), TotalStatisticalUnit decimal(18,6), ReferenceTypeID varchar(50), ReferenceDocumentID int, ReferenceRecordID int, CreatedJournal bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ProductIDPrevious -> InvProducts.ID; ProductID -> InvProducts.ID; SalesOrderID -> SalesOrders.ID; SalesOrderTransID -> SalesOrderTrans.ID

## SalesOrderTransModificationStatus  (rows in demo: 4, SetupTableFlag)
Screens: Sales Order Trans Modification Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesOrderTransReservationIndicators  (rows in demo: 0)
Screens: SalesOrderTransReservationIndicators / 
Columns: ID varchar(50), DescriptionEn nvarchar(100), DescriptionAr nvarchar(100)

## SalesOrderTransTypes  (rows in demo: 3, SetupTableFlag)
Screens: Sales Order Trans Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(3000)

## SalesOrders  (rows in demo: 0)
Screens: Sales Orders / أمر المبيعات; My Orders / طلبات الشراء الخاصة بي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesOrderStatusID varchar(50), SalesOrderDate datetime, CustID int, InvoiceCustID int, ReservePriorityTypeID varchar(50), ReserveActionTypeID varchar(50), CustContactID int, CustLCID int, TaxGroupID int, TaxExemptionNumber varchar(50), ReceiptMethodID int, PaymentTermID int, SalesContractID int, SalesQuotationID int, CustDepartmentID int, CustPO varchar(50), SendForOverdueApproval bit, OTPCode varchar(50), ValidUntil datetime, PriorityID int, SendForCreditApproval bit, DeliveryDate datetime, DiscountPercentage decimal(18,3), ManualDiscountAmount decimal(18,6), ManualDiscountAllocationTypeID varchar(50), ManualDiscountInclusiveTax bit, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), PrePaymentAmount decimal(18,6), PrePaymentSettled decimal(18,6), PrePaymentRemaining decimal(18,6), MarginValue decimal(18,6), MarginPercentage decimal(18,6), SiteID int, StoreID int, ProjectID int, OrgID int, ProductCode varchar(50), DeliveryTermID int, DeliveryMethodID int, DelivaryAddress nvarchar(500), SalesDivisionID int, SalesManID int, AcceptDecimalsInSecondaryUOM bit, DeliveryLocation varchar(50), StructureElement int, CreditLimit decimal(18,6), CreditBalance decimal(18,6), UpdateLines bit, AvailableQtyValidation bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500), CreatedSource varchar(20)
Links: ReceiptMethodID -> CashReceiptMethods.ID; CurrencyID -> Currencies.ID; CustContactID -> CustContacts.ID; CustDepartmentID -> CustDepartments.ID; CustID -> CustTable.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; SalesOrderStatusID -> SalesOrderStatus.ID; SalesQuotationID -> SalesQuotations.ID

## SalesOrdersImport  (rows in demo: 0)
Screens: Sales Orders Import / استيراد طلبات الشراء
Columns: ID int NOT NULL, CompanyID int, ImportStatusID varchar(20), ImportDate datetime, DescriptionEn varchar(50), DescriptionAr varchar(50)

## SalesOrdersImportTrans  (rows in demo: 0)
Screens: Sales Orders Import Trans / حركات رفع اوامر المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesOrderDate datetime, SalesOrderCode varchar(50), CustCode varchar(50), ProductCode varchar(50), ProductID int, Barcode varchar(250), Qty decimal(18,6), Amount decimal(18,6), UnitCost decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), SalesOrdersImportID int

## SalesOrdersRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Orders Prerequisite / متطلبات أوامر المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(-1), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(-1), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(-1), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(-1), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesOrderID int, SalesOrderStatus varchar(-1), SalesOrderStatusDescriptionEn nvarchar(-1), SalesOrderStatusDescriptionAr nvarchar(-1), ProductClassifications varchar(250), ProductClassificationsDescriptionEn nvarchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(-1), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn nvarchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), SalesDivisions varchar(255), SalesDivisionsDescriptionEn varchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), Brands varchar(250), BrandsDescriptionEn nvarchar(-1), BrandsDescriptionAr nvarchar(-1), SalesMans varchar(-1), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), Sites varchar(-1), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(-1), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime

## SalesOrdersSummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Orders Summary Prerequisite / متطلبات ملخص أوامر المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(-1), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(-1), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(-1), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(-1), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesDivisions varchar(255), SalesDivisionsDescriptionEn varchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), SalesMans varchar(-1), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesOrderID int, SalesOrderStatus varchar(-1), SalesOrderStatusDescriptionEn nvarchar(-1), SalesOrderStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4)

## SalesOrdersSummaryTemp  (rows in demo: 0)
Screens: Sales Orders Summary / ملخص أوامر المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(510), CustGroupDescriptionEn nvarchar(510), CustID int, CustCode varchar(50), CustDescriptionEn varchar(250), CustDescriptionAr nvarchar(510), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn varchar(250), SalesManDescriptionAr nvarchar(510), SalesOrderID int, SalesOrderCode varchar(50), SalesOrderDate datetime, SalesOrderStatusID varchar(50), SalesDivisionID varchar(-1), SalesDivisionDescriptionEn nvarchar(-1), SalesDivisionDescriptionAr nvarchar(-1), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), SalesDeliveryAmount decimal(18,6), SalesInvoiceAmount decimal(18,6), SalesReturnAmount decimal(18,6), PaymentAmount decimal(18,6), PaymentRemaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(510)
Links: RptID -> SalesOrdersSummaryRpt.ID

## SalesOrdersTemp  (rows in demo: 0)
Screens: Sales Orders Trans Summary / ملخص حركات اوامر المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(500), CustGroupDescriptionEn nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), SalesOrderID int, SalesOrderTransID int, SalesOrderCode varchar(50), SalesOrderDate datetime, SalesOrderStatusID varchar(50), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), DeliveryQty decimal(18,6), InvoiceQty decimal(18,6), ReturnQty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), SalesDivisionID varchar(-1), SalesDivisionDescriptionEn nvarchar(-1), SalesDivisionDescriptionAr nvarchar(-1), LocationID int, RackID int, ShelfID int, BinID int, SalesDeliveryID int, SalesInvoiceID int, SalesDeliveryTransID int, SalesInvoiceTransID int, Note nvarchar(500)
Links: RptID -> SalesOrdersRpt.ID

## SalesPackageTypes  (rows in demo: 3, SetupTableFlag)
Screens: Package Types / انواع الحزم
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Price decimal(18,0), ProductClassifications varchar(250), AllowOnlinePayment bit, PaymentEmailSettingID int, PaymentEmailTemplateID int, QuotationEmailSettingID int, QuotationEmailTemplateID int, Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## SalesParameter  (rows in demo: 1, SetupTableFlag)
Screens: Sales Parameters / متغيرات المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesContractSeqID int, SalesContractModificationSeqID int, SalesRequestSeqID int, SalesQuotationSeqID int, SalesOrderSeqID int, SalesOrderCloseSeqID int, SalesDeliverySeqID int, SalesShipmentSeqID int, SalesInsuranceInvoiceSeqID int, SalesInvoiceSeqID int, SalesInvoiceImportSeqID int, SalesInvoiceDirectSeqID int, SalesInvoiceNoSeqID int, SalesReturnSeqID int, EVoucherJournalVoucherSeqID int, SalesInquirySeqID int, SalesInvoiceReverseSeqID int, CouponTransferSeqID int, CouponJournalsSeqID int, CouponAdjustmentSeqID int, SalesCommisionProposalSeqID int, SalesDeliveryJN int, SalesShipmentJN int, SalesInvoiceJN int, SalesReturnJN int, SalesReturnScrapJN int, SalesInvoiceImportJN int, TransporterMandatory bit, ShipmentAccountTypeID varchar(50), ShipmentAccountID int, UnLoadingAccountTypeID varchar(50), UnLoadingAccountID int, LoadingAccountTypeID varchar(50), LoadingAccountID int, ExtraFeeAccountTypeID varchar(50), ExtraFeeAccountID int, SalesOrderEnforceOTPCode bit, SalesDeliveryEnforceOTPCode bit, IqnoreCreditControlOnSQ bit, IqnoreCreditControlOnSO bit, RestrictInvoiceForSO bit, ReturnToDifferentStore bit, EnableInvoicePaymentTerms bit, AllowMultiInvoicesForInstallments bit, GroupByMaterialAccount bit, GraceCreditAmount decimal(18,6), GroupByTaxAccount bit, SalesOrderModificationSeq int, SalesQuotationModificationSeqID int, ConsignmentAgreementSeqID int, SalesExtraCostJN int

## SalesPaymentTermStatus  (rows in demo: 4, SetupTableFlag)
Screens: Sales Payment Term Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SalesPaymentTermsTrans  (rows in demo: 0)
Screens: Sales Payment Terms Trans / حركات شروط دفع المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesOrderID int, SalesInvoiceID int, SalesInvoiceTransID int, PaymentTermID int, DueDate datetime, Percentage decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceTableRecordTransID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## SalesPaymentTermsTransModifications  (rows in demo: 0)
Screens: Sales Payment Terms Trans Modifications / تعديلات حركات شروط دفع المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesOrderID int, SalesInvoiceID int, ModificationID int, SalesPaymentTermsTransID int, PaymentTermID int, CurrencyID varchar(4), DueDatePrevious datetime, DueDate datetime, PercentagePrevious decimal(18,6), Percentage decimal(18,6), AmountPrevious decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), RemainingPrevious decimal(18,6), Remaining decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmountPrevious decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemainingPrevious decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyRemaining decimal(18,6), Note nvarchar(-1)
Links: SalesInvoiceID -> SalesInvoices.ID; SalesOrderID -> SalesOrders.ID

## SalesPromotionBenefits  (rows in demo: 0, MasterTableFlag)
Screens: Promotion Benefits / فوائد الترويج
Columns: ID int NOT NULL, CompanyID int, PromotionID int, BenefitTypeID varchar(50), ProductGroupID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), FromQty decimal(18,6), ToQty decimal(18,6), BenefitQty decimal(18,6), DiscountPercentage decimal(18,6), DiscountValue decimal(18,6), RuleValuePercentage decimal(18,6), RuleProductID int

## SalesPromotionBenfitType  (rows in demo: 4, SetupTableFlag)
Screens: SalesPromotionBenfitType / ; Promotion Benefit Types / انواع فوائد الترويج
Columns: ID varchar(15) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## SalesPromotionGroups  (rows in demo: 4, SetupTableFlag)
Screens: Promotion Group / مجموعات الترويج
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## SalesPromotionRuleLineGroups  (rows in demo: 1, SetupTableFlag)
Screens: Promotion Rule Line Groups / المجموعات الخطيه لقواعد الترويج
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## SalesPromotionRules  (rows in demo: 4, SetupTableFlag)
Screens: Promotion Rules / قواعد الترويج
Columns: ID int NOT NULL, CompanyID int, PromotionID int, LineTypeID varchar(50), ProductGroupID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ForeachFlag bit, MinimumQty decimal(18,6), MinimumAmount decimal(18,6), LineGroupID varchar(2), QtyBaseFlag bit

## SalesPromotionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Promotion Type / نوع الترويج
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## SalesPromotions  (rows in demo: 0)
Screens: Promotions / الترويج
Columns: ID int NOT NULL, CompanyID int, PromotionGroupID int, Active bit, OnceUsed bit, PromotionTypeID varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), MinimumInvoiceTotal decimal(18,6), FixedLoyaltyPoints int, RatioLoyaltyPointsQty int, RatioPerAmount decimal(18,6), StartDate datetime, EndDate datetime, Saturday bit, Sunday bit, Monday bit, Tuesday bit, Wednesday bit, Thursday bit, Friday bit, SaturdayFrom int, SaturdayTo int, SundayFrom int, SundayTo int, MondayFrom int, MondayTo int, TuesdayFrom int, TuesdayTo int, WednesdayFrom int, WednesdayTo int, ThursdayFrom int, ThursdayTo int, FridayFrom int, FridayTo int

## SalesQuotationConvertTo  (rows in demo: 7, SetupTableFlag)
Screens: Sales Quotation Convert To / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SalesQuotationCosts  (rows in demo: 0)
Screens: Sales Quotation Costs / كلفة تسعيرة المبيعات
Columns: ID int NOT NULL, CompanyID int, SalesQuotationID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), Note nvarchar(500)

## SalesQuotationExcel  (rows in demo: 0)
Screens: Sales Quotation Excel / اكسل عرض السعر
Columns: ID int NOT NULL, ProductID int, ProductCode nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LongDescription varchar(-1), LongDescriptionAr varchar(-1), ProductGroupID int, ProductCategoryID int, Qty decimal(18,6), UOMID int, Amount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), OptionNumber varchar(50), ImportID int, Note nvarchar(500)

## SalesQuotationLostReasons  (rows in demo: 2, SetupTableFlag)
Screens: Sales Quotation Lost Reasons / اسباب فقدان عرض الاسعار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## SalesQuotationModification  (rows in demo: 0)
Screens: Quotation Modification / تعديل عرض الاسعار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatus varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, SalesQuotationID int, SalesQuotationDate datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), SiteID int, StoreID int, ContractTypeID int, PackageTypeID varchar(250), PeriodTypeID varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## SalesQuotationModificationTrans  (rows in demo: 0)
Screens: Sales Quotation Modification Trans / حركات تعديل عرض السعر
Columns: ID int NOT NULL, CompanyID int, ModificationID int, SalesQuotationID int, SalesQuotationTransID int, SalesQuotationVersionID int, SubscriptionContractID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, BrandID int, ClassID int, SizeID int, ColorID int, StyleID int, StrengthID int, ComponentValue varchar(50), ComponentID int, Qty decimal(18,6), AvailableQty decimal(18,6), UOMID int, MainAmount decimal(18,6), Amount decimal(18,6), RentAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), ProductTotalCost decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), AdditionalDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), MainNetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterTax decimal(18,6), ProductCost decimal(18,6), RFQExtraCost decimal(18,6), ExtraCost decimal(18,6), TotalCost decimal(18,6), SalesMargin decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), DeliveryDays int, DelivaryDate datetime, DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MaterialSourcingTypeID int, AdditionalCost decimal(18,6), Note nvarchar(500)

## SalesQuotationNoteTemplates  (rows in demo: 2, SetupTableFlag)
Screens: Sales Quotation Note Templates / قوالب ملاحظة عرض السعر
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(3000)

## SalesQuotationPaymentSchedule  (rows in demo: 0)
Screens: Sales Quotation Payment Schedule / 
Columns: ID int NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DueDate datetime, Percentage decimal(18,6), ScheduledAmount decimal(18,6), Note nvarchar(1000), SalesQuotationID int

## SalesQuotationRFQTypes  (rows in demo: 3, SetupTableFlag)
Screens: SalesQuotationRFQTypes / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## SalesQuotationRpt  (rows in demo: 1, SetupTableFlag)
Screens: Sales Quotation Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(-1), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(-1), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(-1), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(-1), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesQuotationID int, SalesQuotationStatus varchar(-1), SalesQuotationStatusDescriptionEn nvarchar(-1), SalesQuotationStatusDescriptionAr nvarchar(-1), ProductClassifications varchar(255), ProductClassificationsDescriptionEn nvarchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(-1), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(255), ProductCategoriesDescriptionEn nvarchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Brands varchar(255), BrandsDescriptionEn nvarchar(-1), BrandsDescriptionAr nvarchar(-1), SalesMans varchar(-1), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), Sites varchar(-1), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(-1), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4)

## SalesQuotationStatus  (rows in demo: 19, SetupTableFlag)
Screens: Sales Quotation Status / حالة عرض السعر
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesQuotationSummaryRpt  (rows in demo: 1, SetupTableFlag)
Screens: Sales Quotation Summary Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, SalesQuotationID int, CustGroups varchar(-1), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(255), CustomersDescriptionEn varchar(-1), CustomersDescriptionAr nvarchar(-1), PaymentTerms varchar(255), PaymentTermsDescriptionEn varchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesDivisions varchar(255), SalesDivisionsDescriptionEn varchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), SalesMans varchar(255), SalesMansDescriptionEn varchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesQuotationStatus varchar(255), SalesQuotationStatusDescriptionEn varchar(-1), SalesQuotationStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4)

## SalesQuotationSummaryTemp  (rows in demo: 10, SetupTableFlag)
Screens: Sales Quotations Summary / ملخص عروض الاسعار
Columns: ID int NOT NULL, CompanyID int, RptID int, SalesQuotationID int, SalesQuotationCode varchar(50), SalesQuotationStatusID varchar(50), SalesQuotationDate datetime, CustGroupID int, CustGroupDescriptionAr nvarchar(510), CustGroupDescriptionEn nvarchar(510), CustID int, CustCode varchar(50), CustDescriptionEn varchar(250), CustDescriptionAr varchar(250), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn varchar(250), SalesManDescriptionAr varchar(250), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), SalesOrderAmount decimal(18,6), SalesDeliveryAmount decimal(18,6), SalesInvoiceAmount decimal(18,6), SalesReturnAmount decimal(18,6), PaymentAmount decimal(18,6), PaymentRemaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), DeliveryAddress varchar(250), SalesOrderID int, Note nvarchar(510)
Links: RptID -> SalesQuotationSummaryRpt.ID

## SalesQuotationTemp  (rows in demo: 0)
Screens: Sales Quotations Trans Summary / ملخص حركات عروض الاسعار
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(500), CustGroupDescriptionEn nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), SalesQuotationID int, SalesQuotationTransID int, SalesQuotationCode varchar(50), SalesQuotationDate datetime, SalesQuotationStatusID varchar(50), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), OrderQty decimal(18,6), DeliveryQty decimal(18,6), InvoiceQty decimal(18,6), ReturnQty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, RackID int, ShelfID int, BinID int, SalesOrderID int, SalesDeliveryID int, SalesInvoiceID int, SalesOrderTransID int, SalesDeliveryTransID int, SalesInvoiceTransID int, Note nvarchar(500)
Links: RptID -> SalesQuotationRpt.ID

## SalesQuotationTrans  (rows in demo: 0)
Screens: Sales Quotation Trans / حركات عرض أسعار; My Quotations Transactions / حركات عروض الاسعار; Retail Sales Quotation Trans / حركات عرض أسعار
Columns: ID int NOT NULL, CompanyID int, SalesQuotationID int, SalesQuotationVersionID int, SubscriptionContractID int, ProductTemplateID int, OptionNumber varchar(50), ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, BrandID int, ClassID int, SizeID int, ColorID int, StyleID int, StrengthID int, ComponentValue varchar(50), ComponentID int, Qty decimal(18,6), AvailableQty decimal(18,6), UOMID int, MainAmount decimal(18,6), OriginalAmount decimal(18,6), SalesAmount decimal(18,6), Amount decimal(18,6), RentAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), ProductTotalCost decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), AdditionalDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), MainNetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterTax decimal(18,6), WarrantyMonthPeriod int, ProductCost decimal(18,6), RFQExtraCost decimal(18,6), ExtraCost decimal(18,6), TotalCost decimal(18,6), SalesMargin decimal(18,6), Markup decimal(18,0), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), DeliveryDays int, DelivaryDate datetime, DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MaterialSourcingTypeID int, AdditionalCost decimal(18,6), RFQTransID int, CostsheetTransID int, ProductImage varbinary, EquipmentTypeID varchar(50), EquipmentID int, EquipmentCode varchar(50), Note nvarchar(500)
Links: ProductTemplateID -> InvProductTemplates.ID; SalesQuotationID -> SalesQuotations.ID; SalesQuotationVersionID -> SalesQuotationVersions.ID

## SalesQuotationVersions  (rows in demo: 0)
Screens: Sales Quotation Versions / إصدارات عرض الاسعار
Columns: ID int NOT NULL, CompanyID int, SalesQuotationID int, Version int, Description nvarchar(500), CreatedDate datetime, CreatedUser varchar(50)

## SalesQuotations  (rows in demo: 0)
Screens: Sales Quotations / عرض أسعار; My Quotations / عروض الأسعار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SalesQuotationDate datetime, SalesQuotationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountID int, AccountContactID int, CustID int, CustContactID int, CustDeptID int, CustTelephone varchar(50), AllocationTypeID varchar(50), SalesTemplateID int, CopyFromSalesQuotationID int, WarrantyMonthPeriod int, UpdateTransactions bit, SubscriptionContractID int, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), PaymentTermID int, ReceiptMethodID int, CustLCID int, TaxGroupID int, ConvertTo varchar(50), SalesQuotationVersionID int, TargetQuotationDate datetime, ValidUntil datetime, PriorityID int, SubmissionDate datetime, DeliveryLocation varchar(50), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), MaxAdditionalDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), TotalExtraCost decimal(18,6), NetTotal decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), TotalCost decimal(18,6), SalesMargin decimal(18,6), PurchRFQID int, DeliveryDate datetime, DeliveryAddress nvarchar(500), SiteID int, StoreID int, SalesDivisionID int, SalesManID int, SalesCoordinatorID int, CustRFQNumber varchar(50), DeliveryPeriod nvarchar(500), SalesInvoiceID int, HideItemPrice bit, HideTotalAmount bit, LostReason int, ExwLocation nvarchar(500), Round bit, SendForCreditApproval bit, SendForApproval bit, DemoFlag bit, CreditLimit decimal(18,6), CreditBalance decimal(18,6), CompetitorID int, CompetitorDifference decimal(18,0), CompititorDeliveryPeriod decimal(18,0), DeliveryMethodID int, DeliveryTermID int, DelivaryAddress nvarchar(500), Attention nvarchar(500), NoteTemplateID int, CollectiveNote nvarchar(500), LossNote nvarchar(500), CostsheetID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: CustID -> CustTable.ID; SalesQuotationStatusID -> SalesQuotationStatus.ID

## SalesReturnPayments  (rows in demo: 0)
Screens: Sales Return Payments / مدفوعات فواتير الارجاع
Columns: ID int NOT NULL, CompanyID int, SalesReturnID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, BeneficiaryName nvarchar(500), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, CustPostingProfileID int, CurrencyID varchar(4), PaymentAmount decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), Note nvarchar(500)
Links: CustPostingProfileID -> CustPostingProfiles.ID; SalesReturnID -> SalesReturns.ID

## SalesReturnPenalityApproval  (rows in demo: 0, MasterTableFlag)
Screens: SalesReturnPenalityApproval / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), SiteID int, StoreID int, ApprovedByJobRoleID varchar(50)

## SalesReturnPenaltyTypes  (rows in demo: 1, SetupTableFlag)
Screens: Sales Return Penalty / عقوبة مرتجع المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), SiteID int, StoreID int, CustGroupID int, NumberOfDays int, Percentage decimal(18,2)
Links: SiteID -> InvSites.ID; CustGroupID -> CustGroups.ID

## SalesReturnReasons  (rows in demo: 1, MasterTableFlag)
Screens: Sales Return Reasons / اسباب مرتجع المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SalesReturnStatus  (rows in demo: 12, SetupTableFlag)
Screens: Sales Return Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SalesReturnTrans  (rows in demo: 0)
Screens: Sales Return Trans / حركات مرتجع المبيعات; My Returns Transactions / حركات مرتجعاتي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesReturnID int, SalesOrderID int, SalesOrderTransID int, SalesDeliveryID int, SalesDeliveryTransID int, SalesInvoiceID int, SalesInvoiceTransID int, ProductID int, InvDimensionID int, QtyOriginal decimal(18,6), AmountOriginal decimal(18,6), DiscountPerUnitOriginal decimal(18,6), QtyReturned decimal(18,6), QtyRemaining decimal(18,6), Qty decimal(18,6), ScrapQty decimal(18,6), UOMID int, NetTotalBeforeDiscount decimal(18,6), PenaltyAmount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMScrapQty decimal(18,6), MainUOMAmount decimal(18,6), DelivaryAddress nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, CountingTypeID varchar(50), CreatedJournal bit, RetailReturnInvoiceID int, RetailReturnInvoiceTransID int, Note nvarchar(500)
Links: CountingTypeID -> InvCountingTypes.ID; SalesOrderID -> SalesOrders.ID; SalesReturnID -> SalesReturns.ID

## SalesReturns  (rows in demo: 0, MasterTableFlag)
Screens: Sales Returns / مرتجع مبيعات; My Returns / مرتجعاتي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SalesReturnDate datetime, SalesReturnStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, PaymentTermID int, SalesDeliveryID int, SalesInvoiceID int, SiteID int, StoreID int, OrgID int, ProjectID int, SalesDivisionID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), PenaltyAmount decimal(18,6), AdjustedPenality decimal(18,6), NetTotalAfterPenality decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), PaymentAmount decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, BeneficiaryName nvarchar(500), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, SalesManID int, CashierID int, CashBookID int, ReturnReasonID int, ReturnReasonNotes varchar(255), AutomaticInvoice bit, RetailSalesReturn bit, RetailReturnInvoiceID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: CashBookID -> CashBooks.ID; CashierID -> Cashiers.ID; CurrencyID -> Currencies.ID; CustPostingProfileID -> CustPostingProfiles.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; SalesDeliveryID -> SalesDelivery.ID; SalesInvoiceID -> SalesInvoices.ID; SalesReturnStatusID -> SalesReturnStatus.ID; ReturnReasonID -> SalesReturnReasons.ID

## SalesReturnsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Returns Prerequisite / متطلبات مرتجع المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(255), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(255), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(255), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(255), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesDivisions varchar(255), SalesDivisionsDescriptionEn varchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), SalesMans varchar(255), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesOrderID int, SalesDeliveryID int, SalesInvoiceID int, SalesReturnID int, SalesReturnStatus varchar(255), SalesReturnStatusDescriptionEn nvarchar(-1), SalesReturnStatusDescriptionAr nvarchar(-1), ProductClassifications varchar(255), ProductClassificationsDescriptionEn nvarchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(255), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(255), ProductCategoriesDescriptionEn nvarchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), Products varchar(255), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Brands varchar(255), BrandsDescriptionEn nvarchar(-1), BrandsDescriptionAr nvarchar(-1), Sites varchar(255), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(255), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), CurrencyID varchar(4), OrgID int, CreatedUser int, CreatedDate datetime

## SalesReturnsSummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Returns Summary Prerequisite / متطلبات ملخص مرتجع المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(-1), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(-1), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(-1), CustPostingProfilesDescriptionEn nvarchar(-1), CustPostingProfilesDescriptionAr nvarchar(-1), PaymentTerms varchar(-1), PaymentTermsDescriptionEn nvarchar(-1), PaymentTermsDescriptionAr nvarchar(-1), SalesDivisions varchar(255), SalesDivisionsDescriptionEn varchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), SalesMans varchar(-1), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesOrderID int, SalesDeliveryID int, SalesInvoiceID int, SalesReturnID int, SalesReturnStatus varchar(-1), SalesReturnStatusDescriptionEn nvarchar(-1), SalesReturnStatusDescriptionAr nvarchar(-1), CurrencyID varchar(4), OrgID int, CreatedUser int, CreatedDate datetime

## SalesReturnsSummaryTemp  (rows in demo: 0)
Screens: Sales Returns Summary / ملخص مرتجع المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(510), CustGroupDescriptionEn nvarchar(510), CustID int, CustCode varchar(50), CustDescriptionEn varchar(250), CustDescriptionAr varchar(250), TaxNumber varchar(50), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn varchar(250), SalesManDescriptionAr varchar(250), SalesReturnID int, SalesReturnCode varchar(50), SalesReturnDate datetime, SalesReturnStatusID varchar(50), SalesReturnDueDate datetime, SalesDeliveryID int, SalesDeliveryCode varchar(50), SalesInvoiceID int, SalesInvoiceCode varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SalesDivisionID varchar(-1), SalesDivisionDescriptionEn nvarchar(-1), SalesDivisionDescriptionAr nvarchar(-1), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(510)
Links: RptID -> SalesReturnsSummaryRpt.ID

## SalesReturnsTemp  (rows in demo: 0)
Screens: Sales Return Trans Summary / ملخص حركات مرتجع المبيعات
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(510), CustGroupDescriptionEn nvarchar(510), CustID int, CustCode varchar(50), CustDescriptionAr nvarchar(510), CustDescriptionEn nvarchar(510), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn varchar(250), SalesManDescriptionAr varchar(250), SalesOrderID int, SalesOrderTransID int, SalesOrderCode varchar(50), SalesDeliveryID int, SalesDeliveryTransID int, SalesDeliveryCode varchar(50), SalesInvoiceID int, SalesInvoiceTransID int, SalesInvoiceCode varchar(50), SalesReturnID int, SalesReturnTransID int, SalesReturnCode varchar(50), SalesReturnDate datetime, SalesReturnStatusID varchar(50), ProductGroupID int, ProductGroupDescriptionEn nvarchar(510), ProductGroupDescriptionAr nvarchar(510), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(510), ProductDescriptionAr nvarchar(510), SalesDivisionID varchar(-1), SalesDivisionDescriptionEn nvarchar(-1), SalesDivisionDescriptionAr nvarchar(-1), DescriptionAr nvarchar(500), DescriptionEn nvarchar(510), Qty decimal(18,6), UOMID int, UOMDescriptionEn varchar(50), UOMDescriptionAr nvarchar(510), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), SiteID int, SiteDescriptionEn nvarchar(510), SiteDescriptionAr nvarchar(510), StoreID int, StoreDescriptionEn nvarchar(510), StoreDescriptionAr nvarchar(510), Note nvarchar(510)
Links: RptID -> SalesReturnsRpt.ID

## SalesRouteCustomerCalendar  (rows in demo: 0)
Screens: SalesRouteCustomerCalendar / 
Columns: ID int NOT NULL, CompanyID int, RouteCustID int, WeekNumber int, Saturday bit, Sunday bit, Monday bit, Wednesday bit, Tuesday bit, Thursday bit, Friday bit, VisitTime datetime, Note varchar(255)

## SalesRouteCustomers  (rows in demo: 0)
Screens: Sales Route Customers / عملاء مسار البيع
Columns: ID int NOT NULL, CompanyID int, RouteID int, CustID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## SalesRouteDailySchedual  (rows in demo: 0)
Screens: Daily Schedual / الجدول اليومي
Columns: ID int NOT NULL, CompanyID int, DailySchedualDate datetime, StatusID varchar(50), DescriptionEn varchar(255), DescriptionAr varchar(255), CreatedDate datetime, CreatedUser varchar(255), Note varchar(255)
Links: StatusID -> SalesRouteDailySchedualStatus.ID

## SalesRouteDailySchedualStatus  (rows in demo: 4, SetupTableFlag)
Screens: Daily Schedual Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## SalesRouteDailySchedualTrans  (rows in demo: 0)
Screens: Daily Schedual Transactions / حركات الجدول اليومية
Columns: ID int NOT NULL, CompanyID int, DailySchedualID int, DescriptionEn varchar(255), DescriptionAr varchar(255), SalesManID varchar(255), RouteStatusID varchar(50), RouteID int, RouteStartDate datetime, RouteEndDate datetime, RouteStartTime datetime, RouteEndTime datetime, CreatedDate datetime, CreatedUser int
Links: DailySchedualID -> SalesRouteDailySchedual.ID

## SalesRouteDailySchedualTransDetails  (rows in demo: 0)
Screens: Daily Schedual Trans Details / تفاصيل حركات الجدولة اليومية
Columns: ID int NOT NULL, CompanyID int, DailySchedualID int, DailySchedualTransID int, CustID int, DescriptionEn varchar(255), DescriptionAr varchar(255), CheckInTime datetime, CheckOutTime datetime, VisitDuration decimal(18,6), OutOfRoute bit, EndOfVisitReasonID int, MapUrl varchar(-1), CreatedDate datetime, CreatedUser int
Links: DailySchedualID -> SalesRouteDailySchedual.ID; DailySchedualTransID -> SalesRouteDailySchedualTrans.ID

## SalesRouteStatus  (rows in demo: 0)
Screens: SalesRouteStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## SalesRoutes  (rows in demo: 0)
Screens: Sales Route / طريق المبيعات
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(255), DescriptionAr varchar(255), SalesManID int, VehicleID int, Note varchar(500), CreatedUser int, CreatedDate datetime

## SalesSources  (rows in demo: 3, SetupTableFlag)
Screens: Sales Sources / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## SalesSummaryReportRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Summary Report Prerequisite / متطلبات تقرير ملخص المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, SiteID int, StoreID int, CustID int, CreatedUser int

## SalesSummaryReportTemp  (rows in demo: 0)
Screens: SalesSummaryReportTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, FromDate date, ToDate date, SiteID int, SiteCode varchar(50), SiteName nvarchar(500), StoreID int, StoreCode varchar(50), StoreName nvarchar(500), TotalSales decimal(18,6), TotalReturn decimal(18,6), NetTotal decimal(18,6), ServiceSales decimal(18,6), ServiceReturn decimal(18,6), NetServiceSales decimal(18,6), NetBranchSales decimal(18,6)
Links: RptID -> SalesSummaryReportRpt.ID

## SalesTarget  (rows in demo: 0, MasterTableFlag)
Screens: Sales Target / هدف المبيعات
Columns: ID int NOT NULL, CompanyID int, TargetYearID int, TargetPeriodYearID int, PermanentFlag bit, TargetGroupID int, CommissionGroupID int, SalesDivisionID int, SalesManID int, CustGroupID int, CustID int, TargetAmount decimal(18,6), TargetQty decimal(18,0), CreatedUser int, CreatedDate datetime, Note nvarchar(3000)

## SalesTargetGroups  (rows in demo: 2, SetupTableFlag)
Screens: Sales Target Group / مجموعه هدف المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note varchar(-1)

## SalesTargetSources  (rows in demo: 2, SetupTableFlag)
Screens: Sales Target Sources / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## SalesTargetYearPeriods  (rows in demo: 0, MasterTableFlag)
Screens: Sales Target Year Periods / فترات سنوات المبيعات المستهدفة
Columns: ID int NOT NULL, CompanyID int, TargetYearID int, FromDate datetime, ToDate datetime, DescriptionEn varchar(250), DescriptionAr nvarchar(500), CopyFromPeriodID varchar(50), Note nvarchar(3000)
Links: TargetYearID -> SalesTargetYears.ID

## SalesTargetYears  (rows in demo: 4, SetupTableFlag)
Screens: Sales Target Years / سنوات المبيعات المستهدفة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## SalesTargetsPrerequisit  (rows in demo: 0, MasterTableFlag)
Screens: Sales Targets Prerequisite / متطلبات أهداف المبيعات
Columns: ID int NOT NULL, CompanyID int, TargetedYearID int, TargetedYearPeriodID int, SalesDivisionID int, CreatedDate datetime

## SalesTargetsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Targets Report / تقرير أهداف المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), RptID int, TargetYearID int, TargetYearPeriodsID int, SalesDevisionID varchar(50), SalesTargetGroupID varchar(50), SalesTargetID varchar(50), SalesTotalAmount decimal(18,6), SalesTargetAmount decimal(18,6), SalesTargetDeferenceAmount decimal(18,6), SalesTargetAchievementPercentage varchar(150), SalesConsideredAmount decimal(18,6), CommisionGroupID varchar(150), CommisionPercentage decimal(18,6), CommisionAmount decimal(18,6), SalesDivisionCode varchar(50)
Links: RptID -> SalesTargetsPrerequisit.ID

## SalesTemplateDetails  (rows in demo: 0)
Screens: Sales Template Details / تفاصيل قالب المبيعات
Columns: ID int NOT NULL, CompanyID int, TemplateID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UOMID int, Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), Note nvarchar(1000)

## SalesTemplates  (rows in demo: 0)
Screens: Sales Templates / قوالب المبيعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## SalesTypes  (rows in demo: 2, SetupTableFlag)
Screens: Sales Type / نوع البيع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Purchase bit, Sales bit, Returned bit, AccountTypeID varchar(50), AccountCode varchar(50), InvoiceSeqID int, SalesInvoiceNoSeqID int, InvoiceJN int

## SalesUserParameters  (rows in demo: 0, SetupTableFlag)
Screens: Sales User Parameters / متغيرات مستخدمى المبيعات
Columns: ID int NOT NULL, CompanyID int, UserID int, MaximumDiscount decimal(18,6), CommissionGroupID int, BranchID int

## SalesVoucherImport  (rows in demo: 0)
Screens: Voucher Import / استيراد القسيمة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(100), VoucherImportStatus varchar(50), CreatedUser int, CreatedDate datetime, FromVoucherDate datetime, ToVoucherDate datetime, ImportDate datetime, CashierID int, LedgerAccountID int

## SalesVoucherImportDetails  (rows in demo: 0)
Screens: Sales Voucher Import Details / تفاصيل رفع فوترة المبيعات
Columns: ID int NOT NULL, CompanyID int, VoucherImportID int, TransDate datetime, TransStatusID varchar(50), PaymentSourceID int, PaymentSourceTypeID varchar(50), CustID int, CustNameEn nvarchar(500), CustNameAr nvarchar(500), CustPaymentTermID int, CustPostingProfileID int, CustNumberOfDays int, CustMachineNumber varchar(250), RecieverCustID int, RecieverCustNameEn nvarchar(500), RecieverCustNameAr nvarchar(500), RecieverCustPaymentTermID int, RecieverCustPostingProfileID int, RecieverCustNumberOfDays int, RecieverCustMachineNumber varchar(250), BankID int, BankNameEn nvarchar(500), BankNameAr nvarchar(500), Amount decimal(18,6), CommissionAmount decimal(18,6), SalesVoucherCode varchar(50), AccountJournalID int, LedgerVoucherID varchar(50)
Links: VoucherImportID -> SalesVoucherImport.ID; PaymentSourceID -> SalesVoucherImportPaymentSource.ID

## SalesVoucherImportPaymentSource  (rows in demo: 4, SetupTableFlag)
Screens: Sales Voucher Import Payment Source / مصدر مدفوعات رفع فواتير البيع
Columns: ID int NOT NULL, CompanyID int NOT NULL, SourceTypeID varchar(50) NOT NULL, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SalesVoucherImportStatus  (rows in demo: 8, SetupTableFlag)
Screens: SalesVoucherImportStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## SalesVoucherImportTrans  (rows in demo: 0)
Screens: Sales Voucher Import Trans / حركات رفع فوترة المبيعات
Columns: ID int NOT NULL, CompanyID int, Sequence int, CustomerReference varchar(50), Amount decimal(18,6), TransDate datetime, PaymentSource int, BankReference varchar(50), CommissionPercentage decimal(18,6), CommissionAmount decimal(18,6), IsTransferredFromCustomer bit, UserName nvarchar(200), RecieverReference varchar(50), TransNumber int, ValidateCheck bit, ValidateNote nvarchar(500), CreationDate datetime, Note nvarchar(500), CustID int, RecieverCustID int, BankID int, VoucherImportID int, VoucherImportDetailsID int, LedgerVoucherID varchar(50), TransStatusID varchar(50)
Links: VoucherImportID -> SalesVoucherImport.ID; PaymentSource -> SalesVoucherImportPaymentSource.ID

## SalesVoucherImportTransType  (rows in demo: 4, SetupTableFlag)
Screens: Sales Voucher Import Trans Type / نوع حركات رفع فوترة البيع
Columns: ID int NOT NULL, CompanyID int NOT NULL, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## TrioLogisticsGuidances  (rows in demo: 0)
Screens: Guidances / الإرشادات
Columns: ID int NOT NULL, CompanyID int, CategoryID int, Image varbinary, DescriptionEn varchar(255), DescriptionAr varchar(255), Note varchar(500), CreatedUser int, CreatedDate datetime

## TrioLogisticsGuidancesCategories  (rows in demo: 0)
Screens: Guidances Categories / فئات  الارشادات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), CreatedUser int, CreatedDate datetime

## TrioLogisticsParameter  (rows in demo: 2, SetupTableFlag)
Screens: Trio Logistics Parameter / متغيرات التطبيق اللوجستي
Columns: ID int NOT NULL, CompanyID int, LatestIOSVersion varchar(50), LatestAndroidVersion varchar(50), AllowedDistanceVariance decimal(18,6), AllowOffline bit, EnforceGPS bit

## TrioLogisticsPermissions  (rows in demo: 42, SetupTableFlag)
Screens: TrioLogisticsPermisions / 
Columns: ID int NOT NULL, CompanyID int, GroupID int, ObjectNameEn varchar(250), ObjectNameAr nvarchar(500), AllowView bit, AllowInsert bit, AllowUpdate bit, AllowDelete bit, APIComment nvarchar(1000), MainCategory varchar(250), SubCategory varchar(250)

## TrioLogisticsPermissionsGroupUsers  (rows in demo: 5, SetupTableFlag)
Screens: TrioLogisticsPermisionGroupUsers / 
Columns: ID int NOT NULL, CompanyID int, GroupID int, UserID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## TrioLogisticsPermissionsGroups  (rows in demo: 1, SetupTableFlag)
Screens: Trio Logistics User Groups / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TemplateGroup bit, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## Procedures
InsuranceInvoices_Clear
InsuranceInvoices_Create
InsuranceInvoices_Fetch
InsuranceInvoices_FinalApprove
InsuranceInvoices_FirstApprove
InsuranceInvoices_Reject
InsuranceInvoices_Validate
InsuranceProductAgreemnts_GetDiscount
SalesAllocateCost_CreateAutomatic
SalesAllocateCost_CreateAutomatic_Old
SalesBranchDayEndRpt_Create
SalesCommisionProposalRpt_Create
SalesCommisionProposals_Clear
SalesCommisionProposals_Create
SalesCommisionProposals_Distributions
SalesCommisionProposals_EmpDistributions
SalesCommisionProposals_FinalApprove
SalesCommisionProposals_FirstApprove
SalesCommisionProposals_Proposal
SalesCommisionProposals_Reject
SalesCommisionProposals_Return
SalesCommissionGroups_Validate
SalesConsignmentAgreementTransDetails_CreateAutomatic
SalesConsignmentAgreementTrans_Create
SalesConsignmentAgreements_Create
SalesConsignmentAgreements_FinalApprove
SalesConsignmentAgreements_Reject
SalesConsignmentReceive_Clear
SalesConsignmentReceive_Create
SalesConsignmentReceive_FinalApprove
SalesConsignmentReceive_Reject
SalesConsignmentReturn_Clear
SalesConsignmentReturn_Create
SalesConsignmentReturn_FinalApprove
SalesConsignmentReturn_Reject
SalesContractModificationTrans_Create
SalesContractModifications_Create
SalesContractModifications_Delete
SalesContractModifications_FinalApprove
SalesContractModifications_FirstApprove
SalesContractModifications_Reject
SalesContractModifications_Validate
SalesContractTransExcel_Create
SalesContractTrans_Create
SalesContractsRpt_Create
SalesContractsSummaryRpt_Create
SalesContractsTrans_CreateAutomatic
SalesContracts_Active
SalesContracts_CopyContract
SalesContracts_Create
SalesContracts_CreateAutomatic
SalesContracts_Delete
SalesContracts_FinalApprove
SalesContracts_FirstApprove
SalesContracts_InActive
SalesContracts_Reject
SalesContracts_Validate
SalesCouponAdjustmentTrans_Create
SalesCouponAdjustment_Clear
SalesCouponAdjustment_Create
SalesCouponAdjustment_Fetch
SalesCouponAdjustment_FinalApprove
SalesCouponAdjustment_FirstApprove
SalesCouponAdjustment_GetCoupon
SalesCouponAdjustment_Reject
SalesCouponJournals_Create
SalesCouponJournals_FinalApprove
SalesCouponJournals_FirstApprove
SalesCouponJournals_Reject
SalesCouponJournals_Validate
SalesCouponLogs_CreateAutomatic
SalesCouponPrinting_Clear
SalesCouponPrinting_CouponsGenerate
SalesCouponPrinting_Create
SalesCouponPrinting_FinalApprove
SalesCouponTransfer_Clear
SalesCouponTransfer_Create
SalesCouponTransfer_Fetch
SalesCouponTransfer_FinalApprove
SalesCouponTransfer_GetCoupon
SalesCouponTransfer_SellectAll
SalesDeliveryKitRpt_Create
SalesDeliveryProposal_Clear
SalesDeliveryProposal_FinalApprove
SalesDeliveryProposal_Propose
SalesDeliveryRpt_Create
SalesDeliverySummaryRpt_Create
SalesDeliveryTransExcel_Create
SalesDeliveryTrans_Create
SalesDelivery_Clear
SalesDelivery_Create
SalesDelivery_CreateAutomaticInvoice
SalesDelivery_Delete
SalesDelivery_Fetch
SalesDelivery_FinalApprove
SalesDelivery_FinalApprove_old
SalesDelivery_FirstApprove
SalesDelivery_Pick
SalesDelivery_Reject
SalesDelivery_Return
SalesDelivery_ReturnBeginStep
SalesDelivery_ReturnLastStep
SalesDelivery_Revoke
SalesDelivery_SendOTPCode
SalesDelivery_ShipmentCreate
SalesDelivery_Shipped
SalesDelivery_Shipped_OLD
SalesDelivery_Validate
SalesDivisionPeriodSummary_Create
SalesDivisionPosShift_Clear
SalesDivisionPosShift_Create
SalesDivisionPosShift_Fetch
SalesDivisionPosShift_FinalApprove
SalesDivisionPosShift_FinalApprove_Backup
SalesDivisionPosShift_FirstApprove
SalesDivisionPosShift_Reject
SalesDivisionPosShift_Revoke
SalesEvoucherSales_Clear
SalesEvoucherSales_Create
SalesEvoucherSales_FinalApprove
SalesEvoucherSales_FinalApprove_Old
SalesEvoucherSales_ImportXLS
SalesEvoucherSales_Validate
SalesExtraCost_Create
SalesExtraCost_CreateVoucherAutomatic
SalesExtraCost_PostAutomatic
SalesGroupByInvoiceRpt_Create
SalesInvoiceAnalysisRpt_Create
SalesInvoiceDetailsRpt_Create
SalesInvoiceImportDetails_Post
SalesInvoiceImport_AccountJournalValidate
SalesInvoiceImport_Clear
SalesInvoiceImport_Create
SalesInvoiceImport_CreateAccountJournalTrans
SalesInvoiceImport_CreateAccountJournals
SalesInvoiceImport_CreateSalesInvoiceTrans
SalesInvoiceImport_CreateSalesInvoices
SalesInvoiceImport_Create_Backup
SalesInvoiceImport_FinalApprove
SalesInvoiceImport_FinalApprove_Backup
SalesInvoiceImport_ImportXLS
SalesInvoiceImport_Post
SalesInvoiceImport_Prepare
SalesInvoiceImport_Reject
SalesInvoiceImport_Revoke
SalesInvoiceImport_SQlGenerateAutomatic
SalesInvoiceImport_Validate
SalesInvoiceModifications_Clear
SalesInvoiceModifications_Create
SalesInvoiceModifications_Delete
SalesInvoiceModifications_Fetch
SalesInvoiceModifications_FinalApprove
SalesInvoiceModifications_FirstApprove
SalesInvoiceModifications_Reject
SalesInvoiceModifications_Return
SalesInvoiceModifications_ReturnBeginStep
SalesInvoiceModifications_ReturnLastStep
SalesInvoiceModifications_Validate
SalesInvoicePromotion_ApplyPromotions
SalesInvoicePromotion_ClearPromotions
SalesInvoicePromotion_InsertPromotions
SalesInvoicePromotions_Create
SalesInvoiceRebuild_Clear
SalesInvoiceRebuild_Fetch
SalesInvoiceRebuild_PostedInvoices
SalesInvoiceRebuild_RefreshInvoices
SalesInvoiceRebuild_RejectInvoices
SalesInvoiceRebuild_RevokeInvoices
SalesInvoiceRebuild_SaveInvoices
SalesInvoiceReceipts_Create
SalesInvoiceReceipts_CreateVoucher
SalesInvoiceReceipts_FinalApprove
SalesInvoiceReceipts_Validate
SalesInvoiceRetail_CreateAutomatic
SalesInvoiceReverse_Create
SalesInvoiceReverse_Delete
SalesInvoiceReverse_FinalApprove
SalesInvoiceReverse_FirstApprove
SalesInvoiceReverse_Reject
SalesInvoiceReverse_Validate
SalesInvoiceTransAllRpt_Create
SalesInvoiceTransRetail_CreateAutomatic
SalesInvoiceTrans_CreateAutomatic
SalesInvoiceTrans_FetchMarking
SalesInvoice_ApplyPromotion
SalesInvoicesDirectPayments_Create
SalesInvoicesDirectPrintOutRpt_Create
SalesInvoicesDirectRetail_Create
SalesInvoicesDirectRetail_UploadExcelSheet
SalesInvoicesDirectTransRetail_Create
SalesInvoicesDirectTrans_Create
SalesInvoicesDirectTrans_CreateAutomatic
SalesInvoicesDirectTrans_PostAutomatic
SalesInvoicesDirect_AllocateDiscount
SalesInvoicesDirect_ApplyPromotions
SalesInvoicesDirect_CalculateInstallmentPercentage
SalesInvoicesDirect_CashierApprove
SalesInvoicesDirect_ClearPromotions
SalesInvoicesDirect_ClearQuotation
SalesInvoicesDirect_Create
SalesInvoicesDirect_CreateAutomatic
SalesInvoicesDirect_CreateAutomatic_OLD
SalesInvoicesDirect_CreatePurchaseInvoice
SalesInvoicesDirect_CreatePurchaseInvoices_Consignment
SalesInvoicesDirect_CreateVoucher
SalesInvoicesDirect_CreatedUserApprove
SalesInvoicesDirect_CreditApprove
SalesInvoicesDirect_Delete
SalesInvoicesDirect_DiscountApprove
SalesInvoicesDirect_DiscountApproved
SalesInvoicesDirect_FetchQuotation
SalesInvoicesDirect_FinalApprove
SalesInvoicesDirect_FinalApprove_old
SalesInvoicesDirect_FirstApprove
SalesInvoicesDirect_GetProduct
SalesInvoicesDirect_GetPromotions
SalesInvoicesDirect_InsertPromotions
SalesInvoicesDirect_InsuranceCalculate
SalesInvoicesDirect_PostAutomatic
SalesInvoicesDirect_Reject
SalesInvoicesDirect_Return
SalesInvoicesDirect_ReturnBeginStep
SalesInvoicesDirect_ReturnLastStep
SalesInvoicesDirect_Revoke
SalesInvoicesDirect_Validate
SalesInvoicesRpt_Create
SalesInvoicesRpt_PerProduct_Create
SalesInvoicesRpt_SalesManCustSummary_Create
SalesInvoicesRpt_TransSummary_Create
SalesInvoicesSummaryRpt_Create
SalesInvoices_AutoFinalApproval
SalesInvoices_AutoReverse
SalesInvoices_Clear
SalesInvoices_Create
SalesInvoices_CreateAutomatic
SalesInvoices_CreateVoucher
SalesInvoices_Delete
SalesInvoices_FetchDelivery
SalesInvoices_FetchSalesOrderTrans
SalesInvoices_FetchTrans
SalesInvoices_FinalApprove
SalesInvoices_FinalApprove_Backup
SalesInvoices_FirstApprove
SalesInvoices_Reject
SalesInvoices_Return
SalesInvoices_ReturnBeginStep
SalesInvoices_ReturnLastStep
SalesInvoices_Revoke
SalesInvoices_SelectAllDeliveries
SalesInvoices_UpdateAdvanceReceipt
SalesInvoices_UpdateTransDimension
SalesInvoices_Validate
SalesMarking_Fetch
SalesMerchandisingTrans_FinalApprove
SalesMerchandising_Clear
SalesMerchandising_FinalApprove
SalesMerchandising_SendToCustomers
SalesOrderClose_Clear
SalesOrderClose_Create
SalesOrderClose_Delete
SalesOrderClose_Fetch
SalesOrderClose_FinalApprove
SalesOrderClose_FirstApprove
SalesOrderClose_Reject
SalesOrderClose_Return
SalesOrderClose_ReturnBeginStep
SalesOrderClose_ReturnLastStep
SalesOrderClose_SelectAll
SalesOrderClose_UnSelectAll
SalesOrderClose_Validate
SalesOrderModifications_Create
SalesOrderModifications_Delete
SalesOrderModifications_FinalApprove
SalesOrderModifications_FirstApprove
SalesOrderModifications_Reject
SalesOrderModifications_Validate
SalesOrderTransModification_Create
SalesOrderTransModification_Delete
SalesOrderTransModification_FinalApprove
SalesOrderTransModification_FirstApprove
SalesOrderTransModification_Reject
SalesOrderTransModification_Validate
SalesOrderTrans_Create
SalesOrderTrans_CreateAutomatic
SalesOrderTrans_ImportExcel
SalesOrdersImport_FinalApprove
SalesOrdersRpt_Create
SalesOrdersSummaryRpt_Create
SalesOrdersTrans_ImportExcel_Backup
SalesOrders_AllocateDiscount
SalesOrders_Create
SalesOrders_CreateAutomatic
SalesOrders_Delete
SalesOrders_FetchSQTrans
SalesOrders_FinalApprove
SalesOrders_FirstApprove
SalesOrders_GetProduct
SalesOrders_ProposeReservation
SalesOrders_Reject
SalesOrders_Revoke
SalesOrders_SendOTPCode
SalesOrders_UpdateSalesMargin
SalesOrders_UpdateSalesMarginAfterRecCost
SalesOrders_Validate
SalesPromotion_ApplyInvoiceHeaderBenefits
SalesPromotion_ApplyPromotionRules
SalesPromotions_Create
SalesQuotationModification_Clear
SalesQuotationModification_Create
SalesQuotationModification_Fetch
SalesQuotationModification_FinalApprove
SalesQuotationModification_Rejecte
SalesQuotationPaymentSchedule_Create
SalesQuotationRpt_Create
SalesQuotationSummaryRpt_Create
SalesQuotationTrans_Create
SalesQuotationTrans_GenerateProduct
SalesQuotationsVersions_Create
SalesQuotations_AllocateCost_CHECK
SalesQuotations_Approve
SalesQuotations_ChangeStatus
SalesQuotations_Clear
SalesQuotations_ConvertTo
SalesQuotations_CopyFromSQ
SalesQuotations_Create
SalesQuotations_CreateRFQ
SalesQuotations_Delete
SalesQuotations_FetchTemplate
SalesQuotations_FinalApprove
SalesQuotations_FirstApprove
SalesQuotations_GenerateProducts
SalesQuotations_Import
SalesQuotations_Lost
SalesQuotations_RFQUpdate
SalesQuotations_Reject
SalesQuotations_Return
SalesQuotations_ReturnBeginStep
SalesQuotations_ReturnLastStep
SalesQuotations_Revoke
SalesQuotations_SalesMargin
SalesQuotations_SetDefaults
SalesQuotations_Submitted
SalesQuotations_ToProject
SalesQuotations_ToSalesContract
SalesQuotations_ToSalesInvoice
SalesQuotations_ToSalesOrder
SalesQuotations_ToSubscriptionContract
SalesReturnPayments_Create
SalesReturnTrans_Create
SalesReturnsRetail_Create
SalesReturnsRpt_Create
SalesReturnsSummaryRpt_Create
SalesReturns_AutoPayment
SalesReturns_Clear
SalesReturns_Create
SalesReturns_CreatedUserApprove
SalesReturns_Delete
SalesReturns_Fetch
SalesReturns_FinalApprove
SalesReturns_FirstApprove
SalesReturns_PenalityApprove
SalesReturns_Reject
SalesReturns_Return
SalesReturns_ReturnApprove
SalesReturns_ReturnBeginStep
SalesReturns_ReturnLastStep
SalesReturns_Validate
SalesRouteDaliySchedual_CheckIn
SalesRouteDaliySchedual_CheckOut
SalesRouteDaliySchedual_Clear
SalesRouteDaliySchedual_Create
SalesRouteDaliySchedual_Fetch
SalesRouteDaliySchedual_FinalApprove
SalesSummaryByDivisionRpt_Create
SalesSummaryReportRpt_Create
SalesTarget_Validate
SalesTargetsReport_Create
SalesTypes_Create
SalesVoucherImportDetails_Post
SalesVoucherImport_AccountJournalValidate
SalesVoucherImport_Clear
SalesVoucherImport_Create
SalesVoucherImport_CreateAccountJournalTrans
SalesVoucherImport_CreateAccountJournals
SalesVoucherImport_FinalApprove
SalesVoucherImport_ImportXLS
SalesVoucherImport_Post
SalesVoucherImport_Prepare
SalesVoucherImport_Reject
SalesVoucherImport_SQlGenerateAutomatic
SalesVoucherImport_Validate
