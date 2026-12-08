# Triosuite module: Accounting

Tables: 216 · procedures: 524

## AccountAccrualClassifications  (rows in demo: 2, SetupTableFlag)
Screens: Accrual Classifications / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## AccountAccrualDimSources  (rows in demo: 0)
Screens: Accrual Dim Sources / 
Columns: ID int NOT NULL, CompanyID int, AccrualID int, Active bit, DimensionTypeID varchar(50), DimensionCode varchar(50), DimensionID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), PercentageValue decimal(6,2), AmountValue decimal(18,6), ConsiderDimSource bit
Links: AccrualID -> AccountAccruals.ID

## AccountAccrualStatus  (rows in demo: 5, SetupTableFlag)
Screens: Accrual Status / حالة المستحقات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## AccountAccrualTrans  (rows in demo: 0)
Screens: Accrual Transaction / حركات المستحقات
Columns: ID int NOT NULL, CompanyID int, AccrualID int, StartDate datetime, VoucherDate datetime, NumberOfDays int, AccrualTransStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), CustPostingProfileID int, VendPostingProfileID int, Debit decimal(18,6), Credit decimal(18,6), OffsetAccountTypeID varchar(50), OffsetAccountID int, OffsetAccountCode varchar(50), CustOffsetPostingProfileID int, VendOffsetPostingProfileID int, CurrencyID varchar(4), TransCompanyID int, LedgerVoucherID varchar(50), Note nvarchar(500)

## AccountAccrualTransStatus  (rows in demo: 3, SetupTableFlag)
Screens: Accrual Trans Status / حالة  حركات المستحقات
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## AccountAccrualTypes  (rows in demo: 1, SetupTableFlag)
Screens: Accrual Types / انواع الاستحقاق
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), PeriodEndControl bit, PeriodTypeID varchar(50), NumberOfPeriods int, FixedAmount bit, ApplyAccrualsDimension bit, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## AccountAccruals  (rows in demo: 0)
Screens: Accruals / المستحقات
Columns: ID int NOT NULL, CompanyID int, AccrualClassificationID int, AccrualTypeID int, AccrualStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StartVoucherDate datetime, EndVoucherDate datetime, PeriodEndControl bit, PeriodTypeID varchar(50), NumberOfPeriods int, NumberOfDays int, DayAmount decimal(18,6), FixedAmount bit, TransCompanyID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), CurrencyID varchar(4), Debit decimal(18,6), Credit decimal(18,6), CustPostingProfileID int, VendPostingProfileID int, OffsetAccountTypeID varchar(50), OffsetAccountID int, OffsetAccountCode varchar(50), CustOffsetPostingProfileID int, VendOffsetPostingProfileID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: AccrualStatusID -> AccountAccrualStatus.ID; AccrualTypeID -> AccountAccrualTypes.ID

## AccountAgingPeriods  (rows in demo: 8, SetupTableFlag)
Screens: Account Aging Periods / فترات عمر المديونية
Columns: ID int NOT NULL, CompanyID int, LedgerParameterID int, PeriodID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PeriodFrom int, PeriodTo int
Links: LedgerParameterID -> LedgerParameter.ID

## AccountBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Account Balance Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, LedgerAccounts nvarchar(500), LedgerAccountsDescriptionEn nvarchar(-1), LedgerAccountsDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DueInvoices bit, Accumulated bit, DimensionFiltration bit, DimensionDescriptionEn varchar(5000), DimensionDescriptionAr varchar(5000), Landscape bit, CreatedUser int, CreatedDate datetime

## AccountBalanceTemp  (rows in demo: 0)
Screens: Account Balance / رصيد الحساب
Columns: ID int NOT NULL, CompanyID int, RptID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), LedgerAccountID int, LedgerAccountDescriptionEn nvarchar(500), LedgerAccountDescriptionAr nvarchar(500), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), Temp bit
Links: RptID -> AccountBalanceRpt.ID

## AccountDimensionRpt  (rows in demo: 0, MasterTableFlag)
Screens: Account Dimension Summary Prerequisite / متطلبات ملخص حساب الأبعاد
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FromAccount varchar(50), ToAccount varchar(50), ExceldeNullDimension bit, GroupBySite bit, GroupByStore bit, GroupBySalesDivision bit, GroupByEmp bit, GroupByOrg bit

## AccountDimensionTemp  (rows in demo: 0)
Screens: Account Dimension Summary / ملخص حساب الأبعاد
Columns: ID int NOT NULL, RptID int, CompanyID int, AccountCode varchar(50), AccountName nvarchar(500), DimCategory varchar(250), DimensionID int, LedgerDimintionID int, Balance decimal(18,6)
Links: RptID -> AccountDimensionRpt.ID

## AccountDimensionTemplates  (rows in demo: 1, SetupTableFlag)
Screens: Dimension Templates / قوالب الابعاد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## AccountDimensiosDetailsRpt  (rows in demo: 0)
Screens: Account Dimension Details Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, AccountTypeID varchar(50), AccountGroupID int, AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DimensionFiltration bit, Landscape bit, CreatedUser int, CreatedDate datetime

## AccountDimensiosDetailsTemp  (rows in demo: 0)
Screens: Account Dimensios Details / 
Columns: ID int NOT NULL, CompanyID int, RptID int, DimensionID int, Dimensions nvarchar(-1), DimensionsDescriptionEn nvarchar(-1), AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), LedgerID int, PaymentTypeID int, PaymentTypeDescriptionEn nvarchar(500), PaymentTypeDescriptionAr nvarchar(500), ReceiptTypeID int, ReceiptTypeDescriptionEn nvarchar(500), ReceiptTypeDescriptionAr nvarchar(500), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6), Temp bit

## AccountJournalDimensions  (rows in demo: 0)
Screens: Account Journal Dimensions / 
Columns: ID int NOT NULL, CompanyID int, OrgID int, SiteID int, StoreID int, ProjectID int, EmpID int, SalesDivisionID int, CreatedUser int, CreatedDate datetime, LinkedMenuID int, LinkedRecordID varchar(255), LinkedTable varchar(50)

## AccountJournalMulti  (rows in demo: 0)
Screens: Multi Ledger Journal / قيد يومي متعدد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50) NOT NULL, VoucherDate datetime, JournalStatusID varchar(50), JournalNameID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CopyFromJournalMultiID int, VirtualCompanyID int, PostingLayerID int, ProjectID int, TotalDebit decimal(18,6), TotalCredit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, ReferenceTableName nvarchar(500), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: JournalStatusID -> AccountJournalStatus.ID; PostingLayerID -> LedgerPostingLayers.ID

## AccountJournalMultiTrans  (rows in demo: 0)
Screens: Account Journal Multi Journal Trans / 
Columns: ID int NOT NULL, CompanyID int, AccountJournalMultiID int, AccountJournalID int, TransCompanyID int, VoucherDate datetime, VoucherID varchar(50), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountName nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendPostingProfileID int, CustPostingProfileID int, PaymentTermID int, FAPostingProfileID int, InvestmentPostingProfileID int, ProjectID int, FAID int, PurchBudgetID int, Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReferenceTableName nvarchar(500), ReferenceTableRecordID int, EmpID int, EmpTransTypeID varchar(50), EmpTransReferenceID int, AllowanceTypeID int, DeductionTypeID int, EmpTransID int, InternalVoucher bit, InterCompanyTrans bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(-1)
Links: AccountJournalMultiID -> AccountJournalMulti.ID; AccountJournalID -> AccountJournals.ID; VoucherID -> AccountJournals.VoucherID

## AccountJournalNamePositions  (rows in demo: 0, MasterTableFlag)
Screens: Account Journal Name Positions / المسمى الوظيفي لأسماء القيود اليومية
Columns: ID int NOT NULL, CompanyID int, JournalNameID int, PositionID int
Links: JournalNameID -> AccountJournalNames.ID

## AccountJournalNameStatus  (rows in demo: 2, SetupTableFlag)
Screens: Journal Name Status / حالة اسم الدفتر
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## AccountJournalNames  (rows in demo: 19, SetupTableFlag)
Screens: Journal Names / اسماء دفاتر اليومية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SequenceID int, NonJournalSequenceID int, ManualSequence bit, JournalNameStatusID varchar(50), PostingLayerID int, ConsiderSourceSequence bit, LedgerJournal bit, AllowedForStopedPeriod bit, PositionValidation bit
Links: PostingLayerID -> LedgerPostingLayers.ID; SequenceID -> SysSequences.ID

## AccountJournalReferenceTypes  (rows in demo: 23, SetupTableFlag)
Screens: Account Journal Reference Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note text

## AccountJournalReverse  (rows in demo: 0)
Screens: Journal Reverse / عكس القيد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReverseDate datetime, JournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountJournalID int, VoucherID varchar(50), VoucherDate datetime, JournalNameID int, TotalDebit decimal(18,6), TotalCredit decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, AutomaticReverse bit, ValidateCheck bit, ValidateNote nvarchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: AccountJournalID -> AccountJournals.ID; JournalStatusID -> AccountJournalStatus.ID

## AccountJournalStatus  (rows in demo: 12, SetupTableFlag)
Screens: Journal Status / حالة الدفتر
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## AccountJournalSummaryTemp  (rows in demo: 0)
Screens: AccountJournalSummaryTemp / 
Columns: ID int NOT NULL, CompanyID int NOT NULL, AccountJournalID int NOT NULL, VoucherID varchar(50) NOT NULL, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, LedgerCode varchar(50), LedgerComplexCode varchar(250), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6)

## AccountJournalTrans  (rows in demo: 0)
Screens: Journal Transaction / حركات قيود اليومية; Journal Transaction / حركات قيود اليومية
Columns: ID int NOT NULL, CompanyID int NOT NULL, VirtualCompanyID int, AccountJournalID int NOT NULL, TransCompanyID int NOT NULL, VoucherID varchar(50) NOT NULL, AccountTypeID varchar(50) NOT NULL, AccountID int NOT NULL, AccountCode varchar(50) NOT NULL, AccountName nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendPostingProfileID int, CustPostingProfileID int, PaymentTermID int, FAPostingProfileID int, InvestmentPostingProfileID int, ProjectID int, FAID int, PurchBudgetID int, LedgerAccountID int, LedgerComplexCode varchar(250), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), PaymentTypeID int, ReceiptTypeID int, BankTransactionTypeID varchar(50), BankTransactionNumber varchar(50), BankChequeStatusID varchar(50), BankChequeID int, BankReceiptChequeID int, BankChequeNumber varchar(50), BankChequeDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceDescriptionEn nvarchar(500), ReferenceDescriptionAr nvarchar(500), ReferenceTransTypeID varchar(50), TransDate datetime, TransDueDate datetime, Settled decimal(18,6), Remaining decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), BankReconciliation bit, EmpID int, EmpTransTypeID varchar(50), EmpTransReferenceID int, AllowanceTypeID int, DeductionTypeID int, InstallmentStartDate datetime, InstallmentNumber int, EmpTransID int, InvCostReCalculationID int, InvClosingID int, FADate datetime, FAAccumulatedDepreciation decimal(18,6), FAReversed bit, FADisposal bit, Reversed bit, Opening bit, Closing bit, CashBookID int, LCID int, ExternalReferenceID varchar(50), ExternalReferenceDate datetime, InternalVoucher bit, InterCompanyTrans bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(-1)
Links: AccountJournalID -> AccountJournals.ID; VoucherID -> AccountJournals.VoucherID

## AccountJournalTransAdvances  (rows in demo: 0)
Screens: Account Journal Trans Advances / 
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, AccountJournalID int, VoucherID varchar(50), VoucherDate datetime, AccountJournalTransID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), LedgerAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReferenceTableName nvarchar(200), ReferenceTableRecordID int, ReferenceTypeID varchar(50), ReferenceRecordID int, ReferenceAccountJournalID int, ReferenceVoucherID varchar(50), ReferenceVoucherDate datetime, ReferenceAccountJournalTransID int, ReferenceAccountJournalTransDetailsID int, EmpID int, EmpTransTypeID varchar(50), EmpTransReferenceID int, TransDate datetime, TransDueDate datetime, Settled decimal(18,6), Remaining decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), Reversed bit, ValidateCheck bit, ValidateNote nvarchar(3000), Note text
Links: AccountJournalID -> AccountJournals.ID; VoucherID -> AccountJournals.VoucherID; AccountJournalTransID -> AccountJournalTrans.ID

## AccountJournalTransDetails  (rows in demo: 0)
Screens: Journal Transaction Details / تفاصيل حركات القيود
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, AccountJournalID int, VoucherID varchar(50), VoucherDate datetime, AccountJournalTransID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), LedgerAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReferenceTableName nvarchar(200), ReferenceTableRecordID int, ReferenceTypeID varchar(50), ReferenceRecordID int, ReferenceAccountJournalID int, ReferenceVoucherID varchar(50), ReferenceVoucherDate datetime, ReferenceAccountJournalTransID int, ReferenceAccountJournalTransDetailsID int, EmpID int, EmpTransTypeID varchar(50), EmpTransReferenceID int, TransDate datetime, TransDueDate datetime, Settled decimal(18,6), Remaining decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), Reversed bit, InternalVoucher bit, ValidateCheck bit, ValidateNote nvarchar(3000), Note text
Links: ReferenceTypeID -> AccountJournalReferenceTypes.ID; AccountJournalID -> AccountJournals.ID; ReferenceAccountJournalID -> AccountJournals.ID; VoucherID -> AccountJournals.VoucherID; AccountJournalTransID -> AccountJournalTrans.ID; ReferenceAccountJournalTransID -> AccountJournalTrans.ID; ReferenceAccountJournalTransDetailsID -> AccountJournalTransDetails.ID; AccountTypeID -> AccountTypes.ID; LedgerAccountID -> LedgerTable.ID

## AccountJournalTransImport  (rows in demo: 0)
Screens: AccountJournalTransImport / 
Columns: ID int NOT NULL, CompanyID int, AccountJournalID int, VoucherID varchar(50), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountName nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Debit decimal(18,6), Credit decimal(18,6)

## AccountJournals  (rows in demo: 0)
Screens: Ledger Journals / القيود اليومية; All Journals / جميع القيود اليوميه
Columns: ID int NOT NULL, CompanyID int, VoucherID varchar(50) NOT NULL, VoucherDate datetime, JournalStatusID varchar(50), JournalNameID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CopyFromJournalID int, DimensionTemplateID int, AccrualClassifications varchar(250), AccrualTypes varchar(250), Accruals varchar(250), VirtualCompanyID int, PostingLayerID int, ProjectID int, TotalDebit decimal(18,6), TotalCredit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, Opening bit, Closing bit, ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceDescriptionEn nvarchar(-1), ReferenceDescriptionAr nvarchar(-1), ReferenceCreatedUser int, AutomaticVoucher bit, ValidateCheck bit, ValidateNote nvarchar(-1), ManualOpening bit, InternalVoucher bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: JournalStatusID -> AccountJournalStatus.ID; CurrencyID -> Currencies.ID; PostingLayerID -> LedgerPostingLayers.ID

## AccountLevels  (rows in demo: 9, SetupTableFlag)
Screens: Account Levels / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## AccountNonJournalRelations  (rows in demo: 3, SetupTableFlag)
Screens: Non Journal Relation / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## AccountNonJournalTrans  (rows in demo: 0)
Screens: Non Journal Transaction / الحركات غير المرحلة
Columns: ID int NOT NULL, CompanyID int NOT NULL, VirtualCompanyID int, AccountJournalID int NOT NULL, TransCompanyID int NOT NULL, VoucherID varchar(50) NOT NULL, AccountTypeID varchar(50) NOT NULL, AccountID int NOT NULL, AccountCode varchar(50) NOT NULL, AccountName nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendPostingProfileID int, CustPostingProfileID int, PaymentTermID int, FAPostingProfileID int, InvestmentPostingProfileID int, ProjectID int, FAID int, LedgerAccountID int, LedgerComplexCode varchar(250), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), BankTransactionTypeID varchar(50), BankTransactionNumber varchar(50), BankChequeStatusID varchar(50), BankChequeID int, BankReceiptChequeID int, BankChequeNumber varchar(50), BankChequeDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceDescriptionEn varchar(250), ReferenceDescriptionAr nvarchar(500), ReferenceTransTypeID varchar(50), TransDate datetime, TransDueDate datetime, Settled decimal(18,6), Remaining decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), BankReconciliation bit, EmpID int, EmpTransTypeID varchar(50), EmpTransReferenceID int, AllowanceTypeID int, DeductionTypeID int, EmpTransID int, InvCostReCalculationID int, InvClosingID int, FADate datetime, FAAccumulatedDepreciation decimal(18,6), FAReversed bit, FADisposal bit, Reversed bit, Opening bit, Closing bit, CashBookID int, LCID int, ExternalReferenceID varchar(50), ExternalReferenceDate datetime, InternalVoucher bit, InterCompanyTrans bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(-1)

## AccountNonJournals  (rows in demo: 0, MasterTableFlag)
Screens: Account Non Journal / القيود الغير مرحلة
Columns: ID int NOT NULL, CompanyID int, VoucherID varchar(50) NOT NULL, VoucherDate datetime, JournalStatusID varchar(50), JournalNameID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CopyFromJournalID int, VirtualCompanyID int, PostingLayerID int, ProjectID int, TotalDebit decimal(18,6), TotalCredit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, Opening bit, Closing bit, ReferenceTableName varchar(250), ReferenceTableRecordID int, AutomaticVoucher bit, ValidateCheck bit, ValidateNote nvarchar(3000), ManualOpening bit, InternalVoucher bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## AccountOrderByTypes  (rows in demo: 4, SetupTableFlag)
Screens: Account Order By Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## AccountStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Account Statement Prerequisite / متطلبات كشف حساب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), LedgerAccounts nvarchar(500), LedgerAccountsDescriptionEn nvarchar(-1), LedgerAccountsDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DimensionFiltration bit, DimensionDescriptionEn varchar(5000), DimensionDescriptionAr varchar(5000), Landscape bit, CreatedUser int, CreatedDate datetime

