# SAP reference — Insurance

Read-only reference from a structural review of a live S/4HANA launchpad (8 Dec 2026): app catalogue and service metadata only, no business data. Use for requirements; never copy names or texts into Algonova.

Apps: 13

## Apps

| App | Type | Transaction / component |
| --- | --- | --- |
| Bonus-Malus | TR | /MVA/AMC_BMSTART |
| Change Business | TR | /PM0/ABC_A |
| Change of Insurer Certificate (CIC) – DE | TR | /MVA/AMC_ICDESTART |
| Customer 360 | SAPUI5 | fs.ins.customer360s1 |
| Inquiry (Expert Mode) | TR | /PM0/ABC_D |
| Insurance Information System (IIS) – AT | TR | /MVA/AMC_ICASTART |
| Maintain Insurable Object | TR | /PM0/ABC_OM |
| New Business | TR | /PM0/ABC_N |
| Policy Inquiry | SAPUI5 | fs.ins.pm.policyinquirys1 |
| Registration - AT | TR | /MVA/AMC_RSSTART |
| Registration - DE | TR | /MVA/AMC_RSDSTART |
| Reset | TR | /PM0/ABC_R |
| Reversal | TR | /PM0/ABC_C |

## Data models behind the Fiori apps

### Customer 360 — `UI_INSURCUSTOMER360`

- **C_InsurCust360BPIdentification**: Business Partner, Identification Type, ID Number, Description, Authorization Group
- **C_InsurCust360Claims**: Claim Number, Contract, Created On/At, Days From Claim Creation, Status, Incident Type, Date of Loss/Claim, Claim Type, AuthGroup (VIP), InsurClmPaytAmt, InsurClmReserveAmount, InsurClmPaymentCurrency, Currency, Participant BP No., IncidentType Nm, Status Description, InsurClmStatusCriticalityCat
- **C_InsurCust360CustDetails**: Customer ID, BP Category, Authorization Group, Customer Name, Purpose Completed, BusinessPartnerInitialsName, Date of Birth, Sex Description, Occupation, Description, Age, Address, PhoneNumber, EmailAddress, Postal Code, Cell Phone, InsurPlcyCrcy, InsurClmPaymentCurrency, Active Policies, InsurPlcyNmbrsCritlty, Claims, InsurClmNmbrsCritlty, Total Premium, Incurred Loss, Payments, InsurPlcyPremPaytCritlty
- **C_InsurCust360PaytItems**: ID, Business Partner, Contract, Policy, Document Number, Currency, CAOpenAmountInTransactionCrcy, Net Due Date, InsuranceContract, InsurancePolicy, Status, InsurPlcyPremPaytCritlty, Authorization Group, Template Long Name
- **C_InsurCust360Policies**: Policy Number, Policy UUID, Business Partner, Template Long Name, Policy Start, Active/Inactive Sts, InsurPolicyStatusName, InsurPlcyStatusColorCode, Authorization Group
- **C_InsurCust360Submissions**: Business Partner, Submission Number, Sales Product, Contract Validity, Submission Status, Ann. Prem. After Tax, Currency, Authorization Group

### Policy Inquiry — `UI_POLICYINQUIRY`

