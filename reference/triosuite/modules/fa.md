# Triosuite module: FA

Tables: 63 · procedures: 95

## FAActionTypes  (rows in demo: 3, SetupTableFlag)
Screens: FA Action Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note text

## FABalanceRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA Balance / رصيد الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupsDescriptionEn varchar(-1), FAGroupsDescriptionAr varchar(-1), FACategories varchar(250), FACategoriesDescriptionEn varchar(-1), FACategoriesDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn varchar(-1), FAsDescriptionAr varchar(-1), FAStatus varchar(250), FAStatusDescriptionEn varchar(-1), FAStatusDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), GroupByTypeID varchar(50), CreatedUser int, CreatedDate datetime

## FABalanceTemp  (rows in demo: 0)
Screens: FA Balance / رصيد الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int NOT NULL, FAClassificationID int, FAClassificationDescriptionEn nvarchar(500), FAClassificationDescriptionAr nvarchar(500), FAGroupID int, FAGroupDescriptionEn nvarchar(500), FAGroupDescriptionAr nvarchar(500), FACategoryID int, FACategoryDescriptionEn nvarchar(500), FACategoryDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), FAInformationDescriptionEn nvarchar(-1), FAInformationDescriptionAr nvarchar(-1), AcquisitionDate datetime, AtServiceDate datetime, YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), AcquisitionOpening decimal(18,6), AcquisitionPeriod decimal(18,6), AdditionsOpening decimal(18,6), AdditionsPeriod decimal(18,6), DisposalAcquisitionOpening decimal(18,6), DisposalAcquisitionPeriod decimal(18,6), DisposalAdditionsOpening decimal(18,6), DisposalAdditionsPeriod decimal(18,6), AcquisitionTotal decimal(18,6), DepreciationOpening decimal(18,6), DepreciationPeriod decimal(18,6), DisposalDepreciationOpening decimal(18,6), DisposalDepreciationPeriod decimal(18,6), DepreciationTotal decimal(18,6), DisposalOpening decimal(18,6), DisposalPeriod decimal(18,6), NetBook decimal(18,6), FACompanyID int, OrgID int, SiteID int, StoreID int, ProjectID int, EmpID int, FALocationID varchar(50), Temp bit
Links: RptID -> FABalanceRpt.ID

## FACategories  (rows in demo: 0, SetupTableFlag)
Screens: Fixed Assets Categories / فئات الاصول الثابته
Columns: ID int NOT NULL, CompanyID int, FAGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FASeqID int, YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), DepreciationTypeID varchar(50), ManualDepreciation bit, StopDepreciationFlag bit, ConsiderFACode bit, TaxGroupID int, Note nvarchar(500)

## FAClassifications  (rows in demo: 8, SetupTableFlag)
Screens: Fixed Assets Classifications / تصنيفات الاصول الثابتة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FASeqID int, YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), DepreciationTypeID varchar(50), ManualDepreciation bit, StopDepreciationFlag bit, GroupValidation bit, ConsiderFACode bit, TaxGroupID int, Note nvarchar(500)

## FACounting  (rows in demo: 0, MasterTableFlag)
Screens: FA Counting / جرد الاصول الثابته
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CountingToDate datetime NOT NULL, CountingStatusID varchar(50), ReferenceDocument varchar(50), ReferenceDate datetime, FAClassifications varchar(250), FAGroups varchar(250), FACategories varchar(250), FAs varchar(250), Sites varchar(250), Stores varchar(250), NetTotal decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## FACountingCommittee  (rows in demo: 0)
Screens: Counting Committee / لجنة إحصاء
Columns: ID int NOT NULL, CompanyID int, CountingID int, EmpID int, Note nvarchar(500)

## FACountingItems  (rows in demo: 0)
Screens: Counting Import / استيراد الجرد
Columns: ID int NOT NULL, CompanyID int, CountingID int, BarCode varchar(255), TagCode varchar(255), FAID int, Qty int, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## FACountingStatus  (rows in demo: 0, SetupTableFlag)
Screens: FACountingStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Sequence int, Color int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Note nvarchar(500)

## FACountingTrans  (rows in demo: 0)
Screens: Counting Transaction / حركات جرد المخزون
Columns: ID int NOT NULL, CompanyID int, CountingID int, FAID int, FACode varchar(50), ModelNumber varchar(50), BarCode varchar(250), TagCode varchar(250), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), QtyOnHand decimal(18,6), CountedQty decimal(18,6), QtyDifference decimal(18,6), SiteID int, StoreID int, IndicatorID varbinary, CountedBy int, FilledBy int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(-1)

## FADepreciationRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA Depreciation Prerequisite / متطلبات اهلاك الاصول الثابتة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupsDescriptionEn varchar(-1), FAGroupsDescriptionAr varchar(-1), FACategories varchar(250), FACategoriesDescriptionEn varchar(-1), FACategoriesDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn varchar(-1), FAsDescriptionAr varchar(-1), FAStatus varchar(250), FAStatusDescriptionEn varchar(-1), FAStatusDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), CreatedUser int, CreatedDate datetime

## FADepreciationSchedule  (rows in demo: 0)
Screens: FA Depreciation Schedule / 
Columns: ID int NOT NULL, CompanyID int, FAID int, FromDate datetime, ToDate datetime, Days int, Amount decimal(18,6), DepreciationInDay decimal(18,6), AccumulatedDepreciation decimal(18,6), AccountJournalTransID int

