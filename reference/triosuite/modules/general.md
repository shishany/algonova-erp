# Triosuite module: General

Tables: 60 · procedures: 121

## GenAgingTemplateTrans  (rows in demo: 22, SetupTableFlag)
Screens: Aging Template Trans / 
Columns: ID int NOT NULL, CompanyID int, AgingTemplateID int, Seq int, PeriodFrom int, PeriodTo int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GenAgingTemplates  (rows in demo: 3, SetupTableFlag)
Screens: Aging Templates / قوالب التقادم
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(500), CreatedUser int, CreatedDate datetime

## GenAssignedToTypes  (rows in demo: 11, SetupTableFlag)
Screens: Assigned To Type / تعيين الى النوع
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(-1)

## GenAttendanceLogsTempStatus  (rows in demo: 3, SetupTableFlag)
Screens: GenAttendanceLogsTempStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GenBusinessRelationEvent  (rows in demo: 0)
Screens: Business Relation Event / حدث العلاقات التجارية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EventDate datetime

## GenCities  (rows in demo: 4153, SetupTableFlag)
Screens: Cities / المدن
Columns: ID int NOT NULL, CompanyID int, CountryID varchar(5), Code varchar(5), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)
Links: CountryID -> GenCountries.ID

## GenCitySuburbs  (rows in demo: 0, SetupTableFlag)
Screens: City Districts / مناطق المدينة
Columns: ID int NOT NULL, CompanyID int, Code varchar(5), CountryID varchar(5), CityID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)
Links: CityID -> GenCities.ID; CountryID -> GenCountries.ID

## GenContactReferenceTypes  (rows in demo: 1, SetupTableFlag)
Screens: Contact Reference Type / نوع مرجع جهة الاتصال
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(500)

## GenContactRoles  (rows in demo: 10, SetupTableFlag)
Screens: Contact Roles / أدوار جهة الاتصال
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(500)

## GenCostSheetProductExpenses  (rows in demo: 0)
Screens: CostSheet Product Expenses / 
Columns: ID int NOT NULL, CostsheetID int, ReferenceCostheetID int, CostCode varchar(50), ExpenseTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TotalExtraCost decimal(18,6), CurrencyID varchar(4), ProductCostSheetID int

## GenCostSheetResourceOverheadCost  (rows in demo: 0)
Screens: Resource Overhead Cost / 
Columns: ID int NOT NULL, CompanyID int, CostSheetResourceID int, CostSheetID int, RankID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IssuedFor varchar(50), MonthlyAmount decimal(18,6), AllocatedAmount decimal(18,6), TotalResourceCount int, TotalAllocatedAmount decimal(18,6), Notes nvarchar(500)

## GenCostSheetRisks  (rows in demo: 0)
Screens: Risk Analysis / تحليل المخاطر
Columns: ID int NOT NULL, CompanyID int, ReferenceCostheetID int, CostsheetID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), IdentifiedByID int, OwnerID int, ImpactDescription nvarchar(510), Response nvarchar(510), Propability decimal(18,6), Impact decimal(18,6), RiskRating decimal(18,6), Cost decimal(18,6), RiskTime decimal(18,6), ExpectedMonitoryValueCost decimal(18,6), ExpectedMonitoryValueTime decimal(18,6), CurrencyID varchar(4), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostSheetStatus  (rows in demo: 5, SetupTableFlag)
Screens: Cost sheet Status / حالة ملف التكلفة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int

