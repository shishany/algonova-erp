# Triosuite module: Manufacturing

Tables: 56 · procedures: 91

## ManCalendarTemplate  (rows in demo: 1, SetupTableFlag)
Screens: Calendar Template / قالب التقويم
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), Saturday bit, Sunday bit, Monday bit, Tuesday bit, Wednesday bit, Thursday bit, Friday bit, SaturdayFrom time, SaturdayTo time, SundayFrom time, SundayTo time, MondayFrom time, MondayTo time, TuesdayFrom time, TuesdayTo time, WednesdayFrom time, WednesdayTo time, ThursdayFrom time, ThursdayTo time, FridayFrom time, FridayTo time

## ManCostAnalysisRpt  (rows in demo: 0)
Screens: Cost Analysis Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription varchar(255), PeriodRangeID varchar(50), FromDate date, ToDate date, ManOrders varchar(255), Products varchar(255), PerMonth bit, ProductDescriptionEn nvarchar(510), ProductDescriptionAr nvarchar(510), OrderDescriptionEn nvarchar(510), OrderDescriptionAr nvarchar(510)

## ManCostAnalysisTemp  (rows in demo: 0)
Screens: Cost Analysis / تحليل التكاليف
Columns: ID int NOT NULL, CompanyID int, RptID int, MaterialIndicator varbinary, OperationIndicator varbinary, QtyIndicator varbinary, MonthName varchar(255), ManOrderID int, OrderDescriptionEn varchar(255), OrderDescriptionAr nvarchar(510), ProductID int, ProductDescriptionEn varchar(255), ProductDescriptionAr nvarchar(510), EstimatedMaterialCost decimal(18,6), ActualMaterialCost decimal(18,6), EstimatedOperationCost decimal(18,6), ActualOperationCost decimal(18,6), EstimatedQty decimal(18,6), ActualQty decimal(18,6), LossQty decimal(18,6), OperationCostVariance decimal(18,6), MaterialCostVariance decimal(18,6)
Links: RptID -> ManCostAnalysisRpt.ID

## ManCostCategories  (rows in demo: 3, SetupTableFlag)
Screens: Cost Categories / فئات التكلفة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## ManCostElementAllocations  (rows in demo: 0)
Screens: Cost Element Allocations / تخصيصات تكلفة العنصر
Columns: ID int NOT NULL, CompanyID int, CostElementID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CostPerHour decimal(18,6), AllocatedPercentage decimal(6,3), Note nvarchar(500)
Links: CostElementID -> ManCostElements.ID

## ManCostElementDetails  (rows in demo: 0, SetupTableFlag)
Screens: Cost Element Details / تفاصيل تكلفة العنصر
Columns: ID int NOT NULL, CompanyID int, CostElementID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, Note nvarchar(1000)
Links: LedgerAccountID -> LedgerTable.ID; CostElementID -> ManCostElements.ID

## ManCostElements  (rows in demo: 0, SetupTableFlag)
Screens: Cost Elements / تكلفة العناصر
Columns: ID int NOT NULL, CompanyID int, Active bit, CostCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, IdenticalWithActual bit, AnnualAmount decimal(18,6), MonthlyAmount decimal(18,6), MonthlyHours decimal(18,6), HourlyAmount decimal(18,6), ValidationFlag bit, ValidationNote nvarchar(1000), CreatedUser int, CreatedDate datetime, Note nvarchar(1000)
Links: LedgerAccountID -> LedgerTable.ID; CostCategoryID -> ManCostCategories.ID

## ManCostJournalTrans  (rows in demo: 0)
Screens: Cost Journal Trans / حركات دفتر التكلفة
Columns: ID int NOT NULL, CompanyID int, CostJournalID int, ManOrderID int, OrigionalCost decimal(18,6), NewCost decimal(18,6), VarianceCost decimal(18,6), Note nvarchar(1000)
Links: CostJournalID -> ManCostJournals.ID; ManOrderID -> ManProductionOrders.ID

## ManCostJournalTransDetails  (rows in demo: 0)
Screens: Man Cost Journal Trans Details / 
Columns: ID int NOT NULL, CompanyID int, CostJournalID int, CostJournalTransID int, ManOrderID int, PlanOperationID int, ResourceID int, OrigionalCost decimal(18,6), NewCost decimal(18,6), VarianceCost decimal(18,6)
Links: CostJournalID -> ManCostJournals.ID; CostJournalTransID -> ManCostJournalTrans.ID; ManOrderID -> ManProductionOrders.ID; PlanOperationID -> ManProductionPlanOperations.ID; ResourceID -> ManResources.ID

