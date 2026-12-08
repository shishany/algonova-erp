# Triosuite module: Projects

Tables: 143 · procedures: 273

## ErmsActivityInstitutions  (rows in demo: 0)
Screens: Activity Institutions / 
Columns: ID int NOT NULL, CompanyID int, InstitutionID int, RepresentativeName varchar(50), RepresentativePosition varchar(50), RepresentativePhoneNo varchar(50), RepresentativeEmail varchar(50), ActivityID int

## ProjectAssetChangeOrder  (rows in demo: 0)
Screens: Asset Change Order / أمر تغيير الأصول
Columns: ID int NOT NULL, CompanyID int, ProjectID int, WBSID int, Code varchar(50), AssetsChangeOrderDate datetime, AssetsChangeOrderStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: AssetsChangeOrderStatusID -> ProjectAssetChangeOrderStatus.ID; ProjectID -> ProjectTable.ID

## ProjectAssetChangeOrderStatus  (rows in demo: 4, SetupTableFlag)
Screens: ProjectAssetChangeOrderStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectAssetChangeOrderTrans  (rows in demo: 0)
Screens: Project Asset Change Order Trans / حركات أمر تغيير أصول المشروع
Columns: ID int NOT NULL, CompanyID int, ProjectID int, FAID int, Active bit, DescriptionEn varchar(250), DescriptionAr nvarchar(500), StartDate date, EndDate date, HourlySalesPrice decimal(18,6), HourlyCost decimal(18,6), TotalEstimatedHours decimal(18,2), TotalActualHours decimal(18,2), RemainingHours decimal(18,2), EstimatedCostTotalAmount decimal(18,6), EstimatedSalesTotalAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyEstimatedCostTotalAmount decimal(18,6), MainCurrencyEstimatedSalesTotalAmount decimal(18,6), DeliveryLocation nvarchar(500), Specefications varchar(50), AssetCode varchar(50), ProjectAssetChangeOrderID int, ProjectAssetID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime
Links: ProjectAssetChangeOrderID -> ProjectAssetChangeOrder.ID

## ProjectAssetTimesheetEntry  (rows in demo: 0)
Screens: Asset Timesheet Entry / ادخال الجدول الزمني للأصول
Columns: ID int NOT NULL, CompanyID int, TimesheetStatusID varchar(50), FromDate datetime, ToDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: TimesheetStatusID -> ProjectTimesheetStatus.ID

## ProjectAssetTimesheetEntryTrans  (rows in demo: 0)
Screens: Asset Timesheet Entry Trans / 
Columns: ID int NOT NULL, CompanyID int, AssetTimesheetEntryID int, ProjectID int, ProjectAssetID int, ProjectTaskID int, FromDate datetime, ToDate datetime, WorkedHours decimal(18,2), WorkedMinutes decimal(18,2), WorkingHoursJournalID int
Links: ProjectAssetID -> ProjectAssets.ID; AssetTimesheetEntryID -> ProjectAssetTimesheetEntry.ID; ProjectID -> ProjectTable.ID; ProjectTaskID -> ProjectTasks.ID

## ProjectAssets  (rows in demo: 0, MasterTableFlag)
Screens: Assets / الاصول
Columns: ID int NOT NULL, CompanyID int, ProjectID int, FAID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StartDate date, EndDate date, HourlySalesPrice decimal(18,6), HourlyCost decimal(18,6), TotalEstimatedHours decimal(18,2), TotalActualHours decimal(18,2), RemainingHours decimal(18,2), EstimatedCostTotalAmount decimal(18,6), EstimatedSalesTotalAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyEstimatedCostTotalAmount decimal(18,6), MainCurrencyEstimatedSalesTotalAmount decimal(18,6), DeliveryLocation nvarchar(500), Specefications varchar(50), AssetCode varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime
Links: FAID -> FATable.ID; ProjectID -> ProjectTable.ID

## ProjectBOQ  (rows in demo: 0)
Screens: BOQ / فاتورة الكميات
Columns: ID int NOT NULL, CompanyID int, ProjectID int NOT NULL, BOQCategoryID int, RequiredProduct bit, RequiredDate datetime, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Bill varchar(50), SubBill varchar(50), Page varchar(50), Qty decimal(18,6), AvailableQty decimal(18,6), UOMID int, CostAmount decimal(18,6), NetTotalCost decimal(18,6), SalesAmount decimal(18,6), NetTotalSales decimal(18,6), SiteID int, StoreID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMReturnQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencySalesAmount decimal(18,6), MainCurrencyNetTotalSales decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(3000)
Links: ProductID -> InvProducts.ID; BOQCategoryID -> ProjectBOQCategories.ID; ProjectID -> ProjectTable.ID

## ProjectBOQCategories  (rows in demo: 3, SetupTableFlag)
Screens: BOQ Categories / انواع فاتورة الكميات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AssigneToUser int, AssignedToDepartment int, Note nvarchar(1000)

## ProjectBOQChangeOrderStatus  (rows in demo: 4, SetupTableFlag)
Screens: BOQ Change Order Status / حالة امر تغير طلبات العميل
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ProjectBOQChangeOrderTrans  (rows in demo: 0)
Screens: Project SOW Change Order Trans / حركات امر تغير طلبات العميل
Columns: ID int NOT NULL, CompanyID int, BOQChangeOrderID int, ProjectID int, ProjectBOQID int, BOQCategoryID int, RequiredProduct bit, RequiredDate datetime, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Bill varchar(50), SubBill varchar(50), Page varchar(50), Qty decimal(18,6), AvailableQty decimal(18,6), UOMID int, CostAmount decimal(18,6), NetTotalCost decimal(18,6), SalesAmount decimal(18,6), NetTotalSales decimal(18,6), SiteID int, StoreID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMReturnQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencySalesAmount decimal(18,6), MainCurrencyNetTotalSales decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(1000)
Links: BOQCategoryID -> ProjectBOQCategories.ID

## ProjectBOQChangeOrders  (rows in demo: 0)
Screens: SOW Change Order / امر تغير طلبات العميل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProjectID int, WBSID int, BOQChangeOrderDate datetime, BOQChangeOrderStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)

## ProjectBOQStatus  (rows in demo: 3, SetupTableFlag)
Screens: Project BOQ Status / حالات فاتورة المواد
Columns: ID varchar(20) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectBOQTrans_Excel  (rows in demo: 0)
Screens: Project BOQ Trans_Excel / 
Columns: ID int NOT NULL, CompanyID int, BOQID int NOT NULL, Seq int NOT NULL, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CategoryID int, Bill varchar(50), SubBill varchar(50), Page varchar(50), Qty decimal(18,6), UOMID int, Note nvarchar(3000)

## ProjectClosing  (rows in demo: 0)
Screens: Project Closing / إغلاق المشروع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ClosingStatusID varchar(50), ProjectClosingTypeID int, ProjectID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ClosingDate datetime, ProjectValue decimal(18,6), TotalInvoicedCostAmount decimal(18,6), TotalInvoicedSalesAmount decimal(18,6), TotalCost decimal(18,6), LedgerVoucherID varchar(50), EnforceProjectClosing bit, ClosingReason varchar(1500), CreateSLA bit, SLAAmount decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## ProjectClosingStatus  (rows in demo: 7, SetupTableFlag)
Screens: Project Close Status / حالات الاغلاق
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectClosingTrans  (rows in demo: 0)
Screens: Project Closing Trans / حركات إغلاق المشروع
Columns: ID int NOT NULL, CompanyID int, ClosingID int, TransTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), LedgerAccountID int, Note nvarchar(1000)

## ProjectClosingTypes  (rows in demo: 3, SetupTableFlag)
Screens: Closing Types / انواع الاغلاق
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectCostAnalysisRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Cost Analysis Prerequisite / متطلبات تحليل تكاليف المشروع; Project Cost Analysis Prerequisite / متطلبات تحليل تكلفة المشروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), ProjectPortfolioID int, Projects varchar(250), Tasks bit, Resources bit, Material bit, Expense bit, ShowDetails bit

## ProjectCostAnalysisTemp  (rows in demo: 0)
Screens: Cost Analysis / تحليل تكلفة
Columns: ID int NOT NULL, CompanyID int, RptID int, Indicator varbinary, ProjectPortfolio varchar(250), ProjectID int, ProjectName varchar(250), Refrence varchar(250), RefrenceID int, CostCategory varchar(250), EstimatedCost decimal(18,6), ActualCost decimal(18,6), EstimatedQty decimal(18,6), ActualQty decimal(18,6), BudgetForAccomplishedWork decimal(18,6), ActualCostForAccomplishedWork decimal(18,6), CostVariance decimal(18,6), ScheduleVariance decimal(18,6), ForcastedBudget decimal(18,6), BudgetVariance decimal(18,6)
Links: RptID -> ProjectCostAnalysisRpt.ID

## ProjectCostTypes  (rows in demo: 0)
Screens: ProjectCostTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectDailyRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Daily Prerequisite / متطلبات يوميه للمشروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), EstimatedStartDate datetime, EstimatedEndDate datetime, Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr nvarchar(-1), ProjectPortfolios varchar(50), ProjectPortfoliosDescriptionEn varchar(-1), ProjectPortfoliosDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1)

