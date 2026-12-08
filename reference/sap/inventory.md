# SAP reference — Inventory

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 70

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| ABC Analysis for Cycle Counting | TR | MIBC |
| Analyze Stock in Date Range | SAPUI5 | ui.s2p.mm.im.stockindaterange |
| Change Physical Inventory Count | TR | MI05 |
| Change Physical Inventory Document | TR | MI02 |
| Change Reservation | TR | MB22 |
| Create PI Documents | TR | MI31 |
| Create PI Documents | TR | MIE1 |
| Create PI Documents | TR | MIK1 |
| Create PI Documents | TR | MIM1 |
| Create PI Documents | TR | MIO1 |
| Create PI Documents | TR | MIQ1 |
| Create PI Documents | TR | MIV1 |
| Create PI Documents | TR | MIW1 |
| Create Physical Inventory Documents | SAPUI5 | ui.s2p.mm.im.pi.create.mass |
| Create Reservation | TR | MB21 |
| Create Single PI Document | TR | MI01 |
| Cycle Counting | SAPUI5 | ui.s2p.mm.im.pi.cyc.maintain |
| Dead Stock Analysis | SAPUI5 | ui.s2p.mm.dead.stock.mat |
| Display Inventory Analytics Job Results | SAPUI5 | ui.s2p.mm.im.inventoryanalyticsjob |
| Display Material Document List | TR | MB51 |
| Display PI Document Items for Materials | TR | MI22 |
| Display Physical Inventory Progress | TR | MIDO |
| Display Price Changes | TR | CKMPCD |
| Display Reservation | TR | MB23 |
| Display Reservation List | TR | MB24 |
| Display Settlement Dates | SAPUI5 | ci.settleman.settlmtdates.displays1 |
| Display Stock Overview | TR | MMBE |
| Display Stock in Transit | TR | MB5T |
| Display Warehouse Stock | TR | MB52 |
| Due Settlement Dates | SAPUI5 | ci.settleman.settlmtdates.displays1 |
| Enter Inventory Count | TR | MI04 |
| Enter PI Count w/o Document | TR | MI09 |
| Enter and Post PI Count w/o Document | TR | MI10 |
| Inventory Analysis Overview | SAPUI5 | ui.s2p.mm.inventoryanalystovps1 |
| Inventory KPI Analysis | SAPUI5 | ui.s2p.mm.inventory.kpi.timeseries |
| Inventory Turnover Analysis | SAPUI5 | ui.s2p.mm.im.invturnovranlys |
| Job Scheduling and Mass Processing - Physical Inventory | FAIL |  |
| Manage Manual Reservations | SAPUI5 | ui.mm.rsvhdodv2.manages1 |
| Manage Physical Inventory Count | SAPUI5 | ui.s2p.mm.im.pi.manage.count |
| Manage Physical Inventory Documents | SAPUI5 | ui.s2p.mm.im.objectpage.pidoc |
| Manage Reservation Items | SAPUI5 | ui.mm.rsvitodv2.manages1 |
| Manage Reservations | TR | MBVR |
| Manage Stock | SAPUI5 | ui.s2p.mm.manage.stock |
| Manage Stock Reporting Procedures | SAPUI5 | ui.mm.stockreportprocedurev2.manage |
| Manage Stock Reporting Subscriptions | SAPUI5 | ui.mm.stockrepsubscrv2.manage |
| Material Documents Overview | SAPUI5 | ui.s2p.mm.document.overview |
| Material Inventory Values - Balance Summary | NWBC |  |
| Material Inventory Values - Line Items | NWBC |  |
| Output Material Documents | TR | MB90 |
| Overdue Materials | SAPUI5 | ui.s2p.mm.overdue.grblocked |
| Overdue Materials | SAPUI5 | ui.s2p.mm.overdue.sit |
| Overview Inventory Management | SAPUI5 | ui.s2p.mm.inventorymanagerovps1 |
| Overview Inventory Processing | SAPUI5 | ui.s2p.mm.warehouseclerkovps1 |
| Post Goods Movement | TR | MIGO |
| Post Goods Receipt for Process Order | SAPUI5 | s2p.mm.im.goodsreceipt.purchaseorder |
| Post Goods Receipt for Production Order | SAPUI5 | s2p.mm.im.goodsreceipt.purchaseorder |
| Post Goods Receipt for Purchasing Document | SAPUI5 | s2p.mm.im.goodsreceipt.purchaseorder |
| Post Goods Receipt without Reference | SAPUI5 | s2p.mm.im.goodsreceipt.purchaseorder |
| Post Physical Inventory Document | TR | MI07 |
| Post Subsequent Adjustment | SAPUI5 | s2p.mm.im.goodsreceipt.purchaseorder |
| Print Physical Inventory Documents | TR | MI21 |
| Process Physical Inventory Count Results | TR | MI20 |
| Request Physical Inventory Recount | TR | MI11 |
| Schedule Export of Inventory Analytics | FAIL |  |
| Slow or Non-Moving Materials | SAPUI5 | ui.s2p.mm.slonomo.mat |
| Stock | SAPUI5 | ui.s2p.mm.stock.multiplematerials |
| Stock | SAPUI5 | ui.s2p.mm.stock.overview |
| Stock Reporting Overview | SAPUI5 | ui.mm.stockrepoverviewv2.display |
| Transfer Stock | SAPUI5 | ui.s2p.mm.manage.stock |
| Transfer Stock | SAPUI5 | ui.s2p.mm.transfer.stock.crossplant |

## Data models behind the Fiori apps

### Analyze Stock in Date Range — `MMIM_STOCKINDATERANGE_SRV`

- **ScheduleDataExport**: Description, FILTERBAR, FILTERVIEWSETTINGS, Export Selection, Exclude Reversal Postings, Exclude Postings without Stock, Created Via App, Job Name, Job No.
- **C_StkPostgHistOnIntvlBoundaryResult**: ID, Material Document, Material Document Year, Material Document Item, ProdCostEst.No., Accounting Document, Accounting Document Year, Company Code, ReversalMovementIsSelected, StockLevelIsValuated, Movement Type, Movement Type Text, Posting Date, Base Unit of Measure, Stock Quantity, Company Code Currency, Stock Value in CC Currency, Display Currency, Stock Value in Display Currency, Stock Material, Material Description, Plant, Plant Name, Storage Location, Storage Loc. Name, Batch, Supplier, Name of Supplier, Sales Order, Sales Order Item, WBS Internal ID, WBS Element, WBS Element Name, Customer, Name of Customer, Stock Type, Stock Type Description, Special Stock Type, Special Stock Description, Add. Supplier for Special Stock, Resource Name, Valuation Type, Material Group, Material Group Description, Material Type, Material Type Description, Purchase order, Purchase Order Item, Manufacturing Order, Manufacturing Order Item, Delivery, Delivery Item, Reservation, Reservation Item, Parent Line ID
- **C_StockOnIntervalBoundariesResult**: ID, Material, Plant, Storage Location, Batch, Supplier, Sales Order, Sales Order Item, WBS Internal ID, Customer, Special Stock Type, Stock Type, Add. Supplier for Special Stock, Resource Name, Valuation Type, Valuation area, Base Unit of Measure, Material Group, Material Type, Currency, Display Currency, Material Group Description, Material Type Description, Material Description, Plant Name, Storage Location Name, Stock Type Description, Special Stock Description, Name of Supplier, WBS Element, WBS Element Name, Name of Customer, Stock Quantity (Start Period), Stock Quantity (End Period), Stock Quantity Difference, Stock Increase Quantity, Stock Decrease Quantity, Stock Value (Start Period), Stock Value (End Period), Stock Value Difference, Net Goods Receipt Quantity, Net Goods Issue Quantity, Stock Value CC Currency (Start Period), Stock Value CC Currency (End Period), Stock Value Difference in CC Curency, Start Date, End Date, Line ID

### Create Physical Inventory Documents — `MM_IM_PHYS_INV_MASS_CREATE_SRV_01`

- **ScheduleDocumentCreation**: FILTERBAR, Split Criteria, Stock Type, FILTERVIEWSETTINGS, Job Name, Job No., Maximum number, Plan.Count date, Physical Inventory Number, Phys.invent.ref, Posting Block, Freeze Book Inv, Print Documents, Print Queue
- **C_PhysInvtryDocItmCreate**: Physical Inventory Document, Fiscal Year, Physical Inventory Document Item, Plant, Storage Location, Special Stock, Physical Inventory Type, Inventory Transaction Type, Grouping Type, Grouping Criterion, Physical Inventory Number, Physical Inventory Reference, Physical Inventory Description, Set Posting Block, Freeze Book Inventory, Document Date, Planned Count Date, Material, Batch, Valuation Type, Stock Type, Sales Order, Sales Order Item, Supplier, Customer, Owner of stock, WBS Element, Object Key
- **C_PhysInvtryProposal**: Plant, Storage Location, Material, Batch, Valuation Type, Supplier, Sales Order, Sales Order Item, WBS Element, Customer, Owner of Stock, Stock Type, Special Stock Type, Posted to Stock, Base Unit of Measure, Cycle Counting Type, Number of Cycle Counts per Fiscal Year, Cycle Counting Interval, Cycle Counting Float Time, WBS Element Name, Material Type, Material Group, Serial No. Profile, Storage Bin, Marked for Deletion, Current Book Quantity, Price per Price Unit, Price Unit, Currency, Number of Counts in Current Fiscal Year, Count Adjustments Last 12 Months, Adjusted Quantity Last 12 Months, Last Count Date, NmbrOfDaysSinceLastPInvCount, Item Counted, Goods Receipts Since Last Count, Received Quantity Since Last Count, Average Book Quantity, Turnover Since Last Count, Goods Issues Since Last Count, Issued Quantity Since Last Count, Internal UoM

