# Triosuite module: BSC

Tables: 34 · procedures: 19

## ScoreActionCategories  (rows in demo: 4, SetupTableFlag)
Screens: Score Action Categories / تصنيف فئات الإجراء
Columns: ID int NOT NULL, CompanyID int, ScoreActionTypeID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), ExpenseTypeID int, AllowanceTypeID int, DeductionTypeID int, Note varchar(255), CreatedUser int, CreatedDate datetime

## ScoreActionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Score Action Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## ScoreCardActions  (rows in demo: 56, SetupTableFlag)
Screens: Score Card Actions / إجراءات بطاقة الأداء
Columns: ID int NOT NULL, CompanyID int, ScoreCardID int, Seq int, FromValue decimal(18,6), ToValue decimal(18,6), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ScoreActionCategoryID int, FixedAmount decimal(18,6), PercentageFromValue decimal(6,3), ActionOnDifference bit, Note nvarchar(3000)
Links: ScoreCardID -> ScoreCards.ID

## ScoreCardBeneficiaries  (rows in demo: 0)
Screens: Score Card Beneficiaries / 
Columns: ID int NOT NULL, CompanyID int, ScoreCardID int, ScoreCardMemberID int, MemberTypeID varchar(20), MemberID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), BenefitTypeID varchar(50), BenefitPercentage decimal(18,6), AllocatedPercentage decimal(18,6), Notes varchar(255), MemberTypeID_Temp varchar(50), MemberID_Temp int
Links: BenefitTypeID -> ScoreCardBeneficiaryTypes.ID; ScoreCardMemberID -> ScoreCardMembers.ID; ScoreCardID -> ScoreCards.ID

## ScoreCardBeneficiaryTypes  (rows in demo: 0)
Screens: Score Card Beneficiary Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ScoreCardDimensions  (rows in demo: 0, MasterTableFlag)
Screens: Dimensions / ابعاد بطاقة الأداء
Columns: ID int NOT NULL, ScoreCardID int, ScoreDimensionID int, CompanyID int, Weight int, Note nvarchar(100)
Links: ScoreCardID -> ScoreCards.ID; ScoreDimensionID -> ScoreDimensions.ID

## ScoreCardGoalMemberDetails  (rows in demo: 0)
Screens: Score Card Goal Member Details / 
Columns: ID int NOT NULL, CompanyID int, ScoreCardID int, ScoreCardGoalID int, MemberID int, EmpID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## ScoreCardGoalMembers  (rows in demo: 0)
Screens: Score Card Goal Members / 
Columns: ID int NOT NULL, CompanyID int, ScoreCardID int, ScoreCardGoalID int, ScoreCardMemberID int, MemberTypeID varchar(50), MemberID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TargetValue decimal(18,6), Weight int
Links: ScoreCardGoalID -> ScoreCardGoals.ID; ScoreCardID -> ScoreCards.ID

## ScoreCardGoals  (rows in demo: 0, MasterTableFlag)
Screens: Goals / اهداف بطاقة الأداء
Columns: ID int NOT NULL, CompanyID int, ScoreCardID int, ScoreDimensionID varchar(20), PeriodTypeID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Weight int, MeasurementMethodID int, TargetValue decimal(18,6), MinimumAllowedValue decimal(18,6), EvaluatorID varchar(50), LastSimulatedDate datetime, CreatedDate datetime, CreatedUser int, Note varchar(255)
Links: ScoreCardID -> ScoreCards.ID; MeasurementMethodID -> ScoreMeasurementMethods.ID

## ScoreCardMemberDetails  (rows in demo: 0)
Screens: Score Card Member Details / 
Columns: ID int NOT NULL, CompanyID int, ScoreCardID int, ScoreCardMemberID int, EmpID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), AllocatedPercentage decimal(6,3), Notes varchar(255)
Links: EmpID -> HrEmpTable.ID; ScoreCardMemberID -> ScoreCardMembers.ID; ScoreCardID -> ScoreCards.ID

## ScoreCardMemberTypes  (rows in demo: 5, SetupTableFlag)
Screens: Score Card Member Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## ScoreCardMembers  (rows in demo: 0)
Screens: Score Card Members / أعضاء بطاقة الأداء
Columns: ID int NOT NULL, CompanyID int, ScoreCardID int, MemberTypeID varchar(20), MemberID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), AllocatedPercentage decimal(6,3), BenefitPercentage decimal(18,6), Notes varchar(255)
Links: ScoreCardID -> ScoreCards.ID

## ScoreCardSimulationStatus  (rows in demo: 0)
Screens: Score Card Simulation Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## ScoreCardSimulationTrans  (rows in demo: 0)
Screens: Score Card Simulation Trans / 
Columns: ID int NOT NULL, CompanyID int, SimulationID int, ScoreCardID int, StartDate datetime, EndDate datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), TargetValue decimal(18,6), ActualValue decimal(18,6), ScoreValue decimal(18,6), ScoreActionCategoryID int, ActionAmount decimal(18,6), CommissionAmount decimal(18,6), LedgerVoucherID varchar(50), Notes varchar(255)
Links: ScoreActionCategoryID -> ScoreActionCategories.ID; ScoreCardID -> ScoreCards.ID; SimulationID -> ScoreCardSimulations.ID

