# Triosuite module: HR

Tables: 510 · procedures: 841

## HRRecEvaluationSubjects  (rows in demo: 9, SetupTableFlag)
Screens: EvaluationSubject / عناصر التقييم
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), Poor bit, Med bit, Good bit, Excellent bit, CreatedDate datetime, CreatedUser int

## HrAbsenceCancel  (rows in demo: 0)
Screens: Absence Cancel / إلغاء الغياب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CancelDate datetime, CancelStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, AbsenceID int, AbsenceTypeID int, FromDate datetime, ToDate datetime, EndDate datetime, AbsenceDays int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), PenaltyAmount decimal(18,6), PenaltyEmpTransID int, EmpTransID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: AbsenceID -> HrAbsences.ID; CancelStatusID -> HrAbsenceStatus.ID; AbsenceTypeID -> HrAbsenceTypes.ID; EmpID -> HrEmpTable.ID; EmpTransID -> HrEmpTransactions.ID; PenaltyEmpTransID -> HrEmpTransactions.ID

## HrAbsenceStatus  (rows in demo: 7, SetupTableFlag)
Screens: Absence Status / حالة الغياب
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## HrAbsenceTypeAllowancePaid  (rows in demo: 0, SetupTableFlag)
Screens: Absence Types Allowance Paid / أنواع الغياب البدل المدفوع
Columns: ID int NOT NULL, CompanyID int, AllowanceTypeID int, AbsenceTypeID int
Links: AbsenceTypeID -> HrAbsenceTypes.ID; AllowanceTypeID -> HrEmpAllowanceTypes.ID

## HrAbsenceTypePenaltyValue  (rows in demo: 0, SetupTableFlag)
Screens: Absence Type Penalty Value / قيمة عقوبة نوع الغياب
Columns: ID int NOT NULL, CompanyID int, AbsenceTypeID int, SourceTypeID varchar(50), AllowanceTypeID int, Value decimal(18,6)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; SourceTypeID -> HrGenSourceTypes.ID

## HrAbsenceTypes  (rows in demo: 3, SetupTableFlag)
Screens: Absence Types / أنواع الغياب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BasicSalaryPaid bit, AllowancePaidTypeID varchar(50), WorkdayValidate bit, DeductFromEOS bit, AllowanceTypeID int, DeductionTypeID int, ManualPenaltyEntry bit, PenaltyDeductionTypeID int, PenaltyAllowanceTypeID int
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; AllowancePaidTypeID -> HrGenAllowancePaidTypes.ID

## HrAbsences  (rows in demo: 0)
Screens: Absences / الغيـــابات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AbsenceStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, AbsenceTypeID int, FromDate datetime, ToDate datetime, AbsenceDays int, Reason varchar(250), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ManualPenaltyEntry bit, PenaltyAmount decimal(18,6), PenaltyEmpTransID int, EmpTransID int, ReferenceType varchar(250), ReferenceRecordID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: AbsenceStatusID -> HrAbsenceStatus.ID; AbsenceTypeID -> HrAbsenceTypes.ID; EmpID -> HrEmpTable.ID; EmpTransID -> HrEmpTransactions.ID; EmpID -> HrEmpTable.ID

## HrAppraisalTypes  (rows in demo: 0, SetupTableFlag)
Screens: Appraisal Types / 
Columns: ID int NOT NULL, CompanyID int NOT NULL, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500)

## HrAppraisals  (rows in demo: 0)
Screens: HrAppraisals / 
Columns: ID int NOT NULL, CompanyID int NOT NULL, EmpID int NOT NULL, AppraisalDate datetime, AppraisalTypeID int, AppraisalRate int, IncrementDate datetime, IncrementAmount float, IncrementPercent int, DeptID int, PositionID int, EmpRoleID int, ActionSheetID int, ActionSheetStatus varchar(50), Item_1 smallint, Item_2 smallint, Item_3 smallint, Item_4 smallint, Item_5 smallint, Item_6 smallint, Item_7 smallint, Item_8 smallint, Item_9 smallint, DecisionNotes varchar(250), IncreaseSalary smallint, PromoteInto smallint, PromoteDeptID varchar(50), PromoteRoleID int, PromotePosition smallint, PromotePositionID int, PromoteRank float, PromoteSalary float, RenewContract bit
Links: ID -> HrAppraisals.ID; AppraisalTypeID -> HrAppraisalTypes.ID; EmpID -> HrEmpTable.ID; PositionID -> HrOrgPositions.ID

## HrBussTripGroupDetails  (rows in demo: 0, SetupTableFlag)
Screens: Buss Trip Group Details / تفاصيل مجموعات رحلة عمل
Columns: ID int NOT NULL, CompanyID int, BussTripGroupID int, CountryID varchar(5), CityID int, PerDiemAmount decimal(18,6)
Links: BussTripGroupID -> HrBussTripGroups.ID

## HrBussTripGroups  (rows in demo: 0, SetupTableFlag)
Screens: Buss Trip Groups / مجموعات رحلة عمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), PerDiemAmount decimal(18,6)

## HrBussTripPaymentTypes  (rows in demo: 3, SetupTableFlag)
Screens: Business Trip Payment Types / انواع دفعات رحل العمل
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrBussTripReturn  (rows in demo: 0)
Screens: Business Trip Return / عودة رحلة عمل; Self Business Trip Return / عودة رحلات الأعمال الذاتية
Columns: ID int NOT NULL, CompanyID int, Code varchar(150), BussTripReturnStatusID varchar(50), BussTripReturnDate datetime, BussTripID int, EmpID int, BussTripPaymentTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReturnedDate datetime, ReturnedToWorkDate datetime, TotalTripDays int, BussTripEvaluationID int, EvaluationNote varchar(-1), PerDiemAmount decimal(18,6), PerDiemTotalAmount decimal(18,6), TotalTripAmount decimal(18,6), MainCurrencyTotalTripAmount decimal(18,6), MainCurrencyID varchar(4), LedgerAccountID int, PaymentOrderID int, EmpTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, SelfService bit, Note nvarchar(1000)
Links: BussTripID -> HrBussTrips.ID; BussTripEvaluationID -> HrBussTripReturnEvaluation.ID; BussTripReturnStatusID -> HrBussTripReturnStatus.ID

## HrBussTripReturnEvaluation  (rows in demo: 0)
Screens: Buss Trip Return Evaluation / تقييم العودة من رحلة عمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Sequence int

## HrBussTripReturnStatus  (rows in demo: 3, SetupTableFlag)
Screens: Buss Trip Return Status / حاله عودة رحلة عمل
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Sequence int

## HrBussTripReturnTrans  (rows in demo: 0)
Screens: Buss Trip Return Trans / حركات عودة رحلة عمل
Columns: ID int NOT NULL, CompanyID int, BussTripReturnID int, ExpenseTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Amount decimal(18,6), MainCurrencyAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerAccountID int, Note nvarchar(-1)
Links: BussTripReturnID -> HrBussTripReturn.ID

## HrBussTripStatus  (rows in demo: 6, SetupTableFlag)
Screens: Buss Trip Status / حاله رحلة عمل
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrBussTripTypes  (rows in demo: 0, SetupTableFlag)
Screens: BussTripTypes / انواع رحلات العمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowanceTypeID int, TransTypeID varchar(50)

## HrBussTrips  (rows in demo: 0)
Screens: Business Trip / رحلة عمل; Self Business Trips / رحلات الأعمال الذاتية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), BussTripDate datetime, BussTripStatusID varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), EmpID int, BussTripTypeID int, FromDate datetime, ToDate datetime, ToCountryID varchar(5), ToCityID int, PerDiemAmount decimal(18,6), TotalPerDiemAmount decimal(18,6), PaymentOrderID int, SelfService bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: BussTripStatusID -> HrBussTripStatus.ID; BussTripTypeID -> HrBussTripTypes.ID

## HrCompanyParameters  (rows in demo: 3, SetupTableFlag)
Screens: Company Parameters / متغيرات الشركه
Columns: ID int NOT NULL, CompanyID int, ForCompanyID int, EmployeeCodeSeqID int, DimensionSourceID varchar(50), GroupByDimensions varchar(-1)

## HrEOSTypes  (rows in demo: 2, SetupTableFlag)
Screens: HrEOSTypes / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpAllowanceRules  (rows in demo: 0)
Screens: Allowance Rules / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Value decimal(18,6), ContractTypeID int, AllowanceTypeID int, Note nvarchar(500)

## HrEmpAllowanceTypes  (rows in demo: 23, SetupTableFlag)
Screens: Allowance Types / انواع البدلات
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), EmpTaxTypes varchar(250), PayrollReportCategoryID int, PayrollTaxCategoryID varchar(50), ShowInContract bit, ContractPayrollReportCategoryID int, DeductionTypeID int, DeductionPercentage decimal(18,6), EOSPaidPercentage int, TransTypeID varchar(50), Note nvarchar(500)
Links: CalculationTypeID -> HrGenCalculationTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpAllowances  (rows in demo: 226, MasterTableFlag)
Screens: Employee Allowances / بدلات الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, AllowanceTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), Amount decimal(18,6), PayrollReportCategoryID int, DeductionTypeID int, DeductionPercentage decimal(18,6), EOSPaidPercentage int, Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; EmpID -> HrEmpTable.ID; CalculationTypeID -> HrGenCalculationTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpAuthorizations  (rows in demo: 0, MasterTableFlag)
Screens: Employee Authorization / تصريح الموظف
Columns: ID int NOT NULL, CompanyID int, Active bit, EmpID int, JobRoleID int, FromEmpID int, FromJobRoleID int, StartDate datetime, EndDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate date, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; FromEmpID -> HrEmpTable.ID; JobRoleID -> HrJobRoles.ID; FromJobRoleID -> HrJobRoles.ID

## HrEmpBankGenerateTypes  (rows in demo: 3, SetupTableFlag)
Screens: HrEmpBankGenerateTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpBankGenerateWizard  (rows in demo: 0)
Screens: Bank Account Generate Wizard / معالج إنشاء الحساب البنكي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), WizardDate datetime, WizardStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpBankTypeID int, BankNameID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: WizardStatusID -> AccountJournalStatus.ID

## HrEmpBankGenerateWizardStatus  (rows in demo: 5, SetupTableFlag)
Screens: HrEmpBankGenerateWizardStatus / 
Columns: ID varchar(20) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpBankGenerateWizardTrans  (rows in demo: 0)
Screens: Bank Account Generate Wizard Trans / حركات معالج إنشاء الحساب البنكي
Columns: ID int NOT NULL, CompanyID int, EmpBankGenerateWizardID int, EmpID int, NationalID varchar(50), DefaultEmpBankTypeID int, DefaultBankNameID int, DefaultSwiftCode varchar(50), DefaultBankAccountNo varchar(50), DefaultBankIBAN varchar(100), DefaultAccountStatusID varchar(50), DefaultActivationDate datetime, DefaultExpiresEndDate datetime, BankGenerateTypeID varchar(50), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)

## HrEmpBankTypes  (rows in demo: 2, SetupTableFlag)
Screens: Employee Bank Types / انواع بنوك الموظف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankNameID int
Links: BankNameID -> BankNames.ID

## HrEmpBankWizard  (rows in demo: 0, MasterTableFlag)
Screens: Banks Wizard / معالج بنك الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), WizardDate datetime, WizardStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalaryPaymentMethodID int, SalaryTransferFeesAmount decimal(18,6), PrefixAccount varchar(50), EmpBankTypeID int, BankNameID int, SwiftCode varchar(50), DefaultAccount bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: WizardStatusID -> AccountJournalStatus.ID

## HrEmpBankWizardTrans  (rows in demo: 0)
Screens: Employee Bank Wizard Transaction / 
Columns: ID int NOT NULL, CompanyID int, EmpBankWizardID int, EmpID int, NationalID varchar(50), EmpBankTypeID int, BankNameID int, SwiftCode varchar(50), BankAccountNo varchar(50), BankIBAN varchar(100), ActivationDate datetime, ExpiresEndDate datetime, DefaultEmpBankTypeID int, DefaultBankNameID int, DefaultSwiftCode varchar(50), DefaultBankAccountNo varchar(50), DefaultBankIBAN varchar(100), DefaultAccountStatusID varchar(50), DefaultActivationDate datetime, DefaultExpiresEndDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)

## HrEmpBanks  (rows in demo: 0, MasterTableFlag)
Screens: Banks / بنك الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, EmpBankTypeID int, BankNameID int, BankAccountNo varchar(50), BankIBAN varchar(100), DefaultAccount bit, AccountStatusID varchar(50), ActivationDate datetime, ExpiresEndDate datetime, DeActivationDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: AccountStatusID -> AccountStatus.ID; BankNameID -> BankNames.ID; EmpID -> HrEmpTable.ID

## HrEmpBoardingEncashmentTypes  (rows in demo: 3, SetupTableFlag)
Screens: HrEmpBoardingEncashmentTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## HrEmpBoardingOrder  (rows in demo: 0)
Screens: Boarding Order / أمر اركاب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), BoardingOrderDate datetime, BoardingOrderStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BoardingOrderTypeID int, EmpID int, TicketRouteDestinationID int, TicketClassID int, TicketsRequestNumber int, DepartureDate datetime, ArriveDate datetime, VendID int, VendPostingProfileID int, PaymentTermID int, EncashmentTypeID varchar(50), AllowanceTypeID int, ReceiptActionTypeID varchar(50), DeductionTypeID int, TicketBalance decimal(18,2), TicketsBalanceAmount decimal(18,6), TicketBalanceOnDate decimal(18,2), TicketsBookingAmount decimal(18,6), TicketsEncashAmount decimal(18,6), TicketsTotalPrice decimal(18,6), ActualTicketTotalPrice decimal(18,6), DiffTicketTotalPrice decimal(18,6), CompanyAmount decimal(18,6), EmployeeAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(50), ExchangeRate decimal(18,6), MainCurrencyTicketsTotalPrice decimal(18,6), MainCurrencyActualTicketsTotalPrice decimal(18,6), MainCurrencyDiffTicketsTotalPrice decimal(18,6), MainCurrencyTicketsEncashAmount decimal(18,6), MainCurrencyCompanyAmount decimal(18,6), MainCurrencyEmployeeAmount decimal(18,6), TicketsAllowEncash bit, TicketsEncash bit, TicketsRequest bit, TicketsAllowRequest bit, PaymentOrderID int, ReceiptOrderID int, EmpTransID int, ReferenceTableName varchar(50), ReferenceRecordID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PaymentTermID -> CashPaymentTerms.ID; CurrencyID -> Currencies.ID; BoardingOrderTypeID -> HrEmpBoardingOrderTypes.ID; EmpID -> HrEmpTable.ID; TicketClassID -> HrTicketClass.ID; TicketRouteDestinationID -> HrTicketRouteDestinations.ID; VendPostingProfileID -> VendPostingProfiles.ID; VendID -> VendTable.ID

## HrEmpBoardingOrderTrans  (rows in demo: 0)
Screens: Boarding Order Trans / حركات أمر الاركاب
Columns: ID int NOT NULL, CompanyID int, BoardingOrderID int, EmpID int, EmpDependentID int, TicketRangeID int, FromDate datetime, ToDate datetime, TicketTypeID varchar(50), TicketSerialNumber varchar(255), Deppartes datetime, Arrives datetime, Duration decimal(18,2), TicketPrice decimal(18,6), ActualTicketPrice decimal(18,0), DiffTicketPrice decimal(18,0), TicketsPaidPercentage int, TicketsEncashAmount decimal(18,6), MainCurrencyTicketPrice decimal(18,6), MainCurrencyActualTicketPrice decimal(18,6), MainCurrencyDiffTicketPrice decimal(18,6), MainCurrencyTicketEncashAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6)
Links: BoardingOrderID -> HrEmpBoardingOrder.ID; EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID

## HrEmpBoardingOrderTypes  (rows in demo: 0, SetupTableFlag)
Screens: Boarding Order Types / أنواع أمر الاركاب
Columns: ID int NOT NULL, CompanyID int, Descriptionen varchar(250), DescriptionAr nvarchar(500), TransTypeID varchar(50), AllowedRequestNumber int, Provison bit, CompanyPerc decimal(18,2)

## HrEmpBoardingReceiptActionTypes  (rows in demo: 3, SetupTableFlag)
Screens: HrEmpBoardingReceiptActionTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## HrEmpCalendarTypes  (rows in demo: 0, SetupTableFlag)
Screens: Calendar Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpChangeStatus  (rows in demo: 0)
Screens: Emp Change Status / تغيير حالة الموظف
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), EmpID int, CurrentStatusID varchar(50), NewStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## HrEmpClearance  (rows in demo: 0)
Screens: Clearance / مخالصة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ClearanceDate datetime, ClearanceStatusID varchar(50), EmpID int, VacationRequestID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ClearanceTypeID int, EmpPaymentTypeID varchar(50), FullClearance bit, ReferenceDocument varchar(50), ReferenceDate datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EOSDaysDuration int, EOSExcludedDuration int, EOSAmountDuration decimal(18,6), EOSPaid decimal(18,6), EOSAmount decimal(18,6), VacationBalance decimal(18,6), VacationBalanceOnEndContract decimal(18,6), VacationBalanceOnClearanceDate decimal(18,6), VacationDays decimal(18,6), VacationAmount decimal(18,6), TicketsBalance decimal(18,6), TicketsBalanceDate datetime, TicketsBalanceOnEndContract decimal(18,6), TicketsBalanceOnEndContractDate datetime, TicketsBalanceOnClearanceDate decimal(18,6), TicketsNumber decimal(18,6), TicketsAmount decimal(18,6), SalariesNotPaid decimal(18,6), CurrentSalaries decimal(18,6), TotalPreviousAllowances decimal(18,6), TotalManualAllowances decimal(18,6), TotalPreviousDductions decimal(18,6), TotalManualDeductions decimal(18,6), ClearanceAmount decimal(18,6), PayrollID int, PaymentOrderID int, EmpTransID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PaymentOrderID -> CashPaymentOrders.ID; ClearanceTypeID -> HrEmpLayoffTypes.ID; ClearanceStatusID -> HrEmpLayoffStatus.ID; EmpID -> HrEmpTable.ID; PayrollID -> HrPayroll.ID

## HrEmpClearanceAllowancesManual  (rows in demo: 0)
Screens: Clearance Allowances Manual / البدلات اليدويه للمخالصة
Columns: ID int NOT NULL, CompanyID int, ClearanceID int, EmpID int, AllowanceTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), PayrollReportCategoryID int, Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; ClearanceID -> HrEmpClearance.ID; EmpID -> HrEmpTable.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpClearanceCancellation  (rows in demo: 0)
Screens: Clearance Cancellation / الغاء المخالصه
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CancellationStatusID varchar(50), CancellationDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ClearanceID int, EmpID int, ClearanceDate datetime, ClearanceTypeID int, CancellationReason varchar(50), PayrollID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ClearanceID -> HrEmpClearance.ID; ClearanceTypeID -> HrEmpClearanceTypes.ID; CancellationStatusID -> HrEmpLayoffStatus.ID; EmpID -> HrEmpTable.ID; PayrollID -> HrPayroll.ID

## HrEmpClearanceDeductionsManual  (rows in demo: 0)
Screens: Clearance Deductions Manual / الخصومات اليدويه للمخالصة
Columns: ID int NOT NULL, CompanyID int, ClearanceID int, EmpID int, DeductionTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), PayrollReportCategoryID int, Note nvarchar(500)
Links: ClearanceID -> HrEmpClearance.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; EmpID -> HrEmpTable.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpClearanceRequestStatus  (rows in demo: 4, SetupTableFlag)
Screens: Clearance Request Status / حاله طلب المخالصه
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note text

## HrEmpClearanceRequestTaskTypes  (rows in demo: 0, SetupTableFlag)
Screens: Clearance Request Task Types / انواع المهام لطلب المخالصه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), AssignedToType varchar(50), Active bit

## HrEmpClearanceRequestTasks  (rows in demo: 0)
Screens: Clearance Request Tasks / مهام طلب المخالصه
Columns: ID int NOT NULL, CompanyID int, ClearanceRequestID int, RequestTypeID int, AssignedToType varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Received bit, NotMatched bit, NotApplicable bit, Note nvarchar(-1)
Links: ClearanceRequestID -> HrEmpClearanceRequests.ID

## HrEmpClearanceRequestTypes  (rows in demo: 5, SetupTableFlag)
Screens: Clearance Request Types / انواع طلب المخالصه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpClearanceRequestWF  (rows in demo: 7, SetupTableFlag)
Screens: Clearance Request WF / تتبع طلب المخالصه
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100), Active bit, FinalStep bit, Note varchar(500)

## HrEmpClearanceRequestWFTrans  (rows in demo: 0)
Screens: Clearance Request WF Trans / 
Columns: ID int NOT NULL, CompanyID int, UserID int, ClearanceRequestWFID varchar(50), Note varchar(50)

## HrEmpClearanceRequests  (rows in demo: 0)
Screens: Clearance Request / طلب المخالصه; Clearance Request / طلب المخالصه
Columns: ID int NOT NULL, CompanyID int, ClearanceStatusID varchar(50), ClearanceTypeID int, VacationRequestID int, EmpID int, ReplacedEmployee int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500), EmployeeNote varchar(255)
Links: ClearanceStatusID -> HrEmpClearanceRequestStatus.ID; ClearanceTypeID -> HrEmpClearanceRequestTypes.ID; EmpID -> HrEmpTable.ID; ReplacedEmployee -> HrEmpTable.ID; VacationRequestID -> HrVacationRequest.ID

## HrEmpClearanceRpt  (rows in demo: 0)
Screens: Employee Clearance Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ClearanceTypes varchar(250), ClearanceTypesDescriptionEn nvarchar(-1), ClearanceTypesDescriptionAr nvarchar(-1), EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ClearanceStatus varchar(250), ClearanceStatusDescriptionEn nvarchar(-1), ClearanceStatusDescriptionAr nvarchar(-1)

## HrEmpClearanceSalariesNotPaid  (rows in demo: 0)
Screens: Clearance Salaries Not Paid / 
Columns: ID int NOT NULL, CompanyID int, ClearanceID int, PayrollID int, PayrollEmpID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, NetPay decimal(18,6), NetPayPaid decimal(18,6), NetPayRemaining decimal(18,6), Checked bit, Note nvarchar(500)
Links: ClearanceID -> HrEmpClearance.ID; EmpID -> HrEmpTable.ID

## HrEmpClearanceTemp  (rows in demo: 0)
Screens: Clearance / مخالصة
Columns: ID int NOT NULL, CompanyID int, RptID int, ClearanceCode varchar(50), ClearanceDate datetime, ClearanceStatusID varchar(50), EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), VacationRequestID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ClearanceTypeID varchar(50), ClearanceTypeDescriptionEn nvarchar(500), ClearanceTypeDescriptionAr nvarchar(500), EmpPaymentTypeID varchar(50), FullClearance bit, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EOSAmount decimal(18,6), VacationAmount decimal(18,6), TotalPreviousAllowances decimal(18,6), TotalManualAllowances decimal(18,6), TotalPreviousDductions decimal(18,6), TotalManualDeductions decimal(18,6), ClearanceAmount decimal(18,6), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpClearanceTypes  (rows in demo: 0, SetupTableFlag)
Screens: Clearance Types / انواع المخالصه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowanceTypeID int, FullClearance bit

## HrEmpClearanceVacation  (rows in demo: 0)
Screens: Clearance Vacation / 
Columns: ID int NOT NULL, CompanyID int, ClearanceID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VacationBalance decimal(18,6), VacationBalanceDate datetime, VacationBalanceOnEndContract decimal(18,6), VacationBalanceOnEndContractDate datetime, VacationBalanceOnClearanceDate decimal(18,6), VacationDays decimal(18,6), VacationAmountPerDay decimal(18,6), VacationAmount decimal(18,6), PayrollReportCategoryID int, AccrualLedgerAccountID int, ExpenseLedgerAccountID int, Note nvarchar(500)
Links: ClearanceID -> HrEmpClearance.ID; EmpID -> HrEmpTable.ID; EmpVacationBalanceID -> HrEmpVacationBalance.ID; VacationTypeID -> HrVacationTypes.ID

## HrEmpContractDurations  (rows in demo: 2, SetupTableFlag)
Screens: Contract Durations / فترات العقد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MinimumDuration int, MaximumDuration int

## HrEmpContractModificationAllowances  (rows in demo: 0)
Screens: Contract Modification Allowances / 
Columns: ID int NOT NULL, CompanyID int, ModificationID int, EmpID int, AllowanceTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalculationTypeIDPrevious varchar(50), CalculationTypeAmountPrevious decimal(18,6), AmountPrevious decimal(18,6), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), Amount decimal(18,6), PayrollReportCategoryID int, DeductionTypeIDPrevious int, DeductionPercentagePrevious decimal(18,6), EOSPaidPercentagePrevious int, DeductionTypeID int, DeductionPercentage decimal(18,6), EOSPaidPercentage int, OriginalAllowanceTypeID int, Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; ModificationID -> HrEmpContractModifications.ID; EmpID -> HrEmpTable.ID; CalculationTypeID -> HrGenCalculationTypes.ID

## HrEmpContractModificationDeductions  (rows in demo: 0)
Screens: Contract Modification Deductions / 
Columns: ID int NOT NULL, CompanyID int, ModificationID int, EmpID int, DeductionTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalculationTypeIDPrevious varchar(50), CalculationTypeAmountPrevious decimal(18,6), AmountPrevious decimal(18,6), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), Amount decimal(18,6), PayrollReportCategoryID int, OriginalDeductionTypeID int, Note nvarchar(500)
Links: ModificationID -> HrEmpContractModifications.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpContractModificationStatus  (rows in demo: 6, SetupTableFlag)
Screens: Contract Modification Status / حالة تعديل العقد
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpContractModificationTypes  (rows in demo: 4, SetupTableFlag)
Screens: Contract Modification Types / انواع تعديلات العقد
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), ReNewContract bit, ContractDetailsUpdate bit, GradeUpdate bit, AllowancesUpdate bit, DeductionsUpdate bit, VacationsUpdate bit, TicketsUpdate bit, Note nvarchar(500)

## HrEmpContractModifications  (rows in demo: 0)
Screens: Contract Modifications / تعديلات العقد
Columns: ID int NOT NULL, CompanyID int NOT NULL, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), ContractModificationTypeID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReNewContract bit, GradeUpdate bit, ContractDetailsUpdate bit, AllowancesUpdate bit, DeductionsUpdate bit, VacationsUpdate bit, TicketsUpdate bit, ReferenceDocument varchar(50), ReferenceDate datetime, Reason nvarchar(500), EmpCompanyIDPrevious int, EmpCompanyID int, CurrencyIDPrevious varchar(4), CurrencyID varchar(4), OrgIDPrevious int, OrgID int, PositionIDPrevious int, PositionID int, RankIDPrevious int, RankID int, GradeIDPrevious int, GradeID int, GradeUpdated bit, ContractNoPrevious varchar(50), ContractNo varchar(50), ContractTypeIDPrevious int, ContractTypeID int, ContractDurationIDPrevious int, ContractDurationID int, ContractDurationPrevious int, ContractDuration int, ContractStartDatePrevious datetime, ContractStartDate datetime, ContractEndDatePrevious datetime, ContractEndDate datetime, StartWorkDatePrevious datetime, StartWorkDate datetime, ProbationDurationIDPrevious int, ProbationDurationID int, PermanentDatePrevious datetime, PermanentDate datetime, BasicSalaryPrevious decimal(18,6), BasicSalary decimal(18,6), TotalPackagePrevious decimal(18,6), TotalPackage decimal(18,6), WorkingHoursPrevious decimal(18,2), WorkingHours decimal(18,2), HourlyRatePrevious decimal(18,6), HourlyRate decimal(18,6), BussTripGroupIDPrevious int, BussTripGroupID int, LeaveTypeIDPrevious int, LeaveTypeID int, OverTimeTypeIDPrevious int, OverTimeTypeID int, LayoffTypeIDPrevious int, LayoffTypeID int, VacationGroupIDPrevious int, VacationGroupID int, TicketsNumberPrevious int, TicketsNumber int, TicketRouteDestinationIDPrevious int, TicketRouteDestinationID int, TicketClassIDPrevious int, TicketClassID int, TicketsEveryYearsPrevious int, TicketsEveryYears int, TicketsAllowEncashPrevious bit, TicketsAllowEncash bit, TicketsFixedPaidAmountPrevious decimal(18,6), TicketsFixedPaidAmount decimal(18,6), TicketsPaidPercentagePrevious int, TicketsPaidPercentage int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ModificationStatusID -> HrEmpContractModificationStatus.ID; ContractModificationTypeID -> HrEmpContractModificationTypes.ID; EmpID -> HrEmpTable.ID; TicketClassID -> HrTicketClass.ID; TicketClassIDPrevious -> HrTicketClass.ID

## HrEmpContractStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Employee Contracts Status Prerequisite / متطلب حالة عقد الموظف
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), EmpStatus varchar(50), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), OrgID int, PositionID int, RemainingDays decimal(18,6)

## HrEmpContractStatusTemp  (rows in demo: 0)
Screens: Employees Contract Status / حالة عقود الموظفين
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(510), EmpFullNameAr nvarchar(510), NationalID varchar(50), EmpStatusID varchar(50), OrgID int, OrgNameEn nvarchar(510), OrgNameAr nvarchar(510), PositionID int, PositionNameEn nvarchar(510), PositionNameAr nvarchar(510), StartDate datetime, LastUpdateEndDate datetime, EndDate datetime, Today datetime, RemainingDays decimal(18,6), Indicator varbinary

## HrEmpContractTypes  (rows in demo: 2, SetupTableFlag)
Screens: Contract Types / أنواع العقود
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpCustodyItemStatus  (rows in demo: 2, SetupTableFlag)
Screens: Employee Custody Item Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510), Color int

## HrEmpCustodyItems  (rows in demo: 0)
Screens: Employee Custody Items / مواد عهده الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CustodyItemStatusID varchar(50), ProductID int, ProductSN int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## HrEmpCustodyJournal  (rows in demo: 0)
Screens: Property Journals / دفاتر العقار; Employee Custody Journal / دفتر عهد الموظفين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CustodyTransStatusID varchar(50), CustodyTransDate datetime, EmpID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID

## HrEmpCustodyJournalStatus  (rows in demo: 2, SetupTableFlag)
Screens: Employee Custody Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## HrEmpCustodyJournalTransaction  (rows in demo: 0)
Screens: Employee CustodyTransaction / حركات عهد الموظف; Employee CustodyTransaction / حركات عهد الموظف
Columns: ID int NOT NULL, CompanyID int, CustodyJournalID int, EmpID int, CustodyTypeID varchar(50), CustodyCode varchar(50), CustodyID int, SerialNumber varchar(50), CustodyTransTypeID varchar(50), DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), ReceiveDate datetime, ReceiveStatusID varchar(50), ReturnDate datetime, ReturnStatusID varchar(50), PreviousEmpID int, PreviousReceiveDate datetime, PreviousReceiveStatusID varchar(50), PreviousReturnDate datetime, PreviousReturnStatusID varchar(50), PropertyPriceID int, PropertyContractID int, PropertyDeliveryID int, EmpCustodyTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)

## HrEmpCustodyJournalTypes  (rows in demo: 2, SetupTableFlag)
Screens: Employee Custody Journal Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpCustodyRequest  (rows in demo: 0, MasterTableFlag)
Screens: Employee Custody Request / طلب عهدة للموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CustodyRequestStatusID varchar(50), CustodyRequestDate datetime, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpCustodyRequestTransaction  (rows in demo: 0)
Screens: HrEmpCustodyRequestTransaction / 
Columns: ID int NOT NULL, CompanyID int, CustodyRequestID int, CustodyTypeID varchar(50), CustodyCode varchar(50), CustodyID int, SerialNumber varchar(50), DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), ReceiveDate datetime, ReceiveStatusID varchar(50), PropertyPriceID int, PropertyContractID int, PropertyDeliveryID int, EmpCustodyTransID int, CreatedUser int, CreatedDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: CustodyRequestID -> HrEmpCustodyRequest.ID

## HrEmpCustodyReturn  (rows in demo: 0, MasterTableFlag)
Screens: Employee Custody Return / ارجاع عهدة الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CustodyReturnStatusID varchar(50), CustodyReturnDate datetime, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpCustodyReturnTransaction  (rows in demo: 0)
Screens: HrEmpCustodyReturnTransaction / 
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, CustodyReturnID int, CustodyTypeID varchar(50), CustodyCode varchar(50), CustodyID int, SerialNumber varchar(50), DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), ReturnDate datetime, ReturnStatusID varchar(50), PropertyContractID int, EmpCustodyTransID int, CreatedUser int, CreatedDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: CustodyReturnID -> HrEmpCustodyReturn.ID

## HrEmpCustodyRpt  (rows in demo: 0, MasterTableFlag)
Screens: Employee Custody Prerequisite / متطلبات عهدة الموظفين
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate date, ToDate date, EmpID int, ReferenceType varchar(250), ReferenceRecordID int, CreatedUser int, CreatedDate datetime
Links: EmpID -> HrEmpTable.ID

## HrEmpCustodyStatus  (rows in demo: 4, SetupTableFlag)
Screens: Employee Custody Status / حالة عهد الموظين
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510), Note text

## HrEmpCustodyTemp  (rows in demo: 0)
Screens: Employee Custody / 
Columns: ID int NOT NULL, CompanyID int, RptID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FullNameEn nvarchar(500), FullNameAr nvarchar(500), ReceiveDate datetime, ReceiveStatusID varchar(50), ReturnDate datetime, ReturnStatusID varchar(50), EmpID int, ReferenceType varchar(250), ReferenceRecordID int
Links: RptID -> HrEmpCustodyRpt.ID; ReceiveStatusID -> HrEmpCustodyStatus.ID; ReturnStatusID -> HrEmpCustodyStatus.ID

## HrEmpCustodyTransaction  (rows in demo: 0)
Screens: All Employee Custody / جميع عهد الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, DescriptionEn varchar(50), DescriptionAr varchar(50), CustodyTypeID varchar(50), CustodyCode varchar(50), CustodyID int, CustodyTransTypeID varchar(50), ReceiveDate datetime, ReceiveStatusID varchar(50), ReturnDate datetime, ReturnStatusID varchar(50)

## HrEmpCustodyTransactionStatus  (rows in demo: 6, SetupTableFlag)
Screens: HrEmpCustodyRequestStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## HrEmpCustodyTypes  (rows in demo: 5, SetupTableFlag)
Screens: HrEmpCustodyTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpDeductionRules  (rows in demo: 0)
Screens: Deduction Rules / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Value decimal(18,6), ContractTypeID int, DeductionTypeID int, Note nvarchar(500)

## HrEmpDeductionTypes  (rows in demo: 16, SetupTableFlag)
Screens: Deduction Types / انواع الإقتطاعات
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), EmpTaxTypes varchar(250), PayrollReportCategoryID int, PayrollTaxCategoryID varchar(50), ShowInContract bit, ContractPayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, TransTypeID varchar(50), Note nvarchar(500)
Links: CalculationTypeID -> HrGenCalculationTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpDeductions  (rows in demo: 0, MasterTableFlag)
Screens: Employee Deductions / أقتطاعات الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, DeductionTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), Amount decimal(18,6), PayrollReportCategoryID int, Note nvarchar(500)
Links: DeductionTypeID -> HrEmpDeductionTypes.ID; EmpID -> HrEmpTable.ID; CalculationTypeID -> HrGenCalculationTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpDependentDocuments  (rows in demo: 0, MasterTableFlag)
Screens: Employee Dependents Documents / وثائق عائلة الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, EmpDependentID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DocumentCategoryID int, DocumentSubCategoryID int, DocumentNumber varchar(50), IssueDate datetime, ExpiryDate datetime, IssueCountryID varchar(5), IssueCityID int, Remarks nvarchar(500), LastUpdate datetime
Links: EmpDependentID -> HrEmpDependents.ID; DocumentCategoryID -> HrEmpDocumentCategories.ID; DocumentSubCategoryID -> HrEmpDocumentSubCategories.ID; EmpID -> HrEmpTable.ID

## HrEmpDependentModificationTypes  (rows in demo: 4, SetupTableFlag)
Screens: Employee Dependent Modification Types / انواع تعديل عائلة الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpDependentModifications  (rows in demo: 0)
Screens: Dependent Modifications / تعديلات المعالين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), ModificationTypeID varchar(50), EmpID int, EmpDependentID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), KinshipTypeIDPrevious int, KinshipTypeID int, FullNameEnPrevious nvarchar(500), FullNameEn nvarchar(500), FullNameArPrevious nvarchar(500), FullNameAr nvarchar(500), FirstNameEnPrevious nvarchar(100), FirstNameEn nvarchar(100), SecondNameEnPrevious nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEnPrevious nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEnPrevious nvarchar(100), FamilyNameEn nvarchar(100), FirstNameArPrevious nvarchar(100), FirstNameAr nvarchar(100), SecondNameArPrevious nvarchar(100), SecondNameAr nvarchar(100), ThirdNameArPrevious nvarchar(100), ThirdNameAr nvarchar(100), FamilyNameArPrevious nvarchar(100), FamilyNameAr nvarchar(100), DateOfBirthPrevious datetime, DateOfBirth datetime, CountryOfBirthPrevious varchar(50), CountryOfBirth varchar(50), GenderIDPrevious int, GenderID int, BloodTypeIDPrevious int, BloodTypeID int, ReligionIDPrevious int, ReligionID int, NationalityIDPrevious varchar(50), NationalityID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ModificationTypeID -> HrEmpDependentModificationTypes.ID; EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID

## HrEmpDependents  (rows in demo: 0, MasterTableFlag)
Screens: Employee Dependents / عائلة الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, Active bit, KinshipTypeID int, FullNameAr nvarchar(500), FirstNameAr nvarchar(100), SecondNameAr nvarchar(100), ThirdNameAr nvarchar(100), FamilyNameAr nvarchar(100), FullNameEn nvarchar(500), FirstNameEn nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEn nvarchar(100), DateOfBirth datetime, CountryOfBirth varchar(50), GenderID int, BloodTypeID int, ReligionID int, NationalityID varchar(50), InsuranceClassID int, InsurancePercentage decimal(18,3), TicketsEveryYears int, TicketsNumber decimal(18,0)
Links: EmpID -> HrEmpTable.ID

