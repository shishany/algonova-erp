# Triosuite module: Cash and Banks

Tables: 165 · procedures: 273

## B2BBankPostURL  (rows in demo: 1, SetupTableFlag)
Screens: B2B Post URL / رابط ترحيل B2B
Columns: ID int NOT NULL, CompanyID int, B2BBankID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PostingType varchar(50), PostingURL varchar(250), Status varchar(50)

## B2BBanks  (rows in demo: 0, MasterTableFlag)
Screens: B2B Banks / بنوك B2B
Columns: ID int NOT NULL, CompanyID int, BankCode varchar(50) NOT NULL, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CompanyCode varchar(50) NOT NULL, SARICode varchar(50) NOT NULL, CertificateSerialNumber varchar(100) NOT NULL, BusinessCutoffTime datetime, PostingStartTime datetime, PostingEndTime datetime

## B2BPaymentStatus  (rows in demo: 0, SetupTableFlag)
Screens: B2B Payment Status / 
Columns: ID int NOT NULL, B2BPaymentID int, B2BTransactionID varchar(50), PostedDate datetime, PaymentStatus varchar(300), PaymentData varchar(-1), ResponseData varchar(-1), BankReference varchar(500), SessionID int

## B2BPayments  (rows in demo: 0)
Screens: B2B Payments / مدفوعات B2B; B2B Payment Transaction / حركات مدفوعات B2B
Columns: ID int NOT NULL, CompanyID int, IFSB2BPaymentID int, BankCode varchar(50), BankName nvarchar(510), PaymentType varchar(50), BenfCode varchar(50), BenfName nvarchar(200), Currency varchar(50), Amount float, PaymentDetails varchar(250), BaseAmount float, Status varchar(50), ValueDate datetime, CompanyCode varchar(50), MixedPaymentID int, BenfAccountNo varchar(50), SwiftCode varchar(50), BenfAddress varchar(250), SARICode varchar(50), BenfBankName nvarchar(500), PayAccountNo varchar(50), PaySARICode varchar(50), RejectedReason varchar(250), Company varchar(50), BenfBankAddress varchar(250), RequestedBy int, RequestedDate datetime, ApprovedBy varchar(50), ApprovedDate datetime, PaidBy varchar(50), PaidDate datetime, RejectedBy int, RejectedDate datetime, PayAccountCode varchar(50), ErrorMessage varchar(250), SadadAccountNo varchar(50), SadadBillNo varchar(50), ReferenceType varchar(250), ReferenceRecordID int

## B2BSadadBiller  (rows in demo: 0, SetupTableFlag)
Screens: Sadad Biller / نظام سداد للفواتير
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BillerCode varchar(50), Status varchar(50)

## B2BSadadBills  (rows in demo: 0)
Screens: B2BSadadBills / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BillerID int, SadadAccountNo varchar(150), SadadBillNumber varchar(150), OrgID int, PaymentBankID int, LedgerAccountID int, Status varchar(50)

## BankBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Bank Balance PreRequisite / متطلبات رصيد البنك
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, BankGroups varchar(250), BankGroupsDescriptionEn nvarchar(-1), BankGroupsDescriptionAr nvarchar(-1), Banks varchar(250), BanksDescriptionEn nvarchar(-1), BanksDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DimensionFiltration bit, Landscape bit, CreatedUser int, CreatedDate datetime

## BankBalanceTemp  (rows in demo: 0)
Screens: Bank Balance / رصيد البنك
Columns: ID int NOT NULL, CompanyID int, RptID int, BankGroupID int, BankGroupDescriptionEn nvarchar(500), BankGroupDescriptionAr nvarchar(500), BankID int, BankCode varchar(50), BankDescriptionEn nvarchar(500), BankDescriptionAr nvarchar(500), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), BudgetAmount decimal(18,6), Temp bit
Links: RptID -> BankBalanceRpt.ID

## BankChequeBookDetailDeactivate  (rows in demo: 0, MasterTableFlag)
Screens: Bank Cheque Deactivate / الغاء تنشيط شيكات البنوك
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ChequeDeactivateDate datetime, ChequeDeactivateStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int, ChequeBookID int, CashierID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## BankChequeBookDetailDeactivateDetails  (rows in demo: 0)
Screens: Bank Cheque Deactivate Details / 
Columns: ID int NOT NULL, CompanyID int, ChequeDeactivateID int, Checked bit, ChequeDeactivateDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int, ChequeBookID int, ChequeID int, CashierID int, Note nvarchar(1000)
Links: ChequeDeactivateID -> BankChequeBookDetailDeactivate.ID; ChequeID -> BankChequeBookDetails.ID; ChequeBookID -> BankChequeBooks.ID; BankID -> BankTable.ID

## BankChequeBookDetailTransactions  (rows in demo: 0)
Screens: Bank Cheque Transactions / حركات الشيكات البنكية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ChequeTransactionDate datetime, ChequeTransactionStatusID varchar(50), ChequeTransactionTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int, ChequeBookID int, ChequeID int, ChequeNumber int, TransDate datetime, DueDate datetime, CurrencyID varchar(4), Amount decimal(18,6), BankIDReplaced int, ChequeIDReplaced int, DueDateReplaced datetime, ChequeTransactionReasonID int, AllowanceTypeID int, EmpTransID int, LedgerVoucherID varchar(50), CashierID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: ChequeTransactionTypeID -> BankChequeTransactionType.ID

## BankChequeBookDetailWithdrawDetails  (rows in demo: 0)
Screens: Bank Cheque Book Detail Withdraw Details / تفاصيل ايداع الشيكات البنكية
Columns: ID int NOT NULL, CompanyID int, ChequeWithdrawID int, Checked bit, ChequeWithdrawDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int, ChequeBookID int, ChequeID int, CashierID int, Note nvarchar(1000)
Links: ChequeID -> BankChequeBookDetails.ID; ChequeWithdrawID -> BankChequeBookDetailWithdraws.ID; ChequeBookID -> BankChequeBooks.ID; BankID -> BankTable.ID

## BankChequeBookDetailWithdraws  (rows in demo: 0, MasterTableFlag)
Screens: Bank Cheque Withdraws / سحوبات الشيكات البنكية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ChequeWithdrawDate datetime, ChequeWithdrawStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int, ChequeBookID int, CashierID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## BankChequeBookDetails  (rows in demo: 0)
Screens: Bank Cheque Details / تفاصيل الشيكات البنكية
Columns: ID int NOT NULL, CompanyID int, BankID int, ChequeBookID int, ChequeNumber int, TransDate datetime, DueDate datetime, ChequeStatusID varchar(50), IssuedLedgerAccountID int, CurrencyID varchar(4), Amount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), CashierID int, ReceivedByEmpID int, ReceivedDate datetime, CustodyByEmpID int, CustodyDate datetime, ChequeDeactivateID int, ChequeDeactivateDetailID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), TransCompanyID int, ReferenceJournalID int, ReferenceJournalTransID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceTransTableName varchar(250), ReferenceTransTableRecordID int, ChequeIDPrevious int, ChequeIDReplaced int, ReferenceTableNameUpdated varchar(250), ReferenceTableRecordIDUpdated int, ReferenceJournalIDRejected int, ReferenceJournalTransIDRejected int, ReferenceJournalIDWithdrawn int, ReferenceJournalTransIDWithdrawn int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## BankChequeBookDetailsBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Bank Cheque Book Details Balance Rpt / متطلبات تفاصيل الشيكات البنكية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, BankID int, BankDescriptionEn varchar(250), BankDescriptionAr varchar(250), ChequeBookID int, ChequeBookCode varchar(50), ChequeStatusID varchar(50), ChequeStatusDescriptionEn varchar(250), ChequeStatusDescriptionAr varchar(250), ChequeID int, ChequeNumber int, AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr varchar(250), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr varchar(250), CreatedUser int, CreatedDate datetime

## BankChequeBookDetailsBalanceTemp  (rows in demo: 0)
Screens: Bank Cheque Details Balance / تفاصيل رصيد الشيكات البنكية
Columns: ID int NOT NULL, CompanyID int, RptID int, BankID int, BankDescriptionEn nvarchar(500), BankDescriptionAr nvarchar(500), ChequeBookID int, ChequeBookCode varchar(50), ChequeID int, ChequeNumber int, ChequeDescriptionEn nvarchar(500), ChequeDescriptionAr nvarchar(500), ChequeStatusID varchar(50), ChequeStatusDescriptionEn nvarchar(500), ChequeStatusDescriptionAr nvarchar(500), ReferenceAccountTypeID varchar(50), ReferenceAccountTypeDescriptionEn nvarchar(500), ReferenceAccountTypeDescriptionAr nvarchar(500), ReferenceAccountID int, ReferenceAccountDescriptionEn nvarchar(500), ReferenceAccountDescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountTypeDescriptionEn nvarchar(500), AccountTypeDescriptionAr nvarchar(500), AccountID int, AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), LedgerAccountID int, LedgerAccountDescriptionEn nvarchar(500), LedgerAccountDescriptionAr nvarchar(500), TransDate datetime, DueDate datetime, CashierID int, CashierCode varchar(50), CashierDescriptionEn nvarchar(500), CashierDescriptionAr nvarchar(500), VoucherID varchar(50), VoucherDate datetime, JournalStatusID varchar(50), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReceivedByEmpID int, ReceivedByEmployeeDescriptionEn nvarchar(500), ReceivedByEmployeeDescriptionAr nvarchar(500), ReceivedDate datetime, CustodyByEmpID int, CustodyByEmployeeDescriptionEn nvarchar(500), CustodyByEmployeeDescriptionAr nvarchar(500), CustodyDate datetime, Temp bit
Links: RptID -> BankChequeBookDetailsBalanceRpt.ID

## BankChequeBookDetailsStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Bank Cheque Book Details Statement Rpt / متطلبات دفتر الشيكات البنكية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, BankID int, BankDescriptionEn varchar(250), BankDescriptionAr varchar(250), ChequeBookID int, ChequeBookCode varchar(50), ChequeStatusID varchar(50), ChequeStatusDescriptionEn varchar(250), ChequeStatusDescriptionAr varchar(250), ChequeID int, ChequeNumber int, AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr varchar(250), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr varchar(250), CreatedUser int, CreatedDate datetime

## BankChequeBookDetailsStatementTemp  (rows in demo: 0)
Screens: Bank Cheque Details Statement / كشف تفاصيل الشيكات البنكية
Columns: ID int NOT NULL, CompanyID int, RptID int, BankID int, BankDescriptionEn varchar(50), BankDescriptionAr varchar(50), ChequeBookID int, ChequeBookCode varchar(50), ChequeID int, ChequeNumber int, TransDate datetime, DueDate datetime, ChequeStatusID varchar(50), ChequeStatusDescriptionEn varchar(250), ChequeStatusDescriptionAr varchar(250), CurrencyID varchar(4), AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr varchar(250), AccountCode varchar(50), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr varchar(250), Amount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), CashierID int, CashierCode varchar(50), CashierDescriptionEn varchar(250), CashierDescriptionAr varchar(250), ReceivedByEmpID int, ReceivedByEmployeeDescriptionEn varchar(250), ReceivedByEmployeeDescriptionAr varchar(250), ReceivedDate datetime, CustodyByEmpID int, CustodyByEmployeeDescriptionEn varchar(250), CustodyByEmployeeDescriptionAr varchar(250), CustodyDate datetime
Links: RptID -> BankChequeBookDetailsStatementRpt.ID

## BankChequeBooks  (rows in demo: 0, MasterTableFlag)
Screens: Bank Cheque Books / دفاتر شيكات البنوك
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), BankID int, Date datetime, BookStatusID varchar(50), BookNumber int, ChequesStart int, ChequesCount int, ReceivedByEmpID int, ReceivedDate datetime, CustodyByEmpID int, CustodyDate datetime, NumberOfActiveCheques int, NumberOfInActiveCheques int, NumberOfIssuedCheques int, NumberOfReplacedCheques int, NumberOfReturnedCheques int, NumberOfWithdrawnCheques int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## BankChequeStatus  (rows in demo: 15, SetupTableFlag)
Screens: Bank Cheque Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## BankChequeTransactionType  (rows in demo: 2, SetupTableFlag)
Screens: Cheque Transaction Type / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## BankDepositCash  (rows in demo: 0)
Screens: Bank Deposit Cash / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), BankDepositID int, Note nvarchar(500)

## BankDepositCheques  (rows in demo: 0)
Screens: Bank Deposit Cheques / 
Columns: ID int NOT NULL, CompanyID int, Selected bit, Withdraw bit, BankDepositID int, ChequeID int, BankNameID int, ChequeNumber int, TransDate datetime, DueDate datetime, ChequeStatusID varchar(50), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), ReceivedAccountTypeID varchar(50), ReceivedAccountID int, ReceivedAccountCode varchar(50), CurrencyID varchar(4), Amount decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), OriginalExchangeRate decimal(18,6), OriginalMainCurrencyAmount decimal(18,6), MainCurrencyProfitAmount decimal(18,6), MainCurrencyLossAmount decimal(18,6), CashierID int, ReceivedByEmpID int, ReceivedDate datetime, ReceiptMethodID int, ReceiptReferenceTableName varchar(250), ReceiptReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## BankDepositReverse  (rows in demo: 0)
Screens: Bank Deposits Reverse / عكس الايداع البنكي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReverseDate datetime, ReverseStatusID varchar(50), CashierID int, BankDepositID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DepositAmount decimal(18,6), ReverseReason nvarchar(500), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: BankDepositID -> BankDeposits.ID

## BankDepositReverseStatus  (rows in demo: 3, SetupTableFlag)
Screens: Bank Deposit Reverse Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## BankDepositStatus  (rows in demo: 7, SetupTableFlag)
Screens: Bank Deposit Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## BankDeposits  (rows in demo: 0)
Screens: Bank Deposits / ايداعات البنك
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DepositDate datetime, DepositStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int, CashierID int, CashAmount decimal(18,6), ChequeAmount decimal(18,6), CurrencyID varchar(4), ExchangeRateManual decimal(18,6), MainCurrencyCashAmountManual decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyCashAmount decimal(18,6), CashBookID int, LedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## BankFacilityTypes  (rows in demo: 6, SetupTableFlag)
Screens: Bank Facility Types / أنواع التسهيلات المصرفية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## BankGroups  (rows in demo: 3, SetupTableFlag)
Screens: Bank Groups / مجموعات البنوك
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, SequenceID int

