# Triosuite module: Retail

Tables: 42 · procedures: 41

## RetailBranchesKpiRpt  (rows in demo: 0, MasterTableFlag)
Screens: Branches KPI Prerequisite / متطلبات مؤشر الأداء الرئيسي للفروع
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, InvoiceID int, CustID int, SalesManID int, DueDate date, SiteID int, StoreID int, SalesInvoiceStatusID varchar(50)

## RetailBranchesKpiTemp  (rows in demo: 0)
Screens: RetailBranchesKpiTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, Code varchar(50), SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), CustID int, Telephone varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTransTotal decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), SalesInvoiceDueDate datetime, SiteID int, SiteNameEn nvarchar(510), SiteNameAr nvarchar(510), StoreID int, StoreNameEn nvarchar(500), StoreNameAr nvarchar(500), SalesManID int, SalesManEn varchar(250), SalesManAr varchar(250), PaymentAmount decimal(18,6), Qty decimal(18,6), TotalAmount decimal(18,6), MainCurrencyTotalAmount decimal(18,6), ReturnAmount decimal(18,6), TotalCost decimal(18,6), Margin decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: RptID -> RetailBranchesKpiRpt.ID

## RetailCategories  (rows in demo: 6, SetupTableFlag)
Screens: Retail Categories / 
Columns: ID int NOT NULL, CompanyID int, ParentCategoryID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Seq int, CategoryImage varbinary, Positions varchar(500), ProductQuery varchar(500), BackColor int

## RetailDivisionTableStatus  (rows in demo: 2, SetupTableFlag)
Screens: Retail Division Table Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Active bit, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## RetailDivisionTables  (rows in demo: 1, MasterTableFlag)
Screens: Branch Tables / طاولات الافرع
Columns: ID int NOT NULL, CompanyID int, Active bit, SalesDivisionID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), TableStatusID varchar(50), NumberOfSeats int, ForFamilyFlag bit, TableImage varbinary, BackColor int, Note nvarchar(3000)

## RetailInvoiceTypes  (rows in demo: 2, SetupTableFlag)
Screens: Retail Invoice Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## RetailInvoicesTemp  (rows in demo: 0)
Screens: RetailInvoicesTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CustDescriptionEn nvarchar(510), CustDescriptionAr nvarchar(510), TaxNumber varchar(50), SalesManID int, SalesManDescriptionEn varchar(250), SalesManDescriptionAr varchar(250), SalesInvoiceCode varchar(50), SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), SalesOrderCode varchar(50), ProductGroupID int, ProductGroupDescriptionEn nvarchar(510), ProductGroupDescriptionAr nvarchar(510), ProductID int, ProductCode varchar(50), ProductDescriptionEn nvarchar(510), ProductDescriptionAr nvarchar(510), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), ReturnQty decimal(18,6), UOMID int, UOMDescriptionEn nvarchar(510), UOMDescriptionAr nvarchar(510), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), ExchangeRate decimal(18,6), POS int, SiteID int, SiteDescriptionEn nvarchar(510), SiteDescriptionAr nvarchar(510), StoreID int, StoreDescriptionEn nvarchar(510), StoreDescriptionAr nvarchar(510), LocationID int, RackID int, ShelfID int, BinID int, Note nvarchar(510)

## RetailParameter  (rows in demo: 1, SetupTableFlag)
Screens: Retail Parameter / متغيرات البيع بالتجزئه
Columns: ID int NOT NULL, CompanyID int, CashCustID int, LoyaltyPointsPerCurrency int, MandatoryTable bit, Kitchen bit, GiftCardMenuID int, DiscountPromotionFromTax bit, ServiceChargesPercentage decimal(6,3), ServiceChargesProductID int, InvoicePromotionProcedure varchar(255), ApplyPromotionProcedure varchar(255), ClearPromotionProcedure varchar(255), InvoiceSaveProcedure varchar(255), InvoicePrintProcedure varchar(255), InvoiceVoidProcedure varchar(255), InvoicePostingProcedure varchar(255), IgnoreInvoiceProcedureError bit, SalesInvoiceSeqID int, RetailCashBookSeqID int, ReturnInvoiceSeqID int, LoyaltyCardSeqID int, SalesManMenuID int, ReceiptMethodsQuery varchar(-1), POSQuery varchar(-1), SalesMenQuery varchar(-1), BranchTablesQuery varchar(-1), CustomerQuery varchar(-1), CustomerFilterQuery varchar(-1), CustomerMenuID int, UOMQuery varchar(-1), SalesInvoiceFormID int, SalesInvoiceReportID int, SalesInvoiceReportFilter varchar(500), AutomaticPrinting bit, SalesInvoiceReportQuery varchar(-1), DirectPrint bit, ShowRetailButtons bit, DeliveryFeesLedgerAccountID int, DeliveryFeeProductID int, InvoiceEmailSettingID int, InvoiceEmailTemplateID int