## ManCostJournals  (rows in demo: 0)
Screens: Cost Journal / دفتر تكلفة التصنيع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), JournalStatusID varchar(50), TransactionFromDate datetime, TransactionToDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), VarianceLedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(500)
Links: VarianceLedgerAccountID -> LedgerTable.ID; JournalStatusID -> ManJournalStatus.ID

## ManDailyProductionRpt  (rows in demo: 0)
Screens: Daily Production Report Prerequisite / ; ManDailyProductionRpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ManOrderStatus varchar(250)

## ManDailyProductionTemp  (rows in demo: 0)
Screens: ManDailyProductionTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ManOrderID int, ProductID int, ProdDesc varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ManOrderStatusID varchar(50), OrderQty decimal(18,6), ActualQty decimal(18,6), MainUomID int, StartTime datetime, StopTime datetime, Hours varchar(50)
Links: RptID -> ManDailyProductionRpt.ID

## ManFinishedJournalFinishedProductsPackaging  (rows in demo: 0)
Screens: ManFinishedJournalFinishedProductsPackaging / 
Columns: ID int NOT NULL, CompanyID int, FinishedProductID int, ProductID int, FinishedQty decimal(18,6), UOMID int, PackageQty decimal(18,6), PackageUOMID int, SiteID int, StoreID int, LedgerVoucherID varchar(50)

## ManFinishedJournalTrans  (rows in demo: 0)
Screens: Man Finished Journal Trans / 
Columns: ID int NOT NULL, CompanyID int, JournalID int, ManOrderID int, ManOrderFinishedProductID int, ProductID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), UOMID int, FinishedQty decimal(18,6), LostQty decimal(18,6), AllocationPercentage decimal(18,6), AllocatedMaterialCost decimal(18,6), AllocatedOperationCost decimal(18,6), AllocatedTotalCost decimal(18,6), UnitCost decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: JournalID -> ManFinishedJournals.ID

## ManFinishedJournals  (rows in demo: 0)
Screens: Finished Product Journal / القيود اليوميه للمنتجات النهائيه
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransactionDate datetime, JournalStatusID varchar(20), ManOrderID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SiteID int, StoreID int, LedgerVoucherID varchar(50), FinishOrder bit, MaterialTotalCost decimal(18,6), OperationTotalCost decimal(18,6), TotalCost decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## ManJournalStatus  (rows in demo: 5, SetupTableFlag)
Screens: Manufacturing Journal Status / حاله دفتر التصنيع
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(510)

## ManMaterialJournalTrans  (rows in demo: 0)
Screens: Manufacturing Material Journal Trans / حركات دفتر مواد التصنيع
Columns: ID int NOT NULL, CompanyID int, JournalID int, ManOrderID int, ManOrderMaterialID int, FormulaID int, PlanProcessID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TotalQty decimal(18,6), RemainingQty decimal(18,6), Qty decimal(18,6), AvailableQty decimal(18,6), UOMID varchar(20), Amount decimal(18,6), NetTotal decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; JournalID -> ManMaterialJournals.ID

## ManMaterialJournals  (rows in demo: 0)
Screens: Material Journal / دفتر مواد التصنيع
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VoucherDate datetime, JournalStatusID varchar(20), ManOrderID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LedgerAccountID int, SiteID int, StoreID int, Total decimal(18,6), LedgerVoucherID varchar(50), AcceptOverDelivery bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## ManOperationJournalTrans  (rows in demo: 0)
Screens: Operation Journal Trans / حركات دفتر العمليات
Columns: ID int NOT NULL, CompanyID int, JournalID int, ManOrderID int, ManOrderOperationID int, PlanOperationID int, OperationSeq int, PlanProcessID int, ResourceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, EstimatedHours decimal(18,6), Hours decimal(18,6), HourCost decimal(18,6), TotalCost decimal(18,6), Note nvarchar(500)
Links: JournalID -> ManOperationJournals.ID