## GenCostsheetAssets  (rows in demo: 0)
Screens: Assets Cost / تكلفة الاصول
Columns: ID int NOT NULL, CompanyID int, ReferenceCostheetID int, CostsheetID int, JobRoleID int, FAID int, AssetCode varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, UnitCost decimal(18,6), TotalCost decimal(18,6), EstimatedHours decimal(18,6), EstimatedDays decimal(18,6), Usage decimal(18,2), DepreciationCost decimal(18,6), TotalAllocatedCost decimal(18,6), RemainingQty decimal(18,6), RemainingAmount decimal(18,6), ConsumedQty decimal(18,6), ConsumedAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyTotalAllocatedCost decimal(18,6), DeliveryLocation nvarchar(500), Specefications varchar(50), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetBOQ  (rows in demo: 0)
Screens: SOW / نطاق العمل
Columns: ID int NOT NULL, CompanyID int, CostSheetID int, ReferenceCostheetID int, ProductGroupID int, ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LongDescription varchar(255), BOQCategoryID int, Qty int, ProductCost decimal(18,6), NetTotalCost decimal(18,6), SaleAmount decimal(18,6), NetTotalSales decimal(18,6), MarkupPercentage decimal(18,6), MarkupAmount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalSalesAfterDiscount decimal(18,6), MarginPercentage decimal(18,6), SalesMarginAmount decimal(18,6), ManualMarkup bit, AvailableQty decimal(18,6), UOMID int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalSalesAfterDiscount decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(3000)

## GenCostsheetCashflow  (rows in demo: 0)
Screens: Costsheet Cashflow / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, CashflowCategoryID int, YearID int, Jan decimal(18,2), Feb decimal(18,2), March decimal(18,2), April decimal(18,2), May decimal(18,2), Jun decimal(18,2), July decimal(18,2), Aug decimal(18,2), Sep decimal(18,2), Oct decimal(18,2), Nov decimal(18,2), Dec decimal(18,2), Total decimal(18,2)

## GenCostsheetExpenses  (rows in demo: 0)
Screens: Expenses Cost Sheet / 
Columns: ID int NOT NULL, CompanyID int, ReferenceCostheetID int, CostsheetID int, CostCode varchar(50), ExpenseTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotal decimal(18,6), AllocateCostOnProducts bit, RemainingQty decimal(18,6), RemainingAmount decimal(18,6), ConsumedQty decimal(18,6), ConsumedAmount decimal(18,6), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheetPaymentSchedule  (rows in demo: 0)
Screens: Costsheet Payment Schedule / Costsheet Payment Schedule
Columns: ID int NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DueDate datetime, Percentage decimal(18,6), ScheduledAmount decimal(18,6), Note nvarchar(1000), CostsheetID int, ProjectTaskID int, ScheduledAmountAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), ScheduledMainCurrencyAmount decimal(18,6), ScheduledMainCurrencyAmountAfterTax decimal(18,6), TaxAmount decimal(18,6), MainCurrencyID varchar(4), TaxCodeID int, CreatedUser int, CreatedDate datetime

## GenCostsheetPlan  (rows in demo: 0)
Screens: Plan Cost Sheet / خطة ورقة تكلفة
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, TaskTypeID varchar(50), ParentTaskID int, PhaseTypeID int, TaskPriorityID varchar(50), DependentTaskID int, AssignedToResourceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MilestoneTask bit, Deliverable bit, EstimatedStart datetime, EstimatedFinish datetime, EstimatedDays decimal(18,2), CreatedUser int, CreatedDate datetime

## GenCostsheetProductGroups  (rows in demo: 0)
Screens: Product Group / مجموعة المنتج
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MarkupPercentage decimal(18,6), CostsheetID int, CreatedUser int, CreatedDate datetime, ProductGroupID int

## GenCostsheetProducts  (rows in demo: 0)
Screens: Products / المنتجات
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, CostCode varchar(50), ProductID int, ProductCode varchar(255), ReferenceCostheetID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LongDescription varchar(255), Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), ExtraCost decimal(18,6), RFQExtraCost decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), AvailableQty decimal(18,6), UOMID int, SelectForRFQ bit, RFQTransID int, RemainingQty decimal(18,6), RemainingAmount decimal(18,6), ConsumedQty decimal(18,6), ConsumedAmount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotal decimal(18,6), ProductCategoryID int, DeliveryLocation nvarchar(3000), MainCurrencyAmount decimal(18,6), Note nvarchar(3000), CreatedUser int, CreatedDate datetime, International bit