## BankNameBranches  (rows in demo: 5, SetupTableFlag)
Screens: Bank Name Branches / 
Columns: ID int NOT NULL, CompanyID int, BankNameID int, Code varchar(55), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SwiftCode varchar(255), CountryID varchar(5), CityID int

## BankNames  (rows in demo: 141, SetupTableFlag)
Screens: Bank Names / اسماء البنوك
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SwiftCode varchar(50), ShowInCustomers bit, ShowInVendors bit, CountryID varchar(5), CityID int, International bit

## BankReconciliation  (rows in demo: 0, MasterTableFlag)
Screens: Bank Reconciliation / تسوية البنوك
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), BankID int, BankStatement nvarchar(500), BankStatementStatusID varchar(50), BankStatementDate datetime, BankReconciliationDate datetime, BankStatementOpening decimal(18,6), BankStatementBalance decimal(18,6), Reconciled decimal(18,6), UnReconciled decimal(18,6), BalanceOurBook decimal(18,6), TransactionNotPresentedToBank decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: BankStatementStatusID -> AccountJournalStatus.ID; BankID -> BankTable.ID

## BankReconciliationStatus  (rows in demo: 12, SetupTableFlag)
Screens: BankReconciliationStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## BankReconciliationTrans  (rows in demo: 0)
Screens: Bank Reconciliation Transaction / حركات تسوية البنوك
Columns: ID int NOT NULL, CompanyID int, BankReconciliationID int, BankID int, BankStatement varchar(50), AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), BankTransactionTypeID varchar(50), BankTransactionNumber varchar(50), BankChequeStatusID varchar(50), BankChequeID int, BankReceiptChequeID int, BankChequeNumber varchar(50), BankChequeDate datetime, SelectFlag bit, Note nvarchar(500)
Links: AccountJournalTransID -> AccountJournalTrans.ID; BankReconciliationID -> BankReconciliation.ID; BankTransactionTypeID -> BankTransactionTypes.ID

## BankStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Bank Statement PreRequisite / متطلبات كشف حساب البنك
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, BankGroups varchar(250), BankGroupsDescriptionEn nvarchar(-1), BankGroupsDescriptionAr nvarchar(-1), Banks varchar(250), BanksDescriptionEn nvarchar(-1), BanksDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DimensionFiltration bit, Landscape bit, CreatedUser int, CreatedDate datetime

## BankStatementTemp  (rows in demo: 0)
Screens: Bank Statement / كشف حساب البنك
Columns: ID int NOT NULL, CompanyID int, RptID int, AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, JournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankGroupID int, BankGroupDescriptionEn nvarchar(500), BankGroupDescriptionAr nvarchar(500), BankID int, BankCode varchar(50), BankDescriptionEn nvarchar(500), BankDescriptionAr nvarchar(500), LedgerID int, Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), PaymentTypeID int, PaymentTypeDescriptionEn nvarchar(500), PaymentTypeDescriptionAr nvarchar(500), ReceiptTypeID int, ReceiptTypeDescriptionEn nvarchar(500), ReceiptTypeDescriptionAr nvarchar(500), BankTransactionTypeID varchar(50), BankTransactionTypeDescriptionEn nvarchar(500), BankTransactionTypeDescriptionAr nvarchar(500), BankTransactionNumber varchar(50), BankChequeStatusID varchar(50), BankChequeStatusDescriptionEn nvarchar(500), BankChequeStatusDescriptionAr nvarchar(500), BankChequeID int, BankReceiptChequeID int, BankChequeNumber varchar(50), BankChequeDate datetime, ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6), Temp bit
Links: RptID -> BankStatementRpt.ID

## BankTable  (rows in demo: 0, MasterTableFlag)
Screens: Bank / البنوك
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AccountStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankTypeID varchar(50), BankGroupID int, BankCompanyID int, TaxGroupID int, TaxNumber varchar(50), CurrencyID varchar(4), CurrencyControl bit, AccountNo varchar(250), IBAN varchar(250), BankNameID int, BankNameBranchID int, SwiftCode varchar(50), AllowDeposit bit, LedgerAccountID int, B2BBankID int, TransferReportPath varchar(500), ChequeReportPath varchar(500), CertifiedChequeReportPath varchar(500), FacilityTypeID int, FacilityStartDate datetime, FacilityEndDate datetime, FacilityBankID int, FacilityReference varchar(250), FacilityAmount decimal(18,6), BeneficiaryAccountTypeID int, BeneficiaryAccountCodeID int, BeneficiaryBankNameID int, InterestRate decimal(6,3), Address nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: AccountStatusID -> AccountStatus.ID; BankGroupID -> BankGroups.ID; SwiftCode -> BankNames.SwiftCode; LedgerAccountID -> LedgerTable.ID

## BankTransactionTypes  (rows in demo: 6, SetupTableFlag)
Screens: Bank Transaction Type / نوع حركة البنك
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## BankTypes  (rows in demo: 2, SetupTableFlag)
Screens: Bank Type / نوع البنك
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## CashAccountBalanceAnalysisRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cash Account Balance Analysis Prerequisite / متطلبات تحليل رصيد الحساب النقدي
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CashierID int
Links: CashierID -> Cashiers.ID

## CashAccountBalanceAnalysisTemp  (rows in demo: 0)
Screens: Cash Account Balance Analysis / تحليل رصيد الحساب النقدي
Columns: ID int NOT NULL, CompanyID int, RptID int, Cashier varchar(100), BalanceDate date, OpeningBalance decimal(18,6), IncomingCash decimal(18,6), OutgoingCash decimal(18,6), ClosingBalance decimal(18,6)
Links: RptID -> CashAccountBalanceAnalysisRpt.ID

## CashBookStatus  (rows in demo: 7, SetupTableFlag)
Screens: Cash Book Status / حالة دفتر النقدى
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CashBookTrans  (rows in demo: 0)
Screens: Cash Book Transactions / حركات دفتر النقدى
Columns: ID int NOT NULL, CompanyID int, CashierID int, CashBookID int, TransactionType varchar(50), DescriptionEn nvarchar(100), DescriptionAr nvarchar(500), PaymentType varchar(50), SystemAmount decimal(18,6), ActualAmount decimal(18,6), DifferenceAmount decimal(18,6), VoucherDate datetime

## CashBooks  (rows in demo: 0, MasterTableFlag)
Screens: Cash Books / دفاتر النقدي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CashBookStatusID varchar(50), CashierID int, LedgerAccountID int, UserID int, SiteID int, StoreID int, POSID int, OpenDateTime datetime, OpeningNote nvarchar(500), OpenedBy int, CloseDateTime datetime, ClosingNote varchar(500), ClosedBy int, OpeningAmount decimal(18,6), TotalCash decimal(18,6), TotalPayment decimal(18,6), ClosingAmount decimal(18,6), LedgerVoucherID varchar(50), AcceptValidation bit, AcceptanceNote nvarchar(500), NonPostedRetailTransaction bit
Links: CashierID -> Cashiers.ID

## CashChequeTransactionReasons  (rows in demo: 1, MasterTableFlag)
Screens: Cheque Transaction Reasons / اسباب الحركات للشيكات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CashCollectionBookPapers  (rows in demo: 0, MasterTableFlag)
Screens: Collection Book Papers / اوراق دفاتر التحصيل
Columns: ID int NOT NULL, CompanyID int, CollectionBookID int, CollectionPaperNumber varchar(50), TransDate datetime, DueDate datetime, CollectionPaperStatusID varchar(50), ReceiptTypeID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountID int, ReceiptAccountCode varchar(50), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CurrencyID varchar(4), Amount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), CashierID int, CustodyByEmpID int, CustodyDate datetime, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), TransCompanyID int, ReferenceJournalID int, ReferenceJournalTransID int, ReferenceVoucherID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceTransTableName varchar(250), ReferenceTransTableRecordID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## CashCollectionBookPapersBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cash Collection Book Papers Balance Rpt / متطلبات ارصدة اوراق الدفع النقدية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CollectionBookID int, CollectionBookCode varchar(50), CollectionPaperID int, CollectionPaperNumber varchar(50), CollectionPaperStatusID varchar(50), CollectionPaperStatusDescriptionEn varchar(50), CollectionPaperStatusDescriptionAr varchar(50), AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr varchar(250), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr varchar(250), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), CreatedUser int, CreatedDate datetime

## CashCollectionBookPapersBalanceTemp  (rows in demo: 0)
Screens: CashCollectionBookPapersBalanceTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CollectionEmpID int, CollectionEmpCode varchar(50), CollectionEmpDescriptionEn nvarchar(500), CollectionEmpDescriptionAr nvarchar(500), Amount decimal(18,6)
Links: RptID -> CashCollectionBookPapersBalanceRpt.ID

## CashCollectionBookPapersStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cash Collection Book Papers StatementRpt / متطلبات كشف اوراق الدفع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CollectionBookID int, CollectionBookCode varchar(50), CollectionPaperStatusID varchar(50), CollectionPaperStatusDescriptionEn varchar(50), CollectionPaperStatusDescriptionAr nvarchar(100), CollectionPaperID int, CollectionPaperNumber int, AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr nvarchar(500), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr nvarchar(500), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime

## CashCollectionBookPapersStatementTemp  (rows in demo: 0)
Screens: CashCollectionBookPapersStatementTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CollectionBookID int, CollectionBookCode varchar(50), CollectionBookNumber int, CollectionPaperID int, CollectionPaperNumber varchar(50), CollectionPaperStatusID varchar(50), CollectionPaperStatusDescriptionEn varchar(50), CollectionPaperStatusDescriptionAr nvarchar(100), ReceiptTypeID int, ReceiptTypeDescriptionEn varchar(250), ReceiptTypeDescriptionAr nvarchar(500), ReceiptMethodID int, ReceiptMethodDescriptionEn varchar(250), ReceiptMethodDescriptionAr nvarchar(500), ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountID int, ReceiptAccountDescriptionEn varchar(250), ReceiptAccountDescriptionAr nvarchar(500), ReceiptAccountCode varchar(50), ReceiptBankNameID int, ReceiptBankNameDescriptionEn varchar(250), ReceiptBankNameDescriptionAr nvarchar(500), ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr nvarchar(500), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr nvarchar(500), AccountCode varchar(50), TransCompanyID int, TransCompanyDescriptionEn varchar(250), TransCompanyDescriptionAr nvarchar(500), ReferenceJournalID int, ReferenceJournalTransID int, ReferenceVoucherID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, JournalStatusID varchar(50), JournalStatusDescriptionEn varchar(50), JournalStatusDescriptionAr nvarchar(100), TransDate datetime, Amount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), CustodyByEmpID int, CustodyByEmployeeDescriptionEn nvarchar(500), CustodyByEmployeeDescriptionAr nvarchar(500), CustodyDate datetime, CashierID int, CashierCode varchar(50), CashierDescriptionEn varchar(250), CashierDescriptionAr nvarchar(500)
Links: RptID -> CashCollectionBookPapersStatementRpt.ID

## CashCollectionBooks  (rows in demo: 0, MasterTableFlag)
Screens: Collection Books / دفاتر التحصيل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), Date datetime, BookStatusID varchar(50), WithoutPapers bit, BookNumber int, CollectionPapersStart int, CollectionPapersCount int, CustodyByEmpID int, CustodyDate datetime, NumberOfActiveCollectionPapers int, NumberOfInActiveCollectionPapers int, NumberOfIssuedCollectionPapers int, NumberOfRejectedCollectionPapers int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## CashCustodyAdjustment  (rows in demo: 0, MasterTableFlag)
Screens: Custody Adjustment / تعديل العهدة
Columns: ID int NOT NULL, CompanyID int NOT NULL, Code varchar(50), AdjustmentStatusID varchar(50), AdjustmentDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, CustodyID int, EmpBankID int, BankNameID int, BankAccountNo varchar(50), BankIBAN varchar(100), CustodyLedgerAccountID int, CustodyAmount decimal(18,6), CustodySettled decimal(18,6), CustodyRemaining decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, DeductionTypeID int, AdjustmentAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), EmpTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: CustodyID -> CashCustodyTable.ID; PaymentMethodID -> CashPaymentMethods.ID; ReceiptMethodID -> CashReceiptMethods.ID; EmpID -> HrEmpTable.ID

## CashCustodyBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Custody Balance Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustodyTypes varchar(250), CustodyTypesDescriptionEn nvarchar(-1), CustodyTypesDescriptionAr nvarchar(-1), Custodies varchar(250), CustodiesDescriptionEn nvarchar(-1), CustodiesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DimensionFiltration bit, Landscape bit, GroupByTypeID varchar(50), CreatedUser int, CreatedDate datetime

## CashCustodyBalanceTemp  (rows in demo: 0)
Screens: Custody Balance / أرصدة العهد
Columns: ID int NOT NULL, CompanyID int, RptID int, CustodyID int, CustodyCode varchar(50), CustodyDescriptionEn nvarchar(500), CustodyDescriptionAr nvarchar(500), CustodyTypeID int, CustodyTypeDescriptionEn nvarchar(500), CustodyTypeDescriptionAr nvarchar(500), EmpID int, EmpCode varchar(50), EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), BudgetAmount decimal(18,6), Temp bit
Links: RptID -> CashCustodyBalanceRpt.ID

## CashCustodyGroupByTypes  (rows in demo: 5, SetupTableFlag)
Screens: CashCustodyGroupByTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## CashCustodyOpening  (rows in demo: 0, MasterTableFlag)
Screens: Custody Opening / إفتتاح العهد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OpeningDate datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), OpeningStatusID varchar(50), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), IntermediateLedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## CashCustodyOpeningStatus  (rows in demo: 7, SetupTableFlag)
Screens: Custody Opening Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CashCustodyOpeningTrans  (rows in demo: 0)
Screens: Custody Opening Trans / 
Columns: ID int NOT NULL, CompanyID int, OpeningID int, CustodyCode varchar(50), EmpID int, CustodyTypeID int, CustodyDate datetime, LedgerAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProjectID int, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), CustodyID int, Note nvarchar(510)

## CashCustodyStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Custody Statement Prerequisite / ; My Custody Statement / كشف حساب  عهدتي
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustodyTypes varchar(250), CustodyTypesDescriptionEn nvarchar(-1), CustodyTypesDescriptionAr nvarchar(-1), Custodies varchar(250), CustodiesDescriptionEn nvarchar(-1), CustodiesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DimensionFiltration bit, Landscape bit, GroupByTypeID varchar(50), CreatedUser int, CreatedDate datetime

## CashCustodyStatementTemp  (rows in demo: 0)
Screens: Custody Statement / كشف العهد
Columns: ID int NOT NULL, CompanyID int, RptID int, VoucherID varchar(50), VoucherDate datetime, CustodyID int, CustodyCode varchar(50), CustodyDescriptionEn nvarchar(500), CustodyDescriptionAr nvarchar(500), CustodyTypeID int, CustodyTypeDescriptionEn nvarchar(500), CustodyTypeDescriptionAr nvarchar(500), EmpID int, EmpCode varchar(50), EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), Debit decimal(18,6), Credit decimal(18,6), AccountJournalID int, AccountJournalTransID int, JournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6), Temp bit
Links: RptID -> CashCustodyStatementRpt.ID

## CashCustodyStatus  (rows in demo: 8, SetupTableFlag)
Screens: Custody Status / حالة العهدة
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CashCustodyTable  (rows in demo: 0, MasterTableFlag)
Screens: Custody Table / حساب العهده; Custody Requests / طلب عهد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CustodyDate datetime, CustodyStatusID varchar(50), CustodyTypeID int, LedgerAccountID int, EmpID int, EmpBankID int, BankNameID int, BankAccountNo varchar(50), BankIBAN varchar(100), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), AllowOverBalance bit, LimitedCustodyAmount bit, RequestedAmount decimal(18,0), Amount decimal(18,6), Remaining decimal(18,6), Settled decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), ProjectID int, PaymentOrderID int, SelfService bit, OpeningID int, OpeningTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PaymentOrderID -> CashPaymentOrders.ID; EmpBankID -> HrEmpBanks.ID; EmpID -> HrEmpTable.ID

## CashCustodyTableDetails  (rows in demo: 0)
Screens: Custody Table Details / 
Columns: ID int NOT NULL, CompanyID int, CustodyID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), CurrencyID varchar(4), Amount decimal(18,6), TotalAmount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyTotalAmount decimal(18,6), Note nvarchar(500)

## CashCustodyTransactions  (rows in demo: 0)
Screens: Custody Transactions / ; Custody Transactions / حركات العهد
Columns: ID int NOT NULL, CompanyID int, EmpID int, CustodyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProjectID int, AmountPrevious decimal(18,6), RemainingPrevious decimal(18,6), SettledPrevious decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ReferenceDate datetime, ReferenceAmount decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, TransactionTypeID varchar(50)

## CashCustodyTypes  (rows in demo: 2, SetupTableFlag)
Screens: Custody Type / نوع العهدة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, StatusID varchar(50), AllowAdjustmentPayment bit, CreatedUser int, CreatedDate datetime

## CashDiscountAllocationTypes  (rows in demo: 2, SetupTableFlag)
Screens: Cash Discount Allocation Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CashExpenseCategories  (rows in demo: 1, SetupTableFlag)
Screens: Expense Categories / 
Columns: ID int NOT NULL, CompanyID int, ExpenseGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)
Links: ExpenseGroupID -> CashExpenseGroups.ID

## CashExpenseClaim  (rows in demo: 0)
Screens: Expense Requests / طلبات المصاريف; Expense Journal / دفتر مصاريف; Expense Journal / دفتر مصاريف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ClaimDate datetime, ClaimStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), EmpID int, EmpBankID int, BankNameID int, BankAccountNo varchar(50), BankIBAN varchar(100), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, OnBehalfOf int, ProjectID int, FAID int, BusinessTripID int, SiteID int, StoreID int, CustodyAmount decimal(18,6), CustodyRemaining decimal(18,6), ExpenseAmount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyExpenseAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), PaymentAmountRequest decimal(18,6), SelfService bit, LedgerAccountID int, PaymentOrderID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: PaymentOrderID -> CashPaymentOrders.ID; EmpBankID -> HrEmpBanks.ID; EmpID -> HrEmpTable.ID

## CashExpenseClaimTrans  (rows in demo: 0)
Screens: Expense Claim Trans / حركات طلبات المصروفات
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, ClaimID int, ExpenseTypeID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountName nvarchar(500), DeductionTypeID int, InstallmentStartDate datetime, InstallmentNumber int, LedgerAccountID int, FAActionTypeID varchar(50), FAClassificationID int, FAGroupID int, FACategoryID int, ProjectID int, FAID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), InvoiceNo varchar(50), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), EmpTransID int, ReferenceDocument varchar(50), ReferenceDate datetime, Note nvarchar(1000)
Links: ClaimID -> CashExpenseClaim.ID; ExpenseTypeID -> CashExpenseTypes.ID

## CashExpenseClaimsStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Expense Claims Statement / تقرير المطالبة بالمصاريف; Expense Claims Statement / تقرير المطالبة بالمصاريف
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), AccountTypes nvarchar(-1), AccountCodes nvarchar(-1), ClaimStatus varchar(250), ToAccountTypes varchar(-1), ToAccountCodes varchar(-1), Projects varchar(-1), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1)

## CashExpenseClaimsStatementTemp  (rows in demo: 0)
Screens: Expense Claims Statement / تقرير المطالبة بالمصاريف
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, RptID int, ClaimDate datetime, TransDescriptionEn nvarchar(500), TransDescriptionAr nvarchar(500), ExpenseTypeID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), ToAccountTypeID varchar(50), ToAccountID int, ToAccountCode varchar(50), ToAccountDescriptionEn nvarchar(500), ToAccountDescriptionAr nvarchar(500), DeductionTypeID int, DeductionTypeDescriptionEn nvarchar(500), DeductionTypeDescriptionAr nvarchar(500), FAGroupID int, ClaimID int, ClaimDescriptionEn nvarchar(500), ClaimDescriptionAr nvarchar(500), EmpID int, EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6)
Links: RptID -> CashExpenseClaimsStatementRpt.ID

## CashExpenseClassifications  (rows in demo: 1, SetupTableFlag)
Screens: Expense Classifications / تصنيفات المصاريف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CashExpenseGroups  (rows in demo: 2, SetupTableFlag)
Screens: Expense Groups / مجموعات المصاريف
Columns: ID int NOT NULL, CompanyID int, ExpenseClassificationID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CategoryValidation bit, Note nvarchar(500)
Links: ExpenseClassificationID -> CashExpenseClassifications.ID

## CashExpenseTypes  (rows in demo: 75, SetupTableFlag)
Screens: Expense Types / أنواع المصروفات
Columns: ID int NOT NULL, CompanyID int, ExpenseClassificationID int, ExpenseGroupID int, ExpenseCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, LedgerAccountID int, FAFlag bit, FAActionTypeID varchar(50), FAGroupID int, DeductionTypeID int, InstallmentNumber int, TaxGroupID int, UnitCostPrice decimal(18,6), UnitSalesPrice decimal(18,6), WIPLedgerAccountID int, MaxPercentage decimal(18,2), Customs bit, Active bit, Note nvarchar(500)

## CashFlowCategories  (rows in demo: 15, SetupTableFlag)
Screens: Cash Flow Categories / تصنيفات التدفق النقدي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CashflowTypeID varchar(50)

## CashFlowForcastRpt  (rows in demo: 0, MasterTableFlag)
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID1 varchar(50), FromDate1 datetime, ToDate1 datetime, PeriodRangeID2 varchar(50), FromDate2 datetime, ToDate2 datetime, JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), ShowDetails bit, Opening bit, Closing bit

## CashFlowForcastTemp  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, RptID int, LedgerID1 int, LedgerCode1 varchar(50), LedgerComplexCode1 varchar(250), AccountLevel1 int, LedgerDescriptionEn1 nvarchar(500), LedgerDescriptionAr1 nvarchar(500), ParentLedgerID1 int, ParentLedgerCode1 varchar(50), ParentLedgerDescriptionEn1 nvarchar(500), ParentLedgerDescriptionAr1 nvarchar(500), OpenTransDebit1 decimal(18,6), OpenDebit1 decimal(18,6), OpenTransCredit1 decimal(18,6), OpenCredit1 decimal(18,6), OpenTrans1 decimal(18,6), Open1 decimal(18,6), TransDebit1 decimal(18,6), Debit1 decimal(18,6), TransCredit1 decimal(18,6), Credit1 decimal(18,6), DifferenceTransDebit1 decimal(18,6), DifferenceDebit1 decimal(18,6), DifferenceTransCredit1 decimal(18,6), DifferenceCredit1 decimal(18,6), DifferenceTrans1 decimal(18,6), Difference1 decimal(18,6), BalanceTransDebit1 decimal(18,6), BalanceDebit1 decimal(18,6), BalanceTransCredit1 decimal(18,6), BalanceCredit1 decimal(18,6), BalanceTrans1 decimal(18,6), Balance1 decimal(18,6), Temp1 bit, LedgerID2 int, LedgerCode2 varchar(50), LedgerComplexCode2 varchar(250), AccountLevel2 int, LedgerDescriptionEn2 nvarchar(500), LedgerDescriptionAr2 nvarchar(500), ParentLedgerID2 int, ParentLedgerCode2 varchar(50), ParentLedgerDescriptionEn2 nvarchar(500), ParentLedgerDescriptionAr2 nvarchar(500), OpenTransDebit2 decimal(18,6), OpenDebit2 decimal(18,6), OpenTransCredit2 decimal(18,6), OpenCredit2 decimal(18,6), OpenTrans2 decimal(18,6), Open2 decimal(18,6), TransDebit2 decimal(18,6), Debit2 decimal(18,6), TransCredit2 decimal(18,6), Credit2 decimal(18,6), DifferenceTransDebit2 decimal(18,6), DifferenceDebit2 decimal(18,6), DifferenceTransCredit2 decimal(18,6), DifferenceCredit2 decimal(18,6), DifferenceTrans2 decimal(18,6), Difference2 decimal(18,6), BalanceTransDebit2 decimal(18,6), BalanceDebit2 decimal(18,6), BalanceTransCredit2 decimal(18,6), BalanceCredit2 decimal(18,6), BalanceTrans2 decimal(18,6), Balance2 decimal(18,6), Temp2 bit
Links: RptID -> CashFlowForcastRpt.ID

## CashFlowStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cash Flow Statement / قائمه التدفقات النقديه
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PeriodRangeID2 varchar(50), FromDate2 datetime, ToDate2 datetime, JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(500), AccountStatusID varchar(50), ShowDetails bit, Opening bit, Closing bit, CreatedUser int, CreatedDate datetime

## CashFlowStatementTemp  (rows in demo: 0)
Screens: Cash Flow Statement / قائمه التدفقات النقديه
Columns: ID int NOT NULL, CompanyID int, RptID int, CashFlowCategoryID int, CashFlowCategoryDescriptionAr nvarchar(500), CashFlowCategoryDescriptionEn nvarchar(500), CashFlowTypeID varchar(50), CashFlowTypeDescriptionAr nvarchar(510), CashFlowTypeDescriptionEn nvarchar(510), LedgerID int, LedgerCode varchar(50), LedgerComplexCode varchar(250), AccountLevel int, LedgerDescriptionEn nvarchar(500), LedgerDescriptionAr nvarchar(500), ParentLedgerID int, ParentLedgerCode varchar(50), ParentLedgerDescriptionEn nvarchar(500), ParentLedgerDescriptionAr nvarchar(500), OpenTransDebit decimal(18,6), OpenDebit decimal(18,6), OpenTransCredit decimal(18,6), OpenCredit decimal(18,6), OpenTrans decimal(18,6), Open decimal(18,6), TransDebit decimal(18,6), Debit decimal(18,6), TransCredit decimal(18,6), Credit decimal(18,6), DifferenceTransDebit decimal(18,6), DifferenceDebit decimal(18,6), DifferenceTransCredit decimal(18,6), DifferenceCredit decimal(18,6), DifferenceTrans decimal(18,6), Difference decimal(18,6), BalanceTransDebit decimal(18,6), BalanceDebit decimal(18,6), BalanceTransCredit decimal(18,6), BalanceCredit decimal(18,6), BalanceTrans decimal(18,6), Balance decimal(18,6), CashFlowCategoryID2 int, CashFlowCategoryDescriptionAr2 nvarchar(500), CashFlowCategoryDescriptionEn2 nvarchar(500), CashFlowTypeID2 varchar(50), CashFlowTypeDescriptionAr2 nvarchar(510), CashFlowTypeDescriptionEn2 nvarchar(510), LedgerID2 int, LedgerCode2 varchar(50), LedgerComplexCode2 varchar(250), AccountLevel2 int, LedgerDescriptionEn2 nvarchar(500), LedgerDescriptionAr2 nvarchar(500), ParentLedgerID2 int, ParentLedgerCode2 varchar(50), ParentLedgerDescriptionEn2 nvarchar(500), ParentLedgerDescriptionAr2 nvarchar(500), OpenTransDebit2 decimal(18,6), OpenDebit2 decimal(18,6), OpenTransCredit2 decimal(18,6), OpenCredit2 decimal(18,6), OpenTrans2 decimal(18,6), Open2 decimal(18,6), TransDebit2 decimal(18,6), Debit2 decimal(18,6), TransCredit2 decimal(18,6), Credit2 decimal(18,6), DifferenceTransDebit2 decimal(18,6), DifferenceDebit2 decimal(18,6), DifferenceTransCredit2 decimal(18,6), DifferenceCredit2 decimal(18,6), DifferenceTrans2 decimal(18,6), Difference2 decimal(18,6), BalanceTransDebit2 decimal(18,6), BalanceDebit2 decimal(18,6), BalanceTransCredit2 decimal(18,6), BalanceCredit2 decimal(18,6), BalanceTrans2 decimal(18,6), Balance2 decimal(18,6), Temp int
Links: RptID -> CashFlowStatementRpt.ID