## ScoreCardSimulationTransBeneficiaries  (rows in demo: 0)
Screens: Score Card Simulation Trans Beneficiaries / 
Columns: ID int NOT NULL, CompanyID int, SimulationID int, SimulationTransID int, ScoreCardID int, MemberTypeID varchar(20), MemberID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), BenefitTypeID varchar(50), BenefitPercentage decimal(18,6), CommissionAmount decimal(18,6), AllocatedPercentage decimal(18,6), Notes varchar(255), MemberTypeID_Temp varchar(50), MemberID_Temp int
Links: SimulationTransID -> ScoreCardSimulationTrans.ID; ScoreCardID -> ScoreCards.ID

## ScoreCardSimulationTransBeneficiaryEmployeeStatus  (rows in demo: 0)
Screens: Simulation Trans Employee Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## ScoreCardSimulationTransBeneficiaryEmployees  (rows in demo: 0)
Screens: Score Card Simulation Trans Beneficiary Employees / 
Columns: ID int NOT NULL, CompanyID int, SimulationID int, SimulationTransID int, SimulationTransBeneficiaryID int, SimulationTransBeneficiaryStatusID varchar(50), ScoreActionCategoryID int, ScoreCardID int, MemberTypeID varchar(50), MemberID int, EmpID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), CommissionAmount decimal(18,6), ActualValue decimal(18,6), EmpTransID int, PaymentOrderID int, MemberTypeID_Temp varchar(50), MemberID_Temp int
Links: ScoreCardID -> ScoreCards.ID; SimulationTransID -> ScoreCardSimulationTrans.ID; SimulationTransBeneficiaryID -> ScoreCardSimulationTransBeneficiaries.ID; SimulationTransBeneficiaryStatusID -> ScoreCardSimulationTransBeneficiaryEmployeeStatus.ID

## ScoreCardSimulationTransEmployeeGoals  (rows in demo: 0)
Screens: Score Card Simulation Trans Employee Goals / 
Columns: ID int NOT NULL, CompanyID int, SimulationID int, SimulationTransID int, SimulationTransEmployeeID int, ScoreCardID int, ScoreCardGoalID int, EmpID int, PositionID int, MemberID int, MeasurementMethodID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ActualValue decimal(18,6), ScoreValue decimal(18,6), TargetValue decimal(18,6), Weight int, Notes varchar(255)
Links: SimulationTransID -> ScoreCardSimulationTrans.ID; SimulationTransEmployeeID -> ScoreCardSimulationTransEmployees.ID; EmpID -> HrEmpTable.ID; ScoreCardGoalID -> ScoreCardGoals.ID; MeasurementMethodID -> ScoreMeasurementMethods.ID; ScoreCardID -> ScoreCards.ID

## ScoreCardSimulationTransEmployees  (rows in demo: 0)
Screens: Score Card Simulation Trans Employees / 
Columns: ID int NOT NULL, CompanyID int, SimulationID int, SimulationTransID int, ScoreCardID int, EmpID int, PositionID int, MemberTypeID varchar(50), MemberID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), TargetValue decimal(18,6), ActualValue decimal(18,6), ScoreValue decimal(18,6), ScoreActionCategoryID int, ActionAmount decimal(18,6), Notes varchar(255)
Links: SimulationTransID -> ScoreCardSimulationTrans.ID; EmpID -> HrEmpTable.ID; ScoreActionCategoryID -> ScoreActionCategories.ID; ScoreCardID -> ScoreCards.ID

## ScoreCardSimulationTransGoals  (rows in demo: 0)
Screens: Score Card Simulation Trans Goals / 
Columns: ID int NOT NULL, CompanyID int, SimulationID int, SimulationTransID int, ScoreCardID int, ScoreCardGoalID int, MeasurementMethodID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ActualValue decimal(18,6), ScoreValue decimal(18,6), TargetValue decimal(18,6), Weight int, Notes varchar(255)
Links: ScoreCardGoalID -> ScoreCardGoals.ID; ScoreCardID -> ScoreCards.ID; SimulationTransID -> ScoreCardSimulationTrans.ID; MeasurementMethodID -> ScoreMeasurementMethods.ID

## ScoreCardSimulationTransMemberGoals  (rows in demo: 0)
Screens: Score Card Simulation Trans Member Goals / 
Columns: ID int NOT NULL, CompanyID int, SimulationID int, SimulationTransID int, SimulationTransMemberID int, ScoreCardID int, ScoreCardGoalID int, MemberID int, MeasurementMethodID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ActualValue decimal(18,6), ScoreValue decimal(18,6), TargetValue decimal(18,6), Weight int, Notes varchar(255)
Links: ScoreCardID -> ScoreCards.ID; SimulationTransID -> ScoreCardSimulationTrans.ID