## HrEmpDocumentCategories  (rows in demo: 8, SetupTableFlag)
Screens: Document Categories / تصنيفات الوثائق
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MaximumRecordsNumber int, RenewPeriodTypeID varchar(50), RenewPeriodValue int, IssueAmount decimal(18,6), ModificationAmount decimal(18,6), FineAmount decimal(18,6), TransTypeID varchar(50), IsNationalID bit

## HrEmpDocumentModificationWizard  (rows in demo: 0)
Screens: Document Modification Wizard / معالج تعديل الوثائق
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), DocumentCategories varchar(250), DocumentSubCategories varchar(250), ExpiryDate datetime, ProcedureTypeID varchar(50), SplitVoucher bit, ManualEntry bit, RenewPeriodTypeID varchar(50), RenewPeriodValue int, MainCurrencyID varchar(4), MainCurrencyIssueAmount decimal(18,6), MainCurrencyModificationAmount decimal(18,6), MainCurrencyFineAmount decimal(18,6), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), MainCurrencyDeductionAmount decimal(18,6), DeductionTypeID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpDocumentModifications  (rows in demo: 0)
Screens: Document Modifications Trans / تعديلات الوثيقة; All Documents Modifications / جميع االوثائق المتغيرة; Document Modifications / تعديل الوثائق
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), EmpID int, ProjectID int, SecondmentContractID int, EmpDocumentID int, EmpDependentID int, EmpDependentDocumentID int, DocumentCategoryID int, DocumentSubCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProcedureTypeID varchar(50), RenewPeriodTypeID varchar(50), RenewPeriodValue int, DocumentCategoryIDPrevious int, DocumentSubCategoryIDPrevious int, DocumentNumberPrevious varchar(50), DocumentNumber varchar(50), IssueDatePrevious datetime, IssueDate datetime, ExpiryDatePrevious datetime, ExpiryDate datetime, ExpiryDateH varchar(50), PrintedIssueDatePrevious datetime, PrintedIssueDate datetime, PrintedExpiryDatePrevious datetime, PrintedExpiryDate datetime, IssueCountryIDPrevious varchar(5), IssueCountryID varchar(5), IssueCityIDPrevious int, IssueCityID int, CurrencyID varchar(4), IssueAmount decimal(18,6), ModificationAmount decimal(18,6), FineAmount decimal(18,6), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), DeductionAmount decimal(18,6), DeductionTypeID int, InstallmentStartDate datetime, InstallmentNumber int, MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyIssueAmount decimal(18,6), MainCurrencyModificationAmount decimal(18,6), MainCurrencyFineAmount decimal(18,6), MainCurrencyDeductionAmount decimal(18,6), Remarks varchar(250), ModificationWizardID int, IssueLedgerAccountID int, ModificationLedgerAccountID int, FineLedgerAccountID int, EmpTransID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: DocumentCategoryID -> HrEmpDocumentCategories.ID; EmpDocumentID -> HrEmpDocuments.ID; DocumentSubCategoryID -> HrEmpDocumentSubCategories.ID; EmpID -> HrEmpTable.ID; ProcedureTypeID -> HrGenProcedureTypes.ID

## HrEmpDocumentRpt  (rows in demo: 0)
Screens: Employee Document Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, DocumentNumber varchar(50), DocumentCategories varchar(250), DocumentCategoriesDescriptionEn nvarchar(-1), DocumentCategoriesDescriptionAr nvarchar(-1), DocumentSubCategories varchar(250), DocumentSubCategoriesDescriptionEn nvarchar(-1), DocumentSubCategoriesDescriptionAr nvarchar(-1), EmpCompanies varchar(250), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1)

## HrEmpDocumentSubCategories  (rows in demo: 21, SetupTableFlag)
Screens: Document SubCategories / التصنيفات الفرعية للوثيقه
Columns: ID int NOT NULL, CompanyID int, DocumentCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MaximumRecordsNumber int, RenewPeriodTypeID varchar(50), RenewPeriodValue int, IssueAmount decimal(18,6), ModificationAmount decimal(18,6), FineAmount decimal(18,6)
Links: DocumentCategoryID -> HrEmpDocumentCategories.ID

## HrEmpDocumentTemp  (rows in demo: 0)
Screens: Employee Documents / وثائق الموظف
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), NationalID varchar(50), DocumentCategoryID int, DocumentCategoryDescriptionEn nvarchar(500), DocumentCategoryDescriptionAr nvarchar(500), DocumentSubCategoryID int, DocumentSubDescriptionEn nvarchar(500), DocumentSubDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DocumentNumber varchar(50), IssueDate datetime, ExpiryDate datetime, ExpiryDateH varchar(50), PrintedIssueDate datetime, PrintedExpiryDate datetime, IssueCountryID varchar(5), IssueCountryDescriptionEn nvarchar(500), IssueCountryDescriptionAr nvarchar(500), IssueCityID int, IssueCityDescriptionEn nvarchar(500), IssueCityDescriptionAr nvarchar(500), Remarks nvarchar(500), LastUpdate datetime, EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleDescriptionEn nvarchar(500), JobRoleDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), CurrencyID varchar(4), CurrencyDescriptionEn nvarchar(500), CurrencyDescriptionAr nvarchar(500), SponsorID int, SponsorDescriptionEn nvarchar(500), SponsorDescriptionAr nvarchar(500)
Links: RptID -> HrEmpDocumentRpt.ID

## HrEmpDocuments  (rows in demo: 0, MasterTableFlag)
Screens: Employee Documents / وثائق الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, ApplicantID int, DocumentCategoryID int, DocumentSubCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DocumentNumber varchar(50), IssueDate datetime, ExpiryDate datetime, PrintedIssueDate datetime, PrintedExpiryDate datetime, IssueCountryID varchar(5), IssueCityID int, Remarks varchar(250), LastUpdate datetime
Links: DocumentCategoryID -> HrEmpDocumentCategories.ID; DocumentSubCategoryID -> HrEmpDocumentSubCategories.ID; EmpID -> HrEmpTable.ID

## HrEmpEOSPaymentStatus  (rows in demo: 6, SetupTableFlag)
Screens: EOS Payment Status / حالة دفعة نهاية الخدمة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrEmpEOSPayments  (rows in demo: 0)
Screens: EOS Payments / مدفوعات نهاية الخدمة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), EOSPaymentStatusID varchar(50), EOSPaymentDate datetime, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EOSAmount decimal(18,6), EOSPaid decimal(18,6), PaymentAmount decimal(18,6), PaymentOrderID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PaymentOrderID -> CashPaymentOrders.ID; EOSPaymentStatusID -> HrEmpEOSPaymentStatus.ID; EmpID -> HrEmpTable.ID

## HrEmpEOSSimulationRpt  (rows in demo: 0, MasterTableFlag)
Screens: EOS Simulation Prerequisite / متطلبات محاكاه نهاية الخدمة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), ClearanceDate datetime, LayoffTypeID int, LayoffDate datetime, VacationTypeID int, EmpCompanies varchar(250), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), EmpStatus nvarchar(500), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6)

## HrEmpEOSSimulationTemp  (rows in demo: 0)
Screens: EOS Simulation / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CurrencyID varchar(4), EmpID int, EOSAmount decimal(18,6), EOSNumber decimal(18,6), EOSPaid decimal(18,6), VacationDays decimal(18,6), VacationAmount decimal(18,6), LayOffTypeID int, LayOffDate datetime, LoanInstallments decimal(18,6), EmpTransactionsAllowances decimal(18,6), EmpTransactionsDeductions decimal(18,6), TotalSalary decimal(18,6), EOSFinalAmount decimal(18,6)
Links: RptID -> HrEmpEOSSimulationRpt.ID

## HrEmpEvaluation  (rows in demo: 0)
Screens: HrEmpEvaluation / ; Employee Evaluation / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, EvaluationStatusID varchar(50), OrgID int, PositionID int, StartWorkDate datetime, EvaluationDate datetime, DirectManagerID int, ResultValue decimal(18,2), ResultDesc varchar(500), DirectManagerRecomendID int, DirectManagerNotes varchar(500), CommiteeRecomendID int, CommiteeNotes varchar(500), CreatedUser int, CreatedDate datetime, EmployeeNotes varchar(500), EvaluationType int

## HrEmpEvaluationGrade  (rows in demo: 0)
Screens: HrEmpEvaluationGrade / ; Evaluation Grades / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(2000), DescriptionAr varchar(2000), MinGrade int, MaxGrade int

## HrEmpEvaluationRecomendType  (rows in demo: 3, SetupTableFlag)
Screens: HrEmpEvaluationRecomendType / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr varchar(50)

## HrEmpEvaluationStatus  (rows in demo: 6, SetupTableFlag)
Screens: HrEmpEvaluationStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr varchar(50), Color int

## HrEmpEvaluationTrans  (rows in demo: 0)
Screens: HrEmpEvaluationTrans / 
Columns: ID int NOT NULL, CompanyID int, EvaluationID int NOT NULL, EvaluationTransDescEn nvarchar(500), EvaluationTransDescAr nvarchar(500), EvaluationTransGrade decimal(6,2)

## HrEmpEvaluationTransSetup  (rows in demo: 10, SetupTableFlag)
Screens: HrEmpEvaluationTransSetup / 
Columns: ID int NOT NULL, CompanyID int, EvaluationTransDescEn varchar(50), EvaluationTransDescAr nvarchar(100)

## HrEmpEvaluationTypes  (rows in demo: 2, SetupTableFlag)
Screens: HrEmpEvaluationTypes / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(2000), DescriptionAr varchar(2000)

## HrEmpFinalClearance  (rows in demo: 0)
Screens: Final Clearance / مخالصة نهائية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ClearanceDate datetime, ClearanceStatusID varchar(50), EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LayoffID int, LayoffTypeID int, LayoffDate datetime, EmpPaymentTypeID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EOSDaysDuration int, EOSExcludedDuration int, EOSAmountDuration decimal(18,6), EOSPaid decimal(18,6), EOSAmount decimal(18,6), VacationDays decimal(18,6), VacationProvisionAmount decimal(18,6), VacationAmount decimal(18,6), TicketsNumber decimal(18,6), TicketsProvisionAmount decimal(18,6), TicketsAmount decimal(18,6), SalariesNotPaid decimal(18,6), CurrentSalaries decimal(18,6), TotalPreviousAllowances decimal(18,6), TotalManualAllowances decimal(18,6), TotalPreviousDductions decimal(18,6), TotalManualDeductions decimal(18,6), ClearanceAmount decimal(18,6), NewSponsorID int, FinalExitVisaNo varchar(50), FinalExitVisaDate datetime, FinalExitVisaDuration int, FinalExitVisaIssued varchar(50), VoucherDateAsClearanceDate bit, PayrollID int, PaymentOrderID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PaymentOrderID -> CashPaymentOrders.ID; LayoffID -> HrEmpLayoff.ID; ClearanceStatusID -> HrEmpLayoffStatus.ID; LayoffTypeID -> HrEmpLayoffTypes.ID; EmpID -> HrEmpTable.ID; PayrollID -> HrPayroll.ID

## HrEmpFinalClearanceAllowancesManual  (rows in demo: 0)
Screens: Allowances Manual / البدلات اليدوية
Columns: ID int NOT NULL, CompanyID int, FinalClearanceID int, EmpID int, AllowanceTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), PayrollReportCategoryID int, Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; FinalClearanceID -> HrEmpFinalClearance.ID; EmpID -> HrEmpTable.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpFinalClearanceCancellation  (rows in demo: 0)
Screens: Clearance Cancellation / الغاء المخالصىة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CancellationDate datetime, CancellationStatusID varchar(50), FinalClearanceID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FinalClearanceDate datetime, CancellationReason varchar(50), PayrollID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: FinalClearanceID -> HrEmpFinalClearance.ID; CancellationStatusID -> HrEmpLayoffStatus.ID; EmpID -> HrEmpTable.ID; PayrollID -> HrPayroll.ID

## HrEmpFinalClearanceDeductionsManual  (rows in demo: 0)
Screens: Deductions Manual / الخصومات اليدوية
Columns: ID int NOT NULL, CompanyID int, FinalClearanceID int, EmpID int, DeductionTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), PayrollReportCategoryID int, Note nvarchar(500)
Links: DeductionTypeID -> HrEmpDeductionTypes.ID; FinalClearanceID -> HrEmpFinalClearance.ID; EmpID -> HrEmpTable.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpFinalClearanceRpt  (rows in demo: 0)
Screens: Employee Final Clearance Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ClearanceStatus varchar(250), ClearanceStatusDescriptionEn nvarchar(-1), ClearanceStatusDescriptionAr nvarchar(-1)

## HrEmpFinalClearanceSalariesNotPaid  (rows in demo: 0)
Screens: Final Clearance Salaries Not Paid / 
Columns: ID int NOT NULL, CompanyID int, FinalClearanceID int, PayrollID int, PayrollEmpID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, NetPay decimal(18,6), NetPayPaid decimal(18,6), NetPayRemaining decimal(18,6), Checked bit, Note nvarchar(500)
Links: FinalClearanceID -> HrEmpFinalClearance.ID; EmpID -> HrEmpTable.ID

## HrEmpFinalClearanceTemp  (rows in demo: 0)
Screens: Final Clearance / مخالصة نهائية
Columns: ID int NOT NULL, CompanyID int, RptID int, ClearanceCode varchar(50), ClearanceDate datetime, ClearanceStatusID varchar(50), EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpPaymentTypeID varchar(50), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EOSAmount decimal(18,6), VacationAmount decimal(18,6), TotalPreviousAllowances decimal(18,6), TotalManualAllowances decimal(18,6), TotalPreviousDductions decimal(18,6), TotalManualDeductions decimal(18,6), ClearanceAmount decimal(18,6), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpFinalClearanceVacation  (rows in demo: 0)
Screens: Final Clearance Vacation / 
Columns: ID int NOT NULL, CompanyID int, FinalClearanceID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VacationDays decimal(18,6), VacationProvisionAmount decimal(18,6), VacationAmount decimal(18,6), PayrollReportCategoryID int, AccrualLedgerAccountID int, ExpenseLedgerAccountID int, Note nvarchar(500)
Links: FinalClearanceID -> HrEmpFinalClearance.ID; EmpID -> HrEmpTable.ID; EmpVacationBalanceID -> HrEmpVacationBalance.ID; VacationTypeID -> HrVacationTypes.ID

## HrEmpGroups  (rows in demo: 2, MasterTableFlag)
Screens: Employee Groups / مجموعات الموظف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpHistory  (rows in demo: 0)
Screens: Employee History / تاريخ الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int NOT NULL, FormName nvarchar(500), DescriptionAr nvarchar(500), DescriptionEn nvarchar(1000)
Links: EmpID -> HrEmpTable.ID

## HrEmpIncrementReportRpt  (rows in demo: 0)
Screens: Employee Increment Report Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1)

## HrEmpIncrementReportTemp  (rows in demo: 0)
Screens: Employee Increment / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), ReferenceID int, ReferenceDate datetime, ReferenceCode varchar(50), ReferenceDescriptionEn nvarchar(500), ReferenceDescriptionAr nvarchar(500), IncrementDate datetime, SalaryBeforeIncrement decimal(18,6), IncrementAmount decimal(18,6), SalaryAfterIncrement decimal(18,6)

## HrEmpIncrementRequest  (rows in demo: 0)
Screens: Increment / Bonus Request / تقييم الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RequestDate date, RequestStatusID varchar(50), EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EffectiveDate date, IncrementTypeID varchar(50), CurrentBasicSalary float, IncrementAmount float, ContractModificationID int, EmpTransactionID int, CreatedUser int, CreatedDate date, PostedUser int, PostedDate date, Notes varchar(1500)
Links: IncrementTypeID -> HrEmpIncrementTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpIncrementRequestAllowances  (rows in demo: 0)
Screens: Increment Allowances / زيادة البدلات
Columns: ID int NOT NULL, CompanyID int, IncrementRequestID int, EmpID int, AllowanceTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrentCalculationTypeID varchar(50), CurrentCalculationTypeAmount float, CurrentAmount float, IncrementCalculationTypeID varchar(50), IncrementCalculationTypeAmount float, IncrementAmount float, Note nvarchar(500)
Links: IncrementRequestID -> HrEmpIncrementRequest.ID

## HrEmpIncrementRequestRpt  (rows in demo: 0, MasterTableFlag)
Screens: Increment Request Rpt / شاشه تقرير طلب زيادة راتب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpID int, IncrementTypeID varchar(50)

## HrEmpIncrementRequestStatus  (rows in demo: 7, SetupTableFlag)
Screens: Increment Request Status / حالة طلب الزيادة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## HrEmpIncrementRequetTemp  (rows in demo: 0)
Screens: Employee Increment Request / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpNumber varchar(50), RequestDate datetime, EffectiveDate datetime, DescriptionEn varchar(250), RequestStatusID varchar(250), IncrementTypeID varchar(250), BasicSalaryIncrementAmount decimal(18,2), AllowancesIncrementAmount decimal(18,2), TotalIncrementAmount decimal(18,2)
Links: RptID -> HrEmpIncrementRequestRpt.ID

## HrEmpIncrementTypes  (rows in demo: 4, SetupTableFlag)
Screens: Increment Types / نوع زيادة راتب
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpInformationModifications  (rows in demo: 0)
Screens: Information Modification / تعديل المعلومات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), EmpID int, ModificationDate datetime, ModificationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NationalIDPrevious varchar(50), NationalID varchar(50), UserIDPrevious int, UserID int, FullNameEnPrevious nvarchar(500), FullNameEn nvarchar(500), FullNameArPrevious nvarchar(500), FullNameAr nvarchar(500), FirstNameArPrevious nvarchar(100), FirstNameAr nvarchar(100), SecondNameArPrevious nvarchar(100), SecondNameAr nvarchar(100), ThirdNameArPrevious nvarchar(100), ThirdNameAr nvarchar(100), FamilyNameArPrevious nvarchar(100), FamilyNameAr nvarchar(100), FirstNameEnPrevious nvarchar(100), FirstNameEn nvarchar(100), SecondNameEnPrevious nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEnPrevious nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEnPrevious nvarchar(100), FamilyNameEn nvarchar(100), NationalityIDPrevious varchar(5), NationalityID varchar(5), DateOfBirthPrevious datetime, DateOfBirth datetime, CountryOfBirthPrevious varchar(5), CountryOfBirth varchar(5), ReligionIDPrevious int, ReligionID int, GenderIDPrevious int, GenderID int, BloodTypeIDPrevious int, BloodTypeID int, MaritalStatusIDPrevious int, MaritalStatusID int, CalendarIDPrevious int, CalendarID int, AutoFillTimeSheetPrevious bit, AutoFillTimeSheet bit, TimeSheetManagerIDPrevious int, TimeSheetManagerID int, SalaryPaymentMethodIDPrevious int, SalaryPaymentMethodID int, SalaryTransferFeesAmountPrevious decimal(18,6), SalaryTransferFeesAmount decimal(18,6), SponsorIDPrevious int, SponsorID int, NonSmokerPrevious bit, NonSmoker bit, HomeCountryIDPrevious varchar(50), HomeCountryID varchar(50), HomeCountryAddressPrevious nvarchar(-1), HomeCountryAddress nvarchar(-1), HomeCountryPhonePrevious varchar(50), HomeCountryPhone varchar(50), HomeCountryMobilePrevious varchar(50), HomeCountryMobile varchar(50), HomeCountryEmailPrevious varchar(50), HomeCountryEmail varchar(50), WorkCountryIDPrevious varchar(50), WorkCountryID varchar(50), WorkCountryAddressPrevious nvarchar(-1), WorkCountryAddress nvarchar(-1), WorkCountryPhonePrevious varchar(50), WorkCountryPhone varchar(50), WorkCountryMobilePrevious varchar(50), WorkCountryMobile varchar(50), WorkCountryEmilPrevious varchar(50), WorkCountryEmil varchar(50), ImagePrevious varbinary, Image varbinary, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID

## HrEmpInformationReportDefinitions  (rows in demo: 0)
Screens: Employee Information Report Definitions / تعريفات تقرير معلومات الموظف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MenuPathEn varchar(-1), MenuPathAr varchar(-1), ProcedureName varchar(-1)

## HrEmpInformationReportRpt  (rows in demo: 0)
Screens: Employee Information Report Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), ReportDefinitionID int, StartWorkFromDate datetime, StartWorkToDate datetime, LayoffFromDate datetime, LayoffToDate datetime, EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), EmpStatus nvarchar(500), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), LayoffStatus varchar(250), LayoffStatusDescriptionEn nvarchar(-1), LayoffStatusDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1)

## HrEmpInformationReportTemp  (rows in demo: 0)
Screens: Employee Organization / معلومات الموظفين
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), NationalID varchar(50), EmpStatusID varchar(50), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), FullNameEn nvarchar(500), FullNameAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(50), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), CurrencyID varchar(4), UserID int, CalendarID int, TimesheetManagerID int, TMSCode varchar(50), RankID int, GradeID int, ContractNo varchar(50), ContractDate datetime, ContractTypeID int, ContractDurationID int, ContractDuration int, ContractStartDate datetime, ContractEndDate datetime, ContractValidUntil datetime, StartWorkDate datetime, PermanentDate datetime, BasicSalary decimal(18,6), TotalPackage decimal(18,6), BussTripGroupID int, LastCalculatedSalary datetime, LayoffDate datetime, LayoffReason nvarchar(1000), LayoffStatusID varchar(50), LayoffStatusDescriptionEn nvarchar(200), LayoffStatusDescriptionAr nvarchar(200), NationalityID varchar(5), DateOfBirth datetime, CountryOfBirth varchar(5), ReligionID int, GenderID int, BloodTypeID int, MaritalStatusID int, SponsorID int, SponsorDescriptionEn nvarchar(500), SponsorDescriptionAr nvarchar(500), HomeCountryID varchar(50), HomeCountryAddress nvarchar(-1), HomeCountryPhone varchar(50), HomeCountryMobile varchar(50), HomeCountryEmail varchar(50), WorkCountryID varchar(50), WorkCityID varchar(50), WorkCountryAddress nvarchar(-1), WorkCountryPhone varchar(50), WorkCountryMobile varchar(50), WorkCountryEmail varchar(50), SocialSecurityNumber varchar(50), SocialSecurityJoinDate datetime, SocialSecurityCanceledDate datetime, SocialSecurityNote varchar(250), EntryNo varchar(50), EntryDate datetime, EntryPortPassID int, ExitDate datetime, IqamaProfessionID int, IqamaProfessionDescriptionEn nvarchar(500), IqamaProfessionDescriptionAr nvarchar(500)
Links: RptID -> HrEmpInformationReportRpt.ID

## HrEmpLayoff  (rows in demo: 0)
Screens: Layoff / انهاء الخدمه
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RequestDate datetime, LayoffStatusID varchar(50), EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LayoffTypeID int, LayoffTypePeriodID int, LayoffDate datetime, Reason varchar(250), StartWorkDate datetime, ContractEndDate datetime, WorkDurationYear int, WorkDurationMonth int, WorkDurationDay int, ReferenceDocument varchar(50), ReferenceDate datetime, ProvisionID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: LayoffStatusID -> HrEmpLayoffStatus.ID; LayoffTypePeriodID -> HrEmpLayoffTypePeriods.ID; LayoffTypeID -> HrEmpLayoffTypes.ID; ProvisionID -> HrEmpProvisions.ID; EmpID -> HrEmpTable.ID

## HrEmpLayoffCancellation  (rows in demo: 0)
Screens: Layoff Cancellation / الغاء انهاء الخدمه
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CancellationStatusID varchar(50), CancellationDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LayoffID int, EmpID int, LayoffDate datetime, LayoffTypeID int, ProvisionID int, CancellationReason nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: LayoffID -> HrEmpLayoff.ID; CancellationStatusID -> HrEmpLayoffStatus.ID; LayoffTypeID -> HrEmpLayoffTypes.ID; ProvisionID -> HrEmpProvisions.ID; EmpID -> HrEmpTable.ID

## HrEmpLayoffStatus  (rows in demo: 11, SetupTableFlag)
Screens: Layoff Status / حالة الانهاء
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## HrEmpLayoffTypeAllowancePaid  (rows in demo: 0, SetupTableFlag)
Screens: Layoff Type Allowance Paid / أنواع بدلات االاستبعاد المدفوعة
Columns: ID int NOT NULL, CompanyID int, AllowanceTypeID int, LayoffTypeID int
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; LayoffTypeID -> HrEmpLayoffTypes.ID

## HrEmpLayoffTypePeriodSlices  (rows in demo: 0, SetupTableFlag)
Screens: Layoff Type Period Slices / شرائح فترات أنواع الاستبعاد
Columns: ID int NOT NULL, CompanyID int, LayoffTypeID int, LayoffTypePeriodID int, FromMonth int, ToMonth int, Percentage decimal(18,6), CancelPreviousSlice bit
Links: LayoffTypePeriodID -> HrEmpLayoffTypePeriods.ID; LayoffTypeID -> HrEmpLayoffTypes.ID

## HrEmpLayoffTypePeriods  (rows in demo: 0, SetupTableFlag)
Screens: Layoff Type Periods / فترات أنواع الاستبعاد
Columns: ID int NOT NULL, CompanyID int, LayoffTypeID int, FromMonth int, ToMonth int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)
Links: LayoffTypeID -> HrEmpLayoffTypes.ID

## HrEmpLayoffTypes  (rows in demo: 0, SetupTableFlag)
Screens: Layoff Types / انواع الاستبعاد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ShowInContract bit, EOSPaid bit, EOSPaidAfter int, AllowancePaidTypeID varchar(50), GenderID int, ContractTypeID int, ContractDurationID int, Note nvarchar(500)
Links: AllowancePaidTypeID -> HrGenAllowancePaidTypes.ID

## HrEmpLetterRecipient  (rows in demo: 0)
Screens: Employee Letter Recipient / مستلم طلبات الموظف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpLetterReportDefinitions  (rows in demo: 0, SetupTableFlag)
Screens: Employee Letter Report Definitions / تعريفات تقارير خطابات الموظفين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), MenuPathEn varchar(-1), MenuPathAr varchar(-1), ProcedureName varchar(-1), ApprovedByEmpID int

## HrEmpLetterReportRpt  (rows in demo: 0)
Screens: Employee Letter Report Prerequisite / متطلب خطابات الموظفين
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ReportDefinitionID int, TransDate datetime, Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(50), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr nvarchar(-1), EmpStatus varchar(250), EmpStatusDescriptionEn varchar(-1), EmpStatusDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr nvarchar(-1), CurrencyID varchar(4), LetterFromID int, LetterFromDescriptionEn nvarchar(-1), LetterFromDescriptionAr nvarchar(-1), LetterToID int, LetterToDescriptionEn nvarchar(-1), LetterToDescriptionAr nvarchar(-1), LetterProcedureID int, LetterProcedureDescriptionEn nvarchar(-1), LetterProcedureDescriptionAr nvarchar(-1), CountryID varchar(5), CityID int, ApprovedByEmpID int

## HrEmpLetterReportTemp  (rows in demo: 0)
Screens: Employee Letter Report / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), NationalID varchar(50), EmpCompanyID int, EmpCompanyDescriptionEn varchar(250), EmpCompanyDescriptionAr nvarchar(500), EmpStatusID varchar(50), EmpStatusDescriptionEn varchar(250), EmpStatusDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn varchar(250), OrgDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn varchar(250), PositionDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(50), ProjectDescriptionEn varchar(250), ProjectDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn varchar(250), NationalityDescriptionAr nvarchar(500), FullNameEn nvarchar(500), FullNameAr nvarchar(500), FirstNameEn nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEn nvarchar(100), FirstNameAr nvarchar(100), SecondNameAr nvarchar(100), ThirdNameAr nvarchar(100), FamilyNameAr nvarchar(100), ContractDuration int, ContractEndDate datetime, PermanentDate datetime, WorkingHours decimal(18,2), DateOfBirth datetime, CountryOfBirth varchar(5), GenderID int, IqamaProfessionID int, StartWorkDate datetime, BasicSalary decimal(18,6), TotalPackage decimal(18,6), LetterFromDescriptionEn nvarchar(-1), LetterFromDescriptionAr nvarchar(-1), LetterToDescriptionEn nvarchar(-1), LetterToDescriptionAr nvarchar(-1), LetterProcedureDescriptionEn nvarchar(-1), LetterProcedureDescriptionAr nvarchar(-1), CountryDescriptionEn nvarchar(-1), CountryDescriptionAr nvarchar(-1), CityDescriptionEn nvarchar(-1), CityDescriptionAr nvarchar(-1), ApprovedByEmpID int, ApprovedByEmpDescriptionEn nvarchar(500), ApprovedByEmpDescriptionAr nvarchar(500), ApprovedByPositionID int, ApprovedByPositionDescriptionEn varchar(250), ApprovedByPositionDescriptionAr nvarchar(500), C1DescriptionEn varchar(250), C2DescriptionEn varchar(250), C3DescriptionEn varchar(250), C4DescriptionEn varchar(250), C5DescriptionEn varchar(250), C6DescriptionEn varchar(250), C7DescriptionEn varchar(250), C8DescriptionEn varchar(250), C9DescriptionEn varchar(250), C10DescriptionEn varchar(250), C1DescriptionAr nvarchar(500), C2DescriptionAr nvarchar(500), C3DescriptionAr nvarchar(500), C4DescriptionAr nvarchar(500), C5DescriptionAr nvarchar(500), C6DescriptionAr nvarchar(500), C7DescriptionAr nvarchar(500), C8DescriptionAr nvarchar(500), C9DescriptionAr nvarchar(500), C10DescriptionAr nvarchar(500), C1Date datetime, C2Date datetime, C3Date datetime, C4Date datetime, C5Date datetime, C6Date datetime, C7Date datetime, C8Date datetime, C9Date datetime, C10Date datetime, C1Amount decimal(18,6), C2Amount decimal(18,6), C3Amount decimal(18,6), C4Amount decimal(18,6), C5Amount decimal(18,6), C6Amount decimal(18,6), C7Amount decimal(18,6), C8Amount decimal(18,6), C9Amount decimal(18,6), C10Amount decimal(18,6), Temp int
Links: RptID -> HrEmpLetterReportRpt.ID; EmpID -> HrEmpTable.ID

## HrEmpLetters  (rows in demo: 0)
Screens: Employee Letters / خطابات للموظفين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LetterRequestStatusID varchar(50), LetterRequestDate datetime, LetterRequestTypeID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SelfService bit, EmpLetterRecipientID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpLetterRecipientID -> HrEmpLetterRecipient.ID; LetterRequestStatusID -> HrEmpLettersStatus.ID; LetterRequestTypeID -> HrEmpLettersTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpLettersStatus  (rows in demo: 4, SetupTableFlag)
Screens: Employee Letters Status / حالة خطاب الموظفين
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrEmpLettersTypes  (rows in demo: 5, SetupTableFlag)
Screens: Employee Letters Types / أنواع خطابات الموظفين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrEmpNatureOfWork  (rows in demo: 2, SetupTableFlag)
Screens: HrEmpNatureOfWork / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpNoteLevels  (rows in demo: 3, SetupTableFlag)
Screens: Note Levels / درجة الاشعار
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## HrEmpNoteModificationStatus  (rows in demo: 7, SetupTableFlag)
Screens: Employee Note Modification Status / حالة تعديل اشعار الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## HrEmpNoteModificationTypes  (rows in demo: 2, SetupTableFlag)
Screens: Note Modification Types / انواع تعديل اشعار الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NoteStatusID varchar(50)

## HrEmpNoteModifications  (rows in demo: 0)
Screens: Note Modifications / تعديل ملاحظات الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, EmpNoteID int, NoteModificationTypeID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ModificationStatusID -> HrEmpNoteModificationStatus.ID; NoteModificationTypeID -> HrEmpNoteModificationTypes.ID; EmpNoteID -> HrEmpNotes.ID; EmpID -> HrEmpTable.ID

## HrEmpNoteStatus  (rows in demo: 9, SetupTableFlag)
Screens: Employee Note Status / حالة اشعار الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## HrEmpNoteTypes  (rows in demo: 0, SetupTableFlag)
Screens: Employee Note Types / أنواع إشعارات الموظف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), ValidationPeriod int, StopLoans bit, StopVacation bit, StopProvision bit, StopPayroll bit, StopClearance bit, StopFinalClearance bit, StopPayrollPayment bit, StopContractRenewal bit

## HrEmpNotes  (rows in demo: 0)
Screens: Employee Notes / ملاحظات الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), NoteDate datetime, NoteStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, NoteTypeID int, NoteLevelID varchar(50), ContractStartDate datetime, ContractEndDate datetime, StartWorkDate datetime, LastCalculatedSalary datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: NoteLevelID -> HrEmpNoteLevels.ID; NoteStatusID -> HrEmpNoteStatus.ID; NoteTypeID -> HrEmpNoteTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpNotesRpt  (rows in demo: 0)
Screens: Employee Notes Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, NoteTypes varchar(250), NoteTypesDescriptionEn nvarchar(-1), NoteTypesDescriptionAr nvarchar(-1), EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), NoteStatus varchar(250), NoteStatusDescriptionEn nvarchar(-1), NoteStatusDescriptionAr nvarchar(-1)

## HrEmpNotesTemp  (rows in demo: 0)
Screens: Employee Notes / ملاحظات الموظف
Columns: ID int NOT NULL, CompanyID int, RptID int, NoteCode varchar(50), NoteDate datetime, NoteStatusID varchar(50), EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NoteTypeID int, NoteTypesDescriptionEn nvarchar(-1), NoteTypesDescriptionAr nvarchar(-1), NoteLevelID varchar(50), ContractStartDate datetime, ContractEndDate datetime, StartWorkDate datetime, LastCalculatedSalary datetime

## HrEmpOnBehalfs  (rows in demo: 0, MasterTableFlag)
Screens: Employee On Behalfs / الموظف المناوب
Columns: ID int NOT NULL, CompanyID int, EmpID int NOT NULL, OnBehalfOfEmpID int NOT NULL, Note text
Links: EmpID -> HrEmpTable.ID; OnBehalfOfEmpID -> HrEmpTable.ID

## HrEmpParameter  (rows in demo: 1, SetupTableFlag)
Screens: Employee Parameters / متغيرات الموظف
Columns: ID int NOT NULL, CompanyID int, EmpSeqTypeID varchar(50), EmpSeqID int, ProjectID int, EmpBankWizardSeqID int, EmpBankGenerateWizardSeqID int, EmpNoteSeqID int, EmpNoteModificationSeqID int, EmpTransSeqID int, EmpTransJN int, EmpTransWizardSeqID int, EmpTransReScheduleSeqID int, EmpTransCancellationSeqID int, EmpTransSettlementSeqID int, EmpTransSettlementJN int, EmpSecondmentContractSeqID int, EmpContractModificationSeqID int, EmpInformationModificationSeqID int, EmpPositionModificationSeqID int, DependentModificationSeqID int, EmpEOSPaymentSeqID int, EmpLetterRequestSeqID int, EmpVacationBalanceAdjustmentSeqID int, EmpVacationBalanceAdjustmentReverseSeqID int, EmpVacationBalanceExtraDaysSeqID int, EmpVacationBalanceExtraDaysReverseSeqID int, EmpVacationEncashPaymentSeqID int, EmpIncrementRequestSeqID int, EmpServiceRequestSeqID int, SocialSecurityModificationSeqID int, DocumentModificationSeqID int, DocumentModificationWizardSeqID int, ProvisionSeqID int, ProvisionJN int, ProvisionReversSeqID int, InsuranceJournalSeqID int, InsuranceJN int, EmpCustodyItemSeqID int, EmpCustodyTransactionSeqID int, EmpCustodyRequestSeqID int, EmpCustodyReturnSeqID int, ClearanceSeqID int, ClearanceCancelSeqID int, ClearanceJN int, LayoffSeqID int, LayoffCancelSeqID int, FinalClearanceSeqID int, FinalClearanceCancelSeqID int, FinalClearanceJN int, BoardingOrderSeqID int, BoardingOrderJN int, BussTripSeqID int, BussTripReturnSeqID int, TrainingRequestSeqID int, AutomaticApprovalProvision bit, MinimumRequirementAge int, MaximumRequirementAge int, ContractTypeID int, ContractDurationID int, ContractDuration int, ProbationDurationID int, WorkingHours decimal(18,2), LeaveTypeID int, OverTimeTypeID int, VacationGroupID int, TicketAccruedPercentageToUsed int, LayoffTypeID int, BSDimensionalDistribution bit, TransTypeID varchar(50), BSPayrollReportCategoryID int, NonWorkPayrollReportCategoryID int, NonWorkDeductionTypeID int, LatePayrollReportCategoryID int
Links: EmpSeqTypeID -> HrEmpSeqTypes.ID

## HrEmpPaymentRequests  (rows in demo: 0)
Screens: Payment Request / طلب الدفع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ClaimDate datetime, ClaimStatusID varchar(50), EmpID int, OnBehalfOf int, ProjectID int, BusinessTripID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SiteID int, StoreID int, ExpenseLedgerAccountID int, PaymentOrderID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, CustodyAmount float, CustodyRemaining float, ExpenseAmount float, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount float, LedgerVoucherID varchar(50), SelfService bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: EmpID -> HrEmpTable.ID

## HrEmpPaymentTypes  (rows in demo: 0, SetupTableFlag)
Screens: Employee Payment Types / انواع دفع الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LedgerAccountID int, SystemType bit

## HrEmpPermanentDate  (rows in demo: 0)
Screens: Appointment  Date / تاريخ تثبيت الموظف
Columns: ID int NOT NULL, CompanyID int, TransStatusID varchar(50), EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractDate datetime, ContractStartDate datetime, StartWorkDate datetime, PermanentDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: TransStatusID -> AccountJournalStatus.ID; EmpID -> HrEmpTable.ID