## ProjectDailyTemp  (rows in demo: 0)
Screens: Project Daily / 
Columns: ID int NOT NULL, CompanyID int, RptID int, ProjectCategoryID varchar(50), ProjectCategoryDescriptionEn varchar(255), ProjectCategoryDescriptionAr nvarchar(500), ProjectID int, Code varchar(50), ProjectDescriptionEn varchar(255), ProjectDescriptionAr nvarchar(500), ProjectStatusID varchar(50), ProjectStatusDescriptionEn varchar(255), ProjectStatusDescriptionAr nvarchar(500), ProjectTypeID varchar(50), ProjectTypeDescriptionEn varchar(255), ProjectTypeDescriptionAr nvarchar(500), CustID int, CustDescriptionEn varchar(255), CustDescriptionAr nvarchar(500), EstimatedStartDate datetime, EstimatedEndDate datetime, SiteID int, SiteDescriptionEn varchar(255), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn varchar(255), StoreDescriptionAr nvarchar(500), ProjectAmount decimal(18,6)
Links: RptID -> ProjectDailyRpt.ID

## ProjectDeliverableStatus  (rows in demo: 3, SetupTableFlag)
Screens: Project Deliverable Status / حالات تسليم المشروع
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note varchar(-1)

## ProjectDeliverableTrans  (rows in demo: 0)
Screens: Project Deliverable Trans / حركات تسليم المشروع
Columns: ID int NOT NULL, CompanyID int, DeliverableID int, ProjectID int, ProjectTaskID int, DeliverableDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TaskStatusID varchar(50), AssignToResourceID int, Note nvarchar(1000)
Links: DeliverableID -> ProjectDeliverables.ID

## ProjectDeliverables  (rows in demo: 0)
Screens: Project Deliverables / التسليم
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DeliverableDate datetime, DeliverableStatusID varchar(50), ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(500)

## ProjectEstimationJournalStatus  (rows in demo: 4, SetupTableFlag)
Screens: Estimation Journal Status / حالات دفتر تقدير المشروع
Columns: ID varchar(20) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectEstimationJournalTrans  (rows in demo: 0)
Screens: Estimation Journal Trans / دفتر حركات التقدير
Columns: ID int NOT NULL, CompanyID int, EstimationJournalID int, ProjectID int, ProjectBOQID int, ProjectTaskID int, ProjectEstimationID int, ExpenseTypeID varchar(50), ProductID int, EstimatedDeliveryDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UOMID int, AvailableQty decimal(18,6), EstimatedQTY decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), EstimatedCostUnitAmount decimal(18,6), EstimatedCostTotalAmount decimal(18,6), EstimatedSalesUnitAmount decimal(18,6), EstimatedSalesTotalAmount decimal(18,6), ConsumedTotalAmount decimal(18,6), RemainingTotalAmount decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMReturnQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), Note nvarchar(1000)

## ProjectEstimationVsActualRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Estimation Vs Actual Prerequisite / متطلبات مقارنة التقدير بالفعلي
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Companies varchar(250), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), ProjectCostTypes varchar(250), ProjectCostTypesDescriptionEn nvarchar(-1), ProjectCostTypesDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), ProjectPortfolios varchar(250), ProjectPortfoliosDescriptionEn nvarchar(-1), ProjectPortfoliosDescriptionAr nvarchar(-1), Opening bit, ShowDetails bit

## ProjectEstimationVsActualTemp  (rows in demo: 0)
Screens: Estimation VS Actual / مقارنة التقدير بالفعلي
Columns: ID int NOT NULL, CompanyID int, RptID int, Indicator varbinary, CostTypeID varchar(100), CostTypeDescriptionEn nvarchar(500), CostTypeDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(250), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), ProjectPortfolioID int, ProjectPortfolioDescriptionEn nvarchar(500), ProjectPortfolioDescriptionAr nvarchar(500), ProductID int, ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ExpenseTypeID int, ExpenseTypeDescriptionEn nvarchar(500), ExpenseTypeDescriptionAr nvarchar(500), FAID int, FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), EmpID int, EmpDescriptionEn nvarchar(500), EmpDescriptionAr nvarchar(500), ProjectRoleID int, ProjectRoleDescriptionEn nvarchar(500), ProjectRoleDescriptionAr nvarchar(500), VendID int, VendDescriptionEn nvarchar(500), VendDescriptionAr nvarchar(500), LedgerAccountID int, LedgerAccountDescriptionEn nvarchar(500), LedgerAccountDescriptionAr nvarchar(500), EstimationQty decimal(18,6), TotalEstimationAmount decimal(18,6), OpeningQty decimal(18,6), TotalOpeningAmount decimal(18,6), ActualQty decimal(18,6), TotalActualAmount decimal(18,6), QtyDeviation decimal(18,6), TotalAmountDeviation decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceDescriptionEn nvarchar(500), ReferenceDescriptionAr nvarchar(500), ReferenceJournalID int, ReferenceJournalTransID int, ShowDetails bit
Links: RptID -> ProjectEstimationVsActualRpt.ID

## ProjectExpenseChangeOrderStatus  (rows in demo: 4, SetupTableFlag)
Screens: ProjectExpenseChangeOrderStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectExpenseChangeOrderTrans  (rows in demo: 0)
Screens: Project Expense Change Order Trans / حركات أمر تغيير مصروفات المشروع
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectBOQID int, ProjectTaskID int, CostCode varchar(50), ExpenseTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EstimatedQTY decimal(18,6), OriginalEstimatedQty decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), EstimatedCostUnitAmount decimal(18,6), EstimatedCostTotalAmount decimal(18,6), EstimatedSalesUnitAmount decimal(18,6), EstimatedSalesTotalAmount decimal(18,6), ConsumedTotalAmount decimal(18,6), RemainingTotalAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyEstimatedSalesUnitAmount decimal(18,6), MainCurrencyEstimatedSalesTotalAmount decimal(18,6), MainCurrencyRemainingTotalAmount decimal(18,6), MainCurrencyConsumedTotalAmount decimal(18,6), ProjectExpenseChangeOrderID int, ProjectExpenseID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## ProjectExpenseChangeOrders  (rows in demo: 0)
Screens: Expense Change Order / أمر تغيير مصروفات المشروع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProjectID int, WBSID int, ExpenseChangeOrderDate datetime, ExpenseChangeOrderStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)

## ProjectExpenseTrans  (rows in demo: 0)
Screens: Project Expense Trans old / 
Columns: ID int NOT NULL, CompanyID int, ProjectEstimationID int, Amount decimal(18,6), ByUser int, TransDate datetime, InvoiceID int, InvoicedDate datetime, ReferenceID int, Note nvarchar(1000)

## ProjectExpenses  (rows in demo: 0)
Screens: Expenses / المصاريف
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectBOQID int, ProjectTaskID int, CostCode varchar(50), ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EstimatedQty decimal(18,6), OriginalEstimatedQty decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), EstimatedCostUnitAmount decimal(18,6), EstimatedCostTotalAmount decimal(18,6), EstimatedSalesUnitAmount decimal(18,6), EstimatedSalesTotalAmount decimal(18,6), ConsumedTotalAmount decimal(18,6), RemainingTotalAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyEstimatedSalesUnitAmount decimal(18,6), MainCurrencyEstimatedSalesTotalAmount decimal(18,6), MainCurrencyConsumedTotalAmount decimal(18,6), MainCurrencyRemainingTotalAmount decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: ExpenseTypeID -> CashExpenseTypes.ID; ProjectBOQID -> ProjectBOQ.ID; ProjectID -> ProjectTable.ID; ProjectTaskID -> ProjectTasks.ID

## ProjectGenerateInvoiceStatus  (rows in demo: 3, SetupTableFlag)
Screens: Generate Invoice Status / حالة إنشاء الفواتير
Columns: ID varchar(20) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectGenerateInvoices  (rows in demo: 0)
Screens: Generate Invoices / إنشاء الفواتير
Columns: ID int NOT NULL, CompanyID int NOT NULL, Code varchar(50), GenerateInvoiceDate datetime, GenerateInvoiceStatusID varchar(50), TillDueDate datetime, ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CostNetTotal decimal(18,6), SalesNetTotal decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes varchar(500)

## ProjectGoalsRpt  (rows in demo: 0)
Screens: Project Goasl Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(255), FromDate datetime, ToDate datetime, ProjectTypeID varchar(50), ProjectID int, BOQID int, AssignedToResourceID int, CustID int

## ProjectGoalsTemp  (rows in demo: 0)
Screens: Project Goals / تقرير اهداف المشاريع
Columns: ID int NOT NULL, CompanyID int, RptID int, ProjectTypeID varchar(50), ProjectTypeName nvarchar(500), ProjectID int, ProjectName nvarchar(500), CustID int, CustomerName nvarchar(510), TaskID int, TaskDescriptionEn nvarchar(500), TaskDescriptionAr nvarchar(500), BOQID int, BOQDescriptionAr nvarchar(500), BOQDescriptionEn nvarchar(500), AssignedToResourceID int, AssignedToResourceNameAr nvarchar(500), AssignedToResourceNameEn nvarchar(500), EstimatedStart datetime, EstimatedEnd datetime, ActualStart datetime, ActualEnd datetime, StatusID varchar(50), DelayDays int, Note nvarchar(500), Indicator varbinary

