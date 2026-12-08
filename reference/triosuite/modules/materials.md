# Triosuite module: Materials

Tables: 189 · procedures: 308

## InvAllocationTypes  (rows in demo: 5, SetupTableFlag)
Screens: Purchase Allocation Types / أنواع تخصيص المشتريات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## InvBarcodeLineTypes  (rows in demo: 7, SetupTableFlag)
Screens: Barcode Line Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## InvBarcodeTemplateDetails  (rows in demo: 8, SetupTableFlag)
Screens: Barcode Template Details / تفاصيل قالب الباركود
Columns: ID int NOT NULL, CompanyID int, TemplateID int, BarcodeLineTypeID varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), Length int

## InvBarcodeTemplates  (rows in demo: 5, SetupTableFlag)
Screens: Barcode Template / قالب الباركود
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Prefix int

## InvBins  (rows in demo: 0, MasterTableFlag)
Screens: Boxes / صندوق
Columns: ID int NOT NULL, CompanyID int, ShelfID int, InvStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)
Links: ShelfID -> InvShelves.ID

## InvBrands  (rows in demo: 0, MasterTableFlag)
Screens: Brand / العلامة التجارية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvClass  (rows in demo: 0, SetupTableFlag)
Screens: Class / الدرجات
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvClosing  (rows in demo: 0)
Screens: Inventory Closing / اغلاق المخزون; Inventory Closing / اغلاق المخزون
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ClosingDate datetime, ClosingStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TotalDebit decimal(18,6), TotalCredit decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ClosingStatusID -> InvClosingStatus.ID

## InvClosingStatus  (rows in demo: 4, SetupTableFlag)
Screens: Inventory Closing Status / حالة غلق المخزون
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(500)

## InvColors  (rows in demo: 0, SetupTableFlag)
Screens: Colors / الألوان
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvComponents  (rows in demo: 0, SetupTableFlag)
Screens: Components / المكونات
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvCostReCalculation  (rows in demo: 0)
Screens: Inventory Cost Recalculation / إعادة حساب تكلفة المخزون
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CostReCalculationDate datetime, CostReCalculationStatusID varchar(50), ProductID int, ProductGroupID int, TotalDebitAdjustment decimal(18,6), TotalCreditAdjustment decimal(18,6), OneLedgerPosting bit, VoucherDate datetime, Note nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: CostReCalculationStatusID -> InvClosingStatus.ID

## InvCostRecalculationErrors  (rows in demo: 0)
Screens: Inventory Cost Recalculation Errors / أخطاء إعادة حساب تكلفة المخزون
Columns: ID int NOT NULL, CompanyID int, CostReCalculationID int, ProductID int, StockQtyTransID int, Error varchar(-1), Note nvarchar(3000)
Links: CostReCalculationID -> InvCostReCalculation.ID; ProductID -> InvProducts.ID

## InvCostingMethods  (rows in demo: 2, SetupTableFlag)
Screens: Costing Methods / أنواع وطرق التكاليف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvCostingPer  (rows in demo: 3, SetupTableFlag)
Screens: Inventory Costing Per / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvCostingTypes  (rows in demo: 2, SetupTableFlag)
Screens: Costing Types / أنواع التكاليف
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvCounting  (rows in demo: 0)
Screens: Inventory Counting / جرد المستودعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CountingToDate datetime, CountingStatusID varchar(50), ProductClassifications varchar(250), ProductGroups varchar(250), ProductCategories varchar(250), Products varchar(250), Sites varchar(250), Stores varchar(250), NetTotal decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: CountingStatusID -> InvCountingStatus.ID

## InvCountingCommittee  (rows in demo: 0)
Screens: Counting Committee / لجنة إحصاء
Columns: ID int NOT NULL, CompanyID int, CountingID int, EmpID int, Note nvarchar(500)
Links: CountingID -> InvCounting.ID

## InvCountingImport  (rows in demo: 0)
Screens: Counting Import / استيراد الجرد
Columns: ID int NOT NULL, CompanyID int, CountingID int, ProductID int, BarCode varchar(250), Qty decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## InvCountingStatus  (rows in demo: 6, SetupTableFlag)
Screens: Inventory Counting Status / حالة جرد المخزون
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(500)

## InvCountingTrans  (rows in demo: 0)
Screens: Counting Transaction / حركات جرد المخزون
Columns: ID int NOT NULL, CompanyID int, CountingID int, OrginalTransCompanyID int, TransCompanyID int, OrginalProductID int, ProductID int, ProductCode varchar(50), ModelNumber varchar(50), BarCode varchar(250), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MainUOMID int, QtyOnHandUpToDate decimal(18,6), QtyOnHand decimal(18,6), CountedQty decimal(18,6), QtyDifference decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), OrginalSiteID int, OrginalStoreID int, OrginalLocationID int, OrginalRackID int, OrginalShelfID int, OrginalBinID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, CountedBy int, FilledBy int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(-1)
Links: CountingID -> InvCounting.ID; ProductID -> InvProducts.ID

## InvCountingTypes  (rows in demo: 2, SetupTableFlag)
Screens: Inventory Counting Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## InvDimensions  (rows in demo: 3, SetupTableFlag)
Screens: Product Dimension / حالة المنتج
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvDistributionTypes  (rows in demo: 3, SetupTableFlag)
Screens: InvDistributionTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## InvFPJournalRpt  (rows in demo: 0)
Screens: Finished Product Journals Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FPStatus varchar(250), FPStatusDescriptionEn nvarchar(-1), FPStatusDescriptionAr nvarchar(-1), ProductClassifications varchar(250), ProductClassificationsDescriptionEn nvarchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn nvarchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), ProductTypes varchar(250), ProductTypesDescriptionEn nvarchar(-1), ProductTypesDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), Locations varchar(250), LocationsDescriptionEn nvarchar(-1), LocationsDescriptionAr nvarchar(-1), Racks varchar(250), RacksDescriptionEn nvarchar(-1), RacksDescriptionAr nvarchar(-1), Shelves varchar(250), ShelvesDescriptionEn nvarchar(-1), ShelvesDescriptionAr nvarchar(-1), Bins varchar(250), BinsDescriptionEn nvarchar(-1), BinsDescriptionAr nvarchar(-1), Summary bit, GroupByTypeID varchar(50), Landscape bit

## InvFPJournalStatus  (rows in demo: 3, SetupTableFlag)
Screens: Finished Product Journal Status / حالة القيود اليوميه للمنتجات النهائية
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvFPJournalTemp  (rows in demo: 0)
Screens: Finished Product Journal / القيود اليوميه للمنتجات النهائيه
Columns: ID int NOT NULL, CompanyID int, RptID int, FPJournalID int, VoucherID varchar(50), VoucherDate datetime, FPStatusID varchar(50), FPStatusDescriptionEn nvarchar(500), FPStatusDescriptionAr nvarchar(500), FPTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), LedgerVoucherID varchar(50), SubProductID int, SubProductCode varchar(50), SubProductDescriptionEn nvarchar(500), SubProductDescriptionAr nvarchar(500), SubUOMID int, SubUOMDescriptionEn nvarchar(500), SubUOMDescriptionAr nvarchar(500), SubSiteID int, SubSiteDescriptionEn nvarchar(500), SubSiteDescriptionAr nvarchar(500), SubStoreID int, SubStoreDescriptionEn nvarchar(500), SubStoreDescriptionAr nvarchar(500), LocationID int, LocationDescriptionEn nvarchar(500), LocationDescriptionAr nvarchar(500), RackID int, RackDescriptionEn nvarchar(500), RackDescriptionAr nvarchar(500), ShelfID int, ShelfDescriptionEn nvarchar(500), ShelfDescriptionAr nvarchar(500), BinID int, BinDescriptionEn nvarchar(500), BinDescriptionAr nvarchar(500), SubQtyFactor decimal(18,6), SubQtyEstimated decimal(18,6), SubQty decimal(18,6), SubAmount decimal(18,6), SubNetTotal decimal(18,6), Temp bit
Links: RptID -> InvFPJournalRpt.ID

## InvFPJournalTrans  (rows in demo: 0)
Screens: Finished Product Journals Trans / حركات القيود اليومية للمنتجات النهائية
Columns: ID int NOT NULL, CompanyID int, FPJournalID int NOT NULL, ProductID int, InvDimensionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Active bit, ByProduct bit, GhostFlag bit, ToBeProduced bit, Qty decimal(18,6), AvailableQty decimal(18,6), UOMID int, Amount decimal(18,6), NetTotal decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)

## InvFPJournalTypes  (rows in demo: 2, SetupTableFlag)
Screens: Finished Product Journal Types / انواع القيود اليوميه للمنتجات النهائية
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvFPJournals  (rows in demo: 0)
Screens: Finished Product Journal / القيود اليوميه للمنتجات النهائيه
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), VoucherDate datetime, FPStatusID varchar(50), FPTypeID varchar(50), ManufacturingPlanID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProductID int, UOMID int, Qty decimal(18,5), Amount decimal(18,6), NetTotal decimal(18,6), DestinationSiteID int, DestinationStoreID int, SourceSiteID int, SourceStoreID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## InvGroupByTypes  (rows in demo: 6, SetupTableFlag)
Screens: InvGroupByTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## InvJournalNamePositions  (rows in demo: 0, MasterTableFlag)
Screens: Inventory Journal Name Positions / وظائف قيد المخزون
Columns: ID int NOT NULL, CompanyID int, InvJournalNameID int, PositionID int
Links: InvJournalNameID -> InvJournalNames.ID

## InvJournalNames  (rows in demo: 15, SetupTableFlag)
Screens: Inventory Journal Names / اسماء قيود المخزون
Columns: ID int NOT NULL, CompanyID int, TransCompanyID int, InvStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SequenceID int, ManualSequence bit, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, AllowanceTypeID int, DeductionTypeID int, CanReceive bit, CanIssue bit, IgnoreAccountInRecalculation bit, IssueWithCostAmount bit, UpdateTransactions bit, PositionValidation bit, CustodyItems bit
Links: InvStatusID -> InvStatus.ID; SequenceID -> SysSequences.ID

## InvJournalReturnRpt  (rows in demo: 0, MasterTableFlag)
Screens: Inventory Journal Return Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), TransCompanies varchar(50), TransCompaniesDescriptionEn nvarchar(-1), TransCompaniesDescriptionAr nvarchar(-1), JournalNames varchar(250), JournalNamesDescriptionEn varchar(-1), JournalNamesDescriptionAr nvarchar(-1), ProductClassifications varchar(250), ProductClassificationsDescriptionEn varchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn varchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn varchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), ProductTypes varchar(250), ProductTypesDescriptionEn varchar(-1), ProductTypesDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), Projects varchar(-1), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr nvarchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr nvarchar(-1), Racks varchar(250), RacksDescriptionEn varchar(-1), RacksDescriptionAr nvarchar(-1), Shelves varchar(250), ShelvesDescriptionEn varchar(-1), ShelvesDescriptionAr nvarchar(-1), Bins varchar(250), BinsDescriptionEn varchar(-1), BinsDescriptionAr nvarchar(-1), AccountTypeID varchar(50), AccountTypeDescriptionEn nvarchar(500), AccountTypeDescriptionAr nvarchar(500), AccountCodes varchar(250), AccountsDescriptionEn nvarchar(-1), AccountsDescriptionAr nvarchar(-1), StockTransactionTypeID varchar(50), StockTransactionDescriptionEn nvarchar(500), StockTransactionDescriptionAr nvarchar(500), ExcludeZeroBalance bit, GroupByTypeID varchar(50), Landscape bit, CreatedUser int, CreatedDate datetime

## InvJournalReturnTemp  (rows in demo: 0)
Screens: Inventory Journal Return Inquiry / مسترجعات قيد المخزون
Columns: ID int NOT NULL, CompanyID int, RptID int, Code varchar(50), JournalReturnDate datetime, TransCompanyID int, JournalNameID int, JournalNameDescriptionEn varchar(-1), JournalNameDescriptionAr nvarchar(-1), JournalReturnStatusID varchar(50), JournalReturnStatusDescriptionEn varchar(-1), JournalReturnStatusDescriptionAr nvarchar(-1), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(50), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, LocationDescriptionEn nvarchar(500), LocationDescriptionAr nvarchar(500), RackID int, RackDescriptionEn nvarchar(500), RackDescriptionAr nvarchar(500), ShelfID int, ShelfDescriptionEn nvarchar(500), ShelfDescriptionAr nvarchar(500), BinID int, BinDescriptionEn nvarchar(500), BinDescriptionAr nvarchar(500), StockTransactionTypeID varchar(50), StockTransactionDescriptionEn nvarchar(500), StockTransactionDescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), Temp bit
Links: RptID -> InvJournalReturnRpt.ID

## InvJournalReturnTrans  (rows in demo: 0)
Screens: Inventory Journal Return Transactions / حركات مسترجعات قيد المخزون
Columns: ID int NOT NULL, CompanyID int, InvJournalReturnID int, InvJournalID int, InvJournalTransID int, TransCompanyID int, ProductID int, InvDimensionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StockTransactionTypeID varchar(50), QtyOriginal decimal(18,6), QtyReturned decimal(18,6), QtyRemaining decimal(18,6), Qty decimal(18,6), UOMID int, SecondaryUOMQty decimal(18,6), SecondaryUOMID int, Amount decimal(18,6), NetTotal decimal(18,6), ProjectID int, FAID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), IssueWithCostAmount bit, MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), DelivaryAddress nvarchar(500), Note nvarchar(500)
Links: BinID -> InvBins.ID; InvJournalID -> InvJournals.ID; LocationID -> InvLocations.ID; RackID -> InvRacks.ID; ShelfID -> InvShelves.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; StockTransactionTypeID -> InvStockTransactionTypes.ID; UOMID -> InvUOM.ID; MainUOMID -> InvUOM.ID