## HrEmpPositionModificationTemp  (rows in demo: 0)
Screens: Employee Position Modification / تعديل منصب الموظف
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), NationalID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ModificationDate datetime, EmpCompanyIDPrevious int, PreviousEmpCompanyDescriptionEn nvarchar(500), PreviousEmpCompanyDescriptionAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgIDPrevious int, PreviousOrgDescriptionEn nvarchar(500), PreviousOrgDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleDescriptionEn nvarchar(500), JobRoleDescriptionAr nvarchar(500), PositionIDPrevious int, PreviousPositionDescriptionEn nvarchar(500), PreviousPositionDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), ProjectIDPrevious int, PreviousProjectDescriptionEn nvarchar(500), PreviousProjectDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), SecondmentContractIDPrevious int, PreviousSecondmentContractDescriptionEn nvarchar(500), PreviousSecondmentContractDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), CurrencyIDPrevious varchar(4), PreviousCurrencyDescriptionEn nvarchar(500), PreviousCurrencyDescriptionAr nvarchar(500), CurrencyID varchar(4), CurrencyDescriptionEn nvarchar(500), CurrencyDescriptionAr nvarchar(500)

## HrEmpPositionModificationTrans  (rows in demo: 0)
Screens: Position Modification Trans / حركات تعديل المسمى الوظيفي
Columns: ID int NOT NULL, CompanyID int, ModificationID int, Checked bit, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanyIDPrevious int, EmpCompanyID int, OrgIDPrevious int, OrgID int, PositionIDPrevious int, PositionID int, CurrencyIDPrevious varchar(4), CurrencyID varchar(4), EmpGroupIDPrevious int, EmpGroupID int, ProjectIDPrevious int, ProjectID int, SecondmentContractIDPrevious int, SecondmentContractID int, CalendarIDPrevious int, CalendarID int, TimesheetManagerIDPrevious int, TimesheetManagerID int, AutoFillTimeSheetPrevious bit, AutoFillTimeSheet bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: ModificationID -> HrEmpPositionModifications.ID; EmpID -> HrEmpTable.ID

## HrEmpPositionModifications  (rows in demo: 0)
Screens: Position Modifications / تعديل الوظيفة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ManualEntry bit, EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), Calendars varchar(250), TimesheetManagers varchar(250), EmpCompanyID int, OrgID int, PositionID int, CurrencyID varchar(4), EmpGroupID int, ProjectID int, SecondmentContractID int, CalendarID int, TimesheetManagerID int, AutoFillTimeSheet bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpPositionModificationsRpt  (rows in demo: 0)
Screens: Employee Position Modification Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpCompanies varchar(250), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), EmpCompaniesPrevious int, PreviousEmpCompaniesDescriptionEn nvarchar(-1), PreviousEmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), PreviousOrganizations varchar(250), PreviousOrganizationsDescriptionEn nvarchar(-1), PreviousOrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), PreviousProjects varchar(250), PreviousProjectsDescriptionEn nvarchar(-1), PreviousProjectsDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), PreviousPositions int, PreviousPositionsDescriptionEn nvarchar(-1), PreviousPositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), PreviousSecondmentContracts varchar(250), PreviousSecondmentContractsDescriptionEn nvarchar(-1), PreviousSecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), CurrenciesPrevious varchar(4), PreviousCurrenciesDescriptionEn nvarchar(-1), PreviousCurrenciesDescriptionAr nvarchar(-1)

## HrEmpPositions  (rows in demo: 0, MasterTableFlag)
Screens: Employee Position / منصب الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, PositionID int, FromDate datetime, ToDate datetime, Active bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(250)
Links: EmpID -> HrEmpTable.ID; PositionID -> HrOrgPositions.ID

## HrEmpProbationDurationDescription  (rows in demo: 0, SetupTableFlag)
Screens: Propation Duration Description / وصف فترة التجريب
Columns: ID int NOT NULL, CompanyID int, PropationDurationID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## HrEmpProbationDurations  (rows in demo: 0, SetupTableFlag)
Screens: Probation Durations / فترات التجربة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MinimumDuration int, MaximumDuration int

## HrEmpProvisionGrouping  (rows in demo: 0, MasterTableFlag)
Screens: Employee Provision Grouping / 
Columns: ID int NOT NULL, CompanyID int, ProvisionID int, ProvisionTypeID varchar(50), TransReferenceID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), AccrualLedgerAccountID int, ExpenseLedgerAccountID int, Note nvarchar(500)
Links: ProvisionID -> HrEmpProvisions.ID; JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID

## HrEmpProvisionTrans  (rows in demo: 0)
Screens: Provisions Trans / حركات المخصصات
Columns: ID int NOT NULL, CompanyID int, ProvisionID int, LayoffID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, ProvisionTypeID varchar(50), PreviousProvisionTransID int, PreviousProvisionDate datetime, PreviousLayoffTypeID int, PreviousLayoffTypePeriodID int, PreviousVacationTypeID int, PreviousVacationDaysInPeriod decimal(18,6), PreviousVacationDaysInMonth decimal(18,6), PreviousProvisionNumber decimal(18,6), PreviousProvisionAmount decimal(18,6), PreviousCanceledNumber decimal(18,6), PreviousCanceledAmount decimal(18,6), PreviousLastAccruedDate datetime, ProvisionDate datetime, LayoffTypeID int, LayoffTypePeriodID int, VacationTypeID int, VacationDaysInPeriod decimal(18,6), VacationDaysInMonth decimal(18,6), VacationAmountPerDay decimal(18,6), ProvisionNumber decimal(18,6), ProvisionAmount decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), CanceledNumber decimal(18,6), CanceledAmount decimal(18,6), AccrualLedgerAccountID int, ExpenseLedgerAccountID int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), BasicSalary decimal(18,6), TotalAllowance decimal(18,6), ProvisionReverseID int, ProvisionReverseDetailsID int, IsLastProvisionCalculated bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: LayoffID -> HrEmpLayoff.ID; ProvisionID -> HrEmpProvisions.ID; ProvisionTypeID -> HrEmpProvisionTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpProvisionTransDimensions  (rows in demo: 0)
Screens: HrEmpProvisionTransDimensions / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, ProvisionID int, ProvisionTransID int, ProjectID int, Amount decimal(18,6)
Links: ProvisionID -> HrEmpProvisions.ID; ProvisionTransID -> HrEmpProvisionTrans.ID; EmpID -> HrEmpTable.ID; ProjectID -> ProjectTable.ID

## HrEmpProvisionTransEOSSlices  (rows in demo: 0)
Screens: Provisions Trans EOS Slices / حركات مخصصات شرائح نهاية الخدمة
Columns: ID int NOT NULL, CompanyID int, LayoffTypeID int, EmpID int, FromMonth int, ToMonth int, ProvisionID int, ProvisionTransID int, Amount decimal(18,6), Days int, Percentage decimal(18,6), CancelPreviousSlice bit, BasicSalary decimal(18,6), TotalAllowance decimal(18,6), IsLastProvisionCalculated bit, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: LayoffTypeID -> HrEmpLayoffTypes.ID; ProvisionID -> HrEmpProvisions.ID; ProvisionTransID -> HrEmpProvisionTrans.ID; EmpID -> HrEmpTable.ID

## HrEmpProvisionTransTicketPeriods  (rows in demo: 0)
Screens: Employee Provision Trans Ticket Years / حركات مخصصات الموظف للتذاكر السنوية
Columns: ID int NOT NULL, CompanyID int, EmpID int, EmpDependentID int, EmpTicketBalanceID int, EmpTicketYearBalanceID int, ProvisionID int, ProvisionTransID int, ContractTicketsNumber int, YearDate datetime, FromDate datetime, ToDate datetime, PreviousAccruedNumber decimal(18,6), PreviousUsedNumber decimal(18,6), PreviousUsedAmount decimal(18,6), PreviousBalanceNumber decimal(18,6), PreviousBalanceAmount decimal(18,6), PreviousLastAccruedDate datetime, PreviousLastUsedDate datetime, AccruedPercentage int, AccruedNumber decimal(18,6), CanceledNumber decimal(18,6), CanceledAmount decimal(18,6), BalanceNumber decimal(18,6), BalanceAmount decimal(18,6), LastAccruedDate datetime, Settled bit, IsLastProvisionCalculated bit, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ProvisionID -> HrEmpProvisions.ID; ProvisionTransID -> HrEmpProvisionTrans.ID; EmpID -> HrEmpTable.ID

## HrEmpProvisionTransVacationPeriods  (rows in demo: 0)
Screens: Employee Provision Trans Vacation Periods / حركة مخصصات فترات الإجازة للموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, ProvisionID int, ProvisionTransID int, EmpVacationBalanceID int, EmpVacationBalancePeriodID int, FromDate datetime, ToDate datetime, EndPeriodDate datetime, VacationTypeID int, VacationDaysInPeriod decimal(18,6), VacationDaysInMonth decimal(18,6), PeriodDuration decimal(18,6), PreviousAccruedDays decimal(18,6), PreviousExtraDays decimal(18,6), PreviousUsedDays decimal(18,6), PreviousCanceledDays decimal(18,6), PreviousBalanceDays decimal(18,6), PreviousLastAccruedDate datetime, PreviousLastVacationDate datetime, AccruedDays decimal(18,6), CanceledDays decimal(18,6), BalanceDays decimal(18,6), LastAccruedDate datetime, PeriodClosed bit, IsLastProvisionCalculated bit, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ProvisionID -> HrEmpProvisions.ID; ProvisionTransID -> HrEmpProvisionTrans.ID; EmpID -> HrEmpTable.ID; VacationTypeID -> HrVacationTypes.ID

## HrEmpProvisionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Provision Types / انواع المخصصات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransTypeID varchar(50), TransID int, Active bit, PayrollReportCategoryID int, Note nvarchar(1000)
Links: TransTypeID -> HrGenTransactionsTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpProvisions  (rows in demo: 0)
Screens: Provisions / مخصصات الموظفين
Columns: ID int NOT NULL, CompanyID int, Code varchar(250), ProvisionDate datetime, ProvisionStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), ProvisionTypes varchar(250), LayoffID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: LayoffID -> HrEmpLayoff.ID

## HrEmpProvisionsReverse  (rows in demo: 0)
Screens: Provisions Reverse / عكس مخصصات الموظفين
Columns: ID int NOT NULL, CompanyID int, Code nvarchar(100), ReverseDate datetime, ReverseStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProvisionID int, ReversReason varchar(250), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), ProvisionTypes varchar(250), LayoffID int, LayoffCancelID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes nvarchar(500)
Links: LayoffID -> HrEmpLayoff.ID; LayoffCancelID -> HrEmpLayoffCancellation.ID; ProvisionID -> HrEmpProvisions.ID

## HrEmpProvisionsReverseDetails  (rows in demo: 0)
Screens: Provision Reverse Details / تفاصيل عكس المخصص
Columns: ID int NOT NULL, CompanyID int, Selected bit, ProvisionReverseID int, ProvisionID int, ProvisionTransID int, EmpID int, ProvisionTypeID varchar(50), PreviousProvisionTransID int, PreviousLayoffTypeID int, PreviousVacationTypeID int, PreviousProvisionDate datetime, PreviousProvisionNumber decimal(18,6), PreviousProvisionAmount decimal(18,6), PreviousLastAccruedDate datetime, LayoffTypeID int, VacationTypeID int, ProvisionDate datetime, ProvisionNumber decimal(18,6), ProvisionAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), ExpenseLedgerAccountID int, AccrualLedgerAccountID int, Note nvarchar(1000)
Links: ProvisionID -> HrEmpProvisions.ID; ProvisionReverseID -> HrEmpProvisionsReverse.ID; ProvisionTransID -> HrEmpProvisionTrans.ID; ProvisionTypeID -> HrEmpProvisionTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpReportingManager  (rows in demo: 0, MasterTableFlag)
Screens: Employee Reporting Manager / المدير المباشر للموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, LoanManagerID int, VacationManagerID int, TMSManagerID int, OvertimeManagerID int, IncrementAndBonuce int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), LetterRequestManagerID int, ServiceReportingManagerID int, Date datetime, CreatedUser varchar(50), CreatedDate datetime
Links: EmpID -> HrEmpTable.ID; TMSManagerID -> HrEmpTable.ID

## HrEmpReportingManagerLogs  (rows in demo: 0)
Screens: Employee Reporting Manager Logs / سجلات المدير المباشر للموظف
Columns: ID int NOT NULL, CompanyID int, EmpReportingID int, EmpID int, ReportingManagerID int, ReportingType varchar(50), Status varchar(50), CreatedUser varchar(50), CreatedDate datetime

## HrEmpResignationRequest  (rows in demo: 0)
Screens: Resignation Request / طلب إستقالة
Columns: ID int NOT NULL, CompanyID int, RequestDate datetime, ResignationStatusID varchar(50), ResignationTypeID int, ResignationReason varchar(250), DescriptionEn varchar(250), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(250), EmpID int, LastWorkingDate datetime
Links: ResignationTypeID -> HrEmpResignationTypes.ID

## HrEmpResignationTypes  (rows in demo: 2, SetupTableFlag)
Screens: Employee Resignation Types / أنواع استقالة الموظف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpSalaryReportDefinitionColumns  (rows in demo: 0)
Screens: Employee Salary Information Definition Columns / 
Columns: ID int NOT NULL, CompanyID int, ReportDefinitionID int, Active bit, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Bold bit, Italic bit, UnderLine bit, Size int, Color varchar(50), AllowanceTypes varchar(250), DeductionTypes varchar(250), ReportDefinitionColumns varchar(250), Allowances bit, Deductions bit

## HrEmpSalaryReportDefinitions  (rows in demo: 0)
Screens: Employee Salary Report Definitions / تعريف تقرير رواتب الموظف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MenuPathEn varchar(-1), MenuPathAr varchar(-1)

## HrEmpSalaryReportRpt  (rows in demo: 0)
Screens: Employee Salary Report Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), ReportDefinitionID int, StartWorkFromDate datetime, StartWorkToDate datetime, EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), EmpStatus nvarchar(500), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), GenderID int, MaritalStatusID int

## HrEmpSalaryReportTemp  (rows in demo: 0)
Screens: Employee Salary / 
Columns: ID int NOT NULL, CompanyID int, RptID int NOT NULL, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), DateOfBirth datetime, CountryOfBirth varchar(5), GenderID int, GenderDescriptionEn nvarchar(500), GenderDescriptionAr nvarchar(500), MaritalStatusID int, MaritalStatusDescriptionEn nvarchar(500), MaritalStatusDescriptionAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), EmpStatusID nvarchar(500), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), SponsorID int, SponsorDescriptionEn nvarchar(500), SponsorDescriptionAr nvarchar(500), PaymentMethodID int, PaymentMethodDescriptionEn nvarchar(500), PaymentMethodDescriptionAr nvarchar(500), EmpBankTypeID int, EmpBankTypeDescriptionEn nvarchar(500), EmpBankTypeDescriptionAr nvarchar(500), ContractStartDate datetime, ContractEndDate datetime, StartWorkDate datetime, BasicSalary decimal(18,6), TotalPackage decimal(18,6), NetTotalPackage decimal(18,6), HourlyRate decimal(18,6), CostPerHour decimal(18,6), LastCalculatedSalary datetime, A1DescriptionEn nvarchar(500), A1DescriptionAr nvarchar(500), A1Amount decimal(18,6), A1Bold bit, A1Italic bit, A1UnderLine bit, A1Size int, A1Color varchar(50), A2DescriptionEn nvarchar(500), A2DescriptionAr nvarchar(500), A2Amount decimal(18,6), A2Bold bit, A2Italic bit, A2UnderLine bit, A2Size int, A2Color varchar(50), A3DescriptionEn nvarchar(500), A3DescriptionAr nvarchar(500), A3Amount decimal(18,6), A3Bold bit, A3Italic bit, A3UnderLine bit, A3Size int, A3Color varchar(50), A4DescriptionEn nvarchar(500), A4DescriptionAr nvarchar(500), A4Amount decimal(18,6), A4Bold bit, A4Italic bit, A4UnderLine bit, A4Size int, A4Color varchar(50), A5DescriptionEn nvarchar(500), A5DescriptionAr nvarchar(500), A5Amount decimal(18,6), A5Bold bit, A5Italic bit, A5UnderLine bit, A5Size int, A5Color varchar(50), A6DescriptionEn nvarchar(500), A6DescriptionAr nvarchar(500), A6Amount decimal(18,6), A6Bold bit, A6Italic bit, A6UnderLine bit, A6Size int, A6Color varchar(50), A7DescriptionEn nvarchar(500), A7DescriptionAr nvarchar(500), A7Amount decimal(18,6), A7Bold bit, A7Italic bit, A7UnderLine bit, A7Size int, A7Color varchar(50), A8DescriptionEn nvarchar(500), A8DescriptionAr nvarchar(500), A8Amount decimal(18,6), A8Bold bit, A8Italic bit, A8UnderLine bit, A8Size int, A8Color varchar(50), A9DescriptionEn nvarchar(500), A9DescriptionAr nvarchar(500), A9Amount decimal(18,6), A9Bold bit, A9Italic bit, A9UnderLine bit, A9Size int, A9Color varchar(50), A10DescriptionEn nvarchar(500), A10DescriptionAr nvarchar(500), A10Amount decimal(18,6), A10Bold bit, A10Italic bit, A10UnderLine bit, A10Size int, A10Color varchar(50), A11DescriptionEn nvarchar(500), A11DescriptionAr nvarchar(500), A11Amount decimal(18,6), A11Bold bit, A11Italic bit, A11UnderLine bit, A11Size int, A11Color varchar(50), A12DescriptionEn nvarchar(500), A12DescriptionAr nvarchar(500), A12Amount decimal(18,6), A12Bold bit, A12Italic bit, A12UnderLine bit, A12Size int, A12Color varchar(50), A13DescriptionEn nvarchar(500), A13DescriptionAr nvarchar(500), A13Amount decimal(18,6), A13Bold bit, A13Italic bit, A13UnderLine bit, A13Size int, A13Color varchar(50), A14DescriptionEn nvarchar(500), A14DescriptionAr nvarchar(500), A14Amount decimal(18,6), A14Bold bit, A14Italic bit, A14UnderLine bit, A14Size int, A14Color varchar(50), A15DescriptionEn nvarchar(500), A15DescriptionAr nvarchar(500), A15Amount decimal(18,6), A15Bold bit, A15Italic bit, A15UnderLine bit, A15Size int, A15Color varchar(50), A16DescriptionEn nvarchar(500), A16DescriptionAr nvarchar(500), A16Amount decimal(18,6), A16Bold bit, A16Italic bit, A16UnderLine bit, A16Size int, A16Color varchar(50), A17DescriptionEn nvarchar(500), A17DescriptionAr nvarchar(500), A17Amount decimal(18,6), A17Bold bit, A17Italic bit, A17UnderLine bit, A17Size int, A17Color varchar(50), A18DescriptionEn nvarchar(500), A18DescriptionAr nvarchar(500), A18Amount decimal(18,6), A18Bold bit, A18Italic bit, A18UnderLine bit, A18Size int, A18Color varchar(50), A19DescriptionEn nvarchar(500), A19DescriptionAr nvarchar(500), A19Amount decimal(18,6), A19Bold bit, A19Italic bit, A19UnderLine bit, A19Size int, A19Color varchar(50), A20DescriptionEn nvarchar(500), A20DescriptionAr nvarchar(500), A20Amount decimal(18,6), A20Bold bit, A20Italic bit, A20UnderLine bit, A20Size int, A20Color varchar(50), AllowanceDescriptionEn nvarchar(500), AllowanceDescriptionAr nvarchar(500), AllowanceAmount decimal(18,6), AllowanceBold bit, AllowanceItalic bit, AllowanceUnderLine bit, AllowanceSize int, AllowanceColor varchar(50), D1DescriptionEn nvarchar(500), D1DescriptionAr nvarchar(500), D1Amount decimal(18,6), D1Bold bit, D1Italic bit, D1UnderLine bit, D1Size int, D1Color varchar(50), D2DescriptionEn nvarchar(500), D2DescriptionAr nvarchar(500), D2Amount decimal(18,6), D2Bold bit, D2Italic bit, D2UnderLine bit, D2Size int, D2Color varchar(50), D3DescriptionEn nvarchar(500), D3DescriptionAr nvarchar(500), D3Amount decimal(18,6), D3Bold bit, D3Italic bit, D3UnderLine bit, D3Size int, D3Color varchar(50), D4DescriptionEn nvarchar(500), D4DescriptionAr nvarchar(500), D4Amount decimal(18,6), D4Bold bit, D4Italic bit, D4UnderLine bit, D4Size int, D4Color varchar(50), D5DescriptionEn nvarchar(500), D5DescriptionAr nvarchar(500), D5Amount decimal(18,6), D5Bold bit, D5Italic bit, D5UnderLine bit, D5Size int, D5Color varchar(50), D6DescriptionEn nvarchar(500), D6DescriptionAr nvarchar(500), D6Amount decimal(18,6), D6Bold bit, D6Italic bit, D6UnderLine bit, D6Size int, D6Color varchar(50), D7DescriptionEn nvarchar(500), D7DescriptionAr nvarchar(500), D7Amount decimal(18,6), D7Bold bit, D7Italic bit, D7UnderLine bit, D7Size int, D7Color varchar(50), D8DescriptionEn nvarchar(500), D8DescriptionAr nvarchar(500), D8Amount decimal(18,6), D8Bold bit, D8Italic bit, D8UnderLine bit, D8Size int, D8Color varchar(50), D9DescriptionEn nvarchar(500), D9DescriptionAr nvarchar(500), D9Amount decimal(18,6), D9Bold bit, D9Italic bit, D9UnderLine bit, D9Size int, D9Color varchar(50), D10DescriptionEn nvarchar(500), D10DescriptionAr nvarchar(500), D10Amount decimal(18,6), D10Bold bit, D10Italic bit, D10UnderLine bit, D10Size int, D10Color varchar(50), D11DescriptionEn nvarchar(500), D11DescriptionAr nvarchar(500), D11Amount decimal(18,6), D11Bold bit, D11Italic bit, D11UnderLine bit, D11Size int, D11Color varchar(50), D12DescriptionEn nvarchar(500), D12DescriptionAr nvarchar(500), D12Amount decimal(18,6), D12Bold bit, D12Italic bit, D12UnderLine bit, D12Size int, D12Color varchar(50), D13DescriptionEn nvarchar(500), D13DescriptionAr nvarchar(500), D13Amount decimal(18,6), D13Bold bit, D13Italic bit, D13UnderLine bit, D13Size int, D13Color varchar(50), D14DescriptionEn nvarchar(500), D14DescriptionAr nvarchar(500), D14Amount decimal(18,6), D14Bold bit, D14Italic bit, D14UnderLine bit, D14Size int, D14Color varchar(50), D15DescriptionEn nvarchar(500), D15DescriptionAr nvarchar(500), D15Amount decimal(18,6), D15Bold bit, D15Italic bit, D15UnderLine bit, D15Size int, D15Color varchar(50), D16DescriptionEn nvarchar(500), D16DescriptionAr nvarchar(500), D16Amount decimal(18,6), D16Bold bit, D16Italic bit, D16UnderLine bit, D16Size int, D16Color varchar(50), D17DescriptionEn nvarchar(500), D17DescriptionAr nvarchar(500), D17Amount decimal(18,6), D17Bold bit, D17Italic bit, D17UnderLine bit, D17Size int, D17Color varchar(50), D18DescriptionEn nvarchar(500), D18DescriptionAr nvarchar(500), D18Amount decimal(18,6), D18Bold bit, D18Italic bit, D18UnderLine bit, D18Size int, D18Color varchar(50), D19DescriptionEn nvarchar(500), D19DescriptionAr nvarchar(500), D19Amount decimal(18,6), D19Bold bit, D19Italic bit, D19UnderLine bit, D19Size int, D19Color varchar(50), D20DescriptionEn nvarchar(500), D20DescriptionAr nvarchar(500), D20Amount decimal(18,6), D20Bold bit, D20Italic bit, D20UnderLine bit, D20Size int, D20Color varchar(50), DeductionDescriptionEn nvarchar(500), DeductionDescriptionAr nvarchar(500), DeductionAmount decimal(18,6), DeductionBold bit, DeductionItalic bit, DeductionUnderLine bit, DeductionSize int, DeductionColor varchar(50), NetDescriptionEn nvarchar(500), NetDescriptionAr nvarchar(500), NetAmount decimal(18,6), NetBold bit, NetItalic bit, NetUnderLine bit, NetSize int, NetColor varchar(50), Temp int
Links: RptID -> HrEmpSalaryReportRpt.ID; JobRoleCategoryID -> HrJobRoleCategories.ID

## HrEmpSecondmentContractDetails  (rows in demo: 0)
Screens: Secondment Contract Details / 
Columns: ID int NOT NULL, CompanyID int, SecondmentContractID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime
Links: SecondmentContractID -> HrEmpSecondmentContracts.ID; EmpID -> HrEmpTable.ID

## HrEmpSecondmentContracts  (rows in demo: 0)
Screens: Secondment Contracts / عقود الإعارة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ContractDate datetime, ContractStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrgID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, ContractStartDate datetime, ContractEndDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpSeqTypes  (rows in demo: 3, SetupTableFlag)
Screens: Employee Sequence Types / انواع تسلسل الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500)

## HrEmpServiceRequest  (rows in demo: 0)
Screens: Service Journal / قيد الخدمة; Service Requests / طلب خدمة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ServiceRequestDate datetime, ServiceRequestStatusID varchar(50), EmpID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), ServiceRequestTypeID int, LedgerAccountID int, LastServiceRequestDate datetime, FixedConfiguration bit, AllowanceTypeID int, DeductionTypeID int, CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), Amount decimal(18,6), PayrollReportCategoryID int, ReferenceDocument varchar(50), ReferenceDate datetime, PaymentOrderID int, SelfService bit, EmpTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; ServiceRequestStatusID -> HrEmpServiceRequestStatus.ID; ServiceRequestTypeID -> HrEmpServiceRequestTypes.ID; EmpID -> HrEmpTable.ID; EmpTransID -> HrEmpTransactions.ID; CalculationTypeID -> HrGenCalculationTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpServiceRequestStatus  (rows in demo: 7, SetupTableFlag)
Screens: Employee Service Request Status / حالة طلب الخدمة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrEmpServiceRequestTypes  (rows in demo: 0, SetupTableFlag)
Screens: Service Request Types / انواع طلبات الخدمة
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), AllowanceTypeID int, DeductionTypeID int, CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), LedgerAccountID int, WaitingPeriodTypeID varchar(50), WaitingPeriodValue int, FixedConfiguration bit, EnforceAttachment bit, Active bit
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; CalculationTypeID -> HrGenCalculationTypes.ID

## HrEmpSocialSecurity  (rows in demo: 0, MasterTableFlag)
Screens: Employee Social Security / الضمان الاجتماعى للموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, FromDate datetime, ToDate datetime, Salary decimal(18,6), Active bit
Links: EmpID -> HrEmpTable.ID

## HrEmpSocialSecurityDetails  (rows in demo: 0, MasterTableFlag)
Screens: Employee Social Security Details / تفاصيل الضمان الاجتماعى للموظف
Columns: ID int NOT NULL, CompanyID int, SocialSecurityID int, EmpID int, FromDate datetime, ToDate datetime, Salary decimal(18,6), SocialSecurityTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), PaidByCompanyAmount decimal(18,6), PaidByEmployeeAmount decimal(18,6), Active bit
Links: SocialSecurityID -> HrEmpSocialSecurity.ID; SocialSecurityTypeID -> HrEmpSocialSecurityTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpSocialSecurityModificationTrans  (rows in demo: 0)
Screens: Social Security Modifications Trans / حركات تعديل الضمان الاجتماعى
Columns: ID int NOT NULL, CompanyID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SocialSecurityID int, ModificationID int, ModificationTypeID varchar(50), SocialSecurityNumberPrevious varchar(50), SocialSecurityNumber varchar(50), FromDatePrevious datetime, ToDatePrevious datetime, FromDate datetime, SalaryPrevious decimal(18,6), Salary decimal(18,6), SocialSecurityCanceledDate datetime, OriginalEmpID int, ValidateCheck bit, ValidateNote nvarchar(3000), Note nvarchar(500)
Links: ModificationID -> HrEmpSocialSecurityModifications.ID; ModificationTypeID -> HrEmpSocialSecurityModificationTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpSocialSecurityModificationTransDetails  (rows in demo: 0)
Screens: Social Security Modification Trans Details / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, SocialSecurityID int, SocialSecurityDetailsID int, ModificationID int, ModificationTransID int, SocialSecurityTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalaryPrevious decimal(18,6), AmountPrevious decimal(18,6), PaidByCompanyAmountPrevious decimal(18,6), PaidByEmployeeAmountPrevious decimal(18,6), Salary decimal(18,6), Amount decimal(18,6), PaidByCompanyAmount decimal(18,6), PaidByEmployeeAmount decimal(18,6), Active bit, ValidateCheck bit, ValidateNote nvarchar(3000)
Links: SocialSecurityID -> HrEmpSocialSecurity.ID; ModificationID -> HrEmpSocialSecurityModifications.ID; ModificationTransID -> HrEmpSocialSecurityModificationTrans.ID; SocialSecurityTypeID -> HrEmpSocialSecurityTypes.ID; EmpID -> HrEmpTable.ID

## HrEmpSocialSecurityModificationTypes  (rows in demo: 3, SetupTableFlag)
Screens: Social Security Modification Types / أنواع تعديل الضمان الاجتماعي
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpSocialSecurityModifications  (rows in demo: 0)
Screens: Social Security Modifications / تعديلات الضمان الاجتماعى
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, ModificationStatusID varchar(50), ModificationTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(-1), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), ManualEntry bit, AddAllActiveType bit, SameSalaryPrevious bit, FromDateAsStartWorkDate bit, ToDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ModificationStatusID -> HrEmpContractModificationStatus.ID; ModificationTypeID -> HrEmpSocialSecurityModificationTypes.ID

## HrEmpSocialSecurityReportRpt  (rows in demo: 0)
Screens: Employee Social Security Prerequsite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), SocialSecurityTypes varchar(50), SocialSecurityTypeDescriptionEn nvarchar(-1), SocialSecurityTypeDescriptionAr nvarchar(-1)

## HrEmpSocialSecurityReportTemp  (rows in demo: 0)
Screens: Employee Social Security / 
Columns: ID int NOT NULL, CompanyID int, RptID int, FromDate datetime, ToDate datetime, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), SocialSecurityTypeID int, SocialSecurityTypeDescriptionEn nvarchar(-1), SocialSecurityTypeDescriptionAr nvarchar(-1), SocialSecuritySalary decimal(18,6), SocialSecurityAmount decimal(18,6), SocialSecurityPaidByCompanyAmount decimal(18,6), SocialSecurityPaidByEmployeeAmount decimal(18,6)

## HrEmpSocialSecuritySummaryRpt  (rows in demo: 0)
Screens: Employee Social Security Summary Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(-1), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), SocialSecurityTypes varchar(50), SocialSecurityTypeDescriptionEn nvarchar(-1), SocialSecurityTypeDescriptionAr nvarchar(-1)

## HrEmpSocialSecuritySummaryTemp  (rows in demo: 0)
Screens: Employee Social Security Summary / 
Columns: ID int NOT NULL, CompanyID int, RptID int, FromDate datetime, ToDate datetime, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), SocialSecurityTypeID int, SocialSecurityTypeDescriptionEn nvarchar(-1), SocialSecurityTypeDescriptionAr nvarchar(-1), SocialSecuritySalary decimal(18,6), SocialSecurityAmount decimal(18,6), SocialSecurityPaidByCompanyAmount decimal(18,6), SocialSecurityPaidByEmployeeAmount decimal(18,6)

## HrEmpSocialSecurityTemp  (rows in demo: 0)
Screens: Employee Social Security / 
Columns: ID int NOT NULL, CompanyID int, RptID int NOT NULL, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), EmpStatusID nvarchar(500), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), StartWorkDate datetime, BasicSalary decimal(18,6), SocialSecurityTypes varchar(50), PaidByEmployeePercentage int, PaidByCompanyPercentage int

## HrEmpSocialSecurityTypeAllowancePaid  (rows in demo: 1, SetupTableFlag)
Screens: Social Security Type Allowance Paid / 
Columns: ID int NOT NULL, CompanyID int, AllowanceTypeID int, SocialSecurityTypeID int
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; SocialSecurityTypeID -> HrEmpSocialSecurityTypes.ID

## HrEmpSocialSecurityTypes  (rows in demo: 3, SetupTableFlag)
Screens: Social Security Types / أنواع الضمان الاجتماعي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MaximumAge int, Nationalities varchar(250), MaximumSalary int, SocialSecurityDay int, BasicSalaryPaid bit, AllowancePaidTypeID varchar(50), Percentage decimal(18,2), PaidByCompanyPercentage decimal(18,2), PaidByEmployeePercentage decimal(18,2), AllowanceTypeID int, DeductionTypeID int, TransTypeID varchar(50), PayrollReportCategoryID int, Active bit, DefaultFlag bit
Links: PayrollReportCategoryID -> HrPayrollReportCategories.ID; AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; TransTypeID -> HrGenTransactionsTypes.ID

## HrEmpStartWorkDate  (rows in demo: 0)
Screens: Start Work Date / تاريخ مباشرة الموظف
Columns: ID int NOT NULL, CompanyID int, TransStatusID varchar(50), EmpID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), OrgID int, PositionID int, ProjectID int, ContractDate datetime, ContractStartDate datetime, StartWorkDate datetime, StartWorkDateWizardID int, StartWorkDateWizardTransID int, CreatedUser varchar(50), CreatedDate datetime, PostedUser varchar(50), PostedDate datetime, Note nvarchar(500)
Links: TransStatusID -> AccountJournalStatus.ID; StartWorkDateWizardID -> HrEmpStartWorkDateWizard.ID; StartWorkDateWizardTransID -> HrEmpStartWorkDateWizardTrans.ID; EmpID -> HrEmpTable.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; ProjectID -> ProjectTable.ID

## HrEmpStartWorkDateWizard  (rows in demo: 0)
Screens: Start Work Date Wizard / معالج تاريخ مباشرة العمل
Columns: ID int NOT NULL, CompanyID int, TransStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StartWorkDate datetime, EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpStartWorkDateWizardTrans  (rows in demo: 0)
Screens: Start Work Date Wizard Trans / حركات معالج تاريخ مباشرة العمل
Columns: ID int NOT NULL, CompanyID int, StartWorkDateWizardID int, Checked bit, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpStatusID varchar(50), EmpCompanyID int, OrgID int, PositionID int, CurrencyID varchar(4), ProjectID int, ContractDate datetime, ContractStartDate datetime, StartWorkDate datetime, Note nvarchar(500)
Links: StartWorkDateWizardID -> HrEmpStartWorkDateWizard.ID; EmpID -> HrEmpTable.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; ProjectID -> ProjectTable.ID

## HrEmpStatementRpt  (rows in demo: 0)
Screens: Employee Statement Prerequisite / ; My Employee Statement Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, TransPeriodRangeID varchar(50), TransFromDate datetime, TransToDate datetime, StatementTypes varchar(250), StatementTypesDescriptionEn nvarchar(-1), StatementTypesDescriptionAr nvarchar(-1), EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), StatementStatus varchar(250), StatementStatusDescriptionEn nvarchar(-1), StatementStatusDescriptionAr nvarchar(-1), LoanTypes varchar(250), LoanTypesDescriptionEn nvarchar(-1), LoanTypesDescriptionAr nvarchar(-1), AllowanceTypes varchar(250), AllowanceTypesDescriptionEn nvarchar(-1), AllowanceTypesDescriptionAr nvarchar(-1), DeductionTypes varchar(250), DeductionTypesDescriptionEn nvarchar(-1), DeductionTypesDescriptionAr nvarchar(-1), ShowNonSettledOnly bit, Summary bit, GroupByStatementTypes bit

## HrEmpStatementTemp  (rows in demo: 0)
Screens: Employee Statement / كشف الموظف
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), StatementTypeID varchar(50), StatementTypeDescriptionEn nvarchar(500), StatementTypeDescriptionAr nvarchar(500), ReferenceTypeID int, ReferenceTypeDescriptionEn nvarchar(500), ReferenceTypeDescriptionAr nvarchar(500), ReferenceID int, ReferenceCode varchar(50), ReferenceDate datetime, ReferenceDescriptionEn nvarchar(500), ReferenceDescriptionAr nvarchar(500), ReferenceStatusID varchar(50), ReferenceStatusDescriptionEn nvarchar(500), ReferenceStatusDescriptionAr nvarchar(500), ReferenceAmount decimal(18,6), ReferenceSettled decimal(18,6), ReferenceRemaining decimal(18,6), ReferenceInstallmentStartDate datetime, ReferenceInstallmentNumber int, ReferenceInstallmentAmount decimal(18,6), ReferenceTransID int, ReferenceTransCode varchar(50), ReferenceTransDate datetime, ReferenceTransDescriptionEn nvarchar(500), ReferenceTransDescriptionAr nvarchar(500), ReferenceTransStatusID varchar(50), ReferenceTransStatusDescriptionEn nvarchar(500), ReferenceTransStatusDescriptionAr nvarchar(500), ReferenceTransAmount decimal(18,6), ReferenceTransSettled decimal(18,6), ReferenceTransRemaining decimal(18,6), CurrencyID varchar(4), CurrencyDescriptionEn nvarchar(500), CurrencyDescriptionAr nvarchar(500), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), LedgerAccountID int, LedgerAccountDescriptionEn nvarchar(500), LedgerAccountDescriptionAr nvarchar(500), VoucherID varchar(50), Temp bit
Links: RptID -> HrEmpStatementRpt.ID