## AccountStatementTemp  (rows in demo: 0)
Screens: Account Statement / كشف حساب
Columns: ID int NOT NULL, CompanyID int, RptID int, AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, JournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), LedgerAccountID int, LedgerAccountDescriptionEn nvarchar(500), LedgerAccountDescriptionAr nvarchar(500), CurrencyID varchar(4), Debit decimal(18,6), Credit decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReferenceTableName nvarchar(500), ReferenceTableRecordID int, ReferenceRecordDescriptionEn nvarchar(500), ReferenceRecordDescriptionAr nvarchar(500), ReferenceRecordCode varchar(250), ReferenceRecordDate datetime, ReferenceMainCurrencyID varchar(4), ReferenceMainCurrencyDebit decimal(18,6), ReferenceMainCurrencyCredit decimal(18,6), ReferenceMainCurrencySettled decimal(18,6), ReferenceMainCurrencyRemaining decimal(18,6), ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6), ReportCurrencySettled decimal(18,6), ReportCurrencyRemaining decimal(18,6)
Links: RptID -> AccountStatementRpt.ID

## AccountStatus  (rows in demo: 5, SetupTableFlag)
Screens: Account Status / حالة الحساب
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## AccountTypes  (rows in demo: 10, SetupTableFlag)
Screens: Account Types / أنواع الحساب
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## Budget  (rows in demo: 0)
Screens: Budget / الموازنة
Columns: ID int NOT NULL, CompanyID int, LedgerPeriodYearID int, PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, LedgerAccountID int, DescriptionEn nvarchar(510), BudgetControlTypeID varchar(50), StatusID varchar(50), BudgetAmount decimal(18,6), OrigionalBudgetID int, Note nvarchar(510), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, RevisedBugAmount decimal(18,0)
Links: StatusID -> BudgetStatus.ID; LedgerAccountID -> LedgerTable.ID; LedgerPeriodYearID -> LedgerPeriodYears.ID

## BudgetAllocationTypes  (rows in demo: 2, SetupTableFlag)
Screens: Allocation Type / نوع تحديد الموازنة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## BudgetControlLayerTypes  (rows in demo: 2, SetupTableFlag)
Screens: Budget Control Layer Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(510)

## BudgetControlTypes  (rows in demo: 3, SetupTableFlag)
Screens: Budget Control Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(510)

## BudgetDetails  (rows in demo: 0)
Screens: Budget Details / تفاصيل الموازنة
Columns: ID int NOT NULL, CompanyID int, BudgetID int, LedgerPeriodID int, BudgetAmount decimal(18,6)
Links: BudgetID -> Budget.ID; LedgerPeriodID -> LedgerPeriods.ID

## BudgetLedgerSourceTypes  (rows in demo: 2, SetupTableFlag)
Screens: Budget Ledger Source Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## BudgetPerDimension  (rows in demo: 0)
Screens: Budget Per Dimension / الموازنة لكل بعد
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), LedgerPeriodYearID int, LedgerSourceTypeID varchar(50), LedgerCategoryID int, LedgerAccountID int, OrgID int, OrgCategoryID int, EmpID int, ProjectID int, ProductID int, SiteID int, StoreID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), BudgetControlTypeID varchar(50), BudgetControlLayerID varchar(50), PeriodTypeID varchar(50), BudgetAmount decimal(18,6), PendingAmount decimal(18,6), ActualAmount decimal(18,6), RemainingAmount decimal(18,6), CreatedUser int, CreatedDate datetime

## BudgetPerLedger  (rows in demo: 0)
Screens: Budget Per ledger / الموازنة لكل دفتر استاذ
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), LedgerSourceTypeID varchar(50), LedgerAccountID int, LedgerCategoryID int, LedgerPeriodYearID int, BudgetControlTypeID varchar(50), BudgetControlLayerID varchar(50), PeriodTypeID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), BudgetAmount decimal(18,6), PendingAmount decimal(18,6), ActualAmount decimal(18,6), RemainingAmount decimal(18,6), Sites varchar(50), AllSites bit, Stores varchar(50), AllStores bit, Projects varchar(50), AllProjects bit, OrgCategories varchar(250), AllOrgCategories bit, Organizations varchar(50), AllOrganizations bit, Employees varchar(50), AllEmployees bit, Products varchar(50), AllProducts bit, CreatedUser int, CreatedDate datetime

## BudgetRpt  (rows in demo: 0, MasterTableFlag)
Screens: Budget PreRequisite / متطلبات الموازنة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), LedgerPeriodYearID int, LedgerPeriodID int, LedgerAccountID int, OrgID int, CreatedUser int, CretaedDate datetime

## BudgetStatus  (rows in demo: 5, SetupTableFlag)
Screens: Budget Status / حاله الموازنة
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## BudgetTemp  (rows in demo: 0)
Screens: Budget DashBoard / لوحة مؤشرات الموازنة
Columns: ID int NOT NULL, RptID int, CompanyID int, LedgerPeriodYearID int, LedgerPeriodID int, LedgerAccountID int, OrgID int, AnnualBudgetAmount decimal(18,6), PeriodBudgetAmount decimal(18,6), ActualPeriodAmount decimal(18,6), AmountDifference decimal(18,0), AmountIndicator varbinary, UpToPeriodBudgetAmount decimal(18,6), UpToPeriodActualAmount decimal(18,6)
Links: RptID -> BudgetRpt.ID

## BudgetTransPeriods  (rows in demo: 0)
Screens: Budget Transactions periods / فترات حركات الموازنة
Columns: ID int NOT NULL, CompanyID int, BudgetTransID int, BudgetStatusID varchar(50), FromDate datetime, ToDate datetime, BudgetControlTypeID varchar(50), BudgetControlLayerID varchar(50), PeriodTypeID varchar(50), LedgerCategoryID int, LedgerAccountID varchar(50), OrgID int, OrgCategoryID int, EmpID int, ProjectID int, ProductID int, SiteID int, StoreID int, BudgetAmount decimal(18,6), BudgetPercentage decimal(18,3), PendingAmount decimal(18,6), ActualAmount decimal(18,6), RemainingAmount decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1)

## BudgetTransactions  (rows in demo: 0)
Screens: Budget Transactions / حركات الموازنة
Columns: ID int NOT NULL, CompanyID int, BudgetStatusID varchar(50), FromDate datetime, ToDate datetime, BudgetControlTypeID varchar(50), BudgetControlLayerID varchar(50), PeriodTypeID varchar(50), LedgerCategoryID int, LedgerAccountID varchar(50), OrgID int, OrgCategoryID int, EmpID int, ProjectID int, ProductID int, SiteID int, StoreID int, BudgetAmount decimal(18,6), PendingAmount decimal(18,6), ActualAmount decimal(18,6), RemainingAmount decimal(18,6), ReferenceTable varchar(50), ReferenceRecordID int, ValidateCheck bit, ValidateNote nvarchar(-1)

## CashFlowCategoryTypes  (rows in demo: 3, SetupTableFlag)
Screens: CashFlowCategoryTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## Currencies  (rows in demo: 15, SetupTableFlag)
Screens: Currencies / العملات
Columns: ID varchar(4) NOT NULL, CompanyID int, Symbol varchar(4), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NumberOfDecimals int, ProfitLedgerAccountID int, LossLedgerAccountID int, Note nvarchar(500)

## CurrencyExchanges  (rows in demo: 0, SetupTableFlag)
Screens: Currency Exchange / صرف العملات
Columns: ID int NOT NULL, CompanyID int, CurrencyID varchar(4), ToCurrencyID varchar(4), ExchangeRate decimal(18,6), ToDate datetime, HelpNote nvarchar(500), Note nvarchar(500)
Links: CurrencyID -> Currencies.ID

## CustAdrReport  (rows in demo: 0)
Screens: CustAdrReport / 
Columns: ID int NOT NULL, CompanyID int, LanguageID int, Name nvarchar(500), DateOfBirth date, Weight decimal(18,3), Height decimal(18,3), Gender bit, DrugsName nvarchar(500), SusManufAndBatchNo nvarchar(500), SusStartDate date, SusDoseRoute decimal(18,3), SusPurposeOfUse nvarchar(500), ConManufAndBatchNo nvarchar(500), ConStartDate date, ConEndDate date, ConDoseRoute decimal(18,3), ConPurposeOfUse nvarchar(500), Adverse1 nvarchar(-1), Adverse2 nvarchar(-1), DateEventStarted date, DateEventEnd date, ActionTaken int, OutcomeOfADR int, SeriousnessOfADR int, ReporterName nvarchar(500), ReporterAddress nvarchar(500), ReporterDate date, ReporterEmail nvarchar(500), ReporterPhone nvarchar(500), ReporterSignature nvarchar(500)

## CustAgingRpt  (rows in demo: 0, MasterTableFlag)
Screens: Customer Aging Presrequisite / متطلبات عمر ذممة العميل; Customer Aging Summary Presrequisite / متطلبات ملخص عُمر ذممة العملاء
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), ParentCustomers varchar(250), ParentCustomersDescriptionEn nvarchar(-1), ParentCustomersDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionAr nvarchar(-1), CustPostingProfilesDescriptionEn nvarchar(-1), SalesMans varchar(250), SalesManDescriptionEn nvarchar(-1), SalesManDescriptionAr nvarchar(-1), AccountStatusID varchar(50), AccountStatusDescriptionEn nvarchar(500), AccountStatusDescriptionAr nvarchar(500), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(500), CurrenciesDescriptionAr nvarchar(500), TotalOfSubCustomers bit, Accumulated bit, ByInvoiceDueDate bit, ExcludeZeroBalance bit, ByInvoiceDate bit, InterCompanyTrans bit, InternalVoucher bit, CustStatementRptID int, SummaryFlag bit

## CustAgingTemp  (rows in demo: 0)
Screens: Customer Aging Summary / ملخص مديونية العميل; Customer Aging / مديونية العميل
Columns: ID int NOT NULL, RptID int, CompanyID int, ParentCustID int, ParentCustCode varchar(50), ParentCustDescriptionEn nvarchar(500), ParentCustDescriptionAr nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), LastTransactionDate datetime, InvoiceNo varchar(50), CustPO varchar(250), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), AccountJournalID int, AccountJournalTransID int, ReferenceTableName varchar(50), ReferenceTableRecordID int, ReferenceRecordCode varchar(50), InvoiceAmount decimal(18,6), InvoiceBalance decimal(18,6), InvoiceDate datetime, InvoiceDueDate datetime, DifferenceDays int, P0 decimal(18,6), P1 decimal(18,6), P2 decimal(18,6), P3 decimal(18,6), P4 decimal(18,6), P5 decimal(18,6), P6 decimal(18,6), P7 decimal(18,6), NonSettledAmount decimal(18,6), Temp bit
Links: RptID -> CustAgingRpt.ID

## CustBalanceConfirmationRpt  (rows in demo: 0, MasterTableFlag)
Screens: Customer Balance Confirmation Prerequisites / متطلبات تأكيد رصيد العملاء
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), CustGroupID int, CustGroupCode varchar(50), CustGroupDescriptionEn varchar(-1), CustGroupDescriptionAr varchar(-1), ParentCustomers varchar(250), ParentCustomersDescriptionEn varchar(-1), ParentCustomersDescriptionAr varchar(-1), Customers varchar(250), CustomersDescriptionEn varchar(-1), CustomersDescriptionAr varchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), BalanceDate datetime, TotalOfSubCustomers bit

## CustBalanceConfirmationTemp  (rows in demo: 0)
Screens: CustBalanceConfirmationTemp / 
Columns: ID int NOT NULL, RptID int, CompanyID int, BalanceDate datetime, ParentCustID int, ParentCustCode varchar(50), ParentCustDescriptionEn nvarchar(500), ParentCustDescriptionAr nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn varchar(250), SalesManDescriptionAr varchar(250), LastTransactionDate datetime, Balance decimal(18,6), BalanceNatureDescriptionEn nvarchar(500), BalanceNatureDescriptionAr nvarchar(500), Temp bit
Links: RptID -> CustBalanceConfirmationRpt.ID

## CustBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Customer Balance Prerequisite / رصيد عميل مسبق
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(-1), CustGroupsDescriptionAr nvarchar(-1), ParentCustomers varchar(250), ParentCustomersDescriptionEn nvarchar(-1), ParentCustomersDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionAr nvarchar(-1), CustPostingProfilesDescriptionEn nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), InterCompanyTrans bit, InternalVoucher bit, Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DueInvoices bit, TotalOfSubCustomers bit, Accumulated bit, ShowCustGroups bit, MergeVendTransactions bit, DimensionFiltration bit, Landscape bit

## CustBalanceTemp  (rows in demo: 0)
Screens: Customer Balance / رصيد العملاء
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionEn nvarchar(500), CustGroupDescriptionAr nvarchar(500), ParentCustID int, ParentCustCode varchar(50), ParentCustDescriptionEn nvarchar(500), ParentCustDescriptionAr nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), LastTransactionDate datetime, CustPostingProfileID int, CustPostingProfileDescriptionAr nvarchar(500), CustPostingProfileDescriptionEn nvarchar(500), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), Temp bit
Links: RptID -> CustBalanceRpt.ID

## CustCollectors  (rows in demo: 0)
Screens: Customer Collectors / محصلين العملاء
Columns: ID int NOT NULL, CompanyID int, Active bit, CustID int, CustName nvarchar(510), CollectorID int, CreatedDate datetime, CreatedUser int, Note nvarchar(1000)

## CustContactUs  (rows in demo: 0)
Screens: Customer Contact Us / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Mobile varchar(30), Email varchar(250), Notes nvarchar(500), Location varchar(255), PriorityID int, DepartmentName varchar(255), ContactMessage varchar(-1)

## CustContacts  (rows in demo: 0, MasterTableFlag)
Screens: Customer Contacts / جهات الاتصال العميل; My Contacts / جهات الاتصال الخاصة بي
Columns: ID int NOT NULL, CompanyID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PrimaryContact bit, RoleID int, ContactReferenceTypeID nvarchar(500), Telephone varchar(30), Mobile varchar(30), Fax varchar(250), Email varchar(250), Address nvarchar(500), Note nvarchar(500)
Links: RoleID -> GenContactRoles.ID

## CustCreditNoteCompanies  (rows in demo: 0)
Screens: Customer Credit Note Companies / 
Columns: ID int NOT NULL, CompanyID int, CustCreditNoteID int, TransCompanyID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, CurrencyID varchar(4), CreditAmount decimal(18,6), MainCurrencyID varchar(4), CreditExchangeRate decimal(18,6), MainCurrencyCreditAmount decimal(18,6), InvoicesCreditExchangeRate decimal(18,6), MainCurrencyInvoicesCreditAmount decimal(18,6), MainCurrencyDifferentExchangeRateAmount decimal(18,6), AccountJournalTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: CustCreditNoteID -> CustCreditNotes.ID; CustPostingProfileID -> CustPostingProfiles.ID

## CustCreditNoteDetails  (rows in demo: 0)
Screens: Customer Credit Note Details / تفاصيل مذكرة العملاء الدائنة
Columns: ID int NOT NULL, CompanyID int, Checked bit, CustCreditNoteID int, CustID int, ReferenceAccountJournalTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, CustPostingProfileID int, CurrencyID varchar(4), ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), RemainingInDueDate decimal(18,6), CreditAmount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyCreditAmount decimal(18,6), IsSettled bit, ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ReferenceRecordTypeID -> AccountJournalReferenceTypes.ID; ReferenceAccountJournalTransID -> AccountJournalTrans.ID; CustCreditNoteID -> CustCreditNotes.ID; CustPostingProfileID -> CustPostingProfiles.ID

## CustCreditNoteStatus  (rows in demo: 10, SetupTableFlag)
Screens: Customer Credit Note Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, ColorID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CustCreditNoteTypes  (rows in demo: 1, SetupTableFlag)
Screens: Customer Credit Note Types / انواع مذكرة العملاء الدائنة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, JournalNameID int

## CustCreditNotes  (rows in demo: 0)
Screens: Credit Notes / إشعار دائن
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CreditNoteDate datetime, CreditNoteStatusID varchar(50), CustID int, InvoiceNo varchar(50), CustPostingProfileID int, CustBalance decimal(18,6), CreditNoteTypeID int, LedgerAccountID int, ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), AmountAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmountManual decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyAmountAfterTax decimal(18,6), InvoicesCreditExchangeRate decimal(18,6), MainCurrencyInvoicesCreditAmount decimal(18,6), AutoSettlement bit, EnforceSettlement bit, FetchingTypeID varchar(50), FetchUntilDate datetime, AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CreditNoteStatusID -> CustCreditNoteStatus.ID

## CustDebitNoteTypes  (rows in demo: 1, SetupTableFlag)
Screens: Customer Debit Note Types / انواع مذكرة العملاء المدينة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, JournalNameID int

## CustDebitNotes  (rows in demo: 0)
Screens: Debit Notes / إشعار مدين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DebitNoteDate datetime, DebitNoteStatusID varchar(50), CustID int, CustPostingProfileID int, InvoiceNo varchar(50), CustBalance decimal(18,6), DebitNoteTypeID int, LedgerAccountID int, OrgID int, ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), Amount decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), AmountAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmountManual decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyAmountAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: DebitNoteStatusID -> CustCreditNoteStatus.ID

## CustDepartments  (rows in demo: 0, MasterTableFlag)
Screens: Customer Departments / أقسام العملاء
Columns: ID int NOT NULL, CompanyID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Address nvarchar(500)

## CustDiscountTypePosition  (rows in demo: 0, MasterTableFlag)
Screens: Discount Type Position / منصب نوع الخصم
Columns: ID int NOT NULL, CompanyID int, PositionID int, DiscountTypeID int

## CustDiscountTypeStatus  (rows in demo: 2, SetupTableFlag)
Screens: Customer Discount Type Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## CustDiscountTypes  (rows in demo: 4, SetupTableFlag)
Screens: Customer Discount Types / انواع خصومات العميل
Columns: ID int NOT NULL, CompanyID int, DiscountTypeStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DiscountPercentage decimal(18,6), MaximumDiscountPercentage decimal(18,6), Manual bit, PositionControl bit, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int

## CustGroupReceiptMethods  (rows in demo: 0)
Screens: Customer Group Receipt Methods / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OnAccount bit, ReceiptMethodID int, CustID int, CustGroupID int

## CustGroups  (rows in demo: 2, SetupTableFlag)
Screens: Customer Groups / مجموعات العملاء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustSeqID int, CustTypeID int, CustPostingProfileID int, PaymentTermID int, ReceiptMethodID int, InvestorTypeID varchar(50), AllowInvoicesTransactions bit, AllowReceiptsTransactions bit, AllowOverdue bit, TaxGroupID int, IgnoreCreditLimit bit, OverdueGracePeriod int, IncludeNonWithdrawnCheques bit, B2BFlag bit, AllowMultiPaymentMethod bit
Links: CustPostingProfileID -> CustPostingProfiles.ID; CustSeqID -> SysSequences.ID