## ProjectImportPlan  (rows in demo: 0)
Screens: Project Import Plan / 
Columns: ID int NOT NULL, ProjectID varchar(50), TaskID int, UniqueID int, TaskIndex int, TaskName nvarchar(500), Notes varchar(250), ResourceDesc varchar(250), Parent int, OutlineLevel int, StartDate datetime, FinishDate datetime, ActualStart datetime, ActualFinish datetime, Predecessors varchar(250), PercentComplete bit

## ProjectInitialTasks  (rows in demo: 0)
Screens: Initial Tasks / المهام الاولية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Seq int, ProjectID int, ProjectBOQID int, TaskTypeID nvarchar(100), ProjectTasksID int, TaskDescription varchar(255), ParentTaskID int, PlanID int, TaskStatusID varchar(50), PhaseTypeID int, AssignedToResourceID int, AssignedToAssetID int, AssignedToSubcontractID int, TaskPriorityID varchar(20), DependentTaskID int, EstimatedStart datetime, EstimatedFinish datetime, EstimatedDays decimal(18,2), EstimatedHours decimal(18,2), MilestoneTask bit, Deliverable bit, DeliverableNote varchar(500), ActualStart datetime, ActualFinish datetime, ActualDays decimal(18,2), ActualHours int, PercentageOfCompletion decimal(6,3), WorkingHoursJournalID int, DeliverableID int, ManagerNote varchar(1000), Note nvarchar(2000), CreatedUser int, CreatedDate datetime, LevelNumber varchar(255)

## ProjectInvoiceProposalRpt  (rows in demo: 0)
Screens: Invoice Proposal Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), TillDueDate datetime, ProjectTypes varchar(250), ProjectPortfolios varchar(250), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), PaymentSchedule bit, SLA bit, CreatedUser int, CreatedDate datetime

## ProjectInvoiceProposalTemp  (rows in demo: 0)
Screens: Invoice Proposal / اقتراح الفوترة
Columns: ID int NOT NULL, CompanyID int, RptID int, ProposalReferenceType varchar(50), ProjectID int, ProjectDescriptionEn nvarchar(-1), ProjectDescriptionAr nvarchar(-1), ProjectTypeID varchar(50), ProjectTypeDescriptionEn nvarchar(-1), ProjectTypeDescriptionAr nvarchar(-1), ProjectPortfolioID int, ProjectPortfolioDescriptionEn nvarchar(-1), ProjectPortfolioDescriptionAr nvarchar(-1), Date datetime, Amount decimal(18,6)

## ProjectInvoiceStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Invoice Status Prerequisite / متطلبات حالة فواتير المشروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), ProjectPortfolioID int, Projects varchar(250), ShowPendingOnly bit, ShowSLA bit

## ProjectInvoiceStatusTemp  (rows in demo: 0)
Screens: Invoice Status / حالة الفواتير
Columns: ID int NOT NULL, CompanyID int, RptID int, Indicator varbinary, ProjectPortfolioID int, ProjectID int, ProjectName varchar(250), Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ScheduledAmount decimal(18,6), InvoicedAmount decimal(18,6), PaidAmount decimal(18,6), ProjectTaskID int, DueDate datetime, Percentage decimal(18,6), ProjectInvoiceID int

## ProjectInvoiceTypes  (rows in demo: 2, SetupTableFlag)
Screens: ProjectInvoiceTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectInvoices  (rows in demo: 0)
Screens: Generate Invoice Transaction / حركات إنشاء الفواتير
Columns: ID int NOT NULL, CompanyID int, GenerateInvoiceID int, SelectFlag bit, ProjectID int, ProjectType varchar(50), DependentTaskID int, PaymentScheduleID int, Percentage decimal(18,6), CostAmount decimal(18,6), SalesAmount decimal(18,6), LedgerVoucherID varchar(50), Notes varchar(500), ReferenceType varchar(50), ReferenceTableRecordID int, ReferenceTableName varchar(250)
Links: GenerateInvoiceID -> ProjectGenerateInvoices.ID

## ProjectIssues  (rows in demo: 0)
Screens: Issues / المشاكل
Columns: ID int NOT NULL, CompanyID int, ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedBy int, CreatedDate datetime
Links: ProjectID -> ProjectTable.ID

## ProjectLessons  (rows in demo: 0)
Screens: Lessons / الدروس
Columns: ID int NOT NULL, CompanyID int, ProjectID int, Problem bit, Success bit, DescriptionEn varchar(500), DescriptionAr nvarchar(500), Impact varchar(500), Recommendation varchar(500), Note varchar(-1)
Links: ProjectID -> ProjectTable.ID

## ProjectMRP  (rows in demo: 0)
Screens: Project MRP / طلب المواد
Columns: ID int NOT NULL, CompanyID int, ProjectPortfolioID int, ProjectID int, BOQID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StatusID varchar(20), UpToDate datetime, CreateMTR bit, FromStoreID int, ToStoreID int, CreateRFQ bit, Vendors varchar(255), CreateDirectPO bit, VendID int, Note nvarchar(1000), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## ProjectMRPStatus  (rows in demo: 4, SetupTableFlag)
Screens: MRP Status / حالات طلب المواد
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectMRPTrans  (rows in demo: 0)
Screens: MRP Trans / حركات طلب المواد
Columns: ID int NOT NULL, CompanyID int, ProjectMRPID int, SelectFlag bit, ProductID int, ProductName nvarchar(500), RequiredDate datetime, UOMID int, RequiredQty decimal(18,6), QtyOnHand decimal(18,6), QtyDifference decimal(18,6), ProjectPortfolioID int, ProjectID int, BOQID int, ProjectEstimationID int, Note nvarchar(1000)

## ProjectMaterialJournalReturnStatus  (rows in demo: 6, SetupTableFlag)
Screens: Material Journal Return Status / حالات دفتر ارجاع المواد
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectMaterialJournalReturnTrans  (rows in demo: 0)
Screens: Material Journal Return Trans / حركات دفتر ارجاع المواد
Columns: ID int NOT NULL, CompanyID int, ProjectID int, MaterialJournalReturnID int, MaterialJournalID int, MaterialJournalTransID int, ProductID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), OriginalQty decimal(18,6), ReturnedQty decimal(18,6), RemainingQty decimal(18,6), MaterialQty decimal(18,6), Qty decimal(18,6), UOMID int, Amount decimal(18,6), NetTotal decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), Note nvarchar(1000)
Links: ProductID -> InvProducts.ID; MaterialJournalReturnID -> ProjectMaterialJournalReturns.ID; MaterialJournalID -> ProjectMaterialJournals.ID; MaterialJournalTransID -> ProjectMaterialJournalTrans.ID; ProjectID -> ProjectTable.ID

## ProjectMaterialJournalReturns  (rows in demo: 0)
Screens: Material Journal Returns / دفتر ارجاع المواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), MaterialJournalReturnDate datetime, MaterialJournalReturnStatusID varchar(50), MaterialJournalID int, ProjectID int, WBSID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, StoreID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), NetTotal decimal(18,6), ApproveOverBudget bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: MaterialJournalReturnStatusID -> ProjectMaterialJournalReturnStatus.ID; MaterialJournalID -> ProjectMaterialJournals.ID; ProjectID -> ProjectTable.ID

## ProjectMaterialJournalStatus  (rows in demo: 6, SetupTableFlag)
Screens: Material Journal Status / حالات دفتر المواد
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectMaterialJournalTrans  (rows in demo: 0)
Screens: Project Material Trans / حركات مواد المشروع
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectMaterialID int, EstimationID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), AvailableQty decimal(18,6), EstimatedQTY decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), ReturnedQty decimal(18,6), UOMID int, CostAmount decimal(18,6), CostTotalAmount decimal(18,6), SalesAmount decimal(18,6), SalesTotalAmount decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMReturnQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), DelivaryAddress nvarchar(500), RevenueRecognitionID int, InvoiceID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500)
Links: ProjectMaterialID -> ProjectMaterialJournals.ID

## ProjectMaterialJournals  (rows in demo: 0)
Screens: Material Journal / دفتر المواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VoucherDate datetime, JournalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProjectID int, WBSID int, ProjectTaskID int, SiteID int, StoreID int, TotalCostAmount decimal(18,6), TotalSalesAmount decimal(18,6), TotalReturnCostAmount decimal(18,6), TotalReturnSalesAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), LedgerVoucherID varchar(50), ApproveOverBudget bit, MaterialRequisitionID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: JournalStatusID -> ProjectMaterialJournalStatus.ID; ProjectID -> ProjectTable.ID; ProjectTaskID -> ProjectTasks.ID