## RetailPayments  (rows in demo: 0)
Screens: Retail Payments / مدفوعات مبيعات التجزئة
Columns: ID int NOT NULL, CompanyID int, RetailSalesInvoiceID int, SalesDivisionID int, Amount decimal(18,6), CashReceiptAmount decimal(18,6), CashReturnedAmount decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountID int, ReceiptAccountCode varchar(50), ReceiptTypeID int, CardNumber nvarchar(500), CouponID int, LoyalityCardID int, LoyaltyPoints decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentDate datetime, CashierID int, CashBookID int, PostInvoiceID int, PostInvoiceTransID int, Note nvarchar(500), CreatedUser int, CreatedDate datetime
Links: RetailSalesInvoiceID -> RetailSalesInvoices.ID

## RetailPosLogs  (rows in demo: 6)
Screens: Retail POS Logs / 
Columns: ID int NOT NULL, CompanyID int, RetailPosLogStatusID varchar(50), CashierID int, PosID int, Date datetime, DeviceType nvarchar(500), DeviceMacAddress nvarchar(500), UserID int

## RetailPostInvoiceStatus  (rows in demo: 5, SetupTableFlag)
Screens: Retail Post Invoices Status / حاله اغلاق فواتير التجزئه
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## RetailPostInvoiceTrans  (rows in demo: 0)
Screens: Retail Post Invoice Trans / حركات اغلاق فواتير التجزئه
Columns: ID int NOT NULL, CompanyID int, PostInvoiceID int, InvoiceTypeID varchar(50), TransDate datetime, CustID int, SiteID int, StoreID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), NetTotalAfterTax decimal(18,6), CashAmount decimal(18,6), CardAmount decimal(18,6), GiftAmount decimal(18,6), LoyaltyAmount decimal(18,6), ReturnedAmount decimal(18,6), DebitAmount decimal(18,6), RetailSalesInvoiceID int, SalesInvoiceID int, RetailReturnInvoiceID int, SalesReturnID int, SalesDivisionID int, LedgerVoucherID varchar(50), Note nvarchar(500), ErrorNote varchar(50)
Links: PostInvoiceID -> RetailPostInvoices.ID

## RetailPostInvoices  (rows in demo: 0)
Screens: Retail Post Invoices / اغلاق فواتير التجزئه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StatusID varchar(50), TransDate datetime, Note nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, IgnoreErrorInvoices bit
Links: StatusID -> RetailPostInvoiceStatus.ID; StatusID -> RetailPostInvoiceStatus.ID

## RetailPrintBarCode  (rows in demo: 0, MasterTableFlag)
Screens: Printing BarCode Prerequisites / طباعة الباركود بالشروط المسبقة
Columns: ID int NOT NULL, CompanyID int, FromProductID int, ToProductID int

## RetailReturnInvoice  (rows in demo: 0)
Screens: Retail Returns Invoice / فواتير مردود التجزئة
Columns: ID int NOT NULL, CompanyID int, RetailSalesInvoiceID int, CustID int, Code varchar(50), ReturnInvoiceStatusID varchar(50), ReturnDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesDivisionID int, POSID int, SiteID int, StoreID int, PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode varchar(50), PaymentAccountID int, CouponID int, ExpiryDate datetime, InvoiceAmount decimal(18,6), ReturnedAmount decimal(18,6), CashierID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyReturnedAmount decimal(18,6), PostInvoiceID int, SalesInvoiceID int, SalesReturnID int, CashBookID int, IntermediateLedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(3000)
Links: StoreID -> InvStores.ID