## GenCostsheetResource  (rows in demo: 0)
Screens: Resources Cost Sheet / ورقة تكلفة الموارد
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, ReferenceCostheetID int, ReferenceRescourceID int, JobRoleID int, JobRoleRankID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), OnJobCount int, RecruitmentCount int, BuyOutCount int, TotalResourceCount int, ContractDurationFrom int, ContractDurationTo int, NumberOfWifes int, NumberOfChildren int, Nationalities nvarchar(500), EOSType nvarchar(100), SponsorTransfereApplicable bit, BasicSalaryAmount decimal(18,6), TotalBasicSalaryAmount decimal(18,6), TotalAllowancesAmount decimal(18,6), TotalOverheadAmount decimal(18,6), TotalPackageAmount decimal(18,6), EstimatedHours decimal(18,2), TotalEstimatedHours decimal(18,2), EstimatedDays decimal(18,6), TotalAllocatedCost decimal(18,6), CurrencyID varchar(4), ActualDaysInMonth decimal(18,6), TotalAllocatedBasicSalaryAmount decimal(18,6), TotalAllocatedAllowancesAmount decimal(18,6), TotalAllocatedOverheadAmount decimal(18,6), BasicSalaryDailyCost decimal(18,6), AllowancesDailyCost decimal(18,6), OverheadDailyCost decimal(18,6), Note nvarchar(3000), CreatedUser int, CreatedDate datetime, ContractTypeID int, NatureOfWorkID int

## GenCostsheetResourceAllowances  (rows in demo: 0)
Screens: Costsheet Resource Allowances / 
Columns: ID int NOT NULL, CompanyID int, CostSheetResourceID int, CostSheetID int, RankID int, AllowanceTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CalculationTypeID varchar(50), CalculationTypeAmount decimal(18,6), Amount decimal(18,6), AllocatedAmount decimal(18,6), TotalResourceCount int, TotalAllocatedAmount decimal(18,6), Note nvarchar(500)

## GenCostsheetScopeTypes  (rows in demo: 3, SetupTableFlag)
Screens: Scope Types / انواع النطاق
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note varchar(50)