## ProjectParameter  (rows in demo: 1, SetupTableFlag)
Screens: Project Parameter / متغيرات المشروع
Columns: ID int NOT NULL, CompanyID int, ProjectSeqID int, ProjectMaterialReturnJN int, ProjectMaterialJN int, ProjectHourlyJN int, ProjectExpensesJN int, ProjectInvoiceJN int, ProjectClosingJN int, ProjectClosingSeq int, ProjectRevenueRecogJN int, ProjectMaterialJournalSeqID int, WorkingHoursJournalSeqID int, GeneratInvoicesSeqID int, ProjectResourceChangeOrderSeqID int, ProjectPlanSeqID int, ProjectBOQChangeOrderSeqID int, ProjectEstimateJournalSeqID int, ProjectMaterialJournalReturnSeqID int, ProjectRevenueRecognitionSeq int, ProjectDeliverableSeqID int, projectSbcontractSeqID int, ProjectInvoiceByPaymentSchedule int, ProjectAssetChangeOrderSeqID int, ProjectProductChangeOrderSeqID int, ProjectSubcontractChangeOrderSeqID int, ProjectExpenseChangeOrderSeqID int

## ProjectPaymentSchedule  (rows in demo: 0)
Screens: Payments Schedule / جدولة الدفعات
Columns: ID int NOT NULL, CompanyID int, Seq int, PaymentStatus varchar(50), ProjectID int, ProjectTaskID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerPeriodYear varchar(50), InvoicedDate datetime, DueDate datetime, Percentage decimal(18,6), ScheduledAmount decimal(18,6), ScheduledAmountAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), ScheduledMainCurrencyAmount decimal(18,6), ScheduledMainCurrencyAmountAfterTax decimal(18,6), TaxAmount decimal(18,6), InvoiceCode varchar(50), InvoicedAmount decimal(18,6), TaxCodeID int, ProjectInvoiceID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: ProjectID -> ProjectTable.ID; ProjectTaskID -> ProjectTasks.ID

## ProjectPaymentScheduleDetails  (rows in demo: 0)
Screens: Project Payment Schedule Details / 
Columns: ID int NOT NULL, CompanyID int, ProjectID int, PaymentScheduleID int, BoqID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), Qty decimal(18,6), TotalAmount decimal(18,6)
Links: PaymentScheduleID -> ProjectPaymentSchedule.ID; ProjectID -> ProjectTable.ID

## ProjectPaymentStatus  (rows in demo: 5, SetupTableFlag)
Screens: Project Payment Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## ProjectPhaseTypes  (rows in demo: 6, SetupTableFlag)
Screens: Phases Types / انواع مراحل المشروع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectPlanStatus  (rows in demo: 4, SetupTableFlag)
Screens: Project Plan Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note varchar(-1)

## ProjectPlanStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Plan Status Prerequisite / متطلبات حالات خطة المشروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), ProjectCode varchar(50), ProjectCategoryID varchar(50), ShowBaseLineRecords bit

## ProjectPlanStatusTemp  (rows in demo: 0)
Screens: Project Plan Status / 
Columns: ID int NOT NULL, CompanyID int, RptID int, LevelNumber int, ProjectID int, ProjectTaskID int, PlanID int, Seq int, PhaseTypeID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AssignedToResourceID int, AssignedToResourceDescriptionEn varchar(250), AssignedToResourceDescriptionAr varchar(250), EstimatedStart datetime, EstimatedFinish datetime, EstimatedHours int, Baseline int, BaselineNote nvarchar(500), ProjectName varchar(255), PhaseTypeDescription varchar(255)
Links: PhaseTypeID -> ProjectPhaseTypes.ID; RptID -> ProjectPlanStatusRpt.ID

## ProjectPlanTemplate  (rows in demo: 0)
Screens: Project Plan Template / قوالب خطة المشروع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Active bit, Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## ProjectPlanTemplateStatus  (rows in demo: 2, SetupTableFlag)
Screens: Project Plan Template Status / حالة قالب خطة المشروع
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note varchar(255)

## ProjectPlanTrans  (rows in demo: 0)
Screens: Project Resource Calendar / تقويم موارد المشروع; Plan Journal Trans / حركات قيد خطه المشروع
Columns: ID int NOT NULL, CompanyID int, Seq int, ProjectID int, PlanID int, TaskID int, TaskTypeID varchar(50), ParentTaskID int, TaskStatusID varchar(50), PhaseTypeID int, AssignedToResourceID int, AssignedToAssetID int, AssignedToSubcontractID int, TaskPriorityID varchar(50), DependentTaskID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), EstimatedStart datetime, EstimatedFinish datetime, EstimatedHours decimal(18,2), MilestoneTask bit, Deliverable bit, ActualStart datetime, ActualFinish datetime, ActualHours int, CreatedUser int, CreatedDate datetime, Note nvarchar(3000), Changed bit, BaselineNote varchar(255), LevelNumber varchar(255)
Links: PhaseTypeID -> ProjectPhaseTypes.ID

## ProjectPlanTransStatus  (rows in demo: 11, SetupTableFlag)
Screens: Project Plan Trans Status / حالات حركات خطة العمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## ProjectPlanTransTemplate  (rows in demo: 0)
Screens: Project Plan Template Transaction / 
Columns: ID int NOT NULL, CompanyID int, PlanID int, ProjectID int, TaskStatusID varchar(50), PhaseTypeID int, AssignedToResourceID int, TaskPriorityID varchar(20), DependentTaskID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), EstimatedStart datetime, EstimatedFinish datetime, EstimatedHours decimal(18,2), MilestoneTask bit, Deliverable bit, ActualStart datetime, ActualFinish datetime, ActualHours int, PercentageOfCompletion decimal(6,3), CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: PhaseTypeID -> ProjectPhaseTypes.ID

## ProjectPlans  (rows in demo: 0)
Screens: Project Plan / خطة المشروع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProjectPlanDate datetime, ProjectPlanStatusID varchar(50), ProjectID int, PlanTemplateID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: ProjectID -> ProjectTable.ID

## ProjectPortfolios  (rows in demo: 6, SetupTableFlag)
Screens: Portfolio / المحفظة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), PostingTypeID varchar(50), Note nvarchar(1000)

## ProjectPostingTypes  (rows in demo: 2, SetupTableFlag)
Screens: Project Posting Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note varchar(-1)

## ProjectProductChangeOrder  (rows in demo: 0)
Screens: Product Change Order / أمر تغيير المواد
Columns: ID int NOT NULL, CompanyID int, ProjectID int, WBSID int, Code varchar(50), ProductChangeOrderDate datetime, ProductChangeOrderStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, StoreID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: ProjectID -> ProjectTable.ID

## ProjectProductChangeOrderStatus  (rows in demo: 5, SetupTableFlag)
Screens: ProjectProductChangeOrderStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectProductChangeOrderTrans  (rows in demo: 0)
Screens: Project Product Change Order Trans / حركات أمر تغيير المواد
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectBOQID int, ProjectTaskID int, ProductID int, CostCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EstimatedDeliveryDate datetime, UOMID int, AvailableQty decimal(18,6), EstimatedQty decimal(18,6), OriginalEstimatedQty decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), EstimatedCostUnitAmount decimal(18,6), EstimatedCostTotalAmount decimal(18,6), EstimatedSalesUnitAmount decimal(18,6), EstimatedSalesTotalAmount decimal(18,6), ConsumedTotalAmount decimal(18,6), RemainingTotalAmount decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMReturnQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyEstimatedSalesUnitAmount decimal(18,6), MainCurrencyEstimatedSalesTotalAmount decimal(18,6), MainCurrencyConsumedTotalAmount decimal(18,6), MainCurrencyRemainingTotalAmount decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, ProjectProductID int, ProjectProductChangeOrderID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; ProjectProductChangeOrderID -> ProjectProductChangeOrder.ID; ProjectID -> ProjectTable.ID

## ProjectProducts  (rows in demo: 0, MasterTableFlag)
Screens: Products / المواد
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectBOQID int, ProjectTaskID int, ProductID int, CostCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EstimatedDeliveryDate datetime, UOMID int, AvailableQty decimal(18,6), EstimatedQty decimal(18,6), OriginalEstimatedQty decimal(18,6), ConsumedQty decimal(18,6), RemainingQty decimal(18,6), EstimatedCostUnitAmount decimal(18,6), EstimatedCostTotalAmount decimal(18,6), EstimatedSalesUnitAmount decimal(18,6), EstimatedSalesTotalAmount decimal(18,6), ConsumedTotalAmount decimal(18,6), RemainingTotalAmount decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMReturnQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyEstimatedSalesUnitAmount decimal(18,6), MainCurrencyEstimatedSalesTotalAmount decimal(18,6), MainCurrencyConsumedTotalAmount decimal(18,6), MainCurrencyRemainingTotalAmount decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: ProductID -> InvProducts.ID; ProjectBOQID -> ProjectBOQ.ID; ProjectID -> ProjectTable.ID; ProjectTaskID -> ProjectTasks.ID