## HrEmpStatementTypes  (rows in demo: 7, SetupTableFlag)
Screens: HrEmpStatementTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrEmpStatus  (rows in demo: 5, SetupTableFlag)
Screens: Employee Status / حالة الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrEmpTable  (rows in demo: 131, MasterTableFlag)
Screens: Employee / الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), NationalID varchar(50), EmpStatusID varchar(50), FullNameEn nvarchar(500), FullNameAr nvarchar(500), EmpCompanyID int, OrgID int, PositionID int, EmpGroupID int, TrioLogisticsTypeID int, ProjectID int, CurrencyID varchar(4), UserID int, FirstNameEn nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEn nvarchar(100), FirstNameAr nvarchar(100), SecondNameAr nvarchar(100), ThirdNameAr nvarchar(100), FamilyNameAr nvarchar(100), PayrollSuspended bit, UnderLayoffProcessing bit, CalendarID int, AutoFillTimeSheet bit, TimesheetManagerID int, TMSCode varchar(50), AllowWebCheckin bit, RankID int, GradeID int, GradeUpdated bit, ContractNo varchar(50), ContractDate datetime, ContractTypeID int, ContractDurationID int, ContractDuration int, ContractStartDate datetime, ContractEndDate datetime, ContractValidUntil datetime, StartWorkDateExpected datetime, StartWorkDate datetime, ProbationDurationID int, PermanentDate datetime, BasicSalary decimal(18,6), TotalPackage decimal(18,6), WorkingHours decimal(18,2), HourlyRate decimal(18,6), CostPerHour decimal(18,6), BussTripGroupID int, LeaveTypeID int, OverTimeTypeID int, LayoffTypeID int, VacationGroupID int, InsuranceClassID int, InsurancePercentage decimal(18,3), TicketsNumber int, TicketRouteDestinationID int, TicketClassID int, TicketsEveryYears int, TicketsAllowEncash bit, TicketsFixedPaidAmount decimal(18,6), TicketsPaidPercentage int, EOSDaysDuration int, EOSAmountDuration decimal(18,6), EOSLastDateCalculation datetime, EOSExcludedDuration int, EOSPaid decimal(18,6), EOSLastPaidDate datetime, LastUpdate datetime, LastCalculatedSalary datetime, LayoffDate datetime, NationalityID varchar(5), DateOfBirth datetime, CountryOfBirth varchar(5), ReligionID int, GenderID int, BloodTypeID int, MaritalStatusID int, SponsorID int, HomeCountryID varchar(5), HomeCountryAddress nvarchar(-1), HomeCountryPhone varchar(50), HomeCountryMobile varchar(50), HomeCountryEmail varchar(50), WorkCountryID varchar(5), WorkCityID int, WorkCountryAddress nvarchar(-1), WorkCountryPhone varchar(50), WorkCountryMobile varchar(50), WorkCountryEmail varchar(50), SocialSecurityNumber varchar(50), SocialSecurityJoinDate datetime, SocialSecurityCanceledDate datetime, SocialSecurityNote varchar(250), EntryNo varchar(50), EntryDate datetime, EntryPortPassID int, ExitDate datetime, TaxGroupID int, SalaryPaymentMethodID int, SalaryTransferFeesAmount decimal(18,6), IqamaProfessionID int, TicketsBalanceNumber int, TicketsBalanceAmount decimal(18,6), LayoffID int, FinalClearanceID int, NonSmoker bit, ApplicantID int, InterviewID int, Image varbinary, TriotracerGroupID int, AutoCheckEveryMinutes int, UserBranchValidation bit, WorkAtHome bit, HomeMapUrl varchar(-1), TimeZone varchar(200), Note nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, SOSAllowed bit, AllowOffline bit, EnforceBracode bit
Links: SalaryPaymentMethodID -> CashPaymentMethods.ID; CurrencyID -> Currencies.ID; EmpStatusID -> HrEmpStatus.ID; SponsorID -> HrGenSponsors.ID; TicketClassID -> HrTicketClass.ID

## HrEmpTaxRpt  (rows in demo: 0, MasterTableFlag)
Screens: Employee Tax Prerequisite / متطلب ضريبة دخل الموظف
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(250), CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate date, ToDate date, Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr nvarchar(-1), EmpTaxTypes varchar(250), EmpTaxTypesDescriptionEn varchar(-1), EmpTaxTypesDescriptionAr nvarchar(-1)

## HrEmpTaxTemp  (rows in demo: 0)
Screens: Employee Tax / 
Columns: ID int NOT NULL, CompanyID int NOT NULL, RptID int, EmpID int, FromDate datetime, ToDate datetime, PeriodYear varchar(5), PeriodMonth nvarchar(100), DescriptionEn varchar(250), DescriptionAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), FirstNameAr nvarchar(100), SecondNameAr nvarchar(100), ThirdNameAr nvarchar(100), FamilyNameAr nvarchar(100), FirstNameEn nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEn nvarchar(100), NationalID varchar(50), NationalityID varchar(5), NationalityDescriptionEn varchar(250), NationalityDescriptionAr nvarchar(500), StartWorkDate datetime, LayoffDate datetime, CompanyAddress varchar(-1), CompanyPhone varchar(50), CompanyTaxNumber varchar(50), EmpAddress varchar(-1), EmpPhone varchar(50), EmpTaxNumber varchar(50), Salary decimal(18,6), AllowanceAmount decimal(18,6), BoardMembersAmount decimal(18,6), LayoffAmount decimal(18,6), OtherAmount decimal(18,6), TotalPackage decimal(18,6), SocialSecurity decimal(18,6), OtherDeduction decimal(18,6), NumberOfMonth int, NumberOfEmp int, PersonalExemption decimal(18,6), OtherExemption decimal(18,6), DependentExemption decimal(18,6), TaxTypeID int, TaxTypeDescriptionEn varchar(250), TaxTypeDescriptionAr nvarchar(500), TaxAmount decimal(18,6), IncomeTaxDeduction decimal(18,6), NationalContributionDeduction decimal(18,6)
Links: RptID -> HrEmpTaxRpt.ID

## HrEmpTaxTypeDetails  (rows in demo: 0, SetupTableFlag)
Screens: Employee Tax Type Details / تفاصيل نوع ضريبة دخل الموظف
Columns: ID int NOT NULL, CompanyID int, TaxTypeID int, FromSalary decimal(18,6), ToSalary decimal(18,6), Percentage decimal(18,6)
Links: TaxTypeID -> HrEmpTaxTypes.ID

## HrEmpTaxTypes  (rows in demo: 0, SetupTableFlag)
Screens: Employee Tax Types / أنواع ضريبة دخل الموظف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), EffectiveStartDate datetime, EffectiveEndDate datetime, FamilyExemption decimal(18,6), PersonalExemption decimal(18,6), OtherExemption decimal(18,6), AllowanceTypeID int, DeductionTypeID int, TransTypeID varchar(50), PayrollReportCategoryID int, Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; TransTypeID -> HrGenTransactionsTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpTaxes  (rows in demo: 0)
Screens: Employee Taxes / ضرائب دخل الموظفين
Columns: ID int NOT NULL, CompanyID int, EmpID int, TaxTypeID int, FromDate datetime, ToDate datetime, Salary decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TaxAmount decimal(18,6)
Links: EmpID -> HrEmpTable.ID; TaxTypeID -> HrEmpTaxTypes.ID

## HrEmpTicketBalance  (rows in demo: 0, MasterTableFlag)
Screens: Employee Tickets Balance / رصيد تذاكر الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, EmpDependentID int, ContractTicketsNumber int, AccruedNumber float, UsedNumber float, UsedAmount float, BalanceNumber float, BalanceAmount float, StartAccruedDate datetime, LastAccruedDate datetime
Links: EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID

## HrEmpTicketBalancePeriods  (rows in demo: 0, MasterTableFlag)
Screens: Employee Ticket Years Balance / رصيد التذاكر السنوية للموظف
Columns: ID int NOT NULL, CompanyID int, EmpTicketBalanceID int, EmpID int, EmpDependentID int, ContractTicketsNumber int, YearDate datetime, FromDate datetime, ToDate datetime, AccruedPercentage int, AccruedNumber float, UsedNumber float, UsedAmount float, CanceledNumber float, CanceledAmount float, BalanceNumber float, BalanceAmount float, LastAccruedDate datetime, LastUsedDate datetime, Settled bit
Links: EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID; EmpTicketBalanceID -> HrEmpTicketBalance.ID

## HrEmpTicketBalanceTrans  (rows in demo: 0)
Screens: HrEmpTicketBalanceTrans / 
Columns: ID int NOT NULL, CompanyID int, EmpTicketBalanceID int, EmpID int, EmpDependentID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransDate datetime, TransEnteredDate datetime, NumberOfTicket decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), ReferenceTableName nvarchar(500), ReferenceTableRecordID int, LedgerAccountID int, OffsetLedgerAccountID int, ReferenceJournalID int, ReferenceJournalTransID int, Note nvarchar(500)

## HrEmpTickets  (rows in demo: 0)
Screens: HrEmpTickets / 
Columns: ID int NOT NULL, CompanyID int, EmpID int, EmpDependentID int, TicketsNumber int, TicketsEveryYears int
Links: EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID

## HrEmpTransactionCancellation  (rows in demo: 0)
Screens: Transaction Cancellation / إلغاء حركات الموظفين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CancellationDate datetime, CancellationStatusID varchar(50), EmpID int, EmpTransactionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowanceTypeID int, DeductionTypeID int, CancelationTypeID int, IntermediateLedgerAccountID int, ProjectID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(250), CancellationAmount decimal(18,6), TransactionAmount decimal(18,6), TransactionSettled decimal(18,6), TransactionRemaining decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; EmpTransactionID -> HrEmpTransactions.ID; CancellationStatusID -> HrEmpTransactionStatus.ID

## HrEmpTransactionCancellationTypes  (rows in demo: 3, SetupTableFlag)
Screens: Employee Transaction Cancelation Types / أنواع إلغاء معاملات الموظفين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50)
Links: AccountTypeID -> AccountTypes.ID

## HrEmpTransactionReSchedule  (rows in demo: 0)
Screens: Transaction ReSchedule / اعادة جدولة حركات الموظفين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransRescheduleStatusID varchar(50), EmpID int, EmpTransactionID int, TransReScheduleDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransactionAmount decimal(18,6), TransactionSettled decimal(18,6), TransactionRemaining decimal(18,6), InstallmentNumberPrevious int, InstallmentAmountPrevious decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,6), IncludeInMaximumDeductionPercentage bit, Reason varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; EmpTransactionID -> HrEmpTransactions.ID; TransRescheduleStatusID -> HrEmpTransactionStatus.ID

## HrEmpTransactionReScheduleTrans  (rows in demo: 0)
Screens: Employee Transaction ReSchedule Trans / تفاصيل اعادة جدولة حركات الموظف
Columns: ID int NOT NULL, CompanyID int, TransReScheduleID int, EmpTransactionID int, EmpTransactionCode varchar(50), ScheduleTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, DatePrevious datetime, AmountPrevious decimal(18,6), Settled decimal(18,6), RemainingPrevious decimal(18,6), Date datetime, Amount decimal(18,6), Remaining decimal(18,6), IncludeInMaximumDeductionPercentage bit, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; TransReScheduleID -> HrEmpTransactionReSchedule.ID; EmpTransactionID -> HrEmpTransactions.ID; ScheduleTransID -> HrEmpTransactionSchedule.ID

## HrEmpTransactionSchedule  (rows in demo: 0)
Screens: Employee Transaction Schedule / جدولة حركات الموظف
Columns: ID int NOT NULL, CompanyID int, EmpTransactionID int, EmpTransactionCode varchar(50), EmpID int, TransDate datetime, TransStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowanceTypeID int, DeductionTypeID int, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), PayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note varchar(-1)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; EmpID -> HrEmpTable.ID; EmpTransactionID -> HrEmpTransactions.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpTransactionSettlement  (rows in demo: 0)
Screens: Employee Settlement / 
Columns: ID int NOT NULL, CompanyID int, Code nvarchar(100), SettlementDate datetime, SettlementStatusID varchar(50), ToDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), AllowanceTypes varchar(250), DeductionTypes varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes nvarchar(500)

## HrEmpTransactionSettlementTrans  (rows in demo: 0)
Screens: Employee Settlement Trans / 
Columns: ID int NOT NULL, CompanyID int, EmpSettlementID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanyID int, CurrencyID varchar(4), AllowanceAmount decimal(18,6), DeductionAmount decimal(18,6), AllowanceSettlementAmount decimal(18,6), DeductionSettlementAmount decimal(18,6), SettlementAmount decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; EmpSettlementID -> HrEmpTransactionSettlement.ID

## HrEmpTransactionSettlementTransDetails  (rows in demo: 0)
Screens: Employee Settlement Trans Details / 
Columns: ID int NOT NULL, CompanyID int, EmpSettlementID int, EmpSettlementTransID int, EmpTransactionID int, EmpID int, EmpCompanyID int, CurrencyID varchar(4), VoucherID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowanceTypeID int, AllowanceAmount decimal(18,6), DeductionTypeID int, DeductionAmount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), SettlementAmount decimal(18,6)
Links: EmpID -> HrEmpTable.ID; EmpSettlementID -> HrEmpTransactionSettlement.ID; EmpSettlementTransID -> HrEmpTransactionSettlementTrans.ID

## HrEmpTransactionStatus  (rows in demo: 10, SetupTableFlag)
Screens: Employee Transaction Status / حالة حركة الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## HrEmpTransactionTrans  (rows in demo: 0)
Screens: Employee Transaction Trans / تفاصيل حركات الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, EmpTransactionID int, TransactionScheduleID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AmountPrevious decimal(18,6), SettledPrevious decimal(18,6), RemainingPrevious decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ReferenceAmount decimal(18,6), ReferenceCode varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), MainReferenceTableName varchar(250), MainReferenceTableRecordID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; EmpTransactionID -> HrEmpTransactions.ID; TransactionScheduleID -> HrEmpTransactionSchedule.ID

## HrEmpTransactions  (rows in demo: 0)
Screens: All Employee Transactions / كامل حركات الموظفين; Employee Transactions / حركات الموظفين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransStatusID varchar(50), TransDate datetime, EmpID int, OrgID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowanceTypeID int, DeductionTypeID int, CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,6), IntermediateLedgerAccountID int, ProjectID int, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), PayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, AutomaticTrans bit, PeriodEndControl bit, LedgerVoucherID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, TransWizardID int, TransWizardTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(-1)
Links: TransStatusID -> AccountJournalStatus.ID; AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; EmpID -> HrEmpTable.ID; TransWizardID -> HrEmpTransactionsWizard.ID; TransWizardTransID -> HrEmpTransactionsWizardTrans.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpTransactionsWizard  (rows in demo: 0)
Screens: Transaction Wizard / معالج حركات الموظفين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransDate datetime, TransStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(-1), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), AllowanceTypeID int, AllowanceNetTotal decimal(18,6), DeductionTypeID int, DeductionNetTotal decimal(18,6), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,6), IntermediateLedgerAccountID int, ProjectID int, PayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, ManualFlag bit, Summary bit, UpdateTransactions bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ID -> HrEmpTransactionsWizard.ID

## HrEmpTransactionsWizardImport  (rows in demo: 0)
Screens: Employee Transactions Wizard Import / استيراد تفاصيل معالج حركات الموظف
Columns: ID int NOT NULL, CompanyID int, TransWizardID int, EmpID int, EmpCode varchar(50), EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), CalculationTypeAmount decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; TransWizardID -> HrEmpTransactionsWizard.ID

## HrEmpTransactionsWizardTrans  (rows in demo: 0)
Screens: Employee Transaction Wizard Trans / حركات معالج عملية الموظف
Columns: ID int NOT NULL, CompanyID int, TransWizardID int, EmpID int, EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowanceTypeID int, DeductionTypeID int, CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,6), IntermediateLedgerAccountID int, ProjectID int, Amount decimal(18,6), PayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; EmpID -> HrEmpTable.ID; TransWizardID -> HrEmpTransactionsWizard.ID; CalculationTypeID -> HrGenCalculationTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrEmpVacationBalance  (rows in demo: 0, MasterTableFlag)
Screens: Employee Vacations Balance / رصيد اجازات الموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, Active bit, VacationTypeID int, VacationCategoryID int, AccruedDays decimal(18,6), ExtraDays decimal(18,6), UsedDays decimal(18,6), CanceledDays decimal(18,6), BalanceDays decimal(18,6), BalanceAmount decimal(18,6), StartAccruedDate datetime, LastAccruedDate datetime, LastVacationDate datetime, DaysInPeriod decimal(18,6), PeriodTypeID varchar(50), PeriodTypeValue decimal(18,6), AccruedTypeID varchar(50), AccruedTypeValue decimal(18,6), DaysInMonth decimal(18,6), RatioDaysInPeriod bit, Accumulated bit, MonthDaysAsID varchar(50), MinimumDays int, MaximumDays int, DaysExceedAllowed int, WaitingPeriodTypeID varchar(50), WaitingPeriodValue int
Links: EmpID -> HrEmpTable.ID; VacationTypeID -> HrVacationTypes.ID

## HrEmpVacationBalanceAdjustment  (rows in demo: 0)
Screens: Vacation Balance Adjustment / تعديل رصيد الاجازات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AdjustmentDate datetime, AdjustmentStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), VacationTypes varchar(250), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpVacationBalanceAdjustmentGrouping  (rows in demo: 0)
Screens: Vacation Balance Adjustment Grouping / 
Columns: ID int NOT NULL, CompanyID int, AdjustmentID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), AccrualLedgerAccountID int, ExpenseLedgerAccountID int, Note nvarchar(500)
Links: AdjustmentID -> HrEmpVacationBalanceAdjustment.ID; JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID

## HrEmpVacationBalanceAdjustmentReverse  (rows in demo: 0)
Screens: Vacation Balance Adjustment Reverse / عكس تعديل رصيد الاجازات
Columns: ID int NOT NULL, CompanyID int, Code nvarchar(100), ReverseDate datetime, ReverseStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VacationAdjustmentID int, ReversReason varchar(250), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), VacationTypes varchar(250), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes nvarchar(500)

## HrEmpVacationBalanceAdjustmentReverseDetails  (rows in demo: 0)
Screens: Vacation Balance Adjustment Reverse Trans / 
Columns: ID int NOT NULL, CompanyID int, Selected bit, VacationAdjustmentReverseID int, VacationAdjustmentID int, VacationAdjustmentTransID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, AccruedDays decimal(18,6), ExtraDays decimal(18,6), UsedDays decimal(18,6), CanceledDays decimal(18,6), BalanceDays decimal(18,6), BalanceAmount decimal(18,6), VacationAmountPerDay decimal(18,6), AdjustmentDays decimal(18,6), AdjustmentAmount decimal(18,6), NewBalanceDays decimal(18,6), NewBalanceAmount decimal(18,6), StartAccruedDate datetime, LastAccruedDate datetime, LastVacationDate datetime

## HrEmpVacationBalanceAdjustmentStatus  (rows in demo: 6, SetupTableFlag)
Screens: Vacation Balance Adjustment Status / حالة تعديل رصيد الاجازات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrEmpVacationBalanceAdjustmentTrans  (rows in demo: 0)
Screens: Vacation Balance Adjustment Trans / حركات تعديل رصيد الاجازات
Columns: ID int NOT NULL, CompanyID int, AdjustmentID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, AccruedDays decimal(18,6), ExtraDays decimal(18,6), UsedDays decimal(18,6), CanceledDays decimal(18,6), BalanceDays decimal(18,6), BalanceAmount decimal(18,6), NewBalanceDays decimal(18,6), VacationAmountPerDay decimal(18,6), NewBalanceAmount decimal(18,6), StartAccruedDate datetime, LastAccruedDate datetime, LastVacationDate datetime, AdjustmentDays decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), AccrualLedgerAccountID int, ExpenseLedgerAccountID int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), VacationAdjustmentReverseID int, VacationAdjustmentReverseDetailsID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; AdjustmentID -> HrEmpVacationBalanceAdjustment.ID; VacationTypeID -> HrVacationTypes.ID

## HrEmpVacationBalanceExtraDays  (rows in demo: 0)
Screens: Vacation Balance Extra Days / أيام رصيد الإجازات الزائده
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ExtraDaysDate datetime, ExtraDaysStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), VacationTypes varchar(250), ExtraDays decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrEmpVacationBalanceExtraDaysReverse  (rows in demo: 0)
Screens: Vacation Balance Extra Days Reverse / عكس أيام رصيد الإجازات الزائده
Columns: ID int NOT NULL, CompanyID int, Code nvarchar(100), ReverseDate datetime, ReverseStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VacationExtraDaysID int, ReversReason varchar(250), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), VacationTypes varchar(250), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes nvarchar(500)

## HrEmpVacationBalanceExtraDaysReverseDetails  (rows in demo: 0)
Screens: Vacation Balance Extra Days Reverse Details / 
Columns: ID int NOT NULL, CompanyID int, Selected bit, ExtraDaysReverseID int, ExtraDaysID int, ExtraDaysTransID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, BalanceDays decimal(18,6), BalanceAmount decimal(18,6), ExtraDays decimal(18,6), ExtraDaysAmount decimal(18,6), VacationAmountPerDay decimal(18,6), NewBalanceDays decimal(18,6), NewBalanceAmount decimal(18,6)

## HrEmpVacationBalanceExtraDaysTrans  (rows in demo: 0)
Screens: Vacation Balance Extra Days Trans / حركات أيام رصيد الإجازات الزائده
Columns: ID int NOT NULL, CompanyID int, ExtraDaysID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, BalanceDays decimal(18,6), BalanceAmount decimal(18,6), ExtraDays decimal(18,6), ExtraDaysAmount decimal(18,6), VacationAmountPerDay decimal(18,6), NewBalanceDays decimal(18,6), NewBalanceAmount decimal(18,6), VacationExtraDaysReverseID int, VacationExtraDaysReverseDetailsID int
Links: EmpID -> HrEmpTable.ID; ExtraDaysID -> HrEmpVacationBalanceExtraDays.ID; VacationTypeID -> HrVacationTypes.ID

## HrEmpVacationBalancePeriods  (rows in demo: 0)
Screens: Employee Vacation Balance Periods / فترات رصيد الاجازات للموظف
Columns: ID int NOT NULL, CompanyID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, FromDate datetime, ToDate datetime, EndPeriodDate datetime, DaysInMonth decimal(18,6), PeriodDuration decimal(18,6), DaysInPeriod decimal(18,6), AccruedDays decimal(18,6), ExtraDays decimal(18,6), UsedDays decimal(18,6), CanceledDays decimal(18,6), BalanceDays decimal(18,6), LastAccruedDate datetime, LastVacationDate datetime, PeriodClosed bit
Links: EmpID -> HrEmpTable.ID; EmpVacationBalanceID -> HrEmpVacationBalance.ID; VacationTypeID -> HrVacationTypes.ID

## HrEmpVacationBalanceRpt  (rows in demo: 0)
Screens: Vacation Balance Prerequisite / ; My Vacation Balance Prerequisite / كشف متطلبات رصيد اجازاتي
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), EmpCompanies varchar(250), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), VacationTypes varchar(250), VacationTypesDescriptionEn nvarchar(-1), VacationTypesDescriptionAr nvarchar(-1), EmpStatus nvarchar(500), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), BalanceFiltration bit, BalanceFrom int, BalanceTo int

## HrEmpVacationBalanceTemp  (rows in demo: 0)
Screens: Vacation Balance / رصيد الأجازات
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), VacationTypeID int, VacationTypeDescriptionEn nvarchar(500), VacationTypeDescriptionAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), CurrencyID varchar(4), CurrencyDescriptionEn nvarchar(500), CurrencyDescriptionAr nvarchar(500), StartAccruedDate datetime, LastAccruedDate datetime, LastVacationDate datetime, AnnualVacation bit, SickVacation bit, OpenDays decimal(18,6), OpenAmount decimal(18,6), TransDays decimal(18,6), TransAmount decimal(18,6), CanceledDays decimal(18,6), CanceledAmount decimal(18,6), BalanceDays decimal(18,6), BalanceAmount decimal(18,6), BalanceDaysOnReportDate decimal(18,6), BalanceAmountOnReportDate decimal(18,6), ContractEndDate datetime, BalanceDaysOnEndContractDate decimal(18,6), BalanceAmountOnEndContractDate decimal(18,6), Temp bit
Links: RptID -> HrEmpVacationBalanceRpt.ID

## HrEmpVacationBalanceTempDetails  (rows in demo: 0)
Screens: HrEmpVacationBalanceTempDetails / 
Columns: ID int NOT NULL, CompanyID int, RptID int, VacationRequestID int, VacationRequestCode varchar(50), EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), VacationTypeID int, VacationTypeDescriptionEn nvarchar(500), VacationTypeDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransDate datetime, OpenDays decimal(18,6), TransDays decimal(18,6), BalanceDays decimal(18,6), BalanceDaysOnReportDate decimal(18,6), BalanceDaysOnEndContractDate decimal(18,6), VacationDays decimal(18,6)

## HrEmpVacationBalanceTrans  (rows in demo: 0)
Screens: Employee Vacation Balance Trans / حركات تعديل رصيد الاجازات
Columns: ID int NOT NULL, CompanyID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, VacationCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransDate datetime, TransEnteredDate datetime, Days decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, LedgerAccountID int, OffsetLedgerAccountID int, ReferenceJournalID int, ReferenceJournalTransID int, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; EmpVacationBalanceID -> HrEmpVacationBalance.ID; VacationTypeID -> HrVacationTypes.ID

## HrEmpVacationEncashPaymentStatus  (rows in demo: 6, SetupTableFlag)
Screens: Vacation Encash Payment Status / حالة الدفع نقدا للإجازة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrEmpVacationEncashPaymentTickets  (rows in demo: 0)
Screens: Vacation Encash Payment Tickets / الدفع نقدا لتذاكر الإجازة
Columns: ID int NOT NULL, CompanyID int, VacationEncashPaymentID int, EmpID int, EmpDependentID int, EmpTicketBalanceID int, BalanceNumber int, BalanceAmount float, TicketRequestNumber int, TicketBookingAmount float, TicketBookingReference varchar(50), TicketBookingNote varchar(250), TicketEncashAmount float
Links: EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID; EmpTicketBalanceID -> HrEmpTicketBalance.ID; VacationEncashPaymentID -> HrEmpVacationEncashPayments.ID

## HrEmpVacationEncashPayments  (rows in demo: 0)
Screens: Vacation Encash Payment / الدفع نقدا للعطلة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VacationEncashPaymentDate datetime, VacationEncashPaymentStatusID varchar(50), EmpID int, VacationTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VacationBalance decimal(18,6), VacationBalanceDate datetime, VacationBalanceOnEncashPaymentDate decimal(18,6), VacationEncashPaymentDays int, VacationEncashPaymentAmount decimal(18,6), TicketsBalancNumber int, TicketsBalanceAmount decimal(18,6), TicketsEncashPaymentNumber int, TicketsEncashPaymentAmount decimal(18,6), EncashPaymentAmount decimal(18,6), PaymentOrderID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PaymentOrderID -> CashPaymentOrders.ID; EmpID -> HrEmpTable.ID; VacationEncashPaymentStatusID -> HrEmpVacationEncashPaymentStatus.ID

## HrEmpVacationExtraDaysReverseTrans  (rows in demo: 0)
Screens: HrEmpVacationExtraDaysReverseTrans / 
Columns: ID int NOT NULL, CompanyID int, Selected bit, VacationExtraDaysReverseID int, VacationExtraDaysID int, VacationExtraDaysTransID int, ExtraDaysID int, EmpID int, EmpVacationBalanceID int, VacationTypeID int, BalanceDays decimal(18,6), BalanceAmount decimal(18,6), ExtraDays decimal(18,6), ExtraDaysAmount decimal(18,6), VacationAmountPerDay decimal(18,6), NewBalanceDays decimal(18,6), NewBalanceAmount decimal(18,6)

## HrEmpVacationStatementRpt  (rows in demo: 0)
Screens: Vacation Statement Prerequisite / متطلب كشف الاجازات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), VacationTypes varchar(250), VacationTypesDescriptionEn varchar(-1), VacationTypesDescriptionAr nvarchar(-1)

## HrEmpVacationStatementTemp  (rows in demo: 0)
Screens: Employee Vacation Statement / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), VacationTypeID int, VacationTypeDescriptionEn nvarchar(500), VacationTypeDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransDate datetime, Days decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6)
Links: RptID -> HrEmpVacationStatementRpt.ID

## HrEmpVacationSummaryReportRpt  (rows in demo: 0)
Screens: Employee Vacation Summary Report Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), EmpCompanies varchar(250), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), ReportDefinitionID int

## HrEmpVacationSummaryReportTemp  (rows in demo: 0)
Screens: Employee Vacation Summary / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), VacationCategory1Description nvarchar(500), VacationCategory1DescriptionAr nvarchar(500), VacationCategory1Days decimal(18,6), VacationCategory2Description nvarchar(500), VacationCategory2DescriptionAr nvarchar(500), VacationCategory2Days decimal(18,6), VacationCategory3Description nvarchar(500), VacationCategory3DescriptionAr nvarchar(500), VacationCategory3Days decimal(18,6), VacationCategory4Description nvarchar(500), VacationCategory4DescriptionAr nvarchar(500), VacationCategory4Days decimal(18,6), PrivateLeaveDays decimal(18,6), OfficalLeaveDays decimal(18,6)

## HrEmpWarningLetters  (rows in demo: 0)
Screens: Warning Letters / خطابات التحذير
Columns: ID int NOT NULL, CompanyID int, EmpID int, WarningTypeID int, WarningLevel varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), WarningStatusID varchar(50), NoOfDaysDeduction decimal(18,2), FixedAmount decimal(18,6), TotalDeductionAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), RepManagerID int, ViolationNote nvarchar(500), ViolationDate date, WarnningCount int, LabourLawReference varchar(250), DueDate date, RejectedReason varchar(500), EmployeeComment varchar(500), EmpTransID int, Note nvarchar(1000), CreatedUser int, CreatedDate date, PostedUser int, PostedDate date
Links: WarningTypeID -> HrEmpWarningTypes.ID

## HrEmpWarningLettersRpt  (rows in demo: 0, MasterTableFlag)
Screens: Warning Letters Prerequisite / متطلبات خطابات التحذير
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate date, ToDate date, EmpID int, WarningType varchar(50), WarningLevel varchar(50), WarningStatus varchar(50)

## HrEmpWarningLettersTemp  (rows in demo: 0)
Screens: Employee Warning Letters / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, Code varchar(50), FullNameEn nvarchar(500), FullNameAr nvarchar(500), WarningType varchar(50), DisciplinaryID int, IssueDate date, WarningStatusID varchar(50), WarningLevel varchar(50), NoOfDaysDeduction float, FixedAmount float, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DueDate date, RejectedReason varchar(500), EmployeeComment varchar(500), CreatedUser int, CreatedDate date, PostedUser int, PostedDate date, LabourLawReference varchar(250), RepManagerID int
Links: RptID -> HrEmpWarningLettersRpt.ID

## HrEmpWarningLevels  (rows in demo: 3, SetupTableFlag)
Screens: Employee Warning Levels / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(500)

## HrEmpWarningStatus  (rows in demo: 4, SetupTableFlag)
Screens: Employee Warning Status / حالة التحذير
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrEmpWarningTypes  (rows in demo: 3, SetupTableFlag)
Screens: Warning Type / نوع التحذير
Columns: ID int NOT NULL, CompanyID int, DeductionTypeID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(500), NoOfDays decimal(18,2), PenalityAmount decimal(18,6), AcceptPenality bit

## HrGenAccruedTypes  (rows in demo: 3, SetupTableFlag)
Screens: HrGenAccruedTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrGenActionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Action Types / انواع الاجراء
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrGenAllowancePaidTypes  (rows in demo: 3, SetupTableFlag)
Screens: Allowance Paid Types / انواع دفعات البدلات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrGenCalculationTypes  (rows in demo: 5, SetupTableFlag)
Screens: Calculation Types / انواع الاحتساب
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note varchar(250)

## HrGenDimensions  (rows in demo: 9, SetupTableFlag)
Screens: Hr Dimensions / ابعاد الموارد البشريه
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReferenceTableName varchar(250)

## HrGenEmpPaymentTypes  (rows in demo: 3, SetupTableFlag)
Screens: HrGenEmpPaymentTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrGenMonthDaysAs  (rows in demo: 2, SetupTableFlag)
Screens: Month Days As / أيام الشهر ك
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500)

## HrGenPayrollAmountTypes  (rows in demo: 3, SetupTableFlag)
Screens: HrGenPayrollAmountTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrGenPeriodTypes  (rows in demo: 3, SetupTableFlag)
Screens: HrGenPeriodTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrGenPostingProfileDetails  (rows in demo: 37, MasterTableFlag)
Screens: Employee Posting Profile Details / تفاصيل ترحيل حسابات الموظف
Columns: ID int NOT NULL, CompanyID int, TransTypeID varchar(50), TransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProcedureTypeID varchar(50), PostingTypeID varchar(50), OrgCategoryID int, OrgID int, JobRoleCategoryID int, JobRoleID int, PositionID int, EmpGroupID int, EmpID int, LedgerAccountID int, OffsetLedgerAccountID int, Note nvarchar(500)
Links: JobRoleCategoryID -> HrJobRoleCategories.ID; JobRoleID -> HrJobRoles.ID; OrgID -> HrOrganizations.ID; OrgCategoryID -> HrOrgCategories.ID; PositionID -> HrOrgPositions.ID

## HrGenPostingTypes  (rows in demo: 8, SetupTableFlag)
Screens: HR Posting Types / انواع ترحيل الموارد البشرية
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrGenProcedureTypes  (rows in demo: 6, SetupTableFlag)
Screens: Procedure Types / انواع الاجراءات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrGenSourceTypes  (rows in demo: 11, SetupTableFlag)
Screens: SourceTypes / أنواع المصدر
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrGenSponsors  (rows in demo: 0, SetupTableFlag)
Screens: Sponsors / الكفيل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BankID int

## HrGenStartAccruedTypes  (rows in demo: 2, SetupTableFlag)
Screens: HrGenStartAccruedTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrGenTransactionsTypeProcedureTypePosting  (rows in demo: 3, SetupTableFlag)
Screens: HrGenTransactionsTypeProcedureTypePosting / 
Columns: ID int NOT NULL, CompanyID int, TransTypeID varchar(50), ProcedureTypeID varchar(50)
Links: ProcedureTypeID -> HrGenProcedureTypes.ID; TransTypeID -> HrGenTransactionsTypes.ID

## HrGenTransactionsTypes  (rows in demo: 16, SetupTableFlag)
Screens: Employee Transaction Types / انواع حركات الموظف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrInsuranceClasses  (rows in demo: 3, SetupTableFlag)
Screens: Insurance Class / فئة التأمين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## HrInsuranceContractBeneficiaryTypes  (rows in demo: 30, SetupTableFlag)
Screens: Insurance Beneficiary Types / أنواع مستفيدي التأمين
Columns: ID int NOT NULL, CompanyID int, ContractID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), FromAge int, ToAge int, ReferanceBeneficiaryTypeID int
Links: ContractID -> HrInsuranceContracts.ID

## HrInsuranceContractClasses  (rows in demo: 0, MasterTableFlag)
Screens: Insurance Contract Classes / درجات عقود التأمين
Columns: ID int NOT NULL, CompanyID int, ContractID int, InsuranceClassID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ReferanceClassID int
Links: InsuranceClassID -> HrInsuranceClasses.ID; ContractID -> HrInsuranceContracts.ID

## HrInsuranceContractClassesPrices  (rows in demo: 0, MasterTableFlag)
Screens: Insurance Contract Classes Prices / أسعار درجات عقود التأمين
Columns: ID int NOT NULL, CompanyID int, ContractID int, ClassID int, BeneficiaryTypeID int, Amount decimal(18,6), CurrencyID varchar(4), Note nvarchar(1000)
Links: BeneficiaryTypeID -> HrInsuranceContractBeneficiaryTypes.ID; ClassID -> HrInsuranceContractClasses.ID; ContractID -> HrInsuranceContracts.ID

## HrInsuranceContractEmployeeStatus  (rows in demo: 2, SetupTableFlag)
Screens: HrInsuranceContractEmployeeStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## HrInsuranceContractEmployees  (rows in demo: 0, MasterTableFlag)
Screens: Insurance Contract Employees / عقد تأمين الموظفين
Columns: ID int NOT NULL, CompanyID int, ContractID int, InsuranceJournalID int, InsuranceJournalTransID int, EmpID int, EmpDependentID int, KinshipTypeID int, MembershipNumber varchar(100), ClassID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ContractEmployeeStatusID varchar(50), StartDate datetime, EndDate datetime, Amount decimal(18,6), EmployeeAmount decimal(18,6), CompanyAmount decimal(18,6), Note nvarchar(300)
Links: EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID; ClassID -> HrInsuranceContractClasses.ID; ContractEmployeeStatusID -> HrInsuranceContractEmployeeStatus.ID; ContractID -> HrInsuranceContracts.ID; InsuranceJournalID -> HrInsuranceJournal.ID; InsuranceJournalTransID -> HrInsuranceJournalTrans.ID

## HrInsuranceContractStatus  (rows in demo: 4, SetupTableFlag)
Screens: HrInsuranceContractStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## HrInsuranceContracts  (rows in demo: 0, MasterTableFlag)
Screens: Insurance Contracts / عقود التأمينات الطبية
Columns: ID int NOT NULL, CompanyID int NOT NULL, VendID int NOT NULL, InsuranceStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), PolicyNumber varchar(100), StartDate datetime, EndDate datetime, EstimatedAmount decimal(18,6), CopyFromContractID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: InsuranceStatusID -> HrInsuranceContractStatus.ID; VendID -> VendTable.ID