## GenCostsheetSubcontract  (rows in demo: 0)
Screens: Subcontract Cost Sheet / 
Columns: ID int NOT NULL, CompanyID int, CostsheetID int, ReferenceCostheetID int, VendID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), EffortTypeID int, Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), DiscountPerUnit decimal(18,6), DiscountPercentage decimal(18,6), TotalDiscount decimal(18,6), TotalAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotal decimal(18,6), RemainingQty decimal(18,6), RemainingAmount decimal(18,6), ConsumedQty decimal(18,6), ConsumedAmount decimal(18,6), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCostsheets  (rows in demo: 0)
Screens: Cost Sheet / ملف التكلفة
Columns: ID int NOT NULL, CompanyID int, EstimationDate datetime, Code varchar(50), WBSCode varchar(50), ParentID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ConvertTo varchar(50), CopyFromCostsheetID int, CustID int, AccountID int, AccountManagerID int, ProjectManagerID int, ScopeTypeID int, ControlOnLayerID varchar(50), SiteID int, StoreID int, OrgID int, SalesDivisionID int, CostsheetStatusID varchar(20), CostsheetControlTypeID varchar(50), EstimatedStartDate datetime, EstimatedEndDate datetime, ProjectPeriod decimal(18,3), EstimatedDeliveryDays int, RiskPercentage decimal(18,3), CustomerPONo varchar(50), POValue varchar(50), TotalProductCost decimal(18,6), TotalAssetCost decimal(18,6), TotalExpenseCost decimal(18,6), TotalResourceCost decimal(18,6), TotalSubcontractCost decimal(18,6), TotalRisks decimal(18,6), TotalCosts decimal(18,6), TotalProfitAmount decimal(18,6), TotalProfitPercentage decimal(18,6), TotalProfitAmountAfterGeneralAndAdministration decimal(18,6), TotalProfitPercentageAfterGeneralAndAdministration decimal(18,6), RiskManagementReservePercentage decimal(18,6), TotalCostRiskManagementReserve decimal(18,6), TotalCostAfterRiskManagementReserve decimal(18,6), TotalGrossProfitAmount decimal(18,6), TotalGrossProfitAmountPercentage decimal(18,6), TotalCostAfterOverheadCost int, BUOverheadPercentage decimal(18,6), BUOverheadCost decimal(18,6), GeneralandAdminExpense decimal(18,6), GeneralandAdminExpenseCost decimal(18,6), TotalCostAfterGandA decimal(18,6), AllocationTypeID varchar(50), MarkupPercentage decimal(18,6), MarginPercentage decimal(18,6), SalesMarginAmount decimal(18,6), TotalSalesPrice decimal(18,6), MainCurrencyTotalCosts decimal(18,6), MainCurrencyTotalSalesPrice decimal(18,6), CurrencyID varchar(20), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), CashflowStartYear int, CashflowEndYear int, SalesQuotationID int, ProjectID int, ProjectTypeID varchar(50), ProjectPortfolioID int, SectionID int, SectorID int, ContractName varchar(255), ContractNo varchar(255), ContractType varchar(255), PurchaseOrderStartDate datetime, ContractStartDate datetime, ContractEndDate datetime, ContractValue varchar(255), PurchaseOrderName varchar(255), PurchaseOrderNo varchar(255), PurchaseOrderType varchar(255), PurchaseOrderEndDate datetime, PurchaseOrderDuration int, ProjectName varchar(255), ControlAccount varchar(255), PreviousParentID int, CodeNumber int, ProjectPrefix varchar(50), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## GenCountries  (rows in demo: 239, SetupTableFlag)
Screens: Countries / البلدان
Columns: ID varchar(5) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NationalityEn nvarchar(500), NationalityAr nvarchar(500), ISO varchar(5), Continent nvarchar(500), Area nvarchar(500), Independent int, Poulation int, CategoryID varchar(250)

## GenEthnicities  (rows in demo: 7, SetupTableFlag)
Screens: Ethnicities / الاعراق
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GenLeasingBillingStatus  (rows in demo: 5, SetupTableFlag)
Screens: GenLeasingBillingStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## GenLeasingContractsTransStatus  (rows in demo: 3, SetupTableFlag)
Screens: GenLeasingContractsTransStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GenLeasingReceiveTransStatus  (rows in demo: 3, SetupTableFlag)
Screens: GenLeasingReceiveTransStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GenLogisticsTypes  (rows in demo: 3, SetupTableFlag)
Screens: Logistics Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Note varchar(255)

## GenPeriodRanges  (rows in demo: 12, SetupTableFlag)
Screens: Period Range / مدى الفترة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Active bit, CustomRange bit, DateFrom datetime, DateTo datetime

## GenPeriodTypes  (rows in demo: 8, SetupTableFlag)
Screens: Period Type / نوع الفترة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Active bit, PeriodValue int, PeriodType varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## GenPrinters  (rows in demo: 0, MasterTableFlag)
Screens: Printer / طابعة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IPAddress varchar(50), Port varchar(255), InvPrintingGroups varchar(50), DefaultPrinter bit, OpenCashDrawer bit, SalesDivisions varchar(50), CashierID int, CreatedUser int, CreatedDate datetime

## GenPriorities  (rows in demo: 3, SetupTableFlag)
Screens: Priority / أولوية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## GenQuestionTypes  (rows in demo: 10, SetupTableFlag)
Screens: GenQuestionTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510)