## ScoreCardSimulationTransMembers  (rows in demo: 0)
Screens: Score Card Simulation Trans Members / 
Columns: ID int NOT NULL, CompanyID int, SimulationID int, SimulationTransID int, ScoreCardID int, ScoreCardMemberID int, MemberTypeID varchar(50), MemberID int, AllocatedPercentage decimal(18,6), TargetValue decimal(18,6), ActualValue decimal(18,6), ScoreValue decimal(18,6), ScoreActionCategoryID int, ActionAmount decimal(18,6), Note nvarchar(3000)
Links: ScoreActionCategoryID -> ScoreActionCategories.ID; ScoreCardMemberID -> ScoreCardMembers.ID; MemberTypeID -> ScoreCardMemberTypes.ID; ScoreCardID -> ScoreCards.ID; SimulationTransID -> ScoreCardSimulationTrans.ID

## ScoreCardSimulations  (rows in demo: 0)
Screens: Score Card Simulation / محاكاة بطاقة الأداء
Columns: ID int NOT NULL, CompanyID int, SimulationStatusID varchar(50), SimulationDate datetime, ScoreCard varchar(-1), Note nvarchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: SimulationStatusID -> ScoreCardSimulationStatus.ID

## ScoreCardStatus  (rows in demo: 4, SetupTableFlag)
Screens: Score Card Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## ScoreCards  (rows in demo: 0)
Screens: Score Cards / بطاقات الأداء
Columns: ID int NOT NULL, CompanyID int, StartDate datetime, EndDate datetime, ScoreStatusID varchar(50), DecliningSlices bit, ScoreActionCategoryID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ForEachMember bit, ForEachEmployee bit, LastSimulatedDate datetime, Note varchar(255), CreatedUser int, CreatedDate datetime
Links: ScoreStatusID -> ScoreCardStatus.ID

## ScoreDimensions  (rows in demo: 4, SetupTableFlag)
Screens: Dimensions / ابعاد الأداء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## ScoreMeasurementMethods  (rows in demo: 0, MasterTableFlag)
Screens: Measurement Methods / طرق مقاييس الاداء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TargetValue decimal(18,6), ActualValueQuery varchar(-1)

## ScorePointJournalStatus  (rows in demo: 3, SetupTableFlag)
Screens: Score Point Journal Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## ScorePointJournalTrans  (rows in demo: 0)
Screens: Score Point Journal Trans / 
Columns: ID int NOT NULL, CompanyID int, ScorePointJournalID int, EmpID int, PositiveTypeID int, NegativeTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty int, Note nvarchar(3000), CreatedDate datetime, CreatedUser int
Links: ScorePointJournalID -> ScorePointJournals.ID

## ScorePointJournals  (rows in demo: 0)
Screens: Score Point Journals / حركات تسجيل النقاط
Columns: ID int NOT NULL, CompanyID int, JournalDate datetime, PointJournalStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note varchar(255), CreatedUser int, CreatedDate datetime

## ScorePointNegativeTypes  (rows in demo: 6, SetupTableFlag)
Screens: Score Point Negative Types / تسجيل أنواع نقاط الأداء السلبية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty int, Note nvarchar(3000)

## ScorePointPositiveTypes  (rows in demo: 4, SetupTableFlag)
Screens: Score Point Positive Types / أنواع نقاط الأداء الإيجابية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty int, Note nvarchar(3000)

## ScorePointTransactionsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Employees Scores Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Employees varchar(-1), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1)

## ScorePointTransactionsTemp  (rows in demo: 0)
Screens: ScorePointTransactionsTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, TransDate datetime, EmpID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), ScorePointType varchar(50), ScorePointTypeDescriptionEn nvarchar(510), ScorePointTypeDescriptionAr nvarchar(510), ScorePointTypeSourceDescriptionEn nvarchar(510), ScorePointTypeSourceDescriptionAr nvarchar(510), ScorePointTypeQty decimal(18,6), ScorePointTypeAmount decimal(18,6), ScorePointTypeTotalAmount decimal(18,6), AllowanceID int, DeductionID int, AllowanceDescriptionEn nvarchar(510), AllowanceDescriptionAr nvarchar(510), DeductionDescriptionEn nvarchar(510), DeductionDescriptionAr nvarchar(510), PointQty decimal(18,6), PointAmount decimal(18,6), TotalPointAmount decimal(18,6)
Links: RptID -> ScorePointTransactionsRpt.ID

## Procedures
ScoreCardMembers_Create
ScoreCardSimulations_CalculateActionAmount
ScoreCardSimulations_CalculateActionAmount_BACKUP
ScoreCardSimulations_CalculateActionAmount_NEW
ScoreCardSimulations_CalculateScoreValue
ScoreCardSimulations_CalculateScoreValue_BACKUP
ScoreCardSimulations_CalculateScoreValue_NEW
ScoreCardSimulations_Clear
ScoreCardSimulations_Create
ScoreCardSimulations_Create_BACKUP_BACKUP
ScoreCardSimulations_Create_Backup
ScoreCardSimulations_FinalApprove
ScoreCardSimulations_FirstApprove
ScoreCardSimulations_Validate
ScoreCards_Activate
ScoreCards_Clear
ScoreCards_Fetch
ScorePointTransactionsRpt_Create
ScorePointTransactions_Create