## CustInformationModifications  (rows in demo: 0)
Screens: Customer Modification / تعديل العميل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationStatusID varchar(50), ModificationDate datetime, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DescriptionEnPrevious nvarchar(500), DescriptionEnNew nvarchar(500), DescriptionArPrevious nvarchar(500), DescriptionArNew nvarchar(500), ParentIDPrevious int, ParentID int, CustGroupIDPrevious int, CustGroupID int, CustTypeIDPrevious int, CustTypeID int, InvoiceCustIDPrevious int, InvoiceCustID int, CustUserIDPrevious int, CustUserID int, AccountStatusIDPrevious varchar(50), AccountStatusID varchar(50), CustPostingProfileIDPrevious int, CustPostingProfileID int, PaymentTermIDPrevious int, PaymentTermID int, ReceiptMethodIDPrevious int, ReceiptMethodID int, IgnoreCreditLimitPrevious bit, IgnoreCreditLimit bit, CreditLimitPrevious decimal(18,6), CreditLimit decimal(18,6), CreditLimitExceedPrevious decimal(18,6), CreditLimitExceed decimal(18,6), AllowInvoicesTransactionsPrevious bit, AllowInvoicesTransactions bit, AllowReceiptsTransactionsPrevious bit, AllowReceiptsTransactions bit, VendIDPrevious int, VendID int, ConsiderParentCreditPrevious bit, ConsiderParentCredit bit, CreditBlockedPrevious bit, CreditBlocked bit, AllowOverduePrevious bit, AllowOverdue bit, ExpiryDatePrevious datetime, ExpiryDate datetime, TelPrevious varchar(50), Tel varchar(50), FaxPrevious varchar(50), Fax varchar(50), WebSitePrevious varchar(50), WebSite varchar(50), LogoPrevious image, Logo image, EmailPrevious varchar(250), Email varchar(250), MapUrlPrevious varchar(-1), MapUrl varchar(-1), SalesManIDPrevious int, SalesManID int, OrgCategoryIDPrevious int, OrgCategoryID int, AddressPrevious varchar(250), Address varchar(250), CountryIDPrevious varchar(5), CountryID varchar(5), CityIDPrevious int, CityID int, RegistrationNumberPrevious varchar(50), RegistrationNumber varchar(50), RegistrationCityOfIssuePrevious int, RegistrationCityOfIssue int, TaxNumberPrevious varchar(50), TaxNumber varchar(50), TaxGroupIDPrevious int, TaxGroupID int, TaxExemptionNumberPrevious varchar(50), TaxExemptionNumber varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CustID -> CustTable.ID; OrgCategoryID -> HrOrgCategories.ID; OrgCategoryIDPrevious -> HrOrgCategories.ID

## CustInformationModificationsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Customer Information Modifications Prerequisite / متطلبات تعديل معلومات العميل
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, Todate datetime, CustID int, CustGroupID int

## CustInformationModificationsTemp  (rows in demo: 0)
Screens: CustInformationModificationsTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, Code varchar(50), ModificationStatusID varchar(50), ModificationDate datetime, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DescriptionEnPrevious nvarchar(500), DescriptionEnNew nvarchar(500), DescriptionArPrevious nvarchar(500), DescriptionArNew nvarchar(500), ParentIDPrevious int, ParentID int, CustGroupIDPrevious int, CustGroupID int, CustTypeIDPrevious int, CustTypeID int, InvoiceCustIDPrevious int, InvoiceCustID int, CustUserIDPrevious int, CustUserID int, AccountStatusIDPrevious varchar(50), AccountStatusID varchar(50), CustPostingProfileIDPrevious int, CustPostingProfileID int, PaymentTermIDPrevious int, PaymentTermID int, ReceiptMethodIDPrevious int, ReceiptMethodID int, IgnoreCreditLimitPrevious bit, IgnoreCreditLimit bit, CreditLimitPrevious decimal(18,6), CreditLimit decimal(18,6), CreditLimitExceedPrevious decimal(18,6), CreditLimitExceed decimal(18,6), AllowInvoicesTransactionsPrevious bit, AllowInvoicesTransactions bit, AllowReceiptsTransactionsPrevious bit, AllowReceiptsTransactions bit, VendIDPrevious int, VendID int, ConsiderParentCreditPrevious bit, ConsiderParentCredit bit, CreditBlockedPrevious bit, CreditBlocked bit, AllowOverduePrevious bit, AllowOverdue bit, ExpiryDatePrevious datetime, ExpiryDate datetime, TelPrevious varchar(50), Tel varchar(50), FaxPrevious varchar(50), Fax varchar(50), WebSitePrevious varchar(50), WebSite varchar(50), LogoPrevious image, Logo image, EmailPrevious varchar(250), Email varchar(250), MapUrlPrevious varchar(-1), MapUrl varchar(-1), SalesManIDPrevious int, SalesManID int, OrgCategoryIDPrevious int, OrgCategoryID int, AddressPrevious varchar(250), Address varchar(250), CountryIDPrevious varchar(5), CountryID varchar(5), CityIDPrevious int, CityID int, CRNumberPrevious varchar(50), CRNumber varchar(50), CRCityOfIssuePrevious int, CRCityOfIssue int, TaxNumberPrevious varchar(50), TaxNumber varchar(50), TaxGroupIDPrevious int, TaxGroupID int, TaxExemptionNumberPrevious varchar(50), TaxExemptionNumber varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: RptID -> CustInformationModificationsRpt.ID; OrgCategoryID -> HrOrgCategories.ID; OrgCategoryIDPrevious -> HrOrgCategories.ID

## CustInstallmentTransTypes  (rows in demo: 1, SetupTableFlag)
Screens: Customer Installment Trans Types / انواع حركات أقساط العملاء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## CustInstallmentTypes  (rows in demo: 1, SetupTableFlag)
Screens: Customer Installment Types / انواع أقساط العملاء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InstallmentCount int, MonthlyFeePercentage decimal(6,3), MinimumInstallmentCount int, MaximumInstallmentCount int, CustGroups varchar(255), ExcludeFromRevenu bit, IncludeFirstPaymentInRevenu bit, AllowManualInstallments bit, AllowInstallmentsPerLine bit, AllowPurchase bit, Note nvarchar(1000)

## CustInvoiceReturnTrans  (rows in demo: 0)
Screens: Customer Invoice Return Trans / 
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, CustInvoiceReturnID int, CustInvoiceID int, CustInvoiceTransID int, CustInvoiceTransTypeID int, LedgerAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProjectID int, QtyOriginal decimal(18,6), AmountOriginal decimal(18,6), DiscountTypeID int, DiscountPerUnitOriginal decimal(18,6), QtyReturned decimal(18,6), QtyRemaining decimal(18,6), Qty decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), Note nvarchar(1000)
Links: CustInvoiceTransTypeID -> CustInvoiceTransTypes.ID

## CustInvoiceReturns  (rows in demo: 0)
Screens: Customer Invoice Returns / إرجاع فاتورة العميل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReturnDate datetime, ReturnStatusID varchar(50), CustID int, CustInvoiceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, PaymentTermID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReturnAll bit, LedgerVoucherID varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CustInvoiceID -> CustInvoices.ID; CustID -> CustTable.ID; ReturnStatusID -> SalesReturnStatus.ID

## CustInvoiceTrans  (rows in demo: 0)
Screens: Customer Invoice Trans / حركات فواتير العملاء
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, CustInvoiceID int, CustInvoiceTransTypeID int, LedgerAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProjectID int, Qty decimal(18,6), ReturnQty decimal(18,6), SalesAmount decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTypeID int, DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), InstallmentCount int, InstallmentFeePercentage decimal(18,4), InstallmentFeeAmount decimal(18,6), OriginalAmount decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReferenceTableName varchar(50), ReferenceTableTransName varchar(250), Note nvarchar(1000)
Links: CustInvoiceTransTypeID -> CustInvoiceTransTypes.ID

## CustInvoiceTransTypes  (rows in demo: 3, SetupTableFlag)
Screens: Customer Invoice Trans Types / انواع حركات فواتير العملاء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LedgerAccountID int, UnitPrice decimal(18,6), PriceMethodTypeID varchar(50), FormulaQuery varchar(-1), TaxGroupID int

## CustInvoices  (rows in demo: 0)
Screens: Customer Invoices / فواتير العملاء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CustInvoiceDate datetime, CustInvoiceStatusID varchar(50), CustID int, InvoiceNo varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, PaymentTermID int, CustInvoiceDueDate datetime, CustInstallmentTypeID int, TaxGroupID int, TaxExemptionNumber varchar(50), OrgID int, ProjectID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,2), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReferenceDocument varchar(50), ReferenceDate datetime, ReceiptAmount decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountID int, ReceiptAccountCode varchar(50), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CashierID int, CashBookID int, ReferenceTableName varchar(250), ReferenceTableTransName varchar(250), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## CustLC  (rows in demo: 0)
Screens: Customer LC / العميل - خطاب اعتماد
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreditLimit decimal(18,6), PaymentTermID int, CreditBlocked bit, ConsiderParentCredit bit, ExpiryDate datetime, DefaultFlag bit, ConsiderPendingCheques bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PaymentTermID -> CashPaymentTerms.ID; StatusID -> CustLCStatus.ID

## CustLCStatus  (rows in demo: 5, SetupTableFlag)
Screens: Customer LC Status / العميل - حالة خطاب اعتماد
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note text

## CustLocations  (rows in demo: 0)
Screens: Customer Locations / 
Columns: ID int NOT NULL, CompanyID int, CustID int, DescriptionEn varchar(250), DescriptionAr varchar(250), DeliveryAddressID int, MapUrl varchar(-1), MapUrlDescription varchar(-1), DefaultLocation bit

## CustOverDueStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Customer OverDue Statement Prerequisite / بيان متأخر الدفع لعميل مسبق
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroupID int, CustGroupDescriptionEn nvarchar(500), CustGroupDescriptionAr nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), CustPostingProfileID int, CustPostingProfileDescriptionAr nvarchar(500), CustPostingProfileDescriptionEn nvarchar(500), CurrencyID varchar(4), AccountStatusID varchar(50), AccountJournalStatusID varchar(50), DebitTransaction bit, CreditTransaction bit, ExcludeZeroBalance bit, ExcludeReversed bit, Accumulated bit
Links: AccountJournalStatusID -> AccountJournalStatus.ID; AccountStatusID -> AccountStatus.ID; CurrencyID -> Currencies.ID; CustPostingProfileID -> CustPostingProfiles.ID

## CustOverDueStatementTemp  (rows in demo: 0)
Screens: CustOverDueStatementTemp / 
Columns: ID int NOT NULL, RptID int, CompanyID int, JournalID varchar(50), VoucherID varchar(50), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), SalesManCode varchar(50), SalesManDescriptionEn varchar(250), SalesManDescriptionAr varchar(250), LastTransactionDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, CustPostingProfileDescriptionAr nvarchar(500), CustPostingProfileDescriptionEn nvarchar(500), LedgerID int, TransDate datetime, TransDueDate datetime, JournalStatusID varchar(50), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), TransReferenceID varchar(50), TransReferenceCode varchar(150), Settled decimal(18,6), Remaining decimal(18,6), Temp bit
Links: RptID -> CustOverDueStatementRpt.ID

## CustPaymentTermTrans  (rows in demo: 0)
Screens: Customer Payment Term Trans / ; My Installments / أقساط الدفع الخاصة بي
Columns: ID int NOT NULL, CompanyID int, CustID int, PaymentTermID int, OrigionalDueDate datetime, OrigionalAmount decimal(18,6), DueDate datetime, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceTableTransName varchar(250), ReferenceRecordTransID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## CustPostingProfileDetails  (rows in demo: 2, MasterTableFlag)
Screens: Customers Posting Profile Details / تفاصيل ترحيل حسابات العملاء
Columns: ID int NOT NULL, CompanyID int, CustPostingProfileID int, PostingTypeID varchar(50), CustGroupID int, CustID int, LedgerAccountID int, Note nvarchar(500)
Links: CustGroupID -> CustGroups.ID; CustPostingProfileID -> CustPostingProfiles.ID; LedgerAccountID -> LedgerTable.ID; PostingTypeID -> SysPostingTypes.ID

## CustPostingProfiles  (rows in demo: 1, SetupTableFlag)
Screens: Customer Posting Profiles / ملف ترحيل حسابات العملاء
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CustPriceMethodTypes  (rows in demo: 3, SetupTableFlag)
Screens: Customer Price Method Types / 
Columns: ID varchar(20) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## CustReceiptTransCompanies  (rows in demo: 0)
Screens: Customer Receipt Trans Companies / 
Columns: ID int NOT NULL, CompanyID int, CustReceiptID int, CustReceiptTransID int, TransCompanyID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, CurrencyID varchar(4), ReceiptAmount decimal(18,6), MainCurrencyID varchar(4), ReceiptExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), InvoicesReceiptExchangeRate decimal(18,6), MainCurrencyInvoicesReceiptAmount decimal(18,6), MainCurrencyDifferentExchangeRateAmount decimal(18,6), AccountJournalTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: CustPostingProfileID -> CustPostingProfiles.ID; CustReceiptID -> CustReceipts.ID; CustReceiptTransID -> CustReceiptTrans.ID

## CustSettlement  (rows in demo: 0)
Screens: Customer Settlement / تسوية العملاء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SettlementDate datetime, SettlementStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, CustGroupID int, CurrencyID varchar(4), TransCompanies varchar(50), CustPostingProfileID int, TransTypeID varchar(50), OrderByTypeID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedDate datetime, CreatedUser int, PostedDate datetime, PostedUser int, Note nvarchar(1000)
Links: CurrencyID -> Currencies.ID

## CustSettlementCust  (rows in demo: 0)
Screens: Customer Settlement Customers / 
Columns: ID int NOT NULL, CompanyID int, CustSettlementID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), SettlementAmount decimal(18,6), CustPostingProfileID int, TransTypeID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: CustSettlementID -> CustSettlement.ID

## CustSettlementCustDetails  (rows in demo: 0)
Screens: Customer Settlement Customer Details / تفاصيل تسوية العملاء
Columns: ID int NOT NULL, CompanyID int, CustSettlementID int, CustSettlementCustID int, CustID int, AccountJournalTransID int, CustPostingProfileID int, SettlementAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencySettlementAmount decimal(18,6), ReferenceAccountJournalTransID int, ReferenceCompanyID int, ReferenceCustPostingProfileID int, ReferenceExchangeRate decimal(18,6), ReferenceMainCurrencySettlementAmount decimal(18,6)
Links: CustPostingProfileID -> CustPostingProfiles.ID; CustSettlementID -> CustSettlement.ID; CustSettlementCustID -> CustSettlementCust.ID

## CustSettlementCustTrans  (rows in demo: 0)
Screens: Customer Settlement Customer Transactions / حركات تسوية العملاء
Columns: ID int NOT NULL, CompanyID int, CustSettlementID int, CustSettlementCustID int, CustID int, VoucherID varchar(50), AccountJournalID int, AccountJournalTransID int, ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(50), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), Debit decimal(18,6), Credit decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), SettlementAmount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencySettlementAmount decimal(18,6), CustPostingProfileID int, ReferenceDocument varchar(50), ReferenceDate datetime
Links: AccountJournalID -> AccountJournals.ID; AccountJournalTransID -> AccountJournalTrans.ID; CustPostingProfileID -> CustPostingProfiles.ID; CustSettlementID -> CustSettlement.ID; CustSettlementCustID -> CustSettlementCust.ID

## CustSettlementCustTransDetails  (rows in demo: 0)
Screens: Customer Settlement Customer Transaction Details / 
Columns: ID int NOT NULL, CompanyID int, CustSettlementID int, CustSettlementCustID int, CustSettlementCustTransID int, CustID int, VoucherID varchar(50), AccountJournalID int, AccountJournalTransID int, ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, CustPostingProfileID int, CurrencyID varchar(4), Debit decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), SettlementAmount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencySettlementAmount decimal(18,6), ReferenceCompanyID int, ReferenceCustSettlementCustTransID int, ReferenceVoucherID varchar(50), ReferenceAccountJournalID int, ReferenceAccountJournalTransID int, ReferenceCustPostingProfileID int, ReferenceCredit decimal(18,6), ReferenceSettled decimal(18,6), ReferenceRemaining decimal(18,6), ReferenceExchangeRate decimal(18,6), ReferenceMainCurrencyCredit decimal(18,6), ReferenceMainCurrencySettled decimal(18,6), ReferenceMainCurrencyRemaining decimal(18,6), ReferenceMainCurrencySettlementAmount decimal(18,6), IsSettled bit
Links: CustSettlementID -> CustSettlement.ID; CustSettlementCustID -> CustSettlementCust.ID; CustSettlementCustTransID -> CustSettlementCustTrans.ID

## CustStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Customer Statement Prerequisite / متطلبات كشف حساب العميل
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn nvarchar(500), CustGroupsDescriptionAr nvarchar(500), ParentCustomers varchar(250), ParentCustomersDescriptionEn nvarchar(-1), ParentCustomersDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), CustPostingProfiles varchar(250), CustPostingProfilesDescriptionAr nvarchar(-1), CustPostingProfilesDescriptionEn nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn nvarchar(-1), SalesMansDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), InterCompanyTrans bit, InternalVoucher bit, Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DueInvoices bit, TotalOfSubCustomers bit, Accumulated bit, ShowAging bit, ShowCustGroups bit, ShowParentCustomer bit, MergeVendTransactions bit, DimensionFiltration bit, Landscape bit

## CustStatementTemp  (rows in demo: 0)
Screens: Customer Statement / كشف حساب العميل
Columns: ID int NOT NULL, CompanyID int, RptID int, AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, JournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvoiceNo varchar(50), CustGroupID int, CustGroupDescriptionEn nvarchar(500), CustGroupDescriptionAr nvarchar(500), ParentCustID int, ParentCustCode varchar(50), ParentCustDescriptionEn nvarchar(500), ParentCustDescriptionAr nvarchar(500), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), LastTransactionDate datetime, SalesManID int, SalesManCode varchar(50), SalesManDescriptionEn nvarchar(500), SalesManDescriptionAr nvarchar(500), CustPostingProfileID int, CustPostingProfileDescriptionAr nvarchar(500), CustPostingProfileDescriptionEn nvarchar(500), LedgerID int, Debit decimal(18,6), Credit decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, Temp bit
Links: RptID -> CustStatementRpt.ID