## ManOperationJournalTransDetails  (rows in demo: 0)
Screens: Operation Journal Trans Details / 
Columns: ID int NOT NULL, CompanyID int, JournalID int, ManOrderID int, ManOrderCostingID int, CostElementID int, ResourceID int, LedgerAccountID int, CostPerHour decimal(18,6), TotalCost decimal(18,6), Note nvarchar(500)
Links: CostElementID -> ManCostElements.ID; JournalID -> ManOperationJournals.ID; ResourceID -> ManResources.ID

## ManOperationJournals  (rows in demo: 0)
Screens: Operation Journal / دفتر العمليات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), JournalDate datetime, JournalStatusID varchar(20), ManOrderID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## ManOrderStatus  (rows in demo: 6, SetupTableFlag)
Screens: Order Status / حالة الطلب
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## ManPackagingJournalTrans  (rows in demo: 0)
Screens: ManPackagingJournalTrans / 
Columns: ID int NOT NULL, CompanyID int, JournalID int, ProductID int, Qty decimal(18,6), UOMID int, PackageQty decimal(18,6), PackageUOMID int, SiteID int, StoreID int, LedgerVoucherID varchar(50)

## ManPackagingJournals  (rows in demo: 0)
Screens: Packaging Journal / التعبئة والتغليف
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransactionDate datetime, JournalStatusID varchar(20), ProductID int, UOMID int, Qty decimal(18,6), SiteID int, StoreID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## ManParameter  (rows in demo: 1, SetupTableFlag)
Screens: Manufacturing Parameter / متغيرات التصنيع
Columns: ID int NOT NULL, CompanyID int, ManOrderSeqID int, LedgerJournalNameID int, LossLedgerAccountID int, WIPLedgerAccountID_Material int, WIPLedgerAccountID_Operation int, VarianceLedgerAccountID int, MaterialJournalSeqID int, OperationJournalSeqID int, CostJournalSeqID int, FinishedJournalSeqID int

## ManProcesses  (rows in demo: 0)
Screens: Processes / المعالجة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ManProductionOrderCosting  (rows in demo: 0)
Screens: Order Trans OH / OH حركات الطلب
Columns: ID int NOT NULL, CompanyID int, ManOrderID int NOT NULL, CostElementID int, ResourceID int, LedgerAccountID int, Hours decimal(18,6), CostPerHour decimal(18,6), TotalCost decimal(18,6), AllocationID varchar(255), Note nvarchar(500)

## ManProductionOrderFinishedProducts  (rows in demo: 0)
Screens: Orders Finished Products / المنتجات النهائية
Columns: ID int NOT NULL, CompanyID int, ManOrderID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, AllocationPercentage decimal(18,6), AllocatedMaterialCost decimal(18,6), AllocatedOperationCost decimal(18,6), AllocatedTotalCost decimal(18,6), AllocatedUnitTotalCost decimal(18,6)

## ManProductionOrderMaterials  (rows in demo: 0)
Screens: Order Trans Materials / مواد حركات الطلب
Columns: ID int NOT NULL, CompanyID int, ManOrderID int, FormulaID int, PlanProcessID int, ParentProductID int, ProductID int, ProductTypeID varchar(50), UOMID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), QtyPerUnit decimal(18,6), EstimatedQty decimal(18,6), TotalQty decimal(18,6), ActualQty decimal(18,6), CostPerUnit decimal(18,6), TotalCost decimal(18,6), FPUnitCost decimal(18,6), FPTotalCost decimal(18,6), GhostFlag bit, ToBeProduced bit, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, LinkedManOrderID int, Note nvarchar(500)

## ManProductionOrderOperations  (rows in demo: 0)
Screens: Order Trans Operations / عمليات حركات الطلب
Columns: ID int NOT NULL, CompanyID int, ManOrderID int, PlanOperationID int, PlanProcessID int, OperationSeq int, ParentProductID int, ResourceID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CostPerHour decimal(18,6), EstimatedHours decimal(18,3), EstimatedTotalCost decimal(18,6), ActualHours decimal(18,3), ActualTotalCost decimal(18,6), StartDate datetime, EndDate datetime, ProposedStartDate datetime, ConflictFlag bit, Note nvarchar(500)