## InvJournalReturns  (rows in demo: 0)
Screens: Inventory Journal Returns / قيد مرتجع المخزون
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvJournalReturnDate datetime, InvJournalReturnStatusID varchar(50), InvJournalID int, InvJournalNameID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StockTransactionTypeID varchar(50), CurrencyID varchar(4), SiteID int, StoreID int, ProjectID int, FAID int, TotalIssuedAmount decimal(18,6), TotalRecievedAmount decimal(18,6), IgnoreAccountInRecalculation bit, IssueWithCostAmount bit, AcceptDecimalsInSecondaryUOM bit, DelivaryAddress nvarchar(500), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: InvJournalNameID -> InvJournalNames.ID; InvJournalReturnStatusID -> InvJournalStatus.ID; StockTransactionTypeID -> InvStockTransactionTypes.ID

## InvJournalRpt  (rows in demo: 0, MasterTableFlag)
Screens: Inventory Journal Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), TransCompanies varchar(50), TransCompaniesDescriptionEn nvarchar(-1), TransCompaniesDescriptionAr nvarchar(-1), JournalNames varchar(250), JournalNamesDescriptionEn varchar(-1), JournalNamesDescriptionAr nvarchar(-1), ProductClassifications varchar(250), ProductClassificationsDescriptionEn varchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn varchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn varchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), ProductTypes varchar(250), ProductTypesDescriptionEn varchar(-1), ProductTypesDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), Projects varchar(-1), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr nvarchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr nvarchar(-1), Racks varchar(250), RacksDescriptionEn varchar(-1), RacksDescriptionAr nvarchar(-1), Shelves varchar(250), ShelvesDescriptionEn varchar(-1), ShelvesDescriptionAr nvarchar(-1), Bins varchar(250), BinsDescriptionEn varchar(-1), BinsDescriptionAr nvarchar(-1), AccountTypeID varchar(50), AccountTypeDescriptionEn nvarchar(500), AccountTypeDescriptionAr nvarchar(500), AccountCodes varchar(250), AccountsDescriptionEn nvarchar(-1), AccountsDescriptionAr nvarchar(-1), StockTransactionTypeID varchar(50), StockTransactionDescriptionEn nvarchar(500), StockTransactionDescriptionAr nvarchar(500), ExcludeZeroBalance bit, GroupByTypeID varchar(50), Landscape bit, CreatedUser int, CreatedDate datetime

## InvJournalStatus  (rows in demo: 6, SetupTableFlag)
Screens: Inventory Journal Status / حالة قيد المخزون
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvJournalTemp  (rows in demo: 0)
Screens: Inventory Journal Inquiry / قيود المخزون
Columns: ID int NOT NULL, CompanyID int, RptID int, VoucherID varchar(50), VoucherDate datetime, TransCompanyID int, JournalNameID int, JournalNameDescriptionEn nvarchar(500), JournalNameDescriptionAr nvarchar(-1), JournalStatusID varchar(50), JournalStatusDescriptionEn nvarchar(500), JournalStatusDescriptionAr nvarchar(-1), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), AccountDescriptionEn nvarchar(500), AccountDescriptionAr nvarchar(500), ProjectID int, ProjectCode varchar(50), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, LocationDescriptionEn nvarchar(500), LocationDescriptionAr nvarchar(500), RackID int, RackDescriptionEn nvarchar(500), RackDescriptionAr nvarchar(500), ShelfID int, ShelfDescriptionEn nvarchar(500), ShelfDescriptionAr nvarchar(500), BinID int, BinDescriptionEn nvarchar(500), BinDescriptionAr nvarchar(500), StockTransactionTypeID varchar(50), StockTransactionDescriptionEn nvarchar(500), StockTransactionDescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), Temp bit
Links: RptID -> InvJournalRpt.ID

## InvJournalTrans  (rows in demo: 0)
Screens: Inventory Journal Trans / حركات قيود المخزون
Columns: ID int NOT NULL, CompanyID int, InvJournalID int, VoucherID varchar(50), TransCompanyID int, ProductID int, InvDimensionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StockTransactionTypeID varchar(50), Qty decimal(18,6), ReturnQty decimal(18,6), AvailableQty decimal(18,6), UOMID int, SecondaryUOMQty decimal(18,6), SecondaryUOMID int, Amount decimal(18,6), NetTotal decimal(18,6), ProjectID int, FAID int, OrgID int, EmpID int, CustodyItems bit, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMReturnQty decimal(18,6), MainUOMAvailableQty decimal(18,6), MainUOMAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), IssueWithCostAmount bit, ReserveQty decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), DelivaryAddress nvarchar(500), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: BinID -> InvBins.ID; InvJournalID -> InvJournals.ID; LocationID -> InvLocations.ID; RackID -> InvRacks.ID; ShelfID -> InvShelves.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; StockTransactionTypeID -> InvStockTransactionTypes.ID; MainUOMID -> InvUOM.ID; UOMID -> InvUOM.ID

## InvJournals  (rows in demo: 0)
Screens: Inventory Journal / قيد المخزون
Columns: ID int NOT NULL, CompanyID int, VoucherID varchar(50), VoucherDate datetime, InvJournalStatusID varchar(50), InvJournalNameID int, TransCompanyID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CopyFromInvJournalID int, StockTransactionTypeID varchar(50), CurrencyID varchar(4), SiteID int, StoreID int, ProjectID int, FAID int, OrgID int, EmpID int, CustodyItems bit, TotalIssuedAmount decimal(18,6), TotalRecievedAmount decimal(18,6), IgnoreAccountInRecalculation bit, IssueWithCostAmount bit, UpdateTransactions bit, AcceptDecimalsInSecondaryUOM bit, DelivaryAddress nvarchar(500), ReferenceDocument varchar(50), ReferenceDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: InvJournalNameID -> InvJournalNames.ID; InvJournalStatusID -> InvJournalStatus.ID; StockTransactionTypeID -> InvStockTransactionTypes.ID

## InvKitVersionTypes  (rows in demo: 1, SetupTableFlag)
Screens: Kit Version Types / انواع اصدار المكون
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvLocations  (rows in demo: 0, MasterTableFlag)
Screens: Locations / المواقع
Columns: ID int NOT NULL, CompanyID int, StoreID int, InvStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)
Links: InvStatusID -> InvStatus.ID; StoreID -> InvStores.ID

## InvMaterialRequestTypes  (rows in demo: 3, SetupTableFlag)
Screens: InvMaterialRequestTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(500)

## InvMaterialRequisitionActions  (rows in demo: 6, SetupTableFlag)
Screens: Material Requisition Actions / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(500)

## InvMaterialRequisitionStatus  (rows in demo: 11, SetupTableFlag)
Screens: Material Requisition Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Color int, Notes varchar(-1)

## InvMaterialRequisitionTrans  (rows in demo: 0)
Screens: Material Requisition Trans / حركات طلب مواد
Columns: ID int NOT NULL, CompanyID int, RequisitionID int, RequisitionType varchar(50), ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SiteID int, StoreID int, ProductClassificationID int, ProductGroupID int, ProductCategoryID int, ManufacturerCode varchar(50), BrandID int, Qty decimal(18,6), ReserveQty decimal(18,6), AvailableQty decimal(18,6), CompanyStock decimal(18,0), UOMID int, Amount decimal(18,6), NetTotal decimal(18,6), CurrencyID varchar(4), CostAmount decimal(18,6), NetTotalCostAmount decimal(18,6), ArrivalDate date, Note nvarchar(500)
Links: RequisitionID -> InvMaterialRequisitions.ID

## InvMaterialRequisitionTypes  (rows in demo: 2, SetupTableFlag)
Screens: Material Requisition Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(500)

## InvMaterialRequisitions  (rows in demo: 0)
Screens: Material Requisition / طلب مواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RequisitionStatusID varchar(50), DepartmentID int, EmpID int, ProjectID int, ServiceOrderID int, EquipmentGroupID int, MaterialRequestTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DueDate datetime, MaterialRequisitionActionID varchar(50), InvJournalNameID int, SiteID int, StoreID int, FromStoreID int, ToStoreID int, Vendors varchar(255), VendID int, AcknowledgeID int, Notes varchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## InvMatrix  (rows in demo: 0, MasterTableFlag)
Screens: Inventory Matrix / مصفوفة المخزون
Columns: ID int NOT NULL, CompanyID int, InvMatrixStatusID varchar(20), MasterProductID int, PrefixCode varchar(5), ProductTypeID varchar(50), ProductGroupID int, ProductCategoryID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), UOMID int, Sizes varchar(250), Colors varchar(250), Styles varchar(250), CostingCalculate bit, CostingPerID varchar(50), CostingTypeID varchar(50), CostingMethodID varchar(50), CountingTypeID varchar(50), SerialNumberControl bit, Note nvarchar(510), CreatedUser int, CreatedDate datetime

## InvMatrixProducts  (rows in demo: 0, MasterTableFlag)
Screens: Inventory Matrix Products / منتجات مصفوفة المخزون
Columns: ID int NOT NULL, CompanyID int, MatrixID int, Code varchar(50), SizeID int, ColorID int, StyleID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ProductID int
Links: MatrixID -> InvMatrix.ID

## InvMatrixStatus  (rows in demo: 3, SetupTableFlag)
Screens: Inventory Matrix Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(510), Color varchar(255)

## InvMatrixTemp  (rows in demo: 0)
Screens: Inventory Matrix Temp / مصفوفة المخزون المؤقتة
Columns: ID int NOT NULL, CompanyID int, LinkedMenuID int, LinkedRecordID int, LinkedTable varchar(50)

## InvMatrixTempMatrixTrans  (rows in demo: 0)
Screens: Inventory Matrix Temp Matrix Trans / حركات مصفوفة المخزون المؤقتة
Columns: ID int NOT NULL, CompanyID int, MatrixTempID int, MatrixID int

## InvMatrixTempProductTrans  (rows in demo: 0)
Screens: Inventory Matrix Temp Product Trans / حركات منتجات مصفوفة المخزون المؤقتة
Columns: ID int NOT NULL, CompanyID int, MatrixTempID int, MatrixID int, ProductID int, SizeID int, ColorID int, StyleID int, Qty decimal(18,6), UOMID int, Amount decimal(18,6)

## InvNonStockTypes  (rows in demo: 4, SetupTableFlag)
Screens: Inv Non Stock Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(500)

## InvParameter  (rows in demo: 1, SetupTableFlag)
Screens: Inventory Parameter / متغيرات المخزون
Columns: ID int NOT NULL, CompanyID int, LedgerJournalNameID int, InvJournalReturnJN int, InvJournalReturnSeqID int, StoreTransferSeqID int, ClosingSeqID int, ClosingJN int, CostReCalculationSeqID int, CostReCalculationJN int, CountingSeqID int, CountingJN int, ReserveSeqID int, MRSeqID int, MRReleaseSeqID int, ShipmentSeqID int, SNReplacementSeqID int, SNStatusChangeSeqID int, AutoNumberProduct bit, BatchControlAtPurchase bit, BatchControlAtSales bit, LocationLevelValidation bit, RackLevelValidation bit, ShelfLevelValidation bit, BinLevelValidation bit, CostingPerID varchar(50), CostingTypeID varchar(50), CostingMethodID varchar(50), CountingTypeID varchar(50), SalesDeliveryPosting bit, AllowOverSalesDelivery bit, AllowOverPurchaseDelivery bit, PurchaseDeliveryPosting bit, ActivateApprovedVendor bit, SerialNumberControl bit, TaxGroupID int, FromSiteID int, FromStoreID int, TransferPlanSeqID int, ProductBarcodeSeq int, FPJournalSeq int, MaterialRequisitionSeqID int, MaterialTransferOrderSeqID int
Links: CostingPerID -> InvCostingPer.ID; CountingTypeID -> InvCountingTypes.ID; StoreTransferSeqID -> SysSequences.ID; CountingSeqID -> SysSequences.ID; MRReleaseSeqID -> SysSequences.ID; MRSeqID -> SysSequences.ID

## InvPeriodFunctions  (rows in demo: 4, SetupTableFlag)
Screens: Inv Period Functions / وظائف الفترة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvPlants  (rows in demo: 0, MasterTableFlag)
Screens: Plants / مصانع
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvPositionStores  (rows in demo: 2, MasterTableFlag)
Screens: Position Stores / مناصب المخازن
Columns: ID int NOT NULL, CompanyID int NOT NULL, PositionID int, UserID int, SiteID int, StoreID int, DefaultRecord bit, CanIssue bit, CanReceive bit, Storekeeper bit

## InvPostingProfileDetails  (rows in demo: 0, MasterTableFlag)
Screens: Inventory Posting Profile Details / ملف ترحيل المخزون التفصيلي
Columns: ID int NOT NULL, CompanyID int, InvPostingProfileID varchar(50), PostingTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, ProductID int, AccountPostingTypeID varchar(50), AccountGroupID int, AccountID int, LedgerAccountID int, OffsetLedgerAccountID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; InvPostingProfileID -> InvPostingProfiles.ID; ProductGroupID -> InvProductGroups.ID; LedgerAccountID -> LedgerTable.ID; OffsetLedgerAccountID -> LedgerTable.ID

## InvPostingProfiles  (rows in demo: 36, SetupTableFlag)
Screens: Inventory Posting Profile / ملف ترحيل المخزون
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvTransTypeID varchar(50), AccountTypeID varchar(50), Note nvarchar(500)
Links: InvTransTypeID -> InvTransactionTypes.ID