## HrInsuranceJournal  (rows in demo: 0)
Screens: Insurance Journal / قيد التأمينات الطبية
Columns: ID int NOT NULL, CompanyID int NOT NULL, Code varchar(50), ContractID int NOT NULL, ContractStartDate datetime, ContractEndDate datetime, TransDate datetime, TransStatusID varchar(50) NOT NULL, TransTypeID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), PolicyNumber varchar(100), PeriodEndControl bit, InstallmentNumber int, InstallmentAmount decimal(18,6), NetTotal decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotal decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), AccountAccrualID int, LedgerVoucherID varchar(50), CopyFromInsuranceJournalID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: AccountAccrualID -> AccountAccruals.ID; ContractID -> HrInsuranceContracts.ID; CopyFromInsuranceJournalID -> HrInsuranceJournal.ID; TransStatusID -> HrInsuranceJournalStatus.ID; TransTypeID -> HrInsuranceJournalTransTypes.ID

## HrInsuranceJournalStatus  (rows in demo: 5, SetupTableFlag)
Screens: Insurance Journal Status / حالة قيد التأمين
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## HrInsuranceJournalTrans  (rows in demo: 0)
Screens: Insurance Journal Trans / حركات قيد التأمين
Columns: ID int NOT NULL, CompanyID int NOT NULL, InsuranceJournalID int, ContractID int NOT NULL, EmpID int NOT NULL, EmpDependentID int, KinshipTypeID int, MembershipNumber varchar(100), InsuranceContractClassID int, BeneficiaryTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ContractAmount decimal(18,6), InsurancePercentage decimal(18,3), Amount decimal(18,6), EmployeeAmount decimal(18,6), CompanyAmount decimal(18,6), InstallmentNumber int, InstallmentAmount decimal(18,6), CurrencyID varchar(4), EmpTransID int, ContractEmpID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID; BeneficiaryTypeID -> HrInsuranceContractBeneficiaryTypes.ID; InsuranceContractClassID -> HrInsuranceContractClasses.ID; ContractID -> HrInsuranceContracts.ID; InsuranceJournalID -> HrInsuranceJournal.ID

## HrInsuranceJournalTransExcel  (rows in demo: 0)
Screens: HrInsuranceJournalTransExcel / 
Columns: ID int NOT NULL, CompanyID int NOT NULL, InsuranceJournalID int, EmpID int NOT NULL, EmpCode varchar(50), EmpDependentID int, MembershipNumber varchar(100), InsuranceContractClassID int, BeneficiaryTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InsurancePercentage decimal(18,3), Amount decimal(18,6), InstallmentNumber int, InstallmentAmount decimal(18,6)
Links: EmpID -> HrEmpTable.ID; InsuranceJournalID -> HrInsuranceJournal.ID

## HrInsuranceJournalTransTypes  (rows in demo: 0, SetupTableFlag)
Screens: Insurance Journal Trans Types / أنواع حركات قيد التأمين
Columns: ID varchar(50) NOT NULL, CompanyID int NOT NULL, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LedgerAccountID int, AllowanceTypeID int, DeductionTypeID int, AccrualClassificationID int, AccrualTypeID int, ConsiderDimSource bit, AccrualLedgerAccountID int
Links: AccrualTypeID -> AccountAccrualTypes.ID; AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; AccrualLedgerAccountID -> LedgerTable.ID; LedgerAccountID -> LedgerTable.ID

## HrInterviewEvaluationTrans  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, InterviewID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Poor bit, Med bit, Good bit, Excellent bit

## HrJobPostStatus  (rows in demo: 4, SetupTableFlag)
Screens: Job Post Status / حالة الوظيفة الشاغرة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color varchar(255)

## HrJobPostTypes  (rows in demo: 0, SetupTableFlag)
Screens: Job Post Type / نوع إعلان الوظيفة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## HrJobRoleCategories  (rows in demo: 4, SetupTableFlag)
Screens: Job Role Category / تصنيف الدور الوظيفي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrJobRoleCategoryDescription  (rows in demo: 0, SetupTableFlag)
Screens: Job Role Category Description / وصف التصنيف للدور الوظيفي
Columns: ID int NOT NULL, CompanyID int, JobRoleCategoryID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Notes varchar(500)
Links: JobRoleCategoryID -> HrJobRoleCategories.ID

## HrJobRoleDescription  (rows in demo: 0, MasterTableFlag)
Screens: Job Role Description / وصف الدور الوظيفي
Columns: ID int NOT NULL, CompanyID int, JobRoleID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)
Links: JobRoleID -> HrJobRoles.ID

## HrJobRoleRanks  (rows in demo: 0)
Screens: Job Role Ranks / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), JobRoleID int, RankID int, DefaultRank bit

## HrJobRoleSkills  (rows in demo: 0, MasterTableFlag)
Screens: Job Role Skills / مهارات الدور الوظيفي
Columns: ID int NOT NULL, CompanyID int, JobRoleID int, SkillID int, SkillLevel int, Note nvarchar(3000)
Links: JobRoleID -> HrJobRoles.ID; SkillID -> HrSkills.ID

## HrJobRoles  (rows in demo: 30, SetupTableFlag)
Screens: Job Role / الدور الوظيفي
Columns: ID int NOT NULL, CompanyID int, JobRoleCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UserGroupID int, HrAdmin bit
Links: JobRoleCategoryID -> HrJobRoleCategories.ID

## HrLabourLawReference  (rows in demo: 0, SetupTableFlag)
Screens: Labour Law Reference / مرجع قانون العمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(1000), DescriptionAr nvarchar(500), Note nvarchar(3000)

## HrLeaveActionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Leave Action Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## HrLeaveCancel  (rows in demo: 0)
Screens: Leave Cancel / الغاء المغادرة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CancelDate datetime, CancelStatusID varchar(50), EmpID int, LeaveRequestID int, LeaveTypeID int, LeaveDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ActualFromTime datetime, ActualToTime datetime, ActualMinutes int, LeaveDays decimal(18,6), LeaveAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EmpTransID int, LedgerVoucherID varchar(50), SelfService bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID

## HrLeaveRequest  (rows in demo: 0)
Screens: Leave Journal / قيد المغادرة; Leave Request / طلب مغادرة; All Leave / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LeaveRequestedDate datetime, LeaveRequestStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, LeaveDate datetime, LeaveTypeID int, StartTime datetime, EndTime datetime, LeaveMinutes int, ActualFromTime datetime, ActualToTime datetime, ActualMinutes int, LeaveDays decimal(18,6), LeaveAmount decimal(18,6), VacationBalanceValidationID varchar(50), VacationBalance decimal(18,6), VacationBalanceDate datetime, VacationBalanceOnEndContract decimal(18,6), VacationBalanceOnEndContractDate datetime, VacationBalanceOnStartDate decimal(18,6), DaysExceedAllowed int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EmpTransID int, LedgerVoucherID varchar(50), SelfService bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: EmpID -> HrEmpTable.ID; EmpTransID -> HrEmpTransactions.ID

## HrLeaveTypeAllowanceNotPaid  (rows in demo: 0, SetupTableFlag)
Screens: Leave Type Allowance Not Paid / 
Columns: ID int NOT NULL, CompanyID int, AllowanceTypeID int, LeaveTypeID int
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID

## HrLeaveTypePenaltyValue  (rows in demo: 0, SetupTableFlag)
Screens: Leave Type Penalty Value / 
Columns: ID int NOT NULL, CompanyID int, LeaveTypeID int, SourceTypeID varchar(50), AllowanceTypeID int, Value decimal(18,6)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; SourceTypeID -> HrGenSourceTypes.ID

## HrLeaveTypes  (rows in demo: 3, SetupTableFlag)
Screens: Leave Types / انواع المغادرات
Columns: ID int NOT NULL, CompanyID int, LeaveActionTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VacationTypeID int, BasicSalaryPaid bit, AllowanceTypeID int, DeductionTypeID int, PenaltyPercentage decimal(18,6), PenaltyDeductionTypeID int

## HrLoanCancellation  (rows in demo: 0)
Screens: Loan Cancellation / إلغاء السلفة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LoanCancellationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LoanID int, EmpID int, CancellationDate datetime, CancelationTypeID int, LedgerAccountID int, AccountTypeID varchar(50), AccountID int, AccountCode varchar(250), CancellationAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), LoanAmount decimal(18,6), LoanSettled decimal(18,6), LoanRemaining decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: AccountTypeID -> AccountTypes.ID; EmpID -> HrEmpTable.ID; CancelationTypeID -> HrLoanCancellationTypes.ID; LoanID -> HrLoans.ID; LoanCancellationStatusID -> HrLoanStatus.ID

## HrLoanCancellationTypes  (rows in demo: 3, SetupTableFlag)
Screens: Loan Cancelation Types / انواع إلغاء السلف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50)
Links: AccountTypeID -> AccountTypes.ID

## HrLoanDelay  (rows in demo: 0)
Screens: Loan Delay / تأجيل السلفة; Loan Delay / تأجيل السلفة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LoanDelayStatusID varchar(50), LoanDelayDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LoanID int, EmpID int, LoanAmount decimal(18,6), LoanSettled decimal(18,6), LoanRemaining decimal(18,6), IncludeInMaximumDeductionPercentagePrevious bit, IncludeInMaximumDeductionPercentage bit, DelayedMonths int, SelfService bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: EmpID -> HrEmpTable.ID; LoanID -> HrLoans.ID; LoanDelayStatusID -> HrLoanStatus.ID

## HrLoanDelayTrans  (rows in demo: 0)
Screens: Loan Delay Trans / حركات تأجيل السلف
Columns: ID int NOT NULL, CompanyID int, LoanDelayID int, LoanID int, LoanCode varchar(50), LoanTypeID int, LoanScheduleTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, ScheduleDate datetime, LoanDelayDate datetime, ScheduleAmount decimal(18,6), ScheduleSettled decimal(18,6), ScheduleRemaining decimal(18,6), IncludeInMaximumDeductionPercentage bit, Note nvarchar(1000)
Links: EmpID -> HrEmpTable.ID; LoanDelayID -> HrLoanDelay.ID; LoanID -> HrLoans.ID; LoanTypeID -> HrLoanTypes.ID

## HrLoanOpening  (rows in demo: 0)
Screens: Loan Opening / افتتاح السلفة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OpeningStatusID varchar(50), OpeningDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IntermediateLedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: OpeningStatusID -> HrLoanOpeningStatus.ID

## HrLoanOpeningStatus  (rows in demo: 8, SetupTableFlag)
Screens: Loan Opening Status / حالة فتح السلفة
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrLoanOpeningTrans  (rows in demo: 0)
Screens: Loan Opening Trans / حركات افتتاح السلفة
Columns: ID int NOT NULL, CompanyID int, OpeningID int, LoanID int, Code varchar(50), EmpID int, LoanDate datetime, LoanTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencySettled decimal(18,6), MainCurrencyRemaining decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,6), Reason varchar(250), LedgerAccountID int, PayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; OpeningID -> HrLoanOpening.ID; LoanID -> HrLoans.ID; LoanTypeID -> HrLoanTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrLoanOpeningTransSchedule  (rows in demo: 0)
Screens: Loan Opening Trans Schedule / جدول حركات افتتاح السلفة
Columns: ID int NOT NULL, CompanyID int, OpeningID int, OpeningTransID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Date datetime, Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; OpeningID -> HrLoanOpening.ID; OpeningTransID -> HrLoanOpeningTrans.ID

## HrLoanParameter  (rows in demo: 1, SetupTableFlag)
Screens: Loan Parameters / متغيرات السلفة
Columns: ID int NOT NULL, CompanyID int, LoanWizardSeqID int, LoanSeqID int, LoanJN int, LoanRepaymentSeqID int, LoanRepaymentJN int, LoanReScheduleSeqID int, LoanDelaySeqID int, LoanCancellationSeqID int, LoanCancellationJN int, LoanOpeningSeqID int

## HrLoanReSchedule  (rows in demo: 0)
Screens: Loan Reschedule / إعادة جدولة السلفة; Loan Reschedule / إعادة جدولة السلفة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LoanRescheduleStatusID varchar(50), EmpID int, LoanID int, ReScheduleDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LoanAmount decimal(18,6), LoanSettled decimal(18,6), LoanRemaining decimal(18,6), InstallmentNumberPrevious int, InstallmentAmountPrevious decimal(18,6), InstallmentNumber int, InstallmentAmount decimal(18,6), IncludeInMaximumDeductionPercentagePrevious bit, IncludeInMaximumDeductionPercentage bit, Reason varchar(250), SelfService bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: EmpID -> HrEmpTable.ID; LoanID -> HrLoans.ID; LoanRescheduleStatusID -> HrLoanStatus.ID

## HrLoanReScheduleTrans  (rows in demo: 0)
Screens: Loan Reschedule Trans / حركات إعادة جدولة السلف
Columns: ID int NOT NULL, CompanyID int, LoanReScheduleID int, LoanID int, LoanCode varchar(50), LoanTypeID int, ScheduleTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, Date datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), AmountPrevious decimal(18,6), Settled decimal(18,6), RemainingPrevious decimal(18,6), Amount decimal(18,6), Remaining decimal(18,6), IncludeInMaximumDeductionPercentage bit, Note nvarchar(1000)
Links: EmpID -> HrEmpTable.ID; LoanReScheduleID -> HrLoanReSchedule.ID; LoanID -> HrLoans.ID; ScheduleTransID -> HrLoanSchedule.ID; LoanTypeID -> HrLoanTypes.ID

## HrLoanRepayment  (rows in demo: 0)
Screens: Loan Re-Payment / دفعات السلف; Loan Re-Payment / دفعات السلف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RepaymentDate datetime, LoanRepaymentStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, LoanID int, LoanDate datetime, LoanAmount decimal(18,6), LoanSettled decimal(18,6), LoanRemaining decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), RepaymentAmount decimal(18,6), ReceiptOrderID int, LedgerAccountID int, SelfService bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: EmpID -> HrEmpTable.ID; LoanID -> HrLoans.ID; LoanRepaymentStatusID -> HrLoanStatus.ID

## HrLoanRepaymentTrans  (rows in demo: 0)
Screens: Loan RePayment Trans / حركات مدفوعات السلف
Columns: ID int NOT NULL, CompanyID int, LoanRepaymentID int, LoanID int, LoanScheduleID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, ScheduleDate datetime, ScheduleAmount decimal(18,6), ScheduleSettled decimal(18,6), ScheduleRemaining decimal(18,6), RepaymentAmount decimal(18,6), LedgerAccountID int
Links: EmpID -> HrEmpTable.ID; LoanRepaymentID -> HrLoanRepayment.ID; LoanID -> HrLoans.ID; LoanScheduleID -> HrLoanSchedule.ID

## HrLoanSchedule  (rows in demo: 0)
Screens: Loan Schedule / جدولة السلفة
Columns: ID int NOT NULL, CompanyID int, LoanID int, LoanCode varchar(50), EmpID int, LoanTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LoanScheduleStatusID varchar(50), Date datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), LedgerAccountID int, PayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(1000)
Links: EmpID -> HrEmpTable.ID; LoanID -> HrLoans.ID; LoanScheduleStatusID -> HrLoanScheduleStatus.ID; LoanTypeID -> HrLoanTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrLoanScheduleStatus  (rows in demo: 3, SetupTableFlag)
Screens: Loan Schedule Status / حالة جدولة السلفة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrLoanStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Loan Statement Prerequisite / متطلبات كشف حساب السلفة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), Loans varchar(250), LoanStatus varchar(250), LoanStatusDescriptionEn nvarchar(-1), LoanStatusDescriptionAr nvarchar(-1), LoanTypes varchar(250), LoanTypesDescriptionEn nvarchar(-1), LoanTypesDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn nvarchar(-1), JobRoleCategoriesDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), ShowNonSettledOnly bit, Summary bit

## HrLoanStatementTemp  (rows in demo: 0)
Screens: Loan Statement / ; Loan Statement / كشف حساب السلفة
Columns: ID int NOT NULL, CompanyID int, RptID int, LoanID int, LoanCode varchar(50), LoanDate datetime, LoanScheduleDate datetime, LoanDescriptionEn nvarchar(500), LoanDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), LoanTypeID int, LoanTypeDescriptionEn nvarchar(500), LoanTypeDescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), InstallmentStartDate datetime, LedgerAccountID int, VoucherID varchar(50), Temp bit
Links: RptID -> HrLoanStatementRpt.ID

## HrLoanStatus  (rows in demo: 8, SetupTableFlag)
Screens: Loan Status / حالة السلفة
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrLoanTrans  (rows in demo: 0)
Screens: Loan Trans / حركات السلف
Columns: ID int NOT NULL, CompanyID int, EmpID int, LoanID int, LoanScheduleID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AmountPrevious decimal(18,6), SettledPrevious decimal(18,6), RemainingPrevious decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), ReferenceAmount decimal(18,6), ReferenceCode varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; LoanID -> HrLoans.ID; LoanScheduleID -> HrLoanSchedule.ID

## HrLoanTypeMaxLoanValue  (rows in demo: 0, MasterTableFlag)
Screens: Loan Type Max Loan Value / اقصى قيمه للسلفة لنوع السلفة
Columns: ID int NOT NULL, CompanyID int, LoanTypeID int, SourceTypeID varchar(50), AllowanceTypeID int, MaxLoanValue float
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; SourceTypeID -> HrGenSourceTypes.ID; LoanTypeID -> HrLoanTypes.ID

## HrLoanTypes  (rows in demo: 6, SetupTableFlag)
Screens: Loan Types / أنواع السلف
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(250), DescriptionAr nvarchar(500), ActionTypeID varchar(50), MaxInstallments int, MinInstallmentValueTypeID varchar(50), MinInstallmentValue decimal(18,6), WaitingPeriodTypeID varchar(50), WaitingPeriodValue int, SharingWithDifferentLoanType bit, SharingWithSameLoanType bit, TransTypeID varchar(50), PayrollReportCategoryID int, FixedMonthlyInstallmentAmount bit, CalculatedAmount bit, FixedInstallmentNumber bit, PercentageOfVacationBalance int, PercentageOfEOSBalance int
Links: ActionTypeID -> HrGenActionTypes.ID; MinInstallmentValueTypeID -> HrGenCalculationTypes.ID; TransTypeID -> HrGenTransactionsTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrLoanWizard  (rows in demo: 0)
Screens: Loans Wizard / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Code varchar(50), TransDate datetime, TransStatusID varchar(50), LoanTypeID int, ActionTypeID varchar(50), Amount decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(-1), Currencies varchar(250), EmpGroups varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), ManualFlag bit, UpdateTransactions bit, PayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, LoanNetTotal decimal(18,6), PaymentOrderID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrLoans  (rows in demo: 0)
Screens: Loans / السلف; Loans / السلف; Loans / السلف; Loan Requests / طلب السلفة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), LoanDate datetime, LoanStatusID varchar(50), EmpID int, VacationBalance decimal(18,6), EOSBalance decimal(18,6), LoanTypeID int, ActionTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Settled decimal(18,6), Remaining decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,6), Reason varchar(250), PaymentOrderID int, LoanWizardID int, OpeningID int, OpeningTransID int, LedgerAccountID int, PayrollReportCategoryID int, IncludeInMaximumDeductionPercentage bit, SelfService bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: PaymentOrderID -> CashPaymentOrders.ID; EmpID -> HrEmpTable.ID; ActionTypeID -> HrGenActionTypes.ID; OpeningID -> HrLoanOpening.ID; OpeningTransID -> HrLoanOpeningTrans.ID; LoanStatusID -> HrLoanStatus.ID; LoanTypeID -> HrLoanTypes.ID; LoanWizardID -> HrLoanWizard.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrMOIPaymentStatus  (rows in demo: 3, SetupTableFlag)
Screens: HrMOIPaymentStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrMOIPaymentTypes  (rows in demo: 1, SetupTableFlag)
Screens: HrMOIPaymentTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrMOIPayments  (rows in demo: 0, SetupTableFlag)
Screens: HrMOIPayments / 
Columns: ID int NOT NULL, CompanyID int, PaymentStatusID varchar(50), PaymentTypeID varchar(50), OrgID int, EmpID int, Amount decimal(18,7), ReferenceType varchar(50), ReferenceRecordID int, ReferenceRecordTransID int, Note nvarchar(1000), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## HrOrgCategories  (rows in demo: 5, SetupTableFlag)
Screens: Organization Category / تصنيف الوحدة التنظيمية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrOrgDocumentTypes  (rows in demo: 0, SetupTableFlag)
Screens: Organization Document Types / انواع وثائق الشركة
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500)

## HrOrgDocuments  (rows in demo: 0, MasterTableFlag)
Screens: Organization Documents / وثائق الشركة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OrgID int, OrgDocumentTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IssueDate datetime, ExpiryDate datetime, RegistrationType int, RegistrationNo varchar(50)
Links: OrgID -> HrOrganizations.ID; OrgDocumentTypeID -> HrOrgDocumentTypes.ID

## HrOrgGrades  (rows in demo: 0, MasterTableFlag)
Screens: Employee Grades / درجات الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RankID int, BussTripGroupID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), MinimumBS decimal(18,6), MaximumBS decimal(18,6), BasicSalary decimal(18,6)
Links: BussTripGroupID -> HrBussTripGroups.ID; RankID -> HrOrgRanks.ID

## HrOrgParameter  (rows in demo: 1, SetupTableFlag)
Screens: Organization Parameters / متغيرات الهيكل التنظيمى
Columns: ID int NOT NULL, CompanyID int, GradesNumber int, DependsOnRanks bit

## HrOrgPositionJobDescription  (rows in demo: 0, MasterTableFlag)
Screens: Job Description / الوصف الوظيفي
Columns: ID int NOT NULL, CompanyID int, PositionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)
Links: PositionID -> HrOrgPositions.ID

## HrOrgPositions  (rows in demo: 30, MasterTableFlag)
Screens: Positions / المسميات الوظيفية
Columns: ID int NOT NULL, CompanyID int, JobRoleID int, JobRoleCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrgID int, ManagerPositionID int, TMSManagerPositionID int, Vacancies int, Occupancy int, AllowOverHiring bit, MaxBudget decimal(18,6), Ranks varchar(250), Grades varchar(250), UserGroupID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDated datetime, Note nvarchar(500)
Links: JobRoleCategoryID -> HrJobRoleCategories.ID; JobRoleID -> HrJobRoles.ID; OrgID -> HrOrganizations.ID; ManagerPositionID -> HrOrgPositions.ID; TMSManagerPositionID -> HrOrgPositions.ID

## HrOrgRankAllowances  (rows in demo: 0, MasterTableFlag)
Screens: Rank Allowance / البدلات
Columns: ID int NOT NULL, CompanyID int, RankID int, AllowanceTypeID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount float, ContractTypeID int, NatureOfWorkID int, Grades nvarchar(500), Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; CalculationTypeID -> HrGenCalculationTypes.ID; RankID -> HrOrgRanks.ID

## HrOrgRankDeductions  (rows in demo: 0, MasterTableFlag)
Screens: Rank Deduction / الاقتطاعات
Columns: ID int NOT NULL, CompanyID int, RankID int, DeductionTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount float, Grades nvarchar(500), Note text
Links: DeductionTypeID -> HrEmpDeductionTypes.ID; RankID -> HrOrgRanks.ID

## HrOrgRankOverheadCost  (rows in demo: 0)
Screens: Rank Overhead Cost / 
Columns: ID int NOT NULL, CompanyID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IssuedFor varchar(50), AnnualAmount decimal(18,6), MonthlyAmount decimal(18,6), GenderID int, Nationalities nvarchar(500), MaxQty int, ContractDurationFrom nvarchar(500), ContractDurationTo nvarchar(500), EOSTypes nvarchar(500), SocialSecurityPercentage decimal(18,6), SponsorTransfereApplicable bit, Grades nvarchar(500), ContractTypeID int, RankID int, Notes nvarchar(500)

## HrOrgRankOverheadCostIssuedFor  (rows in demo: 3, SetupTableFlag)
Screens: HrOrgRankOverheadCostIssuedFor / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100)

## HrOrgRanks  (rows in demo: 0, MasterTableFlag)
Screens: Employee Ranks / رتب الموظف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), GradesNumber int, MinimumBS decimal(18,6), MaximumBS decimal(18,6), ContractTypeID int, ContractDurationID int, ContractDuration int, ProbationDurationID int, BasicSalary decimal(18,6), TotalPackage decimal(18,6), WorkingHours decimal(18,2), HourlyRate decimal(18,6), CostPerHour decimal(18,6), BussTripGroupID int, LeaveTypeID int, OverTimeTypeID int, LayoffTypeID int, VacationGroupID int, TicketsNumber int, TicketClassID int, TicketsEveryYears int, TicketsAllowEncash bit, TicketsFixedPaidAmount decimal(18,6), TicketsPaidPercentage int, CalendarID int, AutoFillTimeSheet bit, AllowWebCheckin bit, Note nvarchar(500), Validate bit, MedicalClass int
Links: ContractDurationID -> HrEmpContractDurations.ID; ContractTypeID -> HrEmpContractTypes.ID; LayoffTypeID -> HrEmpLayoffTypes.ID; ProbationDurationID -> HrEmpProbationDurations.ID; OverTimeTypeID -> HrOverTimeTypes.ID; TicketClassID -> HrTicketClass.ID; VacationGroupID -> HrVacationGroups.ID

## HrOrgTypes  (rows in demo: 4, SetupTableFlag)
Screens: Organization Types / أنواع الوحدة التنظيمية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrOrganizations  (rows in demo: 23, MasterTableFlag)
Screens: Organizations / الهيكل التنظيمي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ParentID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrgTypeID int, OrgCategoryID int, CurrencyID varchar(4), TotalVacancies int, TotalOccupancy int, EmpSeqID int, ManagerPositionID int, ProjectID int, SiteID int, StoreID int, Prefix varchar(50), MapUrl varchar(-1), OrganizationEmail nvarchar(500), Telephone nvarchar(100), Fax nvarchar(100), PhoneExtension nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDated datetime, Note nvarchar(500)
Links: CurrencyID -> Currencies.ID; ParentID -> HrOrganizations.ID; OrgCategoryID -> HrOrgCategories.ID; ManagerPositionID -> HrOrgPositions.ID; OrgTypeID -> HrOrgTypes.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; EmpSeqID -> SysSequences.ID

## HrOverTime  (rows in demo: 0)
Screens: OverTime Journal / قيد العمل الاضافي; Overtime Request / طلب العمل الإضافي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransDate datetime, TransStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, OverTimeActionTypeID varchar(50), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), OverTimeTypes varchar(250), OverTimeHours decimal(18,6), OverTimeMinutes int, OverTimeMinutesApproved int, OverTimeManualAmount decimal(18,6), TotalOverTimeMinutes int, TotalOverTimeMinutesApproved int, TotalOverTimeAmount decimal(18,6), DailyDetails bit, SelfService bit, EmpTransID int, PaymentOrderID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrOverTimeActionTypes  (rows in demo: 4, SetupTableFlag)
Screens: OverTime Action Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrOverTimeStatus  (rows in demo: 7, SetupTableFlag)
Screens: OverTime Status / حالة العمل الاضافي
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), Color int

## HrOverTimeTrans  (rows in demo: 0)
Screens: OverTime Trans / 
Columns: ID int NOT NULL, CompanyID int, OverTimeID int, Checked bit, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransStatusID varchar(50), OverTimeTypeID int, OverTimeActionTypeID varchar(50), WorkingHours decimal(18,2), FromDate datetime, ToDate datetime, CurrentOverTimeHours decimal(18,6), CurrentOverTimeMinutes int, CurrentOverTimeMinutesApproved int, CurrentOverTimeManualAmount decimal(18,6), CurrentOverTimeAmount decimal(18,6), OverTimeHours decimal(18,6), OverTimeMinutes int, OverTimeMinutesApproved int, OverTimeRateAmount decimal(18,6), OverTimeManualAmount decimal(18,6), OverTimeAmount decimal(18,6), CurrencyID varchar(4), EmpTransID int, PaymentOrderID int, ValidateCheck bit, ValidateNote varchar(-1), Note nvarchar(500)
Links: OverTimeID -> HrOverTime.ID

## HrOverTimeTransDetails  (rows in demo: 0)
Screens: OverTime Trans Details / 
Columns: ID int NOT NULL, CompanyID int, OverTimeID int, OverTimeTransID int, EmpID int, Date datetime, TimeSheetStatusID varchar(50), WorkTypeID varchar(50), FromTime datetime, ToTime datetime, CurrentTimeSheetStatusID varchar(50), CurrentOverTimeHours decimal(18,6), CurrentOverTimeMinutes int, CurrentOverTimeMinutesApproved int, CurrentOverTimeManualAmount decimal(18,6), CurrentOverTimeAmount decimal(18,6), OverTimeHours decimal(18,6), OverTimeMinutes int, OverTimeMinutesApproved int, OverTimeRateAmount decimal(18,6), OverTimeManualAmount decimal(18,6), OverTimeAmount decimal(18,6), ValidateCheck bit, ValidateNote varchar(-1), Note nvarchar(-1)
Links: EmpID -> HrEmpTable.ID; OverTimeID -> HrOverTime.ID; OverTimeTransID -> HrOverTimeTrans.ID

## HrOverTimeTypeAllowancePaid  (rows in demo: 0, SetupTableFlag)
Screens: OverTime Type Allowance Paid / نوع علاوة العمل الإضافى
Columns: ID int NOT NULL, CompanyID int, AllowanceTypeID int, OverTimeTypeID int
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; OverTimeTypeID -> HrOverTimeTypes.ID

## HrOverTimeTypes  (rows in demo: 1, SetupTableFlag)
Screens: OverTime Types / أنواع العمل الإضافى
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AllowancePaidTypeID varchar(50), AllowanceTypeID int, TransTypeID varchar(50), PayrollReportCategoryID int, MaximumMinutesInMonth int, MaximumMinutesInWorkdays int, WorkdaysRate decimal(18,6), WorkdaysAmountRate decimal(18,6), MaximumMinutesInEidHolidays int, EidHolidaysRate decimal(18,6), EidHolidaysAmountRate decimal(18,6), MaximumMinutesInHolidays int, HolidaysRate decimal(18,6), HolidaysAmountRate decimal(18,6), Note nvarchar(500)
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; AllowancePaidTypeID -> HrGenAllowancePaidTypes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrPayroll  (rows in demo: 0)
Screens: All Payroll / جميع الرواتب; Payroll / الرواتب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PayrollDate datetime, PayrollStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransDate datetime, EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), IncludingUnderLayoff bit, MaximumDeductionPercentage int, ClearanceID int, FinalClearanceID int, NetTotal decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, PaymentReferenceTableName varchar(250), PaymentReferenceTableRecordID int, LedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ClearanceID -> HrEmpClearance.ID; FinalClearanceID -> HrEmpFinalClearance.ID

## HrPayrollAnnualSalaryRpt  (rows in demo: 0)
Screens: Payroll Annual Salary Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PayrollPeriodYearID int, PayrollAmountTypeID varchar(50), EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1), EmpStatus varchar(250), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), ShowEstimateMonth bit

## HrPayrollAnnualSalaryTemp  (rows in demo: 0)
Screens: Payroll Annual Salary / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), NationalityID varchar(5), NationalityDescriptionEn nvarchar(500), NationalityDescriptionAr nvarchar(500), EmpStatusID varchar(50), LastCalculatedSalary date, Month1 decimal(18,6), Month2 decimal(18,6), Month3 decimal(18,6), Month4 decimal(18,6), Month5 decimal(18,6), Month6 decimal(18,6), Month7 decimal(18,6), Month8 decimal(18,6), Month9 decimal(18,6), Month10 decimal(18,6), Month11 decimal(18,6), Month12 decimal(18,6), Temp bit
Links: RptID -> HrPayrollAnnualSalaryRpt.ID

## HrPayrollCancellation  (rows in demo: 0)
Screens: Payroll Cancellation / الغاء الراتب
Columns: ID int NOT NULL, CompanyID int, Code nvarchar(100), CancellationDate datetime, CancellationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PayrollID int, CancellationReason varchar(250), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes nvarchar(500)
Links: PayrollID -> HrPayroll.ID

## HrPayrollCancellationEmp  (rows in demo: 0)
Screens: Payroll Cancellation Employee / 
Columns: ID int NOT NULL, CompanyID int, Selected bit, PayrollCancellationID int, PayrollID int, PayrollEmpID int, ClearanceID int, FinalClearanceID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, SponsorID int, PayrollDate datetime, TransDate datetime, LastCalculatedSalary datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PayrollStatusID varchar(50), FromDate datetime, ToDate datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), NetPay decimal(18,6), PaidAmount decimal(18,6), SettledAmount decimal(18,6), SettledClearanceID int, SettledFinalClearanceID int, SocialSecurityAmount decimal(18,6), SocialSecurityPaidByCompanyAmount decimal(18,6), SocialSecurityPaidByEmployeeAmount decimal(18,6), PaymentReferenceTableName varchar(250), PaymentReferenceTableRecordID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: EmpID -> HrEmpTable.ID; PayrollCancellationID -> HrPayrollCancellation.ID; PayrollEmpID -> HrPayrollEmp.ID

## HrPayrollEmp  (rows in demo: 0)
Screens: Employee Payroll / رواتب الموظف
Columns: ID int NOT NULL, CompanyID int, PayrollID int, ClearanceID int, FinalClearanceID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, SponsorID int, SalaryPaymentMethodID int, EmpBankID int, EmpBankTypeID int, LastCalculatedSalary datetime, PayrollDate datetime, TransDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PayrollStatusID varchar(50), FromDate datetime, ToDate datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), NetPay decimal(18,6), PaidAmount decimal(18,6), SettledAmount decimal(18,6), SettledClearanceID int, SettledFinalClearanceID int, WorkDays int, OverTimeHours decimal(18,6), OverTimeMinutes int, OverTimeMinutesApproved int, OverTimeManualAmount decimal(18,6), OverTimeAmount decimal(18,6), LateHours decimal(18,6), LateMinutes int, LateMinutesApproved int, LateManualAmount decimal(18,6), LateAmount decimal(18,6), VacationDays int, AbsenceDays int, SocialSecuritySalary decimal(18,6), SocialSecurityAmount decimal(18,6), SocialSecurityPaidByCompanyAmount decimal(18,6), SocialSecurityPaidByEmployeeAmount decimal(18,6), PaymentReferenceTableName varchar(250), PaymentReferenceTableRecordID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ClearanceID -> HrEmpClearance.ID; FinalClearanceID -> HrEmpFinalClearance.ID; JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; PayrollID -> HrPayroll.ID

## HrPayrollEmpTaxSheetTemp  (rows in demo: 0)
Screens: Payroll Tax Sheet / 
Columns: ID int NOT NULL, CompanyID int, IDType int, IDCode varchar(50), Name nvarchar(500), Month int, TotalSalary decimal(18,6), SalaryDeduction decimal(18,6), TotalBoardOfDirectors decimal(18,6), BoardOfDirectorsDedcution decimal(18,6), EndOfServiceIndemnity decimal(18,6), EndOfServiceIndemnityDeduction decimal(18,6), NationalContribution decimal(18,6), PayrollID int

## HrPayrollEmpTaxTrans  (rows in demo: 0)
Screens: Employee Payroll Tax Transaction / 
Columns: ID int NOT NULL, CompanyID int, PayrollID int, PayrollEmpID int, PayrollEmpTaxID int, ClearanceID int, FinalClearanceID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, ReferenceTableName nvarchar(500), ReferenceTableRecordID int, TransTypeID varchar(50), TransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), EOSPaidAmount decimal(18,6), LedgerAccountID int, PayrollReportCategoryID int, DimensionalDistribution bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: FinalClearanceID -> HrEmpFinalClearance.ID; TransTypeID -> HrGenTransactionsTypes.ID; JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; PayrollID -> HrPayroll.ID; PayrollEmpID -> HrPayrollEmp.ID; PayrollEmpTaxID -> HrPayrollEmpTaxes.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrPayrollEmpTaxes  (rows in demo: 0)
Screens: Employee Payroll Taxes / 
Columns: ID int NOT NULL, CompanyID int, PayrollID int, PayrollEmpID int, EmpID int, FromDate datetime, ToDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TaxTypeID int, Salary decimal(18,6), TaxPercentage decimal(18,6), TaxAmount decimal(18,6)
Links: EmpID -> HrEmpTable.ID; TaxTypeID -> HrEmpTaxTypes.ID; PayrollID -> HrPayroll.ID; PayrollEmpID -> HrPayrollEmp.ID

## HrPayrollEmpTrans  (rows in demo: 0)
Screens: Employee Payroll Transactions / حركات رواتب الموظف
Columns: ID int NOT NULL, CompanyID int, PayrollID int, PayrollEmpID int, ClearanceID int, FinalClearanceID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, ReferenceTableName nvarchar(500), ReferenceTableRecordID int, TransTypeID varchar(50), TransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), EOSPaidAmount decimal(18,6), LedgerAccountID int, PayrollReportCategoryID int, DimensionalDistribution bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: FinalClearanceID -> HrEmpFinalClearance.ID; TransTypeID -> HrGenTransactionsTypes.ID; JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; PayrollID -> HrPayroll.ID; PayrollEmpID -> HrPayrollEmp.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrPayrollEmpTransDimensions  (rows in demo: 0)
Screens: Employee Payroll Transactions Dimensions / أبعاد حركات رواتب الموظف
Columns: ID int NOT NULL, CompanyID int, PayrollID int, PayrollEmpID int, PayrollEmpTransID int, ClearanceID int, FinalClearanceID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, ReferenceTableName nvarchar(500), ReferenceTableRecordID int, TransTypeID varchar(50), TransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), LedgerAccountID int, PayrollReportCategoryID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: FinalClearanceID -> HrEmpFinalClearance.ID; JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PayrollID -> HrPayroll.ID; PayrollEmpID -> HrPayrollEmp.ID; PayrollEmpTransID -> HrPayrollEmpTrans.ID; PayrollReportCategoryID -> HrPayrollReportCategories.ID

## HrPayrollGrouping  (rows in demo: 0)
Screens: Payroll Grouping / 
Columns: ID int NOT NULL, CompanyID int, PayrollID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, ReferenceTableName nvarchar(500), ReferenceTableRecordID int, TransTypeID varchar(50), TransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), LedgerAccountID int, Note nvarchar(500)
Links: JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; PayrollID -> HrPayroll.ID