## FADepreciationStatus  (rows in demo: 7, SetupTableFlag)
Screens: Fixed Assets Depreciation / حالة إهلاك الأصول الثابتة
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## FADepreciationTemp  (rows in demo: 0)
Screens: Fixed Assets Depreciations / اهلاك الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int, FADepreciationID int, FADepreciationTransID int, FAGroupID int, FAGroupDescriptionEn nvarchar(500), FAGroupDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), FAStatusID varchar(50), FAStatusDescriptionEn nvarchar(500), FAStatusDescriptionAr nvarchar(500), YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), DepreciationLastDate datetime, AccumulatedDepreciationDays int, AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), DepreciationDate datetime, DepreciationDays int, AcquisitionDepreciationAmount decimal(18,6), AdditionsDepreciationAmount decimal(18,6), DepreciationAmount decimal(18,6), LedgerAccountID int, OffsetLedgerAccountID int, NetBookBeforePosted decimal(18,6), FAStatusIDBeforePosted varchar(50), NetBookAfterPosted decimal(18,6), FAStatusIDAfterPosted varchar(50)
Links: RptID -> FADepreciationRpt.ID

## FADepreciationTrans  (rows in demo: 0)
Screens: FA Depreciation Trans / حركات إهلاك الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FADepreciationID int, FAGroupID int, FAID int, FACode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), DepreciationLastDate datetime, AccumulatedDepreciationDays int, AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), DepreciationDate datetime, DepreciationDays int, AcquisitionDepreciationAmount decimal(18,6), AdditionsDepreciationAmount decimal(18,6), DepreciationAmount decimal(18,6), LedgerAccountID int, OffsetLedgerAccountID int, NetBookBeforePosted decimal(18,6), FAStatusIDBeforePosted varchar(50), NetBookAfterPosted decimal(18,6), FAStatusIDAfterPosted varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, ReferenceTransTableName varchar(250), ReferenceTransTableRecordID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: FADepreciationID -> FADepreciations.ID; FAGroupID -> FAGroups.ID; FAStatusIDAfterPosted -> FAStatus.ID; FAStatusIDBeforePosted -> FAStatus.ID; FAID -> FATable.ID

## FADepreciationTransDetails  (rows in demo: 0)
Screens: FA Depreciation Trans Details / تفاصيل حركات إهلاك الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FADepreciationID int, FADepreciationTransID int, FAGroupID int, FAID int, FACode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AcquisitionAmount decimal(18,8), AtServiceDate datetime, NetBookBeforePosted decimal(18,6), FAStatusIDBeforePosted varchar(50), LedgerAccountID int, OffsetLedgerAccountID int, AdditionAmount decimal(18,8), AdditionDate datetime, DepreciationLastDate datetime, DepreciationDate datetime, DepreciationDays int, AcquisitionDepreciationAmount decimal(18,6), AdditionDepreciationAmount decimal(18,6), AccountJournalTransID int, FADepreciationScheduleID int, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: FADepreciationID -> FADepreciations.ID; FAGroupID -> FAGroups.ID; FAID -> FATable.ID; LedgerAccountID -> LedgerTable.ID

## FADepreciationTransDimensionsAllocation  (rows in demo: 0)
Screens: Trans Dimensions / أبعاد الحركات
Columns: ID int NOT NULL, CompanyID int, FADepreciationID int, FADepreciationTransID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Percentage int, DepreciationAmount decimal(18,6)
Links: FADepreciationID -> FADepreciations.ID; FADepreciationTransID -> FADepreciationTrans.ID; FAID -> FATable.ID

## FADepreciationTypes  (rows in demo: 1, SetupTableFlag)
Screens: Fixed Assets Depreciation Types / أنواع إهلاك الأصول الثابتة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), Note nvarchar(500)

## FADepreciations  (rows in demo: 0)
Screens: Fixed Assets Depreciations / اهلاك الأصول الثابتة; All Fixed Assets Depreciations / جميع اهلاك الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DepreciationDate datetime, DepreciationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FAClassifications varchar(250), FAGroups varchar(250), FACategories varchar(250), FAs varchar(250), Companies varchar(50), Organizations varchar(250), Employees varchar(250), Projects varchar(250), Sites varchar(250), Stores varchar(250), Locations varchar(250), TotalDepreciations decimal(18,6), ReferenceTableName varchar(250), ReferenceTableRecordID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: DepreciationStatusID -> FADepreciationStatus.ID; CompanyID -> Sys_CompanyInfo.ID

## FADisposalsSaleTrans  (rows in demo: 0)
Screens: Fixed Assets Disposales Sale Details / تفاصيل بيع الاصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FADisposalSaleID int, FAGroupID int, FAID int, FACode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FAStatusID varchar(50), DepreciationLastDate datetime, AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), NetBookAmount decimal(18,6), SaleAmount decimal(18,6), ProfitLossAmount decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), SaleAmountAfterTax decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ValidateCheck bit, ValidateNote nvarchar(-1), ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(1000)
Links: FADisposalSaleID -> FADisposalsSales.ID; FAGroupID -> FAGroups.ID; FAStatusID -> FAStatus.ID; FAID -> FATable.ID; CompanyID -> Sys_CompanyInfo.ID

## FADisposalsSales  (rows in demo: 0)
Screens: Fixed Assets Disposals Sale / بيع الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DisposalDate datetime, DisposalStatusID varchar(50), InvoiceNo varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, CustPostingProfileID int, VendPostingProfileID int, PaymentTermID int, TaxGroupID int, DeductionTypeID int, NetTotal decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: DisposalStatusID -> AccountJournalStatus.ID; AccountTypeID -> AccountTypes.ID; PaymentTermID -> CashPaymentTerms.ID; CustPostingProfileID -> CustPostingProfiles.ID; DeductionTypeID -> HrEmpDeductionTypes.ID; CompanyID -> Sys_CompanyInfo.ID; VendPostingProfileID -> VendPostingProfiles.ID

## FADisposalsSalesRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA Disposals Sales Prerequisite / متطللبات بيع الاصول الثابتة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupsDescriptionEn varchar(-1), FAGroupsDescriptionAr varchar(-1), FACategories varchar(250), FACategoriesDescriptionEn varchar(-1), FACategoriesDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn varchar(-1), FAsDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), CreatedUser int, CreatedDate datetime

## FADisposalsSalesTemp  (rows in demo: 0)
Screens: Fixed Assets Disposals Sale / بيع الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int, FADisposalSaleID int, FADisposalSaleTransID int, FAGroupID int, FAGroupDescriptionEn nvarchar(500), FAGroupDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FAStatusID varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), FACompanyID int, OrgID int, OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), SiteID int, SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), StoreID int, StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), ProjectID int, ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), EmpID int, EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), FALocationID varchar(50), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), AcquisitionDate datetime, AtServiceDate datetime, AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), DepreciationLastDate datetime, AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), NetBookAmount decimal(18,6), SaleDate datetime, SaleAmount decimal(18,6), ProfitLossAmount decimal(18,6)
Links: RptID -> FADisposalsSalesRpt.ID

## FADisposalsScrapTrans  (rows in demo: 0)
Screens: Fixed Assets Disposales Scrap Details / تفاصيل اتلاف الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FADisposalScrapID int, FAGroupID int, FAID int, FACode varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), FAStatusID varchar(50), AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), DepreciationLastDate datetime, AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), NetBookAmount decimal(18,6), LossAmount decimal(18,6), AmountToWordEn nvarchar(-1), AmountToWordAr nvarchar(-1), ValidateCheck bit, ValidateNote nvarchar(-1), ReferenceTableName varchar(250), ReferenceTableRecordID int, Note nvarchar(1000)
Links: CompanyID -> Sys_CompanyInfo.ID; FAGroupID -> FAGroups.ID; FAStatusID -> FAStatus.ID; FAID -> FATable.ID

## FADisposalsScraps  (rows in demo: 0)
Screens: Fixed Assets Disposals Scrap / اتلاف الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DisposalDate datetime, DisposalStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerVoucherID varchar(50), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: LedgerVoucherID -> AccountJournals.VoucherID; DisposalStatusID -> AccountJournalStatus.ID; CompanyID -> Sys_CompanyInfo.ID

## FADisposalsScrapsRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA Disposals Scrap Prerequisite / متطلبات اتلاف الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupsDescriptionEn varchar(-1), FAGroupsDescriptionAr varchar(-1), FACategories varchar(250), FACategoriesDescriptionEn varchar(-1), FACategoriesDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn varchar(-1), FAsDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), CreatedUser int, CreatedDate datetime

## FADisposalsScrapsTemp  (rows in demo: 0)
Screens: Fixed Assets Disposals Scrap / اتلاف الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int, FADisposalScrapID int, FADisposalScrapTransID int, FAGroupID int, FAGroupDescriptionEn nvarchar(500), FAGroupDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FAStatusID varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), FACompanyID int, CompaniesDescriptionEn nvarchar(500), CompaniesDescriptionAr nvarchar(500), OrgID int, OrganizationsDescriptionEn nvarchar(500), OrganizationsDescriptionAr nvarchar(500), SiteID int, SitesDescriptionEn nvarchar(500), SitesDescriptionAr nvarchar(500), StoreID int, StoresDescriptionEn nvarchar(500), StoresDescriptionAr nvarchar(500), ProjectID int, ProjectsDescriptionEn nvarchar(500), ProjectsDescriptionAr nvarchar(500), EmpID int, EmployeesDescriptionEn nvarchar(500), EmployeesDescriptionAr nvarchar(500), FALocationID int, LocationsDescriptionEn nvarchar(500), LocationsDescriptionAr nvarchar(500), AcquisitionDate datetime, AtServiceDate datetime, AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), DepreciationLastDate datetime, AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), NetBookAmount decimal(18,6), ScrapDate datetime, LossAmount decimal(18,6)
Links: RptID -> FADisposalsScrapsRpt.ID

## FAGroups  (rows in demo: 0, SetupTableFlag)
Screens: Fixed Assets Groups / مجموعة الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FAClassificationID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FASeqID int, YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), DepreciationTypeID varchar(50), ManualDepreciation bit, StopDepreciationFlag bit, CategoryValidation bit, ConsiderFACode bit, TaxGroupID int, Note nvarchar(500)
Links: DepreciationTypeID -> FADepreciationTypes.ID; FASeqID -> SysSequences.ID

## FAGroupsRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA Groups Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupDescriptionEn varchar(-1), FAGroupDescriptionAr nvarchar(-1), FACategories varchar(250), FACategoryDescriptionEn varchar(-1), FACategoryDescriptionAr nvarchar(-1), CreatedUser int, CreatedDate datetime