## InvPrintBarCodeRpt  (rows in demo: 0)
Screens: Inv Print BarCode Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, FromProductID int, ToProductID int, CreatedUser int, CreatedDate datetime

## InvPrintBarCodeTemp  (rows in demo: 0)
Screens: Print Barcode / طباعة الباركود
Columns: ID int NOT NULL, CompanyID int, RptID int, ProductID int, Code varchar(50), BarCode varchar(100), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## InvPrintingGroups  (rows in demo: 0, SetupTableFlag)
Screens: Printing Groups / مجموعات الطباعة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## InvProductAdditions  (rows in demo: 0, MasterTableFlag)
Screens: Product Additions / إضافات المواد
Columns: ID int NOT NULL, CompanyID int, ProductID int, Active bit, AdditionProductID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), AdditionProductQty int, AdditionProductUOMID int, SalesPrice decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## InvProductBatchTemp  (rows in demo: 0)
Screens: Inv Product Batch Temp / جدول مؤقت لدفعات المنتجات
Columns: ID int NOT NULL, CompanyID int, LinkedMenuID int, LinkedRecordID int, LinkedTable varchar(50), ProductID int, UOMID int, AllowInsert bit

## InvProductBatchTempTrans  (rows in demo: 0)
Screens: Inv Product Batch Temp Trans / حركات الجدول مؤقت لدفعات المنتجات
Columns: ID int NOT NULL, CompanyID int, BatchTempID int, ProductID int, BatchID int, BatchCode varchar(50), BarCode varchar(255), ManufacturingDate datetime, ExpiryDate datetime, UOMID int, OriginalQty decimal(18,6), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), Note nvarchar(100)
Links: BatchTempID -> InvProductBatchTemp.ID

## InvProductBatches  (rows in demo: 0, MasterTableFlag)
Screens: Product Batches / دفعات صلاحيه المواد
Columns: ID int NOT NULL, CompanyID int, ProductID int, BatchCode varchar(50), ManufacturingDate datetime, ExpiryDate datetime, BarCode varchar(250), Note nvarchar(100)

## InvProductCategories  (rows in demo: 48, SetupTableFlag)
Screens: Product Categories / فئات المنتجات
Columns: ID int NOT NULL, CompanyID int, ProductGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProductSeqID int, ProductTypeID varchar(50), TargetGroupID int, ShowInCompany varchar(100), UOMID int, TaxGroupID int, BatchControlAtPurchase bit, BatchControlAtSales bit, LocationLevelValidation bit, RackLevelValidation bit, ShelfLevelValidation bit, BinLevelValidation bit, CostingPerID varchar(50), CostingTypeID varchar(50), CostingMethodID varchar(50), CountingTypeID varchar(50), SalesDeliveryPosting bit, AllowOverSalesDelivery bit, PurchaseDeliveryPosting bit, AllowOverPurchaseDelivery bit, ActivateApprovedVendor bit, SerialNumberControl bit, LedgerAccountID int, FA bit, Sites varchar(250), Stores varchar(250), UserGroups varchar(250), Users varchar(250), Note nvarchar(500)
Links: ProductGroupID -> InvProductGroups.ID

## InvProductClassifications  (rows in demo: 3, SetupTableFlag)
Screens: Product Classifications / تصنيفات المنتج
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProductSeqID int, ProductTypeID varchar(50), TargetGroupID int, ShowInCompany varchar(100), UOMID int, TaxGroupID int, BatchControlAtPurchase bit, BatchControlAtSales bit, GroupValidation bit, LocationLevelValidation bit, RackLevelValidation bit, ShelfLevelValidation bit, BinLevelValidation bit, CostingPerID varchar(50), CostingTypeID varchar(50), CostingMethodID varchar(50), CountingTypeID varchar(50), SalesDeliveryPosting bit, AllowOverSalesDelivery bit, PurchaseDeliveryPosting bit, AllowOverPurchaseDelivery bit, ActivateApprovedVendor bit, SerialNumberControl bit, LedgerAccountID int, FA bit, Sites varchar(250), Stores varchar(250), UserGroups varchar(250), Users varchar(250), Note nvarchar(500)

## InvProductCompatibility  (rows in demo: 0)
Screens: Device Compatibility / توافق الجهاز
Columns: ID int NOT NULL, CompanyID int, ProductID varchar(255), CreatedUser int, CreatedDate datetime, DescriptionEn varchar(255), DescriptionAr varchar(255), Digitalinputonly decimal(18,0), DigitalOutputonly decimal(18,0), AnalogInput bit, WireSupported bit, ConfigurableIO varchar(255), PanicButton bit, RFIDRS232 bit, RFID1wire bit, RFIDBCE125KHz1Wire bit, RFIDBCE1356MHz1Wire bit, IButton bit, AuthorizedTagspereachdevice bit, Geofences bit, sentGeofencethroughSMS bit, SupportBuzzer bit, Cutout bit, OutOfGeofenceAutomaticImmobolizing bit, AuthorizedNumbers bit, FuelSensorRS232 bit, AnalogFuelLevelSensor bit, AnalogFuelGaugeAnalogInput bit, TempratureSensor bit, DigitalInputsAlertsSMS bit, IgnitionAlertsSMS bit, PowerDisconnectAlerts bit, PowerDisconnectSMS bit, configuredSMSalerts bit, Alertforcombinedconditions bit, SuportsCANBus bit, OBDll bit, VoiceKit bit, BackupBattery bit, Camera bit, CompatiblewithOctanvehicle bit, CompatiblewithDieselvehicle bit, V12 bit, V24 bit, AGPS bit, DrawGeofencesPOI bit, GeofenceReports bit, GeofenceInOutAlerts bit, ShowGeofencePOIsInAddress bit, ExportImportGeofencesPOIs bit, CreateGroups bit, CreateUsers bit, CreateEditRecieverEmail bit, SpecifyoneEmailfromEmailList bit, CreateAlerts bit, FleetManagementModule bit, FleetManagemenTReporting bit, FleetManagementNotifications bit, WorkPlan bit, ModifyDriversNames bit, AssignDrivers bit, UserAssignedToMultipleCompanies bit, AssignTrailers bit, ChangeSubUserNames bit, ChangePassword bit, AutomaticJobs bit, CreateSchedualedReports bit, CreateSpecialReports bit, ExportImportReport bit, CANBusOBDllReadings bit, CANBusOBDllReportingNotifications bit, CameraImages bit, OverStreetSpeeds bit, SendingCommands bit, LiveInputValues bit, ViewHistory bit, ResetPassword bit, GenerateReport bit, ImmobolizeDemobolize bit, ActivateDeActivateAlert bit, CallDriver bit

## InvProductContactCodes  (rows in demo: 0, MasterTableFlag)
Screens: Product Contact Codes / اكواد المنتج; Product Contact Codes / اكواد المنتج
Columns: ID int NOT NULL, CompanyID int, ProductID int, VendID int, CustID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), ProductCode varchar(50), Price decimal(18,6), LastPrice decimal(18,6), WarrantyMonthPeriods int, PromisedDeliveryPeriod int, InsuranceCompanyID varchar(255), Note nvarchar(500)
Links: ProductID -> InvProducts.ID; VendID -> VendTable.ID

## InvProductGroups  (rows in demo: 29, SetupTableFlag)
Screens: Product Groups / مجموعات المواد
Columns: ID int NOT NULL, CompanyID int, ProductClassificationID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), GroupImage image, ProductSeqID int, ProductTypeID varchar(50), TargetGroupID int, ShowInCompany varchar(100), UOMID int, TaxGroupID int, MarkupPercentage decimal(18,6), BatchControlAtPurchase bit, BatchControlAtSales bit, CategoryValidation bit, LocationLevelValidation bit, RackLevelValidation bit, ShelfLevelValidation bit, BinLevelValidation bit, CostingPerID varchar(50), CostingTypeID varchar(50), CostingMethodID varchar(50), CountingTypeID varchar(50), SalesDeliveryPosting bit, AllowOverSalesDelivery bit, PurchaseDeliveryPosting bit, AllowOverPurchaseDelivery bit, ActivateApprovedVendor bit, SerialNumberControl bit, LedgerAccountID int, FA bit, Sites varchar(250), Stores varchar(250), UserGroups varchar(250), Users varchar(250), PaymentTerms varchar(255), Note nvarchar(500)
Links: CostingPerID -> InvCostingPer.ID; CountingTypeID -> InvCountingTypes.ID; ProductClassificationID -> InvProductClassifications.ID; ProductSeqID -> SysSequences.ID

## InvProductInfo  (rows in demo: 0, MasterTableFlag)
Screens: Product Information / معلومات المنتج
Columns: ID int NOT NULL, CompanyID int, ProductID int NOT NULL, LastSales decimal(18,6), LastCost decimal(18,6), LastPurchase decimal(18,6), PurchasePrice decimal(18,6), TotalQty decimal(18,6), AvgCost decimal(18,6)
Links: ProductID -> InvProducts.ID

## InvProductKitDetails  (rows in demo: 0, MasterTableFlag)
Screens: Product Kits Details / تفاصيل مكونات المنتجات
Columns: ID int NOT NULL, CompanyID int, ProductKitID int, ProductID int, SubProductID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, CostPrice decimal(18,6), SalesPrice decimal(18,6), CreatedDate datetime, Note nvarchar(-1)
Links: ProductKitID -> InvProductKits.ID

## InvProductKits  (rows in demo: 0, MasterTableFlag)
Screens: Product Kits / مكونات المنتجات
Columns: ID int NOT NULL, CompanyID int, ProductID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Active bit, DefaultKit bit, KitVersionTypeID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: KitVersionTypeID -> InvKitVersionTypes.ID

## InvProductLocations  (rows in demo: 0)
Screens: Product Locations / مواقع المنتج
Columns: ID int NOT NULL, CompanyID int, ProductID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int

## InvProductMissingQtyRpt  (rows in demo: 0, MasterTableFlag)
Screens: Product Missing Qty Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), RptID int, DescriptionEn nvarchar(500), ProductGroupID int, ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), SiteID int, StoreID int, TransDate datetime, Qty decimal(18,6), AvailableQty decimal(18,6), UsedQty decimal(18,6), MissingQty decimal(18,6), Temp bit

## InvProductNonStockOpening  (rows in demo: 0)
Screens: Product Non Stock Opening / افتتاح بضاعة غير مخزنة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OpeningDate datetime, OpeningStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StockTransactionTypeID varchar(50), SiteID int, StoreID int, IsConfigured bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: OpeningStatusID -> FAOpeningStatus.ID

## InvProductNonStockOpeningTrans  (rows in demo: 0)
Screens: Product Non-Stock Opening Transactions / الحركات  الافتتاحية للمنتجات غير المخزنة
Columns: ID int NOT NULL, CompanyID int, OpeningID int, TransTypeID varchar(50), ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, AvailableQty decimal(18,6), SN varchar(250), SerialID int, MacAddress varchar(250), BarCode varchar(250), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, FAID int, CustID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: CustID -> CustTable.ID; FAID -> FATable.ID; OpeningID -> InvProductNonStockOpening.ID; ProductID -> InvProducts.ID; SerialID -> InvProductSerials.ID

## InvProductOpening  (rows in demo: 0)
Screens: Product Opening / افتتاح المنتج
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OpeningDate datetime, OpeningStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), NetTotal decimal(18,6), IntermediateLedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: OpeningStatusID -> FAOpeningStatus.ID

## InvProductOpeningBatches  (rows in demo: 0)
Screens: Product Opening Batches / 
Columns: ID int NOT NULL, CompanyID int, OpeningID int, ProductID int, ProductCode varchar(50), SiteID int, StoreID int, BatchCode varchar(50), BarCode varchar(255), ManufacturingDate datetime, ExpiryDate datetime, UOMID int, Qty decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(100)
Links: OpeningID -> InvProductOpening.ID

## InvProductOpeningRpt  (rows in demo: 0)
Screens: Product Opening Prerequisit / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, OpeningStatus varchar(250), OpeningStatusDescriptionEn nvarchar(-1), OpeningStatusDescriptionAr nvarchar(-1), Summary bit, Landscape bit

## InvProductOpeningSerials  (rows in demo: 0)
Screens: Product Opening Serials / سيريال المنتج المفتتح
Columns: ID int NOT NULL, CompanyID int, OpeningID int, ProductID int, ProductCode varchar(50), SiteID int, StoreID int, SN varchar(250), MacAddress varchar(250), BarCode varchar(250), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: OpeningID -> InvProductOpening.ID

## InvProductOpeningTemp  (rows in demo: 0)
Screens: Product Opening / افتتاح المنتج
Columns: ID int NOT NULL, CompanyID int, RptID int, OpeningID int, OpeningDate datetime, OpeningStatusID varchar(50), OpeningStatusDescriptionEn nvarchar(510), OpeningStatusDescriptionAr nvarchar(500), IntermediateLedgerAccountID int, IntermediateLedgerAccountDescriptionEn nvarchar(510), IntermediateLedgerAccountDescriptionAr nvarchar(500), LedgerVoucherID varchar(50), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), SiteID int, SiteDescriptionEn varchar(250), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn varchar(250), StoreDescriptionAr nvarchar(500), LocationID int, LocationDescriptionEn varchar(250), LocationDescriptionAr nvarchar(500), RackID int, RackDescriptionEn varchar(250), RackDescriptionAr nvarchar(500), ShelfID int, ShelfDescriptionEn varchar(250), ShelfDescriptionAr nvarchar(500), BinID int, BinDescriptionEn varchar(250), BinDescriptionAr nvarchar(500), Temp bit
Links: RptID -> InvProductOpeningRpt.ID