## CashGuaranteeDocumentEncash  (rows in demo: 0)
Screens: Guarantee Document Encash / تحصيل وثيقة الضمان
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), EncashDate datetime, EncashStatusID varchar(50), GuaranteeDocumentID int, DocumentTypeID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), FromAccountTypeID varchar(50), FromAccountID int, FromAccountCode varchar(50), EncashActionTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DocumentAmount decimal(18,6), DocumentSettled decimal(18,6), DocumentRemaining decimal(18,6), DocumentDueDate datetime, DocumentNumber varchar(100), EncashAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyEncashAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), PaymentOrderID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: GuaranteeDocumentID -> CashGuaranteeDocuments.ID

## CashGuaranteeDocumentEncashActionTypes  (rows in demo: 2, SetupTableFlag)
Screens: CashGuaranteeDocumentEncashActionTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CashGuaranteeDocumentTypes  (rows in demo: 2, SetupTableFlag)
Screens: Guarantee Document Types / أنواع مستندات الضمان
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AllowanceTypeID int, DeductionTypeID int

## CashGuaranteeDocuments  (rows in demo: 0)
Screens: Guarantee Documents / مستندات الضمان
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DocumentDate datetime, DocumentStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DocumentTypeID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), FromAccountTypeID varchar(50), FromAccountID int, FromAccountCode varchar(50), CurrencyID varchar(4), DocumentAmount decimal(18,6), DocumentSettled decimal(18,6), DocumentRemaining decimal(18,6), DocumentDueDate datetime, DocumentNumber varchar(100), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyDocumentAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReceiptOrderID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## CashMethodTypes  (rows in demo: 9, SetupTableFlag)
Screens: Cash Method Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IsPaymentMethod bit, IsReceiptMethod bit

## CashParameter  (rows in demo: 1, SetupTableFlag)
Screens: Cash Parameters / متغيرات النقد
Columns: ID int NOT NULL, CompanyID int, CashierSeqID int, CashBookSeqID int, CollectionBookSeqID int, BankStatementSeqID int, BankChequeBookSeqID int, BankChequeDeactivateSeqID int, BankChequeTransactionSeqID int, BankChequeTransactionJN int, BankChequeWithdrawSeqID int, BankChequeWithdrawJN int, BankFacilitySeqID int, BankFacilityJN int, BankDepositeSeqID int, BankDepositJournalNameID int, BankDepositReverseSeq int, ReceiptChequeWithdrawSeqID int, ReceiptChequeWithdrawJN int, ReceiptChequeTransactionSeqID int, ReceiptChequeTransactionJN int, CustodyOpeningSeqID int, CustodyOpeningJN int, CustodyRequestSeqID int, CustodyRequestJN int, CustodyPaymentSeqID int, CustodyPaymentJN int, CustodyAdjustmentSeqID int, CustodyAdjustmentJN int, CustodyTableSeqID int, ExpenseClaimSeqID int, ExpenseClaimJN int, ExpenseClaimLedgerAccountID int, CashTransferSeqID int, CashTransferJN int, PaymentRequestSeqID int, GuaranteeDocumentSeqID int, GuaranteeDocumentEncashSeqID int, GuaranteeDocumentEncashJN int, CustReceiptRevokeSeqID int, RestrictParentCustomerReceipt bit, VendPaymentRevokeSeqID int, RestrictParentVendorPayment bit

## CashPaymentActionTypes  (rows in demo: 4, SetupTableFlag)
Screens: Cash Payment Action Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## CashPaymentMethods  (rows in demo: 14, SetupTableFlag)
Screens: Payment Methods / طرق الدفع
Columns: ID int NOT NULL, CompanyID int, Active bit, MethodTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), LedgerAccountID int, ShowInCompany varchar(250), ShowInPOS bit, Positions varchar(250), Image varbinary, FeesTypeID int, FeesPercentage decimal(18,3), FeesTaxGroupID int, DeductFeesFromAmount bit, DebitAccountTypeID varchar(50), DebitAccountID int, DebitAccountCode varchar(50), CreditAccountTypeID varchar(50), CreditAccountID int, CreditAccountCode varchar(50), AttachmentsAreRequired bit, ApprovalIsRequired bit, Note nvarchar(500)

## CashPaymentOrderRpt  (rows in demo: 0, MasterTableFlag)
Screens: Payment Orders Prerequsite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PaymentStatus varchar(250), PaymentStatusDescriptionEn nvarchar(-1), PaymentStatusDescriptionAr nvarchar(-1), PaymentTypes varchar(250), PaymentTypesDescriptionEn nvarchar(-1), PaymentTypesDescriptionAr nvarchar(-1), PaymentMethods varchar(250), PaymentMethodsDescriptionEn nvarchar(-1), PaymentMethodsDescriptionAr nvarchar(-1), PaymentMethodTypes varchar(250), PaymentMethodTypesDescriptionEn nvarchar(-1), PaymentMethodTypesDescriptionAr nvarchar(-1), PaymentAccountTypes varchar(250), PaymentAccountTypesDescriptionEn nvarchar(-1), PaymentAccountTypesDescriptionAr nvarchar(-1), PaymentAccountCodes varchar(-1)

## CashPaymentOrderTemp  (rows in demo: 0)
Screens: CashPaymentOrderTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, PaymentOrderID int, PaymentCode varchar(50), PaymentDate datetime, PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), PaymentDescriptionEn nvarchar(500), PaymentDescriptionAr nvarchar(500), ToAccountTypeID varchar(50), ToAccountID int, ToAccountCode varchar(50), ToAccountDescriptionEn nvarchar(500), ToAccountDescriptionAr nvarchar(500), PaymentAmount decimal(18,6), BeneficiaryName nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankNameEn nvarchar(500), BankNameAr nvarchar(500), BankChequeID int, ChequeNumber int, BankChequeDate datetime
Links: RptID -> CashPaymentOrderRpt.ID

## CashPaymentOrderTrans  (rows in demo: 0)
Screens: Cash Payment Order Trans / حركات اوامر الدفع
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, PaymentOrderID int, ExpenseTypeID int, ToAccountTypeID varchar(50), ToAccountID int, ToAccountCode varchar(50), ToAccountName nvarchar(500), DeductionTypeID int, InstallmentStartDate datetime, InstallmentNumber int, ToLedgerAccountID int, FAActionTypeID varchar(50), FAClassificationID int, FAGroupID int, FACategoryID int, ProjectID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ToBankNameID int, ToBankAccountNo varchar(50), ToBankIBAN varchar(100), BankChequeID int, BankChequeDate datetime, ForwardReceiptChequeID int, Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), BeneficiaryName nvarchar(500), EmpTransID int, ReferenceDocument varchar(50), ReferenceDate datetime, Note nvarchar(500)
Links: PaymentOrderID -> CashPaymentOrders.ID; ForwardReceiptChequeID -> CashReceiptCheques.ID

## CashPaymentOrders  (rows in demo: 0)
Screens: Payment Order / أمر الدفع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PaymentDate datetime, PaymentStatusID varchar(50), PaymentTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), SplitPaymentAmount bit, ToAccountTypeID varchar(50), ToAccountID int, ToAccountCode varchar(50), DeductionTypeID int, InstallmentStartDate datetime, InstallmentNumber int, ToLedgerAccountID int, ToBankNameID int, ToBankAccountNo varchar(50), ToBankIBAN varchar(100), ProjectID int, FAID int, CurrencyID varchar(4), PaymentAmount decimal(18,6), TaxGroupID int, ManualTaxCalculation bit, TaxAmount decimal(18,6), BeneficiaryName nvarchar(500), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, ForwardReceiptChequeID int, MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyPaymentAmountManual decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), CashierID int, CashBookID int, FeesTypeID int, FeesLedgerAccountID int, FeesAmount decimal(18,6), FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, EmpTransID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PaymentStatusID -> AccountJournalStatus.ID; ForwardReceiptChequeID -> CashReceiptCheques.ID

## CashPaymentRequestTrans  (rows in demo: 0)
Screens: Payment Request Trans / 
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, PaymentRequestID int, ExpenseTypeID int, ToAccountTypeID varchar(50), ToAccountID int, ToAccountCode varchar(50), ToAccountName nvarchar(500), ToBankNameID int, ToBankAccountNo varchar(50), ToBankIBAN varchar(100), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DeductionTypeID int, FACategoryID int, FAGroupID int, FAClassificationID int, ProjectID int, FAID int, Qty decimal(18,6), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), BeneficiaryName nvarchar(500), AllowanceTypeID int, ReferenceDocument varchar(50), ReferenceDate datetime, Note nvarchar(500)

## CashPaymentRequestTypes  (rows in demo: 1, SetupTableFlag)
Screens: Payment Request Type / نوع طلب الدفع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentActionTypeID varchar(50), SequenceID int
Links: SequenceID -> SysSequences.ID

## CashPaymentRequests  (rows in demo: 0)
Screens: Payment Requests / طلب الدفع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PaymentRequestDate datetime, PaymentRequestStatusID varchar(50), PaymentRequestTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SplitPaymentAmount bit, ToAccountTypeID varchar(50), ToAccountID int, ToAccountCode varchar(50), DeductionTypeID int, InstallmentStartDate datetime, InstallmentNumber int, ToLedgerAccountID int, ToBankNameID int, ToBankAccountNo varchar(50), ToBankIBAN varchar(100), ProjectID int, FAID int, CurrencyID varchar(4), PaymentAmount decimal(18,6), TaxGroupID int, MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), BeneficiaryName nvarchar(500), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), PaymentTypeID int, PaymentActionTypeID varchar(50), PaymentDate datetime, ReferenceDocument varchar(50), ReferenceDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, EmpTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## CashPaymentRpt  (rows in demo: 0)
Screens: Payments Prerequsite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PaymentStatus varchar(250), PaymentStatusDescriptionEn nvarchar(-1), PaymentStatusDescriptionAr nvarchar(-1), PaymentTypes varchar(250), PaymentTypesDescriptionEn nvarchar(-1), PaymentTypesDescriptionAr nvarchar(-1), PaymentMethods varchar(250), PaymentMethodsDescriptionEn nvarchar(-1), PaymentMethodsDescriptionAr nvarchar(-1), PaymentMethodTypes varchar(250), PaymentMethodTypesDescriptionEn nvarchar(-1), PaymentMethodTypesDescriptionAr nvarchar(-1), PaymentAccountTypes varchar(250), PaymentAccountTypesDescriptionEn nvarchar(-1), PaymentAccountTypesDescriptionAr nvarchar(-1), PaymentAccountCodes varchar(-1), ToAccountTypes varchar(250), ToAccountTypesDescriptionEn nvarchar(-1), ToAccountTypesDescriptionAr nvarchar(-1), ToAccountCodes varchar(-1), ChequeBooks varchar(250), ChequeBooksNumber varchar(250), BankChecks varchar(250), BankChecksNumber varchar(250), PaperFrom int, PaperTo int, Landscape bit

## CashPaymentTemp  (rows in demo: 0)
Screens: Payments Report / تقرير المدفوعات
Columns: ID int NOT NULL, CompanyID int, RptID int, PaymentID int, PaymentCode varchar(50), PaymentDate datetime, PaymentMethodID int, PaymentMethodDescriptionEn varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), PaymentAccountDescriptionEn nvarchar(500), PaymentAccountDescriptionAr nvarchar(500), ToAccountTypeID varchar(50), ToAccountID int, ToAccountCode varchar(50), ToAccountDescriptionEn nvarchar(500), ToAccountDescriptionAr nvarchar(500), PaymentAmount decimal(18,6), BeneficiaryName nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankNameEn nvarchar(500), BankNameAr nvarchar(500), BankChequeID int, ChequeNumber int, BankChequeDate datetime, ChequeBookID int, ChequeBookNumber int
Links: RptID -> CashPaymentRpt.ID

## CashPaymentTerms  (rows in demo: 7, SetupTableFlag)
Screens: Payment Terms / شروط الدفع
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NumberOfMonths int, NumberOfDays int, DiscountPercentage int, AllowedAdditionalDays int, GraceDays int, InstallmentCount int, PaymentPercentage int

## CashPaymentTypes  (rows in demo: 1, SetupTableFlag)
Screens: Payment Types / أنواع الدفع
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SequenceID int, ManualSequence bit, PrefixSequence varchar(10), JournalNameID int, SplitPaymentAmount bit, ShowInCompany varchar(250), AssignedToPositions varchar(250), AssignedToUsers varchar(250)

## CashReceiptChequeTransaction  (rows in demo: 0)
Screens: Receipt Cheque Transaction / حركات استلام الشيكات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ChequeTransactionDate datetime, ChequeTransactionStatusID varchar(50), ChequeTransactionTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankNameID int, ReceiptChequeID int, ChequeNumber int, TransDate datetime, DueDate datetime, BankID int, CurrencyID varchar(4), Amount decimal(18,6), BankNameIDReplaced int, ChequeNumberReplaced int, ReceiptChequeIDReplaced int, DueDateReplaced datetime, ChequeTransactionReasonID int, DeductionTypeID int, EmpTransID int, LedgerVoucherID varchar(50), CashierID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ChequeTransactionTypeID -> BankChequeTransactionType.ID

## CashReceiptChequeWithdrawDetails  (rows in demo: 0)
Screens: Receipt Cheque Withdraw Details / 
Columns: ID int NOT NULL, CompanyID int, ChequeWithdrawID int, Checked bit, ChequeWithdrawDate datetime, DueDate datetime, ChequeStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int, BankNameID int, ChequeID int, ChequeNumber int, CurrencyID varchar(4), Amount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), OriginalExchangeRate decimal(18,6), OriginalMainCurrencyAmount decimal(18,6), MainCurrencyProfitAmount decimal(18,6), MainCurrencyLossAmount decimal(18,6), CashierID int, DepositedAccountTypeID varchar(50), DepositedAccountID int, DepositedAccountCode varchar(50), Note nvarchar(1000)