## ManProductionOrderProcesses  (rows in demo: 0)
Screens: ManProductionOrderProcesses / 
Columns: ID int NOT NULL, CompanyID int, ManOrderID int, ProcessSeq int, ManProcessID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500), PlanProcessID int, PlanID int, CreatedDate datetime, CreatedUser int

## ManProductionOrderSubcontracts  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, ManOrderID int, OperationID int, JournalStatusID varchar(50), VendorID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PromisedDeliveryDate datetime, Amount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerAccountID int, LedgerVoucherID varchar(50), VendPostingProfileID int, PaymentTermID int, PaymentMethodID int, CreatedDate datetime, PostedDate datetime, Note nvarchar(500)

## ManProductionOrders  (rows in demo: 0)
Screens: Production Orders / أوامر الإنتاج
Columns: ID int NOT NULL, CompanyID int, ParentOrderID int, OrderStatusID varchar(50), OrderDate datetime, ManufacturingPlanID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, StoreID int, AvilableToPromise datetime, DelivaryAddress nvarchar(500), MaterialCost decimal(18,6), OperationCost decimal(18,6), TotalCost decimal(18,6), ProjectID int, SalesOrderID int, OneTimeProduction bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: OrderStatusID -> ManOrderStatus.ID

## ManProductionPlanFinishedProducts  (rows in demo: 0)
Screens: Manufacturing Plans Finished Products / خطط تصنيع المنتجات النهائية
Columns: ID int NOT NULL, CompanyID int, PlanID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int

## ManProductionPlanMaterials  (rows in demo: 0)
Screens: Product Manufacturing Plan Formula / مكونات المنتج ضمن خطة الانتاج
Columns: ID int NOT NULL, CompanyID int, PlanID int, PlanProcessID int, Active bit, ProductTypeID varchar(50), ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, ToBeProduced bit, GhostFlag bit, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## ManProductionPlanOperations  (rows in demo: 0)
Screens: Product Manufacturing Plan Operations / ManProductManufacturingPlanOperations
Columns: ID int NOT NULL, CompanyID int, PlanID int, PlanProcessID int, Active bit NOT NULL, OperationSeq int, ResourceID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SetupTimeInMinutes decimal(18,6), SetupTimeInHours decimal(18,6), RunningTimeInMinutes decimal(18,6), RunningTimeInHours decimal(18,6), PerQty decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## ManProductionPlanProcesses  (rows in demo: 0)
Screens: Man Production Plan Processes / 
Columns: ID int NOT NULL, CompanyID int, PlanID int, ProcessSeq int, ManProcessID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ManProductionPlans  (rows in demo: 0)
Screens: Production Plans / خطط الإنتاج
Columns: ID int NOT NULL, CompanyID int, Active bit, DefaultFlag bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## ManProductionReportRpt  (rows in demo: 0)
Screens: Man Production Report Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), Orders varchar(250), OrderDescriptionEn nvarchar(500), OrderDescriptionAr nvarchar(500), FinishedProducts varchar(250), FinishedProductsDescriptionEn nvarchar(500), FinishedProductsDescriptionAr nvarchar(500), RawMaterials varchar(250), RawMaterialsDescriptionEn nvarchar(500), RawMaterialsDescriptionAr nvarchar(500), Operations varchar(250), OperationsDescriptionEn nvarchar(500), OperationsDescriptionAr nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CreatedUser int, CreatedDate datetime

## ManProductionReportTemp  (rows in demo: 0)
Columns: ID int NOT NULL, CompanyID int, RptID int, OrderID int, OrderDescriptionEn nvarchar(500), OrderDescriptionAr nvarchar(500), FinishedProductsID int, FinishedProductsDescriptionEn nvarchar(500), FinishedProductsDescriptionAr nvarchar(500), RawMaterialsID int, RawMaterialsDescriptionEn nvarchar(500), RawMaterialsDescriptionAr nvarchar(500), OperationsID int, OperationsDescriptionEn nvarchar(500), OperationsDescriptionAr nvarchar(500), OrderdQty decimal(18,0), ProducedQty decimal(18,0), ManOrderID int, FromDate datetime, ToDate datetime

## ManProductionRpt  (rows in demo: 0)
Screens: ManProductionRpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), FromDate datetime, ToDate datetime

## ManProductionVsSalesRpt  (rows in demo: 0)
Screens: Production Vs Sales Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription varchar(255), ProductID int, PeriodRangeID varchar(50), FromDate date, ToDate date