## RetailReturnInvoiceTrans  (rows in demo: 0)
Screens: Retail Return Invoice Trans / فواتير مرتجعات التجزئة
Columns: ID int NOT NULL, CompanyID int, RetailReturnInvoiceID int, RetailSalesInvoiceID int, RetailSalesInvoiceTransID int, SalesInvoiceID int, SalesInvoiceTransID int, PostInvoiceID int, PostInvoiceTransID int, SalesReturnID int, SalesReturnTransID int, Returned bit, ProductID int, Qty decimal(18,6), AmountOriginal decimal(18,6), QtyOriginal decimal(18,6), QtyReturned decimal(18,6), QtyRemaining decimal(18,6), UOMID int, NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), NetTotalAfterDiscount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), DiscountPerUnitOriginal decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainUOMConversion int, MainUOMQty decimal(18,6), MainCurrencyCostTotal decimal(18,6), PenaltyAmount decimal(18,6), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), BatchID int
Links: BatchID -> InvProductBatches.ID; ProductID -> InvProducts.ID; RetailReturnInvoiceID -> RetailReturnInvoice.ID

## RetailSalesDelivery  (rows in demo: 0, MasterTableFlag)
Screens: Retail Sales Delivery / توصيل مبيعات التجزئة
Columns: ID int NOT NULL, CompanyID int, SalesDeliveryDate datetime, SalesDeliveryTime datetime, SalesDeliveryStatusID varchar(50), RetailSalesInvoiceID int, CustID int, CustLocationID int, CashierID int, SalesManID int, VehicleID int, DriverID int, Amount decimal(18,6), CurrencyID varchar(4), CashOnDelivery bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500), SecretCode varchar(255)

## RetailSalesDeliveryAddresses  (rows in demo: 0)
Screens: Delivery Addresses / عناوين التوصيل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MinimumInvoiceAmountForFreeDelivery decimal(18,6), DeliveryFeesAmount decimal(18,6), DeliveryDuration nvarchar(500)

## RetailSalesDeliveryStatus  (rows in demo: 5, SetupTableFlag)
Screens: Retail Sales Delivery Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## RetailSalesInvoiceDiscountTrans  (rows in demo: 0)
Screens: Retail Sales Invoice Discount Trans / حركات خصم فاتورة مبيعات التجزئة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), DiscountAmount decimal(18,6), DiscountPercentage decimal(18,6), CashDiscount bit, RetailSalesInvoiceID int, RetailSalesInvoiceTransID int, ReferenceDiscountID int

## RetailSalesInvoiceInsurance  (rows in demo: 0)
Screens: Retail Sales Invoice Insurance / تأمين فاتورة مبيعات التجزئة
Columns: ID int NOT NULL, CompanyID int, RetailSalesInvoiceID int, InsuranceCustID int, InsuranceContractID int, InsuranceMemberNo varchar(255), InsuranceConfirmationNo varchar(255), CustomerPercentage decimal(18,0), CompanyPercentage decimal(18,0), MainCurrencyTotalCompanyAmount decimal(18,6), MainCurrencyTotalCustomerAmount decimal(18,6), TotalCompanyAmount decimal(18,6), TotalCustomerAmount decimal(18,6)

## RetailSalesInvoiceLogs  (rows in demo: 0)
Screens: Retail Sales Invoice Logs / تسجيلات فاتورة المبيعات بالتجزئة
Columns: ID int NOT NULL, CompanyID int, RetailSalesInvoiceID int, Date datetime, RetailSalesInvoiceStatus varchar(50), SalesMan int, Note varchar(100)

## RetailSalesInvoiceOrderReferences  (rows in demo: 0)
Screens: Retail Sales Invoice Order References / مراجع طلب فاتورة مبيعات التجزئة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## RetailSalesInvoiceOrderTypes  (rows in demo: 4, SetupTableFlag)
Screens: RetailSalesInvoiceOrderTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## RetailSalesInvoiceProductTransactionTypes  (rows in demo: 3, SetupTableFlag)
Screens: RetailSalesInvoiceProductTransactionTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(3000)

