# Triosuite module: Investment

Tables: 40 · procedures: 40

## InvestmentBalanceRpt  (rows in demo: 1, SetupTableFlag)
Screens: Investment Balance Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvestmentID int, InvestmentDescriptionEn nvarchar(510), InvestmentDescriptionAr nvarchar(510)

## InvestmentBalanceTemp  (rows in demo: 0, SetupTableFlag)
Screens: InvestmentBalanceTemp / 
Columns: ID int, CompanyID int, RptID int, InvestmentID int, InvestmentDescriptionEn nvarchar(510), InvestmentDescriptionAr nvarchar(510), InvestorID int, InvestorCode varchar(50), InvestorDescriptionEn nvarchar(500), InvestorDescriptionAr nvarchar(500), InvestmentContractID int, InvestmentContractDescriptionEn nvarchar(510), InvestmentContractDescriptionAr nvarchar(510), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), Temp bit
Links: RptID -> InvestmentBalanceRpt.ID

## InvestmentContractInstallments  (rows in demo: 0)
Screens: Investment Contract Installments / اقساط عقد الاستثمار; Investment Contract Installments Modification / تعديل أقساط عقد الاستثمار
Columns: ID int NOT NULL, CompanyID int, InvestmentContractID int, InvestmentID int, InvestorID int, InstallmentDate datetime, CurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6)
Links: CurrencyID -> Currencies.ID; MainCurrencyID -> Currencies.ID; InvestorID -> CustTable.ID; InvestmentContractID -> InvestmentContracts.ID; InvestmentID -> InvestmentTable.ID

## InvestmentContractModificationStatus  (rows in demo: 2, SetupTableFlag)
Screens: InvestmentContractModificationStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## InvestmentContractModifications  (rows in demo: 0)
Screens: Investment Contract Modification / تعديل عقد الاستثمار; InvestmentContractModifications / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), InvestmentContractID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvestmentID int, InvestorID int, InvestmentTypeID int, CurrencyID varchar(4), InvestmentAmount decimal(18,6), MaximumInvestmentAmount decimal(18,6), InstallmentsNumber decimal(18,6), MainCurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## InvestmentContractStatus  (rows in demo: 5, SetupTableFlag)
Screens: Investment Contract Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note varchar(255)

## InvestmentContracts  (rows in demo: 0)
Screens: Investment Contracts / عقود الاستثمار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvestmentContractDate datetime, InvestmentContractStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InvestmentID int, InvestorID int, InvestorPostingProfileID int, SalesAccountTypeID varchar(50), SalesAccountCode varchar(50), SalesAccountID int, ProfitAccountTypeID varchar(50), ProfitAccountCode varchar(50), ProfitAccountID int, CommissionAccountTypeID varchar(50), CommissionAccountCode varchar(50), CommissionAccountID int, CurrencyID varchar(4), AgreementAmount decimal(18,6), ManualInstallments bit, InvestmentAmount decimal(18,6), InstallmentsNumber int, InstallmentsStartDate datetime, TotalDebit decimal(18,6), TotalCredit decimal(18,6), TotalLoanAmount decimal(18,6), TotalLoanSettled decimal(18,6), TotalLoanRemaining decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyInvestmentAmount decimal(18,6), MainCurrencyTotalDebit decimal(18,6), MainCurrencyTotalCredit decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CurrencyID -> Currencies.ID; MainCurrencyID -> Currencies.ID; InvestorID -> CustTable.ID; InvestmentContractStatusID -> InvestmentContractStatus.ID; InvestmentID -> InvestmentTable.ID

## InvestmentInformationRpt  (rows in demo: 0)
Screens: Investment Information Prerequisites / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvestmentID int, InvestDescriptionEn nvarchar(510), InvestDescriptionAr nvarchar(510)
Links: InvestmentID -> InvestmentTable.ID

## InvestmentInformationTemp  (rows in demo: 0)
Screens: InvestmentInformationTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CustID int, InvestorTypeID varchar(50), InvestorDescriptionEn nvarchar(510), InvestorDescriptionAr nvarchar(510), InvestmentAmount decimal(18,4)
Links: CustID -> CustTable.ID; RptID -> InvestmentInformationRpt.ID; InvestorTypeID -> InvestmentInvestorTypes.ID

## InvestmentInvestorBalanceRpt  (rows in demo: 1, SetupTableFlag)
Screens: Investor Balance Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvestorID int, InvestorCode varchar(50), InvestorDescriptionEn nvarchar(500), InvestorDescriptionAr nvarchar(500), CurrencyID varchar(4)

