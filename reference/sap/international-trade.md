# SAP reference — International trade

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 38

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Analyze and Resolve Blocked Documents | SAPUI5 | fcg.sll.blkdtrdcmplncdoc.analyzes1 |
| Assign Customs Offices to Countries | TR | /SAPSLL/CUS_OFF_CO |
| Assign Customs Offices to Routes | TR | /SAPSLL/CUS_OFF_RO |
| Display License Assignments | SAPUI5 | fcg.sll.licdocassgmt.displays1 |
| Manage Countries Under Embargo | SAPUI5 | fcg.sll.embargocntry.manages1 |
| Manage Documents | SAPUI5 | fcg.sll.trdcmplncdoc.manages1 |
| Manage Intrastat Declarations | TR | /ECRS/RP_EDIT |
| Manage Legal Control Rules | NWBC |  |
| Manage Licenses | SAPUI5 | fcg.sll.license.manages1 |
| Manage Providers of Information | TR | /ECRS/POI_EDIT |
| Schedule Content Request to Data Provider | SAPUI5 | nw.core.appjobs |
| Schedule Content Request to Data Provider | SAPUI5 | nw.core.appjobs |
| Schedule Content Request to Data Provider | SAPUI5 | nw.core.appjobs |
| Schedule Postprocessing | SAPUI5 | nw.core.appjobs |
| Schedule Recheck Documents | SAPUI5 | nw.core.appjobs |
| Schedule Reprocessing of Documents | SAPUI5 | nw.core.appjobs |
| Schedule Sales Document Status Update | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Bill of Materials | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Billing Documents | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Changed Master Data | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Contact Persons | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Customer Product Names | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Customers | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Duty-Paid Stock | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Inbound Deliveries | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Material Documents | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Min./Max. Product Prices | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Outbound Deliveries | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Procurement Indicators | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Product Attributes | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Product Prices | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Products | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Purchasing Documents | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Sales Documents | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Supplier Product Names | SAPUI5 | nw.core.appjobs |
| Schedule Transfer of Suppliers | SAPUI5 | nw.core.appjobs |
| Select Dispatches and Customer Returns | SAPUI5 | nw.core.appjobs |
| Select Receipts and Returns to Supplier | SAPUI5 | nw.core.appjobs |

## Data models behind the Fiori apps

### Analyze and Resolve Blocked Documents — `SLL_BLKTRDCMPDOC_ANALYZE`

- **C_TrdCmplncDocBlkdItemResult**: ID, Document Number, Item Number, Legal Regulation, Check Direction, Short Description, Document Category, Plant, Product, Company Code, Partner Ctry/Reg, Country/Region Name, Company Cd. Ctry/Reg, Reason for Block, Net Value, Display Currency, Doc. Currency, Net Amt Displ. Crcy, Definitive Date, Next Action in Days, TrdCmplncCheckOffstDurnCritlty, Document Date, Company Name, Number of Blocks
- *Actions:* RecheckDocument

### Display License Assignments — `UI_SLL_LICENSE_ASSGMT_DSP`

- **TrdCmplncLicDocItmAssgmt**: License Number, Legal Regulation, License Type, Definitive Date, Official License No., Valid From, Valid To, License Owner, Control Class, Commodity Code, Control Grouping, Customs Tariff No., Net Value, Quantity, Unit of Measure, Doc. Currency, Document Number, Document Category, Short Description, Item Number, Check Direction, Product, Product Description, Partner, Partner Name, Partner Ctry/Reg, Country/Region Name
- **TrdCmplncLicWthDocsAssgd**: License Number, Legal Regulation, Legal Reg. Desc., License Type, License Type Desc., Official License No., License Owner, Company Name, Status, Short Description, License Category, Valid From, Valid To, Created By, Changed By, Remark
- **TrdCmplncDocItemBasic**: Document Category, Short Description, Document Number, Item Number, Check Direction, Doc. Company Code, Plant, Product, Partner Ctry/Reg, Country/Region Name, Partner, Document Date, Outb. Proc., Inb. Proc.

### Manage Countries Under Embargo — `SLL_EMBARGOCNTRY_MANAGE`

- **C_EmbargoedCountry**: Legal Regulation, Legal Reg. Desc., Country/Region, Country/Region Name, Valid From, Valid To, Created By, Created At, Changed By, Changed At