## FAGroupsTemp  (rows in demo: 0)
Screens: Fixed Assets Groups / مجموعة الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int, ReportDescription varchar(250), FAClassificationID int, FAClassificationDescriptionEn nvarchar(-1), FAClassificationDescriptionAr nvarchar(-1), FAGroupID int, FAGroupDescriptionEn nvarchar(-1), FAGroupDescriptionAr nvarchar(-1), FACategoryID int, FACategoryDescriptionEn nvarchar(-1), FACategoryDescriptionAr nvarchar(-1), AcquisitionLedgerID int, AcquisitionLedgerCode varchar(50), AcquisitionLedgerDescriptionEn nvarchar(-1), AcquisitionLedgerDescriptionAr nvarchar(-1), AdditionLedgerID int, AdditionLedgerCode varchar(50), AdditionLedgerDescriptionEn nvarchar(-1), AdditionLedgerDescriptionAr nvarchar(-1), DepreciationLedgerID int, DepreciationLedgerCode varchar(50), DepreciationLedgerDescriptionEn nvarchar(-1), DepreciationLedgerDescriptionAr nvarchar(-1), ExpenseDepreciationLedgerID int, ExpenseDepreciationLedgerCode varchar(50), ExpenseDepreciationLedgerDescriptionEn nvarchar(-1), ExpenseDepreciationLedgerDescriptionAr nvarchar(-1), SaleLedgerID int, SaleLedgerCode varchar(50), SaleLedgerDescriptionEn nvarchar(-1), SaleLedgerDescriptionAr nvarchar(-1), ScrapLedgerID int, ScrapLedgerCode varchar(50), ScrapLedgerDescriptionEn nvarchar(-1), ScrapLedgerDescriptionAr nvarchar(-1)
Links: RptID -> FAGroupsRpt.ID

## FAInformationTypes  (rows in demo: 0, SetupTableFlag)
Screens: FA Information Types / انواع معلومات الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(500)

## FAInformations  (rows in demo: 0, MasterTableFlag)
Screens: FA Table Cost Center Allocation / توزيع مراكز تكلفة الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FAID int, FAInformationTypeID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Value varchar(250)
Links: FAInformationTypeID -> FAInformationTypes.ID; FAID -> FATable.ID

## FAListAdditionsRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA List Addition Prerequisite / متطلبات أضافات قائمة الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupsDescriptionEn varchar(-1), FAGroupsDescriptionAr varchar(-1), FACategories varchar(250), FACategoriesDescriptionEn varchar(-1), FACategoriesDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn varchar(-1), FAsDescriptionAr varchar(-1), FAStatus varchar(250), FAStatusDescriptionEn varchar(-1), FAStatusDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), CreatedUser int, CreatedDate datetime

## FAListAdditionsTemp  (rows in demo: 0)
Screens: FA List Addition / أضافات قائمة الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int, FAGroupID int, FAGroupDescriptionEn nvarchar(500), FAGroupDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), FAStatusID varchar(50), FAStatusDescriptionEn nvarchar(500), FAStatusDescriptionAr nvarchar(500), AcquisitionDate datetime, AtServiceDate datetime, AcquisitionAmount decimal(18,6), AdditionAmount decimal(18,6), AdditionDate datetime, AdditioDescriptionEn nvarchar(500), AdditioDescriptionAr nvarchar(500), FACompanyID int, CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr varchar(-1), OrgID int, OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), SiteID int, SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), StoreID int, StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), ProjectID int, ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), EmpID int, EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), FALocationID varchar(50), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), ReceivedBy int, ReceivedEmployeesDescriptionEn varchar(-1), ReceivedEmployeesDescriptionAr varchar(-1)
Links: RptID -> FAListAdditionsRpt.ID

## FAListRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA List Prerequisite / متطلبات قائمة الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupsDescriptionEn varchar(-1), FAGroupsDescriptionAr varchar(-1), FACategories varchar(250), FACategoriesDescriptionEn varchar(-1), FACategoriesDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn varchar(-1), FAsDescriptionAr varchar(-1), FAStatus varchar(250), FAStatusDescriptionEn varchar(-1), FAStatusDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), CreatedUser int, CreatedDate datetime

## FAListTemp  (rows in demo: 0)
Screens: FA List / قائمة الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int, FACategoryID int, FACategoryDescriptionEn nvarchar(500), FACategoryDescriptionAr nvarchar(500), FAGroupID int, FAGroupDescriptionEn nvarchar(500), FAGroupDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), FAStatusID varchar(50), FAStatusDescriptionEn nvarchar(500), FAStatusDescriptionAr nvarchar(500), AcquisitionDate datetime, AtServiceDate datetime, YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), ScrapAmount decimal(18,6), SaleAmount decimal(18,6), ProfitLossAmount decimal(18,6), NetBookAmount decimal(18,6), FACompanyID int, CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr varchar(-1), OrgID int, OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), SiteID int, SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), StoreID int, StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), ProjectID int, ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), EmpID int, EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), FALocationID varchar(50), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), ReceivedBy int, ReceivedEmployeesDescriptionEn varchar(-1), ReceivedEmployeesDescriptionAr varchar(-1)
Links: RptID -> FAListRpt.ID

## FALocations  (rows in demo: 0, MasterTableFlag)
Screens: Fixed Assets Location / موقع الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(500)

## FAMaterialToFA  (rows in demo: 0)
Screens: Material To Fixed Asset / مواد إلى أصول ثابتة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransferDate datetime, TransferStatusID varchar(50), ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), FAClassificationID int, FAGroupID int, FACategoryID int, Barcode varchar(250), Qty decimal(18,0), UOMID int, Amount decimal(18,6), NetTotal decimal(18,6), SiteID int, StoreID int, LocationID int, RackID int, ShelfID int, BinID int, Address nvarchar(500), SerialList varchar(-1), BulkToNonStock bit, ToNonStockSiteID int, ToNonStockStoreID int, MainUOMID int, MainUOMConversion decimal(18,6), MainUOMQty decimal(18,6), MainUOMAmount decimal(18,6), MainCurrencyCostPerUnit decimal(18,6), MainCurrencyCostTotal decimal(18,6), MainCurrencyCostPerUnit_Temp decimal(18,6), MainCurrencyCostTotal_Temp decimal(18,6), MainCurrencyExtraCostPerUnit decimal(18,6), MainCurrencyExtraCostTotal decimal(18,6), LedgerVoucherID varchar(50), FAID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: LedgerVoucherID -> AccountJournals.VoucherID; FAGroupID -> FAGroups.ID; BinID -> InvBins.ID; LocationID -> InvLocations.ID; ProductID -> InvProducts.ID; RackID -> InvRacks.ID; ShelfID -> InvShelves.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; UOMID -> InvUOM.ID; CompanyID -> Sys_CompanyInfo.ID