## ProjectReleaseModules  (rows in demo: 0)
Screens: Release Product Modules / وحدات منتجات الإصدار
Columns: ID int NOT NULL, CompanyID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(3000)

## ProjectReleaseProducts  (rows in demo: 0)
Screens: Release Products / منتجات الإصدار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), EstimatedStartDate datetime, EstimatedEndDate datetime, ReleaseProductStatusID varchar(50), Note nvarchar(3000)

## ProjectReleaseStatus  (rows in demo: 7, SetupTableFlag)
Screens: Release Status / حاله الإصدار
Columns: ID varchar(15) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectReleaseVersions  (rows in demo: 0)
Screens: Release Product Versions / اصدار منتجات الإصدار
Columns: ID int NOT NULL, CompanyID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), EstimatedStartDate datetime, EstimatedEndDate datetime, VersionStatusID varchar(50), Note nvarchar(500), ProductVersionID varchar(255)

## ProjectResourceChangeOrder  (rows in demo: 0)
Screens: Resource Change Order / أمر تغيير الموارد
Columns: ID int NOT NULL, CompanyID int, ProjectID int, WBSID int, Code varchar(50), ResourceChangeOrderDate datetime, ResourceChangeOrderStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)

## ProjectResourceChangeOrderStatus  (rows in demo: 4, SetupTableFlag)
Screens: Project Resource change order Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectResourceChangeOrderTrans  (rows in demo: 0)
Screens: Project Resource Change Order Trans / حركات أمر تغيير الموارد
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectResourceChangeOrderID int, ProjectResourceID int, ResourceActive bit, ResourceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProjectRoleID int, ProjectManagerFlag bit, StartDate date, EndDate date, HourlySalesPrice decimal(18,6), HourlyCost decimal(18,6), TotalEstimatedHours int, CurrencyID varchar(4), InPlaceOf int, CreatedUser int, CreatedDate datetime, Note nvarchar(3000)

## ProjectResourceTimesheetEntry  (rows in demo: 0)
Screens: Resource Timesheet Entry / ادخال الجدول الزمني للموارد
Columns: ID int NOT NULL, CompanyID int, TimesheetStatusID varchar(50), FromDate datetime, ToDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(100), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: TimesheetStatusID -> ProjectTimesheetStatus.ID

## ProjectResourceTimesheetEntryTrans  (rows in demo: 0)
Screens: Resource Timesheet Entry Trans / 
Columns: ID int NOT NULL, CompanyID int, ResourceTimesheetEntryID int, ProjectID int, JobRoleID int, ProjectResourceID int, ProjectTaskID int, FromDate datetime, ToDate datetime, WorkedHours decimal(18,2), WorkedMinutes decimal(18,2), WorkingHoursJournalID int
Links: JobRoleID -> HrJobRoles.ID; ProjectResourceID -> ProjectResources.ID; ResourceTimesheetEntryID -> ProjectResourceTimesheetEntry.ID; ProjectID -> ProjectTable.ID; ProjectTaskID -> ProjectTasks.ID

## ProjectResourceUtiliazitonRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Resource Utilization Prerequisite / متطلبات استهلاك موارد المشروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, JobRoleID varchar(250), ResourceID varchar(250)

## ProjectResourceUtiliazitonTemp  (rows in demo: 0)
Screens: Resources Utilization / استهلاك موارد
Columns: ID int NOT NULL, CompanyID int, RptID int, ResourceTypeID varchar(50), ResourceName varchar(250), FromDate datetime, ToDate datetime, CalendarHours decimal(18,2), AssignedTasksHours decimal(18,2), EstimatedPercentage decimal(18,6), ActualHours decimal(18,2), ActualPercentage decimal(18,6), ResourceID int
Links: RptID -> ProjectResourceUtiliazitonRpt.ID

## ProjectResources  (rows in demo: 0)
Screens: Resources / الموارد
Columns: ID int NOT NULL, CompanyID int, ProjectID int, Active bit, ProjectRoleID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProjectManager bit, StartDate date, EndDate date, TotalResourceCount int, HourlyCost decimal(18,6), HourlySalesPrice decimal(18,6), TotalEstimatedHours decimal(18,2), TotalActualHours decimal(18,2), RemainingHours decimal(18,2), EstimatedCostTotalAmount decimal(18,6), EstimatedSalesTotalAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyEstimatedCostTotalAmount decimal(18,6), MainCurrencyEstimatedSalesTotalAmount decimal(18,6), InPlaceOf int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: EmpID -> HrEmpTable.ID; ProjectID -> ProjectTable.ID

## ProjectResourcesEvaluationRpt  (rows in demo: 0)
Screens: Project Resources Evaluation Rpt / ; Project Resources Evaluation Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ResourceID int, CreatedUser int, CreatedDate datetime

## ProjectResourcesEvaluationTemp  (rows in demo: 0)
Screens: Project Resources Evaluation Temp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, ProjectID int, DescriptionEn varchar(250), TotalEstimatedTasks decimal(18,6), EstimatedCompletedTasks decimal(18,6), EstimatedInprocessTasks decimal(18,6), EstimatedAssignedTasks decimal(18,6), TotalRemainingTasks decimal(18,6), ActualWorkTasks decimal(18,6), PercentageOfCompletion int, TotalPercentageOfWeight int, PercentageOfSuccess int, Indicator varbinary, CostPerHour decimal(18,6), ProjectCost decimal(18,6), LossCost decimal(18,6), DelayedTasks decimal(18,6), AggressiveSuccessPercentage int, LossCostOfDelayed decimal(18,6)

## ProjectResourcesEvaluationTempDetails  (rows in demo: 0)
Screens: Project Resources Evaluation Temp Details / 
Columns: ID int NOT NULL, CompanyID int, TaskID int, DescriptionEn varchar(250), EstimatedHours decimal(18,6), PercentageOfCompletion int, TotalPercentageOfWeight int, ProjectResourcesEvaluationTempID int, RptID int

## ProjectResourcesUtilizationRtp  (rows in demo: 0, MasterTableFlag)
Screens: Project Resources Utilization  Prerequisite / متطلبات استهلاك موارد المشروع
Columns: ID int NOT NULL, CompanyID int, ResourcesCategory int, Resources varchar(250), From date, To date

## ProjectRevenuRecognationStatus  (rows in demo: 3, SetupTableFlag)
Screens: Revenu Recognation Status / حالات الاعتراف بالايرادات
Columns: ID varchar(20) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectRevenueRecognition  (rows in demo: 0)
Screens: Revenue Recognition / التعرف على الايرادات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RevenueReconitionDate datetime, RecognitionStatusID varchar(50), ProjectID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), CostNetTotal decimal(18,6), SalesNetTotal decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, LedgerVoucherID varchar(50), Note varchar(-1)

## ProjectRevenueRecognitionProjects  (rows in demo: 0)
Screens: Project Revenue Recognition Projects / 
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectTypeID varchar(50), CostTotalAmount decimal(18,6), SalesTotalAmount decimal(18,6), CurrencyID varchar(4), RevenueRecognitionID int, LedgerVoucherID varchar(255)

## ProjectRevenueRecognitionTrans  (rows in demo: 0)
Screens: Project Revenue Recognition Trans / حركات التعرف على إيرادات المشروع
Columns: ID int NOT NULL, CompanyID int, SelectFlag bit, ProjectID int, ProjectType varchar(50), ReferenceType varchar(50), ReferenceName varchar(250), DescriptionEn varchar(250), DescriptionAr nvarchar(500), Qty decimal(18,6), CostAmount decimal(18,6), CostTotalAmount decimal(18,6), SalesAmount decimal(18,6), SalesTotalAmount decimal(18,6), CurrencyID varchar(4), Notes varchar(1500), LedgerVoucherID varchar(255), RevenueRecognitionID int, ReferenceID int
Links: RevenueRecognitionID -> ProjectRevenueRecognition.ID

## ProjectRisks  (rows in demo: 0)
Screens: Risks / المخاطر
Columns: ID int NOT NULL, CompanyID int, ProjectID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedBy int, CreatedDate datetime
Links: ProjectID -> ProjectTable.ID

## ProjectRoles  (rows in demo: 4, SetupTableFlag)
Screens: Project Roles / أدوار المشروع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), HourlyCostPrice decimal(18,6), HourlySalesPrice decimal(18,6), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## ProjectSLA  (rows in demo: 0)
Screens: Project SLA / عقود الصيانة
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectSLATypeID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SLAInvoiceStatusID varchar(50), SLAStatusID varchar(50), StartDate datetime, EndDate datetime, InvoicedDate datetime, InvoiceCode varchar(50), ScheduledAmount decimal(18,6), CurrencyID varchar(4), TaxCodeID int, TaxAmount decimal(18,6), ScheduledAmountAfterTax decimal(18,6), ScheduledMainCurrencyAmount decimal(18,6), ScheduledMainCurrencyAmountAfterTax decimal(18,6), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, ReferenceRecordID varchar(255), Note nvarchar(1000)

