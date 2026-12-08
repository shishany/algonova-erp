# SAP reference — Retail

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 42

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Allocation Table | SAPUI5 | rfm.allocationtable.ops1 |
| Analyze POS Outbound | TR | WPER2 |
| Analyze by Store | TR | WPHF |
| Assign Reference Stores | TR | WESREFS |
| Control IDoc Enqueue | TR | RWPOS_PARA |
| Copy POS Outbound Message | TR | WDL_COPY |
| Create Assortment List | TR | WDBM_HPR_ALV |
| Create Delta Version | TR | WDBU_HPR_ALV |
| Create Initial Version | TR | WDBI_HPR_ALV |
| Create Version | TR | WBBV_HPR_ALV |
| Define Filter | TR | WESF |
| Delete Application Log | TR | WESLOGDEL |
| Delete Error Messages | TR | WDLS |
| Delete Status | TR | WDTS |
| Display Application Log | TR | WESLOG |
| Display Application Log | TR | WOPD |
| Display Reference Stores | TR | WESREFAPPLIMPL |
| Display Versions | TR | WBBS_ALV |
| Generate Messages | TR | WESOUT |
| List Versions | TR | WJB5 |
| Maintain Sales Audit | TR | WPED |
| Monitor Business Data Replication logs | SAPUI5 | nw.core.applogs |
| Monitor POS Communication | TR | WPER |
| Reorganize POS Outbound IDocs | TR | WDSR2 |
| Reorganize Status | TR | WDSR |
| Reorganize Versions | TR | WBBR |
| Repeat POS Inbound | TR | WPIA |
| Replicate Business Data | TR | RFM_ODS_REPLICATE |
| Replicate Business Data | SAPUI5 | rfm.replicate.busdatas1 |
| Restart Assortment List Run | TR | WDBR_HPR |
| Schedule POS Inbound Service | FAIL |  |
| Send Delta POS Outbound | TR | WPMU |
| Send Initialization POS Outbound | TR | WPMI |
| Send POS Outbound | TR | WPMA |
| Simulate Finance Processing | TR | WPUF |
| Simulate Goods Movement Processing | TR | WPUW |
| Simulate Import | TR | WJB3 |
| Simulate Master Data Processing | TR | WPUS |
| Simulate Physical Invent. Processing | TR | WVFI |
| Simulate Store Order Processing | TR | WVFB |
| Simulate Transaction Processing | TR | WPUK |
| Site | SAPUI5 | rfm.site.ops1 |

## Data models behind the Fiori apps

### Allocation Table — `RFM_ALLOC_TABLE_OP_SRV`

- **C_AllocationTableItemObjPg**: Allocation Table, Item, Product, Product Description, Product Category, Activation Status, Maintenance Status, Created On, Created By, Changed On, Changed By, Cross-Plant Configurable Product, Item of Configurable Product, Product Group, Product Group Desc., Planned Quantity, Confirmed Quantity, Unit of Measure, Reference Purchase Order, Reference Promotion, Description, Reference Contract, Reference Shipping Notification, Number of Recipients, Subsequent Documents
- **C_AllocationTableObjPg**: Allocation Table, Allocation Table Description, Activation Status, Maintenance Status, Created On, Created By, Changed On, Changed By, Allocation Table Type, Creating Application, Number of Recipients, Purchasing Organization, Purchasing Group, Subsequent Documents
- **C_AllocationTableObjPgSupplier**: Allocation Table, Supplier, Name of Supplier, Region, Postal Code, City, Street, Country/Region
- **C_AllocTableStoreObjPgProduct**: Allocation Table, Item, Store Group, Store, Product, Product Description, Cross-Plant Configurable Product, Product Group, Product Group Desc., Planned Quantity, Confirmed Quantity, Unit of Measure, Distribution Center, Site Name, Supplier, Name of Supplier, Delivery Date, STO Number, STO Item Number, Outbound Delivery, Outb. Delivery Item
- **C_AllocTableStoreObjPgPurOrd**: Allocation Table, Store, Purchase Order, Supplier, Name of Supplier, Purch. Organization, Purchasing Group, Purchase Order Date, Document Type
- **C_AllocTableStoreObjPgSTO**: Allocation Table, Store, STO Number, Supplier, Name of Supplier, Purch. Organization, Purchasing Group, Purchase Order Date, Document Type
- **C_AllocTblItemObjPgRcvgCust**: Allocation Table, Item, Store Group, Store, Customer, Name of Customer, Planned Quantity, Confirmed Quantity, Unit of Measure, Distribution Center, Site Name, Supplier, Name of Supplier, Delivery Date
- **C_AllocTblItemObjPgRcvgStore**: Allocation Table, Item, Store Group, Store, Site Name, Keyword, Int. class no. plant, Planned Quantity, Confirmed Quantity, Unit of Measure, Distribution Center, Supplier, Name of Supplier, Delivery Date
- **C_AllocTblItemObjPgSuplgDC**: Allocation Table, Item, Distribution Center, Site Name, Planned Quantity, Confirmed Quantity, Unit of Measure, Supplier, Name of Supplier, Method
- **C_AllocTblItemObjPgVariant**: Allocation Table, Item, Superior item, Product, Product Description, Planned Quantity, Confirmed Quantity, Unit of Measure, Purchase Order, Retail Promotion, Description, Subsequent Documents
- **C_AllocTblItmObjPgRcvgDistrCtr**: Allocation Table, Item, Store Group, Store, Distribution Center, Site Name, Keyword, Int. class no. plant, Planned Quantity, Confirmed Quantity, Unit of Measure, Supplier, Name of Supplier, Delivery Date
- **C_AllocTblObjPgReceivingStore**: Allocation Table, Store, Site Name, Region, Postal Code, City, Street, Country/Region, Phone, Fax, E-Mail, Store Group, Keyword, StoreGroupInternalID, Allocation Table Type, Activation Status, Maintenance Status, Reference Promotion, Description, Promotion Type, Delivery Date
- **C_AllocTblObjPgSubsqnt3rdPtyPO**: Allocation Table, Purchase Order, Supplier, Name of Supplier, Order Date, Document Type
- **C_AllocTblObjPgSubsqntDeliv**: Allocation Table, Outbound Delivery, Ship-to Party, Name of Customer, Overall Status, Planned Goods Movement Date, Delivery Date
- **C_AllocTblObjPgSubsqntPurOrd**: Allocation Table, Purchase Order, Supplier, Name of Supplier, Order Date, Document Type
- **C_AllocTblObjPgSubsqntSlsOrder**: Allocation Table, Sales Order, Customer, Sold-to Party, Name of Customer, Sales Organization, Distribution Channel, Overall Status, Delivery Status, Order Date, Net Value, Document Currency, Document Type
- **C_AllocTblObjPgSubsqntSTO**: Allocation Table, Stock Transport Order, Supplying Distribution Center, Order Date, Document Type
- **C_AllocTblObjPgSuplgDistrCtr**: Allocation Table, Distribution Center, Site Name, Region, Postal Code, City, Street, Country/Region