### Cycle Counting — `MMIM_PI_CYC_MAINT_SRV`

- **C_MaterialKPIForCycleCounting**: Analytics Start Date, Analytics End Date, Inventory Consumption Group, Plant, Product, Plant Name, Product Description, Material Group, Material Group Description, Material Type, Material Type Description, Cycle Counting Indicator, Cycle Counts per Fiscal Year, Cycle Counting Interval, Cycle Counting Float Time, Cycle Counting Indicator Fixed, Currency, Base Unit of Measure, Stock Quantity on End Date, Stock Value on End Date, Average Material Stock Quantity, Average Material Value, Consumption Quantity in Period, Consumption Value in Period, Inventory Turnover, Adjusted Quantity Last 12 Months, Inventory Difference Value per Year, Inventory Differences to Stock Ratio, Stock Value Material to Plant Ratio, Inventory Difference Ratio
- *Actions:* Classification

### Dead Stock Analysis — `MMIM_DEADSTOCKMATERIAL_SRV`

- **C_DeadStockMaterialQryResult**: ID, Material, Plant, Storage Location, Batch, Supplier, Sales Order, Sales Order Item, WBS Element, Customer, Add. Supplier for Special Stock, Special Stock Type, Stock Type, Base Unit of Measure, WBS Element Name, Stock Quantity (Start Period), Stock Value CC Currency (Start Period), Stock Quantity (End Period), Stock Value CC Currency (End Period), Stock Value Increase CC Currency, Safety Stock Quantity, Currency, Date of Last Consumption, Date of Last Posting, Days without Consumption, Days without Posting, Display Currency, Stock Value (Start Period), Stock Value (End Period), Stock Value Increase, Material Group, Material Group Description, Material Type, Material Type Description, Material Description, Plant Name, Storage Location Name

### Display Inventory Analytics Job Results — `UI_INV_ANLYTS_JOB_V2`

- **C_InventoryAnalyticsJob**: Job Name, Job No., Invtry Anlyts Job ID, Job Status, InventoryJobStatusText, InventoryJobStatusCriticality, Job Template Name, Job Planned Start At, Job Created At, User Name, Job Created By, Created Via App, Short Description, Job Template Text, Job Catalog, Job Log Handle

### Inventory Analysis Overview — `MMIM_INVANALYST_OVP_SRV`

- **C_DeadStockMaterialYearQryResult**: ID, Material, Plant, Storage Location, Base Unit of Measure, Stock Value Increase CC Currency, Currency, Days w/o Consumption, Display Currency, Stock Value Increase, Stock Value (End Period), Material Group, Material Group Description, Material Description, Plant Name
- **C_MatAnaFilterBarOvrVwPg**: Display Currency, Plant, Storage Location, Material, DisplayCurrency, Material Group
- **C_SlowOrNonMvngMatlCurrQryResult**: ID, Material, Plant, Storage Location, Display Currency, Product Description, Product Group, Plant Name, Storage Loc. Name, Slow-Moving Indicator, StockValueInDisplayCurrency, NumberOfDaysSinceLastCnsmpn, DaysWithoutConsumptionInterval

### Inventory Analysis Overview — `MMIM_BATRMNGSLORPRDTE_SRV`

- **C_BatRmngShelfLifeOrProdnDte**: ID, Batch, Plant, Storage Location, Material, Material Group, Material Description, Delta of GR/GI Date, Internal UoM, MatlWrhsStkQtyInMatlBaseUnit, Base Unit of Measure, Authorization Group, SLED/BBD, Date of Manufacture

### Inventory KPI Analysis — `MMIM_STKKPITIMESERIESCOMPRN_SRV`

- **C_StkKPIGroupComparisonResult**: ID, Material, Plant, Storage Location, Batch SID, Supplier SID, Sales order, Sales order item, WBS Element, Customer SID, Stock Type, Special Stock Type, StkQtyDeltaInPercent, CnsmpnQtyDeltaInPercent, InvtryTurnoverDeltaInPercent, InvtryAgingDeltaInPercent, RangeOfCvrgDeltaInPercent, NumberOfMaterialsHavingStkQty
- **C_StkKPITimeSeriesComprnQryResult**: ID, 2 Months in Days, Material, Plant, Storage Location, Batch, Supplier, Sales Order, Sales Order Item, WBS Element, Customer, Special Stock Type, Stock Type, Base Unit of Measure, Company Code Currency, Stock Quantity Difference, Consumption Quantity Difference, Turnover Difference, Inventory Aging Difference, Range of Coverage Difference, WBS Element Name, Display Currency, Company Code, Year & Quarter (Prev. Period), Year & Month (Prev. Period), 2 Years in Quarters, 2 Years in Months, Day of Month (Prev. Period), Stock Quantity (Prev. Period), Stock Quantity (Ref. Period), Stock Value CC Currency (Prev. Period), Stock Value CC Currency (Ref. Period), Stock Value (Prev. Period), Stock Value (Ref. Period), Consumption CC Currency (Prev. Period), Consumption CC Currency (Ref. Period), Consumption (Prev. Period), Consumption (Ref. Period), Consumption Quantity (Prev. Period), Consumption Quantity (Ref. Period), Turnover (Prev. Period), Turnover (Ref. Period), Inventory Aging (Prev. Period), Inventory Aging (Ref. Period), Range of Coverage (Prev. Period), Range of Coverage (Ref. Period), Material Description, Material Group, Material Group Description, Material Type, Material Type Description, Plant Name

### Inventory Turnover Analysis — `MM_IM_INV_TURNOVR_ANLYS_SRV`

- **C_InvtryTurnoverAnalysis**: Start Date, End Date, Plant, Material, Material Description, Base Unit of Measure, Coefficient of Variance for Goods Issue, Coefficient of Variance for Consumption, Currency, Average Inventory Value, Average Stock, Inventory Turnover for Goods Issue, Inventory Turnover Period in Days, Annualized Inventory Turnover, Value Category, Inventory Value Category Name, ABC Indicator, Material Group, Material Type, LatestMatlDocArchivingDate
- **C_InvtryTurnoverAnlysDets**: Material, Plant, Material Description, Plant Name, Base Unit of Measure, Currency, Company Code, Safety Stock, Minimum Lot Size, Maximum Lot Size, Fixed lot size
- **C_InvtryTurnoverPrfrdSupplier**: Material, Plant, Supplier, Name of Supplier, Authorization, City, Country/Region Name, Time Variance, Quantity Variance, Base Unit of Measure, Quantity
- **C_InvtryTurnoverSupplier**: Supplier, Plant, Material, MaterialBaseUnit, Purch. Organization, Weighted Relevance, Name of Supplier, Authorization, City, Country/Region, Quantity, Time Variance, Quantity Variance
- **C_InvtryTurnoverTimeSers**: Start Date, End Date, End of Fiscal Period, Material, Plant, Base Unit of Measure, LatestMatlDocArchivingDate, Stock Quantity, Consumption Quantity, Stock Decrease, Stock Increase, Currency, Inventory Value

### Manage Manual Reservations — `UI_RESERVATION_HDR_MNG_V2`