## RetailSalesInvoicePromotions  (rows in demo: 0)
Screens: Retail Sales Invoice Promotions / العروض فواتير مبيعات التجزئة
Columns: ID int NOT NULL, CompanyID int, RuleID int, RetailSalesInvoiceID int, RetailSalesInvoiceTransID int, SalesInvoiceTransID int, PromotionID int, PromotionTypeID varchar(20), SelectFlag bit, ProductID int, Qty decimal(18,8), Amount decimal(18,8), DiscountPercentage decimal(18,8), DiscountAmount decimal(18,8), BenefitID int, BenefitTypeID varchar(50), ProductGroupID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), MinimumQty decimal(18,6), BenefitQty decimal(18,6), PromotionNote varchar(-1), RuleProductID int, RuleProductGroupID int, TotalLoyaltyPoints decimal(18,6)

## RetailSalesInvoiceStatus  (rows in demo: 9, SetupTableFlag)
Screens: Retail Sales Invoice Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## RetailSalesInvoiceStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Retail Sales Invoice Status Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, SalesInvoiceStatusID varchar(50), SalesDivisions varchar(250), SalesDivisionsDescriptionEn nvarchar(-1), SalesDivisionsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn nvarchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn nvarchar(-1), StoresDescriptionAr nvarchar(-1), Casheirs varchar(250), CasheirsDescriptionEn nvarchar(-1), CasheirsDescriptionAr nvarchar(-1), POS int, TableID int

## RetailSalesInvoiceStatusTemp  (rows in demo: 0)
Screens: Retail Sales Invoice Status Report / تقرير حالة فواتير مبيعات التجزئة
Columns: ID int NOT NULL, CompanyID int, RptID int, SalesInvoiceDate date, SalesInvoiceStatusID varchar(50), SalesDivisionID varchar(255), TableID varchar(255), POSID varchar(255), CasheirID varchar(255), SiteID varchar(255), StoreID varchar(255), NetTotalBeforeDiscount decimal(18,6), DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), Note nvarchar(510)

## RetailSalesInvoiceTrans  (rows in demo: 2)
Screens: Retail Sales Invoice Trans / حركات فاتورة مبيعات بالتجزئة
Columns: ID int NOT NULL, CompanyID int, RetailSalesInvoiceID int, PromotionID int, TransactionTypeID varchar(250), ServiceChargeProduct bit, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, Amount decimal(18,6), AdditionsTotalAmount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountPercentage decimal(18,6), DiscountPerUnit decimal(18,6), PromotionDiscount decimal(18,6), PromotionDiscountPercentage decimal(18,6), TotalPromotion decimal(18,6), CashDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxPercentage decimal(6,3), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), ProductKitID int, BatchID int, ReturnedQty decimal(18,6), ReturnQty decimal(18,6), PromotionReferenceID int, PromotionNote varchar(1500), InsuranceProductGroupID int, DiscountCustomerPercentage decimal(6,3), DiscountCompanyPercentage decimal(6,3), CustomerAmount decimal(18,6), CompanyAmount decimal(18,6), CustomerDiscountAmount decimal(18,6), CompanyDiscountAmount decimal(18,6), InsuranceNote nvarchar(500), Note nvarchar(1000), SalesInvoiceID int, SalesInvoiceTransID int, PostInvoiceID int, PostInvoiceTransID int, SendToKitchen bit, KitchenPrinter varchar(255)
Links: BatchID -> InvProductBatches.ID; ProductID -> InvProducts.ID; PostInvoiceID -> RetailPostInvoices.ID; PostInvoiceTransID -> RetailPostInvoiceTrans.ID; RetailSalesInvoiceID -> RetailSalesInvoices.ID; SalesInvoiceID -> SalesInvoices.ID; SalesInvoiceTransID -> SalesInvoiceTrans.ID

## RetailSalesInvoiceTransBatches  (rows in demo: 0)
Screens: Product Batches / دفعات المنتج
Columns: ID int NOT NULL, CompanyID int, RetailSalesInvoiceID int, RetailSalesInvoiceTransID int, ProductID int, ExpiryDate datetime, BatchCode varchar(50), Qty int

## RetailSalesInvoiceTransDetails  (rows in demo: 0)
Screens: RetailSalesInvoiceTransDetails / 
Columns: ID int NOT NULL, CompanyID int, RetailSalesInvoiceID int, RetailSalesInvoiceTransID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Qty decimal(18,6), UOMID int, Amount decimal(18,6), TotalAmount decimal(18,6), Note nvarchar(1000)