## CustSubscriptionApplicationStatus  (rows in demo: 4, SetupTableFlag)
Screens: Portal Customer Application Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int

## CustSubscriptionApplications  (rows in demo: 0)
Screens: Portal Customer Applications / 
Columns: ID int NOT NULL, CompanyID int, CustID int NOT NULL, SubscriptionID int, ApplicationStatusID varchar(20), Description varchar(255), DBName varchar(255), SolutionID int, SolutionVersion varchar(10), LicenseAmount real, UsersCount int, LimitedUsersCount int, ExternalUsersCount int, LicenseStartDate datetime, LicenseEndDate datetime, LayerID varchar(3), AllowMobileNotifications bit, Note varchar(500), CreatedUser int, CreatedDate datetime

## CustSubscriptionStatus  (rows in demo: 3, SetupTableFlag)
Screens: Portal Customer Subscription Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int

## CustSubscriptionTrans  (rows in demo: 0)
Screens: Portal Customer Subscription Trans / 
Columns: ID int NOT NULL, CompanyID int, SubscriptionID int, ProductID int, Qty int, Amount decimal(18,5), TotalAmount decimal(18,5), NumberOfMonths int, NetTotalAmount decimal(18,5), DiscountPercentage decimal(18,5), DiscountAmount decimal(18,5), TotalAfterDiscount decimal(18,5), Note varchar(255)

## CustSubscriptions  (rows in demo: 0)
Screens: Portal Customer Subscriptions / 
Columns: ID int NOT NULL, CompanyID int, CustID int, ProductClassificationID int, ProductID int, SalesPackageTypeID int, PaymentTermID int, SubscriptionStatusID varchar(20), Description nvarchar(500), ServerName varchar(255), SQLServerName varchar(255), ServerCode varchar(1000), DomainName varchar(255), ServerWebLink varchar(500), LastActivationDate datetime, StartDate datetime, EndDate datetime, TotalAmount decimal(18,5), TotalTransDiscount decimal(18,5), TotalAfterTransDiscount decimal(18,5), CouponDiscountPercentage decimal(18,5), CouponDiscountAmount decimal(18,5), TotalAfterDiscount decimal(18,5), TaxPercentage decimal(6,2), TaxAmount decimal(18,5), TotalAfterTax decimal(18,5), CurrencyID varchar(4), MaxActiveApps int, TrioTracerURL varchar(255), TrioLogisticsURL varchar(255), TrioPlazaURL varchar(255), TrioPOSURL varchar(255), Note varchar(500), CreatedUser int, CreatedDate datetime

## CustTable  (rows in demo: 284, MasterTableFlag)
Screens: Investors / المستثمرين; Customers / العملاء; Patients / المرضى; Insurance Companies / شركات التأمين; My Account / حسابي
Columns: ID int NOT NULL, CompanyID int, ParentID int, Code varchar(50), CustGroupID int, CustTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PartnerID int, LegalName nvarchar(500), InvoiceCustID int, CustUserID int, AccountStatusID varchar(50), IndustryID int, CustPostingProfileID int, PaymentTermID int, ReceiptMethodID int, InsuranceCustGroupID int, InvestorTypeID varchar(50), CurrencyID varchar(4), ConsiderParentCredit bit, CreditBlocked bit, AllowOverdue bit, IgnoreCreditLimit bit, CreditLimit decimal(18,6), CreditLimitExceed decimal(18,6), AllowInvoicesTransactions bit, AllowReceiptsTransactions bit, IncludeNonWithdrawnCheques bit, ExpiryDate datetime, RegistrationNumber varchar(250), RegistrationCityOfIssue int, Tel varchar(50), Mobile varchar(50), Fax varchar(50), WebSite varchar(50), Logo image, Email varchar(250), EmailSO varchar(250), EmailInvoice varchar(250), LinkedIn varchar(250), MapUrl varchar(-1), CountryID varchar(5), State nvarchar(100), CityID int, DistrictID int, Street nvarchar(500), PostCode nvarchar(100), UnitNo nvarchar(100), BuildingNo nvarchar(100), AdditionalNo nvarchar(100), ShortAddress nvarchar(100), Address nvarchar(500), SalesManID int, OrgCategoryID int, TaxNumber varchar(50), TaxGroupID int, TaxExemptionNumber varchar(50), VendID int, OldCustNum nvarchar(500), TrioCompanyID int, MaxActiveServers int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: AccountStatusID -> AccountStatus.ID; ReceiptMethodID -> CashReceiptMethods.ID; CustGroupID -> CustGroups.ID; CustPostingProfileID -> CustPostingProfiles.ID; ParentID -> CustTable.ID; OrgCategoryID -> HrOrgCategories.ID

## CustTypes  (rows in demo: 2, SetupTableFlag)
Screens: Customer Types / نوع العميل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note text

## CustUserRegistrations  (rows in demo: 0, MasterTableFlag)
Screens: Customer Registration / تسجيل العملاء
Columns: ID int NOT NULL, CompanyID int, UserName nvarchar(500), Password varchar(50), Mobile varchar(50), Email varchar(250), Address nvarchar(-1), UserImage varbinary, CreatedDate datetime, Note nvarchar(500)

## CustomerUserLogs  (rows in demo: 0)
Screens: Customer User Logs / تسجيلات المستخدمين الخاصة بالعميل
Columns: ID int NOT NULL, Status varchar(50), CustUserID int, ApplicationSource varchar(50), AppID int, LogInTime datetime, LogInNote varchar(255), LogOutTime datetime, TriedPassword varchar(100)

## CustomersUser  (rows in demo: 0)
Screens: Customer Users / المستخدمين الخاصين بالعميل
Columns: ID int NOT NULL, CompanyID int, LanguageID int, Active bit, UserName nvarchar(500), NationalityID varchar(5), DateOfBirth datetime, GenderID int, Email varchar(255), Mobile varchar(30), Password nvarchar(100), SentEmailDate datetime, SentEmailCode varchar(30), SentSMSDate datetime, SentSMSCode varchar(30), CreatedDate datetime, CreatedSource varchar(50), CustID int, Note text

## DimensionAllocationVehicleTrans  (rows in demo: 0, SetupTableFlag)
Screens: Dimension Allocation Vehicle Trans / 
Columns: ID int NOT NULL, CompanyID int, DimensionAllocationVehicleID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VehicleID int, AllocationPercentage decimal(6,2), AllocationAmount decimal(18,6), MainCurrencyAllocationAmount decimal(18,6), Qty decimal(18,6), QtyTypeID varchar(50), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), LinkedMenuID int, LinkedRecordID int, LinkedTable varchar(250), AutomaticDimension bit, AutomaticFlag bit, MainReferenceTableName varchar(250), MainReferenceTableRecordID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime
Links: VehicleID -> FleetVehicles.ID

## DimensionAllocationVehicles  (rows in demo: 9, SetupTableFlag)
Screens: Dimension Allocation Vehicles / 
Columns: ID int NOT NULL, CompanyID int, LinkedMenuID int, LinkedRecordID int, LinkedTable varchar(50), VehicleID int, VehicleSizeID int, VehicleModelID varchar(255), VehicleTypeID varchar(255)

## DimensionMonthlySummaryRpt  (rows in demo: 0)
Screens: Dimension Monthly Summary / الملخص الشهري للأبعاد
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, DimensionsGroupLevelOne varchar(250), DimensionsGroupLevelOneDescriptionEn nvarchar(-1), DimensionsGroupLevelOneDescriptionAr nvarchar(-1), DimensionsGroupLevelTwo varchar(250), DimensionsGroupLevelTwoDescriptionEn nvarchar(-1), DimensionsGroupLevelTwoDescriptionAr nvarchar(-1), ParentLedgerID int, ParentCode varchar(50), ParentDescriptionEn nvarchar(500), ParentDescriptionAr nvarchar(500), FromLedgerID int, FromCode varchar(50), FromDescriptionEn nvarchar(500), FromDescriptionAr nvarchar(500), ToLedgerID int, ToCode varchar(50), ToDescriptionEn nvarchar(500), ToDescriptionAr nvarchar(500), LedgerTypeID varchar(50), AccountStatusID varchar(50), AccountStatusDescriptionEn nvarchar(500), AccountStatusDescriptionAr nvarchar(500), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), DebitTransaction bit, CreditTransaction bit, ExcludeZeroBalance bit, ExcludeReversed bit, ShowNullDimensions bit, PeriodDescriptionEn1 nvarchar(100), PeriodDescriptionAr1 nvarchar(100), PeriodDescriptionEn2 nvarchar(100), PeriodDescriptionAr2 nvarchar(100), PeriodDescriptionEn3 nvarchar(100), PeriodDescriptionAr3 nvarchar(100), PeriodDescriptionEn4 nvarchar(100), PeriodDescriptionAr4 nvarchar(100), PeriodDescriptionEn5 nvarchar(100), PeriodDescriptionAr5 nvarchar(100), PeriodDescriptionEn6 nvarchar(100), PeriodDescriptionAr6 nvarchar(100), PeriodDescriptionEn7 nvarchar(100), PeriodDescriptionAr7 nvarchar(100), PeriodDescriptionEn8 nvarchar(100), PeriodDescriptionAr8 nvarchar(100), PeriodDescriptionEn9 nvarchar(100), PeriodDescriptionAr9 nvarchar(100), PeriodDescriptionEn10 nvarchar(100), PeriodDescriptionAr10 nvarchar(100), PeriodDescriptionEn11 nvarchar(100), PeriodDescriptionAr11 nvarchar(100), PeriodDescriptionEn12 nvarchar(100), PeriodDescriptionAr12 nvarchar(100)
Links: AccountStatusID -> AccountStatus.ID

## DimensionMonthlySummaryTemp  (rows in demo: 0)
Screens: DimensionMonthlySummaryTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, DimensionsGroupLevelOne varchar(250), DimensionsGroupLevelOneDescriptionEn nvarchar(-1), DimensionsGroupLevelOneDescriptionAr nvarchar(-1), DimensionsGroupLevelTwo varchar(250), DimensionsGroupLevelTwoDescriptionEn nvarchar(-1), DimensionsGroupLevelTwoDescriptionAr nvarchar(-1), LedgerID int, LedgerCode varchar(50), LedgerDescriptionAr nvarchar(500), LedgerDescriptionEn nvarchar(500), ParentLedgerID int, ParentLedgerCode varchar(50), ParentLedgerDescriptionEn nvarchar(500), ParentLedgerDescriptionAr nvarchar(500), PeriodDebit1 decimal(18,6), PeriodCredit1 decimal(18,6), PeriodDebit2 decimal(18,6), PeriodCredit2 decimal(18,6), PeriodDebit3 decimal(18,6), PeriodCredit3 decimal(18,6), PeriodDebit4 decimal(18,6), PeriodCredit4 decimal(18,6), PeriodDebit5 decimal(18,6), PeriodCredit5 decimal(18,6), PeriodDebit6 decimal(18,6), PeriodCredit6 decimal(18,6), PeriodDebit7 decimal(18,6), PeriodCredit7 decimal(18,6), PeriodDebit8 decimal(18,6), PeriodCredit8 decimal(18,6), PeriodDebit9 decimal(18,6), PeriodCredit9 decimal(18,6), PeriodDebit10 decimal(18,6), PeriodCredit10 decimal(18,6), PeriodDebit11 decimal(18,6), PeriodCredit11 decimal(18,6), PeriodDebit12 decimal(18,6), PeriodCredit12 decimal(18,6), Temp bit
Links: RptID -> DimensionMonthlySummaryRpt.ID

## DimensionStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Dimensions Statement PreRequisite / متطلبات كشف الابعاد
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, DimensionsGroupLevelOne varchar(250), DimensionsGroupLevelOneDescriptionEn nvarchar(-1), DimensionsGroupLevelOneDescriptionAr nvarchar(-1), DimensionsGroupLevelTwo varchar(250), DimensionsGroupLevelTwoDescriptionEn nvarchar(-1), DimensionsGroupLevelTwoDescriptionAr nvarchar(-1), ParentLedgerID int, FromLedgerID int, FromCode varchar(50), FromDescriptionAr nvarchar(500), FromDescriptionEn nvarchar(500), ToLedgerID int, ToCode varchar(50), ToDescriptionAr nvarchar(500), ToDescriptionEn nvarchar(500), AccountType varchar(50), AccountGroups varchar(50), AccountGroupDescriptionEn nvarchar(1000), AccountGroupDescriptionAr nvarchar(1000), AccountCodes varchar(50), Accounts varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), FromAccountID int, ToAccountID int, LedgerTypeID varchar(50), AccountStatusID varchar(50), AccountStatusDescriptionEn nvarchar(500), AccountStatusDescriptionAr nvarchar(500), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(500), CurrenciesDescriptionAr nvarchar(500), Opening bit, Closing bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, ShowNullDimensions bit, OrgID int, EmpID int, ProjectID int, SiteID int, StoreID int, SalesDivisionID int

## DimensionStatementTemp  (rows in demo: 0)
Screens: Dimension Statement / كشف الابعاد
Columns: ID int NOT NULL, CompanyID int, RptID int, DimensionID int, AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, JournalStatusID varchar(50), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), LedgerID int, LedgerCode varchar(50), LedgerDescriptionEn nvarchar(500), LedgerDescriptionAr nvarchar(500), DimensionsGroupLevelOne varchar(250), DimensionsGroupLevelOneDescriptionEn nvarchar(-1), DimensionsGroupLevelOneDescriptionAr nvarchar(-1), DimensionsGroupLevelTwo varchar(250), DimensionsGroupLevelTwoDescriptionEn nvarchar(-1), DimensionsGroupLevelTwoDescriptionAr nvarchar(-1), PaymentTypeID int, PaymentTypeDescriptionEn nvarchar(500), PaymentTypeDescriptionAr nvarchar(500), ReceiptTypeID int, ReceiptTypeDescriptionEn nvarchar(500), ReceiptTypeDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), EmpID int, EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), InvestmentID int, InvestmentDescriptionEn nvarchar(500), InvestmentDescriptionAr nvarchar(500), FAID int, FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), SalesDivisionID int, SalesDivisionDescriptionEn nvarchar(500), SalesDivisionDescriptionAr nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), ProjectCode varchar(50), ParentProjectID int, ParentProjectDescriptionEn nvarchar(500), ParentProjectDescriptionAr nvarchar(500), ProjectPortfolioID int, ProjectPortfolioDescriptionEn nvarchar(500), ProjectPortfolioDescriptionAr nvarchar(500), ProjectOrgID int, ProjectOrgDescriptionEn nvarchar(500), ProjectOrgDescriptionAr nvarchar(500)
Links: RptID -> DimensionStatementRpt.ID

## DimensionSummaryRpt  (rows in demo: 0)
Screens: Dimension Summary PreRequisite / متطلبات ارصدة الابعاد
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, DimensionsGroupLevelOne varchar(250), DimensionsGroupLevelOneDescriptionEn nvarchar(-1), DimensionsGroupLevelOneDescriptionAr nvarchar(-1), DimensionsGroupLevelTwo varchar(250), DimensionsGroupLevelTwoDescriptionEn nvarchar(-1), DimensionsGroupLevelTwoDescriptionAr nvarchar(-1), ParentLedgerID int, ParentCode varchar(50), ParentDescriptionEn nvarchar(500), ParentDescriptionAr nvarchar(500), FromLedgerID int, FromCode varchar(50), FromDescriptionEn nvarchar(500), FromDescriptionAr nvarchar(500), ToLedgerID int, ToCode varchar(50), ToDescriptionAr nvarchar(500), ToDescriptionEn nvarchar(500), LedgerTypeID varchar(50), AccountStatusID varchar(50), AccountStatusDescriptionEn nvarchar(500), AccountStatusDescriptionAr nvarchar(500), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), Opening bit, Closing bit, DebitTransaction bit, CreditTransaction bit, ExcludeZeroBalance bit, ExcludeReversed bit, DebitBalance bit, CreditBalance bit, ShowNullDimensions bit
Links: AccountStatusID -> AccountStatus.ID

## DimensionSummaryTemp  (rows in demo: 0)
Screens: DimensionSummaryTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, DimensionsGroupLevelOne varchar(250), DimensionsGroupLevelOneDescriptionEn nvarchar(-1), DimensionsGroupLevelOneDescriptionAr nvarchar(-1), DimensionsGroupLevelTwo varchar(250), DimensionsGroupLevelTwoDescriptionEn nvarchar(-1), DimensionsGroupLevelTwoDescriptionAr nvarchar(-1), LedgerID int, LedgerCode varchar(50), LedgerDescriptionEn nvarchar(500), LedgerDescriptionAr nvarchar(500), ParentLedgerID int, ParentLedgerCode varchar(50), ParentLedgerDescriptionEn nvarchar(500), ParentLedgerDescriptionAr nvarchar(500), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), Temp bit
Links: RptID -> DimensionSummaryRpt.ID

## DimensionValidationTypes  (rows in demo: 3, SetupTableFlag)
Screens: Dimension Validation Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(500), Note nvarchar(300)

## Dimensions  (rows in demo: 0)
Screens: Dimensions / الأبعاد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrgID int, OrgCategoryID int, EmpID int, ProjectID int, ProjectTaskID int, InvestmentID int, FAID int, SalesDivisionID int, ProductID int, SiteID int, StoreID int, VehicleID int, PropertyID int, PurchBudgetID int, AllocationPercentage decimal(6,2), AllocationAmount decimal(18,6), MainCurrencyAllocationAmount decimal(18,6), Qty decimal(18,6), QtyTypeID varchar(50), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), LinkedMenuID int, LinkedRecordID int, LinkedTable varchar(250), AutomaticDimension bit, AutomaticFlag bit, MainReferenceTableName varchar(250), MainReferenceTableRecordID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, AccountJournalID int, AccountJournalTransID int, VoucherID varchar(50), CreatedUser int, CreatedDate datetime
Links: AccountJournalID -> AccountJournals.ID; AccountJournalTransID -> AccountJournalTrans.ID; FAID -> FATable.ID; EmpID -> HrEmpTable.ID; OrgID -> HrOrganizations.ID; OrgCategoryID -> HrOrgCategories.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; ProjectID -> ProjectTable.ID; SalesDivisionID -> SalesDivisions.ID