## InvProductOpeningTrans  (rows in demo: 0)
Screens: Product Opening Trans / حركات افتتاح المنتج
Columns: ID int NOT NULL, CompanyID int, OpeningID int, TransCompanyID int, ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, Amount decimal(18,6), NetTotal decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: OpeningID -> InvProductOpening.ID

## InvProductPrices  (rows in demo: 0, MasterTableFlag)
Screens: Product Prices / اسعار المنتجات
Columns: ID int NOT NULL, CompanyID int, ProductTemplateID int, ProductID int, InvDimensionID int, SiteID int, StoreID int, CustGroupID int, CustID int, PeriodTypeID varchar(50), SalesPackageTypeID int, SubscriptionPackageTypeID varchar(50), StartDate datetime, EndDate datetime, MinimumQty decimal(18,6), SalesPrice decimal(18,6), PromotedSalesPrice decimal(18,6), DiscountPercentage decimal(18,6), Offer bit

## InvProductRelationTypes  (rows in demo: 2, SetupTableFlag)
Screens: Relation Type / نوع العلاقة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## InvProductRelations  (rows in demo: 9, SetupTableFlag)
Screens: Product Relations / علاقات المنتج
Columns: ID int NOT NULL, CompanyID int, ProductID int, RelationType varchar(50), RelationProductID int, ProductCategoryID int

## InvProductReorderQty  (rows in demo: 0, MasterTableFlag)
Screens: Product ReOrder Qty / الكمية المطلوبة لإعادة الطلب
Columns: ID int NOT NULL, CompanyID int NOT NULL, ProductID int, SiteID int, StoreID int, SafetyQty decimal(18,6), ReorderQty decimal(18,6), LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID

## InvProductSafetyStockSummaryRpt  (rows in demo: 1, SetupTableFlag)
Screens: Inv Product Safety Stock Summary Rpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), CreatedUser int, CreatedDate datetime

## InvProductSafetyStockSummaryTemp  (rows in demo: 0)
Screens: Safety Stock Summary / ملخص مخزون حد الأمان
Columns: ID int NOT NULL, CompanyID int, Indicator varbinary, ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, LocationDescriptionEn nvarchar(500), LocationDescriptionAr nvarchar(500), RackID int, RackDescriptionEn nvarchar(500), RackDescriptionAr nvarchar(500), ShelfID int, ShelfDescriptionEn nvarchar(500), ShelfDescriptionAr nvarchar(500), BinID int, BinDescriptionEn nvarchar(500), BinDescriptionAr nvarchar(500), QtyOnHand decimal(18,6), OpenedPurchaseQty decimal(18,6), OpenedSalesQty decimal(18,6), SafetyQty decimal(18,6), ReorderQty decimal(18,6), DifferenceQty decimal(18,6), DiffPercentage decimal(18,6)

## InvProductSerialAvailabilityStatus  (rows in demo: 5, SetupTableFlag)
Screens: InvProductSerialAvailabilityStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## InvProductSerialLocations  (rows in demo: 2, SetupTableFlag)
Screens: InvProductSerialLocations / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## InvProductSerialLogStatus  (rows in demo: 18, SetupTableFlag)
Screens: InvProductSerialLogStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## InvProductSerialLogs  (rows in demo: 0)
Screens: Product Serial Logs / سجلات الرقم التسلسلي
Columns: ID int NOT NULL, CompanyID int, SerialID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SerialLogStatusID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(1000)

## InvProductSerialReplacement  (rows in demo: 0, MasterTableFlag)
Screens: Serial Number Replacement / إستبدال الرقم التسلسلي
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReplacementDate datetime, ReplacementStatusID varchar(50), ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)

## InvProductSerialReplacementStatus  (rows in demo: 3, SetupTableFlag)
Screens: Product Serial Replacement Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510), Color int

## InvProductSerialReplacementTrans  (rows in demo: 0)
Screens: Serial Number Replacement Trans / حركات إستبدال الرقم التسلسلي
Columns: ID int NOT NULL, CompanyID int, ReplacementID int, ProductID int, SerialID int, SN varchar(250), AvailabilityStatusID varchar(50), NewSerialID int, NewSN varchar(250), NewAvailabilityStatusID varchar(50), Note nvarchar(3000)
Links: ReplacementID -> InvProductSerialReplacement.ID

## InvProductSerialStatus  (rows in demo: 16, SetupTableFlag)
Screens: Inventory Product Sn Status / حالة منتجات المخزون
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(510)

## InvProductSerialStatusChangeTrans  (rows in demo: 0)
Screens: Serial Number Status Change Transactions / حركات تغيير حالة الرقم التسلسلي
Columns: ID int NOT NULL, CompanyID int, ChangeID int, ProductID int, SerialID int, SN varchar(250), AvailabilityStatusID varchar(50), NewAvailabilityStatusID varchar(50), Note nvarchar(3000)
Links: ChangeID -> InvProductSerialStatusChanges.ID

## InvProductSerialStatusChanges  (rows in demo: 0, MasterTableFlag)
Screens: Serial Number Status Change / تغيير حالة السيريال
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ChangeDate datetime, ChangeStatusID varchar(50), ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)

## InvProductSerialTemp  (rows in demo: 0)
Screens: Inv Product Serial Temp / جدول مؤقت لتسلسل المخزون
Columns: ID int NOT NULL, CompanyID int, LinkedMenuID int, LinkedRecordID int, LinkedTable varchar(50), ProductID int, SN varchar(250), StartFrom varchar(100), EndTo varchar(100), AllowInsert bit

## InvProductSerialTempTrans  (rows in demo: 0)
Screens: Inv Product Serial Temp Trans / جدول مؤقت لحركات تسلسل المخزون
Columns: ID int NOT NULL, CompanyID int, SerialTempID int, ProductID int, SerialID int, SN varchar(250), MacAddress varchar(250), BarCode varchar(250), Returned bit, Note nvarchar(500), Selected bit
Links: SerialID -> InvProductSerials.ID; SerialTempID -> InvProductSerialTemp.ID; ProductID -> InvProducts.ID

## InvProductSerials  (rows in demo: 0, MasterTableFlag)
Screens: Product Serial / تسلسل المخزون
Columns: ID int NOT NULL, CompanyID int, ProductID int, SN varchar(250), MacAddress varchar(250), AvailabilityStatusID varchar(50), SerialStatusID varchar(50), IsConfigured bit, Available bit, SerialLocationID varchar(50), ProvidedByCustomer bit, StockTypeID varchar(50), StockID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, NonStockReferenceTableName varchar(250), NonStockReferenceTableRecordID int, Note nvarchar(1000)
Links: ProductID -> InvProducts.ID; SerialLocationID -> InvProductSerialLocations.ID

## InvProductSpecifications  (rows in demo: 0, SetupTableFlag)
Screens: Product Specifications / مواصفات المنتج
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvProductStockQty  (rows in demo: 0)
Screens: Product Stock Qty / كمية المنتجات في المخزون
Columns: ID int NOT NULL, CompanyID int, ProductID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, OpenedPurchaseQty decimal(18,6), OpenedSalesQty decimal(18,6), OpenedProductionQty decimal(18,6), OpenedProjectQty decimal(18,6), TotalQty decimal(18,6), TotalReservedQty decimal(18,6), TotalNonStockQty decimal(18,6), TotalCost decimal(18,6), AvgCost decimal(18,6), LastTransDate datetime, LastSales decimal(18,6), LastCost decimal(18,6), LastPurchase decimal(18,6), VirtualQty decimal(18,6), Note nvarchar(500)
Links: BinID -> InvBins.ID; LocationID -> InvLocations.ID; ProductID -> InvProducts.ID; RackID -> InvRacks.ID; ShelfID -> InvShelves.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID

## InvProductStockQtyBalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: Stock Qty Balance Prerequisite / متطلبات رصيد كمية المخزن
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, LastTransactionDate datetime, ProductClassifications varchar(250), ProductClassificationsDescriptionEn varchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn varchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn varchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), ProductTypes varchar(250), ProductTypesDescriptionEn varchar(-1), ProductTypesDescriptionAr nvarchar(-1), ProductBrands varchar(250), ProductBrandsDescriptionEn varchar(-1), ProductBrandsDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr nvarchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr nvarchar(-1), Racks varchar(250), RacksDescriptionEn varchar(-1), RacksDescriptionAr nvarchar(-1), Shelves varchar(250), ShelvesDescriptionEn varchar(-1), ShelvesDescriptionAr nvarchar(-1), Bins varchar(250), BinsDescriptionEn varchar(-1), BinsDescriptionAr nvarchar(-1), StockTransactionTypeID varchar(50), StockTransactionDescriptionEn varchar(250), StockTransactionDescriptionAr nvarchar(500), ExcludeZeroBalance bit, GroupByTypeID varchar(50), Landscape bit, CreatedUser int, CreatedDate datetime

## InvProductStockQtyBalanceTemp  (rows in demo: 0)
Screens: InvProductStockQtyBalanceTemp / ; Stock Balance / رصيد المخزون
Columns: ID int NOT NULL, CompanyID int, RptID int, ProductClassificationID int, ProductClassificationDescriptionEn nvarchar(500), ProductClassificationDescriptionAr nvarchar(500), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductCategoryID int, ProductCategoryDescriptionEn nvarchar(500), ProductCategoryDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ProductTypeID int, ProductTypeDescriptionEn nvarchar(500), ProductTypeDescriptionAr nvarchar(500), BrandID int, BrandDescriptionEn nvarchar(500), BrandDescriptionAr nvarchar(500), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), ProductCostingAmount decimal(18,6), LastTransactionDate datetime, StoreDimensionescriptionEn nvarchar(500), StoreDimensionDescriptionAr nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, LocationDescriptionEn nvarchar(500), LocationDescriptionAr nvarchar(500), RackID int, RackDescriptionEn nvarchar(500), RackDescriptionAr nvarchar(500), ShelfID int, ShelfDescriptionEn nvarchar(500), ShelfDescriptionAr nvarchar(500), BinID int, BinDescriptionEn nvarchar(500), BinDescriptionAr nvarchar(500), StockTransactionTypeID varchar(50), StockTransactionDescriptionEn nvarchar(500), StockTransactionDescriptionAr nvarchar(500), BarCode varchar(250), OpenQty decimal(18,6), OpenNetTotal decimal(18,6), ReceivedQty decimal(18,6), ReceivedNetTotal decimal(18,6), IssuedQty decimal(18,6), IssuedNetTotal decimal(18,6), DifferenceQty decimal(18,6), DifferenceNetTotal decimal(18,6), BalanceQty decimal(18,6), BalanceNetTotal decimal(18,6), Temp bit
Links: RptID -> InvProductStockQtyBalanceRpt.ID

## InvProductStockQtyClosing  (rows in demo: 0)
Screens: Product Stock Qty Closing / إقفال كمية مخزون المنتج
Columns: ID int NOT NULL, CompanyID int, ClosingID int, StockQtyID int, StockQtyTransID int, StockQtyTransAdjID int, ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), UOMID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Qty decimal(18,6), IssuedMarkedQty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), IssuedMarkedNetTotal decimal(18,6), NewAmount decimal(18,6), NewNetTotal decimal(18,6), Debit decimal(18,6), Credit decimal(18,6), LedgerAccountID int, OffsetLedgerAccountID int, Note nvarchar(500)
Links: StockQtyID -> InvProductStockQty.ID

## InvProductStockQtyLedgerRpt  (rows in demo: 0, MasterTableFlag)
Screens: Stock Qty Ledger Prerequisite / متطلبات دفتر حسابات كمية المخزن
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ProductClassifications varchar(250), ProductClassificationsDescriptionEn varchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn nvarchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), ProductTypes varchar(250), ProductTypesDescriptionEn nvarchar(-1), ProductTypesDescriptionAr nvarchar(-1), ProductBrands varchar(250), ProductBrandsDescriptionEn nvarchar(-1), ProductBrandsDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn nvarchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), Locations varchar(250), LocationsDescriptionEn nvarchar(-1), LocationsDescriptionAr nvarchar(-1), Racks varchar(250), RacksDescriptionEn nvarchar(-1), RacksDescriptionAr nvarchar(-1), Shelves varchar(250), ShelvesDescriptionEn nvarchar(-1), ShelvesDescriptionAr nvarchar(-1), Bins varchar(250), BinsDescriptionEn nvarchar(-1), BinsDescriptionAr nvarchar(-1), StockTransactionTypeID varchar(50), StockTransactionDescriptionEn nvarchar(500), StockTransactionDescriptionAr nvarchar(500), AccountTypes varchar(250), AccountTypesDescriptionEn nvarchar(-1), AccountTypesDescriptionAr nvarchar(-1), AccountCodes varchar(250), AccountCodesDescriptionEn nvarchar(-1), AccountCodesDescriptionAr nvarchar(-1), Projects varchar(250), ProjectsDescriptionEn nvarchar(-1), ProjectsDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn nvarchar(-1), FAsDescriptionAr nvarchar(-1), Organizations varchar(250), OrganizationsDescriptionEn nvarchar(-1), OrganizationsDescriptionAr nvarchar(-1), Employees varchar(250), EmployeesDescriptionEn nvarchar(-1), EmployeesDescriptionAr nvarchar(-1), ExcludeZeroBalance bit, GroupByTypeID varchar(50), StorageStructureID varchar(50), Landscape bit, CreatedUser int, CreatedDate datetime