## ProjectSLAInvoiceStatus  (rows in demo: 5, SetupTableFlag)
Screens: Project SLA Invoice Status / 
Columns: ID varchar(15) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## ProjectSLAStatus  (rows in demo: 4, SetupTableFlag)
Screens: SLA Status / حالات عقود الصيانة
Columns: ID varchar(15) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## ProjectSLATypes  (rows in demo: 0, MasterTableFlag)
Screens: SLA Types / انواع عقود الصيانة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, InvoiceSeqID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## ProjectStakeHolderTypes  (rows in demo: 3, SetupTableFlag)
Screens: StakeHolder Types / انواع اصحاب المصلحة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## ProjectStakeHolders  (rows in demo: 0)
Screens: Stakeholders / أصحاب المصلحة
Columns: ID int NOT NULL, CompanyID int, ProjectID int, StakeHolderTypeID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), PositionID int, Mobile varchar(50), Email varchar(250), Note nvarchar(500)
Links: StakeHolderTypeID -> ProjectStakeHolderTypes.ID; ProjectID -> ProjectTable.ID

## ProjectStatus  (rows in demo: 7, SetupTableFlag)
Screens: Project Status / حالة المشروع
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Status Prerequisite / متطلبات حالة المشروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), ProjectTypeID varchar(50), ProjectPortfolioID int, ProjectID int

## ProjectStatusTemp  (rows in demo: 0)
Screens: Project Status / حالة المشروع
Columns: ID int NOT NULL, CompanyID int, RptID int, ProjectNumber varchar(50), CustomerName nvarchar(510), DescriptionEn varchar(255), ProjectStatusID varchar(50), ProjectManger int, EstimatedAmount decimal(18,6), ActualCost decimal(18,6), SalesAmount decimal(18,6), PaiedAmount decimal(18,6), RevenuerecognizedAmount decimal(18,6), InvoicedAmount decimal(18,6), Complition% decimal(6,3), EstimatedEndDate datetime, ProgressToPlanIndicator nchar(20), RiskIndicator nchar(20), FinanceIndicator nchar(20), Note nvarchar(3000)
Links: RptID -> ProjectStatusRpt.ID

## ProjectSubcontractChangeOrder  (rows in demo: 0)
Screens: Subcontract Change Order / أمر تغيير موردين الباطن
Columns: ID int NOT NULL, CompanyID int, ProjectID int, Code varchar(50), SubcontractChangeOrderDate datetime, SubcontractChangeOrderStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), WBSID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)

## ProjectSubcontractChangeOrderStatus  (rows in demo: 4, SetupTableFlag)
Screens: ProjectSubcontractChangeOrderStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectSubcontractChangeOrderTrans  (rows in demo: 0)
Screens: Project Subcontract Change Order Trans / حركات أمر تغيير العقد الباطن للمشروع
Columns: ID int NOT NULL, CompanyID int, ProjectID int, Active bit, VendID int, CostsheetSubcontractID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, ContractAmount decimal(18,6), CurrencyID varchar(4), HourlyCostAmount decimal(18,6), TotalEstimatedHours decimal(18,2), TotalActualHours decimal(18,2), RemainingHours decimal(18,2), SubcontractID int, SubcontractChangeOrderID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## ProjectSubcontractDeliveries  (rows in demo: 0)
Screens: Subcontract Deliveries / تسليم عقود الفرعيه
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProjectID int, ProjectSubcontractID int, ProjectSubcontractTermID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DeliveryStatusID varchar(50), DeliveryDate datetime, Amount decimal(18,6), LedgerVoucherID varchar(50), Note nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## ProjectSubcontractDeliveryStatus  (rows in demo: 4, SetupTableFlag)
Screens: Subcontract Delivery Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## ProjectSubcontractTerms  (rows in demo: 0)
Screens: Subcontract Terms / شروط العقد الفرعي
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectSubcontractID int, DeliveryStatusID varchar(50), Seq int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DeliveryDate datetime, ProjectTaskID int, Amount decimal(18,6), DeliveryID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## ProjectSubcontracts  (rows in demo: 0, MasterTableFlag)
Columns: ID int NOT NULL, CompanyID int, ProjectID int, Active bit, VendID int, CostsheetSubcontractID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, ContractAmount decimal(18,6), CurrencyID varchar(4), HourlyCostAmount decimal(18,6), TotalEstimatedHours decimal(18,2), TotalActualHours decimal(18,2), RemainingHours decimal(18,2), Note nvarchar(500), CreatedUser int, CreatedDate datetime
Links: ProjectID -> ProjectTable.ID; VendID -> VendTable.ID

## ProjectTable  (rows in demo: 0)
Screens: Projects / المشاريع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProjectStatusID varchar(50), PostingTypeID varchar(50), ProjectTypeID varchar(50), OrgID int, ProjectPortfolioID int, ParentProjectID int, CostsheetID int, CustID int, EstimatedStartDate datetime, EstimatedEndDate datetime, ActualStartDate datetime, ActualEndDate datetime, ProjectAmount decimal(18,6), InvoiceEvery int, InvoiceTypeID varchar(50), PeriodTypeID varchar(50), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyProjectAmount decimal(18,6), LastInvoiceDate datetime, SiteID int, StoreID int, ReceiptMethodID int, BankNameID int, ResourceControlFlag bit, MaterialControlFlag bit, ReleaseProductID int, PropertyID int, SalesQuotationID int, CreatedUser int, CreatedDate datetime, ProjectLogo varbinary, Note nvarchar(-1), CustomerApplicationID varchar(255), ProjectBriefDescription nvarchar(-1), AllowParticipantsInterview bit
Links: ProjectStatusID -> ProjectStatus.ID; ProjectTypeID -> ProjectTypes.ID

## ProjectTaskCheckLists  (rows in demo: 0)
Screens: Project Task Check Lists / 
Columns: ID int NOT NULL, CompanyID int, Completed bit, ProjectTaskID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), CompletionPercentage int, CompletionDate datetime, CreatedDate datetime, Note nvarchar(1000)
Links: ProjectTaskID -> ProjectTasks.ID

## ProjectTaskDetails  (rows in demo: 0)
Screens: Project Timesheet Details / تفاصيل الجدول الزمني للمشروع
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectTaskID int, FromDate datetime, ToDate datetime, WorkedHours decimal(18,2), WorkedMinutes decimal(18,2), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## ProjectTaskStatus  (rows in demo: 8, SetupTableFlag)
Screens: Project Task Status / حاله مهام المشروع
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectTaskType  (rows in demo: 2, SetupTableFlag)
Screens: Task Type / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## ProjectTasks  (rows in demo: 0)
Screens: User Tasks / مهام المستخدم; Project Tasks / مهام المشروع
Columns: ID int NOT NULL, CompanyID int, Seq int, ProjectID int, ProjectBOQID int, TaskTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ParentTaskID int, PlanID int, TaskStatusID varchar(50), PhaseTypeID int, AssignedToResourceID int, AssignedToAssetID int, AssignedToSubcontractID int, TaskPriorityID varchar(20), DependentTaskID int, EstimatedStart datetime, EstimatedFinish datetime, EstimatedDays decimal(18,2), EstimatedHours decimal(18,2), MilestoneTask bit, Deliverable bit, DeliverableNote varchar(500), ActualStart datetime, ActualFinish datetime, ActualDays decimal(18,2), ActualHours decimal(18,2), PercentageOfCompletion decimal(6,3), WorkingHoursJournalID int, DeliverableID int, TaskDescription varchar(255), AcceptResourceConflict bit, ConflictNote varchar(255), LevelNumber varchar(255), ManagerNote varchar(1000), ProjectTicketID int, CreatedUser int, CreatedDate datetime, Note nvarchar(2000)
Links: ProjectBOQID -> ProjectBOQ.ID; PhaseTypeID -> ProjectPhaseTypes.ID; ProjectID -> ProjectTable.ID; TaskStatusID -> ProjectTaskStatus.ID; TaskTypeID -> ProjectTaskType.ID

## ProjectTasksAnalysisRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Tasks Analysis Prerequisites / متطلبات تحليل مهام المشروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), ProjectPortfolioID int, ProjectID int

## ProjectTasksAnalysisTemp  (rows in demo: 0)
Screens: Tasks Analysis / تحليل مهام المشروع
Columns: ID int NOT NULL, CompanyID int, RptID int, Indicator varbinary, ProjectPortfolio varchar(250), ProjectName varchar(250), TaskName varchar(250), ResourcesName varchar(250), EstimatedHours int, ActualHours int, CompletedPercentage decimal(6,3), Deviation int, ForcastedEstimation int, OverHour int, OverPercentage decimal(18,6), ProjectID int, TaskID int, ProjectPortfolioID int, ResourcesID int
Links: RptID -> ProjectTasksAnalysisRpt.ID

## ProjectTicketCompletedStatus  (rows in demo: 0)
Screens: Project Ticket Completed Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectTicketLogTypes  (rows in demo: 0)
Screens: ProjectTicketLogTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(1000), DescriptionAr nvarchar(2000)

## ProjectTicketLogs  (rows in demo: 0)
Screens: Project Ticket Logs / 
Columns: ID int NOT NULL, CompanyID int, TicketID int, LogTypeID varchar(50), LogNote nvarchar(-1), LogDate datetime, CreatedUser int, CreatedDate datetime