## GenQuestionValuesSetTrans  (rows in demo: 0)
Screens: GenQuestionValuesSetTrans / 
Columns: ID int NOT NULL, CompanyID int, QuestionValueSetID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## GenQuestionValuesSets  (rows in demo: 2, SetupTableFlag)
Screens: Question Values Sets / مجموعات قيم الاسئلة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500), CreatedUser int, CreatedDate datetime

## GenQuestionnaireStatus  (rows in demo: 5, SetupTableFlag)
Screens: GenQuestionnaireStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## GenQuestionnaireTrans  (rows in demo: 0)
Screens: TrioLogisticsQuestionnaireTrans / 
Columns: ID int NOT NULL, CompanyID int, QuestionnaireID int, QuestionDescriptionEn nvarchar(500), QuestionDescriptionAr nvarchar(500), FinalAnswer nvarchar(1000), ImageAnswer varbinary, DateAnswer datetime, MapURLAnswer nvarchar(500), MultipleSelectAnswer nvarchar(1000), NumberAnswer decimal(18,0), SingleSelectAnswer int, TextAnswer nvarchar(500), TimeAnswer datetime, YesAnswer bit, NoAnswer bit, QuestionTypeID varchar(50), QuestionValuesSetID int

## GenQuestionnaires  (rows in demo: 0, MasterTableFlag)
Screens: Questionnaires / الاستبيانات
Columns: ID int NOT NULL, CompanyID int, QuestionnaireStatusID varchar(20), QuestionnaireDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), QuestionnaireTemplateID int, AnsweredByTypeID varchar(50), AnsweredByCode varchar(50), AnsweredByID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## GenQuestionnairesTemplateTrans  (rows in demo: 0)
Screens: Questionnaires Template Trans / 
Columns: ID int NOT NULL, CompanyID int, TemplateID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), QuestionTypeID varchar(50), QuestionValuesSetID int

## GenQuestionnairesTemplates  (rows in demo: 0, MasterTableFlag)
Screens: Questionnaires Templates / نماذج الاستبيانات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AssignedToTypeID varchar(50), AssignedTo varchar(500), Note nvarchar(500), CreatedUser int, CreatedDate datetime

## GenTicketActionTypes  (rows in demo: 3, SetupTableFlag)
Screens: Ticket Action Type / انواع اجراءات التذاكر
Columns: ID varchar(20) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## GenTicketDetails  (rows in demo: 0)
Screens: Ticket Details / تفاصيل التذكرة
Columns: ID int NOT NULL, CompanyID int, TicketID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,2), Note nvarchar(1000)

## GenTicketLogs  (rows in demo: 0)
Screens: TicketLogs / سجلات التذاكر
Columns: ID int NOT NULL, CompanyID int, TicketID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TicketStatusID varchar(50), AssignedToOrgs varchar(250), AssignedToUsers varchar(250), TicketNote varchar(-1), CreatedUser int, CreatedDate datetime

## GenTicketPriorities  (rows in demo: 3, SetupTableFlag)
Screens: Ticket Priorities / اولويات التذكرة
Columns: ID varchar(20) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## GenTicketSources  (rows in demo: 5, SetupTableFlag)
Screens: Ticket Source / مصدر التذكرة
Columns: ID varchar(20) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## GenTicketStatus  (rows in demo: 6, SetupTableFlag)
Screens: Ticket Status / حالة التذكرة
Columns: ID varchar(20) NOT NULL, CompanyID int, Sequence int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## GenTicketTypes  (rows in demo: 8, SetupTableFlag)
Screens: Ticket Types / انواع التذاكر
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), MenuID int, AssignedToOrgs varchar(250), AssignedToUsers varchar(250), CreatedUser int, CreatedDate datetime, TemplateNote varchar(-1), Note nvarchar(500)