## RetailSalesInvoiceTransKit  (rows in demo: 0)
Screens: Retail Sales Invoice Trans Kit / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SalesInvoiceID int, RetailSalesInvoiceTransID int, RetailSalesInvoiceID int, ProductID int, ProductKitID int, SubProductID int, QtyFactor decimal(18,6), QtyEstimated decimal(18,6), Qty decimal(18,6), UOMID int, MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainUOMReturnQty decimal(18,6), Note nvarchar(500)

## RetailSalesInvoiceTransSerials  (rows in demo: 0)
Screens: Product Serial / تسلسل المخزون
Columns: ID int NOT NULL, CompanyID int, RetailSalesInvoiceID int, RetailSalesInvoiceTransID int, ProductID int, SN varchar(250)

## RetailSalesInvoice_RPT  (rows in demo: 0)
Screens: Retail Sales Incvoice Prerequiset / 
Columns: ID int NOT NULL, CompanyID int, CasheirID int, ZReport bit, XReport bit, StartDate datetime, EndDate datetime

## RetailSalesInvoice_Temp  (rows in demo: 0)
Screens: Retail Sales Invoive Report / 
Columns: ID int NOT NULL, CompanyID int, CasheirID int, ZReport bit, XReport bit, StartDate datetime, EndDate datetime

## RetailSalesInvoices  (rows in demo: 1)
Screens: Retail Sales Invoices / فواتير مبيعات التجزئة
Columns: ID int NOT NULL, CompanyID int, SalesInvoiceDate datetime, DeliveryTime datetime, DeliveryDate datetime, CashOnDelivery bit, SalesInvoiceStatusID varchar(50), Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CustID int, OrderTypeID varchar(50), OrderReferenceID int, CountryID varchar(5), State varchar(50), CityID int, Street varchar(50), PostCode varchar(50), DeliveryAddress varchar(255), CustLocationID int, TaxGroupID int, SalesDivisionID int, OrderNumber int, POSCode varchar(255), ReferenceCode varchar(255), TableID varchar(250), POSID int, SiteID int, StoreID int, SalesManID int, CashierID int, CashBookID int, ServiceCharge bit, NetTotalBeforeDiscount decimal(18,6), DiscountCodeID int, DiscountTransTotal decimal(18,6), PromoDiscountPercent decimal(18,6), PromoDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), PromoLoyalty decimal(18,6), LoyaltyCardCode varchar(250), LoyaltyPoints decimal(18,6), LoyaltyPointsValue decimal(18,6), PromotionApplied bit, PostInvoiceID int, PostInvoiceTransID int, PostedToSalesInvID int, SalesInvoiceID int, LedgerVoucherID varchar(50), ProductCode varchar(50), CreatedSource varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(500), DeliveryMapURL varchar(255), TipAmount varchar(255)
Links: CashierID -> Cashiers.ID; CustID -> CustTable.ID; StoreID -> InvStores.ID; LoyaltyCardCode -> SalesLoyaltyCards.CardCode; PostInvoiceID -> RetailPostInvoices.ID; OrderReferenceID -> RetailSalesInvoiceOrderReferences.ID; OrderTypeID -> RetailSalesInvoiceOrderTypes.ID; SalesInvoiceID -> SalesInvoices.ID

## RetailSalesInvoicesPromotionLogs  (rows in demo: 0)
Screens: Promotion Logs / تسجيلات العروض
Columns: ID int NOT NULL, CompanyID int, SalesInvoiceDate datetime, SalesInvoiceStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SiteID int, StoreID int, NetTotalBeforeDiscount decimal(18,6), DiscountTransTotal decimal(18,6), PromoDiscountPercent decimal(18,6), PromoDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), SalesInvoiceID int, CreatedUser int, CreatedDate datetime, Note nvarchar(3000), RatilPromotionID int

## RetailSalesInvoicesRpt  (rows in demo: 0, MasterTableFlag)
Screens: Sales Invoices Prerequisite / متطلبات فواتير المبيعات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, CustGroups varchar(250), CustGroupsDescriptionEn varchar(-1), CustGroupsDescriptionAr nvarchar(-1), Customers varchar(250), CustomersDescriptionEn varchar(-1), CustomersDescriptionAr nvarchar(-1), SalesMans varchar(250), SalesMansDescriptionEn varchar(-1), SalesMansDescriptionAr nvarchar(-1), SalesOrderID int, SalesDeliveryID int, SalesInvoiceID int, SalesInvoiceStatus varchar(250), SalesInvoiceStatusDescriptionEn varchar(-1), SalesInvoiceStatusDescriptionAr nvarchar(-1), ProductGroups varchar(250), ProductGroupsDescriptionEn varchar(-1), ProductGroupsDescriptionAr nvarchar(-1), Products varchar(250), ProductsDescriptionEn varchar(-1), ProductsDescriptionAr nvarchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr nvarchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr nvarchar(-1), OrgID int, POS int