## InvProductStockQtyLedgerTemp  (rows in demo: 0)
Screens: InvProductStockQtyLedgerTemp / ; Stock Ledger / حركات المخزون
Columns: ID int NOT NULL, CompanyID int, RptID int, ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), BrandID int, BrandDescriptionEn nvarchar(500), BrandDescriptionAr nvarchar(500), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), LastTransactionDate datetime, StoreDimension varchar(250), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), LocationID int, LocationDescriptionEn nvarchar(500), LocationDescriptionAr nvarchar(500), RackID int, RackDescriptionEn nvarchar(500), RackDescriptionAr nvarchar(500), ShelfID int, ShelfDescriptionEn nvarchar(500), ShelfDescriptionAr nvarchar(500), BinID int, BinDescriptionEn nvarchar(500), BinDescriptionAr nvarchar(500), BarCode varchar(250), StockQtyID int, StockQtySeq int, StockQtyTransID int, StockQtyTransSeq int, Reference varchar(250), ReferenceID int, ReferenceTransID int, ReferenceTransDetailsID int, ReferenceInvoiceNo varchar(250), ReferenceSeq int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, ProjectID int, FAID int, OrgID int, EmpID int, ReferenceJournalID int, ReferenceJournalTransID int, StockTransactionTypeID varchar(50), StockTransactionDescriptionEn nvarchar(500), StockTransactionDescriptionAr nvarchar(500), TransDate datetime, TransEnteredDate datetime, Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), Temp bit
Links: RptID -> InvProductStockQtyLedgerRpt.ID

## InvProductStockQtyReservation  (rows in demo: 0)
Screens: Product Stock Qty Reservation / حجز كمية مخزون المنتج
Columns: ID int NOT NULL, CompanyID int, StockQtyID int, StockQtyTransID int, ProductID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, TransDate datetime, ReservedQty decimal(18,6), ReferenceTableName varchar(50), ReferenceTableRecordID int, ReferenceTableTransRecordID int, Note nvarchar(500)

## InvProductStockQtyReservedTrans  (rows in demo: 0)
Screens: Product Stock Qty Reserved Trans / 
Columns: ID int NOT NULL, CompanyID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, TransDate datetime, ReservedTransactionTypeID varchar(100), Reference varchar(250), ReferenceMenuID int, ReferenceID int, ReferenceTransID int, ReferenceJournalID int, ReferenceJournalTransID int, ReservedByReference varchar(250), ReservedByReferenceMenuID int, ReservedByReferenceID int, ReservedByReferenceTransID int, ReservedByReferenceJournalID int, ReservedByReferenceJournalTransID int, UOMID int, Qty decimal(18,6), Note nvarchar(500)

## InvProductStockQtyReservedTypes  (rows in demo: 3, SetupTableFlag)
Screens: Reserved Qty Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## InvProductStockQtyTrans  (rows in demo: 0)
Screens: Product Stock Qty Trans / حركات كمية المنتجات في المخزون
Columns: ID int NOT NULL, CompanyID int, StockQtyID int, ProductID int, StockQtySeq int, StockQtyTransSeq int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, TransDate datetime, TransEnteredDate datetime, StockTransactionTypeID varchar(50), TransUOMID int, TransQty decimal(18,6), UOMID int, Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), TotalExtraCost decimal(18,6), IssuedMarkedQty decimal(18,6), IssuedMarkedNetTotal decimal(18,6), ReceivedMarkedQty decimal(18,6), ReceivedMarkedNetTotal decimal(18,6), ReceivedUnMarkedQty decimal(18,6), ReceivedUnMarkedNetTotal decimal(18,6), BalanceQty decimal(18,6), BalanceNetTotal decimal(18,6), Reference varchar(250), ReferenceID int, ReferenceTransID int, ReferenceTransDetailsID int, ReferenceInvoiceNo varchar(250), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, ProjectID int, FAID int, OrgID int, EmpID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceJournalID int, ReferenceJournalTransID int, ClosingID int, CostReCalculationID int, UnderReCalculation bit, AmountReCalculation decimal(18,6), NetTotalReCalculation decimal(18,6), IssuedMarkedQtyReCalculation decimal(18,6), IssuedMarkedNetTotalReCalculation decimal(18,6), ReceivedMarkedQtyReCalculation decimal(18,6), ReceivedMarkedNetTotalReCalculation decimal(18,6), ReceivedUnMarkedQtyReCalculation decimal(18,6), ReceivedUnMarkedNetTotalReCalculation decimal(18,6), SecondaryUOMID int, SecondaryUOMQty decimal(18,6), OpenedPurchaseQty decimal(18,6), OpenedSalesQty decimal(18,6), OpenedProductionQty decimal(18,6), OpenedProjectQty decimal(18,6), StockTypeID varchar(50), StockID int, NonStockReferenceTableName varchar(250), NonStockReferenceTableRecordID int, Note nvarchar(500)
Links: StockQtyID -> InvProductStockQty.ID; StockTransactionTypeID -> InvStockTransactionTypes.ID

## InvProductStockQtyTransBatches  (rows in demo: 0)
Screens: Product Stock Qty Trans Batches / حركات دفعات كمية منتجات المخزون
Columns: ID int NOT NULL, CompanyID int, StockQtyID int, StockQtyTransID int, ProductID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, BatchID int, TransDate datetime, TransEnteredDate datetime, Reference varchar(250), ReferenceID int, ReferenceTransID int, ReferenceJournalID int, ReferenceJournalTransID int, StockTransactionTypeID varchar(50), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), Note nvarchar(500)
Links: BatchID -> InvProductBatches.ID; StockQtyID -> InvProductStockQty.ID; StockQtyTransID -> InvProductStockQtyTrans.ID; StockTransactionTypeID -> InvStockTransactionTypes.ID

## InvProductStockQtyTransDetails  (rows in demo: 0)
Screens: Product Stock Qty Transactions Details / تفاصيل حركات كمية مخزون المنتج
Columns: ID int NOT NULL, CompanyID int, ProductID int, StockQtyID int, StockQtyTransID int, Reference varchar(250), ReferenceID int, ReferenceTransID int, ReferenceTransDetailsID int, CrossStockQtyTransID int, Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), CostReCalculationID int, AmountReCalculation decimal(18,6), TotalAmountReCalculation decimal(18,6)
Links: StockQtyID -> InvProductStockQty.ID; StockQtyTransID -> InvProductStockQtyTrans.ID; CrossStockQtyTransID -> InvProductStockQtyTrans.ID

## InvProductStockQtyTransRecalculations  (rows in demo: 0)
Screens: Product Stock Qty Trans Adjustment / حركات تعديل كمية منتجات المخزون
Columns: ID int NOT NULL, CompanyID int, StockQtyID int, StockQtyTransID int, ProductID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, TransDate datetime, TransEnteredDate datetime, CostReCalculationID int, Reference varchar(250), ReferenceID int, ReferenceTransID int, ReferenceTransDetailsID int, ReferenceJournalID int, ReferenceJournalTransID int, StockTransactionTypeID varchar(50), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), NewAmount decimal(18,6), NewNetTotal decimal(18,6), DebitAdjustment decimal(18,6), CreditAdjustment decimal(18,6), AdjReferenceJournalTransID int, AdjOffsetReferenceJournalTransID int, Note nvarchar(500)
Links: StockQtyID -> InvProductStockQty.ID; StockQtyTransID -> InvProductStockQtyTrans.ID; StockTransactionTypeID -> InvStockTransactionTypes.ID

## InvProductStockQtyTransSerials  (rows in demo: 0)
Screens: Product Stock Qty Trans Serials / حركات ارقام تسلسل كمية منتجات المخزون
Columns: ID int NOT NULL, CompanyID int, StockQtyID int, StockQtyTransID int, ProductID int, SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, SerialID int, TransDate datetime, TransEnteredDate datetime, Reference varchar(250), ReferenceID int, ReferenceTransID int, ReferenceJournalID int, ReferenceJournalTransID int, StockTransactionTypeID varchar(50), Qty decimal(18,6), Amount decimal(18,6), NetTotal decimal(18,6), StockTypeID varchar(50), StockID int, NonStockReferenceTableName varchar(250), NonStockReferenceTableRecordID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(500)
Links: SerialID -> InvProductSerials.ID; StockTransactionTypeID -> InvStockTransactionTypes.ID

## InvProductTemplates  (rows in demo: 0)
Screens: Product Templates / قوالب المنتج
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProductTypeID varchar(50), ProductGroupID int, ProductClassificationID int, ProductCategoryID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), LongDescription varchar(-1), InvStatusID varchar(50), UOMID int, SecondaryUOMID int, SecondaryUOMFactor decimal(18,6), PrintingGroupID int, TargetGroupID int, ShowInCompany varchar(100), Sites varchar(-1), Stores varchar(-1), StatisticalUnit decimal(18,6), SerialControlAtPurchase bit, SerialControlAtSales bit, BatchControlAtPurchase bit, BatchControlAtSales bit, LocationLevelValidation bit, RackLevelValidation bit, ShelfLevelValidation bit, BinLevelValidation bit, PurchaseLeadTime int, SalesLeadTime int, ManufactureLeadTime int, ProductImage varbinary, SizeID int, ColorID int, StyleID int, BrandID int, BarCode varchar(100), BarcodeTemplateID int, ModelNumber varchar(255), TaxGroupID int, TaxExemptionNumber varchar(50), CostingPerID varchar(50), CostingTypeID varchar(50), CostingMethodID varchar(50), CountingTypeID varchar(50), CostPrice decimal(18,6), PurchasePrice decimal(18,6), SalesPrice decimal(18,6), SalesDiscount decimal(18,6), SalesDeliveryPosting bit, AllowOverSalesDelivery bit, PurchaseDeliveryPosting bit, AllowOverPurchaseDelivery bit, LastSales decimal(18,6), LastCost decimal(18,6), LastPurchase decimal(18,6), ActivateApprovedVendor bit, TotalQty decimal(18,6), AvgCost decimal(18,6), ProductManagerID int, WarrantyMonthPeriods int, CountryOfOriginID varchar(50), Height decimal(18,6), Length decimal(18,6), Width decimal(18,6), Area decimal(18,6), AreaCube decimal(18,6), Weight decimal(18,6), Density decimal(18,6), StrengthID int, FamilyID varchar(250), ClassID int, ComponentValue varchar(50), ComponentID int, FA bit, LedgerAccountID int, CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## InvProductTestAcceptanceType  (rows in demo: 3, SetupTableFlag)
Screens: Product Test Acceptance Type / نوع قبول اختبار منتج المخزون
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), FromValue varchar(255), ToValue varchar(255)

## InvProductTestTemplate  (rows in demo: 2, SetupTableFlag)
Screens: Product Test Template / نموذج اختبار منتج المخزون
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510)

## InvProductTestTemplateProcedures  (rows in demo: 0)
Screens: Inventory Product Test Template Procedures / إجراءات نموذج اختبار المخزون المنتج
Columns: ID int NOT NULL, CompanyID int, TemplateID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), Sequence int, AcceptanceTypeID int

## InvProductTypes  (rows in demo: 7, SetupTableFlag)
Screens: Inventory Product Types / أنواع المنتجات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvProductUOM  (rows in demo: 16, SetupTableFlag)
Screens: Product UOM / وحدة قياس المنتجات
Columns: ID int NOT NULL, CompanyID int, ProductID int, BarCode varchar(255), UOMID int, SalesPrice decimal(18,6), CustGroupID int, CustID int, SecondaryUOMBarCode varchar(255), SecondaryUOMID int

## InvProducts  (rows in demo: 964, MasterTableFlag)
Screens: Medical Items / المعدات الطبية; Products / المنتجات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), InvStatusID varchar(50), ParentProductID varchar(250), ProductTemplateID int, ProductTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LongDescription varchar(-1), LongDescriptionAr varchar(-1), UOMDescription varchar(50), UOMID int, UOMFactor decimal(18,6), SecondaryUOMID int, SecondaryUOMFactor decimal(18,6), SecondaryUOMBarCode varchar(250), InsuranceProductGroupID int, PrintingGroupID int, TargetGroupID int, ShowInCompany varchar(100), Sites varchar(-1), Stores varchar(-1), StatisticalUnit decimal(18,6), SerialControlAtPurchase bit, SerialControlAtSales bit, BatchControlAtPurchase bit, ConfigSNValidation bit, BatchControlAtSales bit, LocationLevelValidation bit, RackLevelValidation bit, ShelfLevelValidation bit, BinLevelValidation bit, InvDimensionValidation bit, PurchaseLeadTime int, SalesLeadTime int, ManufactureLeadTime int, ProductImage varbinary, ImageFileName varchar(255), SizeID int, ColorID int, StyleID int, BrandID int, BarCode varchar(250), BarcodeTemplateID int, ModelNumber varchar(250), TaxGroupID int, TaxCodeID int, TaxExemptionNumber varchar(50), CostingPerID varchar(50), CostingTypeID varchar(50), CostingMethodID varchar(50), CountingTypeID varchar(50), CostPrice decimal(18,6), PurchasePrice decimal(18,6), SalesPrice decimal(18,6), PromotedSalesPrice decimal(18,6), SalesDiscount decimal(18,6), StandardIfNoCost bit, Markup decimal(18,0), SalesDeliveryPosting bit, AllowOverSalesDelivery bit, PurchaseDeliveryPosting bit, AllowOverPurchaseDelivery bit, LastSales decimal(18,6), LastCost decimal(18,6), LastPurchase decimal(18,6), ActivateApprovedVendor bit, TotalQty decimal(18,6), AvgCost decimal(18,6), ProductManagerID int, WarrantyMonthPeriods int, CountryOfOriginID varchar(50), Height decimal(18,6), Length decimal(18,6), Width decimal(18,6), Area decimal(18,6), AreaCube decimal(18,6), Weight decimal(18,6), Density decimal(18,6), GrossWeight decimal(18,6), NetWeight decimal(18,6), PalletCapacity decimal(18,6), StrengthID int, FamilyID varchar(250), ClassID int, ComponentValue varchar(50), ComponentID int, FA bit, AutoUOMConversion bit, LedgerAccountID int, SEOTitle varchar(250), SEODescription varchar(250), SEOKeywords varchar(250), QualityTestTemplateID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500), SpecificationText varchar(255)