## ManProductionVsSalesTemp  (rows in demo: 0)
Screens: Production Vs Sales / الانتاج والمبيعات
Columns: ID int NOT NULL, CompanyID int, ProductID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510), TotalDemandQty int, TotalSalesQty int, TotalProductionQty int, RptID int

## ManProductionWasteRpt  (rows in demo: 0)
Screens: Production Waste Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, PeriodRangeID varchar(50), FromDate date, ToDate date, ReportDescription varchar(255), ManufacturingOrderID int, ProductID int

## ManProductionWasteTemp  (rows in demo: 0)
Screens: Production Waste / 
Columns: ID int NOT NULL, CompanyID int, ProductID int, ProductDescriptionEn varchar(255), ProductDescriptionAr nvarchar(510), TotalSalesQty int, TotalProductionQty int, Overproduction int, DefectsQty int, BottleneckProcess  int, BottleneckProcessDescriptionEn nvarchar(510), BottleneckProcessDescriptionAr nvarchar(510), UnusedProcess int, UnusedProcessDescriptionEn nvarchar(510), UnusedProcessDescriptionAr nvarchar(510), RptID int

## ManResourceCalendarStatus  (rows in demo: 2, SetupTableFlag)
Screens: Resource Calendar Status / حاله تقويم الموارد
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## ManResourceCalendars  (rows in demo: 0)
Screens: Resource Calendar / تقويم الموارد
Columns: ID int NOT NULL, CompanyID int, ResourceID int, ManOrderID int, OperationID int, Description nvarchar(510), StartDate datetime, EndDate datetime, TotalHours int, StatusID varchar(50), ReferenceTypeID varchar(50), ReferenceDocumentID int, ReferenceRecordID int, CreatedUser int, CreatedDate datetime

## ManResourceCategories  (rows in demo: 3, SetupTableFlag)
Screens: Resource Categories / فئات الموارد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## ManResourceCostPerHourLog  (rows in demo: 0)
Screens: Man Resource Cost Logs / 
Columns: ID int NOT NULL, CompanyID int, CostElementID int, AllocationID int, DescriptionEn nvarchar(500), CostPerHour decimal(18,6), UserID int, UserName varchar(100), ModificationDate datetime, LogType varchar(100), Note nvarchar(500)

## ManResourceDailyProcessRpt  (rows in demo: 1, SetupTableFlag)
Screens: Man Resource Daily Process / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), ResourceDate datetime

## ManResourceDailyProcessTemp  (rows in demo: 0)
Screens: ManResourceDailyProcessTemp / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), RptID int, ManOrderID int, ProductProcessID int, OperationID varchar(50), OperationSeq int, ResourceID varchar(50), ResourceDescEn varchar(255), OpStratDate datetime, OpEndDate datetime, OpHours int, MoStratDate datetime, MoEndDate datetime, MoHours int
Links: RptID -> ManResourceDailyProcessRpt.ID

## ManResourceStatusRpt  (rows in demo: 0)
Screens: Man  Resource Status PreRequest / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), ResourceID int, PeriodRangeID varchar(50), FromDate date, ToDate date

## ManResourceStatusTemp  (rows in demo: 0)
Screens: Resource Status / حالة الموارد
Columns: ID int NOT NULL, CompanyID int, RptID int, ResourceID int, ResourceDescriptionEn varchar(250), ResourceDescriptionAr nvarchar(500), EstimatedStartDate datetime, EstimatedEndDate datetime, EstimatedHours int, AvailbleHours int, WorkingHours int, OverlapIndicator varbinary, AvailabilityIndicator varbinary
Links: RptID -> ManResourceStatusRpt.ID

## ManResourceTypes  (rows in demo: 3, SetupTableFlag)
Screens: Resource Type / نوع الموارد
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LedgerAccountID int