- **C_BPFNodeDetails**: Model ID, Document ID, Key Name, Item ID, Item Key Name, Fiscal Year, Fiscal Yr Field Name, Company Code, Com Cod Field Name, Node ID, Child ID, Parent ID, Node Type, Additional Text for Node, Fld for Nde Txt, Date, Dy Ttl Fld, Abr of Field Name, Title Abbrvn, Node Title, Swtch Navgn Actn, Label Switch for BPF, Label Popover Switch, Node Popover Switch, Mn Navgn Swtch, Node Category, BPF Node State, Status Identifier, Node State Text, Lane ID, Lane Icon, Lane Description, Semantic Object, Parameter Field, Parameter Value
- **C_DelivDocItemOfResvnDocItem**: Document Number, Item, Document Date, Reservation, Item no., Record type, Delivery Quantity, Sales Unit, Plant, Overall Status, Delivery Type, Undefined range (can be used for patch levels)
- **C_MatlDocOfResvnDocItem**: Document Year, Document Number, Item in Material Document, Reservation, Reservation Item, Posting Date, Document Date, Document Description, Created By, Description, Created On, Supplier, Additional Supplier for Special Stock, Transfer Plant, Receiving stor. loc., Movement Type, Customer, Plant, Storage Location
- **C_ReservationDocItemTP_F4839**: Reservation, Item, Record Type, Plant, Plant Name, Valuation Area, Storage Location, Storage Location Name, Material, Material Name, Batch, Valuation Type, Special Stock, Movement Type, Movement Type Text, Requirement Type, Requirement Type Name, Reserv. status, Requirement Date, Movement Allowed, Debit/Credit, D/C Code Name, Base Unit of Measure, G/L Account, Unit of Entry, Currency, Receiving Plant, Receiving Storage Location, Storage Loc. Name, Required Quantity in Base Unit, Completed, Deleted, Required Quantity in Unit of Entry, Quantity Withdrawn, Supplier, Goods Recipient, Unloading Point, Item Text, Acct manually, Clearing CoCode, Recipient Location, Description, Confirmed Quantity in Base Unit
- **C_ReservationDocTP_F4839**: Reservation, Movement Type, Movement Type Text, Verification Company Code, Company Name, Order, Order Description, Debit/Credit, D/C Code Name, Reserv. cat., Category Name, Account Assignment, Cost Center, Cost Center Name, Controlling Area, Goods Recipient, Base Date, Check Date, Profit Center, Profitability Segment, WBS Internal ID, WBS Element, WBS Element Name, Sales Order, Sales Order Item, Sales Order Schedule, Asset, Sub-number, Receiving Plant, Plant Name, UICT_IssgOrRcvgPlntSpecTxt, Receiving Storage Location, Storage Loc. Name, UICT_IssgOrRcvgStorLocSpecTxt, Created By, Description, Created On, Last Changed By, Last Changed On, Number of Completed Items, ResvnDocCompletionPrgrsCritlty, Status of Completed Items, Status Text, Requirement type, Reserv. status, Resv. Creation Code
- *Actions:* MarkAsCompleted, MarkForDeletion, Validate, C_ReservationDocTP_F4839Activate, AssignProfitabilitySegment, Copy, C_ReservationDocTP_F4839Prepare

### Manage Manual Reservations — `UI_RESERVATION_ITM_MNG_V2`

- **ReservationDocumentItem**: Reservation, Reservation Item, Record Type, Requirement Type, Requirement Type Name, Reservation Status, Movement Type, Movement Type Text, Material, Product Description, Plant, Plant Name, Storage Location, Storage Location Name, Unit of Entry, Quantity in Unit of Entry, Base Unit of Measure, Required Quantity in Base Unit, Confirmed Quantity in Base Unit, Requirement Date, Movement Allowed, Item Deleted, Item Completed, Reservation Item Text, Quantity Withdrawn, Supplier, Recipient Location, Service Order, Service Order Item, Special Stock, Special stock descr., Clearing CoCode, Reservation Creation Code, Short Description, Reservation Category, Origin, Semantic Action
- **ReservationDocument**: Reservation, Clearing CoCode, Movement Type, User Name, Created On, Changed By, Last Changed On
- *Actions:* MarkAsCompleted, MarkForDeletion, ReservationDocumentActivate, Copy, ReservationDocumentPrepare

### Manage Physical Inventory Count — `UI_PI_MANAGE_COUNT_V2`

- **C_PhysInvtryDocItemMngCountTP**: Fiscal Year, Physical Inventory Document, Physical Inventory Document Item, Material, Product Description, Plant, Plant Name, Storage Location, Valuation Type, Storage Loc. Name, Storage Bin, Batch, Special Stock Type, Special stock descr., Stock Type, Stock type, Sales Order, Sales Order Item, Sales Order Schedule, Supplier, Name of Supplier, Customer, Name of Customer, Owner of stock, Changed By, Description, Changed On, Counted By, Count Date, Adjustment Posting Made By, Posting Date, Is Counted, Is Difference Posted, Is Recounted, Is Deleted, Without Unit of Measure Proposal, Zero Counted, Counted Quantity, Base Unit of Measure, Counted Quantity in Entry Unit, Entry Unit, Material Document Year, Material Document, Material Document Item, Recount Document, Company Code Currency, Cycle Count Type, WBS Element, Project Name, Counted Quantity Value, Material Category, Difference Reason, Cross-Plant Configurable Material, Difference Distributed, UICT_PhysInvtryDocFiscalYear
- **C_PhysInvtryDocManageCountTP**: Physical Inventory Document, Fiscal Year, Inventory Transaction Type, Long Text, Plant, Plant Name, Storage Location, Storage Loc. Name, Special Stock, Special stock descr., Document Date, Planned Count Date, Count Date of Uncounted Items, Posting Date, Posting Period, Created By, Description, Posting Block, Count Status, Short Description, Adjustment Status, Physical Inventory Reference, Deletion Status, Book Inventory Freeze, Grouping Type, Grouping Criterion, Physical Inventory Number, Last Change, Is Sales Price Valuation Active, Variance in %, UICT_PhysInvtryDocFiscalYear, Row Criticality
- **C_PInvCountSrlNmbrMngCountTP**: Serial Number, Fiscal Year, Phys. Inventory Doc., Item, Serial Number Physical Inventory Type, Equipment
- *Actions:* ScanDigitalTag, C_PhysInvtryDocManageCountTPActivate, C_PhysInvtryDocManageCountTPPrepare, ChangeSerialNumber

### Manage Physical Inventory Count — `MMIM_BARCODE_SCAN_V2`

- **C_BarcodeFieldParsingRule**: SAP Fiori ID, Barcode Setting ID, Counter, Additional Checks, Remove Leading Zeros, Regular Expression, Global Field Name, Field Supported By App
- **C_BarcodeScanningSetting**: SAP Fiori ID, Barcode Setting ID, Barcode Rule Setting Name, Hardware Setting ID, Scanner Hardware Setting Name, Enable Barcode Scanning, Scan Detection Mode, Prefix Character, Suffix Character, Use Device Camera, Use External Scanner, Time Interval

### Manage Physical Inventory Documents — `MM_IM_PHYS_INV_DOC_SRV`

- **C_PhysInvtryDocHdrItemTotals**: Physical Inventory Document, Fiscal Year, Plant, Number of Items, No of Counted Items, No of Posted Items, Counted Items in %
- **C_PhysInvtryDocHdrObjPage**: Physical Inventory Document, Fiscal Year, PhysicalInventoryDocumentTitle, Number of Situations, Row Criticality, Inventory Transaction Type, Plant, Storage Location, Special Stock, Document Date, Planned Count Date, Count Date, Posting Date, Posting Period, Created By, Description, Posting Block, Count Status, Adjustment Status, Physical Inventory Reference, Deletion Status, Book Inventory Freeze, Grouping Type, Grouping Criterion, Physical Inventory Number, Physical Inventory Type
- **C_PhysInvtryDocItemObjPage**: Fiscal Year, Physical Inventory Document, Physical Inventory Document Item, Number of Situations, Row Criticality, Phyiscal Inventory Situation ID, Material, Plant, Storage Location, Storage Bin, Batch, Valuation Type, Special Stock Type, Movement Type, Control Reason, Stock Type, Sales Order, Sales Order Item, Sales Order Schedule, Supplier, Customer, Changed By, Description, Changed On, Counted By, Count Date, Adjustment Posting Made By, Posting Date, Physical Inventory Reference, Physical Inventory Status, Without Unit of Measure Proposal, Zero Counted, Counted Quantity in Entry Unit, Counted Quantity, Book Quantity, Difference Quantity, Base Unit of Measure, Entry Unit, Company Code Currency, Sales Price Book Value, Counted Quantity Value, Book Value, Difference Value, Difference Value based on Count Entry, Sales Price Counted Value, Sales Price Difference Value, Is Value-Only Material, Material Document, Material Document Year, Material Document Item, Recount Document, Cycle Counting Type, Number of Cycle Counts per Fiscal Year, Cycle Counting Interval, Cycle Counting Float Time, WBS Element, WBS Element Name, Material Category, Difference Reason, Cross-Plant Configurable Material, Difference Distributed, Physical Inventory Number, Material Description, Is Counted, Is Difference Posted, Is Deleted, Book Inventory Freeze, Is Sales Price Valuation Active, Serial No. Profile, Internal UoM
- **C_PhysInvtryDocSrlNmbrObjPage**: Phys. Inventory Doc., Fiscal Year, Item, Serial Number, In Book Inventory, Counted
- **R_PhysInvtryOutpRequestItem**: Appl. Object ID, PhysicalInventoryDocument, Fiscal Year, Item, OperationIsPrinted, Created On, Form Template, Status, Short Description, Channel, Description, Dispatch Time, Created By, Print Queue
- *Actions:* PostDifferencesOnDocument, PrintDocument, PrintItem, PostDifferencesOnItem, InitiateRecountOnItem, Delete, MarkItemAsDeleted

### Manage Stock — `MMIM_MATERIAL_DATA_SRV`