## GenTickets  (rows in demo: 0)
Screens: Tickets / التذاكر; My Tickets / بطاقاتي
Columns: ID int NOT NULL, CompanyID int, TicketSourceID varchar(50), TicketStatusID varchar(50), TicketTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), TicketPriorityID varchar(50), DueDate datetime, EstimatedHours decimal(18,2), ProjectID int, OnBehalfOfEmpID int, OnBehalfOfCustID int, CCOrganizaions nvarchar(500), CCEmployees nvarchar(500), AssignedToOrgs varchar(250), AssignedToUsers varchar(250), TicketActionTypeID varchar(50), ReAssignedToUsers varchar(250), TicketNote varchar(-1), FeedbackNote varchar(-1), ReferenceMenuID varchar(50), ReferenceRecordID varchar(50), TechnicalNote varchar(255), TrioProjectCode varchar(255), TrioTicketStatus varchar(50), CreatedUser int, CreatedDate datetime

## GenTmsBulkData  (rows in demo: 2, SetupTableFlag)
Screens: GenTmsBulkData / 
Columns: ID int NOT NULL, CompanyID int, TransDate datetime, LogDate datetime, DataString nvarchar(-1), SyncStatusID varchar(50), SyncDate datetime

## GenUserLogs  (rows in demo: 0, SetupTableFlag)
Screens: GenUserLogs / 
Columns: ID int NOT NULL, CompanyID int, Status varchar(50), GenUserID int, ApplicationSource varchar(50), AppID int, LogInTime datetime, LogInNote varchar(255), LogOutTime datetime, TriedPassword varchar(100)

## GenUserReferenceTypes  (rows in demo: 3, SetupTableFlag)
Screens: Gen User Reference Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## GenUserTypes  (rows in demo: 5, SetupTableFlag)
Screens: Gen User Types / 
Columns: ID int NOT NULL, CompanyID int, UserReferenceTypeID varchar(50), DescriptionEn varchar(255), DescriptionAr varchar(255)

## GenUsers  (rows in demo: 0)
Screens: Gen Users / ; Customer Users / المستخدمين الخاصين بالعميل; Vendor Users / المستخدمين الخاصين بالمورد
Columns: ID int NOT NULL, CompanyID int, Active bit, TrioUserID int, LanguageID int, UserType varchar(50), UserName nvarchar(500), UserGroupID int, NationalityID varchar(5), DateOfBirth datetime, GenderID int, Email varchar(255), Mobile varchar(30), Password nvarchar(100), UserImage varbinary, SentEmailDate datetime, SentEmailCode varchar(30), SentSMSDate datetime, SentSMSCode varchar(30), CreatedSource varchar(50), UserReferenceTypeID varchar(50), ReferenceID int, CreatedDate datetime, CreatedUser int, Note text

## ManagMeetingEmployees  (rows in demo: 0)
Screens: Meeting Employees / اجتماع الموظفين
Columns: ID int NOT NULL, CompanyID int, EmployeeID varchar(50), CheckIn datetime, MeetingDate date, MeetingID int

## ManagMeetings  (rows in demo: 0)
Screens: Meeting / اجتماع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(3000), MeetingStatusID varchar(50), MeetingDate datetime, StartTime datetime, EndTime datetime, AssignedToTypeID varchar(50), AssignedTo varchar(500), Note varchar(-1), CreatedUser int, CreatedDate datetime