## FAMaterialToFASerials  (rows in demo: 0)
Screens: Material to Fixed Asset Serials / 
Columns: ID int NOT NULL, CompanyID int, Seq int, FAMaterialID int, ProductID int, SerialID int, SN varchar(250), FAID int

## FAOpening  (rows in demo: 0)
Screens: Fixed Assets Opening / افتتاح الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), OpeningDate datetime, OpeningStatusID varchar(50), TotalAcquisitions decimal(18,6), TotalAdditions decimal(18,6), TotalAcquisitionDepreciations decimal(18,6), TotalAdditionDepreciations decimal(18,6), TotalDepreciations decimal(18,6), IntermediateLedgerAccountID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: LedgerVoucherID -> AccountJournals.VoucherID; OpeningStatusID -> FAOpeningStatus.ID; CompanyID -> Sys_CompanyInfo.ID

## FAOpeningStatus  (rows in demo: 5, SetupTableFlag)
Screens: Opening Status / الحاله الافتتاحيه
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## FAOpeningTrans  (rows in demo: 0)
Screens: Fixed Assets Opening Trans / حركات افتتاح الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, OpeningID int, FAClassificationID int, FAGroupID int, FACategoryID int, FAID int, FACode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FAStatusID varchar(50), FACompanyID int, TaxGroupID int, OrgID int, SiteID int, StoreID int, ProjectID int, EmpID int, FALocationID int, QtySplit bit, Qty int, AcquisitionAmount decimal(18,6), AcquisitionDate datetime, AtServiceDate datetime, AccumulatedAdditions decimal(18,6), AccumulatedAdditionsDate datetime, AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), AccumulatedDepreciation decimal(18,6), DepreciationLastDate datetime, NetBook decimal(18,6), Barcode varchar(250), TagCode nvarchar(500), Address nvarchar(500), YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), DepreciationTypeID varchar(50), DepreciationDays int, StopDepreciationFlag bit, NonStock bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(500)
Links: FACategoryID -> FACategories.ID; FAClassificationID -> FAClassifications.ID; DepreciationTypeID -> FADepreciationTypes.ID; FAGroupID -> FAGroups.ID; FALocationID -> FALocations.ID; OpeningID -> FAOpening.ID; FAID -> FATable.ID; EmpID -> HrEmpTable.ID; OrgID -> HrOrganizations.ID; SiteID -> InvSites.ID; StoreID -> InvStores.ID; ProjectID -> ProjectTable.ID; CompanyID -> Sys_CompanyInfo.ID; CompanyID -> Sys_CompanyInfo.ID

## FAParameter  (rows in demo: 1, SetupTableFlag)
Screens: Fixed Assets Parameter / متغيرات الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, AutoNumberFixedAsset bit, MinimumValue int, AutomaticDepreciation bit, FATransfersSeqID int, FATransfersJN int, FADepreciationsSeqID int, FADepreciationsJN int, FADisposalsSaleSeqID int, FADisposalsSaleJN int, SalesInvoiceNoSeqID int, FADisposalsScrapSeqID int, FADisposalsScrapJN int, FAReEvaluationSeqID int, FAReEvaluationJN int, AllowanceTypeID int, DeductionTypeID int, FAOpeningJN int, FACustodyTransactionsSeqID int, DepreciationAtEndLive bit, FAMaterialToFixedAssetSeqID int, FACountingSeqID int
Links: FATransfersJN -> AccountJournalNames.ID; FACustodyTransactionsSeqID -> SysSequences.ID; FADepreciationsSeqID -> SysSequences.ID; FADisposalsSaleSeqID -> SysSequences.ID; FADisposalsScrapSeqID -> SysSequences.ID; FATransfersSeqID -> SysSequences.ID

## FAPostingProfileDetails  (rows in demo: 23, MasterTableFlag)
Screens: Fixed Assets Posting Profile Details / تفاصيل ترحيل الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FAPostingProfileID int, PostingTypeID varchar(50), FAClassificationID int, FAGroupID int, FACategoryID int, FAID int, LedgerAccountID int, OffsetLedgerAccountID int, Note nvarchar(500)
Links: FAGroupID -> FAGroups.ID; FAPostingProfileID -> FAPostingProfiles.ID; FAID -> FATable.ID; LedgerAccountID -> LedgerTable.ID; OffsetLedgerAccountID -> LedgerTable.ID; CompanyID -> Sys_CompanyInfo.ID; PostingTypeID -> SysPostingTypes.ID

## FAPostingProfiles  (rows in demo: 9, SetupTableFlag)
Screens: Fixed Assets Posting Profiles / ملف ترحيل الاصول الثابته
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## FAPrices  (rows in demo: 0, MasterTableFlag)
Screens: Fixed Assets Prices / 
Columns: ID int NOT NULL, CompanyID int, FAID int, SiteID int, StoreID int, CustGroupID int, CustID int, PeriodTypeID varchar(50), StartDate datetime, EndDate datetime, MinimumQty decimal(18,6), SalesPrice decimal(18,6), DiscountPercentage decimal(18,6)