- **Material4PlantHelp**: Plant, Material Number, Material Description, Batch
- **MaterialHeader**: Material Number, Material Description, Material Type, Description of Material Type, Base Unit of Measure, Unit of Measurement Text, Definition of Batch Management Level, Target Date, Alternative Unit of Measure, Alternative Unit of Measurement Text, Minimum Remaining Shelf Life, Total shelf life, Serial Numbers Are Allowed, International Article Number (EAN/UPC), Exclude Batches without Stock
- **MaterialPlant**: Material, Plant, Plant Name, Storage Location, Description of Storage Location, Batch, Batch Deletion Flag at a Plant, Shelf Life Expiration Date, Manufacture Date, Target Date, Safety Stock, Minimum Safety Stock, Unrestricted-Use Stock, Stock in Quality Inspection, Returns, Stock Transfer (Storage Location), Stock Transfer (Plant), Stock in Transit, Blocked Stock, Restricted-Use Stock, Tied Empties, Valuated Goods Receipt Blocked Stock, Goods Receipt Blocked Stock, Base Unit of Measure, Negative Stocks in Plant Allowed, Batch in Restricted-Use Stock, Is Quality Managed Material, Is Batch Managed Material, Control Field of Serial Numbers, Plant Transfer Group
- **MaterialStorLoc**: Material, Plant, Storage Location, Description of Storage Location, Storage Bin, Batch, Automatic creation of storage location allowed, Target Date, Unrestricted-Use Stock, Stock in Quality Inspection, Returns, Stock Transfer (Storage Location), Blocked Stock, Restricted-Use Stock, Base Unit of Measure
- **MaterialPlantHelp**: Material, Plant, Plant Name, Storage Location, Description of Storage Location, Target Date, Valuated Unrestricted-Use Stock, Stock in Quality Inspection, Returns, Stock Transfer (Storage Location), Stock Transfer (Plant), Stock in Transit, Blocked Stock, Restricted-Use Stock, Tied Empties, Valuated Goods Receipt Blocked Stock, Base Unit of Measure
- **MaterialStorLocHelp**: Material Number, Plant, Storage Location, Description of Storage Location, Storage Bin, Batch, Is Batch Managed Material, Automatic creation of storage location allowed, Stock Type, Returns Item, Special Stock Indicator, Target Date, Valuated Unrestricted-Use Stock, Stock in Quality Inspection, Returns, Stock Transfer (Storage Location), Blocked Stock, Restricted-Use Stock, Base Unit of Measure, Serial Numbers Are Allowed
- **MaterialPlantSpecial**: Material, Plant, Batch, Special Stock, Stock Type, Reference Field, Quantity, Base Unit
- **MaterialStorLocSpecial**: Material, Plant, Storage Location, Batch, Special Stock, Stock Type, Reference Field, Quantity, Base Unit
- **MatPlStockHistory**: Material, Plant, Year Cur.Period, Current period, Batch, Posting Date, Period Type, Calendar Date, Unrestricted, Stock in Quality Inspection, Returns, Stock Transfer (Storage Location), Stock Transfer (Plant), Stock in Transit, Blocked Stock, Restricted-Use Stock, Tied Empties, Valuated Goods Receipt Blocked Stock
- **MatStorLocStockHis**: Material, Plant, Storage Location, Year Current Period, Current period, Batch, Posting Date, Period Type, Calendar Date, Unrestricted, Stock in Quality Inspection, Returns, Stock Transfer (Storage Location), Blocked Stock, Restricted-Use Stock
- **MaterialGenHelp**: Material Number, Material Description, Batch, Material Type, Description of Material Type, Product Hierarchy, Supplier, Supplier Name, Plant, Plant Name
- **MaterialAuom**: Material, Alternative Unit, Meas. unit text, Numerator, Denominator, Is derived, Is Base Unit, Serial Numbers Are Allowed
- **MaterialBatchHelp**: Material, Plant, Batch, Unrestricted-Use Stock, Stock in Quality Inspection, Returns, Stock Transfer (Storage Location), Blocked Stock, Restricted-Use Stock, Valuated Goods Receipt Blocked Stock, Base Unit of Measure
- **MaterialValuationHelp**: Material, Plant, Special Stock, Goods Movement Type, Posting Date, Vendor Account Number, WBS Element Name, Sales Order, Sales Order Item, Valuation Type
- *Actions:* MaterialPlantKPI

### Manage Stock — `MMIM_MATDOC_SRV`

- **MatDocItem**: Material Doc., Mat. Doc. Year, Mat. Doc.Item, Managed Stock Type, Plant, Stor. Location, Batch, Inventory Special Stock Type, Supplier, SalesOrder, SalesOrderItem, WBS Element Name, Stock Type, Stock Type Reference, Material, Quantity in UnE, Unit of Entry, G/L Account, Cost center, Unrestricted, Blocked, Document Item Text, Goods Movement Reason Code, Date of Manufacture, Shelf Life Expiration Date, SerialNo. auto.
- **MatDocHeader**: Material Doc., Mat. Doc. Year, Posting Date, Document Date, Document Management object key, Control string, Version for Printing Slip, Document Header Text
- **ManagedStock**: ManagedStockType, Short Description, Movement Type, Stock Type Assignment Reference
- **MatDocItemSerialNum**: Material Doc., Mat. Doc. Year, Mat. Doc.Item, Serial Number
- *Actions:* ShelfLifeExpirationDate

### Manage Stock Reporting Procedures — `UI_STOCKREPPROC_O2`

- **C_MatlStockReportProcedureTP**: Stock Reporting Procedure Id, Procedure Name, Procedure Status, Only New Movements, Reporting Frequency, Defer Collection by, To (Day of the Week), To (Day of the Month), Created By, Created On, Time Stamp, Criticality, Truth Value, MatlStkReportProcedureLabel, From (Day of the Week), From (Day of the Month), Short Description
- *Actions:* C_MatlStockReportProcedureTPActivate, C_MatlStockReportProcedureTPPrepare

### Manage Stock Reporting Procedures — `UI_STOCKREPSUBS_O2`

- **C_MatlStkSubscrpnHeaderTP**: Collection Subs. Id, Subscription Type, Stock Reporting Procedure Id, Reporting Procedure, Procedure Status, Only new movmements, Reporting Frequency, Reporting Period End, Day of Month, Reporting Period End [Day of the Month], MatlStkReportProcedureLabel, Truth Value, User Name, Created At, Time Stamp, Short Description
- **C_MatlStkSubscrpnItemTP**: Collection Subs. Id, Stock Reporting Subscription Id Item, Subscription Number, Company Code, Company Name, Plant, Plant Name, Supplier, Name of Supplier, Send Empty Reports, Onboarding Date, Offboarding Date, User Name, Reporting Procedure, Reporting Frequency, Short Description
- *Actions:* C_MatlStkSubscrpnHeaderTPActivate, CopyItem, C_MatlStkSubscrpnHeaderTPPrepare, DetermineCompanyCodeByPlant, MarkForDeletion, ValidateOutputQuantity

### Material Documents Overview — `MMIM_MATDOC_OV_SRV`

- **F_Mmim_Findmatdoc**: Material Document, Material Document Year, Material Document Item, Stock Change, Stock Change Level, StockChangeSelectionType, CalculatedStockChangeType, Reversed, DocumentTitle, Stock Change (List), Material, Material Description, Purchasing Document Item Text, Material Group, Product Group Desc., Material Type, Material Type Desc., Plant, Plant Name, Batch, Storage Location, Auto. created, Auto-Created Indicator, Short Description, Storage Loc. Name, Supplier, Name, Sales Order, Sales Order Item, WBS Element, WBS Element Name, Customer, Stock Type, Stock Type Name, Inventory Special Stock Type, Special stock descr., Goods Movement Type, Movement indicator, Receipt Indicator, Consumption, Movement Type Text, Reason for Movement, Work Item, Personnel Number, Document Item Text, Document Date, Posting Date, Created On, Resource, Resource (Transfer), Created By, Description, Document Type, Inventory Transaction Type, Long Text, Delivery Note, Bill of Lading, Note, Purchasing Document, Purchase Order Item, Delivery, Delivery Item, Order, Material (Transfer), Plant (Transfer), Storage Location (Transfer), Stock Type (Transfer), Debit/Credit Indicator, Unit of Entry, Quantity
- **F_Mmim_Matdoc_Item**: Material Document, Material Document Year, Material Document Item, Reversed, DocumentTitle, Material, Material Description, Purchasing Document Item Text, Goods Movement Type, Movement Type Text, Movement Type LText, Reason for Movement, Name, Plant, Plant Name, Resource, Receiving Resource, Batch, Storage Location, Storage Loc. Name, Supplier, Authorization, Sales Order, Sales Order Item, Customer, Stock Type, Stock Type Name, Inventory Special Stock Type, Special stock descr., Valuation Type, Order, WBS Element, WBS Element Name, Work Item, Personnel Number, Document Item Text, Category, Acct Assgnt. Cat. Desc., Shelf Life Expiration Date, Production Date, GR Non-Valuated, Multiple Account Assignment, Purchasing Document, Purchase Order Item, Delivery, Delivery Item, Receiving Material, Receiving Plant, Receiving Storage Location, Receiving Batch, Receiving Valuation Type, Receiving Stock Type, Debit/Credit Indicator, Unit of Entry, Quantity, Identification, Parent line ID, Number Of GR Slips, Number Of Labels, Authorization check, Movement indicator, Receipt Indicator, Consumption, Stock Segment, Season Year, Season, Collection, Theme, Generic Product, Product Characteristic 1
- **F_Mmim_Matdoc_Item_Account**: Material Document, Material Document Year, Material Document Item, Plant, Transfer Plant, Original Line Item, Quantity, Unit of Entry, G/L Account, G/L Account Long Name, Cost Center, Cost Center Name, Functional Area, Functional Area Name, Profit Center, Profit Center Name, Asset, Sub-number, Description, Business Area, Business Area Name, Controlling Area, Controlling Area Name, Chart of Accounts, Sales Order, Sales Order Item, WBS Element, WBS Element Name, Order, Company Code, Service Document, Service Document Item, Service Document Type, Fund, Fund Name, Grant, Name, Budget Period, Budget Period Name, Funded Program Name, Funds Center Name, Commitment Item Name
- **F_Mmim_Mdoc_Revstat**: Material Document, Material Doc. Year, NumberOfItemsInMaterialDoc, NumberOfRvsdItemsInMaterialDoc
- **F_Mmm_Docflow**: Reference Document, Reference Org. Unit, Material Doc.Item, Reserve, Component of the Version Number, Document Number, G/L Line Item, Company Code, Fiscal Year, Movement Type, Special Stock, Movement indicator, Receipt Indicator, Consumption, Material Document, Material Doc. Year, Movement Type LText