## CashReceiptChequeWithdraws  (rows in demo: 0)
Screens: Receipt Cheque Withdraws / سحوبات الشيكات المستلمة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ChequeWithdrawDate datetime, ChequeWithdrawStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int, CashierID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## CashReceiptCheques  (rows in demo: 0, MasterTableFlag)
Screens: Receipt Cheques / استلام الشيكات
Columns: ID int NOT NULL, CompanyID int, BankNameID int, ChequeNumber int, TransDate datetime, DueDate datetime, ChequeStatusID varchar(50), ReceivedAccountTypeID varchar(50), ReceivedAccountID int, ReceivedAccountCode varchar(50), DepositedAccountTypeID varchar(50), DepositedAccountID int, DepositedAccountCode varchar(50), ForwardedAccountTypeID varchar(50), ForwardedAccountID int, ForwardedAccountCode varchar(50), CurrencyID varchar(4), Amount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), CashierID int, ReceivedByEmpID int, ReceivedDate datetime, CustodyByEmpID int, CustodyDate datetime, AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), TransCompanyID int, ReferenceJournalID int, ReferenceJournalTransID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceTransTableName varchar(250), ReferenceTransTableRecordID int, ReceiptChequeIDPrevious int, ReceiptChequeIDReplaced int, ReferenceTableNameUpdated varchar(250), ReferenceTableRecordIDUpdated int, ReferenceJournalIDRejected int, ReferenceJournalTransIDRejected int, ReferenceJournalIDWithdrawn int, ReferenceJournalTransIDWithdrawn int, ReferenceJournalIDDeposited int, ReferenceJournalTransIDDeposited int, ReferenceJournalIDForwarded int, ReferenceJournalTransIDForwarded int, ReferenceReceiptMethodID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## CashReceiptChequesBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cash Receipt Cheques Balance Rpt / متطلبات ارصدة الشيكات المستلمة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, BankNameID int, BankNameEn varchar(250), BankNameAr varchar(250), ChequeStatusID varchar(50), ChequeStatusDescriptionEn varchar(250), ChequeStatusDescriptionAr varchar(250), ReceiptChequeID int, ReceiptChequeNumber int, AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr varchar(250), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr varchar(250), CreatedUser int, CreatedDate datetime

## CashReceiptChequesBalanceTemp  (rows in demo: 0)
Screens: Receipt Cheques Balance / رصيد الشيكات المستلمة
Columns: ID int NOT NULL, CompanyID int, RptID int, BankNameID int, BankNameEn varchar(250), BankNameAr nvarchar(500), ReceiptChequeID int, ReceiptChequeNumber int, ChequeStatusID varchar(50), ChequeStatusDescriptionEn nvarchar(500), ChequeStatusDescriptionAr nvarchar(500), ReferenceAccountTypeID varchar(50), ReferenceAccountTypeDescriptionEn varchar(250), ReferenceAccountTypeDescriptionAr nvarchar(500), ReferenceAccountID int, ReferenceAccountDescriptionEn varchar(250), ReferenceAccountDescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr nvarchar(500), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr nvarchar(500), LedgerAccountID int, LedgerAccountDescriptionEn varchar(250), LedgerAccountDescriptionAr nvarchar(500), TransDate datetime, DueDate datetime, CashierID int, CashierCode varchar(50), CashierDescriptionEn varchar(250), CashierDescriptionAr nvarchar(500), JournalStatusID varchar(50), JournalStatusDescriptionEn varchar(50), JournalStatusDescriptionAr nvarchar(100), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), Temp bit
Links: RptID -> CashReceiptChequesBalanceRpt.ID

## CashReceiptChequesStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cash Receipt Cheques Statement Rpt / متطلبات كشف الشيكات المستلمة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, BankNameID int, BankNameEn varchar(250), BankNameAr varchar(250), ChequeStatusID varchar(50), ChequeStatusDescriptionEn varchar(250), ChequeStatusDescriptionAr varchar(250), ReceiptChequeID int, ReceiptChequeNumber int, AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr varchar(250), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr varchar(250), CreatedUser int, CreatedDate datetime

## CashReceiptChequesStatementTemp  (rows in demo: 0)
Screens: Receipt Cheques Statement / كشف الشيكات المستلمة
Columns: ID int NOT NULL, CompanyID int, RptID int, BankNameID int, BankNameEn varchar(250), BankNameAr nvarchar(500), ReceiptChequeID int, ReceiptChequeNumber int, TransDate datetime, DueDate datetime, ChequeStatusID varchar(50), ChequeStatusDescriptionEn varchar(250), ChequeStatusDescriptionAr nvarchar(500), CurrencyID varchar(4), AccountTypeID varchar(50), AccountTypeDescriptionEn varchar(250), AccountTypeDescriptionAr nvarchar(500), AccountID int, AccountDescriptionEn varchar(250), AccountDescriptionAr nvarchar(500), Amount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), CashierID int, CashierCode varchar(50), CashierDescriptionEn varchar(250), CashierDescriptionAr nvarchar(500), ReceivedByEmpID int, ReceivedByEmployeeDescriptionEn varchar(250), ReceivedByEmployeeDescriptionAr nvarchar(500), ReceivedDate datetime, CustodyByEmpID int, CustodyByEmployeeDescriptionEn varchar(250), CustodyByEmployeeDescriptionAr nvarchar(500), CustodyDate datetime
Links: RptID -> CashReceiptChequesStatementRpt.ID

## CashReceiptMethodCashDiscounts  (rows in demo: 0)
Screens: Cash Discounts / 
Columns: ID int NOT NULL, CompanyID int, ReceiptMethodID int, AllocationTypeID varchar(50), DiscountPercentage decimal(18,6), CustID int, CustGroupID int, ProductTypeID varchar(50), FromDays decimal(18,6), ToDays decimal(18,6)

## CashReceiptMethods  (rows in demo: 13, SetupTableFlag)
Screens: Receipt Methods / طرق الاستلام
Columns: ID int NOT NULL, CompanyID int, Active bit, MethodTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), IntermediateDepositLedgerAccountID int, ShowInCompany varchar(250), ShowInPOS bit, CustGroups varchar(250), Positions varchar(255), Image varbinary, FeesTypeID int, FeesPercentage decimal(18,3), FeesTaxGroupID int, DeductFeesFromAmount bit, DebitAccountTypeID varchar(50), DebitAccountID int, DebitAccountCode varchar(50), CreditAccountTypeID varchar(50), CreditAccountID int, CreditAccountCode varchar(50), AttachmentsAreRequired bit, ApprovalIsRequired bit, Note nvarchar(500)

## CashReceiptOrderRpt  (rows in demo: 0, MasterTableFlag)
Screens: Receipt Orders Prerequsite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ReceiptStatus varchar(250), ReceiptStatusDescriptionEn varchar(250), ReceiptStatusDescriptionAr varchar(250), ReceiptTypes varchar(250), ReceiptTypesDescriptionEn nvarchar(-1), ReceiptTypesDescriptionAr nvarchar(-1), ReceiptMethods varchar(250), ReceiptMethodsDescriptionEn nvarchar(-1), ReceiptMethodsDescriptionAr nvarchar(-1), ReceiptMethodTypes varchar(250), ReceiptMethodTypesDescriptionEn nvarchar(-1), ReceiptMethodTypesDescriptionAr nvarchar(-1), ReceiptAccountTypes varchar(250), ReceiptAccountTypesDescriptionEn nvarchar(-1), ReceiptAccountTypesDescriptionAr nvarchar(-1), ReceiptAccountCodes varchar(-1), CreatedUser int, CreatedDate datetime

## CashReceiptOrderTemp  (rows in demo: 0)
Screens: CashReceiptOrderTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, ReceiptOrderID int, ReceiptCode varchar(50), ReceiptDate datetime, ReceiptAccountTypeID varchar(50), ReceiptAccountID int, ReceiptAccountCode varchar(50), ReceiptAmount decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankNameEn nvarchar(500), BankNameAr nvarchar(500), BankChequeID int, ChequeNumber int, BankChequeDate datetime
Links: RptID -> CashReceiptOrderRpt.ID

## CashReceiptOrderTrans  (rows in demo: 0)
Screens: Receipt Order Trans / 
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, ReceiptOrderID int, FromAccountTypeID varchar(50), FromAccountID int, FromAccountCode varchar(50), FromAccountName nvarchar(510), ProjectID int, FAID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AllowanceTypeID int, FromLedgerAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, Amount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), EmpTransID int, ReferenceDocument varchar(50), ReferenceDate datetime, Note nvarchar(3000)

## CashReceiptOrders  (rows in demo: 0)
Screens: Receipt Order / أمر استلام
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReceiptDate datetime, ReceiptStatusID varchar(50), ReceiptTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountID int, ReceiptAccountCode varchar(50), SplitReceiptAmount bit, FromAccountTypeID varchar(50), FromAccountID int, FromAccountCode varchar(50), AllowanceTypeID int, FromLedgerAccountID int, ProjectID int, FAID int, CurrencyID varchar(4), ReceiptAmount decimal(18,6), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CollectionEmpID int, CollectionPaperID int, MainCurrencyID varchar(4), ExchangeRateManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyReceiptAmountManual decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), CashierID int, CashBookID int, FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, EmpTransID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ReceiptStatusID -> AccountJournalStatus.ID

## CashReceiptRpt  (rows in demo: 0)
Screens: Receipts Prerequsite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ReceiptStatus varchar(250), ReceiptStatusDescriptionEn varchar(250), ReceiptStatusDescriptionAr varchar(250), ReceiptTypes varchar(250), ReceiptTypesDescriptionEn nvarchar(-1), ReceiptTypesDescriptionAr nvarchar(-1), ReceiptMethods varchar(250), ReceiptMethodsDescriptionEn nvarchar(-1), ReceiptMethodsDescriptionAr nvarchar(-1), ReceiptMethodTypes varchar(250), ReceiptMethodTypesDescriptionEn nvarchar(-1), ReceiptMethodTypesDescriptionAr nvarchar(-1), ReceiptAccountTypes varchar(250), ReceiptAccountTypesDescriptionEn nvarchar(-1), ReceiptAccountTypesDescriptionAr nvarchar(-1), ReceiptAccountCodes varchar(-1), FromAccountTypes varchar(250), FromAccountTypesDescriptionEn nvarchar(-1), FromAccountTypesDescriptionAr nvarchar(-1), FromAccountCodes varchar(-1), CollectionPapers varchar(250), CollectionPapersNumber varchar(250), CollectionBooks varchar(250), CollectionBooksNumber varchar(250), PaperFrom int, PaperTo int, Landscape bit

## CashReceiptTemp  (rows in demo: 0)
Screens: Receipts Report / تقرير المقبوضات
Columns: ID int NOT NULL, CompanyID int, RptID int, ReceiptID int, ReceiptCode varchar(50), ReceiptDate datetime, ReceiptMethodID int, ReceiptMethodDescriptionEn varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountID int, ReceiptAccountCode varchar(50), ReceiptAccountDescriptionEn nvarchar(500), ReceiptAccountDescriptionAr nvarchar(500), FromAccountTypeID varchar(50), FromAccountID int, FromAccountCode varchar(50), FromAccountDescriptionEn nvarchar(500), FromAccountDescriptionAr nvarchar(500), CollectionPaperID int, CollectionPaperNumber varchar(250), CollectionBookID int, CollectionBookNumber varchar(250), ReceiptAmount decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankNameEn nvarchar(500), BankNameAr nvarchar(500), BankChequeID int, ChequeNumber int, BankChequeDate datetime
Links: RptID -> CashReceiptRpt.ID

## CashReceiptTypes  (rows in demo: 2, SetupTableFlag)
Screens: Receipt Types / نوع الاستلام
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SequenceID int, ManualSequence bit, PrefixSequence varchar(10), JournalNameID int, SplitReceiptAmount bit, ShowInCompany varchar(250), AssignedToPositions varchar(250), AssignedToUsers varchar(250)

## CashRevokeStatus  (rows in demo: 3, SetupTableFlag)
Screens: Cash Revoke Status / حالة الغاء النقديه
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note text

## CashTransfer  (rows in demo: 0, MasterTableFlag)
Screens: Cash Transfer / تحويل النقد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransferDate date, FromCashierID int, FromCashierCashBalance decimal(18,6), FromCashierChequeBalance decimal(18,6), FromCashierCashBookID int, ToCashierID int, ToCashierCashBalance decimal(18,6), ToCashierChequeBalance decimal(18,6), ToCashierCashBookID int, TransferStatusID varchar(50), CashAmount decimal(18,6), ChequeAmount decimal(18,6), MainCurrencyID varchar(4), LedgerVoucherID varchar(255), CreatedDate datetime, CreatedUser int, PostedDate datetime, PostedUser int, Note nvarchar(500)
Links: FromCashierID -> Cashiers.ID; ToCashierID -> Cashiers.ID

## CashTransferCash  (rows in demo: 0)
Screens: Cash Transfer Cash / 
Columns: ID int NOT NULL, CompanyID int, CashTransferID int, Selected bit, TransCompanyID int, Amount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), TransferAmount decimal(18,6), TransferCurrencyID varchar(4), TransferExchangeRate decimal(18,6), TransferExchangeRateManual decimal(18,6), MainCurrencyTransferAmount decimal(18,6), MainCurrencyDiffTransferAmount decimal(18,6), ReceiptAmount decimal(18,6), ReceiptCurrencyID varchar(4), ReceiptExchangeRate decimal(18,6), ReceiptExchangeRateManual decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), MainCurrencyDiffReceiptAmount decimal(18,6), CashierID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: CashTransferID -> CashTransfer.ID

## CashTransferCheques  (rows in demo: 0)
Screens: Cash Transfer Cheques / 
Columns: ID int NOT NULL, CompanyID int, CashTransferID int, Selected bit, ChequeID int, BankNameID int, ChequeNumber int, TransDate datetime, DueDate datetime, ChequeStatusID varchar(50), ReceivedAccountTypeID varchar(50), ReceivedAccountID int, ReceivedAccountCode varchar(50), CurrencyID varchar(4), Amount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), CashierID int, ReceivedByEmpID int, ReceivedDate datetime, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: ChequeID -> CashReceiptCheques.ID; CashTransferID -> CashTransfer.ID