## HrPayrollManualExcluded  (rows in demo: 0)
Screens: Payroll Manual Excluded / الرواتب المستثناة يدويا
Columns: ID int NOT NULL, CompanyID int, EmpID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID

## HrPayrollNotPaidRpt  (rows in demo: 0)
Screens: Payroll Not Paid Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpCompanies varchar(250), EmpCompaniesDescriptionEn varchar(-1), EmpCompaniesDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn varchar(-1), OrgCategoriesDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), CurrencyID varchar(4), StopPayrollPayment bit

## HrPayrollNotPaidTemp  (rows in demo: 0)
Screens: Payroll Not Paid / 
Columns: ID int NOT NULL, CompanyID int, RptID int, PayrollID int, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn varchar(250), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), EmpGroupID int, EmpGroupDescriptionEn nvarchar(500), EmpGroupDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), SponsorID int, SponsorDescriptionEn nvarchar(500), SponsorDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PayrollStatusID varchar(50), PayrollStatusDescriptionEn nvarchar(500), PayrollStatusDescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, NetPay decimal(18,6), PaidAmount decimal(18,6), RemainingAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), StopPayrollPayment bit, StopPayrollPaymentDescriptionEn nvarchar(500), StopPayrollPaymentDescriptionAr nvarchar(500), PayrollManualExcluded bit
Links: RptID -> HrPayrollNotPaidRpt.ID

## HrPayrollParameter  (rows in demo: 1, SetupTableFlag)
Screens: Payroll Parameters / متغيرات الرواتب
Columns: ID int NOT NULL, CompanyID int, PayrollSeqID int, PayrollReviewSeqID int, PayrollPaymentSeqID int, PayrollPaymentRejectSeqID int, PayrollCancelSeqID int, PayrollJN int, PayrollPaymentJN int, PayrollLedgerAccountID int, PayrollReportCategoryID int, ClearanceLedgerAccountID int, FinalClearanceLedgerAccountID int, IncludingUnderLayoff bit, MaximumDeductionPercentage int, PostAccruedSocialSecurity bit, CompanyPayrollReportCategoryID int

## HrPayrollPaymentGrouping  (rows in demo: 0, MasterTableFlag)
Screens: HrPayrollPaymentGrouping / 
Columns: ID int NOT NULL, CompanyID int, PayrollPaymentID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), LedgerAccountID int, Note nvarchar(500)
Links: JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; PayrollPaymentID -> HrPayrollPayments.ID

## HrPayrollPaymentRejectTrans  (rows in demo: 0)
Screens: Payroll Payment Reject Trans / حركات رفض الرواتب المدفوعة
Columns: ID int NOT NULL, CompanyID int, PayrollPaymentRejectID int, PayrollPaymentID int, PayrollPaymentTransID int, PayrollPaymentStatusID varchar(50), EmpCompanyID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), BasicSalary decimal(18,6), HousingAllowanceAmount decimal(18,6), OtherAllowanceAmount decimal(18,6), DeductionAmount decimal(18,6), SponsorID int, SponsorDescriptionEn nvarchar(500), SponsorDescriptionAr nvarchar(500), NetPay decimal(18,6), NetPayPaid decimal(18,6), NetPayRemaining decimal(18,6), PaymentAmount decimal(18,6), TransferFeesAmount decimal(18,6), NetPaymentAmount decimal(18,6), RejectedPayment bit, RejectedPaymentAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), SalaryPaymentMethodID int, BankChequeID int, BankChequeDate datetime, BeneficiaryName nvarchar(500), PaymentAmountToWordEn varchar(500), PaymentAmountToWordAr varchar(500), EmpBankTypeID int, EmpBankNameID int, EmpBankSwiftCode varchar(50), EmpBankDescriptionEn nvarchar(500), EmpBankDescriptionAr nvarchar(500), EmpBankAccountNo varchar(50), EmpBankIBAN varchar(250), ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Checked bit, Note nvarchar(500)
Links: PayrollPaymentRejectID -> HrPayrollPaymentRejects.ID; PayrollPaymentID -> HrPayrollPayments.ID; PayrollPaymentTransID -> HrPayrollPaymentTrans.ID

## HrPayrollPaymentRejects  (rows in demo: 0)
Screens: Payroll Payment Rejects / رفض الرواتب المدفوعة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PaymentRejectDate datetime, PaymentRejectStatusID varchar(50), PayrollPaymentID int, PaymentTypeID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), BankChequeLedgerAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentAmount decimal(18,6), BankChequeID int, BankChequeDate datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), LedgerVoucherID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)

## HrPayrollPaymentTrans  (rows in demo: 0)
Screens: Payroll Payment Trans / حركات دفع الرواتب
Columns: ID int NOT NULL, CompanyID int, PayrollPaymentID int, PayrollPaymentStatusID varchar(50), EmpCompanyID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), BasicSalary decimal(18,6), HousingAllowanceAmount decimal(18,6), OtherAllowanceAmount decimal(18,6), DeductionAmount decimal(18,6), SponsorID int, SponsorDescriptionEn nvarchar(500), SponsorDescriptionAr nvarchar(500), NetPay decimal(18,6), NetPayPaid decimal(18,6), NetPayRemaining decimal(18,6), PaymentAmount decimal(18,6), TransferFeesAmount decimal(18,6), NetPaymentAmount decimal(18,6), RejectedPayment bit, RejectedPaymentAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), SalaryPaymentMethodID int, BankChequeID int, BankChequeDate datetime, BeneficiaryName nvarchar(500), PaymentAmountToWordEn varchar(500), PaymentAmountToWordAr varchar(500), EmpBankTypeID int, EmpBankNameID int, EmpBankSwiftCode varchar(50), EmpBankDescriptionEn nvarchar(500), EmpBankDescriptionAr nvarchar(500), EmpBankAccountNo varchar(50), EmpBankIBAN varchar(250), ReferenceDocument varchar(50), ReferenceDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PayrollPaymentID -> HrPayrollPayments.ID

## HrPayrollPaymentTransDetails  (rows in demo: 0)
Screens: Payroll Payment Trans Details / تفاصيل حركات دفع الرواتب
Columns: ID int NOT NULL, CompanyID int, PayrollPaymentID int, PayrollPaymentTransID int, PayrollPaymentStatusID varchar(50), PayrollID int, PayrollEmpID int, ClearanceID int, FinalClearanceID int, EmpTransID int, AllowanceTypeID int, EmpCompanyID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), NetPay decimal(18,6), NetPayPaid decimal(18,6), NetPayRemaining decimal(18,6), PaymentAmount decimal(18,6), RejectedPayment bit, PayrollPaymentRejectID int, PayrollPaymentRejectTransID int, LedgerAccountID int, ReferenceDocument varchar(50), ReferenceDate datetime, Checked bit, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; PayrollID -> HrPayroll.ID; PayrollEmpID -> HrPayrollEmp.ID; PayrollPaymentRejectID -> HrPayrollPaymentRejects.ID; PayrollPaymentRejectTransID -> HrPayrollPaymentRejectTrans.ID; PayrollPaymentID -> HrPayrollPayments.ID; PayrollPaymentTransID -> HrPayrollPaymentTrans.ID; PayrollPaymentStatusID -> HrPayrollStatus.ID

## HrPayrollPaymentTransRejected  (rows in demo: 0)
Screens: Payroll Payment Trans Rejected / 
Columns: ID int NOT NULL, CompanyID int, PayrollPaymentID int, PayrollPaymentTransID int, EmpID int, NetPaymentAmount decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, Note nvarchar(1000)

## HrPayrollPayments  (rows in demo: 0)
Screens: Payroll Payment / دفع الرواتب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PayrollPaymentDate datetime, PayrollPaymentStatusID varchar(50), PaymentTypeID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountID int, PaymentAccountCode varchar(50), BankChequeLedgerAccountID int, TransferFeesTypeID int, TransferFeesLedgerAccountID int, UpdateTransferFeesAmount decimal(18,6), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PayrollTypes varchar(250), Payrolls varchar(250), PayrollDate datetime, AllowanceTypes varchar(250), EmpTransactionsWizards varchar(250), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), Sponsors varchar(250), SalaryPaymentMethods varchar(250), EmpBankTypes varchar(250), PaymentAmount decimal(18,6), BankChequeID int, BankChequeDate datetime, BeneficiaryName nvarchar(500), TransferFeesAmount decimal(18,6), NetPaymentAmount decimal(18,6), RejectedPaymentAmount decimal(18,6), ActualPaymentAmount decimal(18,6), ActualTransferFeesAmount decimal(18,6), ActualNetPaymentAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), MainCurrencyPaymentAmount decimal(18,6), MainCurrencyNetPaymentAmount decimal(18,6), MainCurrencyRejectedPaymentAmount decimal(18,6), MainCurrencyActualPaymentAmount decimal(18,6), MainCurrencyActualNetPaymentAmount decimal(18,6), FeesTypeID int, FeesLedgerAccountID int, FeesTaxGroupID int, FeesInclusiveTax bit, FeesManualTaxCalculation bit, FeesAmount decimal(18,6), FeesTaxAmount decimal(18,6), FeesAmountAfterTax decimal(18,6), FeesCurrencyID varchar(4), FeesExchangeRate decimal(18,6), FeesMainCurrencyAmount decimal(18,6), FeesMainCurrencyTaxAmount decimal(18,6), FeesMainCurrencyAmountAfterTax decimal(18,6), LedgerVoucherID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)

## HrPayrollPeriodYears  (rows in demo: 0)
Screens: Payroll Period Years / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StartPeriodDate datetime, EndPeriodDate datetime, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrPayrollReconciliationRpt  (rows in demo: 0, MasterTableFlag)
Screens: Payroll Reconciliation Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PreviousPeriodRangeID varchar(50), PeriodRangeID varchar(50), PreviousFromDate datetime, PreviousToDate datetime, ToDate datetime, FromDate datetime

## HrPayrollReconciliationTemp  (rows in demo: 0)
Screens: Payroll Reconciliation / تسوية الرواتب
Columns: ID int NOT NULL, CompanyID int, RptID int, ReconciliationTransTypeID varchar(50), Period1 nvarchar(100), Period2 nvarchar(100), Indicator varbinary
Links: RptID -> HrPayrollReconciliationRpt.ID

## HrPayrollReconciliationTransTypes  (rows in demo: 11, SetupTableFlag)
Screens: HrPayrollReconciliationTransTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrPayrollReportCategories  (rows in demo: 25, SetupTableFlag)
Screens: Payroll Report Categories / فئات تقرير الرواتب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrPayrollReportDefinitionColumns  (rows in demo: 0, SetupTableFlag)
Screens: Payroll Report Definition Columns / اعمدة تعريف تقرير كشف الرواتب
Columns: ID int NOT NULL, CompanyID int, ReportDefinitionID int, Active bit, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Bold bit, Italic bit, UnderLine bit, Size int, Color varchar(50), PayrollReportCategories varchar(250), ExcludePayrollReportCategories varchar(250), ReportDefinitionColumns varchar(250), Debit bit, Credit bit
Links: ReportDefinitionID -> HrPayrollReportDefinitions.ID

## HrPayrollReportDefinitions  (rows in demo: 0, SetupTableFlag)
Screens: Payroll Report Definitions / تعريفات تقرير الرواتب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PayrollReportGroupingID int, MenuPathEn varchar(-1), MenuPathAr varchar(-1), DefaultReport bit

## HrPayrollReportGrouping  (rows in demo: 1, SetupTableFlag)
Screens: Payroll Report Grouping / تجميع تقرير الراتب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrPayrollReportGroupingDetails  (rows in demo: 1, SetupTableFlag)
Screens: Payroll Report Grouping Details / 
Columns: ID int NOT NULL, CompanyID int, PayrollReportGroupingID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250)

## HrPayrollReportRpt  (rows in demo: 0, MasterTableFlag)
Screens: Payroll Report Prerequisite / متطلب تقرير كشف الراتب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PayrollReportDefinitionID int, PayrollID int, PayrollReportGroupingID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Automatic bit, PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Payrolls varchar(250), PayrollsDescriptionEn nvarchar(-1), PayrollsDescriptionAr nvarchar(-1), EmpCompanies varchar(250), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), EmpStatus nvarchar(500), EmpStatusDescriptionEn nvarchar(-1), EmpStatusDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Positions varchar(250), PositionsDescriptionEn nvarchar(-1), PositionsDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), SecondmentContracts varchar(250), SecondmentContractsDescriptionEn nvarchar(-1), SecondmentContractsDescriptionAr nvarchar(-1), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(-1), NationalitiesDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1)

## HrPayrollReportTemp  (rows in demo: 0)
Screens: Payroll Report Automatic Inquiry / ; Payroll Report Inquiry / 
Columns: ID int NOT NULL, CompanyID int, RptID int NOT NULL, PayrollID int, PayrollEmpID int, FromDate datetime, ToDate datetime, EmpID int, EmpCode varchar(50), EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), EmpCompanyID int, EmpCompanyDescriptionEn nvarchar(500), EmpCompanyDescriptionAr nvarchar(500), OrgCategoryID int, OrgCategoryDescriptionEn nvarchar(500), OrgCategoryDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), JobRoleCategoryID int, JobRoleCategoryDescriptionEn nvarchar(500), JobRoleCategoryDescriptionAr nvarchar(500), PositionID int, PositionDescriptionEn nvarchar(500), PositionDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), SecondmentContractID int, SecondmentContractDescriptionEn nvarchar(500), SecondmentContractDescriptionAr nvarchar(500), SponsorID int, SponsorDescriptionEn nvarchar(500), SponsorDescriptionAr nvarchar(500), PaymentMethodID int, PaymentMethodDescriptionEn nvarchar(500), PaymentMethodDescriptionAr nvarchar(500), EmpBankTypeID int, EmpBankTypeDescriptionEn nvarchar(500), EmpBankTypeDescriptionAr nvarchar(500), EmpBankNameID int, EmpBankSwiftCode varchar(50), EmpBankDescriptionEn nvarchar(500), EmpBankDescriptionAr nvarchar(500), EmpBankAccountNo varchar(50), EmpBankIBAN varchar(250), WorkDays int, VacationDays int, AbsenceDays int, SocialSecuritySalary decimal(18,6), SocialSecurityAmount decimal(18,6), SocialSecurityPaidByCompanyAmount decimal(18,6), SocialSecurityPaidByEmployeeAmount decimal(18,6), StopPayrollPayment bit, StopPayrollPaymentDescriptionEn nvarchar(500), StopPayrollPaymentDescriptionAr nvarchar(500), PayrollManualExcluded bit, A1DescriptionEn nvarchar(500), A1DescriptionAr nvarchar(500), A1Amount decimal(18,6), A1AmountTrans decimal(18,6), A1Bold bit, A1Italic bit, A1UnderLine bit, A1Size int, A1Color varchar(50), A2DescriptionEn nvarchar(500), A2DescriptionAr nvarchar(500), A2Amount decimal(18,6), A2AmountTrans decimal(18,6), A2Bold bit, A2Italic bit, A2UnderLine bit, A2Size int, A2Color varchar(50), A3DescriptionEn nvarchar(500), A3DescriptionAr nvarchar(500), A3Amount decimal(18,6), A3AmountTrans decimal(18,6), A3Bold bit, A3Italic bit, A3UnderLine bit, A3Size int, A3Color varchar(50), A4DescriptionEn nvarchar(500), A4DescriptionAr nvarchar(500), A4Amount decimal(18,6), A4AmountTrans decimal(18,6), A4Bold bit, A4Italic bit, A4UnderLine bit, A4Size int, A4Color varchar(50), A5DescriptionEn nvarchar(500), A5DescriptionAr nvarchar(500), A5Amount decimal(18,6), A5AmountTrans decimal(18,6), A5Bold bit, A5Italic bit, A5UnderLine bit, A5Size int, A5Color varchar(50), A6DescriptionEn nvarchar(500), A6DescriptionAr nvarchar(500), A6Amount decimal(18,6), A6AmountTrans decimal(18,6), A6Bold bit, A6Italic bit, A6UnderLine bit, A6Size int, A6Color varchar(50), A7DescriptionEn nvarchar(500), A7DescriptionAr nvarchar(500), A7Amount decimal(18,6), A7AmountTrans decimal(18,6), A7Bold bit, A7Italic bit, A7UnderLine bit, A7Size int, A7Color varchar(50), A8DescriptionEn nvarchar(500), A8DescriptionAr nvarchar(500), A8Amount decimal(18,6), A8AmountTrans decimal(18,6), A8Bold bit, A8Italic bit, A8UnderLine bit, A8Size int, A8Color varchar(50), A9DescriptionEn nvarchar(500), A9DescriptionAr nvarchar(500), A9Amount decimal(18,6), A9AmountTrans decimal(18,6), A9Bold bit, A9Italic bit, A9UnderLine bit, A9Size int, A9Color varchar(50), A10DescriptionEn nvarchar(500), A10DescriptionAr nvarchar(500), A10Amount decimal(18,6), A10AmountTrans decimal(18,6), A10Bold bit, A10Italic bit, A10UnderLine bit, A10Size int, A10Color varchar(50), A11DescriptionEn nvarchar(500), A11DescriptionAr nvarchar(500), A11Amount decimal(18,6), A11AmountTrans decimal(18,6), A11Bold bit, A11Italic bit, A11UnderLine bit, A11Size int, A11Color varchar(50), A12DescriptionEn nvarchar(500), A12DescriptionAr nvarchar(500), A12Amount decimal(18,6), A12AmountTrans decimal(18,6), A12Bold bit, A12Italic bit, A12UnderLine bit, A12Size int, A12Color varchar(50), A13DescriptionEn nvarchar(500), A13DescriptionAr nvarchar(500), A13Amount decimal(18,6), A13AmountTrans decimal(18,6), A13Bold bit, A13Italic bit, A13UnderLine bit, A13Size int, A13Color varchar(50), A14DescriptionEn nvarchar(500), A14DescriptionAr nvarchar(500), A14Amount decimal(18,6), A14AmountTrans decimal(18,6), A14Bold bit, A14Italic bit, A14UnderLine bit, A14Size int, A14Color varchar(50), A15DescriptionEn nvarchar(500), A15DescriptionAr nvarchar(500), A15Amount decimal(18,6), A15AmountTrans decimal(18,6), A15Bold bit, A15Italic bit, A15UnderLine bit, A15Size int, A15Color varchar(50), A16DescriptionEn nvarchar(500), A16DescriptionAr nvarchar(500), A16Amount decimal(18,6), A16AmountTrans decimal(18,6), A16Bold bit, A16Italic bit, A16UnderLine bit, A16Size int, A16Color varchar(50), A17DescriptionEn nvarchar(500), A17DescriptionAr nvarchar(500), A17Amount decimal(18,6), A17AmountTrans decimal(18,6), A17Bold bit, A17Italic bit, A17UnderLine bit, A17Size int, A17Color varchar(50), A18DescriptionEn nvarchar(500), A18DescriptionAr nvarchar(500), A18Amount decimal(18,6), A18AmountTrans decimal(18,6), A18Bold bit, A18Italic bit, A18UnderLine bit, A18Size int, A18Color varchar(50), A19DescriptionEn nvarchar(500), A19DescriptionAr nvarchar(500), A19Amount decimal(18,6), A19AmountTrans decimal(18,6), A19Bold bit, A19Italic bit, A19UnderLine bit, A19Size int, A19Color varchar(50), A20DescriptionEn nvarchar(500), A20DescriptionAr nvarchar(500), A20Amount decimal(18,6), A20AmountTrans decimal(18,6), A20Bold bit, A20Italic bit, A20UnderLine bit, A20Size int, A20Color varchar(50), AllowanceDescriptionEn nvarchar(500), AllowanceDescriptionAr nvarchar(500), AllowanceAmount decimal(18,6), AllowanceAmountTrans decimal(18,6), AllowancePayrollAmount decimal(18,6), AllowanceBold bit, AllowanceItalic bit, AllowanceUnderLine bit, AllowanceSize int, AllowanceColor varchar(50), D1DescriptionEn nvarchar(500), D1DescriptionAr nvarchar(500), D1Amount decimal(18,6), D1AmountTrans decimal(18,6), D1Bold bit, D1Italic bit, D1UnderLine bit, D1Size int, D1Color varchar(50), D2DescriptionEn nvarchar(500), D2DescriptionAr nvarchar(500), D2Amount decimal(18,6), D2AmountTrans decimal(18,6), D2Bold bit, D2Italic bit, D2UnderLine bit, D2Size int, D2Color varchar(50), D3DescriptionEn nvarchar(500), D3DescriptionAr nvarchar(500), D3Amount decimal(18,6), D3AmountTrans decimal(18,6), D3Bold bit, D3Italic bit, D3UnderLine bit, D3Size int, D3Color varchar(50), D4DescriptionEn nvarchar(500), D4DescriptionAr nvarchar(500), D4Amount decimal(18,6), D4AmountTrans decimal(18,6), D4Bold bit, D4Italic bit, D4UnderLine bit, D4Size int, D4Color varchar(50), D5DescriptionEn nvarchar(500), D5DescriptionAr nvarchar(500), D5Amount decimal(18,6), D5AmountTrans decimal(18,6), D5Bold bit, D5Italic bit, D5UnderLine bit, D5Size int, D5Color varchar(50), D6DescriptionEn nvarchar(500), D6DescriptionAr nvarchar(500), D6Amount decimal(18,6), D6AmountTrans decimal(18,6), D6Bold bit, D6Italic bit, D6UnderLine bit, D6Size int, D6Color varchar(50), D7DescriptionEn nvarchar(500), D7DescriptionAr nvarchar(500), D7Amount decimal(18,6), D7AmountTrans decimal(18,6), D7Bold bit, D7Italic bit, D7UnderLine bit, D7Size int, D7Color varchar(50), D8DescriptionEn nvarchar(500), D8DescriptionAr nvarchar(500), D8Amount decimal(18,6), D8AmountTrans decimal(18,6), D8Bold bit, D8Italic bit, D8UnderLine bit, D8Size int, D8Color varchar(50), D9DescriptionEn nvarchar(500), D9DescriptionAr nvarchar(500), D9Amount decimal(18,6), D9AmountTrans decimal(18,6), D9Bold bit, D9Italic bit, D9UnderLine bit, D9Size int, D9Color varchar(50), D10DescriptionEn nvarchar(500), D10DescriptionAr nvarchar(500), D10Amount decimal(18,6), D10AmountTrans decimal(18,6), D10Bold bit, D10Italic bit, D10UnderLine bit, D10Size int, D10Color varchar(50), D11DescriptionEn nvarchar(500), D11DescriptionAr nvarchar(500), D11Amount decimal(18,6), D11AmountTrans decimal(18,6), D11Bold bit, D11Italic bit, D11UnderLine bit, D11Size int, D11Color varchar(50), D12DescriptionEn nvarchar(500), D12DescriptionAr nvarchar(500), D12Amount decimal(18,6), D12AmountTrans decimal(18,6), D12Bold bit, D12Italic bit, D12UnderLine bit, D12Size int, D12Color varchar(50), D13DescriptionEn nvarchar(500), D13DescriptionAr nvarchar(500), D13Amount decimal(18,6), D13AmountTrans decimal(18,6), D13Bold bit, D13Italic bit, D13UnderLine bit, D13Size int, D13Color varchar(50), D14DescriptionEn nvarchar(500), D14DescriptionAr nvarchar(500), D14Amount decimal(18,6), D14AmountTrans decimal(18,6), D14Bold bit, D14Italic bit, D14UnderLine bit, D14Size int, D14Color varchar(50), D15DescriptionEn nvarchar(500), D15DescriptionAr nvarchar(500), D15Amount decimal(18,6), D15AmountTrans decimal(18,6), D15Bold bit, D15Italic bit, D15UnderLine bit, D15Size int, D15Color varchar(50), D16DescriptionEn nvarchar(500), D16DescriptionAr nvarchar(500), D16Amount decimal(18,6), D16AmountTrans decimal(18,6), D16Bold bit, D16Italic bit, D16UnderLine bit, D16Size int, D16Color varchar(50), D17DescriptionEn nvarchar(500), D17DescriptionAr nvarchar(500), D17Amount decimal(18,6), D17AmountTrans decimal(18,6), D17Bold bit, D17Italic bit, D17UnderLine bit, D17Size int, D17Color varchar(50), D18DescriptionEn nvarchar(500), D18DescriptionAr nvarchar(500), D18Amount decimal(18,6), D18AmountTrans decimal(18,6), D18Bold bit, D18Italic bit, D18UnderLine bit, D18Size int, D18Color varchar(50), D19DescriptionEn nvarchar(500), D19DescriptionAr nvarchar(500), D19Amount decimal(18,6), D19AmountTrans decimal(18,6), D19Bold bit, D19Italic bit, D19UnderLine bit, D19Size int, D19Color varchar(50), D20DescriptionEn nvarchar(500), D20DescriptionAr nvarchar(500), D20Amount decimal(18,6), D20AmountTrans decimal(18,6), D20Bold bit, D20Italic bit, D20UnderLine bit, D20Size int, D20Color varchar(50), DeductionDescriptionEn nvarchar(500), DeductionDescriptionAr nvarchar(500), DeductionAmount decimal(18,6), DeductionAmountTrans decimal(18,6), DeductionPayrollAmount decimal(18,6), DeductionBold bit, DeductionItalic bit, DeductionUnderLine bit, DeductionSize int, DeductionColor varchar(50), NetDescriptionEn nvarchar(500), NetDescriptionAr nvarchar(500), NetAmount decimal(18,6), NetAmountTrans decimal(18,6), NetPayrollAmount decimal(18,6), NetBold bit, NetItalic bit, NetUnderLine bit, NetSize int, NetColor varchar(50), PayrollReportGroupingID int, PayrollReportGroupingDetailsID int, PayrollReportGroupingDetailsDescriptionEn nvarchar(500), PayrollReportGroupingDetailsDescriptionAr nvarchar(500), Temp int
Links: JobRoleCategoryID -> HrJobRoleCategories.ID; RptID -> HrPayrollReportRpt.ID

## HrPayrollReviewEmp  (rows in demo: 0)
Screens: Employee Payroll Review / مراجعة كشف راتب الموظف
Columns: ID int NOT NULL, CompanyID int, PayrollReviewID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, SecondmentContractID int, SponsorID int, ProjectID int, PayrollReviewDate datetime, TransDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PayrollReviewStatusID varchar(50), FromDate datetime, ToDate datetime, BasicSalary decimal(18,6), TotalPackage decimal(18,6), BasicSalaryInPeriod decimal(18,6), OverTimeInPeriod decimal(18,6), LateInPeriod decimal(18,6), AnnualVacationAmountInPeriod decimal(18,6), AllowanceInPeriod decimal(18,6), DeductionInPeriod decimal(18,6), SocialSecurity decimal(18,6), TotalPackageInPeriod decimal(18,6), AllowanceTransactions decimal(18,6), AllowanceTransactionsSuggestion decimal(18,6), DeductionTransactionsMandatory decimal(18,6), DeductionTransactions decimal(18,6), DeductionTransactionsSuggestion decimal(18,6), LoansMandatory decimal(18,6), Loans decimal(18,6), LoansSuggestion decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), NetPay decimal(18,6), WorkDays int, AnnualVacationDays int, VacationDays int, AbsenceDays int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; PayrollReviewID -> HrPayrollReviews.ID

## HrPayrollReviewEmpTrans  (rows in demo: 0)
Screens: Employee Payroll Review Transaction / حركات مراجعة كشف راتب الموظف
Columns: ID int NOT NULL, CompanyID int, PayrollReviewID int, PayrollReviewEmpID int, EmpCompanyID int, EmpID int, OrgCategoryID int, OrgID int, JobRoleCategoryID int, PositionID int, ProjectID int, SecondmentContractID int, ReferenceTableName nvarchar(500), ReferenceTableRecordID int, TransTypeID varchar(50), TransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), EOSPaidAmount decimal(18,6), LedgerAccountID int, PayrollReportCategoryID int, DimensionalDistribution bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: JobRoleCategoryID -> HrJobRoleCategories.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; PayrollReviewEmpID -> HrPayrollReviewEmp.ID; PayrollReviewID -> HrPayrollReviews.ID

## HrPayrollReviews  (rows in demo: 0)
Screens: Payroll Reviews / استعراض الرواتب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PayrollReviewDate datetime, PayrollReviewStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TransDate datetime, EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), IncludingUnderLayoff bit, SetZeroTransactions bit, NetTotal decimal(18,6), LedgerAccountID int, LedgerVoucherID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## HrPayrollSlipRpt  (rows in demo: 0, MasterTableFlag)
Screens: Payroll Slip / كشف الرواتب; My Payroll Slip / كشف رواتبي
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpCompanies varchar(250), EmpCompaniesDescriptionEn varchar(-1), EmpCompaniesDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn varchar(-1), OrgCategoriesDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), CurrencyID varchar(4)

## HrPayrollSlipTemp  (rows in demo: 0)
Screens: Payroll Slip / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpPayrollID int, PayrollID int, FinalClearanceID int, EmpID int, EmpCode varchar(50), EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), OrgID int, OrgDescriptionEn nvarchar(500), OrgDescriptionAr nvarchar(500), PayrollDate datetime, TransDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PayrollStatusID varchar(50), FromDate datetime, ToDate datetime, Debit decimal(18,6), Credit decimal(18,6), WorkDays int, AnnualVacationDays int, VacationDays int, AbsenceDays int, NetPay decimal(18,6), PaidAmount decimal(18,6), NetPayRemaining decimal(18,6), UserID int
Links: RptID -> HrPayrollSlipRpt.ID

## HrPayrollStatus  (rows in demo: 9, SetupTableFlag)
Screens: Payroll Status / حالة الراتب
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrPayrollSuspend  (rows in demo: 0)
Screens: Employee Payroll Suspend / رواتب الموظفين معلقة
Columns: ID int NOT NULL, CompanyID int, EmpID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID

## HrPayrollTypes  (rows in demo: 4, SetupTableFlag)
Screens: Payroll Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrPayrollUntilTypes  (rows in demo: 4, SetupTableFlag)
Screens: Payroll Until Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrRecApplicantCertificate  (rows in demo: 0)
Screens: Recruitment Applicant Certificate / شهادة مقدم الطلب
Columns: ID int NOT NULL, CompanyID int, EmpID int, ApplicantID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), SkillLevelID int, ExperienceYearsID int, LastUsedID int

## HrRecApplicantEducations  (rows in demo: 0)
Screens: Recruitment Educations / الخبرات العلمية للمتقدم
Columns: ID int NOT NULL, CompanyID int, EmpID int, ApplicantID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), Institution varchar(250), CountryID varchar(250), CityID varchar(250), DegreeID int, Major int, GPA decimal(18,6), CompletionDate datetime
Links: EmpID -> HrEmpTable.ID; ApplicantID -> HrRecApplicants.ID

## HrRecApplicantExperiences  (rows in demo: 0)
Screens: Recruitment Experiences / الخبرات العملية للمتقدم
Columns: ID int NOT NULL, CompanyID int, EmpID int, ApplicantID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), StartDate datetime, EndDate datetime, Location varchar(250), Address nvarchar(500), CompanyIndustry int, CompanyName nvarchar(500), Note nvarchar(1000)
Links: EmpID -> HrEmpTable.ID; ApplicantID -> HrRecApplicants.ID

## HrRecApplicantLanguages  (rows in demo: 0)
Screens: Recruitment Languages / لغات المتقدم
Columns: ID int NOT NULL, CompanyID int, EmpID int, ApplicantID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), SkillLevelID int, ExperienceYearsID int, LastUsedID int
Links: EmpID -> HrEmpTable.ID; ApplicantID -> HrRecApplicants.ID

## HrRecApplicantReferences  (rows in demo: 0)
Screens: Recruitment References / مراجع التوظيف
Columns: ID int NOT NULL, CompanyID int, EmpID int, ApplicantID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), JobTitle varchar(250), CompanyName nvarchar(500), Tel int, EmailAddress varchar(50)
Links: EmpID -> HrEmpTable.ID; ApplicantID -> HrRecApplicants.ID

## HrRecApplicantSkills  (rows in demo: 0)
Screens: Recruitment Skills / مهارات المتقدم
Columns: ID int NOT NULL, CompanyID int, EmpID int, ApplicantID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SkillLevelID int, ExperienceYearsID int, LastUsedID int
Links: EmpID -> HrEmpTable.ID; ApplicantID -> HrRecApplicants.ID

## HrRecApplicantTraining  (rows in demo: 0)
Screens: Recruitment Training / تدريب التوظيف
Columns: ID int NOT NULL, CompanyID int, EmpID int, ApplicantID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), TrainingDate datetime, TotalHours int

## HrRecApplicants  (rows in demo: 0, MasterTableFlag)
Screens: Applicants / طلبات التوظيف
Columns: ID int NOT NULL, CompanyID int, FullNameEn nvarchar(500), FullNameAr nvarchar(500), FirstNameEn nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEn nvarchar(100), FirstNameAr nvarchar(100), SecondNameAr nvarchar(100), ThirdNameAr nvarchar(100), FamilyNameAr nvarchar(100), Age decimal(18,0), ExperianceYears decimal(18,0), LastJobTitle varchar(255), GenderID int, BirthDate datetime, NationalityID varchar(5), NationalID varchar(50), MaritalStatusID int, NumberOfDependents float, CountryID varchar(50), CityID varchar(50), Address nvarchar(100), Mobile varchar(50), Email varchar(50), HasDrivingLicense bit, EmploymentTypeID int, WorkTimeTypeID int, ExpectedMonthlySalary decimal(18,6), CurrencyID varchar(4), VisaTypeID int, Blocked bit, CreatedUser int, CreatedDate datetime

## HrRecAppliedJobs  (rows in demo: 0)
Screens: Applied Job / الوظيفة التطبيقية
Columns: ID int NOT NULL, CompanyID int, JobPostID int NOT NULL, ApplicantID int, Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## HrRecEmpRequestType  (rows in demo: 2, SetupTableFlag)
Screens: HrRecEmpRequestType / 
Columns: ID varchar(50) NOT NULL, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrRecInterviewStatus  (rows in demo: 6, SetupTableFlag)
Screens: Recruitment Interview Status / حالة مقابلة المتقدم
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrRecInterviews  (rows in demo: 0, MasterTableFlag)
Screens: Interviews / المقابلات
Columns: ID int NOT NULL, CompanyID int, JobPostID int, ApplicantID int, ApplicantName nvarchar(510), Mobile nvarchar(510), InterviewDate datetime, InterviewsStatusID varchar(50), InterviewType int, CurrentYearOfExperience int, ExpectedHireDate datetime, ExpectedMonthlySalary decimal(18,6), CurrencyID varchar(4), InterviewedBy int, InterviewResult int, CalledDate datetime, Note nvarchar(3000), NextActionDate datetime, NextActionNote varchar(1500), CreatedDate datetime, CreatedUser varchar(50)

## HrRecJobOfferSocialSecurity  (rows in demo: 0)
Screens: Job Offer Social Security / 
Columns: ID int NOT NULL, CompanyID int, ApplicantID int, FromDate datetime, ToDate datetime, Salary decimal(18,6), Active bit, JobOfferID int

## HrRecJobOfferSocialSecurityDetails  (rows in demo: 0)
Screens: Job Offer Social Security Details / 
Columns: ID int NOT NULL, CompanyID int, SocialSecurityID int, ApplicantID int, FromDate datetime, ToDate datetime, Salary decimal(18,6), SocialSecurityTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), PaidByCompanyAmount decimal(18,6), PaidByEmployeeAmount decimal(18,6), Active bit

## HrRecJobOfferStatus  (rows in demo: 7, SetupTableFlag)
Screens: Recruitment Job offer Status / حالة عرض العمل للمتقدم
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrRecJobOffers  (rows in demo: 0)
Screens: Job Offers / عروض الوظيفة
Columns: ID int NOT NULL, CompanyID int, JobOfferDate datetime, JobOfferStatusID varchar(50), ApplicantID int, RankID int, PositionID int, JobOfferDescription nvarchar(3000), NationalID varchar(50), NationalityID varchar(5), BasicSalary decimal(18,6), CurrencyID varchar(4), ContractTypeID int, ContractDurationID int, ContractDuration int, ProbationDurationID int, VacationGroupID int, InsuranceClassID int, InsurancePercentage decimal(18,3), CountryID varchar(10), CityID int, TicketsNumber varchar(255), NatureOfWorkID int, DirectManager int, TotalPakage decimal(18,6), JobPostID int, CreatedUser int, CreatedDate datetime

## HrRecJobOffersAllowances  (rows in demo: 0)
Screens: Job Offers Allowances / 
Columns: ID int NOT NULL, CompanyID int, AllowanceTypeID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount float, Amount decimal(18,6), ManagedByCompany bit, JobOfferID int, Note nvarchar(500)

## HrRecJobOffersDeductions  (rows in demo: 0)
Screens: Job Offer Deductions / 
Columns: ID int NOT NULL, CompanyID int, DeductionTypeID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount float, Amount decimal(18,6), JobOfferID int, Note nvarchar(500)

## HrRecJobPostStatus  (rows in demo: 5, SetupTableFlag)
Screens: Recruitment Job Post Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color varchar(255)

## HrRecJobPosts  (rows in demo: 0)
Screens: Job Post / اعلان توظيف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), JobPostStatusID varchar(20), EmploymentTypeID int, WorkTimeTypeID int, OrgID int, PositionID int, GenderID int, NationalityID varchar(5), MaritalStatusID int, NumberOfVacancies float, CountryID varchar(50), CityID varchar(50), Address nvarchar(100), HasDrivingLicense bit, ExpectedMonthlySalary decimal(18,6), ExperianceYears decimal(18,0), CurrencyID varchar(4), Note nvarchar(1000), CreatedUser int, CreatedDate datetime, JobPostDate datetime, JobPostTypes int, Project int, DurationOfSearch varchar(255), ExpectedJoindate datetime, EmpRequestType varchar(50), MaxPositionBudget int