### Material Documents Overview — `MMIM_GR_CANCELLATION_SRV`

- **CancellationHeader**: Material Doc., Mat. Doc. Year, Posting Date, Document Header Text

### Material Documents Overview — `CA_BPF_LAYOUT_METADATA_SRV`

- **C_CntrlReqForQtnProcessFlow**: Char, Undefined range (can be used for patch levels), Central RFQ, RFQ Type, Company Code, Fiscal Year, Purchasing Group, Purchasing Organization, Busin. Purp. Cmpltd., Purch. Doc. ID
- **C_DelivProcFlowBillingDoc**: Billing Document, SD Document Category, Billing Type, Status, Billing Date, Net Value, Document Currency, Sales Organization
- **C_DelivProcFlowFreightOrd**: Document, Delivery, Transportation Order Type, Shipping Point, Life Cycle Status
- **C_DelivProcFlowInbDeliv**: Delivery, Shipping Point, Language Key, SD Document Category, Goods Movement Sts, Goods Issue Date, Picking Status, Short Description, Delivery Type, Description
- **C_DelivProcFlowOutbDeliv**: Outbound Delivery, Shipping Point, Language Key, SDDocumentCategory, Goods Movement Sts, Goods Issue Date, Picking Status, Name, Delivery Type, Description
- **C_DelivProcFlowReturnsDeliv**: Return Delivery, Shipping Point, Language Key, SDDocumentCategory, Goods Movement Sts, Goods Issue Date, Picking Status, OverallPickingStatusDesc, Delivery Type, Description
- **C_DelivProcFlowSalesDocument**: Sales Document, SD Document Category, Sales Document Type, Overall Status, Requested Delivery Date, Sales Organization, Division, Distribution Channel
- **C_FldLogsSupProcDocFlow**: Reserve, Undefined range (can be used for patch levels), Item of requisition, Purchase Requisition, Component of the Version Number
- **C_GRItm**: Material Document, Item, Material Document Year, Material Document Item, Material, Material Description, Plant, Plant Name, Purchase Order Item, Purchase Order, Movement Type, Movement Type Text, Document Date, Posting Date, Delivery Note, Delivered Quantity, Debit/Credit Indicator, Purchasing Document Type, Doc. Type Descript., Material Group, Product Group Desc., Supplier, Name of Supplier, Order Unit, Ordered Quantity, Purchasing Group, Purchasing Grp. Name, Storage Location, Storage Loc. Name, Service Performer, Material Type, Business Partner Name, Item Description, Material Type Desc., Reason for Movement, Reversed, Stock Type, Stock Type Name, Inventory Special Stock Type, Special stock descr., Inventory Transaction Type, Long Text, Batch, Bill of Lading, Non-Valuated GR, Unit of Entry, Multi Acct Assgt, Multiple Account Assignment, Created By, Delivery Item, Note, Manufacturing Order, Plant (Transfer), Work Item, Document Type, JE Type Name, Delivery, Status, Number, Delivery Date, Purch. Organization, Purchasing Document, SupplyingPlant, PurchasingDocumentItemCategory, AccountAssignmentCategory, CostCenter, SalesOrder, WBSElementExternalID, Purchasing Doc. Type
- **C_InbDelivProcFlow**: Delivery, Preceding Document, SD Document Category, Subsequent Document, Subsequent Doc Cat, Shipping Point, Purchase Order, Warehouse Number, Transfer Order, Material Document, Material Doc. Year, Invoice Document No., Fiscal Year, SD Document
- **C_InhRepairProcessFlow**: In-House Repair, PrecedingDocumentCategory, Transaction ID, SubsequentDocumentCategory, Repair Object, Trans. Cat.
- **C_LaneLayout**: Model ID, Lane ID, Lane Icon, Lane Description
- **C_NodeLayout**: Model ID, Node Category, Semantic Object Flag, Status Identifier, Lane ID, Status Field, CDS View, Semantic Object, Node Title, Title Abbrvn, Label Switch for BPF, Label Popover Switch, Node Popover Switch, Parameter Field, Fld for Nde Txt, Additional Text for Node, BPF Node State, Node State Text, Dy Ttl Fld, Abr of Field Name, Mn Navgn Swtch, Swtch Navgn Actn
- **C_OutbDelivProcFlow**: Delivery, Preceding Document, Preceding Doc Cat, Subsequent Document, Subsequent Doc Cat, Shipping Point, SD Document Category, Sales Document, Purchasing Document, Warehouse Number, Transfer Order, Material Document, Material Doc. Year, SD Document, Document
- **C_PurchaseOrderFs**: Purchase Order, Doc. Type Descript., Purchasing Doc. Type, Control indicator, Status, Purch. Doc. Category, Created By, Created On, Purchase Order Date, Language Key, Deletion Code, Subject to Release, Incomplete, Company Code, Company Name, Purch. Organization, Purch. Org. Name, Purchasing Group, Purchasing Grp. Name, Supplier, Name, Address Number, Goods Supplier, Supplying Plant, Invoicing Party, Payment Terms, Description, Days 1, Days 2, Days Net, CD Percentage 1, CD Percentage 2, Incoterms, Incoterms Classification Description, Incoterms (Part 2), Currency, PurchaseOrderNetAmount, PurchasingDocumentStatus, Flexible Workflow
- **C_PurchaseOrderGoodsReceipt**: Material Document, Item, Year, Purchase order, Material, Quantity, Qty in unit of entry, Qty in order unit, Qty in OPUn, Plant, Storage Location, Reversed, Rel. for Analytics, Reference Doc. Type, Movement Type, Stock Material, Stor. Location SID, Batch SID, Supplier SID, Customer SID, Special Stock Type, Stock Type, Batch, Supplier, Sales Order, Sales Order Item, Sales Order Schedule, Customer, Additional Supplier for Special Stock, WBS Element Internal ID, Transfer Material, Receiving plant, Receiving stor. loc., Transfer Batch, Special Stock, Val. Type Tfr Batch, Consumption, Reason for Movement, Debit/Credit Ind., Base Unit of Measure, Document Date, Document Type, Trans. / Event Type, Special Stock Valuation Indicator, Entry Date, Time of Entry, User Name, Bill of Lading, SLED/BBD, Date of Manufacture, Unit of Entry, Valuation Type, Network, Manufacturing Order, Manufacturing Order Item, Reservation, Reservation Item, Res Final Issue, Delivery, Delivery Item, Delivery Completed, Reversed Doc Year, Reversed Mat Doc, Reversed Doc Item, RevGR despite IR, Has Reversal Movement Type, Goods Recipient, Unloading Point, Cost Center, G/L Account
- **C_PurchaseOrderProcessFlow**: Purchasing Document, Purchase Order, Material Doc. Year, Purch. Doc. Category, Purchase Order Item, Purchase Order Type, Company Code, Purchasing Group, Purch. Organization
- **C_PurchaseOrderTP**: Purchase Order, Purchasing Doc. Type, Doc. Type Descript., Company Code, Company Name, Purchasing Organization, Purchasing Organization Name, Purchasing Group, Purchasing Grp. Name, Supplier, Currency, NumberOfOverduePurOrdItm, Status, Order Status, Subject to Release, Proc. State, Purch. Processing Status Name, Incomplete, Net Order Value, Weighted Relevance, Material, Plant, PO is Advanced, PurOrdOutputCtrlType, PurchaseOrderOutputStatus, PurchaseOrderOutputStatusName, Time Stamp, ApprovalStatus, Approval Status, Approver Name, Number of Approvers, Flexible Workflow, Created By, Description, Created On, Purchase Order Date, Language Key, Payment Terms, Days 1 / In Percent, Cash Discount Percentage 1, Days 2 / In Percent, Cash Discount Percentage 2, Days Net, Incoterms Version, Incoterms, Incoterm Loc. 1 ID, Incoterm Location 1, Incoterms Location 1, Deviating Loc. ID, Dev. Destination, Deviating Loc. Desc., Incoterm Loc. 2 ID, Incoterm Location 2, Incoterms Location 2, Invoicing Party, Exchange Rate, Fixed Exchange Rate, Intrastat Relevance, Intrastat Exclusion, Busin. Purp. Cmpltd., Purchase Order has Commitment Items, Salesperson, Supplier Phone, Your Reference, Our Reference, Product Compliance Supplier Check Status, Supplier Check Sts, UICT_PurgAggrgdCmplncSuplrSts, Product Marketability Status, Prod. Marktablty Sts
- **C_PurOrdCreatedByValHelp**: Created By, Purchasing Group, Purch. Organization, Purchase Order Type, Description, Full Name, First Name, Last Name
- **C_PurReqnProcessFlow**: Purchase Requisition, Item of requisition, Purchasing Document, Item, Purch. Doc. Category, Fiscal Year, Material Doc. Year, Company Code, Record type, Plant, Document Type, Purchasing Group, Purch. Organization
- **C_ReservationProcessFlow**: Reservation, Char, Material Doc. Year, Subsequent Item, Preceding Item, Material Document, Material Doc.Item, Fiscal Year, Undefined range (can be used for patch levels), Movement Type
- **C_ResvnProcFlwDelivSts**: Delivery, Language Key, Goods Movement Sts, Goods Issue Date, Short Description, Description, Shipping Point
- **C_ResvnProcFlwMatDocRvslSts**: Material Document, Material Document Year, Posting Date, Goods Movement Sts
- **C_ResvnProcFlwMatDocSts**: Material Document, Material Document Year, Posting Date, Goods Movement Sts
- **C_ResvnProcFlwSts**: Reservation, Base date, ReservationCompletionStatus, Customer, Movement Type
- *Actions:* C_PurchaseOrderTPBlock_item, C_PurchaseOrderTPCancel_approval, C_PurchaseOrderTPCopy_po, A88DE5087ECreate_items_from_ref_documnts, A88DE5087EBCreate_item_from_ref_document, C_PurchaseOrderTPCreate_limit_item, C_PurchaseOrderTPCwr_po, C_PurchaseOrderTPDelete_item, C_PurchaseOrderTPToggle_hierarchy_view, C_PurchaseOrderTPUnblock_item, C_PurchaseOrderTPUndo_delete_item