### Manage Documents — `SLL_TRDCMPDOC_MANAGE`

- **TrdCmplncDocItemLglCtrlBP**: Legal Regulation, Partner Role, Description, BusinessPartner, Country/Region, Military Use, Nuclear Sector
- **TrdCmplncDocItemWatchListScrng**: Document Category, Document Number, Item Number, Check Direction, Legal Regulation, Short Description, Status, TrdCmplncDocStatus_Crit, Company Code, Plant, Partner Ctry/Reg
- **TrdCmplncDocItemEmbBP**: Legal Regulation, Partner Role, Description, BusinessPartner, Country/Region, Country_Crit, Military Use, Nuclear Sector
- **TrdCmplncDocItemLglCtrl**: Document Category, Document Number, Item Number, Check Direction, Legal Regulation, Short Description, Definitive Date, Status, TrdCmplncDocStatus_Crit, Company Code, Company Name, Plant, Partner Ctry/Reg, Net Value, Doc. Currency, Quantity, Compl. Quantity, Unit of Measure, Control Relevant, Control Grouping, Control Class, Commodity Code, No. Scheme Content, Comment, Changed by User, Customs Tariff No., Outb. Proc., Inb. Proc., Reason, Numbering Scheme, Description, Decided By
- **TrdCmplncDoc**: Document Category, Document Number, Document Cat. Desc., Earliest Delivery Date, Document Date, Legal Regulation, Company Code, Plant, Partner Ctry/Reg, Blocking Status, Block Status Desc., TrdCmplncDocStatus_Crit, Outb. Proc., Inb. Proc.
- **TrdCmplncDocItemDetail**: Document Category, Document Number, Item Number, Check Direction, Short Description, Blocking Status, TrdCmplncDocStatus_Crit, Legal Regulation, Company Code, Plant, Name 1, Partner Ctry/Reg, Country/Region, Product, Item Description, Net Value, Doc. Currency, Quantity, Compl. Quantity, Unit of Measure, Outb. Proc., Inb. Proc.
- **TrdCmplncDocItemEmb**: Document Category, Document Number, Item Number, Check Direction, Legal Regulation, Description, Company Code, Company Name, Plant, Partner Ctry/Reg, Status, Short Description, TrdCmplncDocStatus_Crit, Comment, Reason, Decided By
- **TrdCmplncDocItemLicAssgd**: Legal Regulation, Official License No., ExtTrdCmplncLicense_fc, License Type, Description, Depreciated Value, Doc. Currency, Depreciated Quantity, Unit of Measure, Assignment Type, Short Description
- **C_CommodityCodeForKeyDate**: Valid On, Numbering Scheme, Commodity Code, No. Scheme Content, Valid From, Valid To, Number, Official Description, Concatenated Description, UoM System, 1st Customs Unit, 2nd Customs Unit, 1st Unit, 2nd Unit
- *Actions:* RecheckDocument

### Manage Licenses — `SLL_LICENSE_MANAGE`

- **C_TrdCmplncLicBusPartTP**: Partner Role, Business Partner, BusinessPartnerName, Authorization Group, Purpose Completed
- **C_TrdCmplncLicCommodityCodeTP**: Commodity Code, Official Description, Maximum Amount, Depreciated Amount, Available Amount, Currency, Exceeded Value (%), Maximum Quantity, Dep. Quantity, Available Quantity, Int.Measurement Unit, Exceeded Quant. (%), Amount Level, Quantity Level, Truth Value
- **C_TrdCmplncLicControlClassTP**: Control Class, Official Description, Maximum Amount, Depreciated Amount, Available Amount, Currency, Exceeded Value (%), Maximum Quantity, Dep. Quantity, Available Quantity, Int.Measurement Unit, Exceeded Quant. (%), Amount Level, Quantity Level, Truth Value
- **C_TrdCmplncLicenseTP**: Legal Regulation, License Type, Numbering Scheme, License Number, Official License No., Documents Assigned, License Owner, Status, Short Description, License Category, Valid From, Valid To, Remark, Military Sector, Nuclear Sector, Maximum Amount, Depreciated Amount, Available Amount, Currency, Exceeded Value (%), Maximum Quantity, Dep. Quantity, Available Quantity, Int.Measurement Unit, Exceeded Quant. (%), Created By, Created At, Changed By, Changed At, Amount Level, Quantity Level, Base, Product, Control-Class Spec., Control Grouping, Commodity Code, Country/Region, Doc. No.-Specific, Partner, Company Code, Plant, Tariff Number Spec., Truth Value
- **C_TrdCmplncLicProductTP**: Product, Product Description, Maximum Amount, Depreciated Amount, Available Amount, Currency, Exceeded Value (%), Maximum Quantity, Dep. Quantity, Available Quantity, Int.Measurement Unit, Exceeded Quant. (%), Amount Level, Quantity Level, Truth Value
- **C_TrdCmplncLicTariffNumberTP**: Customs Tariff No., Official Description, Maximum Amount, Depreciated Amount, Available Amount, Currency, Exceeded Value (%), Maximum Quantity, Dep. Quantity, Available Quantity, Int.Measurement Unit, Exceeded Quant. (%), Amount Level, Quantity Level, Truth Value
- *Actions:* C_TrdCmplncLicenseTPActivate, CopyTradeComplianceLicense, CreateTradeComplianceLicense, C_TrdCmplncLicenseTPPrepare, SetTrdCmplncLicenseToActive, SetTrdCmplncLicenseToExpired