## HrRecJobScreening  (rows in demo: 0)
Screens: Jop screening / فحص الوظيفه
Columns: ID int NOT NULL, CompanyID int, JobPostID int NOT NULL, JobScreeningStatusID varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## HrRecJobScreeningApplicants  (rows in demo: 0)
Screens: Job Screening Applicants / 
Columns: ID int NOT NULL, CompanyID int, ApplicantID int, InterviewID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), HRConfirmation bit, DepartmentConfirmation bit, JobScreeningID int

## HrRecJobScreeningStatus  (rows in demo: 5, SetupTableFlag)
Screens: HrRecJobScreeningStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color varchar(255)

## HrRecVisa  (rows in demo: 0, MasterTableFlag)
Screens: Visa / التأشيرات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), ReferenceNumber varchar(250), IssueDate datetime, ExpiryDate datetime

## HrRecVisaDetails  (rows in demo: 0, MasterTableFlag)
Screens: Recruitment Visa Details / تفاصيل فيزا المتقدم; Visa Transactions / حركات التأشيرة
Columns: ID int NOT NULL, CompanyID int, RecVisaID int, CountryID varchar(25), NumberOfVisa int, PositionID int, AgentID int
Links: RecVisaID -> HrRecVisa.ID

## HrRecVisaStatus  (rows in demo: 0, SetupTableFlag)
Screens: Recruitment Visa Status / حالة فيزا المتقدم
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrRecVisaTrans  (rows in demo: 0)
Screens: Recruitment Visa Trans / حركات فيزا المتقدم
Columns: ID int NOT NULL, CompanyID int, RecVisaID varchar(50), NationalityID int, PositionID int, PlaceToCome int, Qty int, AgentID int

## HrSkills  (rows in demo: 0, MasterTableFlag)
Screens: Skills List / قائمة المهارات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTaxReportCategories  (rows in demo: 5, SetupTableFlag)
Screens: Tax Report Categories / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTicketClass  (rows in demo: 0, SetupTableFlag)
Screens: Ticket Class / درجة التذكرة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTicketRanges  (rows in demo: 0, SetupTableFlag)
Screens: Ticket Ranges / نطاقات التذاكر
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromYear int, ToYear int

## HrTicketRouteDestinationPrices  (rows in demo: 0)
Screens: Ticket Route Destination Prices / 
Columns: ID int NOT NULL, CompanyID int, TicketRouteID int, TicketClassID varchar(50), TicketRangeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LowPrice decimal(18,6), HighPrice decimal(18,6), AvgPrice decimal(18,6)
Links: ID -> HrTicketRouteDestinationPrices.ID

## HrTicketRouteDestinations  (rows in demo: 0, SetupTableFlag)
Screens: Ticket Route Destinations / مسارات التذاكر
Columns: ID int NOT NULL, CompanyID int, FromCityID int, ToCityID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTimeEidHolidays  (rows in demo: 0, MasterTableFlag)
Screens: Eid Holidays / عطلة العيد
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), FromDate datetime, ToDate datetime, Calendars varchar(50)

## HrTimeParameter  (rows in demo: 1, SetupTableFlag)
Screens: Time Management Parameters / متغيرات إدارة الأوقات
Columns: ID int NOT NULL, CompanyID int, VacationIntermediateLedgerAccountID int, VacationPayrollReportCategoryID int, MonthDaysAsID varchar(50), TSAutoFillSeqID int, TSManualFillSeqID int, AbsenceSeqID int, AbsenceCancelSeqID int, VacationRequestSeqID int, VacationCancelSeqID int, VacationReturnSeqID int, EmpCalendarSyncSeqID int, OverTimeRequestSeqID int, OverTimeRequestWizardSeqID int, OverTimeDailyDetails bit, OverTimeActionTypeID varchar(50), OverTimeAllowanceTypeID int, LeaveRequestSeqID int, LeaveCancelSeqID int, LateDeductionTypeID int, BasicSalaryPaid bit, IncludeHolidays bit, IncludeEidHolidays bit, VacationDaysToIncludeLastHolidays int, AllowanceTypeID int, DeductionTypeID int, VacationBalanceValidationID varchar(50), DailyDetails bit
Links: MonthDaysAsID -> HrGenMonthDaysAs.ID

## HrTimeSheetAutoFill  (rows in demo: 0)
Screens: Time Sheet Auto Fill / تعبئة الدوام التلقائية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TSAutoFillStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: TSAutoFillStatusID -> AccountJournalStatus.ID

## HrTimeSheetMain  (rows in demo: 0)
Screens: Main TimeSheet / جدول الدوام الرئيسي
Columns: ID int NOT NULL, CompanyID int, EmpID int, OrgID int, PositionID int, ProjectID int, Date datetime, TimeSheetStatusID varchar(50), WorkTypeID varchar(50), WorkHour decimal(18,6), VacationTypeID int, VacationRequestID int, AbsenceTypeID int, AbsenceID int, OverTimeHours decimal(18,6), OverTimeMinutes int, OverTimeMinutesApproved int, OverTimeRateAmount decimal(18,6), OverTimeManualAmount decimal(18,6), OverTimeAmount decimal(18,6), LateHours decimal(18,6), LateMinutes int, LateMinutesApproved int, LateRateAmount decimal(18,6), LateManualAmount decimal(18,6), LateAmount decimal(18,6), PayrollReference int, PayrollCalculated bit, UpdatedTimeSheetStatusID varchar(50), UpdatedWorkTypeID varchar(50), UpdatedVacationTypeID int, UpdatedVacationRequestID int, UpdatedAbsenceTypeID int, UpdatedAbsenceID int, EOSExcluded bit, AnnualVacationExcluded bit, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; TimeSheetStatusID -> HrTimeSheetStatus.ID; WorkTypeID -> HrTimeWorkTypes.ID; ProjectID -> ProjectTable.ID

## HrTimeSheetMainDimensions  (rows in demo: 0)
Screens: Main TimeSheet Dimensions / أبعاد جدول الدوام الرئيسي
Columns: ID int NOT NULL, CompanyID int, TimeSheetMainID int, EmpID int, OrgID int, PositionID int, ProjectID int, Date datetime, TimeSheetStatusID varchar(50), WorkTypeID varchar(50), WorkHour decimal(18,2), WorkPercentage decimal(18,6)
Links: EmpID -> HrEmpTable.ID; TimeSheetMainID -> HrTimeSheetMain.ID

## HrTimeSheetMainValidateRpt  (rows in demo: 0, MasterTableFlag)
Screens: HrTimeSheetMainValidateRpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, EmpID int, OrgID int

## HrTimeSheetMainValidateTemp  (rows in demo: 0)
Screens: TimeSheet Main Validate / التحقق من صحة جدول الدوام الرئيسي
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID int, Date date, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)
Links: RptID -> HrTimeSheetMainValidateRpt.ID

## HrTimeSheetManualFill  (rows in demo: 0)
Screens: Time Sheet Manual Fill / تعبئة الدوام يدويا
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TSManualFillStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), TimesheetManagers varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), IncludingUnderLayoff bit, DailyDetails bit, OverTimeHours decimal(18,6), OverTimeMinutes int, OverTimeMinutesApproved int, OverTimeManualAmount decimal(18,6), LateHours decimal(18,6), LateMinutes int, LateMinutesApproved int, LateManualAmount decimal(18,6), AbsenceTypeID int, DeductionTypeID int, CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), PayrollReportCategoryID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: TSManualFillStatusID -> AccountJournalStatus.ID

## HrTimeSheetManualFillTrans  (rows in demo: 0)
Screens: Time Sheet Manual Fill Trans / حركات تعبئة الدوام يدويا
Columns: ID int NOT NULL, CompanyID int, TSManualFillID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, OrgID int, PositionID int, ProjectID int, EmpCompanyID int, WorkingHours decimal(18,2), FromDate datetime, ToDate datetime, DurationDays int, WorkDaysCurrent int, EidHolidaysCurrent int, HolidaysCurrent int, VacationDaysCurrent int, AbsenceDaysCurrent int, WorkDays int, AbsenceDays int, OverTimeHours decimal(18,6), OverTimeMinutes int, OverTimeMinutesApproved int, OverTimeRateAmount decimal(18,6), OverTimeManualAmount decimal(18,6), OverTimeAmount decimal(18,6), LateHours decimal(18,6), LateMinutes int, LateMinutesApproved int, LateRateAmount decimal(18,6), LateManualAmount decimal(18,6), LateAmount decimal(18,6), DeductionTypeID int, CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), InstallmentStartDate datetime, InstallmentNumber int, InstallmentAmount decimal(18,6), Amount decimal(18,6), PayrollReportCategoryID int, ValidateCheck bit, ValidateNote varchar(-1), Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; OrgID -> HrOrganizations.ID; PositionID -> HrOrgPositions.ID; TSManualFillID -> HrTimeSheetManualFill.ID; ProjectID -> ProjectTable.ID

## HrTimeSheetManualFillTransAbsence  (rows in demo: 0)
Screens: Time Sheet Manual Fill Trans Absence / حركات تعبئة الغياب يدويا
Columns: ID int NOT NULL, CompanyID int, TSManualFillID int, TSManualFillTransID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, FromDate datetime, ToDate datetime, AbsenceTypeID int, AbsenceID int, Note nvarchar(-1)
Links: AbsenceID -> HrAbsences.ID; AbsenceTypeID -> HrAbsenceTypes.ID; EmpID -> HrEmpTable.ID; TSManualFillID -> HrTimeSheetManualFill.ID; TSManualFillTransID -> HrTimeSheetManualFillTrans.ID

## HrTimeSheetManualFillTransDetails  (rows in demo: 0)
Screens: Time Sheet Manual Fill Trans Details / 
Columns: ID int NOT NULL, CompanyID int, TSManualFillID int, TSManualFillTransID int, EmpID int, Date datetime, TimeSheetStatusID varchar(50), WorkTypeID varchar(50), AbsenceTypeID int, OverTimeHours decimal(18,6), OverTimeMinutes int, OverTimeMinutesApproved int, OverTimeRateAmount decimal(18,6), OverTimeManualAmount decimal(18,6), OverTimeAmount decimal(18,6), LateHours decimal(18,6), LateMinutes int, LateMinutesApproved int, LateRateAmount decimal(18,6), LateManualAmount decimal(18,6), LateAmount decimal(18,6), ValidateCheck bit, ValidateNote varchar(-1), Note nvarchar(-1)
Links: EmpID -> HrEmpTable.ID; TSManualFillID -> HrTimeSheetManualFill.ID; TSManualFillTransID -> HrTimeSheetManualFillTrans.ID

## HrTimeSheetManualFillTransImport  (rows in demo: 0)
Screens: Time Sheet Manual Fill Trans / حركات تعبئة الدوام يدويا
Columns: ID int NOT NULL, CompanyID int, TSManualFillID int, EmpID int, EmpCode varchar(50), EmpDescriptionEn varchar(250), EmpDescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, OverTimeMinutesApproved int, OverTimeManualAmount decimal(18,6), LateMinutesApproved int, LateManualAmount decimal(18,6), AbsenceDays int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; TSManualFillID -> HrTimeSheetManualFill.ID

## HrTimeSheetStatus  (rows in demo: 3, SetupTableFlag)
Screens: TimeSheet Status / حالة جدول الدوام
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrTimeWorkTypes  (rows in demo: 5, SetupTableFlag)
Screens: Time Work Types / انواع الايام
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500)

## HrTmsAdvanceJustification  (rows in demo: 0)
Screens: HrTmsAdvanceJustification / 
Columns: ID int NOT NULL, EmpID int, JustificationType varchar(50), JustificationTypeID int, DateFrom datetime, DateTo datetime, Note nvarchar(500)

## HrTmsAttendanceDeductionTypes  (rows in demo: 0, SetupTableFlag)
Screens: Attendance Deduction Types / أنواع خصم الحضور
Columns: ID int NOT NULL, CompanyID int, AttendanceDeductionType varchar(50), AttendanceDeductionPersentage float, FromDate datetime, ToDate datetime

## HrTmsCalendarDescription  (rows in demo: 0, SetupTableFlag)
Screens: Calender Description / الوصف
Columns: ID int NOT NULL, CompanyID int, CalendarID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Notes varchar(500)
Links: CalendarID -> HrTmsCalendars.ID

## HrTmsCalendarDetailTypes  (rows in demo: 2, SetupTableFlag)
Screens: Calendar Types / أنواع التقويم; Calendar Details Types / أنواع تفاصيل التقويم
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTmsCalendarPeriodDetails  (rows in demo: 0, SetupTableFlag)
Screens: Calendar Period Details / تفاصيل فترات التقويم
Columns: ID int NOT NULL, CompanyID int, CalendarID int, CalendarPeriodID int, CalendarDetailTypeID varchar(50), FromDate datetime, ToDate datetime, StartTime datetime, EndTime datetime, Saturday bit, Sunday bit, Monday bit, Tuesday bit, Wednesday bit, Thursday bit, Friday bit
Links: CalendarDetailTypeID -> HrTmsCalendarDetailTypes.ID; CalendarPeriodID -> HrTmsCalendarPeriods.ID; CalendarID -> HrTmsCalendars.ID

## HrTmsCalendarPeriods  (rows in demo: 3, SetupTableFlag)
Screens: Calendar Periods / فترات التقويم
Columns: ID int NOT NULL, CompanyID int, CalendarID int, Priority int, CalendarTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StartTime datetime, Duration decimal(18,3), EndTime datetime, PreOvertimeDuration decimal(18,3), Saturday bit, Sunday bit, Monday bit, Tuesday bit, Wednesday bit, Thursday bit, Friday bit, CalendarVersionID int
Links: CalendarID -> HrTmsCalendars.ID

## HrTmsCalendarTypeVersions  (rows in demo: 13, SetupTableFlag)
Screens: Calendar Type Versions / 
Columns: ID int NOT NULL, CompanyID int, Active bit, Version int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, BreakFlag bit, CreatedUser int, CreatedDate datetime, CalendarTypeID int

## HrTmsCalendarTypes  (rows in demo: 5, SetupTableFlag)
Screens: Calendar Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, BreakFlag bit, StartTime datetime, Duration decimal(18,3), EndTime datetime, CalendarTypeVersionID int

## HrTmsCalendarVersions  (rows in demo: 11, SetupTableFlag)
Screens: Calendar Versions / 
Columns: ID int NOT NULL, CompanyID int, CalendarID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Version int, CreatedUser int, CreatedDate datetime

## HrTmsCalendars  (rows in demo: 3, SetupTableFlag)
Screens: Calendars / التقويمات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalendarVersionID int

## HrTmsDailyLogStatus  (rows in demo: 3, SetupTableFlag)
Screens: HrTmsDailyLogStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTmsDailyLogs  (rows in demo: 0)
Screens: Daily Logs / السجلات اليومية
Columns: ID int NOT NULL, CompanyID int, CompanyBranchID int, EmpID int, LogStatusID varchar(50), LogType varchar(50), LogDateTime datetime, ServerLogDateTime datetime, MapUrl varchar(-1), Address nvarchar(510), Barcode varchar(255), DeviceID int, TMSEmpCode varchar(50), ImportID int, TmsEmployeeID int, OfflineFlag bit, ValidateCheck bit, ValidateNote varchar(-1), ValidateNoteAr varchar(-1), Note nvarchar(1000)
Links: EmpID -> HrEmpTable.ID

## HrTmsDeviceEmployees  (rows in demo: 0, SetupTableFlag)
Screens: TMS Devices / أجهزه نظام إدارة الوقت
Columns: ID int NOT NULL, CompanyID int, DeviceID int, EmpID int, TMSEmpCode varchar(50)
Links: ID -> HrTmsDeviceEmployees.ID

## HrTmsDevices  (rows in demo: 0, MasterTableFlag)
Screens: TMS Devices / أجهزه نظام إدارة الوقت
Columns: ID int NOT NULL, CompanyID int, Active bit NOT NULL, DeviceCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IPAdress nchar(40) NOT NULL, PortNumber int, Model varchar(50), DevicePassword varchar(50)

## HrTmsEmployees  (rows in demo: 0, MasterTableFlag)
Screens: EmployeeAttendance / حضور الموظف; MyTeamAttendance / حضور فريقي
Columns: ID int NOT NULL, CompanyID int, EmpID int, TransactionDate datetime, TransactionStatusID varchar(50), CurrentAttendanceStatusID varchar(50), AttendanceStatusID varchar(50), CurrentTimesheetStatusID varchar(50), TimesheetStatusID varchar(50), CurrentDayStatusID varchar(50), DayStatusID varchar(50), CurrentWorkTypeID varchar(50), WorkTypeID varchar(50), EmployeeConfirmFlag bit, ManagerConfirmFlag bit, StartTime datetime, EndTime datetime, ActualStartTime datetime, ActualEndTime datetime, OriginalLateMinutes int, LateJustificationTypeID int, LateJustificationNote varchar(-1), EmpApprovedLateMinutes int, ManagerApprovedLateMinutes decimal(18,0), LateManagerNote varchar(-1), OriginalEarlyMinutes int, EarlyJustificationTypeID int, EarlyJustificationNote varchar(-1), EmpApprovedEarlyMinutes decimal(18,0), ManagerApprovedEarlyMinutes decimal(18,0), EarlyManagerNote varchar(-1), OriginalOverTimeMinutes int, OverTimeJustificationTypeID int, OverTimeJustificationNote varchar(-1), EmpApprovedOverTimeMinutes int, ManagerApprovedOverTimeMinutes int, OverTimeRate decimal(18,6), OverTimeManagerNote varchar(-1), CalendarID int, CalendarPeriodID int, CalendarVersionID int, SpecialCalendarID int, SpecialCalendarTransID int, AbsenceTypeID int, TmsPostingID int, PeriodSummaryID int

## HrTmsJustificationTypes  (rows in demo: 12, SetupTableFlag)
Screens: Justification Types / أنواع الأعذار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), JustificationType varchar(50)

## HrTmsLogsImport  (rows in demo: 0)
Screens: HrTmsLogsImport / 
Columns: ID int NOT NULL, CompanyID int, ImportDate datetime, ImportStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime, DeviceID int, IgnoreError bit, DirectTmsApproval bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## HrTmsLogsImportStatus  (rows in demo: 3, SetupTableFlag)
Screens: HrTmsLogsImportStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrTmsPeriodSummary  (rows in demo: 6, SetupTableFlag)
Screens: TMS Period Summary / 
Columns: ID int NOT NULL, CompanyID int, SummaryStatusID varchar(50), ToDate datetime, DescriptionEn nvarchar(-1), DescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)

## HrTmsPeriodSummaryStatus  (rows in demo: 3, SetupTableFlag)
Screens: TMS Period Summary Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(-1), DescriptionAr nvarchar(-1), Color int

## HrTmsPeriodSummaryTrans  (rows in demo: 0)
Screens: TMS  Period Summary Trans / 
Columns: ID int NOT NULL, CompanyID int, SummaryID int, EmpID int, DescriptionEn nvarchar(-1), DescriptionAr nvarchar(-1), FromDate datetime, ToDate datetime, WorkedHours decimal(18,6), ActualWorkedHours decimal(18,6), OriginalLateMinutes int, EmpApprovedLateMinutes int, ManagerApprovedLateMinutes int, GraceLateMinutes int, FinalLateMinutes int, OriginalEarlyMinutes int, EmpApprovedEarlyMinutes int, ManagerApprovedEarlyMinutes int, GraceEarlyLeaveMinutes int, FinalEarlyMinutes int, OriginalOverTimeMinutes int, EmpApprovedOverTimeMinutes int, ManagerApprovedOverTimeMinutes int, FinalOverTimeMinutes decimal(18,6), EmployeeCostPerHour decimal(18,6), EmployeeCostPerMinute decimal(18,6), TotalDeductionAmount decimal(18,6), TotalAllowanceAmount decimal(18,6), CurrencyID varchar(4), TotalVacationDays decimal(18,6), VacationAdjustmentID int, TmsRuleID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note varchar(-1)

## HrTmsPosting  (rows in demo: 0, MasterTableFlag)
Screens: Tms posting / ترحيل الجدول الزمني
Columns: ID int NOT NULL, CompanyID int, TransactionStatusID varchar(50), TransactionDate datetime, ToDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), Employees varchar(250), Currencies varchar(250), EmpGroups varchar(250), Projects varchar(250), SecondmentContracts varchar(250), Nationalities varchar(250), TotalCreatedMinutes int, TotalApprovedMinutes int, TotalRejectedMinutes int, Note nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: TransactionStatusID -> HrTmsPostingStatus.ID

## HrTmsPostingStatus  (rows in demo: 7, SetupTableFlag)
Screens: HrTmsPostingStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrTmsRules  (rows in demo: 1, SetupTableFlag)
Screens: TMS Rules / قواعد نظام ادارة الوقت
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(255), DescriptionAr varchar(255), OrgCategoryID int, OrgID int, PositionID int, JobRoleCategoryID int, JobRoleID int, EmpGroupID int, EmpID int, DailyGraceLateMinutes int, DailyGraceEarlyLeaveMinutes int, DailyRatioValue decimal(4,2), DeductionTypeID int, VacationTypeID int, OverTimeDailyRatioValue decimal(4,2), AllowanceTypeID int

## HrTmsShiftTypeDetailTypes  (rows in demo: 0)
Screens: Calendar Details Types / أنواع تفاصيل التقويم
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTmsShiftTypePeriodDetails  (rows in demo: 0)
Screens: TMS Shift Type Period Details / 
Columns: ID int NOT NULL, CompanyID int, ShiftTypeID int, ShiftTypePeriodID int, ShiftDetailTypeID varchar(50), FromDate datetime, ToDate datetime, StartTime datetime, EndTime datetime, Saturday bit, Sunday bit, Monday bit, Tuesday bit, Wednesday bit, Thursday bit, Friday bit
Links: ShiftDetailTypeID -> HrTmsShiftTypeDetailTypes.ID; ShiftTypePeriodID -> HrTmsShiftTypePeriods.ID; ShiftTypeID -> HrTmsShiftTypes.ID

## HrTmsShiftTypePeriods  (rows in demo: 0)
Screens: TMS Shift Type Periods / 
Columns: ID int NOT NULL, CompanyID int, ShiftTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromDate datetime, ToDate datetime
Links: ShiftTypeID -> HrTmsShiftTypes.ID

## HrTmsShiftTypes  (rows in demo: 0, SetupTableFlag)
Screens: TMS Shifts Types / انواع المناوبه لسجل الحضور والانصراف
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTmsShifts  (rows in demo: 0)
Screens: TMS Shifts / المناوبات لسجل الحضور والانصراف
Columns: ID int NOT NULL, CompanyID int, EmpID int, FromDate datetime, ToDate datetime, ShiftTypeID int, Holidays bit, CreatedUser int, CreatedDate datetime
Links: ShiftTypeID -> HrTmsShiftTypes.ID

## HrTmsSpecialCalendar  (rows in demo: 0, SetupTableFlag)
Screens: TMS Special Calendar / 
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), EmpCompanies varchar(250), OrgCategories varchar(250), Organizations varchar(250), JobRoleCategories varchar(250), Positions varchar(250), EmpGroups varchar(250), Employees varchar(250), Projects varchar(250), FromDate datetime, ToDate datetime, StartTime datetime, EndTime datetime, Duration decimal(18,3), PreOvertimeDuration decimal(18,3), TmsEmployeeID int, CreatedDate datetime, CreatedUser int, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: StatusID -> HrTmsSpecialCalendarStatus.ID

## HrTmsSpecialCalendarStatus  (rows in demo: 4, SetupTableFlag)
Screens: TMS Special Calendar Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## HrTmsSpecialCalendarTrans  (rows in demo: 0, SetupTableFlag)
Screens: Tms Special Calendar Trans / 
Columns: ID int NOT NULL, CompanyID int, SpecialCalendarID int, StatusID varchar(50), EmpID int, FromDate datetime, ToDate datetime, StartTime datetime, EndTime datetime, Duration decimal(18,3), PreOvertimeDuration decimal(18,3), TmsEmployeeID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(-1)
Links: EmpID -> HrEmpTable.ID; SpecialCalendarID -> HrTmsSpecialCalendar.ID

## HrTmsTransactionStatus  (rows in demo: 5, SetupTableFlag)
Screens: Record Status / حالة السجل
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTrainingCourseGroups  (rows in demo: 1, SetupTableFlag)
Screens: Training Course Groups / مجموعات الدورات التدريبية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrTrainingCourses  (rows in demo: 0)
Screens: Training Course / الدورات التدريبية
Columns: ID int NOT NULL, CompanyID int, CourseGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VendID int

## HrTrainingDepartmentRequestTrans  (rows in demo: 0)
Screens: Training Department Request Trans / 
Columns: ID int NOT NULL, CompanyID int, TrainingRequestStatusID varchar(50), EmpID int, TrainingDepartmentRequestID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TrainingCourseID int, TrainingNeeds nvarchar(-1), TrainingObjective nvarchar(-1), PriorityID int, VendID int, CountryID varchar(5), CityID int, LanguageID int, EstimatedStartDate datetime, EstimatedEndDate datetime, EstimatedQuarter nvarchar(20), TrainingDays int, StartingTime datetime, EndingTime datetime, Address nvarchar(-1), BudgetAmount decimal(18,6), CostAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyBudgetAmount decimal(18,6), MainCurrencyCostAmount decimal(18,6), Confirmed bit, Note nvarchar(-1), CreatedUser int, CreatedDate datetime

## HrTrainingDepartmentRequests  (rows in demo: 0)
Screens: Training Department Request / طلب تدريب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OrgID int, EmpID int, TrainingRequestStatusID varchar(50), BudgetCost decimal(18,6), CostAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyBudgetCost decimal(18,6), MainCurrencyCostAmount decimal(18,6), Note nvarchar(-1), CreatedUser int, CreatedDate datetime

## HrTrainingRequestFeedBack  (rows in demo: 0)
Screens: Training Feed Back / تغذيه راجعه للتدريب
Columns: ID int NOT NULL, CompanyID int, TrainingFeedbackStatusID varchar(50), EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TrainingCourseID int, ActualStartDate datetime, ActualEndDate datetime, ActualQuarter nvarchar(100), TrainingDays int, StartingTime datetime, EndingTime datetime, Feedback nvarchar(500), CreatedUser int, CreatedDate datetime, TrainingDepartmentRequestID int

## HrTrainingRequestFeedbackStatus  (rows in demo: 4, SetupTableFlag)
Screens: HrTrainingRequestFeedbackStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrTrainingRequestStatus  (rows in demo: 4, SetupTableFlag)
Screens: Training Request Status / حاله طلبات التدريب
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrTrainingRequestTransStatus  (rows in demo: 6, SetupTableFlag)
Screens: HrTrainingRequestTransStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## HrTrainingRequests  (rows in demo: 0)
Screens: Training Requests / طلبات التدريب; Training Requests / طلبات التدريب
Columns: ID int NOT NULL, CompanyID int, TrainingCourseID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TrainingRequestStatusID varchar(50), CountryID varchar(5), CityID int, LanguageID int, StartDate datetime, EndDate datetime, TrainingDays int, StartingHour datetime, EndingHour datetime, CourseGoals varchar(-1), Address nvarchar(-1), VendID int, CostAmount decimal(18,6), CurrencyID varchar(4), Note nvarchar(-1), CreatedUser int, CreatedDate datetime
Links: TrainingRequestStatusID -> HrTrainingRequestStatus.ID

## HrVacationBalanceValidation  (rows in demo: 3, SetupTableFlag)
Screens: Vacation Balance Validation / التحقق من رصيد الاجازات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrVacationCancel  (rows in demo: 0)
Screens: Vacation Cancel / الغاء اجازة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CancelDate datetime, CancelStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, VacationRequestID int, VacationTypeID int, MonthDaysAsID varchar(50), StartDate datetime, ReturnToWorkDate datetime, EndDate datetime, VacationDays int, ActualVacationDays int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), VacationAmount decimal(18,6), EmpTransID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; EmpTransID -> HrEmpTransactions.ID; MonthDaysAsID -> HrGenMonthDaysAs.ID; VacationRequestID -> HrVacationRequest.ID; CancelStatusID -> HrVacationStatus.ID; VacationTypeID -> HrVacationTypes.ID

## HrVacationCategories  (rows in demo: 3, SetupTableFlag)
Screens: Vacation Categories / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PostToGL bit, Accumulated bit

## HrVacationGroupPeriodDetails  (rows in demo: 30, SetupTableFlag)
Screens: Vacation Group Periods Details / تفاصيل فترات مجموعة الأجازات
Columns: ID int NOT NULL, CompanyID int, VacationGroupID int, VacationGroupPeriodID int, VacationTypeID int, VacationCategoryID int, DaysInPeriod decimal(18,4), PeriodTypeID varchar(50), PeriodTypeValue decimal(18,6), AccruedTypeID varchar(50), AccruedTypeValue decimal(18,6), RatioDaysInPeriod bit, Accumulated bit, MonthDaysAsID varchar(50), StartAccruedTypeID varchar(50), MinimumDays int, MaximumDays int, DaysExceedAllowed int, WaitingPeriodTypeID varchar(50), WaitingPeriodValue int
Links: MonthDaysAsID -> HrGenMonthDaysAs.ID; VacationGroupPeriodID -> HrVacationGroupPeriods.ID; VacationGroupID -> HrVacationGroups.ID; VacationTypeID -> HrVacationTypes.ID

## HrVacationGroupPeriods  (rows in demo: 4, SetupTableFlag)
Screens: Vacation Group Periods / فترات مجموعة الأجازات
Columns: ID int NOT NULL, CompanyID int, VacationGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FromMonth int, ToMonth int
Links: VacationGroupID -> HrVacationGroups.ID

## HrVacationGroups  (rows in demo: 2, SetupTableFlag)
Screens: Vacation Groups / مجموعات الأجازات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrVacationPeriodTypes  (rows in demo: 0, SetupTableFlag)
Screens: Vacation Period Types / انواع مدة الاجازات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrVacationReportCategories  (rows in demo: 4, SetupTableFlag)
Screens: Vacation Report Categories / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## HrVacationReportDefinitions  (rows in demo: 1, SetupTableFlag)
Screens: Vacation Report Definitions / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MenuPathEn varchar(-1), MenuPathAr varchar(-1), DefaultReport bit

## HrVacationRequest  (rows in demo: 0)
Screens: All Vacation / جميع الاجازات; Vacation Journal / قيد طلب الاجازه; Vacation Requests / طلب اجازة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VacationRequestStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, VacationTypeID int, AuthorizedEmpID int, CreateAuthorization bit, DaysExceedAllowed int, MonthDaysAsID varchar(50), MaximumVacationDays int, VacationBalanceValidationID varchar(50), VacationBalance decimal(18,6), VacationBalanceDate datetime, VacationBalanceOnEndContract decimal(18,6), VacationBalanceOnEndContractDate datetime, VacationBalanceOnStartDate decimal(18,6), RequestedDate datetime, StartDate datetime, ReturnToWorkDate datetime, ExtendedReturnToWorkDate datetime, EndDate datetime, TotalVacationDays int, VacationDays int, ActualVacationDays int, VacationAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EmpTransID int, DaysExceed int, PayrollUntilTypeID varchar(50), SelfService bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: EmpID -> HrEmpTable.ID; EmpTransID -> HrEmpTransactions.ID; MonthDaysAsID -> HrGenMonthDaysAs.ID; VacationBalanceValidationID -> HrVacationBalanceValidation.ID; VacationRequestStatusID -> HrVacationStatus.ID; VacationTypeID -> HrVacationTypes.ID

## HrVacationRequestBoardingRequest  (rows in demo: 0)
Screens: Vacation Request Boarding request / طلب اجازة وطلب اركاب
Columns: ID int NOT NULL, CompanyID int, VacationRequestID int, EmpID int, EmpDependentID int
Links: EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID; VacationRequestID -> HrVacationRequest.ID

## HrVacationRequestEmpStatement  (rows in demo: 0)
Screens: Vacation Request Emp Statement / 
Columns: ID int NOT NULL, CompanyID int, VacationRequestID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), Note text
Links: EmpID -> HrEmpTable.ID; VacationRequestID -> HrVacationRequest.ID

## HrVacationRequestStatementRpt  (rows in demo: 0)
Screens: Vacation Request Statement Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), EmpCompanies varchar(50), EmpCompaniesDescriptionEn nvarchar(-1), EmpCompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), VacationTypes varchar(250), VacationTypesDescriptionEn nvarchar(-1), VacationTypesDescriptionAr nvarchar(-1), VacationStatus varchar(250), VacationStatusDescriptionEn nvarchar(-1), VacationStatusDescriptionAr nvarchar(-1), OrgCategories varchar(250), OrgCategoriesDescriptionEn nvarchar(-1), OrgCategoriesDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), JobRoleCategories varchar(250), JobRoleCategoriesDescriptionEn varchar(250), JobRoleCategoriesDescriptionAr nvarchar(-1), EmpGroups varchar(250), EmpGroupsDescriptionEn nvarchar(-1), EmpGroupsDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), Currencies varchar(250), CurrenciesDescriptionEn nvarchar(-1), CurrenciesDescriptionAr nvarchar(-1)

## HrVacationRequestStatementTemp  (rows in demo: 0)
Screens: Vacation Request Statement / كشف طلب الإجازة
Columns: ID int NOT NULL, CompanyID int, RptID int, Code varchar(50), VacationID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VacationRequestStatusID varchar(50), EmpID int, EmpFullNameEn nvarchar(500), EmpFullNameAr nvarchar(500), NationalID varchar(50), VacationTypeID int, VacationTypeDescriptionEn nvarchar(500), VacationTypeDescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, ReturnToWorkDate datetime, ExtendedReturnToWorkDate datetime, VacationDays int, TotalVacationDays int, VacationAmount decimal(18,6), ActualVacationDays int, ActualStartDate datetime, ActualReturnToWorkDate datetime, ActualEndDate datetime, StartExceedDate datetime, DaysExceed int, ActualDaysExceed int, ActualVacationAmount float, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6)
Links: RptID -> HrVacationRequestStatementRpt.ID

## HrVacationRequestTickets  (rows in demo: 0)
Screens: Vacation Request Tickets / تذاكر طلب اجازة
Columns: ID int NOT NULL, CompanyID int, VacationRequestID int, EmpID int, EmpDependentID int, EmpTicketBalanceID int, BalanceNumber int, BalanceAmount float, TicketRequestNumber int, TicketBookingAmount float, TicketBookingReference varchar(50), TicketBookingNote varchar(250), TicketEncashAmount float
Links: EmpDependentID -> HrEmpDependents.ID; EmpID -> HrEmpTable.ID; VacationRequestID -> HrVacationRequest.ID

## HrVacationReturn  (rows in demo: 0)
Screens: Vacation Return / عودة من الإجازة; Vacation Return Journal / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VacationReturnStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EmpID int, VacationRequestID int, VacationTypeID int, StartDate datetime, ReturnToWorkDate datetime, EndDate datetime, ExtendedReturnToWorkDate datetime, VacationDays int, ActualStartDate datetime, ActualReturnToWorkDate datetime, ActualEndDate datetime, ActualVacationDays int, VacationAmount decimal(18,6), ActualVacationAmount decimal(18,6), AdjustmentDays int, AdjustmentAmount decimal(18,6), StartExceedDate datetime, DaysExceed int, ActualDaysExceed int, IgnoreExtendedReturnToWorkDate bit, IgnoreDetails bit, ManualDetails bit, SelfService bit, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), EmpTransID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; EmpTransID -> HrEmpTransactions.ID; VacationRequestID -> HrVacationRequest.ID; VacationReturnStatusID -> HrVacationStatus.ID; VacationTypeID -> HrVacationTypes.ID

## HrVacationReturnDetails  (rows in demo: 0)
Screens: Vacation Return Details / تفاصيل العودة من الأجازة
Columns: ID int NOT NULL, CompanyID int, VacationReturnID int, FromDate datetime, ToDate datetime, TimeSheetStatusID varchar(50), WorkTypeID varchar(50), VacationTypeID int, AbsenceTypeID int, DaysExceed int, ActualDaysExceed int, ValidateCheck bit, ValidateNote nvarchar(3000), Note text
Links: AbsenceTypeID -> HrAbsenceTypes.ID; WorkTypeID -> HrTimeWorkTypes.ID; VacationReturnID -> HrVacationReturn.ID; VacationTypeID -> HrVacationTypes.ID

## HrVacationStatus  (rows in demo: 10, SetupTableFlag)
Screens: Vacation Status / حالة الاجازه
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## HrVacationTypeAllowancePaid  (rows in demo: 0, SetupTableFlag)
Screens: Vacation Type Allowance Paid / أنواع الأجازات المدفوعة
Columns: ID int NOT NULL, CompanyID int, VacationTypeID int, AllowanceTypeID int
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; VacationTypeID -> HrVacationTypes.ID

## HrVacationTypeEncashAllowancePaid  (rows in demo: 0, SetupTableFlag)
Screens: Vacation Type Allowance Paid / أنواع الأجازات المدفوعة
Columns: ID int NOT NULL, CompanyID int, VacationTypeID int, AllowanceTypeID int, Percentage int
Links: AllowanceTypeID -> HrEmpAllowanceTypes.ID; VacationTypeID -> HrVacationTypes.ID

## HrVacationTypeSlicesDaysPaid  (rows in demo: 0, SetupTableFlag)
Screens: Vacation Type Slices Days Paid / أنواع شرائح الأجازات المدفوعة
Columns: ID int NOT NULL, CompanyID int, VacationTypeID int, UpToDays int, PaidPercentage int
Links: VacationTypeID -> HrVacationTypes.ID