### Overdue Materials — `MMIM_OVERDUE_GRBLOCKED_SRV`

- **C_MaterialOverdueGRBlocked**: Purchase Order, Purchase Order Item, Days since Posting Date (GR), Days since Posting Date (PO), Internal UoM, Plant, Plant Name, Storage Location, Storage Loc. Name, Material, Material Description, Purchase Order Quantity, Order Unit, GR Blocked Stock, Net Order Value (PO), Currency

### Overdue Materials — `MMIM_MATERIAL_OVERDUE_SIT_SRV`

- **C_MaterialOverdueSIT**: Purchase Order, Purchase Order Item, Material Document (GI), Material Document Item (GI), Material Document Year (GI), Material Document (GR), Material Document Item (GR), Material Document Year (GR), GI/GR Document Selection, Anchor Object Unique ID, Number of Situations, Row Criticality, Purchase Order / Purchase Order Item, Purchase Order Quantity, Order Unit, Purchasing Document Type, Doc. Type Descript., Purchasing Document Category, Purchasing Document Category Name, Created By (PO), Description, Posting Date (PO), Deletion Indicator, Short Description, Receiving Storage Location (PO), Issuing Company Code, Issuing Plant, Issuing Plant Name, Quantity (GI), Material, Material Description, Delivery completed, CompletelyDeliveredExLmt, Movement Type (GI), Posting Date (GI), Created By (GI), Movement Type (GR), Posting Date (GR), Created By (GR), Receiving Company Code, Receiving Plant, Plant Name, Quantity (GR), Storage Location, Batch, Issuing Storage Location, Issuing Batch, Special Stock, Net Order Value (PO), Currency, Material Group, Days in Transit, Days since Posting Date (PO), Delta of GI/GR Date, Delta of PO/GI Date, Internal UoM, Base Unit Goods Rec., SIT Process Type, Cancelation Indicator (GR), Cancelation Indicator (GI), Predicted Deviation, Start Offset for a SiT Shipping Duration, Forecast Delivery Date, Predicted Delivery Days to PO Post Date, Planned Delivery Days to PO Post Date, actual Delivery Date, Current Duration of Shipping, StkInTransitDelivDteCritlty, Planned Delivery Date (PO), Delivery Document (GI)
- *Actions:* SetPODeliveryCompletedIndicator

### Overdue Materials — `C_SITNINSTANCETP_CDS`

- **C_SitnInstanceTP**: Instance ID, Situation Type ID, Anchor Obj. Key, Trigger Obj. Key, Occurred, Display Sequence, Anchor Object, Page Var. Enabled, Sitn Template ID, SAP Fiori ID, Page ID, Element ID, Sitn Short Text, Situation Type Long Text, URL to Documentation, Detail Link, Situation Name, Trigger Object, Page Variant ID
- **C_SitnRelatedSituation**: Instance ID, Related Object ID, Situation Type ID, Related Object Key, SAP Object Type, SAP Obj Node Type, Anchor Obj. Key, Anchor Object Key, Occurred, Anchor Object Type, Sitn Short Text
- *Actions:* SetStatusToDone, TrackInstanceDisplayed, TrackInstanceIndicated, TrackInstancePreviewed, TrackInstceDspdFrmMngSitnTypes, TrackInstceDspdFrmMySituations, TrackInstceDspdFrmNotification

### Overview Inventory Management — `MM_IM_MANAGER_OVP_FILTER_SRV`

- **C_MatManFilterBarOvrVwPg**: Plant, Storage Location, Material, Material Description, Plant Name
- **C_PurOrdOverdueNotReleasedResult**: ID, Purchase Order, Item, Supplier, Supplier Name, Material, Material Name, Plant, Plant Name, Storage Location, Storage Location Name, Order Unit, PurchaseOrderItemStatus, Pur. Doc. Stat. Name, Next Delivery Status, Display Currency, Overdue Days, Ordered Quantity, IsOverdue, Open PO Net Value

### Overview Inventory Management — `MMIM_MULTIPLE_MATERIAL_SRV`

- **MaterialMultiStockByDate**: Base Unit, CO2e Footprint Quantity, Batch, Unit, Current Value of Blocked Stock, Current Value of Blocked Stock in Display Currency, Blocked Stock, Value of Blocked Stock, Value of Blocked Stock in Display Currency, Reporting Date, Currency, Unrestricted Stock, Current Value of Unrestricted Stock, Current Value of Unrestricted Stock in Display Currency, Value of Unrestricted Stock, Value of Unrestricted Stock in Display Currency, Customer, Customer Name, Display Currency, GENERATED_ID, Current Value of Valuated GR Blocked Stock, Valuated GR Blocked Stock, Value of Valuated GR Blocked Stock, Current Value of Valuated GR Blocked Stock in Disp. C., Value of Valuated GR Blocked Stock in Display Currency, Special Stock Type, Special Stock Type Description, Inventory Valuation Type, Production Date, Material, Material Group, Material Group Name, Material Description, Deletion Flag for Material, Plant, Plant Name, Current Value of Stock in Quality Inspection, Stock in Quality Inspection, Value of Stock in Quality Inspection, Current Value of Stock in Quality Inspection in Disp. C., Value of Stock in Quality Inspection in Display Currency, Resource, Current Value of Restricted Stock, Current Value of Restricted Stock in Display Currency, Restricted Stock, Value of Restricted Stock, Value of Restricted Stock in Display Currency, Current Value of Blocked Stock Returns, Current Value of Blocked Stock Returns in Display Currency, Blocked Stock Returns, Value of Blocked Stock Returns, Value of Blocked Stock Returns in Display Currency, Sales Order, Sales Order Item, Check Zero Quantity, Shelf Life Expiration Date, Stock Selection Type, Current Value of Stock in Transit, Current Value of Stock in Transit in Display Currency, Stock in Transit, Value of Stock in Transit, Value of Stock in Transit in Display Currency, Storage Location, Description of Storage Location, Supplier, Supplier Name, Current Value of Tied Empties Stock, Current Value of Tied Empties Stock in Display Currency, Tied Empties Stock, Value of Tied Empties Stock

### Overview Inventory Management — `C_GDSMVTTHROUGHPUTQUERY_CDS`

- **C_GDSMVTTHROUGHPUTQUERYResult**: ID, TotaledProperties, Plant, Material Document Item, Year & Quarter, Year & Quarter (Description), Posting Date, Posting Date (Description), Material, Material Group, Material Type, Storage Location, Material Document Year, Material Document Year (Description), Material Document, Movement Count, Movement Count (Formatted), Issue Count, Issue Count (Formatted), Receipt Count, Receipt Count (Formatted)
- **PlantResult**: Plant, Material Document Item, Year & Quarter, Year & Quarter (Description), Posting Date, Posting Date (Description), Material, Material Group, Material Type, Storage Location, Material Document Year, Material Document Year (Description), Material Document
- **YearQuarterResult**: Year & Quarter, Year & Quarter (Description), Plant, Material Document Item, Posting Date, Posting Date (Description), Material, Material Group, Material Type, Storage Location, Material Document Year, Material Document Year (Description), Material Document
- **MaterialResult**: Material, Plant, Material Document Item, Year & Quarter, Year & Quarter (Description), Posting Date, Posting Date (Description), Material Group, Material Type, Storage Location, Material Document Year, Material Document Year (Description), Material Document
- **MaterialGroupResult**: Material Group, Plant, Material Document Item, Year & Quarter, Year & Quarter (Description), Posting Date, Posting Date (Description), Material, Material Type, Storage Location, Material Document Year, Material Document Year (Description), Material Document
- **MaterialResult**: Material Type, Plant, Material Document Item, Year & Quarter, Year & Quarter (Description), Posting Date, Posting Date (Description), Material, Material Group, Storage Location, Material Document Year, Material Document Year (Description), Material Document
- **StorageLocationResult**: Storage Location, Storage Location (Plant), Material Document Item, Year & Quarter, Year & Quarter (Description), Posting Date, Posting Date (Description), Material, Material Group, Material Type, Material Document Year, Material Document Year (Description), Material Document
- **MaterialDocumentYearResult**: Material Document Year, Material Document Year (Description), Plant, Material Document Item, Year & Quarter, Year & Quarter (Description), Posting Date, Posting Date (Description), Material, Material Group, Material Type, Storage Location, Material Document