## ManagPosts  (rows in demo: 0)
Screens: Post / انشر
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), PostStatusID varchar(50), PostDate datetime, PostDescription nvarchar(-1), AssignedtoUserGroup varchar(255), Note nvarchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## Procedures
Backup_Create
DevImport_FinalApprove
GenCostSheetRisks_Create
GenCostsheetAssetsDetails_Create
GenCostsheetAssets_Create
GenCostsheetBOQDetailsBackup_Create
GenCostsheetBOQDetails_Create
GenCostsheetBOQ_Create
GenCostsheetCashFlow_Create
GenCostsheetExpensesDetails_Create
GenCostsheetExpenses_Create
GenCostsheetPaymentSchedule_Create
GenCostsheetProductsDetails_Create
GenCostsheetProducts_Create
GenCostsheetResourceDetails_Clear
GenCostsheetResourceDetails_Create
GenCostsheetResourceDetails_Fetch
GenCostsheetResource_Clear
GenCostsheetResource_Create
GenCostsheetResource_Duplicate
GenCostsheetResource_Fetch
GenCostsheetResource_Fetch_Backup
GenCostsheetRisksDetails_Create
GenCostsheetSubcontractDetails_Create
GenCostsheetSubcontract_Create
GenCostsheetsReport_Create
GenCostsheetsResourceReport_Create
GenCostsheetsResource_Create
GenCostsheets_AllocateCost
GenCostsheets_Approve
GenCostsheets_Clear
GenCostsheets_ConvertToProject
GenCostsheets_ConvertToSQ
GenCostsheets_CopyFromCostsheet
GenCostsheets_Create
GenCostsheets_CreateRFQ
GenCostsheets_FinalApprove
GenCostsheets_GenerateCashFlows
GenCostsheets_ImportMaterials
GenCostsheets_ImportSOW
GenCostsheets_Reject
GenCostsheets_Return
GenCostsheets_Revoke
GenCostsheets_UpdateSQ
GenLeasingBilling_Clear
GenLeasingBilling_Create
GenLeasingBilling_Fetch
GenLeasingBilling_FinalApprove
GenLeasingBilling_FirstApprove
GenLeasingBilling_Reject
GenLeasingBilling_Validate
GenLeasingContractsTrans_Create
GenLeasingContracts_Create
GenLeasingContracts_FinalApprove
GenLeasingContracts_FirstApprove
GenLeasingContracts_Reject
GenLeasingContracts_SendSecretCode
GenLeasingContracts_Validate
GenLeasingDelivery_Clear
GenLeasingDelivery_Create
GenLeasingDelivery_Fetch
GenLeasingDelivery_FinalApprove
GenLeasingDelivery_FirstApprove
GenLeasingDelivery_SendSecretCode
GenLeasingDelivery_Validate
GenLeasingInvoices_Create
GenLeasingReceive_Clear
GenLeasingReceive_Create
GenLeasingReceive_Fetch
GenLeasingReceive_FinalApprove
GenLeasingReceive_FirstApprove
GenLeasingReceive_SendSecretCode
GenLeasingReceive_Validate
GenLeasingTimesheetJournals_Clear
GenLeasingTimesheetJournals_Create
GenLeasingTimesheetJournals_Fetch
GenLeasingTransaction_Create
GenResourcesCostsheet_Clear
GenTicket_Approve
GenTicket_Create
GenTicket_CreateLog
GenTicket_FinalApprove
GenTicket_FirstApprove
GenTicket_Log
GenTicket_Recall
GenTicket_Reject
GenTicket_Return
GenTicket_ReturnBeginStep
GenTicket_ReturnLastStep
GenTicket_SendToTrio
GenTicket_Start
GenTicket_Update
GenTmsBatchDailyLogs
GenUsers_ActivateUser
GenUsers_CreateTrioUser
GenUsers_DeActivateUser
GenUsers_RefreshDashboard
SysChangeWF_FinalApproval
SysChangeWF_Revoke
SysSequences_Create
SysSequences_CreateSequencesYear
SysSequences_GenerateSequence
SysTableRecordCountsLog_Run
SysUserRegistration
SysUser_Create
SysWorkflowMyTeamRpt_Create
SysWorkflows_CreateAndAssign
Sys_AppModules_DeleteTransTables
Sys_AppModules_FetchAllTables
Sys_GetErrorInfo
Sys_HttpRequest
Sys_ReIndexDatabase_UpdateStats
UserPrintLog_Create
spHTTPRequest
sp_alterdiagram
sp_creatediagram
sp_dropdiagram
sp_helpdiagramdefinition
sp_helpdiagrams
sp_renamediagram
sp_upgraddiagrams