## ProjectTicketStatus  (rows in demo: 0)
Screens: Project Ticket Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## ProjectTicketTypes  (rows in demo: 0, MasterTableFlag)
Screens: Ticket Types / انواع التذاكر
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), AssignedToUserID int, AllowManuallyAssign bit, Note varchar(-1)

## ProjectTickets  (rows in demo: 0)
Screens: Project Tickets / 
Columns: ID int NOT NULL, CompanyID int, ProjectID int, ProjectBOQID int, ProjectTicketTypeID int, DescriptionEn varchar(-1), DescriptionAr nvarchar(-1), TicketStatusID varchar(50), CompletedStatusID varchar(50), TicketSourceID varchar(50), TicketPriorityID varchar(20), AssignedToResourceID int, TicketNote nvarchar(-1), DueDate datetime, EstimatedHours decimal(18,6), ReopenNote nvarchar(-1), SupportTeamNote nvarchar(-1), ActualHours decimal(18,6), ActualDate datetime, CreatedUser int, CreatedDate datetime

## ProjectTicketsStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Project Tickets Status Prerequisite / متطلبات حالة تذاكر المشروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Projects varchar(250), ProjectSLATypeID int, FromDate datetime, ToDate datetime

## ProjectTicketsStatusTemp  (rows in demo: 0)
Screens: Tickets Status / حالات التذاكر
Columns: ID int NOT NULL, CompanyID int, RptID int, FromDate datetime, ToDate datetime, ProjectID int, ProjectSLATypeID int, ProjectSLATypeDescriptionEn varchar(50), ProjectSLAID int, DescriptionEn varchar(255), DescriptionAr varchar(255), TicketStatusID varchar(50), DueDate datetime, EstimatedHours decimal(18,0), ActualHours decimal(18,0), ActualDate datetime

## ProjectTimeSheetStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Time Sheet Status Prerequisite / متطلبات حالة الجدول الزمني
Columns: ID int NOT NULL, CompanyID int, Employee int, FromDate datetime, ToDate datetime, CreatedUser int

## ProjectTimeSheetStatusTemp  (rows in demo: 0)
Screens: TimeSheet Status / حالة الجدول الزمني
Columns: ID int NOT NULL, CompanyID int, RptID int, DescriptionEn varchar(255), EmpID int, TransDate datetime, ActivityHours decimal(18,0), TaskHours decimal(18,0), TicketHours decimal(18,0), TotalWorkedHours decimal(18,0), ActualAttendance decimal(18,0), CalendarAttendance decimal(18,0), HoursDifference decimal(18,0), Indicator varbinary
Links: RptID -> ProjectTimeSheetStatusRpt.ID

## ProjectTimesheetStatus  (rows in demo: 4, SetupTableFlag)
Screens: Project Timesheet Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectTransTypes  (rows in demo: 3, SetupTableFlag)
Screens: Project Trans Types / انواع حركات المشروع
Columns: ID varchar(20) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## ProjectTypePosting  (rows in demo: 5, SetupTableFlag)
Screens: Project Type Posting Profile / ملف ترحيل حسب نوع المشروع
Columns: ID int NOT NULL, CompanyID int, ProjectTypeID varchar(250), ProjectPortfolioID int, ProjectID int, WIPAccountResources int, WIPOffsetResources int, WIPAccountMaterial int, WIPAccountExpenses int, WIPAccountAssets int, WIPOffsetAssets int, WIPAccountSubcontracts int, SalesAccountID int, ProjectCostLedger int, ContraAccount int, Note nvarchar(510), CreatedUser int, CreatedDate datetime

## ProjectTypes  (rows in demo: 5, SetupTableFlag)
Screens: Project Types / انواع المشروع
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectWorkingHourAssetTrans  (rows in demo: 0)
Screens: Project Working Hour Asset Trans / 
Columns: ID int NOT NULL, CompanyID int, ProjectWorkingHourID int, ProjectID int, ProjectAssetID int, AssetTimesheetEntryTransID int, ProjectTaskID int, FAID int, FromDate datetime, ToDate datetime, WorkHours decimal(18,2), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CostPerHour decimal(18,6), TotalCost decimal(18,6), SalePerHour decimal(18,6), TotalSales decimal(18,6), MainCurrencyTotalCost decimal(18,6), MainCurrencyTotalSales decimal(18,6), TimeSheet bit, RevenueRecognitionID int, InvoiceID int, Note nvarchar(500)

## ProjectWorkingHours  (rows in demo: 0)
Screens: Working Hours Journal / دفتر ساعات عمل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), JournalStatusID varchar(20), ProjectID int, WBSID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), VoucherDate datetime, TimesheetDate datetime, TotalHours decimal(18,6), TotalCost decimal(18,6), TotalSales decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyTotalCost decimal(18,6), MainCurrencyTotalSales decimal(18,6), LedgerVoucherID varchar(50), ApproveOverBudget bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)

## ProjectWorkingHoursResourceTrans  (rows in demo: 0)
Screens: Project Working Hours ResourceTrans / 
Columns: ID int NOT NULL, CompanyID int, ProjectWorkingHourID int, ProjectID int, ProjectResourceID int, ResourceTimesheetEntryTransID int, ProjectTaskID int, EmpID int, FromDate datetime, ToDate datetime, WorkHours decimal(18,2), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CostPerHour decimal(18,6), TotalCost decimal(18,6), SalePerHour decimal(18,6), TotalSales decimal(18,6), MainCurrencyTotalCost decimal(18,6), MainCurrencyTotalSales decimal(18,6), TimeSheet bit, RevenueRecognitionID int, InvoiceID int, Note nvarchar(500)
Links: ID -> ProjectWorkingHoursResourceTrans.ID

## ProjectWorkingHoursStatus  (rows in demo: 6, SetupTableFlag)
Screens: Working Hours Status / حالات ساعات العمل
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## ProjectWorkingHoursTrans  (rows in demo: 0)
Screens: Project Working Trans / حركات عمل المشروع
Columns: ID int NOT NULL, CompanyID int, ProjectWorkingID int, ProjectID int, ProjectTaskID int, ResourceID int, FromDate datetime, ToDate datetime, WorkHours decimal(18,2), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CostPerHour decimal(18,6), TotalCost decimal(18,6), SalePerHour decimal(18,6), TotalSales decimal(18,6), TimeSheet bit, RevenueRecognitionID int, InvoiceID int, Note nvarchar(500)
Links: ProjectWorkingID -> ProjectWorkingHours.ID