## DimensionsTemp  (rows in demo: 0, SetupTableFlag)
Screens: DimensionsTemp / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountJournalID int, AccountJournalTransID int, VoucherID varchar(50), OrgID int, OrgCategoryID int, EmpID int, ProjectID int, ProjectTaskID int, InvestmentID int, FAID int, SalesDivisionID int, ProductID int, SiteID int, StoreID int, VehicleID int, PropertyID int, PurchBudgetID int, AllocationPercentage decimal(6,2), AllocationAmount decimal(18,6), MainCurrencyAllocationAmount decimal(18,6), AllocationAmountTrans decimal(18,6), MainCurrencyAllocationAmountTrans decimal(18,6), Qty decimal(18,6), QtyTypeID varchar(50), Debit decimal(18,6), DebitTrans decimal(18,6), Credit decimal(18,6), CreditTrans decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyDebitTrans decimal(18,6), MainCurrencyCredit decimal(18,6), MainCurrencyCreditTrans decimal(18,6), LinkedMenuID int, LinkedRecordID int, LinkedTable varchar(250), AutomaticDimension bit, AutomaticFlag bit, MainReferenceTableName varchar(250), MainReferenceTableRecordID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime
Links: AccountJournalID -> AccountJournals.ID; VoucherID -> AccountJournals.VoucherID; AccountJournalTransID -> AccountJournalTrans.ID; FAID -> FATable.ID; EmpID -> HrEmpTable.ID; OrgID -> HrOrganizations.ID; OrgCategoryID -> HrOrgCategories.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; ProjectID -> ProjectTable.ID; SalesDivisionID -> SalesDivisions.ID

## FinancialAnalysisRpt  (rows in demo: 0, MasterTableFlag)
Screens: Financial Analysis Prerequisite / متطلبات تحليل المالية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, AccountID int, AccountCode varchar(50), JournalStatusID varchar(250)

## FinancialAnalysisTemp  (rows in demo: 0)
Screens: Financial Analysis / تحليل المالية
Columns: ID int NOT NULL, RptID int, CompanyID int, FromDate datetime, ToDate datetime, RecordType varchar(250), Amount decimal(18,6), LedgerAccountID varchar(-1), Note nvarchar(500)
Links: RptID -> FinancialAnalysisRpt.ID

## LedgerBalanceSheetRpt  (rows in demo: 0, MasterTableFlag)
Screens: Balance Sheet PreRequisite / متطلبات قائمة الميزانية العمومية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PreviousPeriodRangeID varchar(50), PreviousFromDate datetime, PreviousToDate datetime, AccountLevel int, ProjectID int, AccountStatusID varchar(50), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), ExcludeZeroBalance bit, DimensionFiltration bit, DimensionDescriptionEn nvarchar(-1), DimensionDescriptionAr nvarchar(-1), Budget bit, CreatedUser int, CreatedDate datetime

## LedgerBalanceSheetTemp  (rows in demo: 0)
Screens: Balance Sheet / 
Columns: ID int NOT NULL, RptID int, CompanyID int, LedgerID int, LedgerCode varchar(50), LedgerDescriptionEn nvarchar(500), LedgerDescriptionAr nvarchar(500), LedgerTypeID varchar(50), LedgerComplexCode varchar(250), AccountLevel int, TransactionTypeControlID varchar(50), ParentLedgerID int, ParentLedgerCode varchar(50), ParentLedgerDescriptionEn nvarchar(500), ParentLedgerDescriptionAr nvarchar(500), Balance decimal(18,6), TransBalance decimal(18,6), PreviousBalance decimal(18,6), PreviousTransBalance decimal(18,6), AccountGroup int, Seq int, Header bit, Trans bit, Total bit, Temp bit
Links: RptID -> LedgerBalanceSheetRpt.ID

## LedgerBalanceSheetTemplateRpt  (rows in demo: 0, MasterTableFlag)
Screens: Balance Sheet Temp Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PreviousPeriodRangeID varchar(50), PreviousFromDate datetime, PreviousToDate datetime, AccountLevel int, Budget bit, JournalStatusID varchar(50), ExcludeZeroBalance bit, CountryID varchar(50), TemplateID int

## LedgerBalanceSheetTemplateTemp  (rows in demo: 0)
Screens: LedgerBalanceSheetTemplateTemp / 
Columns: ID int NOT NULL, Seq int, RptID int, CompanyID int, AccountID int, AccountCode varchar(50), ComplexCode varchar(250), AccountLevel int, RelatedAccountID varchar(-1), DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), Balance decimal(18,6), TransBalance decimal(18,6), PreviousBalance decimal(18,6), PreviousTransBalance decimal(18,6), Temp bit, AccountGroup int, ParentAccountID int, ParentAccountCode varchar(50), ParentDescriptionAr nvarchar(500), ParentDescriptionEn nvarchar(500), Header bit, Trans bit, Total bit
Links: RptID -> LedgerBalanceSheetTemplateRpt.ID

## LedgerCategories  (rows in demo: 12, SetupTableFlag)
Screens: Ledger Categories / التصنيفات المحاسبية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## LedgerDimensionsValidation  (rows in demo: 0)
Screens: Ledger Dimension Validation / تصحيح أبعاد الدفتر
Columns: ID int NOT NULL, CompanyID int, LedgerID int, DimensionID varchar(50), DimensionValidationTypeID varchar(50), Note nvarchar(500)
Links: DimensionValidationTypeID -> DimensionValidationTypes.ID; LedgerID -> LedgerTable.ID

## LedgerFeesTransactions  (rows in demo: 0)
Screens: Ledger Fees Transactions / حركات الرسوم
Columns: ID int NOT NULL, CompanyID int, FeesDate datetime, StatusID varchar(50), ReferenceType varchar(50), ReferenceRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordTransID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Debit bit, Credit bit, ReceiptTypeID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), PaymentTypeID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), MethodAccountTypeID varchar(50), MethodAccountID int, MethodAccountCode varchar(50), MethodAmount decimal(18,6), MethodCurrencyID varchar(4), MethodExchangeRate decimal(18,6), MethodMainCurrencyAmount decimal(18,6), AutomaticFees bit, DeductFeesFromAmount bit, FeesPercentage decimal(18,3), FeesTypeID int, FeesAccountTypeID varchar(50), FeesAccountID int, FeesAccountCode varchar(50), FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), AccountJournalID int, VoucherID varchar(50), VoucherDate datetime, MethodAccountJournalTransID int, FeesAccountJournalTransID int, Note nvarchar(500)

## LedgerFeesTypes  (rows in demo: 1, SetupTableFlag)
Screens: Fees Types / أنواع الرسوم
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int

## LedgerFinancialStatementReportDefinitionColumns  (rows in demo: 0, MasterTableFlag)
Screens: Financial Statement Report Columns Definition / تعريف تقارير أعمدة القوائم المالية
Columns: ID int NOT NULL, CompanyID int, ReportDefinitionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SourceTypeID int, Bold bit, Italic bit, UnderLine bit, Size int, Color varchar(50)
Links: ReportDefinitionID -> LedgerFinancialStatementReportDefinitions.ID; SourceTypeID -> LedgerSourceTypes.ID

## LedgerFinancialStatementReportDefinitionRows  (rows in demo: 0, MasterTableFlag)
Screens: Financial Statement Report Rows Definition / تعريف تقارير صفوف القوائم المالية
Columns: ID int NOT NULL, CompanyID int, ReportDefinitionID int, Sequence int, LevelNumber int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OverWriteStyle bit, Bold bit, Italic bit, UnderLine bit, Size int, Color varchar(50), NewPage bit, LedgerID int, LedgerCode varchar(50), LedgerTypeID varchar(50)
Links: ReportDefinitionID -> LedgerFinancialStatementReportDefinitions.ID

## LedgerFinancialStatementReportDefinitions  (rows in demo: 0, MasterTableFlag)
Screens: Financial Statement Definition / تعريف القوائم المالية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## LedgerFinancialStatementReportRowTypes  (rows in demo: 0, SetupTableFlag)
Screens: LedgerFinancialStatementReportRowTypes / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## LedgerFinancialStatementReportRpt  (rows in demo: 0, MasterTableFlag)
Screens: Financial Statement Prerequisite / متطلبات التقارير الماليه
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr varchar(-1), PeriodRangeID varchar(50), FromDate date, ToDate date, ReportDefinitionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BaseDate date
Links: ReportDefinitionID -> LedgerFinancialStatementReportDefinitions.ID

## LedgerFinancialStatementReportTemp  (rows in demo: 0)
Screens: LedgerFinancialStatementReportTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, ReportDefinitionID int, Sequence int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LevelNumber int, OverWriteStyle bit, Bold bit, Italic bit, UnderLine bit, Size int, Color varchar(50), NewPage bit, FirstColumnAmount decimal(18,6), SecondColumnAmount decimal(18,6), ThirdColumnAmount decimal(18,6), FourColumnAmount decimal(18,6)
Links: RptID -> LedgerFinancialStatementReportRpt.ID; ReportDefinitionID -> LedgerFinancialStatementReportDefinitions.ID

## LedgerInterCompanies  (rows in demo: 0, MasterTableFlag)
Screens: Inter Companies / الشركات الشقيقه
Columns: ID int NOT NULL, CompanyID int, CompanyAID int, CompanyBID int, CompanyADebitAccountID int, CompanyACreditAccountID int, CompanyBDebitAccountID int, CompanyBCreditAccountID int, Note nvarchar(1000)

## LedgerParameter  (rows in demo: 1, SetupTableFlag)
Screens: Ledger Parameter / متغيرات المحاسبة
Columns: ID int NOT NULL, CompanyID int, JournalNameID int, JournalReverseSeqID int, MaximumLevel int, MinimumLevel int, SaveWhenBalancedJournal bit, SaveWhenValidatedJournal bit, CreateTempVoucherOnSave bit, AccountJournalMultiSeqID int, ActivateBudgetControl bit, ClosingJournalNameID int, OpeningJournalNameID int, EnableTax bit, TaxSettlementSeqID int, TaxSettlementJN int, TotalErrorLedgerAccountID int, PromotionDiscountLedgerAccountID int, PenaltyLedgerAccountID int, AllowanceTypeID int, DeductionTypeID int, AutoNumberCustomers bit, CustSeqID int, ParentCustomerAllowInvoicesTransactions bit, ParentCustomerAllowReceiptsTransactions bit, CustPostingProfileID int, CustInformationModificationSeqID int, CustInvoiceSeqID int, SalesInvoiceNoSeqID int, CustInvoiceJN int, CustInvoiceReturnSeqID int, CustInvoiceRevokeSeqID int, CustSettlementSeqID int, CustSettlementJN int, AutoNumberVendors bit, VendSeqID int, ParentVendorAllowInvoicesTransactions bit, ParentVendorAllowPaymentsTransactions bit, VendPostingProfileID int, VendInformationModificationSeqID int, VendInvoiceSeqID int, VendInvoiceJN int, VendInvoiceRevokeSeqID int, VendSettlementSeqID int, VendSettlementJN int, CustCreditNoteSeqID int, CustDebitNoteSeqID int, VendCreditNoteSeqID int, VendDebitNoteSeqID int

## LedgerPeriodStatus  (rows in demo: 8, SetupTableFlag)
Screens: ledger Period Status / حالة فترة الإستاذ العام
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## LedgerPeriodYearClosing  (rows in demo: 0, MasterTableFlag)
Screens: Fiscal Year Closing / اغلاق السنة المالية
Columns: ID int NOT NULL, CompanyID int, ClosingStatusID varchar(50), LedgerPeriodYearID int, ClosingLedgerAccountID int, ClosingVoucherID varchar(50), ClosingDate datetime, OpeningVoucherID varchar(50), OpeningDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ClosingStatusID -> LedgerPeriodStatus.ID; LedgerPeriodYearID -> LedgerPeriodYears.ID

## LedgerPeriodYears  (rows in demo: 4, MasterTableFlag)
Screens: Fiscal Year / السنة المالية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), NumberOfPeriods int, StartPeriodDate datetime, EndPeriodDate datetime, LedgerPeriodStatusID varchar(50), ClosingLedgerAccountID int, ClosingPerDimensions bit, OpeningVoucherID varchar(50), ClosingVoucherID varchar(50), ClosingNote nvarchar(500), Note nvarchar(500)
Links: LedgerPeriodStatusID -> LedgerPeriodStatus.ID

## LedgerPeriods  (rows in demo: 48, MasterTableFlag)
Screens: Ledger Periods / فترات القيود اليومية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LedgerPeriodYearID int, PeriodFrom datetime, PeriodTo datetime, LedgerPeriodStatusID varchar(50), ExceptionalJournalNames varchar(255), Note nvarchar(510)
Links: LedgerPeriodStatusID -> LedgerPeriodStatus.ID; LedgerPeriodYearID -> LedgerPeriodYears.ID

## LedgerPeriodsTemplate  (rows in demo: 0, MasterTableFlag)
Screens: LedgerPeriodsTemplate / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LedgerPeriodYearCompanyID int, PeriodFrom datetime, PeriodTo datetime, LedgerPeriodStatusID varchar(50), Note nvarchar(500)

## LedgerPostingLayers  (rows in demo: 2, SetupTableFlag)
Screens: Posting Layer / طبقة الترحيل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## LedgerProfitAndLossRpt  (rows in demo: 0, MasterTableFlag)
Screens: Profit And Loss PreRequisite / متطلبات الربح والخسارة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PreviousPeriodRangeID varchar(50), PreviousFromDate datetime, PreviousToDate datetime, AccountLevel int, ProjectID int, AccountStatusID varchar(50), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), ExcludeZeroBalance bit, DimensionFiltration bit, DimensionDescriptionEn nvarchar(-1), DimensionDescriptionAr nvarchar(-1), Budget bit, Closing bit, CreatedUser int, CreatedDate datetime

## LedgerProfitAndLossTemp  (rows in demo: 0)
Screens: Profit And Loss / 
Columns: ID int NOT NULL, RptID int, CompanyID int, LedgerID int, LedgerCode varchar(50), LedgerDescriptionEn nvarchar(500), LedgerDescriptionAr nvarchar(500), LedgerTypeID varchar(50), LedgerComplexCode varchar(250), AccountLevel int, TransactionTypeControlID varchar(50), ParentLedgerID int, ParentLedgerCode varchar(50), ParentLedgerDescriptionEn nvarchar(500), ParentLedgerDescriptionAr nvarchar(500), Balance decimal(18,6), TransBalance decimal(18,6), PreviousBalance decimal(18,6), PreviousTransBalance decimal(18,6), AccountGroup int, Seq int, Header bit, Trans bit, Total bit, Temp bit
Links: RptID -> LedgerProfitAndLossRpt.ID

## LedgerProfitAndLossTempDetails  (rows in demo: 0)
Screens: LedgerProfitAndLossTempDetails / 
Columns: ID int NOT NULL, RptID int, TempID int, CompanyID int, AccountJournalID int, VoucherID varchar(50), JournalStatusID varchar(50), JournalNameID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountName nvarchar(500), LedgerAccountID int, LedgerComplexCode varchar(250), AccountLevel int, CurrencyID varchar(4), MainCurrencyID varchar(4), Debit decimal(18,6), Credit decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReferenceTableName nvarchar(500), ReferenceTableRecordID int, ReferenceRecordCode varchar(250), ReferenceRecordDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpName nvarchar(500), Balance decimal(18,6), TransBalance decimal(18,6), Temp bit
Links: RptID -> LedgerProfitAndLossRpt.ID; TempID -> LedgerProfitAndLossTemp.ID; AccountID -> LedgerTable.ID

## LedgerSourceTypes  (rows in demo: 0, SetupTableFlag)
Screens: Ledger Source Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## LedgerStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Ledger Statement Prerequisite / متطلبات بيان القيد
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ParentLedgerID int, ParentCode varchar(50), ParentDescriptionEn nvarchar(500), ParentDescriptionAr nvarchar(500), FromLedgerID int, FromCode varchar(50), FromDescriptionEn nvarchar(500), FromDescriptionAr nvarchar(500), ToLedgerID int, ToCode varchar(50), ToDescriptionEn nvarchar(500), ToDescriptionAr nvarchar(500), LedgerTypeID varchar(50), ProjectID int, AccountStatusID varchar(50), AccountStatusDescriptionEn nvarchar(500), AccountStatusDescriptionAr nvarchar(500), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(500), CurrenciesDescriptionAr nvarchar(500), Opening bit, Closing bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeReversed bit, ExcludeZeroBalance bit, DimensionFiltration bit, DimensionDescriptionEn nvarchar(-1), DimensionDescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime
Links: AccountStatusID -> AccountStatus.ID

## LedgerStatementTemp  (rows in demo: 0)
Screens: Ledger Statment / كشف حساب دفتر الاستاذ
Columns: ID int NOT NULL, CompanyID int, RptID int, AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, JournalStatusID varchar(50), LedgerID int, LedgerCode varchar(50), LedgerDescriptionEn nvarchar(500), LedgerDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6)
Links: RptID -> LedgerStatementRpt.ID

## LedgerTable  (rows in demo: 319, SetupTableFlag)
Screens: Chart Of Accounts / شجرة الحسابات
Columns: ID int NOT NULL, CompanyID int, ParentID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ComplexCode varchar(250), AccountLevel int, LedgerTypeID varchar(50), AccountStatusID varchar(50), LedgerCategoryID int, CashFlowCategoryID int, Companies varchar(250), TransactionTypeControlID varchar(50), BalanceTypeControlID varchar(50), LockedFlag bit, BudgetControl bit, Note nvarchar(500)
Links: AccountStatusID -> AccountStatus.ID; LedgerCategoryID -> LedgerCategories.ID; ParentID -> LedgerTable.ID; LedgerTypeID -> LedgerTypes.ID

## LedgerTableTemplateDetails  (rows in demo: 0, MasterTableFlag)
Screens: Chart Of Accounts Details / تفاصيل شجرة الحسابات
Columns: ID int NOT NULL, CompanyID int, TemplateID int, ParentID int, Code varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), RelatedAccountID varchar(50), ComplexCode varchar(250), AccountLevel int, LedgerTypeID varchar(50), AccountStatusID varchar(50), LedgerCategoryID int, Companies varchar(250), BalanceTypeControlID varchar(50), LockedFlag bit, Note nvarchar(1000)
Links: LedgerCategoryID -> LedgerCategories.ID

## LedgerTableTemplates  (rows in demo: 0, MasterTableFlag)
Screens: Chart Of Accounts Templates / تفاصيل شجرة الحسابات
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CountryID varchar(50)