## InvProductsDayEndRpt  (rows in demo: 0, MasterTableFlag)
Screens: InvProducts Day End Rpt / شاشة تقرير نهاية اليوم للمنتجات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), DayEndDate date, SiteID int, StoreID int, Landscape bit, CreatedUser int, CreatedDate datetime

## InvProductsDayEndTemp  (rows in demo: 0)
Screens: Day End Item Summary / ملخص نهاية اليوم
Columns: ID int NOT NULL, CompanyID int, RptID int, ProductID int, Code varchar(50), Description nvarchar(500), SoldQty decimal(18,6), ReturnQty decimal(18,6), SystemQty decimal(18,6), InvoiceDate date, InvoiceID int, SiteID int, StoreID int
Links: RptID -> InvProductsDayEndRpt.ID

## InvProductsWarrantyPeriod  (rows in demo: 0, MasterTableFlag)
Screens: InvProductsWarrantyPeriod / 
Columns: ID int NOT NULL, CompanyID int, ProductID int, WarrantyMonthPeriod int, Createduser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes varchar(-1)

## InvQualityOrder  (rows in demo: 0, MasterTableFlag)
Screens: Quality Test Orders / اوامر فحص الجودة
Columns: ID int NOT NULL, CompanyID int, OrderDate datetime, OrderStatusID varchar(50), ProductID int, ProductTestTemplateID int, SampleSourceID varchar(55), SampleQty decimal(18,6), DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), AcceptanceQty decimal(18,6), DefectRatio decimal(18,6), CreatedUser int, CreatedDate datetime

## InvQualityOrderProcedures  (rows in demo: 0)
Screens: Inventory Quality Order Procedures / إجراءات طلب جودة المخزون
Columns: ID int NOT NULL, CompanyID int, QualityOrderID int, ProductTestTemplateID int, Sequence int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), AcceptanceTypeID int, TestValue varchar(50), NormalValueFrom nvarchar(510), NormalValueTo nvarchar(510)

## InvQualityOrderSampleSources  (rows in demo: 3, SetupTableFlag)
Screens: Quality Order Sample Sources / مصادر عينة أمر جودة المخزون
Columns: ID varchar(55) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510)

## InvQualityOrderStatus  (rows in demo: 6, SetupTableFlag)
Screens: Quality Order Status / حالة أمر جودة المخزون
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvRacks  (rows in demo: 0, MasterTableFlag)
Screens: Racks / ممرات
Columns: ID int NOT NULL, CompanyID int, LocationID int, InvStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)
Links: LocationID -> InvLocations.ID; InvStatusID -> InvStatus.ID

## InvReservations  (rows in demo: 0)
Screens: Inventory Reservations / 
Columns: ID int NOT NULL, CompanyID int, ReferenceReserveID int, TransDate datetime, ReserveTypeID varchar(50), ReserveActionTypeID varchar(50), ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), UOMID int, ReserveQty decimal(18,6), AvailableQty decimal(18,6), ReservedQty decimal(18,6), NetAvailableQty decimal(18,6), OnDemandQty decimal(18,6), AvailableQtyForOrder decimal(18,6), ReservationIndicatorID varchar(50), MainUOMQty decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, ReferenceType varchar(250), ReferenceMenuID int, ReferenceID int, ReferenceTransID int, ReservedByReferenceType varchar(250), ReservedByReferenceMenuID int, ReservedByReferenceID int, ReservedByReferenceTransID int, ReserveToSiteID int, ReserveToStoreID int, ReserveToLocationID int, ReserveToRackID int, ReserveToShelfID int, ReserveToBinID int, MTRSent bit, MTRRecieve bit, OriginalReserveFlag bit, ReferenceTableName varchar(50), ReferenceTableRecordID int, ReferenceTransTableName varchar(250), ReferenceTransTableRecordID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime
Links: ProductID -> InvProducts.ID; ReserveActionTypeID -> InvReserveActionTypes.ID; ReserveTypeID -> InvReserveTypes.ID; ReferenceMenuID -> Sys_Menus.ID

## InvReserveActionTypes  (rows in demo: 5, SetupTableFlag)
Screens: Reserve Action Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## InvReservePriorityTypes  (rows in demo: 2, SetupTableFlag)
Screens: Reserve Priority Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Note varchar(500)

## InvReserveTypes  (rows in demo: 5, SetupTableFlag)
Screens: Inventory Reserved Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int, Note nvarchar(1000)

## InvShelves  (rows in demo: 0, MasterTableFlag)
Screens: Shelves / الرفوف
Columns: ID int NOT NULL, CompanyID int, RackID int, InvStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)
Links: RackID -> InvRacks.ID; InvStatusID -> InvStatus.ID

## InvSites  (rows in demo: 9, MasterTableFlag)
Screens: Sites / المناطق
Columns: ID int NOT NULL, CompanyID int, VirtualCompanyID int, InvStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Address nvarchar(510), FactoryFlag bit, Companies varchar(250), PositionValidation bit, Note nvarchar(500)
Links: InvStatusID -> InvStatus.ID

## InvSizes  (rows in demo: 0, SetupTableFlag)
Screens: Size / الحجم
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvSourcingTypes  (rows in demo: 4, SetupTableFlag)
Screens: Material Sourcing Type / نوع مصادر المواد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(500)

## InvStatus  (rows in demo: 2, SetupTableFlag)
Screens: Inventory Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## InvStockAgingPeriods  (rows in demo: 8, SetupTableFlag)
Screens: Stock Aging Periods / فترات تقادم المخزون
Columns: ID int NOT NULL, CompanyID int, PeriodID varchar(50), InvParameterID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PeriodFrom int, PeriodTo int

## InvStockAgingRpt  (rows in demo: 0)
Screens: Product Aging Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AgingTemplateID int, AccumulatedBalance bit, ExcludeZeroBalance bit, UpToDate datetime, Companies varchar(250), CompaniesDescriptionEn nvarchar(500), CompaniesDescriptionAr nvarchar(500), ProductClassifications varchar(250), ProductClassificationsDescriptionEn nvarchar(500), ProductClassificationsDescriptionAr nvarchar(500), ProductGroups varchar(250), ProductGroupsDescriptionEn nvarchar(500), ProductGroupsDescriptionAr nvarchar(500), ProductCategories varchar(250), ProductCategoriesDescriptionEn nvarchar(500), ProductCategoriesDescriptionAr nvarchar(500), ProductTypes varchar(250), ProductTypesDescriptionEn nvarchar(500), ProductTypesDescriptionAr nvarchar(500), ProductBrands varchar(250), ProductBrandsDescriptionEn nvarchar(500), ProductBrandsDescriptionAr nvarchar(500), Products varchar(250), ProductsDescriptionEn nvarchar(500), ProductsDescriptionAr nvarchar(500), Projects varchar(250), ProjectsDescriptionEn nvarchar(500), ProjectsDescriptionAr nvarchar(500), Sites varchar(250), SitesDescriptionEn nvarchar(500), SitesDescriptionAr nvarchar(500), Stores varchar(250), StoresDescriptionEn nvarchar(500), StoresDescriptionAr nvarchar(500), Locations varchar(250), LocationsDescriptionEn nvarchar(500), LocationsDescriptionAr nvarchar(500), Racks varchar(250), RacksDescriptionEn nvarchar(500), RacksDescriptionAr nvarchar(500), Shelves varchar(250), ShelvesDescriptionEn nvarchar(500), ShelvesDescriptionAr nvarchar(500), Bins varchar(250), BinsDescriptionEn nvarchar(500), BinsDescriptionAr nvarchar(500), GroupByTypeID varchar(50), Landscape bit

## InvStockAgingTemp  (rows in demo: 0)
Screens: Stock Aging / تقادم المخزون
Columns: ID int NOT NULL, CompanyID int, RptID int, TransDate datetime, TransEnteredDate datetime, ProductClassificationID int, ProductClassificationDescriptionEn nvarchar(500), ProductClassificationDescriptionAr nvarchar(500), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductCategoryID int, ProductCategoryDescriptionEn nvarchar(500), ProductCategoryDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ProductTypeID varchar(50), ProductTypeDescriptionEn nvarchar(500), ProductTypeDescriptionAr nvarchar(500), UOMID int, UOMDescriptionEn nvarchar(500), UOMDescriptionAr nvarchar(500), SiteID int, SiteDescriptionEn nvarchar(500), SiteDescriptionAr nvarchar(500), StoreID int, StoreDescriptionEn nvarchar(500), StoreDescriptionAr nvarchar(500), ProjectID int, ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), DifferenceDays int, UpToDateBalance decimal(18,6), UnitCostAmount decimal(18,6), TotalCost decimal(18,6), LastReceiveDate date, LastIssueDate date, P1 decimal(18,6), P2 decimal(18,6), P3 decimal(18,6), P4 decimal(18,6), P5 decimal(18,6), P6 decimal(18,6), P7 decimal(18,6), P8 decimal(18,6), P9 decimal(18,6), P10 decimal(18,6), ReceivedQty decimal(18,6), IssuedQty decimal(18,6), BalanceQty decimal(18,6)

## InvStockTransactionTypes  (rows in demo: 2, SetupTableFlag)
Screens: Inventory Stock Transaction Types / أنواع حركات المخزون
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvStockTypes  (rows in demo: 3, SetupTableFlag)
Screens: InvStockTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## InvStorageStructure  (rows in demo: 6, SetupTableFlag)
Screens: InvStorageStructure / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## InvStoreTypes  (rows in demo: 3, SetupTableFlag)
Screens: Inventory Store Types / أنواع المخازن
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvStores  (rows in demo: 9, MasterTableFlag)
Screens: Stores / المخازن
Columns: ID int NOT NULL, CompanyID int, SiteID int, InvStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StoreTypeID varchar(50), CustID int, RefillFromSiteID int, RefillFromStoreID int, BranchID int, LocationLevelValidation bit, RackLevelValidation bit, ShelfLevelValidation bit, BinLevelValidation bit, PositionValidation bit, Address nvarchar(500), Phone varchar(250), Fax varchar(250), Note nvarchar(500)
Links: SiteID -> InvSites.ID; InvStatusID -> InvStatus.ID; StoreTypeID -> InvStoreTypes.ID

## InvStrengths  (rows in demo: 0, MasterTableFlag)
Screens: Strengths / نقاط القوة
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvStyles  (rows in demo: 2, SetupTableFlag)
Screens: Styles / نمط المنتج
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(510)

## InvSummary  (rows in demo: 0)
Screens: InvSummary / 
Columns: Product varchar(50), Product Description nvarchar(510), Site varchar(255), Store varchar(250), Qty decimal(38,6), Amount decimal(38,6)

## InvTransactionSummaryRpt  (rows in demo: 0)
Screens: Inventory Transaction Summary Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ProductID int, SiteID int, StoreID int, Landscape bit, CreatedUser int, CreatedDate datetime
Links: ID -> InvTransactionSummaryRpt.ID

## InvTransactionSummaryTemp  (rows in demo: 0)
Screens: Inventory Transactions Summary / ملخص حركات المخزون
Columns: ID int NOT NULL, CompanyID int, RptID int, ProductID int, ProductCode varchar(50), Description nvarchar(500), TransType varchar(50), TransDate datetime, TransNo varchar(50), Qty decimal(18,6), SystemQty decimal(18,6)

## InvTransactionTypes  (rows in demo: 6, SetupTableFlag)
Screens: Inventory Transaction Types / أنواع حركات المستودعات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## InvTransfer  (rows in demo: 0)
Screens: Material Transfer Request / طلب تحويل مواد; Material Direct Transfer / تحويل مواد مباشرة; All Material Transfers / جميع تحويلات المواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransferDate datetime, TransferStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesOrderID int, FromCompanyID int, FromCustID int, FromSiteID int, FromStoreID int, FromLocationID int, FromRackID int, FromShelfID int, FromBinID int, ToCompanyID int, ToCustID int, ToSiteID int, ToStoreID int, ToLocationID int, ToRackID int, ToShelfID int, ToBinID int, ToVirtualLocationID int, ProductClassifications varchar(250), ProductGroups varchar(250), ProductCategories varchar(250), ProductTypes varchar(250), Products varchar(250), ManualFlag bit, UpdateTransactions bit, DeliveryMethodID int, DeliveryMethodStoreID int, DeliveryMethodSiteID int, AddressDetails nvarchar(500), StockTypeID varchar(50), StockCustID int, RequestNotes nvarchar(1000), TransferedUser int, TransferedDate datetime, TransferNotes nvarchar(1000), RecievedUser int, RecievedDate datetime, ReceiveNotes nvarchar(1000), AllocationTypeID varchar(50), MainCurrencyID varchar(4), MainCurrencyTotalExtraCost decimal(18,6), TransferPlanID int, ServiceOrderID int, ProjectMRPID int, MaterialRequisitionID int, DirectTransfer bit, ReferenceTableName varchar(250), ReferenceTableRecordID int, LedgerVoucherID varchar(50), SerialsList nvarchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: DeliveryMethodID -> LogDeliveryMethods.ID; TransferPlanID -> InvTransferPlans.ID; TransferStatusID -> InvTransferStatus.ID; FromCompanyID -> Sys_CompanyInfo.ID; ToCompanyID -> Sys_CompanyInfo.ID