## FAReEvaluationTrans  (rows in demo: 0)
Screens: FA ReEvaluation Trans / 
Columns: ID int NOT NULL, CompanyID int, FAReEvaluationID int, ReEvaluationTypeID varchar(50), FAClassificationID int, FAGroupID int, FACategoryID int, FAID int, FACode varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FAStatusID varchar(50), DepreciationLastDate datetime, AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), NetBookAmount decimal(18,6), ReEvaluationAmount decimal(18,6), NetBookAfterReEvaluation decimal(18,6), TaxGroupID int, InclusiveTax bit, ManualTaxCalculation bit, TaxAmount decimal(18,6), ReEvaluationAmountAfterTax decimal(18,6), ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: FACategoryID -> FACategories.ID; FAClassificationID -> FAClassifications.ID; FAGroupID -> FAGroups.ID; FAReEvaluationID -> FAReEvaluations.ID; ReEvaluationTypeID -> FAReEvaluationsTypes.ID; FAID -> FATable.ID

## FAReEvaluations  (rows in demo: 0)
Screens: Fixed Assets ReEvaluations / اعادة تقييم الاصول
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ReEvaluationDate datetime, ReEvaluationStatusID varchar(50), ReEvaluationTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, TaxGroupID int, CustPostingProfileID int, VendPostingProfileID int, PaymentTermID int, AllowanceTypeID int, DeductionTypeID int, FAClassifications varchar(250), FAGroups varchar(250), FACategories varchar(250), FAs varchar(250), Companies varchar(50), Organizations varchar(250), Employees varchar(250), Projects varchar(250), Sites varchar(250), Stores varchar(250), Locations varchar(250), NetTotal decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: ReEvaluationStatusID -> FAReEvaluationsStatus.ID; ReEvaluationTypeID -> FAReEvaluationsTypes.ID

## FAReEvaluationsStatus  (rows in demo: 7, SetupTableFlag)
Screens: FA ReEvaluations Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## FAReEvaluationsTypes  (rows in demo: 2, SetupTableFlag)
Screens: FAReEvaluationsTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## FAStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA Statement / بيان الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupsDescriptionEn varchar(-1), FAGroupsDescriptionAr varchar(-1), FACategories varchar(250), FACategoriesDescriptionEn varchar(-1), FACategoriesDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn varchar(-1), FAsDescriptionAr varchar(-1), FAStatus varchar(250), FAStatusDescriptionEn varchar(-1), FAStatusDescriptionAr varchar(-1), Organizations varchar(250), OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), Sites varchar(250), SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), Stores varchar(250), StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), Locations varchar(250), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1), Projects varchar(250), ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), Employees varchar(250), EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), CreatedUser int, CreatedDate datetime

## FAStatementTemp  (rows in demo: 0)
Screens: FA Statement / بيان الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int, VoucherDate datetime, VoucherID varchar(50), FAGroupID int, FAGroupDescriptionEn nvarchar(500), FAGroupDescriptionAr nvarchar(500), FAID int, FACode varchar(50), FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), FAStatusID varchar(50), FAStatusDescriptionEn nvarchar(500), FAStatusDescriptionAr nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LedgerAccountID int, FAPostingProfileID int, Debit decimal(18,6), Credit decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyDebit decimal(18,6), MainCurrencyCredit decimal(18,6), AcquisitionDate datetime, AtServiceDate datetime, YearlyPercentage int, DepreciationYears int, FACompanyID int, OrgID int, OrganizationsDescriptionEn varchar(-1), OrganizationsDescriptionAr varchar(-1), SiteID int, SitesDescriptionEn varchar(-1), SitesDescriptionAr varchar(-1), StoreID int, StoresDescriptionEn varchar(-1), StoresDescriptionAr varchar(-1), ProjectID int, ProjectsDescriptionEn varchar(-1), ProjectsDescriptionAr varchar(-1), EmpID int, EmployeesDescriptionEn varchar(-1), EmployeesDescriptionAr varchar(-1), FALocationID varchar(50), LocationsDescriptionEn varchar(-1), LocationsDescriptionAr varchar(-1)
Links: RptID -> FAStatementRpt.ID

## FAStatus  (rows in demo: 5, SetupTableFlag)
Screens: Fixed Assets Status / حالة الأصول الثابتة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## FASummaryRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA Summary Prerequisite / متطلبات ملخص الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), YearID int, Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FAGroupID int

## FASummaryTemp  (rows in demo: 0)
Screens: FA Summary / ملخص الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, RptID int, FACode varchar(150), DescriptionEn varchar(250), FAGroupID varchar(150), OrganizationID varchar(150), AcquisitionDate datetime, ActuallAcquisitionAmount decimal(18,2), AccumulatedlDepreciation decimal(18,2), January decimal(18,2), February decimal(18,2), March decimal(18,2), April decimal(18,2), May decimal(18,2), June decimal(18,2), July decimal(18,2), August decimal(18,2), September decimal(18,2), October decimal(18,2), November decimal(18,2), December decimal(18,2), TotalDepreciationInYear decimal(18,2), ActualDepreciationAmount decimal(18,2), NetBookAmount decimal(18,2), SoldOrScrapped decimal(18,6)
Links: RptID -> FASummaryRpt.ID