## CashWriteOffDirectionTypes  (rows in demo: 2, SetupTableFlag)
Screens: WriteOff Direction Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## CashWriteOffTypes  (rows in demo: 1, SetupTableFlag)
Screens: Write Off Types / انواع الاعفاء النقديه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), WriteOffLedgerID int, LimitAmount decimal(18,6), LimitPercentage decimal(18,6)

## CashierBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cashier Balance Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Cashiers varchar(250), CashiersDescriptionEn nvarchar(-1), CashiersDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DimensionFiltration bit, Landscape bit, CreatedUser int, CreatedDate datetime

## CashierBalanceTemp  (rows in demo: 0)
Screens: CashierBalanceTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CashierID int, CashierCode varchar(50), CashierDescriptionEn nvarchar(500), CashierDescriptionAr nvarchar(500), Open decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), Difference decimal(18,6), Balance decimal(18,6), BudgetAmount decimal(18,6), Temp bit
Links: RptID -> CashierBalanceRpt.ID

## CashierDailySummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cashier Daily Summary Prerequisite / متطلبات موجز يومي لأمين الصندوق
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Cashiers varchar(250), CashiersDescriptionEn nvarchar(-1), CashiersDescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime

## CashierDailySummaryTemp  (rows in demo: 0)
Screens: CashierDailySummaryTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VoucherDate datetime, MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), AccountID int, OpeningBalance decimal(18,6)
Links: RptID -> CashierDailySummaryRpt.ID

## CashierPositions  (rows in demo: 0, MasterTableFlag)
Screens: Casheir Positions / وظيفة الكاشير
Columns: ID int NOT NULL, CompanyID int NOT NULL, CashierID int, PositionID int, CashierFlag bit
Links: CashierID -> Cashiers.ID; PositionID -> HrOrgPositions.ID

## CashierStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Cashier Statement Rpt / متطلبات كشف الصندوق
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Cashiers varchar(250), CashiersDescriptionEn nvarchar(-1), CashiersDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), Opening bit, DebitTransaction bit, CreditTransaction bit, DebitBalance bit, CreditBalance bit, ExcludeZeroBalance bit, ExcludeReversed bit, DimensionFiltration bit, Landscape bit, CreatedUser int, CreatedDate datetime

## CashierStatementTemp  (rows in demo: 0)
Screens: CashierStatementTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, AccountJournalTransID int, VoucherID varchar(50), VoucherDate datetime, JournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CashierID int, CashierCode varchar(50), CashierDescriptionEn nvarchar(500), CashierDescriptionAr nvarchar(500), LedgerID int, Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), ReportCurrencyID varchar(4), ReportExchangeRate decimal(18,6), ReportCurrencyDebit decimal(18,6), ReportCurrencyCredit decimal(18,6), Temp bit
Links: RptID -> CashierStatementRpt.ID

## Cashiers  (rows in demo: 0, MasterTableFlag)
Screens: Cashiers / الكاشيرات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CashierCompanyID int, CurrencyControl bit, CurrencyID varchar(4), UserID int, CashierPassword varchar(50), MangaedByUser int, LedgerAccountID int, BankNameID int, BankAccountNo varchar(50), BankIBAN varchar(100), PositionValidation bit, SiteID int, StoreID int, ClosingBalance decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## CustInvoiceReceipts  (rows in demo: 0)
Screens: Customer Invoice Receipts / إيصالات فواتير العملاء
Columns: ID int NOT NULL, CompanyID int, CustInvoiceID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CurrencyID varchar(4), ReceiptAmount decimal(18,6), DescriptionEn varchar(250), DescriptionAr nvarchar(500), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), Note nvarchar(1000)
Links: CustInvoiceID -> CustInvoices.ID

## CustInvoiceTransPayments  (rows in demo: 0)
Screens: Customer Invoice Trans Payments / دفعات حركات فاتورة العميل
Columns: ID int NOT NULL, CompanyID int, CustInvoiceID int, CustInvoiceTransID int, CustInstallmentTransTypeID int, OrigionalDueDate datetime, OrigionalAmount decimal(18,6), DueDate datetime, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), CreatedUser int NOT NULL, CreatedDate datetime, Note nvarchar(3000)
Links: CustInstallmentTransTypeID -> CustInstallmentTransTypes.ID; CustInvoiceID -> CustInvoices.ID; CustInvoiceTransID -> CustInvoiceTrans.ID

## CustPaymentTrans  (rows in demo: 0)
Screens: Customer Payment Trans / حركات دفع العملاء
Columns: ID int NOT NULL, CompanyID int, CustPaymentID int, CustID int, CustPostingProfileID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentCurrencyID varchar(4), PaymentAmount decimal(18,6), MainCurrencyID varchar(4), PaymentExchangeRateManual decimal(18,6), PaymentExchangeRate decimal(18,6), MainCurrencyPaymentAmountManual decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), BeneficiaryName nvarchar(500), CustBankNameID int, CustBankAccountNo varchar(50), CustBankIBAN varchar(100), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, AutoSettlement bit, EnforceSettlement bit, PaymentFetchingTypeID varchar(50), FetchUntilDate datetime, InvoiceCurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), WriteOffTypeID int, WriteOffLedgerAccountID int, WriteOff decimal(18,6), MainCurrencyDifferentAmount decimal(18,6), InvoicesPaymentExchangeRate decimal(18,6), MainCurrencyInvoicesPaymentAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: PaymentMethodID -> CashPaymentMethods.ID; CustPaymentID -> CustPayments.ID; CustPostingProfileID -> CustPostingProfiles.ID; FeesTypeID -> LedgerFeesTypes.ID

## CustPaymentTransCompanies  (rows in demo: 0)
Screens: Customer Payment Transaction Companies / 
Columns: ID int NOT NULL, CompanyID int, CustPaymentID int, CustPaymentTransID int, TransCompanyID int, CustID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustPostingProfileID int, CurrencyID varchar(4), PaymentAmount decimal(18,6), MainCurrencyID varchar(4), PaymentExchangeRate decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), InvoicesPaymentExchangeRate decimal(18,6), MainCurrencyInvoicesPaymentAmount decimal(18,6), MainCurrencyDifferentExchangeRateAmount decimal(18,6), AccountJournalTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: CustPaymentID -> CustPayments.ID; CustPaymentTransID -> CustPaymentTrans.ID; CustPostingProfileID -> CustPostingProfiles.ID

## CustPaymentTransDetails  (rows in demo: 0)
Screens: Customer Payment Transaction Details / تفاصيل الحركات لمدفوعات العملاء
Columns: ID int NOT NULL, CompanyID int, Checked bit, CustPaymentID int, CustPaymentTransID int, CustID int, CustPostingProfileID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceAccountJournalTransID int, ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceInvoiceNo varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), RemainingInDueDate decimal(18,6), PaymentAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), IsSettled bit, ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: CurrencyID -> Currencies.ID; CustPaymentID -> CustPayments.ID; CustPaymentTransID -> CustPaymentTrans.ID; CustPostingProfileID -> CustPostingProfiles.ID

## CustPayments  (rows in demo: 0)
Screens: Customer Payment / مدفوعات العملاء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PaymentDate datetime, PaymentStatusID varchar(50), PaymentTypeID int, CustID int, CustPostingProfileID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentCurrencyID varchar(4), PaymentAmount decimal(18,6), MainCurrencyID varchar(4), PaymentExchangeRateManual decimal(18,6), PaymentExchangeRate decimal(18,6), MainCurrencyPaymentAmountManual decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), BeneficiaryName nvarchar(500), CustBankNameID int, CustBankAccountNo varchar(50), CustBankIBAN varchar(100), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, CashierID int, CashBookID int, AutoSettlement bit, EnforceSettlement bit, PaymentFetchingTypeID varchar(50), FetchUntilDate datetime, InvoiceCurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), WriteOffTypeID int, WriteOffLedgerAccountID int, WriteOff decimal(18,6), MainCurrencyDifferentAmount decimal(18,6), InvoicesPaymentExchangeRate decimal(18,6), MainCurrencyInvoicesPaymentAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## CustReceiptFetchingTypes  (rows in demo: 3, SetupTableFlag)
Screens: Customer Receipt Fetching Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## CustReceiptMultiCust  (rows in demo: 0)
Screens: Customer Receipt Multi / استلام متعدد من عميل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReceiptDate datetime, ReceiptStatusID varchar(50), ReceiptTypeID int, CustID int, CustPostingProfileID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AutoSettlement bit, EnforceSettlement bit, ReceiptFetchingTypeID varchar(50), FetchUntilDate datetime, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CollectionEmpID int, CollectionPaperID int, CashierID int, CashBookID int, CurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), WriteOff decimal(18,6), Remaining decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), MainCurrencyID varchar(4), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), CustExchangeRate decimal(18,6), MainCurrencyCustAmount decimal(18,6), MainCurrencyCustSettled decimal(18,6), MainCurrencyCustWriteOff decimal(18,6), MainCurrencyCustRemaining decimal(18,6), MainCurrencyTaxAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, RestrictParentCustomerReceipt bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: CollectionPaperID -> CashCollectionBookPapers.ID; ReceiptFetchingTypeID -> CustReceiptFetchingTypes.ID; FeesTypeID -> LedgerFeesTypes.ID

## CustReceiptMultiCustTrans  (rows in demo: 0)
Screens: Customer Receipt Multi Customer Transaction / استلام العميل - متعدد حركات العملاء
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, CustReceiptMultiCustID int, CustID int, CustPostingProfileID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), WriteOff decimal(18,6), CurrencyID varchar(4), FetchUntilDate datetime, ReceiptFetchingTypeID varchar(50), AutoSettlement bit, CustExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyCustAmount decimal(18,6), MainCurrencyCustSettled decimal(18,6), MainCurrencyCustRemaining decimal(18,6), MainCurrencyCustWriteOff decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: ReceiptFetchingTypeID -> CustReceiptFetchingTypes.ID; CustReceiptMultiCustID -> CustReceiptMultiCust.ID; ID -> CustReceiptMultiCustTrans.ID

## CustReceiptMultiCustTransDetails  (rows in demo: 0)
Screens: Customer Receipt Multi Customer Trans Details / تفاصيل حركات استلام العميل-متعدد العملاء
Columns: ID int NOT NULL, CompanyID int, Checked bit, CustReceiptMultiCustID int, CustReceiptMultiCustTransID int, CustID int, CustPostingProfileID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountJournalTransID int, ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), RemainingInDueDate decimal(18,6), ReceiptAmount decimal(18,6), WriteOffDirectionTypeID varchar(50), WriteOffTypeID int, WriteOffAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), MainCurrencyWriteOffAmount decimal(18,6), IsSettled bit, ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ReferenceRecordTypeID -> AccountJournalReferenceTypes.ID; AccountJournalTransID -> AccountJournalTrans.ID; CustPostingProfileID -> CustPostingProfiles.ID; CustReceiptMultiCustTransID -> CustReceiptMultiCustTrans.ID

## CustReceiptRevokes  (rows in demo: 0)
Screens: Customer Receipt Revokes / الغاء استلام العملاء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RevokeDate datetime, CustID int, CustReceiptID int, MultiCustReceiptID int, RevokeReason varchar(250), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), RevokeStatusID varchar(50), ledgerVoucherID varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: RevokeStatusID -> CashRevokeStatus.ID; MultiCustReceiptID -> CustReceiptMultiCust.ID; CustReceiptID -> CustReceipts.ID

## CustReceiptStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Customer Receipt Statements / كشف استلام العملاء
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustID int, HaveRemaining bit, CreatedUser int, CreatedDate datetime

## CustReceiptStatementTemp  (rows in demo: 0)
Screens: CustReceiptStatementTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CustID int, CustCode varchar(50), CustName nvarchar(500), CustReceiptID int, CustReceiptTransID int, CustReceiptDate date, ReceiptAmount decimal(18,6), SetteledAmount decimal(18,6), RemainingAmount decimal(18,6), AccountJournalTransID int
Links: RptID -> CustReceiptStatementRpt.ID

## CustReceiptStatus  (rows in demo: 9, SetupTableFlag)
Screens: Customers Receipt Status / حالة استلامات العملاء
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note text

## CustReceiptTrans  (rows in demo: 0)
Screens: Customers Receipt Trans / حركات استلامات العملاء
Columns: ID int NOT NULL, CompanyID int, CustReceiptID int, CustID int, CustPostingProfileID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReceiptCurrencyID varchar(4), ReceiptAmount decimal(18,6), MainCurrencyID varchar(4), ReceiptExchangeRateManual decimal(18,6), ReceiptExchangeRate decimal(18,6), MainCurrencyReceiptAmountManual decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CollectionEmpID int, CollectionPaperID int, AutoSettlement bit, EnforceSettlement bit, ReceiptFetchingTypeID varchar(50), FetchUntilDate datetime, InvoiceCurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), WriteOffTypeID int, WriteOffLedgerAccountID int, WriteOff decimal(18,6), MainCurrencyDifferentAmount decimal(18,6), InvoicesReceiptExchangeRate decimal(18,6), MainCurrencyInvoicesReceiptAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: ReceiptBankNameID -> BankNames.ID; CustPostingProfileID -> CustPostingProfiles.ID; ReceiptFetchingTypeID -> CustReceiptFetchingTypes.ID; CustReceiptID -> CustReceipts.ID; FeesTypeID -> LedgerFeesTypes.ID