## RetailSalesInvoicesTemp  (rows in demo: 0)
Screens: RetailSalesInvoicesTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, CustGroupID int, CustGroupDescriptionAr nvarchar(510), CustGroupDescriptionEn nvarchar(510), CustID int, CustCode varchar(50), CustDescriptionEn nvarchar(510), CustDescriptionAr nvarchar(510), TaxNumber varchar(50), SalesInvoiceCode varchar(50), ProductGroupID int, ProductGroupDescriptionEn nvarchar(510), ProductGroupDescriptionAr nvarchar(510), ProductCode varchar(50), ProductDescriptionEn nvarchar(510), ProductDescriptionAr nvarchar(510), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty decimal(18,6), ReturnQty decimal(18,6), UOMID int, Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), DiscountPerUnit decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), POS int, SiteID int, SiteDescriptionEn nvarchar(510), SiteDescriptionAr nvarchar(510), StoreID int, StoreDescriptionEn nvarchar(510), StoreDescriptionAr nvarchar(510), Note nvarchar(510), SalesInvoiceDescriptionEn nvarchar(510), SalesInvoiceDescriptionAr nvarchar(510), CasheirID int, ProductID int
Links: RptID -> RetailSalesInvoicesRpt.ID

## RetailUserPOS  (rows in demo: 2, MasterTableFlag)
Screens: Retail User POS / مستخدم التجزئة نقاط البيع
Columns: ID int NOT NULL, CompanyID int, Active bit, UserID int, PosID int, UserRoleID int, DefaultRecord bit, Note nvarchar(1000), CreatedUser int, CreatedDate datetime
Links: UserRoleID -> RetailUserRoles.ID

## RetailUserRoles  (rows in demo: 1, MasterTableFlag)
Screens: Retail Users Roles / أدوار مستخدمي التجزئة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), MaximumDiscount decimal(18,6), OpenCloseFlag bit, CanChangePrice bit, CanDeleteLine bit, AllowVoid bit

## Procedures
RetailBranchesKpiRpt_Create
RetailInvoice_ApplyPromotions
RetailInvoice_ClearPromotions
RetailInvoice_InsertPromotions
RetailPostInvoices_Clear
RetailPostInvoices_Create
RetailPostInvoices_Fetch
RetailPostInvoices_FinalApprove
RetailPostInvoices_FirstApprove
RetailPostInvoices_Reject
RetailReturnInvoiceTrans_Create
RetailReturnInvoice_Clear
RetailReturnInvoice_Create
RetailReturnInvoice_Fetch
RetailReturnInvoice_FinalApprove
RetailReturnInvoice_FirstApprove
RetailReturnInvoice_PostAutomatic
RetailReturnInvoice_Reject
RetailSalesDelivery_FinalApprove
RetailSalesInvoiceStatusRpt_Create
RetailSalesInvoiceTrans_Create
RetailSalesInvoiceTrans_Create_OLD
RetailSalesInvoice_CreateEndDate
RetailSalesInvoice_CreateEndDay
RetailSalesInvoice_CreateInsurance
RetailSalesInvoicesPrint_PostAutomatic_old
RetailSalesInvoicesPromotionLogs_CreateAutomatic
RetailSalesInvoicesRpt_Create
RetailSalesInvoices_Clear
RetailSalesInvoices_Create
RetailSalesInvoices_Create_OLD
RetailSalesInvoices_FirstApprove
RetailSalesInvoices_GetProduct
RetailSalesInvoices_InsuranceCalculate
RetailSalesInvoices_PostAutomatic
RetailSalesInvoices_Print
RetailSalesInvoices_Print_POS
RetailSalesInvoices_Reject
RetailSalesInvoices_Validation
RetailSalesInvoices_Validation_POS
RetailSalesInvoices_Void