## FATable  (rows in demo: 0, MasterTableFlag)
Screens: Fixed Assets / الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), FAStatusID varchar(50), AvailabilityStatusID varchar(50), FAClassificationID int, FAGroupID int, FACategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Barcode varchar(250), TagCode nvarchar(500), SN varchar(250), ModelNumber varchar(250), Address nvarchar(500), DimensionSourceID varchar(50), FACompanyID int, OrgID int, SiteID int, StoreID int, ProjectID int, EmpID int, FALocationID int, YearlyPercentage decimal(4,2), DepreciationYears decimal(4,2), DepreciationTypeID varchar(50), ManualDepreciation bit, AcquisitionDate datetime, AtServiceDate datetime, DepreciationLastDate datetime, DepreciationDays int, StopDepreciationFlag bit, DisposalDate datetime, AcquisitionAmount decimal(18,6), AccumulatedAdditions decimal(18,6), AccumulatedDepreciation decimal(18,6), AccumulatedDepreciationForAcquisition decimal(18,6), AccumulatedDepreciationForAdditions decimal(18,6), ScrapAmount decimal(18,6), SaleAmount decimal(18,6), ProfitLossAmount decimal(18,6), ReEvaluationAmount decimal(18,6), NetBookAmount decimal(18,6), Logo image, CostPerHour decimal(18,6), ItemsCount decimal(18,6), ServiceEveryDays int, ServiceEveryCounter int, LastServiceDate datetime, EquipmentID int, PropertyID int, NonStock bit, ForRent bit, TaxGroupID int, LeasingTemplateID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)
Links: FACategoryID -> FACategories.ID; DepreciationTypeID -> FADepreciationTypes.ID; FAGroupID -> FAGroups.ID; FALocationID -> FALocations.ID; FAStatusID -> FAStatus.ID

## FATableDimensionsAllocation  (rows in demo: 0, MasterTableFlag)
Screens: FA Table Cost Center Allocation / توزيع مراكز تكلفة الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FAID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Percentage int
Links: FAID -> FATable.ID

## FATransferRpt  (rows in demo: 0, MasterTableFlag)
Screens: FA Transfer Prerequisite / متطلبات نقل الاصول الثابته
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, FAClassifications varchar(250), FAClassificationsDescriptionEn varchar(-1), FAClassificationsDescriptionAr nvarchar(-1), FAGroups varchar(250), FAGroupsDescriptionEn varchar(-1), FAGroupsDescriptionAr varchar(-1), FACategories varchar(250), FACategoriesDescriptionEn varchar(-1), FACategoriesDescriptionAr nvarchar(-1), FAs varchar(250), FAsDescriptionEn varchar(-1), FAsDescriptionAr varchar(-1), FAStatus varchar(250), FAStatusDescriptionEn varchar(-1), FAStatusDescriptionAr varchar(-1), FromCompanies varchar(250), FromCompaniesDescriptionEn varchar(-1), FromCompaniesDescriptionAr varchar(-1), FromOrganizations varchar(250), FromOrganizationsDescriptionEn varchar(-1), FromOrganizationsDescriptionAr varchar(-1), FromSites varchar(250), FromSitesDescriptionEn varchar(-1), FromSitesDescriptionAr varchar(-1), FromStores varchar(250), FromStoresDescriptionEn varchar(-1), FromStoresDescriptionAr varchar(-1), FromProjects varchar(250), FromProjectsDescriptionEn varchar(-1), FromProjectsDescriptionAr varchar(-1), FromEmployees varchar(250), FromEmployeesDescriptionEn varchar(-1), FromEmployeesDescriptionAr varchar(-1), FromLocations varchar(250), FromLocationsDescriptionEn varchar(-1), FromLocationsDescriptionAr varchar(-1), ToCompanies varchar(250), ToCompaniesDescriptionEn varchar(-1), ToCompaniesDescriptionAr varchar(-1), ToOrganizations varchar(250), ToOrganizationsDescriptionEn varchar(-1), ToOrganizationsDescriptionAr varchar(-1), ToSites varchar(250), ToSitesDescriptionEn varchar(-1), ToSitesDescriptionAr varchar(-1), ToStores varchar(250), ToStoresDescriptionEn varchar(-1), ToStoresDescriptionAr varchar(-1), ToProjects varchar(250), ToProjectsDescriptionEn varchar(-1), ToProjectsDescriptionAr varchar(-1), ToEmployees varchar(250), ToEmployeesDescriptionEn varchar(-1), ToEmployeesDescriptionAr varchar(-1), ToLocations varchar(250), ToLocationsDescriptionEn varchar(-1), ToLocationsDescriptionAr varchar(-1), CreatedUser int, CreatedDate datetime

## FATransferStatus  (rows in demo: 10, SetupTableFlag)
Screens: Fixed Assets Transfer Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## FATransferTemp  (rows in demo: 0)
Screens: Fixed Assets Transfer / نقل الاصول الثابته
Columns: ID int NOT NULL, CompanyID int, RptID int, FATransferID int, FATransferTransID int, FAGroupID int, FAGroupDescriptionEn nvarchar(500), FAGroupDescriptionAr nvarchar(500), FAID int, FADescriptionEn nvarchar(500), FADescriptionAr nvarchar(500), TransferDate datetime, FromCompanyID int, FromCompanyDescriptionEn nvarchar(500), FromCompanyDescriptionAr nvarchar(500), FromSiteID int, FromSiteDescriptionEn nvarchar(500), FromSiteDescriptionAr nvarchar(500), FromStoreID int, FromStoreDescriptionEn nvarchar(500), FromStoreDescriptionAr nvarchar(500), FromProjectID int, FromProjectCode varchar(50), FromProjectDescriptionEn nvarchar(500), FromProjectDescriptionAr nvarchar(500), FromEmpID int, FromEmpCode varchar(50), FromEmpDescriptionEn nvarchar(500), FromEmpDescriptionAr nvarchar(500), ToCompanyID int, ToCompanyDescriptionEn nvarchar(500), ToCompanyDescriptionAr nvarchar(500), ToSiteID int, ToSiteDescriptionEn nvarchar(500), ToSiteDescriptionAr nvarchar(500), ToStoreID int, ToStoreDescriptionEn nvarchar(500), ToStoreDescriptionAr nvarchar(500), ToProjectID int, ToProjectCode varchar(50), ToProjectDescriptionEn nvarchar(500), ToProjectDescriptionAr nvarchar(500), ToEmpID int, ToEmpCode varchar(50), ToEmpDescriptionEn nvarchar(500), ToEmpDescriptionAr nvarchar(500), DepreciationLastDate datetime, TotalAcquisition decimal(18,6), TotalDepreciation decimal(18,6), NetBook decimal(18,6)
Links: RptID -> FATransferRpt.ID