## CustReceiptTransDetails  (rows in demo: 0)
Screens: Customer Receipt Transaction Details / تفاصيل حركات الاستلام للعملاء
Columns: ID int NOT NULL, CompanyID int, Checked bit, CustReceiptID int, CustReceiptTransID int, CustID int, ReferenceAccountJournalTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, CustPostingProfileID int, CurrencyID varchar(4), ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), RemainingInDueDate decimal(18,6), ReceiptAmount decimal(18,6), WriteOffDirectionTypeID varchar(50), WriteOffTypeID int, WriteOffAmount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), MainCurrencyWriteOffAmount decimal(18,6), IsSettled bit, ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ReferenceRecordTypeID -> AccountJournalReferenceTypes.ID; ReferenceAccountJournalTransID -> AccountJournalTrans.ID; WriteOffDirectionTypeID -> CashWriteOffDirectionTypes.ID; WriteOffTypeID -> CashWriteOffTypes.ID; CustPostingProfileID -> CustPostingProfiles.ID; CustReceiptID -> CustReceipts.ID; CustReceiptTransID -> CustReceiptTrans.ID; CustPostingProfileID -> CustPostingProfiles.ID

## CustReceipts  (rows in demo: 0)
Screens: Customer Receipt / مقبوضات العملاء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReceiptDate datetime, ReceiptStatusID varchar(50), ReceiptTypeID int, CustID int, CustPostingProfileID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReceiptCurrencyID varchar(4), ReceiptAmount decimal(18,6), MainCurrencyID varchar(4), ReceiptExchangeRateManual decimal(18,6), ReceiptExchangeRate decimal(18,6), MainCurrencyReceiptAmountManual decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CollectionEmpID int, CollectionPaperID int, CashierID int, CashBookID int, AutoSettlement bit, EnforceSettlement bit, ReceiptFetchingTypeID varchar(50), FetchUntilDate datetime, InvoiceCurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), WriteOffTypeID int, WriteOffLedgerAccountID int, WriteOff decimal(18,6), MainCurrencyDifferentAmount decimal(18,6), InvoicesReceiptExchangeRate decimal(18,6), MainCurrencyInvoicesReceiptAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, ServiceOrderID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ReceiptFetchingTypeID -> CustReceiptFetchingTypes.ID

## VendInvoicePayments  (rows in demo: 0)
Screens: Vendor Invoice Payments / مدفوعات فواتير البائعين
Columns: ID int NOT NULL, CompanyID int, VendInvoiceID int, PaymentTypeID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), BankChequeID int, BankChequeDate datetime, BeneficiaryName nvarchar(500), BankChequeLedgerAccountID int, CurrencyID varchar(4), PaymentAmount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), Note nvarchar(1000)

## VendPaymentFetchingTypes  (rows in demo: 3, SetupTableFlag)
Screens: Vendor Payment Fetching Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## VendPaymentLogs  (rows in demo: 0)
Screens: Vendor Payment Logs / 
Columns: ID int NOT NULL, CompanyID int, VendPaymentID int, ErrorMessage varchar(500), CreatedUser int, CreatedDate datetime

## VendPaymentMultiVend  (rows in demo: 0)
Screens: Vendor Payment Multi / دفع متعدد من مورد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PaymentDate datetime, PaymentStatusID varchar(50), PaymentTypeID int, VendID int, VendPostingProfileID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AutoSettlement bit, EnforceSettlement bit, PaymentFetchingTypeID varchar(50), FetchUntilDate datetime, BeneficiaryName nvarchar(500), VendBankNameID int, VendBankAccountNo varchar(50), VendBankIBAN varchar(100), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, CashierID int, CashBookID int, CurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), WriteOff decimal(18,6), Remaining decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), MainCurrencyID varchar(4), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), VendExchangeRate decimal(18,6), MainCurrencyVendAmount decimal(18,6), MainCurrencyVendSettled decimal(18,6), MainCurrencyVendWriteOff decimal(18,6), MainCurrencyVendRemaining decimal(18,6), MainCurrencyTaxAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, RestrictParentVendorPayment bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: FeesTypeID -> LedgerFeesTypes.ID; PaymentFetchingTypeID -> VendPaymentFetchingTypes.ID

## VendPaymentMultiVendTrans  (rows in demo: 0)
Screens: Vendor Payment Multi Vendor Trans / حركات دفع المورد-متعدد الموردين
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, VendPaymentMultiVendID int, VendID int, VendPostingProfileID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), FetchUntilDate datetime, PaymentFetchingTypeID varchar(50), AutoSettlement bit, VendExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyVendAmount decimal(18,6), MainCurrencyVendSettled decimal(18,6), MainCurrencyVendRemaining decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: PaymentFetchingTypeID -> VendPaymentFetchingTypes.ID; VendPaymentMultiVendID -> VendPaymentMultiVend.ID

## VendPaymentMultiVendTransDetails  (rows in demo: 0)
Screens: Vendor Payment Multi Vendor Trans Details / تفاصيل حركات دفع المورد-متعدد الموردين
Columns: ID int NOT NULL, CompanyID int, Checked bit, VendPaymentMultiVendID int, VendPaymentMultiVendTransID int, VendID int, VendPostingProfileID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountJournalTransID int, ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceInvoiceNo varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), RemainingInDueDate decimal(18,6), PaymentAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), IsSettled bit, ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ReferenceRecordTypeID -> AccountJournalReferenceTypes.ID; AccountJournalTransID -> AccountJournalTrans.ID; VendPaymentMultiVendID -> VendPaymentMultiVend.ID; VendPaymentMultiVendTransID -> VendPaymentMultiVendTrans.ID; VendPostingProfileID -> VendPostingProfiles.ID

## VendPaymentRevokes  (rows in demo: 0)
Screens: Vendor Payment Revokes / الغاء مدفوعات الموردين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RevokeDate datetime, RevokeStatusID varchar(50), VendID int, VendPaymentID int, RevokeReason varchar(250), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: RevokeStatusID -> CashRevokeStatus.ID; VendPaymentID -> VendPayments.ID; VendID -> VendTable.ID

## VendPaymentStatus  (rows in demo: 10, SetupTableFlag)
Screens: Vendors Payment Status / حالة دفعات الموردين
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## VendPaymentTrans  (rows in demo: 0)
Screens: Payments Trans / حركات المدفوعات; Vendors Payment Trans / حركات دفعات الموردين
Columns: ID int NOT NULL, CompanyID int, VendPaymentID int, VendID int, VendPostingProfileID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentCurrencyID varchar(4), PaymentAmount decimal(18,6), MainCurrencyID varchar(4), PaymentExchangeRateManual decimal(18,6), PaymentExchangeRate decimal(18,6), MainCurrencyPaymentAmountManual decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), BeneficiaryName nvarchar(500), VendBankNameID int, VendBankAccountNo varchar(50), VendBankIBAN varchar(100), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, ForwardReceiptChequeID int, AutoSettlement bit, EnforceSettlement bit, PaymentFetchingTypeID varchar(50), FetchUntilDate datetime, InvoiceCurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), WriteOffTypeID int, WriteOffLedgerAccountID int, WriteOff decimal(18,6), MainCurrencyDifferentAmount decimal(18,6), InvoicesPaymentExchangeRate decimal(18,6), MainCurrencyInvoicesPaymentAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: PaymentMethodID -> CashPaymentMethods.ID; ForwardReceiptChequeID -> CashReceiptCheques.ID; FeesTypeID -> LedgerFeesTypes.ID; VendPaymentID -> VendPayments.ID; VendPostingProfileID -> VendPostingProfiles.ID

## VendPaymentTransCompanies  (rows in demo: 0)
Screens: Vendor Payment Transaction Companies / 
Columns: ID int NOT NULL, CompanyID int, VendPaymentID int, VendPaymentTransID int, TransCompanyID int, VendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendPostingProfileID int, CurrencyID varchar(4), PaymentAmount decimal(18,6), MainCurrencyID varchar(4), PaymentExchangeRate decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), InvoicesPaymentExchangeRate decimal(18,6), MainCurrencyInvoicesPaymentAmount decimal(18,6), MainCurrencyDifferentExchangeRateAmount decimal(18,6), AccountJournalTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: VendPaymentID -> VendPayments.ID; VendPaymentTransID -> VendPaymentTrans.ID; VendPostingProfileID -> VendPostingProfiles.ID

## VendPaymentTransDetails  (rows in demo: 0)
Screens: Vendors Payment Trans Details / الحركات المفصلة لدفع الموردين; Purchase Related Payments / الدفعات المتعلقة بالشراء
Columns: ID int NOT NULL, CompanyID int, Checked bit, VendPaymentID int, VendPaymentTransID int, VendID int, VendPostingProfileID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceAccountJournalTransID int, ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceInvoiceNo varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), RemainingInDueDate decimal(18,6), PaymentAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), IsSettled bit, ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: CurrencyID -> Currencies.ID; VendPaymentID -> VendPayments.ID; VendPaymentTransID -> VendPaymentTrans.ID; VendPostingProfileID -> VendPostingProfiles.ID

## VendPayments  (rows in demo: 0)
Screens: Payments / الموردين; Vendor Payments / دفعات الموردون
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PaymentDate datetime, PaymentStatusID varchar(50), PaymentTypeID int, VendID int, VendPostingProfileID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentCurrencyID varchar(4), PaymentAmount decimal(18,6), MainCurrencyID varchar(4), PaymentExchangeRateManual decimal(18,6), PaymentExchangeRate decimal(18,6), MainCurrencyPaymentAmountManual decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), BeneficiaryName nvarchar(500), VendBankNameID int, VendBankAccountNo varchar(50), VendBankIBAN varchar(100), BankChequeLedgerAccountID int, BankChequeID int, BankChequeDate datetime, ForwardReceiptChequeID int, CashierID int, CashBookID int, AutoSettlement bit, EnforceSettlement bit, PaymentFetchingTypeID varchar(50), FetchUntilDate datetime, InvoiceCurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), WriteOffTypeID int, WriteOffLedgerAccountID int, WriteOff decimal(18,6), MainCurrencyDifferentAmount decimal(18,6), InvoicesPaymentExchangeRate decimal(18,6), MainCurrencyInvoicesPaymentAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: VendID -> VendTable.ID; ForwardReceiptChequeID -> CashReceiptCheques.ID; PaymentFetchingTypeID -> VendPaymentFetchingTypes.ID; PaymentStatusID -> VendPaymentStatus.ID

## VendPaymentsStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Vendor Payment Statement / بيان مدفوعات الموردين
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, VendGroups varchar(250), VendGroupsDescriptionEn nvarchar(-1), VendGroupsDescriptionAr nvarchar(-1), ParentVendors varchar(250), ParentVendorsDescriptionEn nvarchar(-1), ParentVendorsDescriptionAr nvarchar(-1), Vendors varchar(250), VendorsDescriptionEn nvarchar(-1), VendorsDescriptionAr nvarchar(-1), VendPostingProfiles varchar(250), VendPostingProfilesDescriptionEn nvarchar(-1), VendPostingProfilesDescriptionAr nvarchar(-1), AccountStatus varchar(250), AccountStatusDescriptionEn nvarchar(-1), AccountStatusDescriptionAr nvarchar(-1), JournalStatus varchar(250), JournalStatusDescriptionEn nvarchar(-1), JournalStatusDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ReportCurrencyID varchar(4), ReportCurrencyDescriptionEn nvarchar(500), ReportCurrencyDescriptionAr nvarchar(500), InterCompanyTrans bit, InternalVoucher bit, Opening bit, TotalOfSubVendors bit, ShowVendorGroups bit, ShowParentVendor bit, Landscape bit, CreatedUser int, CreatedDate datetime

## VendPaymentsStatementTemp  (rows in demo: 0)
Screens: VendPaymentsStatementTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VoucherID varchar(50), ParentVendID int, ParentVendCode varchar(50), ParentVendDescriptionEn nvarchar(500), ParentVendDescriptionAr nvarchar(500), VendID int, VendCode varchar(50), VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), PaymentAccountJournalTransID int, AccountJournalTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendPostingProfileID int, VendPostingProfileDescriptionAr nvarchar(500), VendPostingProfileDescriptionEn nvarchar(500), LedgerID int, PaymentDate datetime, InvoiceDate datetime, PaymentAmount decimal(18,6), PaymentSettled decimal(18,6), PaymentRemaining decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyPaymentAmount decimal(18,6), MainCurrencyPaymentSettled decimal(18,6), MainCurrencyPaymentRemaining decimal(18,6), InvoiceAmount decimal(18,6), InvoiceSettled decimal(18,6), InvoiceRemaining decimal(18,6), MainCurrencyInvoiceAmount decimal(18,6), MainCurrencyInvoiceSettled decimal(18,6), MainCurrencyInvoiceRemaining decimal(18,6), ReferenceTypeID varchar(50), ReferenceRecordID int, ReferenceCode varchar(50), Temp bit
Links: RptID -> VendPaymentsStatementRpt.ID

## VendReceiptStatus  (rows in demo: 10, SetupTableFlag)
Screens: Vendor Receipt Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## VendReceiptTrans  (rows in demo: 0)
Screens: Vendor Receipts Transaction / حركات استلام المورد
Columns: ID int NOT NULL, CompanyID int, VendReceiptID int, VendID int, VendPostingProfileID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReceiptCurrencyID varchar(4), ReceiptAmount decimal(18,6), MainCurrencyID varchar(4), ReceiptExchangeRateManual decimal(18,6), ReceiptExchangeRate decimal(18,6), MainCurrencyReceiptAmountManual decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CollectionEmpID int, CollectionPaperID int, AutoSettlement bit, EnforceSettlement bit, ReceiptFetchingTypeID varchar(50), FetchUntilDate datetime, InvoiceCurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), WriteOffTypeID int, WriteOffLedgerAccountID int, WriteOff decimal(18,6), MainCurrencyDifferentAmount decimal(18,6), InvoicesReceiptExchangeRate decimal(18,6), MainCurrencyInvoicesReceiptAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: ReceiptBankNameID -> BankNames.ID; FeesTypeID -> LedgerFeesTypes.ID; VendPostingProfileID -> VendPostingProfiles.ID; VendReceiptID -> VendReceipts.ID