## InvestmentInvestorBalanceTemp  (rows in demo: 0, SetupTableFlag)
Screens: InvestmentInvestorBalanceTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, InvestmentID int, InvestmentDescriptionEn nvarchar(510), InvestmentDescriptionAr nvarchar(510), InvestorID int, InvestorCode varchar(50), InvestorDescriptionEn nvarchar(500), InvestorDescriptionAr nvarchar(500), InvestmentContractID int, InvestmentContractDescriptionEn nvarchar(510), InvestmentContractDescriptionAr nvarchar(510), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), Temp bit
Links: RptID -> InvestmentInvestorBalanceRpt.ID

## InvestmentInvestorInformationRpt  (rows in demo: 0)
Screens: Investor Information Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvestorID int, InvestorDescriptionEn nvarchar(510), InvestorDescriptionAr nvarchar(510)

## InvestmentInvestorInformationTemp  (rows in demo: 0)
Screens: InvestmentInvestorInformationTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, InvestmentDescriptionEn nvarchar(510), InvestmentDescriptionAr nvarchar(510), InvestmentID int, InvestmentAmount decimal(18,6), ProfitAmount decimal(18,6), TotalInvestmentAmount decimal(18,6), TotalProfitAmount decimal(18,6)
Links: RptID -> InvestmentInvestorInformationRpt.ID

## InvestmentInvestorStatementRpt  (rows in demo: 0)
Screens: Investor Statement Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvestorID int, InvestorCode varchar(50), InvestorDescriptionEn nvarchar(500), InvestorDescriptionAr nvarchar(500), CurrencyID varchar(4)

## InvestmentInvestorStatementTemp  (rows in demo: 0)
Screens: InvestmentInvestorStatementTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AccountJournals_TransID int, VoucherID varchar(50), InvestmentID int, InvestmentDescriptionEn nvarchar(510), InvestmentDescriptionAr nvarchar(510), InvestorID int, InvestorCode varchar(50), InvestorDescriptionEn nvarchar(500), InvestorDescriptionAr nvarchar(500), InvestmentContractID int, InvestmentContractDescriptionEn nvarchar(510), InvestmentContractDescriptionAr nvarchar(510), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), TransDate datetime, InstallmentCount decimal(18,0), InstallmentAmount decimal(18,4), ProfitAmount decimal(18,4), Debit decimal(18,6), Credit decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), Temp bit
Links: RptID -> InvestmentInvestorStatementRpt.ID

## InvestmentInvestorTransTypes  (rows in demo: 0, MasterTableFlag)
Screens: Investor Transaction Types / انواع حركات المستثمرين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DebitTransaction bit, CreditTransaction bit, Note varchar(255)

## InvestmentInvestorTypes  (rows in demo: 3, SetupTableFlag)
Screens: Investor Types / أنواع المستثمرين
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note varchar(-1)

## InvestmentJournalStatus  (rows in demo: 3, SetupTableFlag)
Screens: Investment Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(510)

## InvestmentJournalTrans  (rows in demo: 0)
Screens: Investment Journal Transactions / حركات دفتر الاستثمار
Columns: ID int NOT NULL, CompanyID int, InvestmentJournalID int, InvestmentContractID int, InvestmentTransTypeID int, InvestmentID int, InvestorID int, InvestorPostingProfileID int, InvestorInvestmentPostingProfileID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CurrencyID varchar(4), Debit decimal(18,6), Credit decimal(18,6), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, CustPostingProfileID int, VendPostingProfileID int, InvestmentPostingProfileID int, OffsetAccountTypeID varchar(50), OffsetAccountCode varchar(50), OffsetAccountID int, OffsetCustPostingProfileID int, OffsetVendPostingProfileID int, OffsetInvestmentPostingProfileID int, MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReferenceTransTypeID varchar(50), ProfitDistributionTransID int, ReferenceTableName nvarchar(500), ReferenceTableRecordID int
Links: AccountTypeID -> AccountTypes.ID; InvestorID -> CustTable.ID; InvestmentContractID -> InvestmentContracts.ID; InvestmentTransTypeID -> InvestmentInvestorTransTypes.ID; InvestmentJournalID -> InvestmentJournals.ID; ProfitDistributionTransID -> InvestmentProfitDistributionTrans.ID; InvestmentID -> InvestmentTable.ID

## InvestmentJournalTransDetails  (rows in demo: 0)
Screens: Investment Journal Trans Details / 
Columns: ID int NOT NULL, CompanyID int, InvestmentJournalID int, InvestmentJournalTransID int, InstallmentID int, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), InstallmentAmount decimal(18,6)

## InvestmentJournals  (rows in demo: 0)
Screens: Investment Journals / قيود الاستثمار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VoucherDate datetime, InvestmentJournalStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InvestmentID int, InvestorID int, ProfitDistributionID int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), AutomaticVoucher bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CurrencyID -> Currencies.ID; MainCurrencyID -> Currencies.ID; InvestorID -> CustTable.ID; InvestmentJournalStatusID -> InvestmentJournalStatus.ID; ProfitDistributionID -> InvestmentProfitDistributions.ID; InvestmentID -> InvestmentTable.ID