## HrVacationTypes  (rows in demo: 13, SetupTableFlag)
Screens: Vacation Types / أنواع الأجازات
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VacationCategoryID int, VacationReportCategoryID varchar(50), BasicSalaryPaid bit, AllowancePaidTypeID varchar(50), Days decimal(18,4), MinimumDays int, MaximumDays int, DaysExceedAllowed int, PeriodTypeID varchar(50), PeriodTypeValue decimal(18,6), AccruedTypeID varchar(50), AccruedTypeValue decimal(18,6), MonthDaysAsID varchar(50), StartAccruedTypeID varchar(50), WaitingPeriodTypeID varchar(50), WaitingPeriodValue int, PostToGL bit, RatioDaysInPeriod bit, Accumulated bit, SlicesDaysPaid bit, IncludeEidHolidays bit, IncludeHolidays bit, VacationDaysToIncludeLastHolidays int, DeductFromEOS bit, DeductFromVacations varchar(250), ReligionID int, TicketsAllowRequest bit, EncashPaymentAllow bit, EncashBasicSalaryPercentage int, EncashAllowancePaidTypeID varchar(50), PayrollReportCategoryID int, AllowanceTypeID int, DeductionTypeID int, BeforeExtendedDateVacationTypeID int, BeforeExtendedDateAbsenceTypeID int, AfterExtendedDateVacationTypeID int, AfterExtendedDateAbsenceTypeID int, PayrollUntilTypeID varchar(50), TransTypeID varchar(50), Note nvarchar(500)
Links: BeforeExtendedDateAbsenceTypeID -> HrAbsenceTypes.ID; AfterExtendedDateAbsenceTypeID -> HrAbsenceTypes.ID; AllowanceTypeID -> HrEmpAllowanceTypes.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; AccruedTypeID -> HrGenAccruedTypes.ID; AllowancePaidTypeID -> HrGenAllowancePaidTypes.ID; EncashAllowancePaidTypeID -> HrGenAllowancePaidTypes.ID; EncashAllowancePaidTypeID -> HrGenAllowancePaidTypes.ID; MonthDaysAsID -> HrGenMonthDaysAs.ID; StartAccruedTypeID -> HrGenStartAccruedTypes.ID; BeforeExtendedDateVacationTypeID -> HrVacationTypes.ID; AfterExtendedDateVacationTypeID -> HrVacationTypes.ID

## TriotracerGroups  (rows in demo: 3, SetupTableFlag)
Screens: Triotracer Groups / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), AdminFlag bit, SalesFlag bit, ProjectFlag bit, AutoCheckEveryMinutes int, SOSAllowed bit, AllowOffline bit, UserBranchValidation bit, WorkAtHome bit, EnforceBracode bit, TimeZone varchar(200)

## Procedures
HTTPRequest_CallWepAPI
HrAbsenceCancel_Create
HrAbsenceCancel_Delete
HrAbsenceCancel_FinalApprove
HrAbsenceCancel_FinalApprove_Old
HrAbsenceCancel_FirstApprove
HrAbsenceCancel_Reject
HrAbsenceCancel_ReturnBeginStep
HrAbsenceCancel_Validate
HrAbsences_Create
HrAbsences_Delete
HrAbsences_FinalApprove
HrAbsences_FirstApprove
HrAbsences_Reject
HrAbsences_ReturnBeginStep
HrAbsences_Validate
HrBussTripReturn_Create
HrBussTripReturn_Delete
HrBussTripReturn_FinalApprove
HrBussTripReturn_FirstApprove
HrBussTripReturn_Reject
HrBussTripReturn_Return
HrBussTripReturn_ReturnBeginStep
HrBussTripReturn_ReturnLastStep
HrBussTripReturn_Validate
HrBussTrip_Create
HrBussTrip_Delete
HrBussTrip_FinalApprove
HrBussTrip_FirstApprove
HrBussTrip_Reject
HrBussTrip_Return
HrBussTrip_ReturnBeginStep
HrBussTrip_ReturnLastStep
HrBussTrip_Validate
HrEmpAuthorizations_Create
HrEmpAuthorizations_Delete
HrEmpAuthorizations_FinalApprove
HrEmpAuthorizations_FirstApprove
HrEmpAuthorizations_Reject
HrEmpAuthorizations_Validate
HrEmpBankGenerateWizard_Clear
HrEmpBankGenerateWizard_Create
HrEmpBankGenerateWizard_FinalApprove
HrEmpBankGenerateWizard_FirstApprove
HrEmpBankGenerateWizard_Import
HrEmpBankGenerateWizard_Reject
HrEmpBankGenerateWizard_ReturnBeginStep
HrEmpBankGenerateWizard_Validate
HrEmpBankWizard_Create
HrEmpBankWizard_FinalApprove
HrEmpBankWizard_Import
HrEmpBanks_Activate
HrEmpBanks_Create
HrEmpBanks_DeActivate
HrEmpBanks_Delete
HrEmpBanks_FinalApprove
HrEmpBanks_FirstApprove
HrEmpBanks_MakeDefault
HrEmpBanks_Validate
HrEmpBoardingOrderTrans_Create
HrEmpBoardingOrder_Clear
HrEmpBoardingOrder_Create
HrEmpBoardingOrder_Delete
HrEmpBoardingOrder_Fetch
HrEmpBoardingOrder_FinalApprove
HrEmpBoardingOrder_FirstApprove
HrEmpBoardingOrder_Paid
HrEmpBoardingOrder_Validate
HrEmpChangeStatus_FinalApprove
HrEmpClearanceCancellation_Create
HrEmpClearanceCancellation_FinalApprove
HrEmpClearanceCancellation_FirstApprove
HrEmpClearanceCancellation_Reject
HrEmpClearanceCancellation_Validate
HrEmpClearanceRequests_Create
HrEmpClearanceRequests_FinalApprove
HrEmpClearanceRequests_FinalUsersToApprove
HrEmpClearanceRequests_FirstApprove
HrEmpClearanceRequests_Reject
HrEmpClearanceRequests_Return
HrEmpClearanceRequests_ReturnBeginStep
HrEmpClearanceRequests_ReturnLastStep
HrEmpClearanceRequests_UpdateApprovedUsers
HrEmpClearanceRequests_UsersToApprove
HrEmpClearanceRpt_Create
HrEmpClearance_Calculate
HrEmpClearance_Clear
HrEmpClearance_Create
HrEmpClearance_Delete
HrEmpClearance_Fetch
HrEmpClearance_FinalApprove
HrEmpClearance_FirstApprove
HrEmpClearance_Paid
HrEmpClearance_Reject
HrEmpClearance_Return
HrEmpClearance_ReturnBeginStep
HrEmpClearance_Validate
HrEmpContractModifications_Clear
HrEmpContractModifications_Create
HrEmpContractModifications_Fetch
HrEmpContractModifications_FinalApprove
HrEmpContractModifications_FirstApprove
HrEmpContractModifications_Reject
HrEmpContractModifications_ReturnBeginStep
HrEmpContractModifications_UpdateGrade
HrEmpContractModifications_Validate
HrEmpContractStatusRpt_Batch
HrEmpContractStatusRpt_Create
HrEmpCustodyItems_Create
HrEmpCustodyItems_CreateAutomatic
HrEmpCustodyJournal_Create
HrEmpCustodyJournal_Create_Backup
HrEmpCustodyJournal_Delete
HrEmpCustodyJournal_FinalApprove
HrEmpCustodyJournal_FirstApprove
HrEmpCustodyJournal_Reject
HrEmpCustodyJournal_Validate
HrEmpCustodyRequest_Create
HrEmpCustodyRequest_FinalApprove
HrEmpCustodyRequest_FirstApprove
HrEmpCustodyRequest_Reject
HrEmpCustodyRequest_Validate
HrEmpCustodyReturn_Clear
HrEmpCustodyReturn_Create
HrEmpCustodyReturn_Fetch
HrEmpCustodyReturn_FinalApprove
HrEmpCustodyReturn_FirstApprove
HrEmpCustodyReturn_Reject
HrEmpCustodyReturn_Validate
HrEmpCustodyRpt_Create
HrEmpDependentModification_Create
HrEmpDependentModification_Delete
HrEmpDependentModification_FinalApprove
HrEmpDependentModification_FirstApprove
HrEmpDependentModification_Reject
HrEmpDependentModification_Validate
HrEmpDocumentCategories_Create
HrEmpDocumentModificationWizard_Clear
HrEmpDocumentModificationWizard_Create
HrEmpDocumentModificationWizard_Fetch
HrEmpDocumentModificationWizard_FinalApprove
HrEmpDocumentModificationWizard_FinalApprove_Backup
HrEmpDocumentModificationWizard_FirstApprove
HrEmpDocumentModificationWizard_Reject
HrEmpDocumentModificationWizard_ReturnBeginStep
HrEmpDocumentModificationWizard_Validate
HrEmpDocumentModifications_Create
HrEmpDocumentModifications_FinalApprove
HrEmpDocumentModifications_FirstApprove
HrEmpDocumentModifications_Reject
HrEmpDocumentModifications_ReturnBeginStep
HrEmpDocumentModifications_Validate
HrEmpDocumentRpt_Create
HrEmpDocumentRpt_Create_Backup
HrEmpEOSPayments_Create
HrEmpEOSPayments_Delete
HrEmpEOSPayments_FinalApprove
HrEmpEOSPayments_FirstApprove
HrEmpEOSPayments_Reject
HrEmpEOSPayments_Return
HrEmpEOSPayments_ReturnBeginStep
HrEmpEOSPayments_Validate
HrEmpEOSSimulationRpt_Create
HrEmpEOSSimulationRpt_Create_old
HrEmpEvaluation_Create
HrEmpEvaluation_EmPNotes
HrEmpEvaluation_FinalApprove
HrEmpEvaluation_FirstApprove
HrEmpEvaluation_Requested
HrEmpEvaluation_Return
HrEmpFinalClearanceCancellation_Create
HrEmpFinalClearanceCancellation_FinalApprove
HrEmpFinalClearanceCancellation_FirstApprove
HrEmpFinalClearanceCancellation_Reject
HrEmpFinalClearanceCancellation_Validate
HrEmpFinalClearanceRpt_Create
HrEmpFinalClearance_Calculate
HrEmpFinalClearance_Clear
HrEmpFinalClearance_Create
HrEmpFinalClearance_Fetch
HrEmpFinalClearance_FinalApprove
HrEmpFinalClearance_FirstApprove
HrEmpFinalClearance_Paid
HrEmpFinalClearance_Reject
HrEmpFinalClearance_Return
HrEmpFinalClearance_ReturnBeginStep
HrEmpFinalClearance_Validate
HrEmpGroup_Create_CHECK
HrEmpIncrementAllowances_Create
HrEmpIncrementReportRpt_Create
HrEmpIncrementRequestRpt_Create
HrEmpIncrementRequest_Clear
HrEmpIncrementRequest_Create
HrEmpIncrementRequest_Delete
HrEmpIncrementRequest_FetchAllowances
HrEmpIncrementRequest_FinalApprove
HrEmpIncrementRequest_FirstApprove
HrEmpIncrementRequest_Reject
HrEmpIncrementRequest_Return
HrEmpIncrementRequest_ReturnBeginStep
HrEmpIncrementRequest_ReturnLastStep
HrEmpInformationModifications_Clear
HrEmpInformationModifications_Create
HrEmpInformationModifications_Delete
HrEmpInformationModifications_Fetch
HrEmpInformationModifications_FinalApprove
HrEmpInformationModifications_FirstApprove
HrEmpInformationModifications_Reject
HrEmpInformationModifications_Validate
HrEmpInformationReportRpt_Create
HrEmpLayoffCancellation_Create
HrEmpLayoffCancellation_FinalApprove
HrEmpLayoffCancellation_FirstApprove
HrEmpLayoffCancellation_Reject
HrEmpLayoffCancellation_ReturnBeginStep
HrEmpLayoffCancellation_Validate
HrEmpLayoffTypes_Create
HrEmpLayoff_Create
HrEmpLayoff_Delete
HrEmpLayoff_FinalApprove
HrEmpLayoff_FirstApprove
HrEmpLayoff_Reject
HrEmpLayoff_ReturnBeginStep
HrEmpLayoff_Validate
HrEmpLetterReportRpt_124
HrEmpLetterReportRpt_Create
HrEmpLetterReportRpt_IdentificationLetter
HrEmpLetterRequest_Create
HrEmpLetterRequest_FinalApprove
HrEmpLetterRequest_FirstApprove
HrEmpLetterRequest_Reject
HrEmpLetterRequest_Return
HrEmpLetterRequest_ReturnBeginStep
HrEmpLetterRequest_ReturnLastStep
HrEmpNoteModifications_Create
HrEmpNoteModifications_FinalApprove
HrEmpNoteModifications_FirstApprove
HrEmpNoteModifications_Reject
HrEmpNoteModifications_ReturnBeginStep
HrEmpNoteModifications_Validate
HrEmpNotesRpt_Create
HrEmpNotes_Create
HrEmpNotes_FinalApprove
HrEmpNotes_FirstApprove
HrEmpNotes_Reject
HrEmpNotes_ReturnBeginStep
HrEmpNotes_Validate
HrEmpPaymentRequests_Create
HrEmpPaymentRequests_Delete
HrEmpPaymentRequests_FinalApprove
HrEmpPaymentRequests_FirstApprove
HrEmpPaymentRequests_Reject
HrEmpPaymentRequests_Return
HrEmpPaymentRequests_ReturnBeginStep
HrEmpPaymentRequests_ReturnLastStep
HrEmpPaymentRequests_Reverse
HrEmpPaymentRequests_Revoke
HrEmpPaymentRequests_Validate
HrEmpPayrollSuspend_Create
HrEmpPermanentDate_Create
HrEmpPermanentDate_Delete
HrEmpPermanentDate_FinalApprove
HrEmpPermanentDate_FirstApprove
HrEmpPermanentDate_Validate
HrEmpPositionModificationsRpt_Create
HrEmpPositionModifications_Clear
HrEmpPositionModifications_Create
HrEmpPositionModifications_Delete
HrEmpPositionModifications_Fetch
HrEmpPositionModifications_FinalApprove
HrEmpPositionModifications_FirstApprove
HrEmpPositionModifications_Reject
HrEmpPositionModifications_ReturnBeginStep
HrEmpPositionModifications_SelectAll
HrEmpPositionModifications_Validate
HrEmpPositions_Create
HrEmpPositions_Delete
HrEmpPositions_FinalApprove
HrEmpPositions_FirstApprove
HrEmpPositions_Validate
HrEmpProvisionsReverse_Clear
HrEmpProvisionsReverse_Create
HrEmpProvisionsReverse_Delete
HrEmpProvisionsReverse_Fetch
HrEmpProvisionsReverse_FinalApprove
HrEmpProvisionsReverse_FirstApprove
HrEmpProvisionsReverse_Reject
HrEmpProvisionsReverse_Validate
HrEmpProvisions_AnnualVacation_Calculate_Backup
HrEmpProvisions_AnnualVacation_Calculate_old
HrEmpProvisions_Calculate
HrEmpProvisions_Calculate_Backup
HrEmpProvisions_Clear
HrEmpProvisions_Create
HrEmpProvisions_Delete
HrEmpProvisions_EOS_Calculate
HrEmpProvisions_FinalApprove
HrEmpProvisions_FinalApprove_Backup
HrEmpProvisions_FirstApprove
HrEmpProvisions_Reject
HrEmpProvisions_SQLGenerateAutomatic
HrEmpProvisions_Tickets_Calculate
HrEmpProvisions_Vacation_Calculate
HrEmpProvisions_Vacation_Calculate_Old
HrEmpProvisions_Validate
HrEmpResignationRequest_Create
HrEmpResignationRequest_FinalApprove
HrEmpResignationRequest_FirstApprove
HrEmpResignationRequest_Reject
HrEmpResignationRequest_Return
HrEmpResignationRequest_ReturnBeginStep
HrEmpSalaryReportDefinitions_Create
HrEmpSalaryReportRpt_Create
HrEmpSecondmentContracts_Create
HrEmpServiceRequest_Create
HrEmpServiceRequest_Delete
HrEmpServiceRequest_FinalApprove
HrEmpServiceRequest_FirstApprove
HrEmpServiceRequest_Reject
HrEmpServiceRequest_Return
HrEmpServiceRequest_ReturnBeginStep
HrEmpServiceRequest_ReturnLastStep
HrEmpServiceRequest_Validate
HrEmpSocialSecurityModifications_Clear
HrEmpSocialSecurityModifications_Create
HrEmpSocialSecurityModifications_Delete
HrEmpSocialSecurityModifications_Fetch
HrEmpSocialSecurityModifications_FetchDetails
HrEmpSocialSecurityModifications_FinalApprove
HrEmpSocialSecurityModifications_FirstApprove
HrEmpSocialSecurityModifications_Reject
HrEmpSocialSecurityModifications_Validate
HrEmpSocialSecurityReportRpt_Create
HrEmpSocialSecuritySummaryRpt_Create
HrEmpSocialSecurityTypes_Create
HrEmpStartWorkDateWizard_Clear
HrEmpStartWorkDateWizard_Create
HrEmpStartWorkDateWizard_Delete
HrEmpStartWorkDateWizard_Fetch
HrEmpStartWorkDateWizard_FinalApprove
HrEmpStartWorkDateWizard_FirstApprove
HrEmpStartWorkDateWizard_Reject
HrEmpStartWorkDateWizard_SelectAll
HrEmpStartWorkDateWizard_Validate
HrEmpStartWorkDate_Create
HrEmpStartWorkDate_Delete
HrEmpStartWorkDate_FinalApprove
HrEmpStartWorkDate_FirstApprove
HrEmpStartWorkDate_Reject
HrEmpStartWorkDate_Validate
HrEmpStatementRpt_Create
HrEmpStatementRpt_Create_Backup
HrEmpTable_Active
HrEmpTable_ActiveAll
HrEmpTable_Create
HrEmpTable_CreateUser
HrEmpTable_Delete
HrEmpTable_UpdateCostPerHour
HrEmpTable_UpdateGrade
HrEmpTable_Validate
HrEmpTaxAr2Rpt_Create
HrEmpTaxRpt_Create
HrEmpTaxRpt_Create_Old
HrEmpTaxRpt_Create_backup
HrEmpTaxes_Calculate
HrEmpTicketBalanceTrans_CreateAutomatic
HrEmpTicketBalanceTrans_UsedTicket
HrEmpTransactionCancellation_Create
HrEmpTransactionCancellation_FinalApprove
HrEmpTransactionCancellation_FirstApprove
HrEmpTransactionCancellation_Reject
HrEmpTransactionCancellation_ReturnBeginStep
HrEmpTransactionCancellation_Validate
HrEmpTransactionReSchedule_Calculate
HrEmpTransactionReSchedule_Clear
HrEmpTransactionReSchedule_Create
HrEmpTransactionReSchedule_Fetch
HrEmpTransactionReSchedule_FinalApprove
HrEmpTransactionReSchedule_FirstApprove
HrEmpTransactionReSchedule_Reject
HrEmpTransactionReSchedule_ReturnBeginStep
HrEmpTransactionReSchedule_Validate
HrEmpTransactionSettlement_Clear
HrEmpTransactionSettlement_Create
HrEmpTransactionSettlement_Fetch
HrEmpTransactionSettlement_FinalApprove
HrEmpTransactionSettlement_FirstApprove
HrEmpTransactionSettlement_Proposal
HrEmpTransactionSettlement_Reject
HrEmpTransactionSettlement_Validate
HrEmpTransactionsWizardTrans_Create
HrEmpTransactionsWizard_Clear
HrEmpTransactionsWizard_Create
HrEmpTransactionsWizard_CreateVoucher
HrEmpTransactionsWizard_Fetch
HrEmpTransactionsWizard_FinalApprove
HrEmpTransactionsWizard_FirstApprove
HrEmpTransactionsWizard_Import
HrEmpTransactionsWizard_Reject
HrEmpTransactionsWizard_ReturnBeginStep
HrEmpTransactionsWizard_Revoke
HrEmpTransactionsWizard_Validate
HrEmpTransactions_Clear
HrEmpTransactions_Create
HrEmpTransactions_CreateAutomatic
HrEmpTransactions_CreateSchedule
HrEmpTransactions_CreateVoucherAutomatic
HrEmpTransactions_FinalApprove
HrEmpTransactions_FirstApprove
HrEmpTransactions_Reject
HrEmpTransactions_ReturnBeginStep
HrEmpTransactions_Reverse
HrEmpTransactions_Revoke
HrEmpTransactions_Settlement
HrEmpTransactions_Validate
HrEmpVacationBalanceAdjustmentReverse_Clear
HrEmpVacationBalanceAdjustmentReverse_Create
HrEmpVacationBalanceAdjustmentReverse_Delete
HrEmpVacationBalanceAdjustmentReverse_Fetch
HrEmpVacationBalanceAdjustmentReverse_FinalApprove
HrEmpVacationBalanceAdjustmentReverse_FirstApprove
HrEmpVacationBalanceAdjustmentReverse_Reject
HrEmpVacationBalanceAdjustmentReverse_ReturnBeginStep
HrEmpVacationBalanceAdjustmentReverse_ReturnLastStep
HrEmpVacationBalanceAdjustmentReverse_Validate
HrEmpVacationBalanceAdjustment_Clear
HrEmpVacationBalanceAdjustment_Create
HrEmpVacationBalanceAdjustment_Delete
HrEmpVacationBalanceAdjustment_Fetch
HrEmpVacationBalanceAdjustment_FinalApprove
HrEmpVacationBalanceAdjustment_FirstApprove
HrEmpVacationBalanceAdjustment_Reject
HrEmpVacationBalanceAdjustment_Return
HrEmpVacationBalanceAdjustment_ReturnBeginStep
HrEmpVacationBalanceAdjustment_ReturnLastStep
HrEmpVacationBalanceAdjustment_Validate
HrEmpVacationBalanceExtraDaysReverse_Clear
HrEmpVacationBalanceExtraDaysReverse_Create
HrEmpVacationBalanceExtraDaysReverse_Delete
HrEmpVacationBalanceExtraDaysReverse_Fetch
HrEmpVacationBalanceExtraDaysReverse_FinalApprove
HrEmpVacationBalanceExtraDaysReverse_FirstApprove
HrEmpVacationBalanceExtraDaysReverse_Reject
HrEmpVacationBalanceExtraDaysReverse_ReturnBeginStep
HrEmpVacationBalanceExtraDaysReverse_ReturnLastStep
HrEmpVacationBalanceExtraDaysReverse_Validate
HrEmpVacationBalanceExtraDays_Clear
HrEmpVacationBalanceExtraDays_Create
HrEmpVacationBalanceExtraDays_Delete
HrEmpVacationBalanceExtraDays_Fetch
HrEmpVacationBalanceExtraDays_FinalApprove
HrEmpVacationBalanceExtraDays_FirstApprove
HrEmpVacationBalanceExtraDays_Reject
HrEmpVacationBalanceExtraDays_Return
HrEmpVacationBalanceExtraDays_ReturnBeginStep
HrEmpVacationBalanceExtraDays_ReturnLastStep
HrEmpVacationBalanceExtraDays_Revoke
HrEmpVacationBalanceExtraDays_Validate
HrEmpVacationBalanceRpt_Create
HrEmpVacationBalanceRpt_Create_Backup
HrEmpVacationBalanceRpt_Create_Ibrahim
HrEmpVacationBalanceTrans_AddExtraDays
HrEmpVacationBalanceTrans_CreateAutomatic
HrEmpVacationBalanceTrans_ReUsedDays
HrEmpVacationBalanceTrans_ReUsedExtraDays
HrEmpVacationBalanceTrans_UsedDays
HrEmpVacationBalanceTrans_UsedDays_OLD
HrEmpVacationBalance_CreatePeriods
HrEmpVacationBalance_ReturnValues
HrEmpVacationEncashPayments_ClearTickets
HrEmpVacationEncashPayments_Create
HrEmpVacationEncashPayments_Delete
HrEmpVacationEncashPayments_FetchTickets
HrEmpVacationEncashPayments_FinalApprove
HrEmpVacationEncashPayments_FirstApprove
HrEmpVacationEncashPayments_Paid
HrEmpVacationEncashPayments_Reject
HrEmpVacationEncashPayments_Return
HrEmpVacationEncashPayments_ReturnBeginStep
HrEmpVacationEncashPayments_ReturnLastStep
HrEmpVacationEncashPayments_Validate
HrEmpVacationStatementRpt_Create
HrEmpVacationSummaryReportRpt_Create
HrEmpWarningLettersRpt_Create
HrEmpWarningLetters_Create
HrEmpWarningLetters_Delete
HrEmpWarningLetters_FinalApprove
HrEmpWarningLetters_FirstApprove
HrEmpWarningLetters_Reject
HrEmpWarningLetters_Return
HrEmpWarningLetters_ReturnBeginStep
HrEmpWarningLetters_ReturnLastStep
HrEmpWarningLetters_Validate
HrGenDateDurationRange_Create
HrGenPostingProfiles_GetLedgerAccountID
HrGenPostingProfiles_GetOffsetLedgerAccountID
HrGenWaitingPeriod_Validate
HrInsuranceContracts_Clear
HrInsuranceContracts_CopyFromContract
HrInsuranceContracts_Create
HrInsuranceContracts_FinalApprove
HrInsuranceContracts_FirstApprove
HrInsuranceContracts_Reject
HrInsuranceJournalTrans_Create
HrInsuranceJournal_AddEmployees
HrInsuranceJournal_ClearEmployees
HrInsuranceJournal_CopyFromInsuranceJournal
HrInsuranceJournal_Create
HrInsuranceJournal_Delete
HrInsuranceJournal_FinalApprove
HrInsuranceJournal_FirstApprove
HrInsuranceJournal_ImportEmployees
HrInsuranceJournal_Reject
HrInsuranceJournal_ReturnBeginStep
HrInsuranceJournal_Revoke
HrInsuranceJournal_Validate
HrLeaveCancel_Create
HrLeaveCancel_FinalApprove
HrLeaveCancel_FirstApprove
HrLeaveCancel_Reject
HrLeaveCancel_Validate
HrLeaveRequest_Create
HrLeaveRequest_FinalApprove
HrLeaveRequest_FirstApprove
HrLeaveRequest_Reject
HrLeaveRequest_Return
HrLeaveRequest_ReturnBeginStep
HrLeaveRequest_ReturnLastStep
HrLeaveRequest_Validate
HrLoanCancellation_Create
HrLoanCancellation_Delete
HrLoanCancellation_FinalApprove
HrLoanCancellation_FirstApprove
HrLoanCancellation_Reject
HrLoanCancellation_Validate
HrLoanDelay_Clear
HrLoanDelay_Create
HrLoanDelay_Delete
HrLoanDelay_Fetch
HrLoanDelay_FinalApprove
HrLoanDelay_FirstApprove
HrLoanDelay_Reject
HrLoanDelay_Return
HrLoanDelay_ReturnBeginStep
HrLoanDelay_ReturnLastStep
HrLoanDelay_Validate
HrLoanOpeningTrans_Calculate
HrLoanOpening_Calculate
HrLoanOpening_Clear
HrLoanOpening_Create
HrLoanOpening_FinalApprove
HrLoanOpening_FirstApprove
HrLoanOpening_Reject
HrLoanOpening_Validate
HrLoanReSchedule_Calculate
HrLoanReSchedule_Calculate_old
HrLoanReSchedule_Clear
HrLoanReSchedule_Create
HrLoanReSchedule_Delete
HrLoanReSchedule_Fetch
HrLoanReSchedule_FinalApprove
HrLoanReSchedule_FirstApprove
HrLoanReSchedule_Reject
HrLoanReSchedule_Return
HrLoanReSchedule_ReturnBeginStep
HrLoanReSchedule_ReturnLastStep
HrLoanReSchedule_Validate
HrLoanRepayment_Clear
HrLoanRepayment_Create
HrLoanRepayment_Delete
HrLoanRepayment_Fetch
HrLoanRepayment_FinalApprove
HrLoanRepayment_FinalApprove_old
HrLoanRepayment_FirstApprove
HrLoanRepayment_Paid
HrLoanRepayment_Reject
HrLoanRepayment_Return
HrLoanRepayment_ReturnBeginStep
HrLoanRepayment_ReturnLastStep
HrLoanRepayment_Validate
HrLoanStatementRpt_Create
HrLoanWizard_Clear
HrLoanWizard_Create
HrLoanWizard_Fetch
HrLoanWizard_FinalApprove
HrLoanWizard_FirstApprove
HrLoanWizard_Reject
HrLoans_Calculate
HrLoans_Clear
HrLoans_Create
HrLoans_FinalApprove
HrLoans_FirstApprove
HrLoans_Reject
HrLoans_ReturnBeginStep
HrLoans_Settlement
HrLoans_Validate
HrOrgRanks_Create
HrOrgRanks_CreateGrades
HrOrganizations_Create
HrOrganizations_Delete
HrOrganizations_FinalApprove
HrOrganizations_FirstApprove
HrOrganizations_Reject
HrOrganizations_Validate
HrOverTime_Clear
HrOverTime_Create
HrOverTime_Fetch
HrOverTime_FinalApprove
HrOverTime_FirstApprove
HrOverTime_Reject
HrOverTime_Return
HrOverTime_ReturnBeginStep
HrOverTime_SelectAll
HrOverTime_Validate
HrPayrollAnnualSalaryRpt_Create
HrPayrollCancellation_Clear
HrPayrollCancellation_Create
HrPayrollCancellation_Fetch
HrPayrollCancellation_FinalApprove
HrPayrollCancellation_FirstApprove
HrPayrollCancellation_Reject
HrPayrollCancellation_Validate
HrPayrollEmpTaxSheetTemp_Create
HrPayrollManualExcluded_Create
HrPayrollManualExcluded_Delete
HrPayrollNotPaidRpt_Create
HrPayrollPaymentRejects_Clear
HrPayrollPaymentRejects_Create
HrPayrollPaymentRejects_Fetch
HrPayrollPaymentRejects_FinalApprove
HrPayrollPaymentRejects_FirstApprove
HrPayrollPaymentRejects_Reject
HrPayrollPaymentRejects_ReturnBeginStep
HrPayrollPaymentRejects_Validate
HrPayrollPayments_Clear
HrPayrollPayments_Create
HrPayrollPayments_Fetch
HrPayrollPayments_FinalApprove
HrPayrollPayments_FinalApprove_backup
HrPayrollPayments_FirstApprove
HrPayrollPayments_ImportRejectedTrans
HrPayrollPayments_Reject
HrPayrollPayments_ReturnBeginStep
HrPayrollPayments_Revoke
HrPayrollPayments_SelectAll
HrPayrollPayments_Validate
HrPayrollReconciliationRpt_Create
HrPayrollReportDefinitions_Create
HrPayrollReportRpt_Create
HrPayrollReportRpt_Create_New
HrPayrollReviews_Calculate
HrPayrollReviews_Calculate_old
HrPayrollReviews_Clear
HrPayrollReviews_Create
HrPayrollReviews_Delete
HrPayrollReviews_FinalApprove
HrPayrollReviews_FirstApprove
HrPayrollReviews_Reject
HrPayrollReviews_Return
HrPayrollReviews_ReturnBeginStep
HrPayrollReviews_ReturnLastStep
HrPayrollReviews_Reverse
HrPayrollReviews_Revoke
HrPayrollReviews_Validate
HrPayrollSlipRpt_Batch
HrPayrollSlipRpt_Create
HrPayroll_Calculate
HrPayroll_CalculateAutomatic
HrPayroll_Clear
HrPayroll_Create
HrPayroll_FinalApprove
HrPayroll_FirstApprove
HrPayroll_PayrollSheetPrint
HrPayroll_PostToGL
HrPayroll_Reject
HrPayroll_Return
HrPayroll_ReturnBeginStep
HrPayroll_Validate
HrRecApplicants_CreateInterview
HrRecAppliedJob_CreateInterview
HrRecAppliedJobs_Clear
HrRecAppliedJobs_Create
HrRecAppliedJobs_Fetch
HrRecAppliedJobs_FinalApprove
HrRecAppliedJobs_FirstApprove
HrRecAppliedJobs_Reject
HrRecInterviews_Accepted
HrRecInterviews_Create
HrRecInterviews_Rejected
HrRecInterviews_Schedule
HrRecJobOffer_Accept
HrRecJobOffer_CreateEmployee
HrRecJobOffer_FinalApprove
HrRecJobOffer_FirstApprove
HrRecJobOffer_Reject
HrRecJobOffer_Send
HrRecJobOffers_Create
HrRecJobPosts_CloseJobPost
HrRecJobPosts_Create
HrRecJobPosts_FinalApprove
HrRecJobScreening_Clear
HrRecJobScreening_Create
HrRecJobScreening_CreateInterview
HrRecJobScreening_Fetch
HrRecJobScreening_FinalApprove
HrRecJobScreening_FirstApprove
HrTicketRouteDestinations_Create
HrTimeSheetAutoFill_Create
HrTimeSheetAutoFill_Delete
HrTimeSheetAutoFill_FinalApprove
HrTimeSheetAutoFill_FirstApprove
HrTimeSheetAutoFill_Reject
HrTimeSheetAutoFill_Return
HrTimeSheetAutoFill_ReturnBeginStep
HrTimeSheetAutoFill_ReturnLastStep
HrTimeSheetAutoFill_Reverse
HrTimeSheetAutoFill_Revoke
HrTimeSheetAutoFill_Validate
HrTimeSheetMainValidateRpt_Create
HrTimeSheetManualFill_Calculate
HrTimeSheetManualFill_Cleare
HrTimeSheetManualFill_Create
HrTimeSheetManualFill_Delete
HrTimeSheetManualFill_Fetch
HrTimeSheetManualFill_FinalApprove
HrTimeSheetManualFill_FirstApprove
HrTimeSheetManualFill_Refresh
HrTimeSheetManualFill_Reject
HrTimeSheetManualFill_Return
HrTimeSheetManualFill_ReturnBeginStep
HrTimeSheetManualFill_ReturnLastStep
HrTimeSheetManualFill_Reverse
HrTimeSheetManualFill_Revoke
HrTimeSheetManualFill_Validate
HrTmsCalendarPeriods_CopyPeriod
HrTmsCalendarPeriods_Create
HrTmsCalendarTypeVersions_Create
HrTmsCalendarTypes_Create
HrTmsCalendarVersions_Create
HrTmsCalendars_Create
HrTmsDevices_Create
HrTmsEmpCalendarSync_Fetch_CHECK
HrTmsEmpCalendarSync_FinalApprove_CHECK
HrTmsEmpCalendarSync_Transfer_CHECK
HrTmsEmployees_Create
HrTmsEmployees_CreateAutomatic
HrTmsEmployees_CreateAutomatic_Abubaker
HrTmsEmployees_CreateAutomatic_Backup_New
HrTmsEmployees_CreateAutomatic_MSF
HrTmsEmployees_CreateAutomatic_Marwa
HrTmsEmployees_EmpConfirmAll
HrTmsEmployees_EmpRequest
HrTmsEmployees_MngApprove
HrTmsEmployees_MngConfirmAll
HrTmsEmployees_SQLCreateAutomatic
HrTmsGeoCheck
HrTmsGetGeoChecks
HrTmsLogsImport_Clear
HrTmsLogsImport_Create
HrTmsLogsImport_FinalApprove
HrTmsLogsImport_ImportFromExcel
HrTmsLogsImport_ImportFromExternal
HrTmsLogsImport_Reject
HrTmsLogsImport_Revoke
HrTmsPeriodSummaryTrans_Create
HrTmsPeriodSummary_Clear
HrTmsPeriodSummary_Create
HrTmsPeriodSummary_FinalApprove
HrTmsPeriodSummary_Reject
HrTmsPosting_Clear
HrTmsPosting_Create
HrTmsPosting_Fetch
HrTmsPosting_FinalApprove
HrTmsPosting_FirstApprove
HrTmsPosting_Reject
HrTmsPosting_Validate
HrTmsRules_Create
HrTmsShiftTypePeriods_CopyPeriod
HrTmsShifts_Create
HrTmsSpecialCalendar_Clear
HrTmsSpecialCalendar_Create
HrTmsSpecialCalendar_FinalApprove
HrTmsSpecialCalendar_Reject
HrTmsSpecialCalendar_Validate
HrTrainingDepartmentRequestTrans_Create
HrTrainingDepartmentRequests_Create
HrTrainingDepartmentRequests_FinalApprove
HrTrainingDepartmentRequests_FirstApprove
HrTrainingDepartmentRequests_Reject
HrTrainingDepartmentRequests_Return
HrTrainingDepartmentRequests_ReturnBeginStep
HrTrainingDepartmentRequests_ReturnLastStep
HrTrainingRequestFeedBack_Create
HrTrainingRequestFeedBack_FinalApprove
HrTrainingRequests_Create
HrTrainingRequests_Delete
HrTrainingRequests_FinalApprove
HrTrainingRequests_FirstApprove
HrTrainingRequests_Reject
HrTrainingRequests_Return
HrTrainingRequests_ReturnBeginStep
HrTrainingRequests_ReturnLastStep
HrTrainingRequests_Reverse
HrTrainingRequests_Revoke
HrTrainingRequests_Validate
HrVacationCancel_Create
HrVacationCancel_FinalApprove
HrVacationCancel_FirstApprove
HrVacationCancel_Reject
HrVacationCancel_Return
HrVacationCancel_ReturnBeginStep
HrVacationCancel_ReturnLastStep
HrVacationCancel_Validate
HrVacationGroupPeriods_Create
HrVacationGroupPeriods_Duplicate
HrVacationGroups_Create
HrVacationGroups_Duplicate
HrVacationGroups_UpdateEmployees
HrVacationGroups_UpdateEmployees_Old
HrVacationRequestStatementRpt_Create
HrVacationRequest_Create
HrVacationRequest_Create_OLD
HrVacationRequest_FetchTickets
HrVacationRequest_FinalApprove
HrVacationRequest_FinalApprove_OLD
HrVacationRequest_FirstApprove
HrVacationRequest_Reject
HrVacationRequest_Return
HrVacationRequest_ReturnBeginStep
HrVacationRequest_Validate
HrVacationReturn_Calculate
HrVacationReturn_Calculate_old
HrVacationReturn_Clear
HrVacationReturn_Create
HrVacationReturn_FinalApprove
HrVacationReturn_FirstApprove
HrVacationReturn_Reject
HrVacationReturn_Return
HrVacationReturn_ReturnBeginStep
HrVacationReturn_Validate
HrVacationTypes_Create