## InvTransferDeliveryStatus  (rows in demo: 4, SetupTableFlag)
Screens: Transfer Delivery Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvTransferExtraCostTrans  (rows in demo: 0)
Screens: Transfer Extra Cost Trans / حركات تحويل القيمة المضافة
Columns: ID int NOT NULL, CompanyID int, TransferID int, ExpenseTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountID int, AccountCode varchar(50), Amount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), CustPostingProfileID int, VendPostingProfileID int, PaymentMethodID int, ReceiptMethodID int, PaymentTermID int, Note nvarchar(500)

## InvTransferIgnoredSerials  (rows in demo: 0)
Screens: Transfer Ignored Serials / 
Columns: ID int NOT NULL, CompanyID int, TransferID int, ProductID int, SerialID nvarchar(500), SN nvarchar(500), IgnoringReason nvarchar(1000)

## InvTransferOrderStatus  (rows in demo: 5, SetupTableFlag)
Screens: InvTransferOrderStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvTransferOrderTrans  (rows in demo: 0)
Screens: Transfer Order Trans / 
Columns: ID int NOT NULL, CompanyID int, TransferOrderID int, SalesOrderID int, SalesOrderTransID int, ProductID int, ProductCode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), QtyOriginal decimal(18,6), AmountOriginal decimal(18,6), DiscountPerUnitOriginal decimal(18,6), QtyRemaining decimal(18,6), Qty decimal(18,6), UOMID int, SecondaryUOMQty decimal(18,6), SecondaryUOMID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: ProductID -> InvProducts.ID; TransferOrderID -> InvTransferOrders.ID; SalesOrderID -> SalesOrders.ID; SalesOrderTransID -> SalesOrderTrans.ID

## InvTransferOrderTransDetails  (rows in demo: 0)
Screens: InvTransferOrderTransDetails / 
Columns: ID int NOT NULL, CompanyID int, TransferOrderID int, TransferOrderTransID int, SalesOrderID int, SalesOrderTransID int, ReserveID int, ProductID int, FromSiteID int, FromStoreID int, Qty decimal(18,6), RemainingQty decimal(18,6), ToSiteID int, ToStoreID int, TransferID int, TransferTransID int, Note nvarchar(500)
Links: ProductID -> InvProducts.ID; TransferOrderID -> InvTransferOrders.ID; TransferOrderTransID -> InvTransferOrderTrans.ID; SalesOrderID -> SalesOrders.ID; SalesOrderTransID -> SalesOrderTrans.ID

## InvTransferOrders  (rows in demo: 0)
Screens: Material Transfer Orders / امر نقل مواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransferOrderDate datetime, TransferOrderStatusID varchar(50), DeliveryStatusID varchar(50), CustID int, CustomerBalance decimal(18,6), SalesOrderID int, DeliveryDate datetime, SiteID int, StoreID int, AddressDetails nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ToVirtualLocationID int, SalesDivisionID int, SalesManID int, AllowOverdue bit, MainCurrencyID varchar(4), SalesOrderTotalAmount decimal(18,6), RemainingTotalAmount decimal(18,6), TransferOrderTotalAmount decimal(18,6), SalesDeliveryID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## InvTransferPlanIssueTypes  (rows in demo: 2, SetupTableFlag)
Screens: Inventory Transfer Plan Issue Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvTransferPlanProducts  (rows in demo: 0)
Screens: Transfer Plan Products / خطة نقل المنتجات
Columns: ID int NOT NULL, CompanyID int, TransferPlanID int, SelectFlag bit, ProductID int, DescriptionEn nvarchar(-1), DescriptionAr nvarchar(500), PurchaseQty decimal(18,7), AvailableQty decimal(18,7)
Links: TransferPlanID -> InvTransferPlans.ID

## InvTransferPlanStatus  (rows in demo: 5, SetupTableFlag)
Screens: Transfer Plan Status / حالة خطة النقل
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## InvTransferPlanStores  (rows in demo: 0)
Screens: Transfer Plan Stores / خطة نقل المخازن
Columns: ID int NOT NULL, CompanyID int, TransferPlanID int, SelectFlag bit, Priority int, SiteID int, StoreID int
Links: TransferPlanID -> InvTransferPlans.ID

## InvTransferPlanTrans  (rows in demo: 0)
Screens: Transfer Plan Trans / حركات خطة النقل
Columns: ID int NOT NULL, CompanyID int, TransferPlanID int, TranferPlanProductID int, SiteID int, StoreID int, ProductID int, DescriptionEn nvarchar(-1), DescriptionAr nvarchar(500), AvailableQty decimal(18,7), SafetyStockQty decimal(18,7), PeriodQty decimal(18,7), RecomendedTransferQty decimal(18,7), ProposedQty decimal(18,7), TransferQty decimal(18,7), Note nvarchar(1000)
Links: TransferPlanID -> InvTransferPlans.ID

## InvTransferPlans  (rows in demo: 0)
Screens: Transfer Plan / خطة النقل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PlanStatusID varchar(50), ProposalDate datetime, FromSiteID int, FromStoreID int, PurchOrderID int, ConsiderSafetyStock bit, PeriodFunctionID varchar(50), PeriodInMonths int, IssueTypeID varchar(50), Note nvarchar(1000), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, GetQtyOnHand bit, StockMonths decimal(18,0), PurchaseDeliveryID int
Links: PeriodFunctionID -> InvPeriodFunctions.ID; IssueTypeID -> InvTransferPlanIssueTypes.ID

## InvTransferRpt  (rows in demo: 0, MasterTableFlag)
Screens: Inventory Transfer Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, ProductClassifications varchar(250), ProductClassificationsDescriptionEn varchar(-1), ProductClassificationsDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn varchar(-1), ProductGroupsDescriptionAr nvarchar(-1), ProductCategories varchar(250), ProductCategoriesDescriptionEn varchar(-1), ProductCategoriesDescriptionAr nvarchar(-1), Products varchar(-1), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), ProductTypes varchar(250), ProductTypesDescriptionEn varchar(-1), ProductTypesDescriptionAr nvarchar(-1), FromCompanies varchar(250), FromCompaniesDescriptionEn varchar(-1), FromCompaniesDescriptionAr nvarchar(-1), FromSites varchar(250), FromSitesDescriptionEn varchar(-1), FromSitesDescriptionAr nvarchar(-1), FromStores varchar(250), FromStoresDescriptionEn varchar(-1), FromStoresDescriptionAr nvarchar(-1), FromLocations varchar(250), FromLocationsDescriptionEn varchar(-1), FromLocationsDescriptionAr nvarchar(-1), FromRacks varchar(250), FromRacksDescriptionEn varchar(-1), FromRacksDescriptionAr nvarchar(-1), FromShelves varchar(250), FromShelvesDescriptionEn varchar(-1), FromShelvesDescriptionAr nvarchar(-1), FromBins varchar(250), FromBinsDescriptionEn varchar(-1), FromBinsDescriptionAr nvarchar(-1), ToCompanies varchar(250), ToCompaniesDescriptionEn varchar(-1), ToCompaniesDescriptionAr nvarchar(-1), ToSites varchar(250), ToSitesDescriptionEn varchar(-1), ToSitesDescriptionAr nvarchar(-1), ToStores varchar(250), ToStoresDescriptionEn varchar(-1), ToStoresDescriptionAr nvarchar(-1), ToLocations varchar(250), ToLocationsDescriptionEn varchar(-1), ToLocationsDescriptionAr nvarchar(-1), ToRacks varchar(250), ToRacksDescriptionEn varchar(-1), ToRacksDescriptionAr nvarchar(-1), ToShelves varchar(250), ToShelvesDescriptionEn varchar(-1), ToShelvesDescriptionAr nvarchar(-1), ToBins varchar(250), ToBinsDescriptionEn varchar(-1), ToBinsDescriptionAr nvarchar(-1), GroupByTypeID varchar(50), Landscape bit, CreatedUser int, CreatedDate datetime

## InvTransferStatus  (rows in demo: 11, SetupTableFlag)
Screens: Transfer Status / حالة التحويل
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## InvTransferStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Transfer Status Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FromCusts varchar(250), ToCusts varchar(250), FromSites varchar(250), FromStores varchar(250), ToSites varchar(250), ToStores varchar(250), Landscape bit

## InvTransferStatusTemp  (rows in demo: 0)
Screens: Transfer Status / حالة التحويل
Columns: ID int NOT NULL, CompanyID int, FromDate datetime, ToDate datetime, FromCusts int, FromCustFullNameEn nvarchar(500), FromCustFullNameAr nvarchar(510), ToCusts int, ToCustFullNameEn nvarchar(500), ToCustFullNameAr nvarchar(510), FromSites int, FromSiteFullNameEn nvarchar(500), FromSiteFullNameAr nvarchar(510), FromStores int, FromStoreFullNameEn nvarchar(500), FromStoreFullNameAr nvarchar(510), ToSites int, ToSiteFullNameEn nvarchar(500), ToSiteFullNameAr nvarchar(510), ToStores int, ToStoreFullNameEn nvarchar(500), ToStoreFullNameAr nvarchar(510), TransferCount int, MostTransferProductID int, RptID int

## InvTransferTemp  (rows in demo: 0)
Screens: Inventory Transfer Inquiry / استعلامات تحويل و نقل المواد
Columns: ID int NOT NULL, CompanyID int, RptID int, MaterialTransferID int, TransferCode varchar(50), TransferDate datetime, TransferStatusID varchar(50), TransferStatusDescriptionEn nvarchar(500), TransferStatusDescriptionAr nvarchar(500), ProductClassificationID int, ProductClassificationDescriptionEn nvarchar(500), ProductClassificationDescriptionAr nvarchar(500), ProductGroupID int, ProductGroupDescriptionEn nvarchar(500), ProductGroupDescriptionAr nvarchar(500), ProductCategoryID int, ProductCategoryDescriptionEn nvarchar(500), ProductCategoryDescriptionAr nvarchar(500), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(500), ProductDescriptionAr nvarchar(500), ProductTypeID varchar(50), ProductTypeDescriptionEn nvarchar(500), ProductTypeDescriptionAr nvarchar(500), Qty decimal(18,6), FromSiteID int, FromSiteDescriptionEn nvarchar(500), FromSiteDescriptionAr nvarchar(500), FromStoreID int, FromStoreDescriptionEn nvarchar(500), FromStoreDescriptionAr nvarchar(500), FromLocationID int, FromLocationDescriptionEn nvarchar(500), FromLocationDescriptionAr nvarchar(500), FromRackID int, FromRackDescriptionEn nvarchar(500), FromRackDescriptionAr nvarchar(500), FromShelfID int, FromShelfDescriptionEn nvarchar(500), FromShelfDescriptionAr nvarchar(500), FromBinID int, FromBinDescriptionEn nvarchar(500), FromBinDescriptionAr nvarchar(500), ToSiteID int, ToSiteDescriptionEn nvarchar(500), ToSiteDescriptionAr nvarchar(500), ToStoreID int, ToStoreDescriptionEn nvarchar(500), ToStoreDescriptionAr nvarchar(500), ToLocationID int, ToLocationDescriptionEn nvarchar(500), ToLocationDescriptionAr nvarchar(500), ToRackID int, ToRackDescriptionEn nvarchar(500), ToRackDescriptionAr nvarchar(500), ToShelfID int, ToShelfDescriptionEn nvarchar(500), ToShelfDescriptionAr nvarchar(500), ToBinID int, ToBinDescriptionEn nvarchar(500), ToBinDescriptionAr nvarchar(500)
Links: RptID -> InvTransferRpt.ID

## InvTransferTrans  (rows in demo: 0)
Screens: Inventory Transfer Trans / حركات تحويل المستودعات; Material Direct Transfer Trans / حركات تحويل المواد مباشرة; Material Transfer Request Trans / حركات طلب تحويل مواد; Material Transfer Send Trans / حركات إرسال تحويل المواد; Material Transfer Recieve Trans / حركات استلام تحويل المواد
Columns: ID int NOT NULL, CompanyID int, TransferID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ProductID int, InvDimensionID int, Qty decimal(18,6), AvailableQty decimal(18,6), SentQty decimal(18,6), RecievedQty decimal(18,6), MainUOMID int, SecondaryUOMQty decimal(18,6), SecondaryUOMID int, Amount decimal(18,6), NetTotal decimal(18,6), FromCompanyID int, FromSiteID int, FromStoreID int, FromLocationID int, FromRackID int, FromShelfID int, FromBinID int, ToCompanyID int, ToSiteID int, ToStoreID int, ToLocationID int, ToRackID int, ToShelfID int, ToBinID int, StockTypeID varchar(50), StockCustID int, StockID int, ReferenceQty decimal(18,6), ReferenceTransferredQty decimal(18,6), ReferenceRemainingQty decimal(18,6), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), NonStockReferenceTableName varchar(250), NonStockReferenceTableRecordID int, SalesOrderID int, SalesOrderTransID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: ProductID -> InvProducts.ID; StockTypeID -> InvStockTypes.ID; TransferID -> InvTransfer.ID

## InvUOM  (rows in demo: 45, SetupTableFlag)
Screens: UOM / وحدة القياس
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AllowedDecimal int