### Overview Inventory Management — `C_STOCKQUANTITYVALUEBYTYPE_CDS`

- **C_STOCKQUANTITYVALUEBYTYPE**: ID, TotaledProperties, Stock Material, Product Group, Product Type, Special Stock Type, Special Stock Type (Description), Stock Type, Stock Type (Description), Plant, Plant (Description), Currency, Stor. Location SID, Base Unit of Measure, Valuation area, MATLWRHSSTKQTYINMATLBASEUNIT, MATLWRHSSTKQTYINMATLBASEUNIT (Formatted), Stock Value CC Currency, Stock Value CC Currency (Formatted)
- **Material**: Stock Material, Stock Material (Description), Product Group, Product Type
- **MaterialResult**: Stock Material, Product Group, Product Type, Special Stock Type, Special Stock Type (Description), Stock Type, Stock Type (Description), Plant, Plant (Description), Currency, Stor. Location SID, Base Unit of Measure, Valuation area
- **InventorySpecialStockResult**: Special Stock Type, Special Stock Type (Description), Stock Material, Stock Type, Stock Type (Description), Plant, Plant (Description), Currency, Stor. Location SID, Base Unit of Measure, Valuation area
- **InventoryStockResult**: Stock Type, Stock Type (Description), Stock Material, Special Stock Type, Special Stock Type (Description), Plant, Plant (Description), Currency, Stor. Location SID, Base Unit of Measure, Valuation area
- **CurrencyResult**: Currency, Stock Material, Special Stock Type, Special Stock Type (Description), Stock Type, Stock Type (Description), Plant, Plant (Description), Stor. Location SID, Base Unit of Measure, Valuation area
- **StorageLocation**: Stor. Location SID, Stor. Location SID (Description), Stor. Location SID (Plant), Plant (Description) (Parent Description)
- **StorageLocationResult**: Stor. Location SID, Stor. Location SID (Plant), Plant (Description) (Parent Description), Stock Material, Special Stock Type, Special Stock Type (Description), Stock Type, Stock Type (Description), Currency, Base Unit of Measure, Valuation area
- **MaterialBaseUnitResult**: Base Unit of Measure, Stock Material, Special Stock Type, Special Stock Type (Description), Stock Type, Stock Type (Description), Plant, Plant (Description), Currency, Stor. Location SID, Valuation area

### Overview Inventory Processing — `LE_SHP_WHSE_CLERK_OVP_SRV`

- **C_WhseClerkInbDeliv**: Delivery, Shipping Point, Supplier, Total Weight, Unit of Weight, Volume, Volume Unit, Delivery Date
- **C_WhseClerkOutbDeliv**: Outbound Delivery, Shipping Point, Ship-to Party, Pland Gds Mvmnt Date, Document Date

### Post Goods Receipt for Process Order — `MMIM_GR4PO_DL_SRV`

- **GR4PO_DL_Header**: Delivery, Source of Goods Receipt, Order category, Purchasing Document Category, Purchasing Document Type, Purchasing Document Type Name, Document Date, Posting Date, Delivery Note, Bill of Lading, Vendor Account Number, Vendor Name, Supplying Plant, Supplying Plant Name, External Delivery ID, Document Header Text, Document management object key, Version for Printing Slip, Order Type, Planned Start Date, Planned End Date, Material Document, Material Document Year, Field Control of Printing, Field Control of Bill of Lading, Field Control of Note, Field Control of Delivery Note
- **GR4PO_DL_Item**: Delivery, Item, Source of Goods Receipt, Subitem of Splitted Items, Account Assignment Category, Account Assignment Category Description, Plant, Name 1, Stor. Location, Description, Storage Bin, Material, Purchase Order Item Text, Batch, Supplier Batch, Purchase Order Quantity, Purchase Order Unit of Measure, Quantity, Open Quantity Unit, NonVltdGRBlockedStockQty, Quantity in UnE, Goods Receipt Qty, Unit of Entry, Stock Type, Goods Movement Type, Project Def., WBS-Element, WBS Element, G/L Account Number, GL Account Name, Unloading Point, Goods Recipient/Ship-To Party, Deliv. Compl., Return Item, Functional Area, Functional Area Name, Profit Center, Profit Center Name, Cost Center, Cost Center Name, Sales Order, Sales Order Item, Document Item Text, Order Number, Inventory Special Stock Type, Inventory Special Stock Type Name, Is Consumption Movement, Goods Receipt is Non-Valuated, Goods Movement Reason Code, Asset Number, Asset Number Name, Sub Asset Number, Shelf Life Expiration Date, Date of Manufacture, Has Multiple Account. Assignment, Account Assignment Number, Multiple Acct. Assgmt. Distribution, Multiple Acc. Assgmt Dist. Name, Partial Invoice Distribution, PartialI nvoice Distribution Name, Multiple Acct. Assgmt. Distr. Percent, Multiple Acct. Assgmt. Distr. Qty, Production Plant, Planned Plant, Supplier, Create Serial Numbers Automatically, Control of Public Sector fields, Fund, Fund Name, Grant
- **PoHelp**: Purchasing Document, Purchasing Document Item, Supplier, Supplier Name, Supplier City Name, Supplying Plant, Supplying Plant Name, Material, Purchasing Document Item Text, Purchasing Document Type, Purchasing Document Type Name, Purchasing Document Category, Purchasing Document Category Name, Pur. Ord. Purchasing Organization, Pur. Ord. Purchasing Group, Plant, Is completely delivered, Purchasing Document Item Category
- **GR4PO_DOC_Ref**: Delivery, Source of GR, Reference Document Number, Reference Document Year, Semantic object name, Action name for navigation, Parameters for navigation, Document type description, Creation success indicator, Service name, Annotation name, Navigation path
- **GR4PO_DL_SubItem**: Delivery, Item, Source of Goods Receipt, Account Assignment Number, Parent Reference Doc Line ID, Parent splitted item, Material, Description, Plant, Name 1, Batch, Batch Control, Movement Type, Open Quantity, Open Quantity Unit, Entry Quantity in UnE, Unit of Entry, Issued Quantity, Valuation Type, Valuation Type Field Control, Component ID, Quantity in Base Unit, Base Unit of Measure, Control Field of Serial Numbers, Create Serial Numbers Automatically, Sales Order, Sales Order Item, Project Def., WBS-Element, Inventory Special Stock Type, Inventory Special Stock Type Name, Shelf Life Expiration Date, Date of Manufacture, Goods Movement Reason Code, Stor. Location, WBS Element
- **GR4PO_DL_SerialNumber**: Order, Item, Source of GR, ParentItem of SplitItem, Parent ComponentID, Serial Number
- **MaterialBatchHelp**: Delivery, Item, Material, Plant, Storage Location, Batch, Shelf Life Expiration Date, Date of Manufacture, Posting Date, Source of Goods Receipt, Goods Movement Type, Unrestricted-Use Stock, Stock in Quality Inspection, Returns, Stock Transfer (Storage Location), Blocked Stock, Restricted-Use Stock, Valuated Goods Receipt Blocked Stock, Base Unit of Measure, Valuation Type, Supplier Batch, Batch Exist for Material
- **StockIndicator**: Delivery, Item, Source of Goods Receipt, Account Assignment Number, Reference Line ID, Parent ComponentID, Batch Control, Stock Type, Short Descript., Goods Movement Type, Control of Reason Code Table Field, Control of Expiration Date, Control of Manufacture Date, Automatic creation of storage location allowed, Control of Supplier Batch, Control Field of Serial Numbers
- **HMmimGr4inbdel**: Delivery Document, Delivery Document Item, Supplier, Supplier Name, External Delivery ID, Purchasie Order, Purchasie Order Item, Supplier City Name, Material, Delivery Document Item Text, Plant, Plant Name, Purchasing Organisation, Purchasing Group, Shipping Point, Shipping Point Name
- **C_BatchTP**: Batch, Material, Plant, Batch Restricted, Batch Status, BatchRestrictionStsCriticality, Marked for Deletion, Shelf Life Expiration Date, Date of Manufacture, Next Inspection Date, Date for Free Use 1, Date for Free Use 2, Date for Free Use 3, Date for Free Use 4, Date for Free Use 5, Date for Free Use 6, Batch Definition, Table, Is Subordinate Batch, Supplier, Supplier Batch, Ctry/Reg. of Origin, Region of Origin, Short text for batch, Object, Side effect data, Authorization Group, Internal Object No., Valuation Type
- **CharacteristicsGroup**: Context Id, Object, Number, Char. Group, Description, ValidationStatus
- **Characteristic**: Context Id, Sort Key, Object, Number, Internal char., Description, Format, Number Of Master Data Values, Template, With Template, Has Assigned Value, Inconsistent, Value Contradiction, Has Long Text, Int. Unit Meas., Required, Number of Chars, Formatted Value Range, Hidden, Addnl Values, No input, Single-value, Interval Values, Domain Has Interval Values, Change Timestamp, Dependency Object Number, Has Default Values, Values only set by Object Dependencies, Currency, Has Value Proposal, Proposal Confidence, Master Data Domain Has Interval Values
- **CharacteristicValue**: Context Id, Object, Number, Internal char., Char. Value ID, Int. Unit Meas., Currency, Code, Description, Dependency object number, Is Default Value, Is Excluded Value, Exclusion Type, Is Readonly, Set by Object Depende, Formatted Value from, Formatted Value to, Technical Value from, Technical Value to, Technical Value, Is Proposal, Proposal Confidence, Has High Precision, Is Selected, Technical Value Display, Sort Key, Is Master Data Value
- **ClassificationInstance**: Status, Context Id, Object, Semantic Object, Class Type, Class, Class Type Description, Description, Disable Add Assgmt, Disable Remove Assgmt, Enable Proposals
- **ConfigurationInstance**: Configuration Validation Status, Context Id, Configuration Validation Status Description, Configuration Instance, Parent Instance, Material, Material Description, Status, CFG Status Type, Status Description
- **Operation**: Group, Name, Ref TList type, Excl. Rtg. Item flag, Ref. group, Has PRT, Ref. group cntr, Has Component, Ref. sequence, Standard Value Key, Node, Oper./Act., Sequence, Task List Type, Group Counter, Control Key, Op. Short Text, Routing Node Type, Assgmt no., Work Center, Work Center Description
- **InconsistencyInformation**: Context Id, Instance Id, Int.no., Description, Depend type, Short Descript., Material, Has Documentation, Facet Inconsistency Type
- **TraceEntry**: BAdI Implementation, Routing Text, BAdI Name, Group, Node, Oper./Act., Sequence, Task List Type, Group Counter, BOM Comp. ID, Component, Item, Counter, PRT Item Count., Class, Context Id, String Value, Value ID, Entry Number, Formatted Value from, Formatted Value to, Has Detail, Has High Precision, Object, Interval Type, Message Type ID, Meta-Text, Routing Node ID, Routing Node Type, Int.no., Assgmt no., Dependency, Op. Short Text, Text for PRT, PRT, Roundtrip Number, SubProcedureIdx, Technical Value, Technical Value from, Technical Value to, Text Number, Level, Trace ID, Time stamp, Simulation Environment: Routing Tree ID, Value Set By, Variant Condition Value, Trace View Relevance
- **TraceObjectDependency**: Int.no., DepObjectID, Result Value Text, Result Type Text, SubProcedureIdx, Dependency
- **InconsistencyInformationDetail**: Context Id, Material, Dependency, Description, Instance Id
- **BOMNodeHeader**: BOM Comp. ID, BOM Internal ID, Header DraftUUID, BOM category, Usage, AlternativeBOM, BOM Status, Short Descript., Usage text, Des. BOM status
- **Sequence**: Sequence Desc., Excl. Rtg. Item flag, Lot Size From, Lot Size To, ObjectDependencyAssgmtNumber, Task List Unit, Alignment Key, Task List Type, Branch Operatn, Group, Return Operatn, Group Counter, Sequence
- **ChangeDocument**: Document Number, Context Id, Instance Id, Material, Description, Char. value ID, Change Ind., Text, Time Stamp
- **ConfigurationMaterialVariant**: Context Id, Object, Product, Plant, Int. object no., Product Description, Full Match, val. diff. no
- **ConfigurationDifferenceItem**: Difference ID, Parent Difference ID, Hierarchy Level, Drill state, Difference Type, Difference Item Type, Instance ID, Goup ID, Value ID From, Value ID To, Value From, Value To, Value Description, Component, Component Description
- *Actions:* ComponentMatQty, BatchCreate, MatlPlntControlDpdtFields, ConversionQty, NumberOfLabelsToBePrinted, NumberOfSlipsToBePrinted, ShelfLifeExpirationDate, ClassificationInstanceAssign, ClassificationInstanceUnassign, CreateOrderBOM, LoadClassificationProposal, ActivateTrace, DeactivateTrace, ClearTrace, IsTraceActive, CalculateDifferences, DeleteBOMItem, ExplodeBOM, SwitchToETO, ClearCharacteristic, SetETOStatus, ComputeDefaultUoM, ValidateConfigurationInstance, ValidateConfiguration, SetPreferredVariant, CreateFullyMatchingProductVariant, ConfigurationLock, ConfigurationUnlock, ExplodeRouting, CalculatePricing, ResetConfiguration, CalculateAlternativeValues, CharacteristicValueAssign, CharacteristicValueUnassign, SetExpandPagingForCstics