- **BusinessPartner**: Business Partner, BP Category, Authorization Group, Purpose Completed, Business Partner Name, Last Name, First Name, Date of Birth, Telephone, E-Mail Address, Female, Male, Unknown, Sex Description, Sex, Address, BusinessPartnerInitialsName
- **ChangeHistory**: Application UUID, Policy UUID, Contract Key, Journal Number, Coverage Key, Coverage Package ID, Subcoverage Key, Sequence Number, Effective Date, Processing, UTC Time Stamp, Changed By, Note Required, Application Number, Processing Text, Contract, Company ID, Auth. Sales Prod. Module Group
- **Claims**: Claim, Contract, Status, Incident Type, Date of Loss, Cause, Claim Cause Name, Claim Type, AuthGroup (VIP), Reserve Amount, Payment Amount, Currency, InsurClmPaymentCurrency, Policy
- **Clauses**: Policy UUID, Contract Key, Coverage Package ID, Coverage Key, Subcoverage Key, Ins. Obj. No., Clause ID, Text object, Text Name, Language, Clause Long Text UUID, Clause, Template Short Name, Template Long Name, Journal Number, Term. Journal No., Indiv. Cl. Agreement, Clause Type, Clause Type Name, Clause Start, Clause End, Time Stamp, Clause Long Text, Company ID, Auth. Sales Prod. Module Group
- **Contract**: Policy UUID, Contract Key, Contract Number, Contract Chart Name, Journal Number, Term. Journal No., Prod. Package Key, Company ID, Product, Template Long Name, LoB Name, Logo URL, Contract Start, Contract End, Active/Inactive Sts, Short Description, InsurContrStatusColorCode, Currency, Annual Premium After Tax, Del.Ann.Prem.Bef.Tax, Main Due Date, Manufacturer ID, Type ID, Construction Year, Usage Ins. Vehicle, Usage, VIN, License Plate Number, Manual List Price, InsurPlcyInsrdVehYrlyMlgeQty, Unit of Yearly Mile, Object Category, Object Type, Insured Object, Payment Frequency, Payment Method, Payment Method Name, Collection Type, Collection Type Dscr, Business Partner, Mandate Reference, Bank Details ID, Payment Card ID, InsurPlcyChartColorCode, InsurPlcyColumnChartColorCode, InsurPlcyBankDetailsName, Vehicle Manufacture Name, Vehicle Type Name, InsurVehicleDescription, Auth. Sales Prod. Module Group
- **ContractPremium**: Policy UUID, Contract Key, Effective Date, Policy Number, Auth. Sales Prod. Module Group, Company ID, Contract, Application Number, Sequence Number, Currency, Annual Premium After Tax, Delta Premium After Tax, Name of Make, Type Name, Vehicle Description
- **ContractOutstandingPremium**: Additional Reference, Policy Number, Contract, InsuranceContract, Currency, CAAmountInTransactionCurrency, InsurPlcyUnpaidPremColorCode
- **Coverage**: Policy UUID, Contract Key, Coverage Package ID, Coverage Key, Journal Number, Term. Journal No., Coverage Number Name, Elementary Product, Template Short Name, Template Long Name, Coverage Start, Coverage End, Coverage State, Coverage State Name, Coverage Status, Short Description, InsurContrStatusColorCode, Reversal Reason, Coverage Reversal Date, Suspension Type, Suspension Start, Suspension End, Sum Insured, Type of Sum Insured, % of Sum Insured, Currency, Time Stamp, Premium ID, Premium Before Tax, Premium After Tax, Premium Type, Premium Exempt, Premium-Exempt EndDt, Ann. Prem. After Tax, Del.Ann.Prem.Bef.Tax, Contract Prem pie Chart Color, Company ID, Auth. Sales Prod. Module Group
- **Deductible**: Policy UUID, Contract Key, Coverage Package ID, Coverage Key, Ins. Obj. No., Subcoverage Key, Deductible ID, Journal Number, Term. Journal No., Type of Deductible, Deductible Type Name, Deductible Amount, Deductible Start, Deductible End, Deductible Template, Template Short Name, Template Long Name, Currency, Deductible Category, Deduct. Percentage, Time Stamp, Company ID, Auth. Sales Prod. Module Group
- **DiscountSurcharge**: Policy UUID, Contract Key, Coverage Package ID, Coverage Key, Ins. Obj. No., Surcharge/Disc. No., Journal Number, Term. Journal No., Surcharge/Discount Template, Template Short Name, Start Date, End Date, Relative Value, Calculation Type, Amount, Reference Value, Reference Value Name, Surch./Disc.Type, Surcharge/Discount, Currency, Time Stamp, Company ID, Auth. Sales Prod. Module Group
- **Driver**: Policy UUID, Contract Key, Coverage Package ID, Coverage Key, Ins. Obj. No., Named Driver ID, Named Driver Templ., Template Short Name, Address, Driver, BusinessPartnerName, Date of Birth, Driver Category ID, Driver Category, Gender, Driver’s License Number, Driver's Lic. Date, Marital Status, Time Stamp, Company ID, Auth. Sales Prod. Module Group
- **ContractColumnChart**: Policy UUID, Contract Key, Contract, Contract Number, Currency, Company ID, Ann. Prem. After Tax, InsurPlcyColumnChartColorCode, Auth. Sales Prod. Module Group
- **LimitAmount**: Policy UUID, Contract Key, Coverage Package ID, Coverage Key, Subcoverage Key, Limit ID, Journal Number, Term. Journal No., Limit PM ID, Template Short Name, Template Long Name, Absolute Limit Amnt, Currency, Time Stamp, Company ID, Auth. Sales Prod. Module Group
- **OpenApplication**: Application UUID, Application Number, Policy UUID, Policy Number, Journal No. to Det. Data, Journal Number, Term. Journal No., Appl. Receipt Date, Application Date, Auth. Sales Prod. Module Group, Business Process No., EffectiveDate, Change Reason, Suppl. Change Reason, Policy Start, Policy Status, Distribution Channel, Company ID, Sales Prod.Templ.ID, Acquisition Type, Prev. Policy Number, Time Stamp, Created By, Business Process, Application Status
- **PolicyOutstandingPremium**: Additional Reference, Policy Number, Currency, CAAmountInTransactionCurrency, InsurPlcyOutStdgPremColorCode
- **Policy**: Policy UUID, Journal Number, Term. Journal No., Policy Number, Auth. Sales Prod. Module Group, InsurancePolicyForNavigation, Contract Number, License Plate, Policy Start, Policy Expiry, Active/Inactive Sts, Status, InsurPlcyStatusColorCode, Sales Product Logo, Business Partner, Prev. Policy Number, Policy Status, Distribution Channel, Company ID, Sales Product Name, Acquisition Type, Time Stamp, Name of Policyholder, Identification Number, Template Long Name