## FATransferTrans  (rows in demo: 0)
Screens: FA Transfer Trans / حركات نقل الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FATransferID int, FAGroupID int, FAID int, FACode varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), TransferDate datetime, FromCompanyID int, FromSiteID int, FromStoreID int, FromProjectID int, FromEmpID int, ToCompanyID int, ToSiteID int, ToStoreID int, ToProjectID int, ToEmpID int, FAStatusID varchar(50), DepreciationLastDate datetime, TotalAcquisition decimal(18,6), TotalDepreciation decimal(18,6), NetBook decimal(18,6), Checked bit, ValidateCheck bit, ValidateNote nvarchar(-1), Note nvarchar(1000)
Links: FAGroupID -> FAGroups.ID; FAID -> FATable.ID; FATransferID -> FATransfers.ID

## FATransfers  (rows in demo: 0)
Screens: Fixed Assets Transfer / نقل الاصول الثابته
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransferDate datetime, TransferStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), FAGroupID int, FAID int, FromCompanyID int, FromSiteID int, FromStoreID int, FromProjectID int, FromEmpID int, ToCompanyID int, ToSiteID int, ToStoreID int, ToProjectID int, ToEmpID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: FAGroupID -> FAGroups.ID; FAID -> FATable.ID

## FAYears  (rows in demo: 0, SetupTableFlag)
Screens: FA Years / سنوات الأصول الثابتة
Columns: ID int NOT NULL, CompanyID int, FromDate datetime, ToDate datetime, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## Procedures
FABalanceRpt_Create
FACountingTrans_Create
FACounting_Clear
FACounting_Complete
FACounting_Create
FACounting_Delete
FACounting_Fetch
FACounting_FirstApprove
FACounting_Start
FADepreciationRpt_Create
FADepreciationSchedule_CreateAutomatic
FADepreciationTrans_Create
FADepreciations_Calculate
FADepreciations_Clear
FADepreciations_Create
FADepreciations_CreateAutomatic
FADepreciations_CreateVoucher
FADepreciations_Delete
FADepreciations_FinalApprove
FADepreciations_FirstApprove
FADepreciations_Reject
FADepreciations_ReturnBeginStep
FADepreciations_Reverse
FADepreciations_Revoke
FADepreciations_Validate
FADisposalsSalesRpt_Create
FADisposalsSalesTrans_CreateAutomatic
FADisposalsSales_Create
FADisposalsSales_CreateAutomatic
FADisposalsSales_CreateVoucher
FADisposalsSales_CreateVoucher_backup
FADisposalsSales_Delete
FADisposalsSales_FinalApprove
FADisposalsSales_FirstApprove
FADisposalsSales_Reject
FADisposalsSales_ReturnBeginStep
FADisposalsSales_Validate
FADisposalsScrapTrans_CreateAutomatic
FADisposalsScrapsRpt_Create
FADisposalsScraps_Create
FADisposalsScraps_CreateAutomatic
FADisposalsScraps_CreateVoucher
FADisposalsScraps_Delete
FADisposalsScraps_FinalApprove
FADisposalsScraps_FirstApprove
FADisposalsScraps_Reject
FADisposalsScraps_ReturnBeginStep
FADisposalsScraps_Validate
FAGroupsRpt_Create
FAListAdditionsRpt_Create
FAListRpt_Create
FAMaterialToFA_Clear
FAMaterialToFA_Create
FAMaterialToFA_Delete
FAMaterialToFA_Fetch
FAMaterialToFA_FinalApprove
FAMaterialToFA_FirstApprove
FAMaterialToFA_Reject
FAMaterialToFA_Revoke
FAMaterialToFA_Validate
FAOpening_Clear
FAOpening_Create
FAOpening_CreateVoucher
FAOpening_Delete
FAOpening_FinalApprove
FAOpening_FirstApprove
FAOpening_Reject
FAOpening_ReturnBeginStep
FAOpening_Validate
FAReEvaluations_Clear
FAReEvaluations_Create
FAReEvaluations_CreateVoucher
FAReEvaluations_Fetch
FAReEvaluations_FinalApprove
FAReEvaluations_FirstApprove
FAReEvaluations_Reject
FAReEvaluations_ReturnBeginStep
FAReEvaluations_Validate
FAStatementRpt_Create
FASummaryRpt_Create
FATable_CopyFA
FATable_Create
FATable_CreateEquipment
FATable_Delete
FATransferRpt_Create
FATransfers_Clear
FATransfers_Create
FATransfers_Delete
FATransfers_Fetch
FATransfers_FinalApprove
FATransfers_FirstApprove
FATransfers_Reject
FATransfers_ReturnBeginStep
FATransfers_SelectAll
FATransfers_Validate