### Slow or Non-Moving Materials — `MMIM_SLOWORNONMOVINGMATERIAL_SRV`

- **C_SlowOrNonMovingMatlOPgResult**: ID, Material, Plant, Batch SID, Supplier SID, Sales order, Sales order item, Customer SID, Add. Supplier for Special Stock, Special Stock Type, Stock Type, Base Unit of Measure, Stock Quantity, Stock Value CC Currency, Stock Value, Date of Last Consumption, Date of Last Posting, Days w/o Consumption, Days without Posting, Currency, Display Currency, Material Group, Material Group Description, Material Type, Material Type Description, Material Description, Plant Name, Consumption Quantity, Slow-Moving Indicator, Use in BOMs, Reference Date, Days with Low Consumption
- **C_SlowOrNonMovingMatlOPgHdr**: Display Currency, Calendar Date, Days with Low Consumption, Inventory Consumption Group, Material, Plant, Base Unit of Measure, Stock Quantity, Stock Value CC Currency, Currency, Stock Value, Date of Last Consumption, Date of Last Posting, Days w/o Consumption, Days without Posting, Days with Posting, Consumption Quantity, Slow-Moving Indicator, Reference Date, Material Group, Material Group Desc., Material Type, Material Type Desc., Material Description, Plant Name
- **C_SlowOrNonMovingMatlPredictedResult**: ID, YearPeriod, Stock Material, Plant, Base Unit of Measure, StartDate, EndDate, MatlWrhsStkQtyInMatlBaseUnit, CnsmpnQtyInBaseUnitOnRefDate, Slow-Moving Indicator
- **C_SlowOrNonMovingMatlQryResult**: ID, Material, Plant, Storage Location, Batch, Supplier, Sales Order, Sales Order Item, WBS Element, Customer, Add. Supplier for Special Stock, Special Stock Type, Stock Type, Base Unit of Measure, WBS Element Name, Stock Quantity, Stock Value CC Currency, Stock Value, Date of Last Consumption, Date of Last Posting, Days w/o Consumption, Days without Posting, Currency, Display Currency, Product Group, Material Group Description, Product Type, Material Type Description, Product Description, Plant Name, Storage Loc. Name, Consumption Quantity, Slow-Moving Indicator, Use in BOMs
- **C_SlowOrNonMovingMatlTmeSersResult**: ID, YearPeriod, Stock Material, Plant, Base Unit of Measure, StartDate, EndDate, MatlWrhsStkQtyInMatlBaseUnit, CnsmpnQtyInBaseUnitOnRefDate, Slow-Moving Indicator, Use in BOMs
- **C_SlowOrNonMvgMatlBOMUsage**: Date data element for SYST, Bill of Material, Alternative BOM, BOM Version, Change Number, Material, Plant, BOM Usage, Component, Valid From, Valid to
- **C_SlowOrNonMvgMatlCnsmpnByMvtResult**: ID, Stock Material, Plant, Base Unit of Measure, Movement Type, Movement Type Text, MatlWrhsStkQtyInMatlBaseUnit, MatlCnsmpnQtyInMatlBaseUnit

### Stock Reporting Overview — `UI_STOCKREPORTING_O2`

- **C_MatlStockDocumentItemSet**: Document Set Id, Set Element Id, Material Document, Material Document Year, Material Document Item, Quantity, Base Unit of Measure
- **C_MatlStockReportOverview**: Stock Report ID, Stock Report Number, Stock Report Year, Collection Subs. Id, Document Set Id, Send Empty Reports, Processed By, Processed At, Report Period Start, Report Period End, Processing Step, Processing Status, Step Error Message, Criticality, Supplier, Company Code, Plant, Subscription Number, Stock Reporting Subscription Id Item, Subscription Run, Reporting Procedure, Reporting Frequency, Short Description
- *Actions:* DuplicateOutput, RetryOutput

### Transfer Stock — `MMIM_STO_SRV`

- **StockTransferOrderItem**: Purchasing Document, Iss. Stor. Loc., Item, Plant, Storage Location, Material, Batch, Stock Type Reference, Purchase Order Quantity, Delivery Date, Scheduled Quantity, Purchase Order Unit of Measure