## InvestmentLoanStatus  (rows in demo: 6, SetupTableFlag)
Screens: Investment Loan Status / حالة قروض الإستثمار
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note varchar(255)

## InvestmentLoanTrans  (rows in demo: 0)
Screens: Loan Transactions / حركات القرض
Columns: ID int NOT NULL, CompanyID int, InvestmentContractID int, InvestmentID int, InvestorID int, LoanID int, Date datetime, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6)

## InvestmentLoanTransStatus  (rows in demo: 3, SetupTableFlag)
Screens: Investment Loan Trans Status / حالة حركات قروض الإستثمار
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## InvestmentLoanTypes  (rows in demo: 0, MasterTableFlag)
Screens: Investment Loan Types / أنواع قروض الاستثمار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), MaximumAmount decimal(18,6), MaximumMonths int, AnualInterestPercentage decimal(18,6), MonthlyInterestPercentage decimal(18,6), Note varchar(255)

## InvestmentLoans  (rows in demo: 0)
Screens: Loans / السلف
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), LoanDate datetime, LoanStatusID varchar(50), InvestmentContractID int, InvestmentID int, InvestorID int, LoanTypeID int, Amount decimal(18,6), AmountAfterInterest decimal(18,4), Settled decimal(18,6), Remaining decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,0), DescriptionEn varchar(255), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), PaymentOrderID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## InvestmentParameter  (rows in demo: 0, MasterTableFlag)
Screens: Investment Parameters / متغيرات الإستثمار
Columns: ID int NOT NULL, CompanyID int, InvestmentSeqID int, InvestorPostingProfileID int, InvestmentContractSeqID int, InvestmentJournalSeqID int, InvestmentJournalJN int, InvestmentProfitDistributionSeqID int, InvestmentLoanSeqID int, InvestmentContractModificationSeqID int, SalesAccountTypeID varchar(50), SalesAccountCode varchar(50), SalesAccountID int, ProfitAccountTypeID varchar(50), ProfitAccountCode varchar(50), ProfitAccountID int, CommissionAccountTypeID varchar(50), CommissionAccountCode varchar(50), CommissionAccountID int
Links: InvestorPostingProfileID -> CustPostingProfiles.ID

## InvestmentPostingProfileDetails  (rows in demo: 0)
Screens: Investment Posting Profile Details / 
Columns: ID int NOT NULL, CompanyID int, InvestmentPostingProfileID int, PostingTypeID varchar(50), InvestmentTypeID int, InvestmentID int, LedgerAccountID int, Note nvarchar(500)

## InvestmentPostingProfiles  (rows in demo: 2, SetupTableFlag)
Screens: Investment Posting Profiles / ملف ترحيل الاستثمار
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## InvestmentProfitDistributionTrans  (rows in demo: 0)
Screens: Profit Distribution Transactions / حركات توزيع الأرباح
Columns: ID int NOT NULL, CompanyID int, ProfitDistributionID int, InvestmentID int, InvestorID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InvestmentAmount decimal(18,6), InvestmentPercentage decimal(18,6), SalesAmount decimal(18,6), SalesAccountTypeID varchar(50), SalesAccountCode varchar(50), SalesAccountID int, ProfitAmount decimal(18,6), ProfitAccountTypeID varchar(50), ProfitAccountCode varchar(50), ProfitAccountID int, CommissionAmount decimal(18,6), CommissionAccountTypeID varchar(50), CommissionAccountCode varchar(50), CommissionAccountID int, CommissionPercentage decimal(18,6), PaidSalesAmount decimal(18,6), PaidProfitAmount decimal(18,6)

## InvestmentProfitDistributionTypeDeductionRules  (rows in demo: 0)
Screens: Profit Distribution Type Deduction Rules / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), ProfitDistTypeID varchar(255), NumberOfMonths int, DeductionPercentage decimal(18,6)

## InvestmentProfitDistributionTypes  (rows in demo: 0, MasterTableFlag)
Screens: Profit Distribution Types / انواع توزيع الارباح
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ProfitPercentage decimal(18,0), ReservePercentage decimal(18,0), ConsiderSalesInTheProfit bit