### Schedule Content Request to Data Provider — `APJ_JOB_MANAGEMENT_SRV`

- **JobCatalogEntry**: Job Catalog Entry Name, Job Catalog Entry Text, Time Stamp, User Name
- **JobRunSequence**: Job ID, Run ID, Step Number, Sequence Name, Sequence Text, Status, Log, Appl. Log Handle, Spool Intent, Results, Log Intent, Can I see log?, Can I see output?
- **JobTemplate**: Layer Code, Job Template, Template Sequence, Steps, Template Values, Recurrence Pattern, Job Template Name, Job Catalog, Periodic value, Time Stamp, User Name, Indicator for Hidden Job Template, Entry Type, Can I change template?, Can I delete template?, Created By Intern
- **JobTemplateValue**: Job Template Name, Parameter Group Name, Parameter, Job Template Value Identifier, SIGN, Option, Job Template Value, VH Result
- **JobRunOverview**: Job ID, Steps, Log Error Indicator, Status, Duration, Application Log Indicator, Run ID, Job Name, Job Catalog Entry Name, Job Template Name, Created At, Created By ID, Created By, Name, Planned Start, Start, End, Job class, Is Periodic Job, Date From-To, Recurrence Pattern, Periodic value, Schedule Type Code, Appl. Log Handle, Technical Indicator, Entry Type, Spool Intent, Results, Log Intent, Job Frequency, Restart Number, Predecessor Job ID, Predecessor Run ID, Level, Expandable, Number of Logs, Can I see the job Output?, Can I cancel the job?, Can I restart the job?, Can I see Log?, Can I create Job, Can I see details?
- **JobRunValue**: Job name, Job no., Step Number, Parameter, Parameter Group Name, Number, SIGN, Option, Job Template Value, VH Result
- **JobRunApplicationLogDetails**: Job ID, Run ID, Log number, Log ID, Degree of Severity, Description
- **JobRunDetails**: Using Calendar, Appl. Log Handle, Difference from UTC, Job ID, Sign of Difference, Next Planned Start, Time Zone, Last Planned Start, Version Number Component, Description, If Date Falls on Non-Working Day, Job Catalog, Run ID, Job Catalog Text, Recurrence Pattern, Job Template Name, Signed INT2 / int16, Job Template, Schedule Type Code, Created At, Job end type, Created By, Series End, Name, Max. Iterations, Status, On, Planned Start, Start, End, Job class, Duration, Series Start, Periodic Granularity Defined in Job Template, Periodic Value Defined in Job Template, Factory Calendar Workdays, Entry Type, Week Number, Spool Intent, Results, Log Intent, Number of Logs, Can I see log?, Can I see output
- **TimeZone**: Time Zone, Difference from UTC, Time Zone Text, Sign of Difference
- **ApplicationLogHeader**: Appl. Log Handle, ABAP type, MessageContextField1Label, MessageContextField2Label, MessageContextField3Label, MessageContextField4Label, MessageContextField5Label
- **JobTemplateSequence**: Job Catalog, Basic Job Name, Job Template Name, Sequence Name, JobSequencePosition, Sequence Text
- *Actions:* ModifyTemplate, RestartJob, ScheduleJob, CancelJob, CopyJob