## ManResources  (rows in demo: 7, SetupTableFlag)
Screens: Resources / الموارد
Columns: ID int NOT NULL, CompanyID int, Active bit, ResourceTypeID varchar(50), AccountCode varchar(50), ResourceCategoryID int, CostPerHour decimal(18,6), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SiteID int, StoreID int, OptimumQty decimal(18,0), AcceptableRatio decimal(18,0), StartDate datetime, EndDate datetime, Saturday bit, Sunday bit, Monday bit, Tuesday bit, Wednesday bit, Thursday bit, Friday bit, SaturdayFrom time, SaturdayTo time, SundayFrom time, SundayTo time, MondayFrom time, MondayTo time, TuesdayFrom time, TuesdayTo time, WednesdayFrom time, WednesdayTo time, ThursdayFrom time, ThursdayTo time, FridayFrom time, FridayTo time, ResourceID int, Calendar int, CalendarTemplate int, Efficiency int
Links: ResourceTypeID -> ManResourceTypes.ID

## ManagEvents  (rows in demo: 1, SetupTableFlag)
Screens: Events / المناسبات
Columns: ID int NOT NULL, CompanyID int, EventDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PrivateFlag bit, Amount decimal(18,6), CreatedUser int, CreatedDate datetime

## Procedures
ManCalendar_Update
ManCostAnalysisRpt_Create
ManCostElements_Create
ManCostJournalCalc
ManCostJournal_Calculate
ManCostJournal_Calculate_Backup
ManCostJournal_Clear
ManCostJournal_Create
ManCostJournal_FinalApprove
ManCostJournal_FinalApprove_Backup
ManCostJournals_Calculate
ManCostJournals_Calculate_OLD
ManCostJournals_Clear
ManCostJournals_Create
ManCostJournals_FinalApprove
ManCostJournals_Reject
ManCost_ElementsAllocation
ManCost_ElementsAllocationDetails
ManDailyProdRpt_Create
ManDailyProductionRpt_Create
ManFinishedJournalFinishedProducts_Create
ManFinishedJournalTrans_Create
ManFinishedJournal_Clear
ManFinishedJournal_Create
ManFinishedJournal_Create_Backup
ManFinishedJournal_Fetch
ManFinishedJournal_FinalApprove
ManFinishedJournal_FinalApprove_Backup
ManFinishedJournals_Calculate
ManFinishedJournals_Calculate_BACKUP
ManFinishedJournals_Clear
ManFinishedJournals_Create
ManFinishedJournals_Fetch
ManFinishedJournals_FinalApprove
ManFinishedJournals_Reject
ManMaterialJournalsTrans_Create
ManMaterialJournals_Clear
ManMaterialJournals_Create
ManMaterialJournals_Fetch
ManMaterialJournals_FinalApprove
ManMaterialJournals_FinalApprove_Backup
ManMaterialJournals_Reject
ManOperationJournals_Clear
ManOperationJournals_Create
ManOperationJournals_Create_Backup
ManOperationJournals_Fetch
ManOperationJournals_Fetch_Backup
ManOperationJournals_FinalApprove
ManOperationJournals_Reject
ManOrderSubContracts_Create
ManOrderTransMaterials_Create
ManOrder_ResourceAvilableDays
ManOrder_ResourceAvilableHours
ManOrdersFinishedProducts_Create
ManOrdersTransactions_CreateAutomatic
ManOrders_AutoCreate
ManOrders_Clear
ManOrders_Create
ManOrders_CreateAutomatic
ManOrders_Estimate
ManOrders_Estimate_OLD
ManOrders_Fetch
ManOrders_Fetch1
ManOrders_Fetch_Backup
ManOrders_Fetch_NBackup
ManOrders_Fetch_OLD
ManOrders_Finish
ManOrders_Schedule
ManOrders_Start
ManProductManufacturingPlan_MakeDefault
ManProductManufacturingPlan_MakeDefault_Check
ManProductionOrderFinishedProducts_Create
ManProductionOrderMaterials_Create
ManProductionOrderMaterials_CreateProductionOrders
ManProductionOrders_AutoCreate
ManProductionOrders_Clear
ManProductionOrders_Create
ManProductionOrders_CreateAutomatic
ManProductionOrders_Estimate
ManProductionOrders_Fetch
ManProductionOrders_Finish
ManProductionOrders_Schedule
ManProductionOrders_Start
ManProductionPlans_Create
ManProductionSummaryRpt_Create
ManProductionVsSalesRpt_Create
ManResourceCostPerHourLog_CreateAutomatic
ManResourceCostPerHourLogsInsert
ManResourceDailyProcRpt_Create
ManResourceStatusRpt_Create
ManResourceStatus_Create_Backip