### Monitor Business Data Replication logs — `APL_LOG_MANAGEMENT_SRV`

- **ApplicationLogOverview**: Creation Date, Severity Text, Creation Time, Log Handle, Created By, Severity, Category Description, Log Number, Subcategory Description, Date From-To, Category, Subcategory, External Reference, Created By ID, Items
- **ApplicationLogHeader**: Severity Text, Application log: Standard text, Subcategory Description, Subcategory ID, Severity, Category Description, Category ID, Data Type, Application Log: Total Number of Messages, Application Log: Number of W Messages, Application Log: Number of S Messages, Application Log: Number of I Messages, Application Log: Number of E Messages, Application Log: Number of A Messages, Label, Log number, Application Log: Log Handle, Application Log: User that changed the log, Application Log: Time of last change, Application Log: Date of last change, External Reference, Application Log: Expiration Date, Created by User, Created By, Creation Time, Creation Date, Created At
- **LogSubObject**: Category ID, Subcategory ID, Category Description, Subcategory Description

### Replicate Business Data — `UI_RFM_RPLCTBUSINESSDATA`

- **ReplicateBusinessData**: Business Data, Available for Replication, Replication Data, Replicated Data, Replication Mode, Last Successful Replication, Last Run Status, Handle
- *Actions:* ReplicateODSBusinessData, Simulate

### Site — `RFM_SITE_OP_SRV`

- **C_SiteObjPg**: Site, Site Name, Site Category, Category, Site Opening Status, Time Zone, Open Goods Receipts, Street, Postal Code, City, Phone, Fax, Email, Sales Organization, Distribution Channel, Purchasing Organization, Calendar, Outbound Profile, Inbound Profile, Currency, Blocking Period, Block from, Block to, Blocking Reason, Opening Date, Closing Date, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday
- **C_SiteObjPgAllocationTable**: Store, Allocation Table, Allocation Table Description, Number of Products, Activation Status, Maintenance Status, Delivery Date, Allocation Table Type
- **C_SiteObjPgAssortment**: Assortment, Sequence Number, Description, Category, Listing Condition Is to Be Created
- **C_SiteObjPgProductGroup**: Customer, Product Group, Product Group Desc., Department
- **C_SiteObjPgPurchaseOrder**: Plant, Purchase Order, Supplier, Name of Supplier, Sup. Site, Plant Name, Purchasing Organization, Purchasing Group, Order Date, Document Type, Doc. Type Descript.
- **C_SiteObjPgReceivingPoint**: Customer, Receiving Point, Unloading Point, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday
- **C_SiteObjPgRetailPromotion**: Customer No. - Plant, Retail Promotion, Description, Start, End, Number of Products, Sales Price Activation, Sales Organization, Distribution Channel, Purch. Organization, Purch. Group, Promotion Type, Promotion Announcement
- **C_SiteObjPgSupplyingSite**: Customer, Product Group, Valid to, Valid from, Site, Product Group Description, Site Name, Category, Priority