## VendReceiptTransCompanies  (rows in demo: 0)
Screens: Vendor Receipt Trans Companies / 
Columns: ID int NOT NULL, CompanyID int, VendReceiptID int, VendReceiptTransID int, TransCompanyID int, VendID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendPostingProfileID int, CurrencyID varchar(4), ReceiptAmount decimal(18,6), MainCurrencyID varchar(4), ReceiptExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), InvoicesReceiptExchangeRate decimal(18,6), MainCurrencyInvoicesReceiptAmount decimal(18,6), MainCurrencyDifferentExchangeRateAmount decimal(18,6), AccountJournalTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: VendPostingProfileID -> VendPostingProfiles.ID; VendReceiptID -> VendReceipts.ID; VendReceiptTransID -> VendReceiptTrans.ID

## VendReceiptTransDetails  (rows in demo: 0)
Screens: Vendor Receipts Transaction Details / تفاصيل حركات استلام المورد
Columns: ID int NOT NULL, CompanyID int, Checked bit, VendReceiptID int, VendReceiptTransID int, VendID int, ReferenceAccountJournalTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceRecordTypeID varchar(50), ReferenceRecordTableName varchar(250), ReferenceRecordTableRecordID int, ReferenceRecordCode varchar(50), ReferenceRecordDate datetime, ReferenceRecordDueDate datetime, VendPostingProfileID int, CurrencyID varchar(4), ReferenceRecordAmount decimal(18,6), ReferenceRecordSettled decimal(18,6), ReferenceRecordRemaining decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), RemainingInDueDate decimal(18,6), ReceiptAmount decimal(18,6), WriteOffDirectionTypeID varchar(50), WriteOffTypeID int, WriteOffAmount decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyReferenceRecordAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), MainCurrencyWriteOffAmount decimal(18,6), IsSettled bit, ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ReferenceRecordTypeID -> AccountJournalReferenceTypes.ID; ReferenceAccountJournalTransID -> AccountJournalTrans.ID; WriteOffDirectionTypeID -> CashWriteOffDirectionTypes.ID; WriteOffTypeID -> CashWriteOffTypes.ID; VendPostingProfileID -> VendPostingProfiles.ID; VendReceiptID -> VendReceipts.ID; VendReceiptTransID -> VendReceiptTrans.ID; VendPostingProfileID -> VendPostingProfiles.ID

## VendReceipts  (rows in demo: 0)
Screens: Vendor Receipt / استلام المورد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReceiptDate datetime, ReceiptStatusID varchar(50), ReceiptTypeID int, VendID int, VendPostingProfileID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReceiptCurrencyID varchar(4), ReceiptAmount decimal(18,6), MainCurrencyID varchar(4), ReceiptExchangeRateManual decimal(18,6), ReceiptExchangeRate decimal(18,6), MainCurrencyReceiptAmountManual decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), InclusiveTax bit, TaxGroupID int, TaxAmount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CollectionEmpID int, CollectionPaperID int, CashierID int, CashBookID int, AutoSettlement bit, EnforceSettlement bit, ReceiptFetchingTypeID varchar(50), FetchUntilDate datetime, InvoiceCurrencyID varchar(4), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), ExchangeRateManual decimal(18,6), MainCurrencyAmountManual decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), WriteOffTypeID int, WriteOffLedgerAccountID int, WriteOff decimal(18,6), MainCurrencyDifferentAmount decimal(18,6), InvoicesReceiptExchangeRate decimal(18,6), MainCurrencyInvoicesReceiptAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## Procedures
B2BPayment_CreateAutomatic
B2BPayment_PostAutomatic
BankBalanceRpt_Create
BankChequeBookDetailDeactivate_Clear
BankChequeBookDetailDeactivate_Create
BankChequeBookDetailDeactivate_Delete
BankChequeBookDetailDeactivate_Fetch
BankChequeBookDetailDeactivate_FinalApprove
BankChequeBookDetailDeactivate_FirstApprove
BankChequeBookDetailDeactivate_Reject
BankChequeBookDetailDeactivate_SelectAll
BankChequeBookDetailDeactivate_Validate
BankChequeBookDetailTransactions_Create
BankChequeBookDetailTransactions_Delete
BankChequeBookDetailTransactions_FinalApprove
BankChequeBookDetailTransactions_FirstApprove
BankChequeBookDetailTransactions_Reject
BankChequeBookDetailTransactions_Validate
BankChequeBookDetailWithdraws_Clear
BankChequeBookDetailWithdraws_Create
BankChequeBookDetailWithdraws_Delete
BankChequeBookDetailWithdraws_Fetch
BankChequeBookDetailWithdraws_FinalApprove
BankChequeBookDetailWithdraws_FirstApprove
BankChequeBookDetailWithdraws_Reject
BankChequeBookDetailWithdraws_Validate
BankChequeBookDetailsBalanceRpt_Create
BankChequeBookDetailsStatementRpt_Create
BankChequeBookDetails_Issue
BankChequeBookDetails_RevokeAutomatic
BankChequeBooks_ChequesGenerate
BankChequeBooks_Clear
BankChequeBooks_Create
BankChequeBooks_Delete
BankChequeBooks_FinalApprove
BankChequeBooks_FirstApprove
BankChequeBooks_Reject
BankChequeBooks_Validate
BankDepositReverse_Create
BankDepositReverse_FinalApprove
BankDepositReverse_Reject
BankDepositsCheques_Create
BankDepositsCheques_Create_BackUp
BankDeposits_Clear
BankDeposits_Create
BankDeposits_Create_BACKUP
BankDeposits_FetchCheques
BankDeposits_FetchCheques_BACKUP
BankDeposits_FetchCheques_BACKUP_BACKUP
BankDeposits_FinalApprove
BankDeposits_FinalApprove_BACKUP
BankDeposits_FirstApprove
BankDeposits_FirstApprove_BACKUP
BankDeposits_Reject
BankDeposits_Return
BankFacilities_Close
BankFacilities_Create
BankFacilities_Delete
BankFacilities_FinalApprove
BankFacilities_FirstApprove
BankFacilities_Prepare
BankFacilities_Reject
BankFacilities_Validate
BankFacilityTrans_Create
BankFacilityTrans_Delete
BankFacilityTrans_FinalApprove
BankFacilityTrans_FirstApprove
BankFacilityTrans_Reject
BankFacilityTrans_Validate
BankNames_SwiftCodeBranches
BankReconciliation_Clear
BankReconciliation_Create
BankReconciliation_Create_jotc
BankReconciliation_Delete
BankReconciliation_Fetch
BankReconciliation_FinalApprove
BankReconciliation_FirstApprove
BankReconciliation_Reject
BankReconciliation_Validate
BankStatementRpt_Create
BankTable_Create
BankTable_Delete
BankTable_FinalApprove
BankTable_FirstApprove
BankTable_Validate
CashAccountBalanceAnalysisRpt_Create
CashBook_Create
CashBooks_Close
CashBooks_Delete
CashBooks_FinalApproval
CashBooks_FirstApproval
CashBooks_Open
CashBooks_Reject
CashBooks_Return
CashBooks_ReturnBeginStep
CashBooks_ReturnLastStep
CashBooks_Revoke
CashBooks_Validate
CashBooks_Verify
CashBooks_Verify_old
CashCollectionBookPapersBalanceRpt_Create
CashCollectionBookPapersStatementRpt_Create
CashCollectionBookPapers_DeActivate
CashCollectionBookPapers_Issue
CashCollectionBookPapers_RevokeAutomatic
CashCollectionBooks_Clear
CashCollectionBooks_Create
CashCollectionBooks_Delete
CashCollectionBooks_FinalApprove
CashCollectionBooks_FirstApprove
CashCollectionBooks_PapersGenerate
CashCollectionBooks_Reject
CashCollectionBooks_Validate
CashCustodyAdjustment_Approve
CashCustodyAdjustment_Create
CashCustodyAdjustment_CreateVoucher
CashCustodyAdjustment_Create_Backup
CashCustodyAdjustment_Delete
CashCustodyAdjustment_FinalApproval
CashCustodyAdjustment_FinalApproval_Backup
CashCustodyAdjustment_FirstApprove
CashCustodyAdjustment_Reject
CashCustodyAdjustment_Return
CashCustodyAdjustment_Validate
CashCustodyBalanceRpt_Create
CashCustodyBalanceRpt_Create_Backup
CashCustodyOpening_Create
CashCustodyOpening_Delete
CashCustodyOpening_FinalApproval
CashCustodyOpening_FirstApprove
CashCustodyOpening_Reject
CashCustodyOpening_Validate
CashCustodyStatementRpt_Create
CashCustodyTable_Create
CashCustodyTable_Delete
CashCustodyTable_FinalApproval
CashCustodyTable_FirstApprove
CashCustodyTable_PaymentAutomatic
CashCustodyTable_ReceiptAutomatic
CashCustodyTable_Reject
CashCustodyTable_Return
CashCustodyTable_ReturnBeginStep
CashCustodyTable_ReturnLastStep
CashCustodyTable_RevokePaymentAutomatic
CashCustodyTable_RevokeReceiptAutomatic
CashCustodyTable_Validate
CashExpenseClaimTrans_Create
CashExpenseClaimTrans_Create_Backup
CashExpenseClaimTrans_Validate
CashExpenseClaim_Create
CashExpenseClaim_CreateVoucher
CashExpenseClaim_CreateVoucher_Backup
CashExpenseClaim_CreateVoucher_Old
CashExpenseClaim_Delete
CashExpenseClaim_FinalApprove
CashExpenseClaim_FinalApprove_Backup
CashExpenseClaim_FirstApprove
CashExpenseClaim_Reject
CashExpenseClaim_Return
CashExpenseClaim_ReturnBeginStep
CashExpenseClaim_ReturnLastStep
CashExpenseClaim_Revoke
CashExpenseClaim_Validate
CashExpenseClaim_Validate_Backup
CashExpenseClaimsStatementRpt_Create
CashFlowForcast_CurrentYear
CashFlowStatementRpt_Create
CashGuaranteeDocumentEncash_Create
CashGuaranteeDocumentEncash_FinalApprove
CashGuaranteeDocumentEncash_FirstApprove
CashGuaranteeDocumentEncash_Reject
CashGuaranteeDocumentEncash_Validate
CashGuaranteeDocuments_Create
CashGuaranteeDocuments_FinalApprove
CashGuaranteeDocuments_FirstApprove
CashGuaranteeDocuments_Reject
CashGuaranteeDocuments_Validate
CashPaymentOrderRpt_Create
CashPaymentOrderTrans_Create
CashPaymentOrderTrans_CreateAutomatic
CashPaymentOrderTrans_Create_Backup
CashPaymentOrders_Create
CashPaymentOrders_CreateAutomatic
CashPaymentOrders_CreateAutomatic_Backup
CashPaymentOrders_CreateVoucher
CashPaymentOrders_CreateVoucher_Backup
CashPaymentOrders_CreateVoucher_OLD
CashPaymentOrders_Delete
CashPaymentOrders_FinalApprove
CashPaymentOrders_FirstApprove
CashPaymentOrders_Post
CashPaymentOrders_Post_Backup
CashPaymentOrders_Reject
CashPaymentOrders_Return
CashPaymentOrders_ReturnBeginStep
CashPaymentOrders_ReturnLastStep
CashPaymentOrders_Revoke
CashPaymentOrders_Revoke_Old
CashPaymentOrders_TotalPayment
CashPaymentOrders_Validate
CashPaymentOrders_Validate_Backup
CashPaymentRequestTrans_Create
CashPaymentRequests_Create
CashPaymentRequests_Delete
CashPaymentRequests_FinalApprove
CashPaymentRequests_FirstApprove
CashPaymentRequests_Reject
CashPaymentRequests_ReturnBeginStep
CashPaymentRequests_Revoke
CashPaymentRequests_Validate
CashPaymentRpt_Create
CashPaymentRpt_Create_Backup
CashPaymentTerms_PaymentMethodValidation
CashReceiptChequeTransaction_Create
CashReceiptChequeTransaction_Delete
CashReceiptChequeTransaction_FinalApprove
CashReceiptChequeTransaction_FirstApprove
CashReceiptChequeTransaction_Reject
CashReceiptChequeTransaction_Validate
CashReceiptChequeWithdrawDetails_Create
CashReceiptChequeWithdraws_Clear
CashReceiptChequeWithdraws_Create
CashReceiptChequeWithdraws_Fetch
CashReceiptChequeWithdraws_Fetch_BACKUP
CashReceiptChequeWithdraws_FinalApprove
CashReceiptChequeWithdraws_FinalApprove_BACKUP
CashReceiptChequeWithdraws_FirstApprove
CashReceiptChequeWithdraws_Reject
CashReceiptChequeWithdraws_Validate
CashReceiptChequesBalanceRpt_Create
CashReceiptChequesStatementRpt_Create
CashReceiptCheques_Receive
CashReceiptCheques_RevokeAutomatic
CashReceiptMethods_CreateVoucherAutomatic
CashReceiptMethods_FinalApproveAutomatic
CashReceiptOrderRpt_Create
CashReceiptOrderTrans_Create
CashReceiptOrders_Create
CashReceiptOrders_CreateAutomatic
CashReceiptOrders_CreateVoucher
CashReceiptOrders_CreateVoucher_Backup
CashReceiptOrders_Delete
CashReceiptOrders_FinalApprove
CashReceiptOrders_FinalApprove_Backup
CashReceiptOrders_FirstApprove
CashReceiptOrders_Reject
CashReceiptOrders_Return
CashReceiptOrders_ReturnBeginStep
CashReceiptOrders_ReturnLastStep
CashReceiptOrders_Revoke
CashReceiptOrders_TotalReceipt
CashReceiptOrders_Validate
CashReceiptRpt_Create
CashReceiptRpt_Create_Backup
CashTransferCash_Create
CashTransfer_Clear
CashTransfer_Create
CashTransfer_Delete
CashTransfer_Fetch
CashTransfer_FinalApprove
CashTransfer_FirstApprove
CashTransfer_Reject
CashTransfer_Validate
CashflowForcastRpt_Create
CashflowForcastRpt_Create_New
CashierBalanceRpt_Create
CashierDailySummaryRpt_Create
CashierStatementRpt_Create
Cashiers_Create
Cashiers_Delete
Cashiers_FinalApprove
Cashiers_FirstApprove
Cashiers_Validate
