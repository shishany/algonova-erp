# SAP reference — Trading

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 14

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Analyse Long Short | TR | WB2L |
| Change Portfolio | TR | POFO32 |
| Change Trading Contract | TR | WB22 |
| Create Portfolio | TR | POFO31 |
| Create Trading Contract | TR | WB21 |
| Display Association | TR | S_P0D_25000044 |
| Display Conditions | TR | WBOLI |
| Display Portfolio | TR | POFO33 |
| Display Trading Contract | TR | WB23 |
| Execute Trading Processes | TR | WTEW |
| Manage Trading Contracts | SAPUI5 | ci.globaltrade.tc.manages1 |
| Monitor Item Status | TR | WB29_OPEN |
| Monitor Profit | TR | WB29_PROFIT |
| Process Trading Expenses | TR | WB2_EWB |

## Data models behind the Fiori apps

### Manage Trading Contracts — `ui_trdgcontr_managev4`

- **TrdgContr**: Trading Contract, Contract Type, Contr. Type Descrip., Sold-to Party, Name of Customer, Release for Document, Desc. of Rel. Sts for Fllw-On Doc. Gnrtn, Application Status, Applic. Status Name, Document Currency, Consol.  item exists, Short Description, Network Status, Prc. Status, Supplier, Name of Supplier, Purch. Organization, Purch. Org. Name, Purchasing Group, Purchasing Grp. Name, Sales Document Type, Description, Created By, Last Changed By, Release Status Criticality in TC, Person Responsible, Created On, Changed On, Sales Organization, Sales Organization Description, Distribution Channel, Distribution Channel Description, Division, Division Description, Sales Group, Sales Group Description, Customer Group 1, Customer Group 2, Customer Group 3, Customer Group 4, Customer Group 5, Sales Document Date, Order Reason, Collective Number, Supplement, Product Usage Category, Reference, Net Value, Exchange Rate, Exchange Rate Date, Sales Pricing Date, Alt.Tax Classific., Tax Class.2 Customer, Tax Class.3 Customer, Tax Class.4 Customer, Tax Class.5 Customer, Tax Class.6 Customer, Tax Class.7 Customer, Tax Class.8 Customer, Tax Class.9 Customer, Tax Departure C/R, Country/Region Name, Tax Dest. Ctry/Reg., Shipping Conditions, Complete Delivery, Delivery Block Reason, Delivery Block Desc., Company Code, Company Name, Risk Category
- **CustomerQuickView**: Customer, Name, BusinessPartnerImageURL, Postal Code, City, Country/Region Key, Name 2
- **Plant**: Plant, Plant Name, Valuation Area, Customer No Plant, Sppl. No. Plnt, Factory Calendar, Purch. Organization, Sls Organization ICB, Address, Plant Cat., Distrib.Channel, Interco. Billing Div, Language Key, Archiving Flag
- **StorageLocation**: Plant, Storage Location, Storage Loc. Name, Sales Organization, Distribution Channel, Division, Authorization check, HU reqmnt, Validity
- **CompanyCode**: Company Code, Company Name, City, Country/Region Key, Currency, Language Key, Chart of Accounts, Fiscal Year Variant, Company, Credit Control Area, Description, Alternative COA, FM Area, Address, Taxes on Sls/Purc., VAT Registration No., Extended WTax Active, Controlling Area, Controlling Area Name, Field status variant, Output Tax Code, Tax Determ.with Doc.Date, Tax Date, Net Discount Base