## LedgerTaxAuthorities  (rows in demo: 1, SetupTableFlag)
Screens: Tax Authorities / الجهات الضريبية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), Active bit, Defualt bit

## LedgerTaxAuthorityDetails  (rows in demo: 7, SetupTableFlag)
Screens: Tax Authority Details / تفاصيل جهة الضريبه
Columns: ID int NOT NULL, CompanyID int, TaxAuthorityID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TaxCodes varchar(250), Sales bit, Purchase bit, Returned bit, WithReturned bit, GCC bit, Exports bit, Import bit, Customs bit, ReverseCharge bit
Links: TaxAuthorityID -> LedgerTaxAuthorities.ID

## LedgerTaxCodes  (rows in demo: 5, SetupTableFlag)
Screens: Tax Codes / اكواد الضريبة
Columns: ID int NOT NULL, CompanyID int, Active bit, TaxAuthorityID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, TaxPercentage decimal(6,3), DebitLedgerAccountID int, DebitOffsetLedgerAccountID int, CreditLedgerAccountID int, CreditOffsetLedgerAccountID int, IntermediateLedgerAccountID int, ReverseCharge bit, PaidByCompany bit
Links: CreditLedgerAccountID -> LedgerTable.ID; TaxAuthorityID -> LedgerTaxAuthorities.ID

## LedgerTaxGroupCodes  (rows in demo: 6, SetupTableFlag)
Screens: Tax Group Codes / اكواد مجموعة الضريبه
Columns: ID int NOT NULL, CompanyID int, TaxGroupID int, TaxCodeID int, Note nvarchar(500)
Links: TaxCodeID -> LedgerTaxCodes.ID; TaxGroupID -> LedgerTaxGroups.ID

## LedgerTaxGroups  (rows in demo: 6, SetupTableFlag)
Screens: Tax Groups / مجموعة الضرائب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DefaultForManualTax bit

## LedgerTaxPeriodYearDetails  (rows in demo: 12, SetupTableFlag)
Screens: Tax Period Year Details / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TaxPeriodYearID int, FromDate datetime, ToDate datetime, PeriodStatusID varchar(50), Note nvarchar(500)
Links: PeriodStatusID -> LedgerPeriodStatus.ID; TaxPeriodYearID -> LedgerTaxPeriodYears.ID

## LedgerTaxPeriodYears  (rows in demo: 6, SetupTableFlag)
Screens: Tax Period Years / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), NumberOfPeriods int, StartPeriodDate datetime, EndPeriodDate datetime, PeriodStatusID varchar(50), Note nvarchar(500)
Links: PeriodStatusID -> LedgerPeriodStatus.ID

## LedgerTaxReferenceTypes  (rows in demo: 59, SetupTableFlag)
Screens: LedgerTaxReferenceTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IncludeInTaxSettlement bit

## LedgerTaxSettlement  (rows in demo: 0)
Screens: Tax Settlement / تسوية الضريبة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TaxSettlementDate datetime, TaxSettlementStatusID varchar(50), TaxAuthorityID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, TaxPeriodYearDetailID int, FromDate datetime, ToDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Companies varchar(50), TaxDebitAmount decimal(18,6), TaxCreditAmount decimal(18,6), TaxNetTotal decimal(18,6), TaxAmount decimal(18,6), DiffAmount decimal(18,6), ExpenseAmount decimal(18,6), OutPutLedgerAccountID int, InputLedgerAccountID int, ExpenseLedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## LedgerTaxSettlementDetails  (rows in demo: 0)
Screens: Tax Settlement Trans / حركات تسوية الضريبة
Columns: ID int NOT NULL, CompanyID int, TaxSettlementID int, TaxAuthorityID int, TaxAuthorityDetailID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, Amount decimal(18,6), ReturnAmount decimal(18,6), NetTotal decimal(18,6), TaxAmount decimal(18,6), Sales bit, Purchase bit, Returned bit
Links: TaxAuthorityID -> LedgerTaxAuthorities.ID; TaxAuthorityDetailID -> LedgerTaxAuthorityDetails.ID; TaxSettlementID -> LedgerTaxSettlement.ID

## LedgerTaxSettlementRpt  (rows in demo: 0)
Screens: Tax Settlement Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), TaxAuthorityID int, TaxAuthorityDescriptionEn nvarchar(500), TaxAuthorityDescriptionAr nvarchar(500), TaxPeriodYearDetailID int, FromDate datetime, ToDate datetime, CreatedUser int, CreatedDate datetime

## LedgerTaxSettlementTemp  (rows in demo: 0)
Screens: Tax Settlement Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int, TaxAuthorityID int, TaxAuthorityDescriptionEn nvarchar(500), TaxAuthorityDescriptionAr nvarchar(500), TaxAuthorityDetailID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, Amount decimal(18,6), ReturnAmount decimal(18,6), NetTotal decimal(18,6), TaxAmount decimal(18,6), Sales bit, Purchase bit, Returned bit
Links: RptID -> LedgerTaxSettlementRpt.ID

## LedgerTaxTransactions  (rows in demo: 0)
Screens: Ledger Tax Transactions / حركات الضريبة
Columns: ID int NOT NULL, CompanyID int, TaxStatusID varchar(50), ReferenceType varchar(50), ReferenceDate datetime, ReferenceRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordTransID int, ReferenceAccountTypeID varchar(50), ReferenceAccountID int, ReferenceAccountCode varchar(50), ReferenceAccountTaxNumber varchar(50), ReferenceInvoiceNo varchar(50), SourceID int, SourceTransID int, ProductID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Sales bit, Purchase bit, Returned bit, Debit bit, Credit bit, Amount decimal(18,6), Qty decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxCodeID int, TaxAuthorityID int, TaxAuthorityDetailID int, TaxPercentage decimal(6,3), InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), LedgerAccountID int, OffsetAccountTypeID varchar(50), OffsetAccountID int, OffsetAccountCode varchar(50), OffsetLedgerAccountID int, PaidByCompany bit, Advance bit, Adjustment bit, AllowAdjustment bit, GCC bit, Exports bit, Import bit, Customs bit, ReverseCharge bit, TaxSettlementID int, TaxSettlementDetailID int, IntermediateAccountTypeID varchar(50), IntermediateAccountID int, IntermediateAccountCode varchar(50), IntermediateLedgerAccountID int, AccountJournalID int, AccountJournalTransID int, AccountJournalReverseID int, VoucherID varchar(50), VoucherDate datetime, TaxTransactionID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; TaxAuthorityID -> LedgerTaxAuthorities.ID; TaxAuthorityDetailID -> LedgerTaxAuthorityDetails.ID; TaxCodeID -> LedgerTaxCodes.ID; ReferenceType -> LedgerTaxReferenceTypes.ID

## LedgerTaxTransactionsReportTemplates  (rows in demo: 0)
Screens: Tax Report Template / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Companies varchar(50), TaxStatus varchar(50), TaxCodes varchar(250), ReferenceTypesToBeGrouped varchar(-1), ReferenceTypes varchar(-1), Sales bit, Purchase bit, Returned bit, Debit bit, Credit bit, Exports bit

## LedgerTaxTransactionsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Tax Transactions Prerequisite / متطلبات حركات الضريبة
Columns: ID int NOT NULL, CompanyID int, TaxReportTemplateID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, TaxStatus varchar(50), TaxStatusDescriptionEn nvarchar(-1), TaxStatusDescriptionAr nvarchar(-1), TaxCodes varchar(250), TaxCodesDescriptionEn nvarchar(-1), TaxCodesDescriptionAr nvarchar(-1), ReferenceTypesToBeGrouped varchar(-1), ReferenceTypesGroupedDescriptionEn nvarchar(-1), ReferenceTypesGroupedDescriptionAr nvarchar(-1), ReferenceTypes varchar(-1), ReferenceTypesDescriptionEn nvarchar(-1), ReferenceTypesDescriptionAr nvarchar(-1), Sales bit, Purchase bit, Returned bit, Debit bit, Credit bit, Exports bit

## LedgerTaxTransactionsTemp  (rows in demo: 0)
Screens: Tax Transactions / حركات الضريبة
Columns: ID int NOT NULL, RptID int, CompanyID int, TaxStatusID varchar(50), ReferenceType varchar(50), ReferenceDate datetime, ReferenceRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordTransID int, ReferenceAccountTypeID varchar(50), ReferenceAccountID int, ReferenceAccountCode varchar(50), ReferenceAccountDescriptionEn nvarchar(500), ReferenceAccountDescriptionAr nvarchar(500), ReferenceAccountTaxNumber varchar(50), ReferenceInvoiceNo varchar(50), SourceID int, SourceTransID int, ProductID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Sales bit, Purchase bit, Returned bit, Debit bit, Credit bit, Amount decimal(18,6), Qty decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxCodeID int, TaxCodeDescriptionEn varchar(250), TaxCodeDescriptionAr varchar(250), TaxAuthorityID int, TaxAuthorityDetailID int, TaxPercentage decimal(6,3), InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), LedgerAccountID int, LedgerAccountCode varchar(50), LedgerAccountDescriptionEn varchar(250), LedgerAccountDescriptionAr varchar(250), OffsetAccountTypeID varchar(50), OffsetAccountID int, OffsetAccountCode varchar(50), OffsetLedgerAccountID int, PaidByCompany bit, Advance bit, Adjustment bit, AllowAdjustment bit, GCC bit, Exports bit, Import bit, Customs bit, ReverseCharge bit, TaxSettlementID int, TaxSettlementDetailID int, IntermediateAccountTypeID varchar(50), IntermediateAccountID int, IntermediateAccountCode varchar(50), IntermediateLedgerAccountID int, AccountJournalID int, AccountJournalTransID int, AccountJournalReverseID int, VoucherID varchar(50), VoucherDate datetime, TaxTransactionID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500)
Links: RptID -> LedgerTaxTransactionsRpt.ID

## LedgerTransSourceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Ledger Trans Source Prerequisite / متطلبات مصدر حركات المالية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr varchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, AccountID int, AccountCode varchar(50), JournalStatusID varchar(250), GroupByAccountType bit, GroupByReferenceType bit

## LedgerTransSourceTemp  (rows in demo: 0)
Screens: Ledger Trans Source / مصدر حركات المالية
Columns: ID int NOT NULL, RptID int, CompanyID int, LedgerAccountID int, FromDate datetime, ToDate datetime, ReferenceTableName varchar(250), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), MainCurrencyBalance decimal(18,6)
Links: RptID -> LedgerTransSourceRpt.ID

## LedgerTrialBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Trial Balance PreRequisite / متطلبات ميزان المراجعة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, NonJournalRelationID varchar(50), ParentLedgerID int, ParentCode varchar(50), ParentDescriptionEn nvarchar(500), ParentDescriptionAr nvarchar(500), FromLedgerID int, FromCode varchar(50), FromDescriptionEn nvarchar(500), FromDescriptionAr nvarchar(500), ToLedgerID int, ToCode varchar(50), ToDescriptionEn nvarchar(500), ToDescriptionAr nvarchar(500), LedgerTypeID varchar(50), ParentLevel bit, AccountLevel int, AccountStatusID varchar(50), ProjectID int, JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), Opening bit, Closing bit, ExcludeZeroBalance bit, ExcludeReversed bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, DimensionFiltration bit, DimensionDescriptionEn nvarchar(-1), DimensionDescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime

## LedgerTrialBalanceTemp  (rows in demo: 0)
Screens: Trial Balance / ميزان المراجعة
Columns: ID int NOT NULL, RptID int, CompanyID int, LedgerID int, LedgerCode varchar(50), LedgerDescriptionEn nvarchar(500), LedgerDescriptionAr nvarchar(500), LedgerTypeID varchar(50), LedgerComplexCode varchar(250), AccountLevel int, ParentLedgerID int, ParentLedgerCode varchar(50), ParentLedgerDescriptionEn nvarchar(500), ParentLedgerDescriptionAr nvarchar(500), OpenTransDebit decimal(18,6), OpenDebit decimal(18,6), OpenTransCredit decimal(18,6), OpenCredit decimal(18,6), OpenTrans decimal(18,6), Open decimal(18,6), TransDebit decimal(18,6), Debit decimal(18,6), TransCredit decimal(18,6), Credit decimal(18,6), DifferenceTransDebit decimal(18,6), DifferenceDebit decimal(18,6), DifferenceTransCredit decimal(18,6), DifferenceCredit decimal(18,6), DifferenceTrans decimal(18,6), Difference decimal(18,6), BalanceTransDebit decimal(18,6), BalanceDebit decimal(18,6), BalanceTransCredit decimal(18,6), BalanceCredit decimal(18,6), BalanceTrans decimal(18,6), Balance decimal(18,6), Temp bit
Links: RptID -> LedgerTrialBalanceRpt.ID

## LedgerTypes  (rows in demo: 4, SetupTableFlag)
Screens: Ledger Type / نوع الحساب
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500)

## LedgerYearlyProfitAndLossTemp  (rows in demo: 0)
Screens: LedgerYearlyProfitAndLossTemp / 
Columns: ID int NOT NULL, CompanyID int, YearID int, MonthID int, Month varchar(50), Revenue decimal(18,2), Expense decimal(18,2), PL decimal(18,2)

## VendAgingRpt  (rows in demo: 0, MasterTableFlag)
Screens: Prerequisite Vendor Aging Summary / متطلبات ملخص مديونية المورد; Vendor Aging Prerequisite / متطلبات مديونية المورد
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn varchar(-1), VendGroupsDescriptionAr nvarchar(-1), ParentVendors varchar(250), ParentVendorsDescriptionEn varchar(-1), ParentVendorsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn varchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn varchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), CurrencyID varchar(4), CurrencyDescriptionEn varchar(250), CurrencyDescriptionAr nvarchar(500), AccountStatusID varchar(50), AccountStatusDescriptionEn varchar(250), AccountStatusDescriptionAr nvarchar(500), JournalStatusID varchar(50), JournalStatusDescriptionEn varchar(250), JournalStatusDescriptionAr nvarchar(500), ByInvoiceDueDate bit, ByInvoiceDate bit, TotalOfSubVendors bit, Accumulated bit, ExcludeZeroBalance bit, InterCompanyTrans bit, InternalVoucher bit, VendStatementRptID int, SummaryFlag bit

## VendAgingTemp  (rows in demo: 0)
Screens: Vendor Aging / مديونية المورد; Vendor Aging Summary / ملخص مديونية المورد
Columns: ID int NOT NULL, RptID int, CompanyID int, ParentVendID int, ParentVendCode varchar(50), ParentVendDescriptionEn nvarchar(500), ParentVendDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), LastTransactionDate datetime, AccountJournalID int, AccountJournalTransID int, ReferenceTableName varchar(50), ReferenceTableRecordID int, ReferenceRecordCode varchar(50), InvoiceAmount decimal(18,6), InvoiceBalance decimal(18,6), InvoiceDate datetime, InvoiceDueDate datetime, DifferenceDays int, P0 decimal(18,6), P1 decimal(18,6), P2 decimal(18,6), P3 decimal(18,6), P4 decimal(18,6), P5 decimal(18,6), P6 decimal(18,6), P7 decimal(18,6), NonSettledAmount decimal(18,6), Temp bit
Links: RptID -> VendAgingRpt.ID

## VendBalanceConfirmationRpt  (rows in demo: 0, MasterTableFlag)
Screens: Vendor Balance Confirmation Prerequisite / متطلبات تأكيد رصيد الموردين
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), VendGroupID int, VendGroupCode varchar(50), VendGroupDescriptionEn varchar(-1), VendGroupDescriptionAr varchar(-1), ParentVendors varchar(250), ParentVendorsDescriptionEn varchar(-1), ParentVendorsDescriptionAr varchar(-1), Vendors varchar(250), VendorsDescriptionEn varchar(-1), VendorsDescriptionAr varchar(-1), BalanceDate datetime, TotalOfSubVendors bit

## VendBalanceConfirmationTemp  (rows in demo: 0)
Screens: VendBalanceConfirmationTemp / 
Columns: ID int NOT NULL, RptID int, CompanyID int, BalanceDate datetime, ParentVendID int, ParentVendCode varchar(50), ParentVendDescriptionEn nvarchar(500), ParentVendDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), VendAddress varchar(250), LastTransactionDate datetime, Balance decimal(18,6), BalanceNatureDescriptionEn nvarchar(500), BalanceNatureDescriptionAr nvarchar(500), Temp bit
Links: RptID -> VendBalanceConfirmationRpt.ID

## VendBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Vendors Balance / رصيد الموردين
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), ParentVendors varchar(250), ParentVendorsDescriptionEn nvarchar(-1), ParentVendorsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), InterCompanyTrans bit, InternalVoucher bit, Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DueInvoices bit, TotalOfSubVendors bit, Accumulated bit, ShowVendorGroups bit, MergeCustTransactions bit, DimensionFiltration bit, Landscape bit, CreatedUser int, CreatedDate datetime

## VendBalanceTemp  (rows in demo: 0)
Screens: Vendors Balance / رصيد الموردين
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionEn nvarchar(500), VendGroupDescriptionAr nvarchar(500), ParentVendID int, ParentVendCode varchar(50), ParentVendDescriptionEn nvarchar(500), ParentVendDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), LastTransactionDate datetime, VendPostingProfileID int, VendPostingProfileDescriptionAr nvarchar(500), VendPostingProfileDescriptionEn nvarchar(500), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), Temp bit
Links: RptID -> VendBalanceRpt.ID

## VendBankAccounts  (rows in demo: 0, MasterTableFlag)
Screens: Vendor Bank Accounts / حسابات مصرفية للبائع
Columns: ID int NOT NULL, CompanyID int, VendID int, BankNameID int, SwiftCode varchar(50), BranchCode varchar(50), BankAddress varchar(255), IBAN varchar(50), DefualtBank bit, BankStatusID varchar(50), UploadedFlag bit, CreatedUser int, CreatedDate datetime
Links: BankStatusID -> VendBankStatus.ID

## VendBankStatus  (rows in demo: 3, SetupTableFlag)
Screens: Vendor Bank Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## VendContacts  (rows in demo: 0)
Screens: My Contacts / جهات الاتصال; Vendor Contacts / جهات اتصال المورد
Columns: ID int NOT NULL, CompanyID int, VendID int, IndustryID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), PrimaryContact bit, RoleID int, Telephone varchar(30), Mobile varchar(30), Fax varchar(30), WebSite varchar(255), Email varchar(255), Address text, Note text
Links: RoleID -> GenContactRoles.ID; VendID -> VendTable.ID