## InvestmentProfitDistributions  (rows in demo: 0)
Screens: Profit Distributions / توزيع الأرباح
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProfitDistributionDate datetime, ProfitDistributionStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InvestmentID int, InvestorID int, ProfitDistributionTypeID int, SalesAmount decimal(18,6), SalesAccountTypeID varchar(50), SalesAccountCode varchar(50), SalesAccountID int, ProfitAmount decimal(18,6), ProfitPercentage decimal(18,6), ProfitAccountTypeID varchar(50), ProfitAccountCode varchar(50), ProfitAccountID int, CommissionPercentage decimal(18,6), CommissionAmount decimal(18,6), CommissionAccountTypeID varchar(50), CommissionAccountCode varchar(50), CommissionAccountID int, CurrencyID varchar(4), ReservePercentage decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencySalesAmount decimal(18,6), MainCurrencyProfitAmount decimal(18,6), MainCurrencyCommissionAmount decimal(18,6), InvestmentJournalID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## InvestmentStatementRpt  (rows in demo: 0)
Screens: Investment Statement Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr varchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvestmentID int, InvestmentCode varchar(50), InvestmentDescriptionEn nvarchar(500), InvestmentDescriptionAr nvarchar(500), CurrencyID varchar(4)
Links: InvestmentID -> InvestmentTable.ID

## InvestmentStatementTemp  (rows in demo: 0)
Screens: InvestmentStatementTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, TransDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvestmentID int, InvestmentDescriptionEn nvarchar(500), InvestmentDescriptionAr nvarchar(500), InvestorID int, InvestorCode varchar(50), InvestorDescriptionEn nvarchar(510), InvestorDescriptionAr nvarchar(510), InvestmentContractID int, InvestmentContractDescriptionEn nvarchar(510), InvestmentContractDescriptionAr nvarchar(510), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), Temp bit
Links: RptID -> InvestmentStatementRpt.ID

## InvestmentStatus  (rows in demo: 3, SetupTableFlag)
Screens: Investment Status / حالات الإستثمار
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq varchar(255), Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note varchar(255)

## InvestmentSummaryRpt  (rows in demo: 1, SetupTableFlag)
Screens: Investment Summary Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvestmentID int, InvestmentDescriptionEn varchar(255), InvestmentDescriptionAr nvarchar(510)

## InvestmentSummaryTemp  (rows in demo: 0, SetupTableFlag)
Screens: InvestmentSummaryTemp / 
Columns: ID int, CompanyID int, RptID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InvestmentID int, InvestmentDescriptionEn nvarchar(510), InvestmentDescriptionAr nvarchar(510), InvestorID int, InvestorDescriptionEn nvarchar(510), InvestorDescriptionAr nvarchar(510), Opening decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), ProfitAmount decimal(18,6), SalesAmount decimal(18,6), CommissionAmount decimal(18,6), Temp int
Links: RptID -> InvestmentSummaryRpt.ID

## InvestmentTable  (rows in demo: 0)
Screens: Investments / الإستثمارات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvestmentDate datetime, InvestmentStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InvestmentTypeID int, InvestmentAmount decimal(18,6), CompanyAmount decimal(18,6), InvestorAmount decimal(18,6), AllowSeperateProfitDistribution bit, ProfitAccountTypeID varchar(50), ProfitAccountCode varchar(50), ProfitAccountID int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyInvestmentAmount decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: InvestmentStatusID -> InvestmentStatus.ID

## InvestmentTypes  (rows in demo: 0, MasterTableFlag)
Screens: Investment Types / أنواع الاستثمار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), MinimumInvestmentAmount decimal(18,0), MaximumInvestmentAmount decimal(18,0), Note varchar(255)

## Procedures
InvestmentBalanceRpt_Create
InvestmentContractInstallmentModification_Create
InvestmentContractModification_Create
InvestmentContractModification_Validate
InvestmentContract_CalculateInstallments
InvestmentContract_ClearInstallments
InvestmentContracts_Create
InvestmentContracts_FinalApprove
InvestmentContracts_Reject
InvestmentInformationRpt_Create
InvestmentInvestorBalanceRpt_Create
InvestmentInvestorInformationRpt_Create
InvestmentInvestorStatementRpt_Create
InvestmentInvestorStatementRpt_Create_tawi
InvestmentJournalTrans_Clear
InvestmentJournalTrans_Create
InvestmentJournalTrans_Fetch
InvestmentJournals_Create
InvestmentJournals_FinalApprove
InvestmentJournals_FinalApprove_OLD
InvestmentJournals_FinalApprove_OLD_OLD
InvestmentJournals_Proposal
InvestmentJournals_Reject
InvestmentLoans_Create
InvestmentLoans_FinalApprove
InvestmentLoans_GenerateMonthlyPayments
InvestmentLoans_Validate
InvestmentProfitDistributions_Calculated
InvestmentProfitDistributions_Calculated_old
InvestmentProfitDistributions_Clear
InvestmentProfitDistributions_Create
InvestmentProfitDistributions_FinalApprove
InvestmentProfitDistributions_Reject
InvestmentProfitDistributions_Validate
InvestmentStatementRpt_Create
InvestmentStatementRpt_Create_TAWI
InvestmentSummaryRpt_Create
InvestmentTable_Create
InvestmentTable_FinalApprove
InvestmentTable_Reject