## Procedures
ErmsActivities_Cancel
ErmsActivities_Clear
ErmsActivities_Create
ErmsActivities_Fetch
ErmsActivities_Fetch_old
ErmsActivities_FinalApprove
ErmsActivities_FirstApprove
ErmsActivities_Hold
ErmsActivities_Reject
ErmsActivities_Start
ErmsActivityAttendance_Clear
ErmsActivityAttendance_Create
ErmsActivityAttendance_Fetch
ErmsActivityAttendance_FinalApprove
ErmsActivityGraduate_Clear
ErmsActivityGraduate_Create
ErmsActivityGraduate_Fetch
ErmsActivityGraduate_FinalApprove
ErmsActivityParticipants_Create
ErmsActivityParticipants_Create_old
ErmsActivityTopics_Create
ErmsEvaluationForm_Clear
ErmsEvaluationForm_ClearPreEvaluation
ErmsEvaluationForm_Create
ErmsEvaluationForm_FinalAprrove
ErmsEvaluationForm_FirstAprrove
ErmsEvaluationForm_ImportPost
ErmsEvaluationForm_ImportPre
ErmsEvaluationForm_Reject
ErmsEvaluationForm_Result
ErmsEvaluationForm_ReturnBeginStep
ErmsInterviews_FinalApprove
ErmsInterviews_Reject
ErmsParticipantContracts_Create
ErmsParticipantContracts_FinalApprove
ErmsParticipantContracts_FirstApprove
ErmsParticipantContracts_Reject
ErmsParticipantDropOut_Create
ErmsParticipantDropOut_FinalApprove
ErmsParticipantDropOut_FirstApprove
ErmsParticipantDropOut_Reject
ErmsParticipantLogs_CreateAutomatic
ErmsParticipantProjectEnrolled_Create
ErmsParticipantProjectEnrolled_FinalApprove
ErmsParticipantProjectEnrolled_Reject
ErmsParticipantSummaryRpt_Create
ErmsParticipants_Create
ErmsParticipants_FinalApprove
ErmsParticipants_Reject
ErmsProjectCheckList_Clear
ErmsProjectCheckList_Create
ErmsProjectCheckList_Fetch
ErmsProjectCheckList_FinalApprove
ErmsProjectCheckList_FirstApprove
ErmsTrainersInvoice_Clear
ErmsTrainersInvoice_Create
ErmsTrainersInvoice_Fetch
ErmsTrainersInvoice_FinalApprove
ErmsTrainersInvoice_FirstApprove
ErmsTrainersInvoice_SelectAll
ErmsTrainersTable_Create
ProjectAssetChangeOrder_Clear
ProjectAssetChangeOrder_Create
ProjectAssetChangeOrder_Fetch
ProjectAssetChangeOrder_FinalApprove
ProjectAssetChangeOrder_FirstApprove
ProjectAssetChangeOrder_Reject
ProjectAssetChangeOrder_Return
ProjectAssetChangeOrder_Validate
ProjectAssetTimesheetEntry_Create
ProjectAssetTimesheetEntry_FinalApprove
ProjectAssetTimesheetEntry_FirstApprove
ProjectAssetTimesheetEntry_Reject
ProjectAssetTimesheetEntry_ReturnBeginStep
ProjectAssetTimesheetEntry_Validate
ProjectAssets_Create
ProjectBOQChangeOrderTrans_Create
ProjectBOQChangeOrder_Clear
ProjectBOQChangeOrder_Create
ProjectBOQChangeOrder_Fetch
ProjectBOQChangeOrder_FinalApprove
ProjectBOQChangeOrder_FirstApprove
ProjectBOQChangeOrder_Reject
ProjectBOQChangeOrder_Return
ProjectBOQChangeOrder_Validate
ProjectBOQJournal_Clear
ProjectBOQ_Create
ProjectBOQ_CreateAutomatic
ProjectClosing_Create
ProjectClosing_FinalApprove
ProjectCostAnalysisRpt_Create
ProjectDailyRpt_Create
ProjectDeliverables_Clear
ProjectDeliverables_Create
ProjectDeliverables_Fetch
ProjectDeliverables_FinalApprove
ProjectEstimationJournalTrans_Create
ProjectEstimationJournal_Clear
ProjectEstimationJournal_Create
ProjectEstimationJournal_Fetch
ProjectEstimationJournal_FinalApprove
ProjectEstimationVsActualRpt_Create
ProjectEstimationVsActualRpt_Create_Backup
ProjectEstimations_Create
ProjectExpenseChangeOrder_Clear
ProjectExpenseChangeOrder_Create
ProjectExpenseChangeOrder_Fetch
ProjectExpenseChangeOrder_FinalApprove
ProjectExpenseChangeOrder_FirstApprove
ProjectExpenseChangeOrders_Reject
ProjectExpenseChangeOrders_Return
ProjectExpenseChangeOrders_Validate
ProjectExpenseJournals_Clear
ProjectExpenseJournals_Create
ProjectExpenseJournals_Fetch
ProjectExpenseJournals_FinalApprove
ProjectExpenses_Create
ProjectGenerateInvoice_Clear
ProjectGenerateInvoice_Create
ProjectGenerateInvoice_Fetch
ProjectGenerateInvoice_FinalApprove
ProjectGenerateInvoice_FinalApprove_OLD
ProjectGoalsRpt_Create
ProjectInvoiceProposalRpt_Create
ProjectInvoiceProposalTemp_CreatePaymentScheduale
ProjectInvoiceStatusRpt_Create
ProjectMRP_Clear
ProjectMRP_Create
ProjectMRP_Fetch
ProjectMRP_FinalApprove
ProjectMRP_FirstApprove
ProjectMRP_Reject
ProjectMRP_Validate
ProjectMaterialJournalReturnTrans_Create
ProjectMaterialJournalReturns_Clear
ProjectMaterialJournalReturns_Create
ProjectMaterialJournalReturns_CreateVoucher
ProjectMaterialJournalReturns_Delete
ProjectMaterialJournalReturns_Fetch
ProjectMaterialJournalReturns_FinalApprove
ProjectMaterialJournalReturns_FirstApprove
ProjectMaterialJournalReturns_Reject
ProjectMaterialJournalReturns_ReturnBeginStep
ProjectMaterialJournalReturns_Validate
ProjectMaterialJournalTrans_Create
ProjectMaterialJournals_Clear
ProjectMaterialJournals_Create
ProjectMaterialJournals_CreateVoucher
ProjectMaterialJournals_Fetch
ProjectMaterialJournals_FinalApprove
ProjectMaterialJournals_FirstApprove
ProjectMaterialJournals_Reject
ProjectMaterialJournals_ReturnBeginStep
ProjectMaterialJournals_Revoke
ProjectMaterialJournals_Validate
ProjectPaymentSchedule_ConfirmInvoice
ProjectPaymentSchedule_ConfirmPayment
ProjectPaymentSchedule_Create
ProjectPaymentSchedule_CreateInvoice
ProjectPaymentSchedule_FetchDetails
ProjectPaymentSchedule_RejectInvoice
ProjectPlanStatusRpt_Create
ProjectPlan_CheckBaseline
ProjectPlan_Clear
ProjectPlan_Create
ProjectPlan_Fetch
ProjectPlan_FinalApprove
ProjectPlan_ImportFromTemplate
ProjectProductChangeOrderTrans_Create
ProjectProductChangeOrder_Clear
ProjectProductChangeOrder_Create
ProjectProductChangeOrder_Fetch
ProjectProductChangeOrder_FinalApprove
ProjectProductChangeOrder_FirstApprove
ProjectProductChangeOrder_Reject
ProjectProductChangeOrder_Return
ProjectProductChangeOrder_Validate
ProjectProducts_Create
ProjectProducts_Create_OLD
ProjectReleaseProducts_Create
ProjectReleaseProducts_FinalApprove
ProjectResourceChangeOrderTrans_Create
ProjectResourceChangeOrder_Clear
ProjectResourceChangeOrder_Create
ProjectResourceChangeOrder_Fetch
ProjectResourceChangeOrder_FinalApprove
ProjectResourceChangeOrder_FirstApprove
ProjectResourceChangeOrder_Reject
ProjectResourceChangeOrder_Return
ProjectResourceChangeOrder_Validate
ProjectResourceTimesheetEntry_Create
ProjectResourceTimesheetEntry_FinalApprove
ProjectResourceTimesheetEntry_FirstApprove
ProjectResourceTimesheetEntry_Reject
ProjectResourceTimesheetEntry_ReturnBeginStep
ProjectResourceTimesheetEntry_Validate
ProjectResourceUtilizationRpt_Create
ProjectResourcesChangeOrder_FinalApprove
ProjectResources_Create
ProjectRevenueRecognitionTrans_Create
ProjectRevenueRecognition_Clear
ProjectRevenueRecognition_Create
ProjectRevenueRecognition_Fetch
ProjectRevenueRecognition_FinalApprove
ProjectSLA_Activate
ProjectSLA_ClaimTheInvoice
ProjectSLA_Closed
ProjectSLA_ConfirmInvoice
ProjectSLA_ConfirmPayment
ProjectSLA_Create
ProjectSLA_FinalApprove
ProjectSLA_Hold
ProjectSLA_RejectInvoice
ProjectStatusRpt_Create
ProjectSubcontractChangeOrder_Clear
ProjectSubcontractChangeOrder_Create
ProjectSubcontractChangeOrder_Fetch
ProjectSubcontractChangeOrder_FinalApprove
ProjectSubcontractChangeOrder_FirstApprove
ProjectSubcontractChangeOrder_Reject
ProjectSubcontractChangeOrder_Return
ProjectSubcontractChangeOrder_Validate
ProjectSubcontractDeliveries_Create
ProjectSubcontractDeliveries_FinalApprove
ProjectSubcontractDeliveries_FirstApprove
ProjectTable_Cancel
ProjectTable_Create
ProjectTable_FetchCostSheet
ProjectTable_Hold
ProjectTable_Start
ProjectTasksAnalysisRpt_Create
ProjectTasks_Approve
ProjectTasks_Cancel
ProjectTasks_Closed
ProjectTasks_Complete
ProjectTasks_Create
ProjectTasks_END
ProjectTasks_FinalApprove
ProjectTasks_FirstApprove
ProjectTasks_Hold
ProjectTasks_Start
ProjectTicketLogs_CreateAutomatic
ProjectTicketStatusRpt_Create
ProjectTickets_Complete
ProjectTickets_Create
ProjectTickets_CreateTask
ProjectTickets_CreateTask_BACKUP
ProjectTickets_Create_BACKUP
ProjectTickets_Estimated
ProjectTickets_FinalApprove
ProjectTickets_FinalApprove_BACKUP
ProjectTickets_FirstApprove
ProjectTickets_FirstApprove_BACKUP
ProjectTickets_NeedClarification
ProjectTickets_OpenRecord
ProjectTickets_Rejected
ProjectTickets_Reopen
ProjectTickets_Requested
ProjectTickets_Requested_BACKUP
ProjectTickets_Resend
ProjectTickets_TaskValidation
ProjectTickets_TaskValidation_BACKUP
ProjectTickets_Validation
ProjectTickets_Validation_BACKUP
ProjectTimeSheetStatusRpt_Create
ProjectWorkingHours_Clear
ProjectWorkingHours_Create
ProjectWorkingHours_FetchTimesheet
ProjectWorkingHours_FinalApprove
ProjectWorkingHours_FirstApprove
ProjectWorkingHours_Reject
Project_CheckResourceConflict
Projects_CreateAutomatic