## InvUOMConversion  (rows in demo: 0, SetupTableFlag)
Screens: UOM Conversion / تحويل الوحدة
Columns: ID int NOT NULL, CompanyID int NOT NULL, UOMIDFrom int, Factor decimal(18,6), UOMIDTO int, Note nvarchar(510)
Links: UOMIDFrom -> InvUOM.ID; UOMIDTO -> InvUOM.ID

## InvUserProducts  (rows in demo: 0)
Screens: User Products / منتجات المستخدم
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr varchar(250), Type varchar(250), CustUserID int, UserID int, ProductID int, NumberOfVisited int, CreatedDate datetime

## InvUserProductsDesireType  (rows in demo: 3, SetupTableFlag)
Screens: User Products Desire Type / النوع المرغوب لمنتج العميل
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## MRPProposalStatus  (rows in demo: 3, SetupTableFlag)
Screens: MRP Status / حالة مقترح طلب المواد
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## MRPProposalTrans  (rows in demo: 0)
Screens: MR Proposal Trans / حركات مقترح طلب المواد
Columns: ID int NOT NULL, CompanyID int, ProposalID int, SelectFlag bit, ParentID int, ReferenceTypeID varchar(50), ReferenceDocumentID varchar(50), ReferenceRecordID varchar(50), RequiredDate datetime, ProductID int, RequiredQty decimal(18,6), UOMID int, ProposedTypeID varchar(50), ProposedDocumentID varchar(50), ProposedRecordID varchar(50), ProposedDate datetime, ProposedQty decimal(18,6), ConfirmedQty decimal(18,6), VendID int, ProductProcessID int, ValidateFlag bit, ValidateNote nvarchar(500), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, FromSiteID int, FromStoreID int, FromLocationID int, FromRackID int, FromShelfID int, FromBinID int, Note nvarchar(500)
Links: ProposalID -> MRPProposals.ID; ReferenceTypeID -> MRPReferenceTypes.ID

## MRPProposalTypes  (rows in demo: 4, SetupTableFlag)
Screens: MRP Proposal Types / أنواع مقترح طلب المواد
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## MRPProposals  (rows in demo: 0)
Screens: MRP / اقتراح طلب مواد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StatusID varchar(20), MRPDate datetime, CheckReOrderQty bit, CheckSalesOrders bit, CheckManufacturingOrders bit, CheckProjectOrders bit, CheckServiceOrders bit, CheckSalesPlan bit, CheckNonReferenced bit, ProposePurchase bit, ProposeTransfeer bit, ProposeManufacturing bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## MRPReferenceTypes  (rows in demo: 4, SetupTableFlag)
Screens: MRP Reference Types / أنواع مرجع مقترح طلب المواد
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## Procedures
InvClosing_Calculate
InvClosing_Cancel
InvClosing_Clear
InvClosing_Create
InvClosing_Delete
InvClosing_Fetch
InvClosing_FinalApprove
InvClosing_FirstApprove
InvClosing_Prepare
InvClosing_Reject
InvClosing_Return
InvClosing_ReturnBeginStep
InvClosing_ReturnLastStep
InvClosing_Reverse
InvClosing_Revoke
InvCostReCalculation_Calculate
InvCostReCalculation_Clear
InvCostReCalculation_Create
InvCostReCalculation_Delete
InvCostReCalculation_FinalApprove
InvCostReCalculation_FinalApprove_OLD01022021
InvCostReCalculation_FirstApprove
InvCostReCalculation_Reject
InvCostReCalculation_Return
InvCostReCalculation_ReturnBeginStep
InvCostReCalculation_ReturnLastStep
InvCostReCalculation_Reverse
InvCostReCalculation_Revoke
InvCostReCalculation_Validate
InvCostRecalculation_FinalApprove_OLD01022021Tawi
InvCountingTrans_Create
InvCountingTrans_Validate
InvCounting_Clear
InvCounting_Complete
InvCounting_Create
InvCounting_Delete
InvCounting_Fetch
InvCounting_FetchOnHand
InvCounting_FinalApprove
InvCounting_FirstApprove
InvCounting_Prepare
InvCounting_Reject
InvCounting_Return
InvCounting_ReturnBeginStep
InvCounting_ReturnLastStep
InvCounting_Reverse
InvCounting_Revoke
InvCounting_Start
InvCounting_Validate
InvFPJournalRpt_Create
InvFPJournalTrans_Create
InvFPJournal_Calculate
InvFPJournal_Clear
InvFPJournal_Create
InvFPJournal_Delete
InvFPJournal_Fetch
InvFPJournal_FinalApprove
InvFPJournal_FirstApprove
InvFPJournal_Reject
InvFPJournal_Return
InvFPJournal_ReturnBeginStep
InvFPJournal_ReturnLastStep
InvFPJournal_Reverse
InvFPJournal_Revoke
InvFPJournal_Validate
InvJournalReturnRpt_Create
InvJournalReturnTrans_Create
InvJournalReturns_Clear
InvJournalReturns_Create
InvJournalReturns_Delete
InvJournalReturns_Fetch
InvJournalReturns_FinalApprove
InvJournalReturns_FinalApprove_old
InvJournalReturns_FirstApprove
InvJournalReturns_Reject
InvJournalReturns_Return
InvJournalReturns_ReturnBeginStep
InvJournalReturns_ReturnLastStep
InvJournalReturns_Reverse
InvJournalReturns_Revoke
InvJournalReturns_Validate
InvJournalRpt_Create
InvJournalTrans_Create
InvJournal_CopyFrom
InvJournal_Create
InvJournal_CreateVoucher
InvJournal_Delete
InvJournal_FinalApprove
InvJournal_FinalApprove_old
InvJournal_FirstApprove
InvJournal_Reject
InvJournal_Return
InvJournal_ReturnBeginStep
InvJournal_ReturnLastStep
InvJournal_Reverse
InvJournal_Reverse_Check
InvJournal_Revoke
InvJournal_Validate
InvMRRelease_Create
InvMRRelease_Fetch
InvMRRelease_Release
InvMR_Create
InvMR_Send
InvMaterialRequisitionTrans_Create
InvMaterialRequisitionTrans_GenerateProduct
InvMaterialRequisitions_Approval
InvMaterialRequisitions_Create
InvMaterialRequisitions_CreateAcknowledge
InvMaterialRequisitions_Delete
InvMaterialRequisitions_DepartmentApproved
InvMaterialRequisitions_FinalApprove
InvMaterialRequisitions_FirstApprove
InvMaterialRequisitions_GenerateProducts
InvMaterialRequisitions_Reject
InvMaterialRequisitions_Return
InvMaterialRequisitions_ReturnBeginStep
InvMaterialRequisitions_ReturnLastStep
InvMaterialRequisitions_Reverse
InvMaterialRequisitions_Revoke
InvMaterialRequisitions_Validate
InvMatrixTemp_Apply
InvMatrixTemp_Create
InvMatrixTemp_Fetch
InvMatrix_Clear
InvMatrix_Create
InvMatrix_Delete
InvMatrix_FinalApprove
InvMatrix_FirstApprove
InvMatrix_GenerateProducts
InvMatrix_GenerateProducts_B
InvMatrix_GenerateProducts_Backup
InvMatrix_Reject
InvMatrix_Return
InvMatrix_ReturnBeginStep
InvMatrix_ReturnLastStep
InvMatrix_Reverse
InvMatrix_Revoke
InvMatrix_Validate
InvPrintBarCodeRpt_Create
InvProductBatches_Create
InvProductBatchsTemp_Create
InvProductContactCodes_CreateAutomatic
InvProductKits_Copy
InvProductMissingQtyRpt_Create
InvProductNonStockOpeningTrans_Create
InvProductNonStockOpening_Clear
InvProductNonStockOpening_Create
InvProductNonStockOpening_Create_Backup
InvProductNonStockOpening_FinalApprove
InvProductNonStockOpening_FirstApprove
InvProductNonStockOpening_Reject
InvProductNonStockOpening_Validate
InvProductOpeningRpt_Create
InvProductOpening_ClearBatches
InvProductOpening_ClearProducts
InvProductOpening_ClearSerials
InvProductOpening_Create
InvProductOpening_CreateBatches
InvProductOpening_CreateProduct
InvProductOpening_CreateSerials
InvProductOpening_Delete
InvProductOpening_FinalApprove
InvProductOpening_FirstApprove
InvProductOpening_Reject
InvProductOpening_Return
InvProductOpening_ReturnBeginStep
InvProductOpening_ReturnLastStep
InvProductOpening_Reverse
InvProductOpening_Revoke
InvProductOpening_Validate
InvProductSafetyStockSummary_Batch
InvProductSafetyStockSummary_Dashboard
InvProductSafetyStockSummary_Open
InvProductSerialReplacement_Create
InvProductSerialReplacement_FinalApprove
InvProductSerialStatusChanges_Create
InvProductSerialStatusChanges_FinalApprove
InvProductSerialTempTrans_CreateAutomatic
InvProductSerialTemp_ClearSerials
InvProductSerialTemp_Create
InvProductSerialTemp_CreateAutomatic
InvProductSerialTemp_CreateSerials
InvProductSerialTemp_FetchBarcode
InvProductSerialTemp_FetchSN
InvProductSerialTemp_FetchSerials
InvProductSerialTemp_FetchSerials_Backup
InvProductSerialTemp_ValidateImportedSerials
InvProductSerials_Create
InvProductSerials_Create_NEW
InvProductStockQtyBalanceRpt_Create
InvProductStockQtyLedgerRpt_Create
InvProductStockQtyReservation_Reserve
InvProductStockQtyReservation_UnReserve
InvProductStockQtyTransBatches_Create
InvProductStockQtyTransDetails_CreateAutomatic
InvProductStockQtyTransDetails_CreateAutomatic_NEW
InvProductStockQtyTransSerials_Create
InvProductStockQtyTransSerials_Create_NEW
InvProductStockQty_Create
InvProductStockQty_Create_NEW
InvProduct_GenerateBarcode
InvProduct_GenerateBarcode_All
InvProductsDayEndRpt_Create
InvProductsDayEndTransRpt_Create
InvProducts_Create
InvProducts_CreateAutomatic
InvProducts_Delete
InvProducts_FinalApprove
InvProducts_FirstApprove
InvProducts_GetCosting
InvProducts_GetCosting_NEW
InvProducts_Open
InvProducts_Reject
InvProducts_Return
InvProducts_ReturnBeginStep
InvProducts_ReturnLastStep
InvProducts_Reverse
InvProducts_Revoke
InvProducts_Validate
InvQualityOrder_CLear
InvQualityOrder_Create
InvQualityOrder_Fetch
InvQualityOrder_FinalApprove
InvReservations_Create
InvReservations_CreateAutomatic
InvReservations_PostAutomatic
InvReservations_ProposeAutomatic
InvReservations_RejectAutomatic
InvReservations_RevokeAutomatic
InvReservations_ValidateAutomatic
InvStockAgingRpt_Create
InvStockAgingRpt_Create_old
InvTransactionSummaryRpt_Create
InvTransferExtraCostTrans_Create
InvTransferOrderTrans_Create
InvTransferOrders_Clear
InvTransferOrders_Create
InvTransferOrders_CreateSalesDelivery
InvTransferOrders_Fetch
InvTransferOrders_FinalApprove
InvTransferOrders_FirstApprove
InvTransferOrders_Reject
InvTransferOrders_Revoke
InvTransferOrders_Validate
InvTransferPlanProducts_SelectAll
InvTransferPlanProducts_UnSelectAll
InvTransferPlanStores_SelectAll
InvTransferPlanStores_UnSelectAll
InvTransferPlanTrans_Create
InvTransferPlanTrans_FillTransferQty
InvTransferPlans_Clear
InvTransferPlans_Create
InvTransferPlans_Delete
InvTransferPlans_FinalApprove
InvTransferPlans_FirstApprove
InvTransferPlans_Prepare
InvTransferPlans_Propose
InvTransferPlans_Reject
InvTransferPlans_Return
InvTransferPlans_ReturnBeginStep
InvTransferPlans_ReturnLastStep
InvTransferPlans_Reverse
InvTransferPlans_Revoke
InvTransferPlans_Validate
InvTransferRequest_Create
InvTransferRequest_Recieve
InvTransferRequest_Request
InvTransferRequest_ReturnBeginStep
InvTransferRequest_Send
InvTransferRequest_Validate
InvTransferRpt_Create
InvTransferStatusRpt_Create
InvTransferTrans_Create
InvTransferTrans_Recieve_Create
InvTransferTrans_Recieve_Validate
InvTransferTrans_Request_Create
InvTransferTrans_Request_Validate
InvTransferTrans_Send_Create
InvTransferTrans_Transfer_Create
InvTransferTrans_Transfer_Validate
InvTransferTrans_Validate
InvTransfer_Clear
InvTransfer_Create
InvTransfer_Delete
InvTransfer_Fetch
InvTransfer_FetchSerials
InvTransfer_FinalApprove
InvTransfer_FinalApprove_OLD2
InvTransfer_FinalApprove_Old
InvTransfer_FirstApprove
InvTransfer_Prepared
InvTransfer_ReCreate
InvTransfer_Reject
InvTransfer_Return
InvTransfer_ReturnBeginStep
InvTransfer_ReturnLastStep
InvTransfer_Reverse
InvTransfer_Revoke
InvTransfer_Validate
MRPProposalTrans_Split
MRPProposals_Confirm
MRPProposals_Create
MRPProposals_Delete
MRPProposals_FinalApprove
MRPProposals_FirstApprove
MRPProposals_Propose
MRPProposals_Propose1
MRPProposals_Validate