## VendCreditNoteTypes  (rows in demo: 1, SetupTableFlag)
Screens: Vendor Credit Note Types / انواع مذكرة المورد الدائنة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, JournalNameID int

## VendCreditNotes  (rows in demo: 0)
Screens: Credit Notes / إشعار دائن
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CreditNoteDate datetime, CreditNoteStatusID varchar(50), VendID int, VendPostingProfileID int, InvoiceNo varchar(50), VendBalance decimal(18,6), CreditNoteTypeID int, LedgerAccountID int, ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), Amount decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), AmountAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmountManual decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyAmountAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CreditNoteStatusID -> CustCreditNoteStatus.ID

## VendDebitNoteCompanies  (rows in demo: 0)
Screens: Vendor Debit Note Companies / 
Columns: ID int NOT NULL, CompanyID int, VendDebitNoteID int, TransCompanyID int, VendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendPostingProfileID int, CurrencyID varchar(4), DebitAmount decimal(18,6), MainCurrencyID varchar(4), DebitExchangeRate decimal(18,6), MainCurrencyDebitAmount decimal(18,6), InvoicesDebitExchangeRate decimal(18,6), MainCurrencyInvoicesDebitAmount decimal(18,6), MainCurrencyDifferentExchangeRateAmount decimal(18,6), AccountJournalTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: VendDebitNoteID -> VendDebitNotes.ID; VendPostingProfileID -> VendPostingProfiles.ID

## VendDebitNoteDetails  (rows in demo: 0)
Screens: Vendor Debit Note Details / تفاصيل مذكرة المورد المدينة
Columns: ID int NOT NULL, CompanyID int, Checked bit, VendDebitNoteID int, VendID int, ReferenceAccountJournalTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, VendPostingProfileID int, CurrencyID varchar(4), ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), RemainingInDueDate decimal(18,6), DebitAmount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyDebitAmount decimal(18,6), IsSettled bit, ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ReferenceRecordTypeID -> AccountJournalReferenceTypes.ID; ReferenceAccountJournalTransID -> AccountJournalTrans.ID; VendDebitNoteID -> VendDebitNotes.ID; VendPostingProfileID -> VendPostingProfiles.ID

## VendDebitNoteTrans  (rows in demo: 0)
Screens: Vendor Debit Note Trans / 
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, VendDebitNoteID int, ExpenseTypeID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountName nvarchar(500), AllowanceTypeID int, EmpTransID int, LedgerAccountID int, ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, Note nvarchar(1000)
Links: VendDebitNoteID -> VendDebitNotes.ID

## VendDebitNoteTypes  (rows in demo: 1, SetupTableFlag)
Screens: Vendor Debit Note Types / انواع مذكرة المورد المدينة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, JournalNameID int

## VendDebitNotes  (rows in demo: 0)
Screens: Debit Notes / إشعار مدين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DebitNoteDate datetime, DebitNoteStatusID varchar(50), VendID int, InvoiceNo varchar(50), VendPostingProfileID int, VendBalance decimal(18,6), DebitNoteTypeID int, LedgerAccountID int, ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), AmountAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmountManual decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyAmountAfterTax decimal(18,6), InvoicesDebitExchangeRate decimal(18,6), MainCurrencyInvoicesDebitAmount decimal(18,6), AutoSettlement bit, EnforceSettlement bit, FetchingTypeID varchar(50), FetchUntilDate datetime, AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: DebitNoteStatusID -> CustCreditNoteStatus.ID

## VendGroups  (rows in demo: 2, SetupTableFlag)
Screens: Vendors Groups / مجموعة الموردين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendSeqID int, VendPostingProfileID int, PaymentTermID int, PaymentMethodID int, IgnoreCreditLimit bit, AllowInvoicesTransactions bit, AllowPaymentsTransactions bit, TaxGroupID int
Links: VendPostingProfileID -> VendPostingProfiles.ID

## VendInformationModifications  (rows in demo: 0)
Screens: Vendor Modification / تعديل المورد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationStatusID varchar(50), ModificationDate datetime, VendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DescriptionEnPrevious nvarchar(500), DescriptionEnNew nvarchar(500), DescriptionArPrevious nvarchar(500), DescriptionArNew nvarchar(500), VendUserIDPrevious int, VendUserID int, VendPostingProfileIDPrevious int, VendPostingProfileID int, PaymentTermIDPrevious int, PaymentTermID int, PaymentMethodIDPrevious int, PaymentMethodID int, IgnoreCreditLimitPrevious bit, IgnoreCreditLimit bit, CreditLimitPrevious decimal(18,6), CreditLimit decimal(18,6), CreditLimitExceedPrevious decimal(18,6), CreditLimitExceed decimal(18,6), TelPrevious varchar(50), Tel varchar(50), FaxPrevious varchar(50), Fax varchar(50), WebSitePrevious varchar(50), WebSite varchar(50), EmailPOPrevious varchar(250), EmailPO varchar(250), EmailInvoicePrevious varchar(250), EmailInvoice varchar(250), TaxGroupIDPrevious int, TaxGroupID int, TaxExemptionNumberPrevious varchar(50), TaxExemptionNumber varchar(50), TaxNumberPrevious varchar(50), TaxNumber varchar(50), CountryIDPrevious varchar(5), CountryID varchar(5), CityIDPrevious int, CityID int, AddressPrevious varchar(250), Address varchar(250), LogoPrevious image, Logo image, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: VendID -> VendTable.ID

## VendInformationModificationsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Vendor Modification / تعديل المورد
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendID int, VendGroupID int, CreatedUser int, CreatedDate datetime

## VendInformationModificationsTemp  (rows in demo: 0)
Screens: VendInformationModificationsTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), VendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DescriptionEnPrevious nvarchar(500), DescriptionEnNew nvarchar(500), DescriptionArPrevious nvarchar(500), DescriptionArNew nvarchar(500), VendUserIDPrevious int, VendUserID int, VendPostingProfileIDPrevious int, VendPostingProfileID int, PaymentTermIDPrevious int, PaymentTermID int, PaymentMethodIDPrevious int, PaymentMethodID int, IgnoreCreditLimitPrevious bit, IgnoreCreditLimit bit, CreditLimitPrevious decimal(18,6), CreditLimit decimal(18,6), CreditLimitExceedPrevious decimal(18,6), CreditLimitExceed decimal(18,6), TelPrevious varchar(50), Tel varchar(50), FaxPrevious varchar(50), Fax varchar(50), WebSitePrevious varchar(50), WebSite varchar(50), EmailPOPrevious varchar(250), EmailPO varchar(250), EmailInvoicePrevious varchar(250), EmailInvoice varchar(250), MainContactTelPrevious varchar(250), MainContactTel varchar(250), TaxGroupIDPrevious int, TaxGroupID int, TaxExemptionNumberPrevious varchar(50), TaxExemptionNumber varchar(50), CountryIDPrevious varchar(5), CountryID varchar(5), CityIDPrevious int, CityID int, AddressPrevious varchar(250), Address varchar(250), LogoPrevious image, Logo image, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: RptID -> VendInformationModificationsRpt.ID

## VendInvoiceTrans  (rows in demo: 0)
Screens: Vendor Invoice Trans / حركات فواتير الموردين
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, VendInvoiceID int, ExpenseTypeID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountName nvarchar(500), DeductionTypeID int, InstallmentStartDate datetime, InstallmentNumber int, LedgerAccountID int, FAActionTypeID varchar(50), FAClassificationID int, FAGroupID int, FACategoryID int, ProjectID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), EmpTransID int, ReferenceDocument varchar(50), ReferenceDate datetime, Note nvarchar(1000)

## VendInvoices  (rows in demo: 0)
Screens: Vendor Invoices / فواتير الموردين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VendInvoiceDate datetime, VendInvoiceStatusID varchar(50), VendID int, InvoiceNo varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendContactID int, VendPostingProfileID int, PaymentTermID int, VendInvoiceDueDate datetime, TaxGroupID int, ProjectID int, TaxExemptionNumber varchar(50), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReferenceDocument varchar(50), ReferenceDate datetime, PaymentAmount decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), PaymentTypeID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), BeneficiaryName nvarchar(500), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, CashierID int, CashBookID int, LedgerVoucherID varchar(50), CreatedDate datetime, CreatedUser int, PostedDate datetime, PostedUser int, Note nvarchar(500)
Links: VendInvoiceStatusID -> SalesInvoiceStatus.ID

## VendInvoicesStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Vendor Invoices Statement / بيان فواتير الموردين
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), ParentVendors varchar(250), ParentVendorsDescriptionEn nvarchar(-1), ParentVendorsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), InterCompanyTrans bit, InternalVoucher bit, Opening bit, TotalOfSubVendors bit, ShowVendorGroups bit, ShowParentVendor bit, Landscape bit, CreatedUser int, CreatedDate datetime

## VendInvoicesStatementTemp  (rows in demo: 0)
Screens: VendInvoicesStatementTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VoucherID varchar(50), ParentVendID int, ParentVendCode varchar(50), ParentVendDescriptionEn nvarchar(500), ParentVendDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), InvoiceAccountJournalTransID int, AccountJournalTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendPostingProfileID int, VendPostingProfileDescriptionAr nvarchar(500), VendPostingProfileDescriptionEn nvarchar(500), LedgerID int, InvoiceDate datetime, InvoiceDueDate datetime, OverDueDays int, PaymentDate datetime, InvoiceAmount decimal(18,6), InvoiceSettled decimal(18,6), InvoiceRemaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyInvoiceAmount decimal(18,6), MainCurrencyInvoiceSettled decimal(18,6), MainCurrencyInvoiceRemaining decimal(18,6), PaymentAmount decimal(18,6), PaymentSettled decimal(18,6), PaymentRemaining decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), MainCurrencyPaymentSettled decimal(18,6), MainCurrencyPaymentRemaining decimal(18,6), ReferenceTypeID varchar(50), ReferenceRecordID int, ReferenceCode varchar(50), Temp bit
Links: RptID -> VendInvoicesStatementRpt.ID

## VendLocations  (rows in demo: 0)
Screens: Vendor Locations / 
Columns: ID int NOT NULL, CompanyID int, VendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MapUrl varchar(-1), DefaultLocation bit

## VendPostingProfileDetails  (rows in demo: 3, MasterTableFlag)
Screens: Vendors Posting Profile Details / تفاصيل ترحيل حركات الموردين
Columns: ID int NOT NULL, CompanyID int, VendPostingProfileID int, PostingTypeID varchar(50), VendGroupID int, VendID int, LedgerAccountID int, Note nvarchar(500)
Links: VendGroupID -> VendGroups.ID; VendPostingProfileID -> VendPostingProfiles.ID; VendID -> VendTable.ID

## VendPostingProfiles  (rows in demo: 2, SetupTableFlag)
Screens: Vendors Posting Profiles / ترحيل حركات الموردين
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## VendSettlement  (rows in demo: 0)
Screens: Vendor Settlement / تسوية الموردين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), SettlementDate datetime, SettlementStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendID int, VendGroupID int, CurrencyID varchar(4), TransCompanies varchar(50), VendPostingProfileID int, TransTypeID varchar(50), OrderByTypeID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedDate datetime, CreatedUser int, PostedDate datetime, PostedUser int, Note nvarchar(1000)
Links: CurrencyID -> Currencies.ID

## VendSettlementVend  (rows in demo: 0)
Screens: Vendor Settlement Vendors / موردين تسوية الموردين
Columns: ID int NOT NULL, CompanyID int, VendSettlementID int, VendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), SettlementAmount decimal(18,6), VendPostingProfileID int, TransTypeID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: VendSettlementID -> VendSettlement.ID

## VendSettlementVendDetails  (rows in demo: 0)
Screens: Vendor Settlement Vendor Details / تفاصيل تسوية الموردين
Columns: ID int NOT NULL, CompanyID int, VendSettlementID int, VendSettlementVendID int, VendID int, AccountJournalTransID int, VendPostingProfileID int, SettlementAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencySettlementAmount decimal(18,6), ReferenceAccountJournalTransID int, ReferenceCompanyID int, ReferenceVendPostingProfileID int, ReferenceExchangeRate decimal(18,6), ReferenceMainCurrencySettlementAmount decimal(18,6)
Links: VendPostingProfileID -> VendPostingProfiles.ID; VendSettlementID -> VendSettlement.ID; VendSettlementVendID -> VendSettlementVend.ID

## VendSettlementVendTrans  (rows in demo: 0)
Screens: Vendor Settlement Vendor Transactions / حركات تسوية الموردين
Columns: ID int NOT NULL, CompanyID int, VendSettlementID int, VendSettlementVendID int, VendID int, VoucherID varchar(50), AccountJournalID int, AccountJournalTransID int, ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(50), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), Debit decimal(18,6), Credit decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), SettlementAmount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencySettlementAmount decimal(18,6), VendPostingProfileID int, ReferenceDocument varchar(50), ReferenceDate datetime
Links: AccountJournalID -> AccountJournals.ID; AccountJournalTransID -> AccountJournalTrans.ID; VendPostingProfileID -> VendPostingProfiles.ID; VendSettlementID -> VendSettlement.ID; VendSettlementVendID -> VendSettlementVend.ID

## VendSettlementVendTransDetails  (rows in demo: 0)
Screens: Vendor Settlement Vendor Transactions Details / تفاصيل حركات تسوية الموردين
Columns: ID int NOT NULL, CompanyID int, VendSettlementID int, VendSettlementVendID int, VendSettlementVendTransID int, VendID int, VoucherID varchar(50), AccountJournalID int, AccountJournalTransID int, ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(50), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, VendPostingProfileID int, Credit decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), SettlementAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyCredit decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencySettlementAmount decimal(18,6), ReferenceCompanyID int, ReferenceVendSettlementVendTransID int, ReferenceVoucherID varchar(50), ReferenceAccountJournalID int, ReferenceAccountJournalTransID int, ReferenceVendPostingProfileID int, ReferenceDebit decimal(18,6), ReferenceSettled decimal(18,6), ReferenceRemaining decimal(18,6), ReferenceExchangeRate decimal(18,6), ReferenceMainCurrencyDebit decimal(18,6), ReferenceMainCurrencySettled decimal(18,6), ReferenceMainCurrencyRemaining decimal(18,6), ReferenceMainCurrencySettlementAmount decimal(18,6), IsSettled bit
Links: VendSettlementID -> VendSettlement.ID; VendSettlementVendID -> VendSettlementVend.ID; VendSettlementVendTransID -> VendSettlementVendTrans.ID

## VendStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Vendors Statement / كشف حساب الموردين
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), ParentVendors varchar(250), ParentVendorsDescriptionEn nvarchar(-1), ParentVendorsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), InterCompanyTrans bit, InternalVoucher bit, Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DueInvoices bit, TotalOfSubVendors bit, Accumulated bit, ShowAging bit, ShowVendorGroups bit, ShowParentVendor bit, MergeCustTransactions bit, DimensionFiltration bit, Landscape bit, CreatedUser int, CreatedDate datetime

## VendStatementTemp  (rows in demo: 0)
Screens: Vendors Statement / كشف حساب الموردين
Columns: ID int NOT NULL, CompanyID int, RptID int, VendGroupID int, VendGroupDescriptionEn nvarchar(500), VendGroupDescriptionAr nvarchar(500), ParentVendID int, ParentVendCode varchar(50), ParentVendDescriptionEn nvarchar(500), ParentVendDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, JournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvoiceNo varchar(50), LastTransactionDate datetime, VendPostingProfileID int, VendPostingProfileDescriptionAr nvarchar(500), VendPostingProfileDescriptionEn nvarchar(500), LedgerID int, Debit decimal(18,6), Credit decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, Temp bit
Links: RptID -> VendStatementRpt.ID

## VendTable  (rows in demo: 208, MasterTableFlag)
Screens: External Doctors / الأطباء الخارجيين; My Account / ملفي; Vendors / الموردون; My Account / ملفي
Columns: ID int NOT NULL, CompanyID int, ParentID int, Code varchar(50), VendGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LegalName nvarchar(500), InvoiceVendID int, VendUserID int, AccountStatusID varchar(50), IndustryID int, VendPostingProfileID int, PaymentTermID int, PaymentMethodID int, CurrencyID varchar(4), ConsiderParentCredit bit, CreditBlocked bit, IgnoreCreditLimit bit, CreditLimit decimal(18,6), CreditLimitExceed decimal(18,6), AllowInvoicesTransactions bit, AllowPaymentsTransactions bit, RegistrationNumber varchar(250), RegistrationCityOfIssue int, Tel varchar(50), Mobile varchar(50), Fax varchar(50), WebSite varchar(50), Logo image, Email varchar(250), EmailPO varchar(250), EmailInvoice varchar(250), LinkedIn varchar(250), MapUrl varchar(-1), CountryID varchar(5), State nvarchar(100), CityID int, DistrictID int, Street nvarchar(500), PostCode nvarchar(100), UnitNo nvarchar(100), BuildingNo nvarchar(100), AdditionalNo nvarchar(100), ShortAddress nvarchar(100), Address nvarchar(500), TaxNumber varchar(50), TaxGroupID int, TaxExemptionNumber varchar(50), CustID int, OldVendNum nvarchar(500), TrioCompanyID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: AccountStatusID -> AccountStatus.ID; PaymentMethodID -> CashPaymentMethods.ID; VendGroupID -> VendGroups.ID; ParentID -> VendTable.ID

## Procedures
AccountAccrualDimSources_Create
AccountAccruals_Approve
AccountAccruals_Clear
AccountAccruals_CreatLines
AccountAccruals_CreatLines_BACKUP
AccountAccruals_Create
AccountAccruals_CreateAutomatic
AccountAccruals_CreateLines
AccountAgingPeriods_CreateDefultPeriods
AccountBalanceRpt_Create
AccountDimensionSummaryRpt_Create
AccountDimensiosDetailsRpt_Create
AccountJournalBatch_Fetch
AccountJournalBatch_Post
AccountJournalBatch_Validate
AccountJournalMultiTrans_Create
AccountJournalMultiTrans_Create_Old
AccountJournalMulti_Create
AccountJournalMulti_FinalApprove
AccountJournalMulti_Reject
AccountJournalReverse_Clear
AccountJournalReverse_Create
AccountJournalReverse_FinalApprove
AccountJournalReverse_FinalApprove_old
AccountJournalReverse_RevokeFinalApprove
AccountJournalSummary_Create
AccountJournalTransAdvances_AutoSettlement
AccountJournalTransDetails_CreateAutomatic
AccountJournalTransDetails_ReverseAutomatic
AccountJournalTrans_AutoSettlement
AccountJournalTrans_Create
AccountJournalTrans_CreateAutomatic
AccountJournalTrans_CreateAutomatic_NEW
AccountJournalTrans_CreateAutomatic_NEW_NEW
AccountJournal_Clear
AccountJournal_Create
AccountJournal_CreateAutomatic
AccountJournal_DeleteTransAutomatic
AccountJournal_DiffExchangeRatePosting
AccountJournal_DimensionReAllocation
AccountJournal_FetchAccruals
AccountJournal_FetchAccruals_BackUp
AccountJournal_FinalApprove
AccountJournal_GeneralPost
AccountJournal_GeneralPost_Simple
AccountJournal_GetDimensionTemplate
AccountJournal_Reject
AccountJournal_Revoke
AccountJournal_UnPost
AccountJournal_Validate
AccountJournal_Validate_Simple
AccountJournals_CopyFrom
AccountNonJournalTrans_Create
AccountNonJournals_Create
AccountNonJournals_FinalApprove
AccountNonJournals_Reject
AccountNonJournals_Validate
AccountStatementRpt_Create
Account_GetLedgerID
AuditRecordWorkflowLogRpt_GetRecordID
AuditRecordWorkflowRptLog_Create
AuditRecordWorkflowRpt_Create
AuditRecordWorkflowRpt_GetRecordID
BudgetPerDimension_Clear
BudgetPerDimension_Create
BudgetPerDimension_Fetch
BudgetPerDimension_FinalApprove
BudgetPerDimension_Prepare
BudgetPerDimension_Reject
BudgetPerDimension_Validate
BudgetPerLedger_Clear
BudgetPerLedger_Create
BudgetPerLedger_Fetch
BudgetPerLedger_FinalApprove
BudgetPerLedger_Prepare
BudgetPerLedger_Reject
BudgetPerLedger_Validate
BudgetRpt_Create
BudgetTransPeriods_Create
BudgetTransactions_Create
Budget_AllocatePeriods
Budget_Approval
Budget_FinalApproval
Budget_Rejection
CRMCallsLogRpt_Create
CRMCustomerFollowUp_Create
Currencies_Create
CustAgingRpt_Create
CustBalanceConfirmationRpt_Create
CustBalanceRpt_Create
CustBalanceRpt_Create_old
CustCreditNotes_AutoSettlement
CustCreditNotes_Clear
CustCreditNotes_Create
CustCreditNotes_CreateVoucher
CustCreditNotes_CreateVoucher_old
CustCreditNotes_Delete
CustCreditNotes_Fetch
CustCreditNotes_FinalApprove
CustCreditNotes_FirstApprove
CustCreditNotes_Reject
CustCreditNotes_Return
CustCreditNotes_ReturnBeginStep
CustCreditNotes_ReturnLastStep
CustCreditNotes_Revoke
CustCreditNotes_Validate
CustCreditNotes_ValidateCredit
CustDebitNotes_Clear
CustDebitNotes_Create
CustDebitNotes_CreateVoucher
CustDebitNotes_CreateVoucher_old
CustDebitNotes_Delete
CustDebitNotes_Fetch
CustDebitNotes_FinalApprove
CustDebitNotes_FirstApprove
CustDebitNotes_Reject
CustDebitNotes_Return
CustDebitNotes_ReturnBeginStep
CustDebitNotes_ReturnLastStep
CustDebitNotes_Revoke
CustDebitNotes_Validate
CustInformationModificationsRpt_Create
CustInformationModifications_Clear
CustInformationModifications_Create
CustInformationModifications_Delete
CustInformationModifications_FinalApprove
CustInformationModifications_FirstApprove
CustInformationModifications_Reject
CustInformationModifications_Validate
CustInvoiceReceipts_Create
CustInvoiceReceipts_CreateVoucher
CustInvoiceReceipts_FinalApprove
CustInvoiceReceipts_Validate
CustInvoiceReturnTrans_Create
CustInvoiceReturns_Clear
CustInvoiceReturns_Create
CustInvoiceReturns_CreateVoucher
CustInvoiceReturns_Fetch
CustInvoiceReturns_FinalApprove
CustInvoiceReturns_FirstApprove
CustInvoiceReturns_Reject
CustInvoiceReturns_Return
CustInvoiceReturns_ReturnBeginStep
CustInvoiceReturns_ReturnLastStep
CustInvoiceReturns_Validate
CustInvoiceTrans_Create
CustInvoices_Create
CustInvoices_CreateVoucher
CustInvoices_Delete
CustInvoices_FinalApprove
CustInvoices_FirstApprove
CustInvoices_Reject
CustInvoices_Return
CustInvoices_ReturnBeginStep
CustInvoices_ReturnLastStep
CustInvoices_Validate
CustLC_BlockLC
CustLC_ChangeToDefualt
CustLC_ConsiderParentCredit
CustLC_Create
CustLC_Delete
CustLC_FinalApprove
CustLC_FirstApprove
CustLC_Reject
CustLC_Return
CustLC_ReturnBeginStep
CustLC_ReturnLastStep
CustLC_Validate
CustOverDueStatementRpt_Create
CustPaymentTermTrans_CreatAutomatic
CustPaymentTermTrans_PostAutomatic
CustPaymentTermTrans_RefreshInstallment
CustPaymentTerms_ReceiptMethodValidation
CustPaymentTrans_AutoSettlement
CustPaymentTrans_Clear
CustPaymentTrans_Create
CustPaymentTrans_Fetch
CustPaymentTrans_Fetch_Old
CustPayments_AutoSettlement
CustPayments_Clear
CustPayments_Create
CustPayments_CreateVoucher
CustPayments_Create_OLD
CustPayments_Delete
CustPayments_FinalApprove
CustPayments_FinalApprove_OLD
CustPayments_FirstApprove
CustPayments_FirstApprove_OLD
CustPayments_Reject
CustPayments_Return
CustPayments_ReturnBeginStep
CustPayments_ReturnLastStep
CustPayments_Revoke
CustPayments_UpdateTransDimension
CustPayments_Validate
CustPayments_ValidatePayment
CustPayments_Validate_OLD
CustReceiptMultiCustTrans_AutoSettlement
CustReceiptMultiCustTrans_Fetch
CustReceiptMultiCust_AutoSettlement
CustReceiptMultiCust_Create
CustReceiptMultiCust_CreateVoucher
CustReceiptMultiCust_Delete
CustReceiptMultiCust_FinalApprove
CustReceiptMultiCust_FirstApprove
CustReceiptMultiCust_Reject
CustReceiptMultiCust_Return
CustReceiptMultiCust_ReturnBeginStep
CustReceiptMultiCust_ReturnLastStep
CustReceiptMultiCust_Revoke
CustReceiptMultiCust_Validate
CustReceiptMultiCust_ValidateReceipt
CustReceiptRevokes_Create
CustReceiptRevokes_Delete
CustReceiptRevokes_FinalApproval
CustReceiptRevokes_FirstApprove
CustReceiptRevokes_Reject
CustReceiptRevokes_Validate
CustReceiptStatementRpt_Create
CustReceiptTrans_AutoSettlement
CustReceiptTrans_Clear
CustReceiptTrans_Create
CustReceiptTrans_Fetch
CustReceipts_AutoSettlement
CustReceipts_ChequeToBeApproved
CustReceipts_Clear
CustReceipts_Create
CustReceipts_CreateVoucher
CustReceipts_CreateVoucher_old
CustReceipts_Create_old
CustReceipts_Delete
CustReceipts_FinalApprove
CustReceipts_FinalApprove_old
CustReceipts_FirstApprove
CustReceipts_Reject
CustReceipts_Return
CustReceipts_ReturnBeginStep
CustReceipts_ReturnLastStep
CustReceipts_Revoke
CustReceipts_Validate
CustReceipts_ValidateReceipt
CustSettlement_Clear
CustSettlement_Create
CustSettlement_Delete
CustSettlement_Fetch
CustSettlement_FinalApprove
CustSettlement_FirstApprove
CustSettlement_FirstApprove_old
CustSettlement_InsertAcountJournalDetails_Check
CustSettlement_Prepare
CustSettlement_Proposal
CustSettlement_Reject
CustSettlement_Return
CustSettlement_ReturnBeginStep
CustSettlement_ReturnLastStep
CustSettlement_Reverse
CustSettlement_Validate
CustStatementRpt_Create
CustSubscriptionApplications_Activate
CustSubscriptionApplications_Create
CustSubscriptionApplications_Deactivate
CustSubscriptionApplications_FinalApprove
CustSubscriptions_Activate
CustSubscriptions_Create
CustSubscriptions_Deactivate
CustSubscriptions_FinalApprove
CustTable_CheckCreditBalance
CustTable_CheckCreditLimit
CustTable_Create
CustTable_Delete
CustTable_FinalApprove
CustTable_FirstApprove
CustTable_LoyaltyCards
CustTable_Reject
CustTable_Revoke
CustTable_Validate
CustUserRegistrations_Create
DimensionAllocationVehicles_Open
DimensionBalanceRpt_Create
DimensionMonthlySummaryRpt_Create
DimensionStatementRpt_Create
DimensionStatementRpt_Create_OLD
DimensionStatementRpt_Create_OLD15062021
DimensionSummaryRpt_Create
Dimensions_Allocation
Dimensions_CopyRecordByAll
Dimensions_CopyRecordByID
Dimensions_CopyRecordByReference
Dimensions_CreateAutomatic
Dimensions_Update
Dimensions_ValidateRecordByReference
FinancialAnalysisRpt_Create
LedgerBalanceSheetRpt_Create
LedgerBalanceSheetTemplateRpt_Create
LedgerDimensionsValidation_Create
LedgerFeesTransactions_CreateAutomatic
LedgerFeesTransactions_PostAutomatic
LedgerFinancialStatementReportRpt_Create
LedgerInterCompanies_CreateAutomatic
LedgerPeriodYearClosing_Calculate
LedgerPeriodYearClosing_Calculate_old
LedgerPeriodYearClosing_Clear
LedgerPeriodYearClosing_Create
LedgerPeriodYearClosing_Delete
LedgerPeriodYearClosing_FinalApprove
LedgerPeriodYearClosing_FirstApprove
LedgerPeriodYearClosing_Reject
LedgerPeriodYearClosing_Return
LedgerPeriodYearClosing_ReturnBeginStep
LedgerPeriodYearClosing_ReturnLastStep
LedgerPeriodYearClosing_Reverse
LedgerPeriodYearClosing_Revoke
LedgerPeriodYearClosing_Validate
LedgerPeriodYears_Create
LedgerPeriodYears_CreateSequencesYear
LedgerPeriodYears_Delete
LedgerProfitAndLossRpt_Create
LedgerProfitAndLossRpt_Create_old
LedgerProfitAndLossRpt_Duplicate
LedgerStatementRpt_Create
LedgerStatementRpt_Duplicate
LedgerTableTemplateDetails_Create
LedgerTableTemplates_Create
LedgerTable_Create
LedgerTable_CreateAll
LedgerTable_Delete
LedgerTable_NextCode
LedgerTaxAuthorities_Create
LedgerTaxCodes_Create
LedgerTaxGroups_Create
LedgerTaxPeriodYears_Create
LedgerTaxSettlementPrint_Create
LedgerTaxSettlementRpt_Create
LedgerTaxSettlement_Approve
LedgerTaxSettlement_Clear
LedgerTaxSettlement_Create
LedgerTaxSettlement_CreateVoucher
LedgerTaxSettlement_Delete
LedgerTaxSettlement_Fetch
LedgerTaxSettlement_FetchAndClosePeriod
LedgerTaxSettlement_FinalApproval
LedgerTaxSettlement_FinalApprove
LedgerTaxSettlement_FinalApprove_OLD
LedgerTaxSettlement_FirstApprove
LedgerTaxSettlement_Reject
LedgerTaxSettlement_Return
LedgerTaxSettlement_ReturnBeginStep
LedgerTaxSettlement_ReturnLastStep
LedgerTaxSettlement_Reverse
LedgerTaxSettlement_Revoke
LedgerTaxSettlement_Validate
LedgerTaxTransSourceRpt_Create
LedgerTaxTransactionsRpt_Create
LedgerTaxTransactionsRpt_Create_Backup
LedgerTaxTransactions_AutoSettlement
LedgerTaxTransactions_CreateAutomatic
LedgerTaxTransactions_CreateAutomatic_BACK
LedgerTaxTransactions_CreateAutomatic_Back_New
LedgerTaxTransactions_CreateAutomatic_old
LedgerTaxTransactions_PostAutomatic
LedgerTaxTransactions_RevokeAutomatic
LedgerTransSourceRpt_Create
LedgerTrialBalanceRpt_Create
LedgerTrialBalanceRpt_Create_BackUp
LedgerTrialBalanceRpt_Create_Details
LedgerTrialBalanceRpt_Create_Non
LedgerTrialBalanceRpt_Create_ibr08_02_2020
LedgerTrialBalanceRpt_Duplicate
VendAgingRpt_Create
VendBalanceConfirmationRpt_Create
VendBalanceRpt_Create
VendBankAccounts_ChangeToDefualt
VendBankAccounts_Create
VendBankAccounts_Delete
VendBankAccounts_FinalApprove
VendBankAccounts_FirstApprove
VendBankAccounts_Reject
VendBankAccounts_Revoke
VendBankAccounts_Validate
VendCreditNotes_Clear
VendCreditNotes_Create
VendCreditNotes_CreateVoucher
VendCreditNotes_Delete
VendCreditNotes_Fetch
VendCreditNotes_FinalApprove
VendCreditNotes_FirstApprove
VendCreditNotes_Reject
VendCreditNotes_Return
VendCreditNotes_ReturnBeginStep
VendCreditNotes_ReturnLastStep
VendCreditNotes_Revoke
VendCreditNotes_Validate
VendDebitNoteTrans_Create
VendDebitNotes_AutoSettlement
VendDebitNotes_Clear
VendDebitNotes_Create
VendDebitNotes_CreateVoucher
VendDebitNotes_CreateVoucher_old
VendDebitNotes_Fetch
VendDebitNotes_FinalApprove
VendDebitNotes_FirstApprove
VendDebitNotes_Reject
VendDebitNotes_Return
VendDebitNotes_ReturnBeginStep
VendDebitNotes_ReturnLastStep
VendDebitNotes_Revoke
VendDebitNotes_Validate
VendDebitNotes_ValidateDebit
VendInformationModificationsRpt_Create
VendInformationModifications_Clear
VendInformationModifications_Create
VendInformationModifications_FinalApprove
VendInformationModifications_FirstApprove
VendInformationModifications_Reject
VendInvoicePayments_Create
VendInvoicePayments_CreateVoucher
VendInvoicePayments_FinalApprove
VendInvoicePayments_Validate
VendInvoiceTrans_Create
VendInvoiceTrans_Create_Backup
VendInvoicesStatementRpt_Create
VendInvoices_Create
VendInvoices_CreateVoucher
VendInvoices_CreateVoucher_Backup
VendInvoices_FinalApprove
VendInvoices_FinalApprove_Backup
VendInvoices_FirstApprove
VendInvoices_Reject
VendInvoices_Return
VendInvoices_ReturnBeginStep
VendInvoices_ReturnLastStep
VendInvoices_Revoke
VendInvoices_Validate
VendPaymentMultiVendTrans_AutoSettlement
VendPaymentMultiVendTrans_Fetch
VendPaymentMultiVend_AutoSettlement
VendPaymentMultiVend_Create
VendPaymentMultiVend_CreateVoucher
VendPaymentMultiVend_FinalApprove
VendPaymentMultiVend_FirstApprove
VendPaymentMultiVend_Reject
VendPaymentMultiVend_Return
VendPaymentMultiVend_ReturnBeginStep
VendPaymentMultiVend_ReturnLastStep
VendPaymentMultiVend_Validate
VendPaymentMultiVend_ValidatePayment
VendPaymentRevokes_Create
VendPaymentRevokes_FinalApproval
VendPaymentRevokes_FirstApprove
VendPaymentRevokes_Reject
VendPaymentRevokes_Validate
VendPaymentTerms_PaymentMethodValidation
VendPaymentTrans_AutoSettlement
VendPaymentTrans_Clear
VendPaymentTrans_Create
VendPaymentTrans_Fetch
VendPaymentsStatementRpt_Create
VendPayments_AutoSettlement
VendPayments_Backup
VendPayments_Clear
VendPayments_Create
VendPayments_CreateVoucher
VendPayments_FinalApprove
VendPayments_FirstApprove
VendPayments_Post
VendPayments_Reject
VendPayments_Return
VendPayments_ReturnBeginStep
VendPayments_ReturnLastStep
VendPayments_Revoke
VendPayments_UpdateTransDimension
VendPayments_Validate
VendPayments_ValidatePayment
VendReceiptTrans_AutoSettlement
VendReceiptTrans_Clear
VendReceiptTrans_Create
VendReceiptTrans_Fetch
VendReceiptTrans_Fetch_OLD
VendReceipts_AutoSettlement
VendReceipts_Clear
VendReceipts_Create
VendReceipts_CreateVoucher
VendReceipts_Create_Backup
VendReceipts_Create_OLD
VendReceipts_Delete
VendReceipts_Delete_Backup
VendReceipts_FinalApprove
VendReceipts_FinalApprove_OLD
VendReceipts_FirstApprove
VendReceipts_FirstApprove_OLD
VendReceipts_Reject
VendReceipts_Return
VendReceipts_ReturnBeginStep
VendReceipts_ReturnLastStep
VendReceipts_Reverse
VendReceipts_Revoke
VendReceipts_Revoke_old
VendReceipts_Validate
VendReceipts_ValidateReceipt
VendReceipts_Validate_OLD
VendSettlement_Clear
VendSettlement_Create
VendSettlement_Delete
VendSettlement_Fetch
VendSettlement_FinalApprove
VendSettlement_FirstApprove
VendSettlement_InsertAcountJournalDetails
VendSettlement_Prepare
VendSettlement_Prepare_OLD
VendSettlement_Proposal
VendSettlement_Reject
VendSettlement_Return
VendSettlement_ReturnBeginStep
VendSettlement_ReturnLastStep
VendSettlement_Reverse
VendSettlement_Validate
VendStatementRpt_Create
VendTable_Create
VendTable_Delete
VendTable_FinalApprove
VendTable_FirstApprove
VendTable_Reject
VendTable_Return
VendTable_Validate
