# Triosuite module: Property

Tables: 116 · procedures: 189

## REsDurations  (rows in demo: 3, SetupTableFlag)
Screens: Durations / المدة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## REsEvEvaluationContractStatus  (rows in demo: 7, SetupTableFlag)
Screens: Evaluation Contract Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsEvEvaluationContracts  (rows in demo: 0, MasterTableFlag)
Screens: Evaluation Contracts / عقود التقييم
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), EvaluationContractDate datetime, EvaluationContractStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CustID int, CustContactID int, ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: CustID -> CustTable.ID; EvaluationContractStatusID -> REsEvEvaluationContractStatus.ID

## REsEvEvaluationInvoices  (rows in demo: 0)
Screens: Evaluation Invoices / فواتير التقييم
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), EvaluationInvoiceDate datetime, EvaluationInvoiceStatusID varchar(50), CustID int, CustContactID int, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReferenceDocument varchar(50), ReferenceDate datetime, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)
Links: CurrencyID -> Currencies.ID; CustID -> CustTable.ID; EvaluationInvoiceStatusID -> REsEvEvaluationInvoicesStatus.ID

## REsEvEvaluationInvoicesStatus  (rows in demo: 7, SetupTableFlag)
Screens: Evaluation Invoices Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsEvEvaluationTransactionEvaluations  (rows in demo: 0)
Screens: Evaluation Transaction Evaluations / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), EvaluationTypeID int, EvaluationArea decimal(18,4), MeterAmount decimal(18,4), TotalAmount decimal(18,4), EvaluationTransactionID int
Links: EvaluationTypeID -> REsEvEvaluationTypes.ID

## REsEvEvaluationTransactionPrintOut  (rows in demo: 0)
Screens: REsEvEvaluationTransactionPrintOut / 
Columns: ID int NOT NULL, CompanyID int, EvaluationTransactionID int, Code varchar(50), EvaluationTransactionDate datetime, EvaluationTransactionStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), CustID int, CustNameEn nvarchar(510), CustNameAr nvarchar(510), EvaluatorID int, EvaluatorNameEn nvarchar(510), EvaluatorNameAr nvarchar(510), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510), PropertyTypeID int, PropertyTypeEn varchar(-1), PropertyTypeAr varchar(-1), DeedNumber varchar(250), DeedDate datetime, PropertyNumber decimal(18,0), FloorNumber decimal(18,0), Buildinglicense int, BuildinglicenseDate datetime, PropertyStatusTypeID varchar(-1), PropertyStatusTypeEn varchar(-1), PropertyStatusTypeAr varchar(-1), PropertyAge decimal(18,0), CityID int, CityNameEn nvarchar(510), CityNameAr nvarchar(510), SuburbID int, SuburbEn varchar(-1), SuburbAr varchar(-1), PlotNumber varchar(50), SchemaNumber int, NorthernBorder decimal(18,4), SouthernBorder decimal(18,4), EasternBorder decimal(18,4), WesternBorder decimal(18,4), GeneralLocationTypeID varchar(-1), GeneralLocationTypeEn varchar(-1), GeneralLocationTypeAr varchar(-1), PropertyCategoryID varchar(-1), PropertyCategoryEn varchar(-1), PropertyCategoryAr varchar(-1), ArchitecturalDesignTypeID varchar(-1), ArchitecturalDesignTypeEn varchar(-1), ArchitecturalDesignTypeAr varchar(-1), PropertyLevelTypeID varchar(-1), PropertyLevelTypeEn varchar(-1), PropertyLevelTypeAr varchar(-1), PropertyServiceTypeID varchar(-1), PropertyServiceTypeEn varchar(-1), PropertyServiceTypeAr varchar(-1), PropertyStreetTypeID varchar(-1), PropertyStreetTypeEn varchar(-1), PropertyStreetTypeAr varchar(-1), BuildingStatusID int, BuildingStatusEn varchar(-1), BuildingStatusAr varchar(-1), NeighborStatusID int, NeighborStatusEn varchar(-1), NeighborStatusAr varchar(-1), NearestStreetName nvarchar(510), NearestStreetDistance decimal(18,4), BuildingSpecificationID varchar(-1), BuildingSpecificationEn varchar(-1), BuildingSpecificationAr varchar(-1), NumberOfElevators decimal(18,0), NumberOfHeaters decimal(18,0), Bedrooms varchar(250), LivingRooms varchar(250), Lounges varchar(250), Bathrooms varchar(250), Kitchens varchar(250), Food varchar(250), Jacuzzi varchar(250), Others varchar(250), InsulationType varchar(250), AirConditioningTypeID varchar(-1), AirConditioningTypeEn varchar(-1), AirConditioningTypeAr varchar(-1), BuildingStructureTypeID varchar(-1), BuildingStructureTypeEn varchar(-1), BuildingStructureTypeAr varchar(-1), RoofTypeID varchar(-1), RoofTypeEn varchar(-1), RoofTypeAr varchar(-1), NumberOfWaterMeters decimal(18,0), WaterMeterNumber varchar(50), NumberOfElectricMeters decimal(18,0), ElectricMeterNumber varchar(50), TotalActualRent decimal(18,0), TotalRentEvaluations decimal(18,0), IsNearMosque bit, IsNearSchool bit, IsNearElectricBox bit, IsPropertyCommercialStreet bit, IsElectricityAndWaterMeterSeparated bit, IsSewageTankSeparated bit, IsNearElectricMeter bit, IsReadyForHousing bit, IsPropertyMatchBuildinglicense bit, IsPropertyMatchBuildinglicenseNote varchar(-1), IsAllPropertiesHaveConcreteRoof bit, IsAllPropertiesHaveConcreteRoofNote varchar(-1), IsPropertyNeedsMaintenance bit, IsPropertyNeedsMaintenanceNote varchar(-1), MaintenanceProposalAmount decimal(18,4), TotalMaintenanceAmount decimal(18,4), PropertyAmountAfterCompletion decimal(18,4), OtherNote varchar(-1), EvaluationNetTotal decimal(18,4)

## REsEvEvaluationTransactionRentDetails  (rows in demo: 0)
Screens: Evaluation Transaction Rent Details / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), ActualRent decimal(18,4), RentEvaluations decimal(18,4), EvaluationTransactionID int

## REsEvEvaluationTransactionRpt  (rows in demo: 0, MasterTableFlag)
Screens: REsEvEvaluationTransactionRpt / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsEvEvaluationTransactionSpecifications  (rows in demo: 9, SetupTableFlag)
Screens: Evaluation Transaction Specifications / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SpecificationID int, SpecificationTypeID int, SpecificationInformationID int, EvaluationTransactionID int
Links: SpecificationInformationID -> REsSpecificationInformations.ID; SpecificationTypeID -> REsSpecificationTypes.ID

## REsEvEvaluationTransactionStatus  (rows in demo: 7, SetupTableFlag)
Screens: Evaluation Transaction Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsEvEvaluationTransactionTemp  (rows in demo: 0)
Screens: REsEvEvaluationTransactionTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, Code varchar(50), EvaluationTransactionDate datetime, EvaluationTransactionStatusID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), CustID int, CustNameEn nvarchar(510), CustNameAr nvarchar(510), EvaluatorID int, EvaluatorNameEn nvarchar(510), EvaluatorNameAr nvarchar(510), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510), PropertyTypeID int, PropertyTypeEn varchar(-1), PropertyTypeAr varchar(-1), DeedNumber varchar(250), DeedDate datetime, PropertyNumber decimal(18,0), FloorNumber decimal(18,0), Buildinglicense int, BuildinglicenseDate datetime, PropertyStatusTypeID varchar(-1), PropertyStatusTypeEn varchar(-1), PropertyStatusTypeAr varchar(-1), PropertyAge decimal(18,0), CityID int, CityNameEn nvarchar(510), CityNameAr nvarchar(510), SuburbID int, SuburbEn varchar(-1), SuburbAr varchar(-1), PlotNumber varchar(50), SchemaNumber int, NorthernBorder decimal(18,4), SouthernBorder decimal(18,4), EasternBorder decimal(18,4), WesternBorder decimal(18,4), GeneralLocationTypeID varchar(-1), GeneralLocationTypeEn varchar(-1), GeneralLocationTypeAr varchar(-1), PropertyCategoryID varchar(-1), PropertyCategoryEn varchar(-1), PropertyCategoryAr varchar(-1), ArchitecturalDesignTypeID varchar(-1), ArchitecturalDesignTypeEn varchar(-1), ArchitecturalDesignTypeAr varchar(-1), PropertyLevelTypeID varchar(-1), PropertyLevelTypeEn varchar(-1), PropertyLevelTypeAr varchar(-1), PropertyServiceTypeID varchar(-1), PropertyServiceTypeEn varchar(-1), PropertyServiceTypeAr varchar(-1), PropertyStreetTypeID varchar(-1), PropertyStreetTypeEn varchar(-1), PropertyStreetTypeAr varchar(-1), BuildingStatusID int, BuildingStatusEn varchar(-1), BuildingStatusAr varchar(-1), NeighborStatusID int, NeighborStatusEn varchar(-1), NeighborStatusAr varchar(-1), NearestStreetName nvarchar(510), NearestStreetDistance decimal(18,4), BuildingSpecificationID varchar(-1), BuildingSpecificationEn varchar(-1), BuildingSpecificationAr varchar(-1), NumberOfElevators decimal(18,0), NumberOfHeaters decimal(18,0), Bedrooms varchar(250), LivingRooms varchar(250), Lounges varchar(250), Bathrooms varchar(250), Kitchens varchar(250), Food varchar(250), Jacuzzi varchar(250), Others varchar(250), InsulationType varchar(250), AirConditioningTypeID varchar(-1), AirConditioningTypeEn varchar(-1), AirConditioningTypeAr varchar(-1), BuildingStructureTypeID varchar(-1), BuildingStructureTypeEn varchar(-1), BuildingStructureTypeAr varchar(-1), RoofTypeID varchar(-1), RoofTypeEn varchar(-1), RoofTypeAr varchar(-1), NumberOfWaterMeters decimal(18,0), WaterMeterNumber varchar(50), NumberOfElectricMeters decimal(18,0), ElectricMeterNumber varchar(50), TotalActualRent decimal(18,0), TotalRentEvaluations decimal(18,0), IsNearMosque bit, IsNearSchool bit, IsNearElectricBox bit, IsPropertyCommercialStreet bit, IsElectricityAndWaterMeterSeparated bit, IsSewageTankSeparated bit, IsNearElectricMeter bit, IsReadyForHousing bit, IsPropertyMatchBuildinglicense bit, IsPropertyMatchBuildinglicenseNote varchar(-1), IsAllPropertiesHaveConcreteRoof bit, IsAllPropertiesHaveConcreteRoofNote varchar(-1), IsPropertyNeedsMaintenance bit, IsPropertyNeedsMaintenanceNote varchar(-1), MaintenanceProposalAmount decimal(18,4), TotalMaintenanceAmount decimal(18,4), PropertyAmountAfterCompletion decimal(18,4), OtherNote varchar(-1), EvaluationNetTotal decimal(18,4)
Links: RptID -> REsEvEvaluationTransactionRpt.ID

## REsEvEvaluationTransactions  (rows in demo: 0)
Screens: Evaluation Transactions / حركات التقييم
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), EvaluationTransactionDate datetime, EvaluationTransactionStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CustID int, EvaluatorID int, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), PropertyTypeID int, DeedNumber varchar(250), DeedDate datetime, PropertyNumber decimal(18,0), FloorNumber decimal(18,0), Buildinglicense int, BuildinglicenseDate datetime, PropertyStatusTypeID varchar(-1), PropertyAge decimal(18,0), CountryID varchar(5), CityID int, SuburbID int, PlotNumber varchar(50), SchemaNumber int, NorthernBorder decimal(18,4), SouthernBorder decimal(18,4), EasternBorder decimal(18,4), WesternBorder decimal(18,4), GeneralLocationTypeID varchar(-1), PropertyCategoryID varchar(-1), ArchitecturalDesignTypeID varchar(-1), PropertyLevelTypeID varchar(-1), PropertyServiceTypeID varchar(-1), PropertyStreetTypeID varchar(-1), BuildingStatusID int, NeighborStatusID int, NearestStreetName varchar(255), NearestStreetDistance decimal(18,4), BuildingSpecificationID varchar(-1), NumberOfElevators decimal(18,0), NumberOfHeaters decimal(18,0), Bedrooms varchar(250), LivingRooms varchar(250), Lounges varchar(250), Bathrooms varchar(250), Kitchens varchar(250), Food varchar(250), Jacuzzi varchar(250), Others varchar(250), InsulationType varchar(250), AirConditioningTypeID varchar(-1), BuildingStructureTypeID varchar(-1), RoofTypeID varchar(-1), NumberOfWaterMeters decimal(18,0), WaterMeterNumber varchar(50), NumberOfElectricMeters decimal(18,0), ElectricMeterNumber varchar(50), TotalActualRent decimal(18,0), TotalRentEvaluations decimal(18,0), IsNearMosque bit, IsNearSchool bit, IsNearElectricBox bit, IsPropertyCommercialStreet bit, IsElectricityAndWaterMeterSeparated bit, IsSewageTankSeparated bit, IsNearElectricMeter bit, IsReadyForHousing bit, IsPropertyMatchBuildinglicense bit, IsPropertyMatchBuildinglicenseNote varchar(-1), IsAllPropertiesHaveConcreteRoof bit, IsAllPropertiesHaveConcreteRoofNote varchar(-1), IsPropertyNeedsMaintenance bit, IsPropertyNeedsMaintenanceNote varchar(-1), MaintenanceProposalAmount decimal(18,4), TotalMaintenanceAmount decimal(18,4), PropertyAmountAfterCompletion decimal(18,4), OtherNote varchar(-1), EvaluationNetTotal decimal(18,4), ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: CustID -> CustTable.ID; CountryID -> GenCountries.ID; EvaluationTransactionStatusID -> REsEvEvaluationTransactionStatus.ID

## REsEvEvaluationTypes  (rows in demo: 11, SetupTableFlag)
Screens: Evaluation Types / انواع التقييم
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsEvEvaluatorContractStatus  (rows in demo: 7, SetupTableFlag)
Screens: Evaluator Contract Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsEvEvaluatorContracts  (rows in demo: 0, MasterTableFlag)
Screens: Evaluator Contracts / عقود المقيم
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), EvaluatorContractDate datetime, EvaluatorContractStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), VendID int, ReferenceDocument varchar(50), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: EvaluatorContractStatusID -> REsEvEvaluatorContractStatus.ID; VendID -> VendTable.ID

## REsMaintenanceContractStatus  (rows in demo: 8, SetupTableFlag)
Screens: Maintenance Contract Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsMaintenanceContracts  (rows in demo: 0, MasterTableFlag)
Screens: Maintenance Contracts / عقود الصيانة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PropertyMaintenanceContractDate datetime, PropertyMaintenanceContractStatusID varchar(50), VendID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## REsMaintenanceRequest  (rows in demo: 0, MasterTableFlag)
Screens: Maintenance Request / طلب صيانة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PropertyMaintenanceRequestDate datetime, PropertyMaintenanceRequestStatusID varchar(50), PropertyContractID int, PropertyID int, MaintenanceContractID int, VendID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## REsMaintenanceRequestStatus  (rows in demo: 8, SetupTableFlag)
Screens: Maintenance Request Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsMaintenanceRequestTrans  (rows in demo: 0)
Screens: Maintenance Request Trans / 
Columns: ID int NOT NULL, CompanyID int, MaintenanceRequestID int, MaintenanceType int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## REsMaintenanceTypes  (rows in demo: 4, SetupTableFlag)
Screens: Maintenance Types / انواع الصيانة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsOwnersContractInvoiceStatus  (rows in demo: 9, SetupTableFlag)
Screens: REsOwnersContractInvoiceStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsOwnersContractInvoiceTrans  (rows in demo: 0)
Screens: Owner Contracts Invoice Trans / 
Columns: ID int NOT NULL, CompanyID int, OwnerContractInvoiceID int, OwnerContractID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, Date datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTypeID int, DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), OwnerContractPeriodID int, ScheduleID int, LedgerAccountID int, Note nvarchar(1000)
Links: OwnerContractInvoiceID -> REsOwnersContractInvoices.ID

## REsOwnersContractInvoices  (rows in demo: 0)
Screens: Owner Contracts Invoices / فواتير عقود المالكين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OwnerContractInvoiceDate datetime, UntilDate datetime, OwnerContractInvoiceStatusID varchar(50), OwnerContractID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, InvoiceNo varchar(50), AccrualTypeID int, PaymentTermID int, TaxGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), PaymentAmount decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), PaymentMethodID int, PaymentMethodTypeID varchar(50), PaymentAccountTypeID varchar(50), PaymentAccountCode int, PaymentAccountID nchar(20), BankNameID int, ChequeID int, ChequeNumber int, ChequeDate datetime, CashierID int, CashBookID int, LedgerVoucherID varchar(50), EmpTransID int, AccrualID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## REsOwnersContractMainTypes  (rows in demo: 2, SetupTableFlag)
Screens: REsOwnersContractMainTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsOwnersContractProperties  (rows in demo: 0)
Screens: Owners Contract Properties / 
Columns: ID int NOT NULL, CompanyID int, PropertyID int, AllocationPercentage decimal(6,2), AllocationAmount decimal(18,6), OwnerContractID int

## REsOwnersContractRpt  (rows in demo: 0, MasterTableFlag)
Screens: Owner Contract Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, OwnerContractStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50)

## REsOwnersContractScheduleStatus  (rows in demo: 6, SetupTableFlag)
Screens: REsOwnersContractScheduleStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsOwnersContractStatus  (rows in demo: 10, SetupTableFlag)
Screens: Owners Contract Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsOwnersContractTemp  (rows in demo: 0)
Screens: Owner Contracts / عقود المالكين
Columns: ID int NOT NULL, CompanyID int, RptID int, OwnerContractCode varchar(50), OwnerContractDate datetime, OwnerContractStatusID varchar(50), VendID int, VendCode varchar(50), VendNameEn nvarchar(510), VendNameAr nvarchar(510), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(510)
Links: RptID -> REsOwnersContractRpt.ID

## REsOwnersContractTypes  (rows in demo: 3, SetupTableFlag)
Screens: Owners Contract Types / 
Columns: ID int NOT NULL, CompanyID int, OwnersContractMainTypeID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), JournalNameID int, LedgerAccountID int, TaxGroupID int, AccrualClassificationID int, AccrualTypeID int, ConsiderDimSource bit, AccrualLedgerAccountID int

## REsOwnersContracts  (rows in demo: 0, MasterTableFlag)
Screens: Owner Contracts / عقود المالكين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OwnerContractDate datetime, OwnerContractStatusID varchar(50), OwnerContractTypeID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, FromDate datetime, ToDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RemainingDays int, CurrencyID varchar(4), Amount decimal(18,6), SettledAmount decimal(18,6), RemainingAmount decimal(18,6), TotalAmount decimal(18,6), TotalSettledAmount decimal(18,6), TotalRemainingAmount decimal(18,6), OwnerContractDurationID varchar(50), DurationNumber int, InstallmentNumber int, SalesPercentage decimal(18,3), RentPercentage decimal(18,3), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), LedgerVoucherID varchar(50), AccrualID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## REsOwnersContractsClosingStatus  (rows in demo: 4, SetupTableFlag)
Screens: Owners Contracts Closing Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsOwnersContractsClosings  (rows in demo: 0)
Screens: Owner Contracts Closings / اغلاق عقود المالكين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OwnerContractCloseDate datetime, OwnerContractCloseStatusID varchar(50), OwnerContractID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ValidUntilDate datetime, NoOfDueSchedules int, NoOfActiveSchedules int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## REsOwnersContractsRenewalStatus  (rows in demo: 9, SetupTableFlag)
Screens: REsOwnersContractsRenewalStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsOwnersContractsRenewals  (rows in demo: 0)
Screens: Owner Contracts Renewals / تجديد عقود المالكين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), OwnerContractRenewalDate datetime, OwnerContractRenewalStatusID varchar(50), OwnerContractTypeID int, OwnerContractID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, FromDate datetime, ToDate datetime, OwnerContractDurationID varchar(50), DurationNumber int, InstallmentNumber int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Amount decimal(18,6), CurrencyID varchar(4), SalesPercentage decimal(18,3), RentPercentage decimal(18,3), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), LedgerVoucherID varchar(50), AccrualID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## REsOwnersContractsSchedule  (rows in demo: 0)
Screens: Schedule / الجدولة
Columns: ID int NOT NULL, CompanyID int, OwnerContractID int, OwnerContractTypeID int, ScheduleStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, Date datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Amount decimal(18,6), SettledAmount decimal(18,6), RemainingAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), LedgerVoucherID varchar(50), AccrualID int, RenewID int, CreatedUser int, CreatedDate datetime, Note nvarchar(510)

## REsOwnersTypes  (rows in demo: 3, SetupTableFlag)
Screens: Owners' Types / انواع الملكية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(3000)

## REsParameter  (rows in demo: 1, SetupTableFlag)
Screens: Property Parameters / متغيرات العقار
Columns: ID int NOT NULL, CompanyID int, PropertySeqID int, PropertyQuotationSeqID int, PropertyContractSeqID int, PropertyClaimSeqID int, PropertyInvoiceSeqID int, PropertyInvoiceJN int, PropertyDeliverySeqID int, PropertyReceiveSeqID int, PropertyContractClosingSeqID int, PropertyContractCancellationSeqID int, ServiceContractSeqID int, ServiceContractInvoiceSeqID int, PropertyMaintenanceContractSeqID int, PropertyMaintenanceRequestSeqID int, EvaluationContractSeqID int, EvaluatorContractSeqID int, EvaluationTransactionSeqID int, EvaluationInvoiceSeqID int, PropertyRentingInvoiceSeqID int, PropertyRequestSeqID int, PropertyAllocationSeqID int, OwnerContractSeqID int, OwnerContractRenewalSeqID int, OwnerContractInvoiceSeqID int, OwnerContractClosingSeqID int

## REsProperties  (rows in demo: 6, MasterTableFlag)
Screens: Properties / العقارات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PropertyDate datetime, PropertyStatusID varchar(50), PropertyTypeID int, PropertyCategoryID int, OwnerContractID int, OwnerID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), DurationID varchar(50), DurationNumber int, InstallmentNumber int, RentAmount decimal(18,6), SalesAmount decimal(18,6), ParentID int, ManualRent bit, ManualSales bit, CurrencyID varchar(5), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), CountryID varchar(5), CityID int, SuburbID int, Street varchar(255), ConstructionDate datetime, CompletionPercentage decimal(18,0), CompletionDate datetime, BuildingStatusID int, BuildingNumber decimal(18,0), BuildingArea decimal(18,4), PlotNumber int, PlotArea decimal(18,4), WaterMeterNumber varchar(50), WaterMeterRead varchar(50), LastDateReadWaterMeter datetime, ElectricMeterNumber varchar(50), ElectricMeterRead varchar(50), LastDateReadElectricMeter datetime, PurchaseAmount decimal(18,6), PurchaseDate datetime, CustCommissionCalculationTypeID varchar(50), OwnerCommissionCalculationTypeID varchar(50), CustCommissionCalculationTypeAmount decimal(18,6), OwnerCommissionCalculationTypeAmount decimal(18,6), PropertyQuotationID int, PropertyContractID varchar(255), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510), Location varchar(255)
Links: PropertyCategoryID -> REsPropertyCategories.ID; PropertyStatusID -> REsPropertyStatus.ID; PropertyTypeID -> REsPropertyTypes.ID; OwnerID -> VendTable.ID

## REsPropertyAirConditioningTypes  (rows in demo: 4, SetupTableFlag)
Screens: Property Air Conditioning Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyAllocation  (rows in demo: 0)
Screens: REsPropertyAllocation / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AllocationStatusID varchar(50), AllocationDate datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), OwnerContractID int, Properties varchar(50), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), MainCurrencyAmount decimal(18,6), LedgerAccountID int, LedgerVoucherID varchar(50), CreatedDate datetime, CreatedUser int, PostedDate datetime, PostedUser int, Note nvarchar(3000)

## REsPropertyAllocationStatus  (rows in demo: 7, SetupTableFlag)
Screens: Propery Expense Allocation Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Color int

## REsPropertyAllocationTrans  (rows in demo: 0)
Screens: REsPropertyAllocationTrans / 
Columns: ID int NOT NULL, CompanyID int NOT NULL, PropertyID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), Amount decimal(18,6), MainCurrencyAmount decimal(18,6), LedgerAccountID int, ValidateCheck bit, ValidateNote nvarchar(500), AllocationID int, Note nvarchar(-1)

## REsPropertyArchitecturalDesignTypes  (rows in demo: 3, SetupTableFlag)
Screens: Property Architectural Design Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyBuildingSpecifications  (rows in demo: 8, SetupTableFlag)
Screens: Property Building Specifications / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyBuildingStatus  (rows in demo: 2, SetupTableFlag)
Screens: Property Building Status / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyBuildingStructureTypes  (rows in demo: 4, SetupTableFlag)
Screens: Property Building Structure Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyCategories  (rows in demo: 5, SetupTableFlag)
Screens: Property Categories / فئات العقار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyClaim  (rows in demo: 0, MasterTableFlag)
Screens: Property Claim / المطالبات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PropertyClaimDate datetime, PropertyClaimStatusID varchar(50), PropertyContractID int, FetchUntilDate datetime, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## REsPropertyClaimStatus  (rows in demo: 8, SetupTableFlag)
Screens: Property Claim Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyClaimTrans  (rows in demo: 0)
Screens: Property Claim Trans / حركات مطالبة عقارات
Columns: ID int NOT NULL, CompanyID int, PropertyClaimID int, PropertyContractID int, Selected bit, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## REsPropertyClaimTransDetails  (rows in demo: 0)
Screens: Property Claim Trans Details / 
Columns: ID int NOT NULL, CompanyID int, PropertyClaimID int, PropertyClaimTransID int, PropertyContractID int, PropertyContractScheduleID int, ContractServiceID int, ContractScheduleTypeID varchar(50), InstallmentNumber int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ScheduleDate datetime, Amount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), PropertyContractDurationID varchar(50), LedgerAccountID int, Note nvarchar(1000)

## REsPropertyClaimTransStatus  (rows in demo: 9, SetupTableFlag)
Screens: Property Claim Trans Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyCommissionCalculationTypes  (rows in demo: 2, SetupTableFlag)
Screens: Commission Calculation Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyContractClosing  (rows in demo: 0, MasterTableFlag)
Screens: Property Contract Closing / اغلاق عقد العقار
Columns: ID int NOT NULL, CompanyID int, PropertyContractID int, Code varchar(50), PropertyContractClosingDate datetime, PropertyContractClosingStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractEndDate datetime, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## REsPropertyContractClosingStatus  (rows in demo: 11, SetupTableFlag)
Screens: Property Contract Closing Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyContractMainTypes  (rows in demo: 2, SetupTableFlag)
Screens: REsPropertyContractMainTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyContractProperties  (rows in demo: 0)
Screens: Property Contract Properties / 
Columns: ID int NOT NULL, CompanyID int, PropertyContractID int, PropertyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), PropertyQuotationID int, OwnerContractID int
Links: PropertyID -> REsProperties.ID; PropertyContractID -> REsPropertyContracts.ID; PropertyQuotationID -> REsPropertyQuotations.ID

## REsPropertyContractRpt  (rows in demo: 0, MasterTableFlag)
Screens: Property Contract Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn varchar(-1), CompaniesDescriptionAr varchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, PropertyContracts varchar(250), PropertyContractsDescriptionEn varchar(-1), PropertyContractsDescriptionAr varchar(-1), PropertyContractStatus varchar(50), PropertyContractStatusDescriptionEn varchar(-1), PropertyContractStatusDescriptionAr varchar(-1), Properties varchar(250), PropertiesDescriptionEn varchar(-1), PropertiesDescriptionAr varchar(-1), OwnerContracts varchar(250), OwnerContractsDescriptionEn varchar(-1), OwnerContractsDescriptionAr varchar(-1)

## REsPropertyContractSchedule  (rows in demo: 0)
Screens: Property Contract Schedule / 
Columns: ID int NOT NULL, CompanyID int, PropertyContractID int, ServiceInvoiceID int, ContractServiceID int, PropertyContractCode varchar(50), ContractScheduleTypeID varchar(50), InstallmentNumber int, ContractScheduleStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, TaxGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Date datetime, Amount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), PropertyContractDurationID varchar(50), UpdateDate datetime, LedgerAccountID int, Note nvarchar(1000)

## REsPropertyContractScheduleStatus  (rows in demo: 6, SetupTableFlag)
Screens: Property Contract Schedule Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyContractScheduleTypes  (rows in demo: 4, SetupTableFlag)
Screens: REsPropertyContractScheduleTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyContractServices  (rows in demo: 0)
Screens: Property Contract Services / 
Columns: ID int NOT NULL, CompanyID int, PropertyContractID int, PropertyQuotationID int, PropertyID int, PropertyServiceID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DurationID varchar(50), DurationNumber int, InstallmentNumber int, ServiceBeforeDiscount decimal(18,6), ServiceDiscount decimal(18,6), ServiceAfterDiscount decimal(18,6), TaxGroupID int, ServiceTaxAmount decimal(18,6), ServiceAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyServiceAfterTax decimal(18,6), Note nvarchar(510)
Links: CurrencyID -> Currencies.ID; PropertyContractID -> REsPropertyContracts.ID; PropertyQuotationID -> REsPropertyQuotations.ID

## REsPropertyContractStatus  (rows in demo: 11, SetupTableFlag)
Screens: Property Contract Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyContractStatusPrerequisite  (rows in demo: 0)
Screens: Contract Status Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, PropertyContractID int, UntilDate datetime, DescriptionEn varchar(255), PropertyContractMainTypeID varchar(50), AutoRenewContract bit

## REsPropertyContractStatusTemp  (rows in demo: 0)
Screens: Contracts Status / حالة العقود
Columns: ID int NOT NULL, CompanyID int, RptID int, Indicator varbinary, PropertyContractID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), PropertyContractDurationID varchar(50), PropertyContractStartDate datetime, PropertyContractEndDate datetime, UntilDate datetime, NumberOfDays int, PropertyContractMainTypeID varchar(50), AutoRenewContract bit, RenewedContractID int, ContractClosingID int
Links: RptID -> REsPropertyContractStatusPrerequisite.ID

## REsPropertyContractTemp  (rows in demo: 0)
Screens: REsPropertyContractTemp / 
Columns: ID int NOT NULL, CompanyID int, RptID int, PropertyContractID int, ProprtyContractCode varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), PropertyContractDate datetime, PropertyContractStatusID varchar(50), PropertyContractStatusDescriptionEn nvarchar(510), PropertyContractStatusDescriptionAr nvarchar(510), PropertyContractTypeID int, PropertyContractTypeDescriptionEn nvarchar(510), PropertyContractTypeDescriptionAr nvarchar(510), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510), OwnerContractID int, OwnerContractDescriptionEn nvarchar(510), OwnerContractDescriptionAr nvarchar(510), PropertyID int, PropertyDescriptionEn nvarchar(510), PropertyDescriptionAr nvarchar(510), PropertyContractDurationID varchar(50), DurationNumber int, InstallmentNumber int, PropertyContractStartDate datetime, PropertyContractEndDate datetime, CurrencyID varchar(4), RentBeforeDiscount decimal(18,6), RentDiscount decimal(18,6), RentAfterDiscount decimal(18,6), RentTaxAmount decimal(18,6), RentAfterTax decimal(18,6), SalesBeforeDiscount decimal(18,6), SalesDiscount decimal(18,6), SalesAfterDiscount decimal(18,6), SalesTaxAmount decimal(18,6), SalesAfterTax decimal(18,6), ServiceNetTotalBeforeDiscount decimal(18,6), ServiceTotalDiscount decimal(18,6), ServiceNetTotalAfterDiscount decimal(18,6), ServiceTotalTax decimal(18,6), ServiceNetTotalAfterTax decimal(18,6), PropertyContractMainTypeID varchar(50), AutoRenewContract bit, PropertyManagement bit, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), NetTotalAfterTaxSettled decimal(18,6), NetTotalAfterTaxRemaining decimal(18,6), MainCurrencyRentAfterTax decimal(18,6), MainCurrencySalesAfterTax decimal(18,6), MainCurrencyServiceNetTotalAfterTax decimal(18,6)
Links: RptID -> REsPropertyContractRpt.ID

## REsPropertyContractTypes  (rows in demo: 3, SetupTableFlag)
Screens: Property Contract Types / انواع العقد العقاري
Columns: ID int NOT NULL, CompanyID int, PropertyContractMainTypeID varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), LedgerAccountID int, JournalNameID int, TaxGroupID int, DeductionTypeID int
Links: PropertyContractMainTypeID -> REsPropertyContractMainTypes.ID

## REsPropertyContracts  (rows in demo: 0, MasterTableFlag)
Screens: Property Contracts / عقود العقارات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PropertyContractDate datetime, PropertyContractStatusID varchar(50), PropertyQuotationID int, PropertyContractTypeID int, PropertyContractMainTypeID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, TaxGroupID int, OwnerContractID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PropertyID int, PropertyPriceID int, PropertyContractDurationID varchar(50), DurationNumber int, InstallmentNumber int, PropertyContractStartDate datetime, PropertyContractEndDate datetime, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), RentBeforeDiscount decimal(18,6), RentDiscount decimal(18,6), RentAfterDiscount decimal(18,6), RentTaxAmount decimal(18,6), RentAfterTax decimal(18,6), SalesBeforeDiscount decimal(18,6), SalesDiscount decimal(18,6), SalesAfterDiscount decimal(18,6), SalesTaxAmount decimal(18,6), SalesAfterTax decimal(18,6), ServiceNetTotalBeforeDiscount decimal(18,6), ServiceTotalDiscount decimal(18,6), ServiceNetTotalAfterDiscount decimal(18,6), ServiceTotalTax decimal(18,6), ServiceNetTotalAfterTax decimal(18,6), AutoRenewContract bit, PropertyManagement bit, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyRentAfterTax decimal(18,6), MainCurrencySalesAfterTax decimal(18,6), MainCurrencyServiceNetTotalAfterTax decimal(18,6), LedgerVoucherID varchar(50), PropertyReceiveID int, PropertyDeliveryID int, PropertyContractClosingID int, PreviousContractID int, RenewedContractID int, AutomaticContract bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## REsPropertyCustody  (rows in demo: 0)
Screens: Property Custody / عهدة العقار
Columns: ID int NOT NULL, CompanyID int, PropertyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), PropertyCustodyTypeID int, PropertyCustodyStatusID varchar(50), PropertyCustodyAmount decimal(18,6), InsuranceAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), Note nvarchar(510)

## REsPropertyCustodyTypes  (rows in demo: 2, SetupTableFlag)
Screens: Property Custody Types / انواع عهدة العقار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), LedgerAccountID int, Note nvarchar(510)

## REsPropertyDelivery  (rows in demo: 0, MasterTableFlag)
Screens: Property Delivery / تسليم العقار
Columns: ID int NOT NULL, CompanyID int, PropertyContractID int, Code varchar(50), PropertyDeliveryDate datetime, PropertyDeliveryStatusID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## REsPropertyDeliveryCustody  (rows in demo: 0)
Screens: Property Delivery Custody / 
Columns: ID int NOT NULL, CompanyID int, PropertyDeliveryID int, PropertyID int, PropertyCustodyTypeID int, PropertyCustodyStatusID varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), PropertyCustodyAmount decimal(18,6), InsuranceAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), Note nvarchar(510)
Links: PropertyDeliveryID -> REsPropertyDelivery.ID

## REsPropertyDeliveryStatus  (rows in demo: 10, SetupTableFlag)
Screens: Property Delivery Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyDocumentTypes  (rows in demo: 2, SetupTableFlag)
Screens: Property Document Types / انواع وثائق العقار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## REsPropertyDocuments  (rows in demo: 0)
Screens: Property Documents / 
Columns: ID int NOT NULL, CompanyID int, PropertyID int, PropertyDocumentTypeID int, Code varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), IssuedFrom varchar(250), IssuedDate datetime, ExpiryDate datetime

## REsPropertyFloors  (rows in demo: 5, SetupTableFlag)
Screens: Property Floors / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyGeneralLocationTypes  (rows in demo: 4, SetupTableFlag)
Screens: Property General Location Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyInvoiceReceipts  (rows in demo: 0)
Screens: Property Invoice Receipts / 
Columns: ID int NOT NULL, CompanyID int, PropertyInvoiceID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CurrencyID varchar(4), ReceiptAmount decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), Note nvarchar(1000)
Links: PropertyInvoiceID -> REsPropertyInvoices.ID

## REsPropertyInvoiceStatus  (rows in demo: 11, SetupTableFlag)
Screens: Property Invoice Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyInvoiceTrans  (rows in demo: 0)
Screens: Property Invoice Trans / 
Columns: ID int NOT NULL, CompanyID int, PropertyInvoiceID int, PropertyContractID int, PropertyContractScheduleID int, PropertyClaimID int, PropertyClaimTransID int, PropertyClaimTransDetailsID int, ContractScheduleTypeID varchar(50), InstallmentNumber int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, ScheduleDate date, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), NetTotalBeforeDiscount decimal(18,6), DiscountTypeID int, DiscountPerUnit decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxGroupID int, TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTaxAmount decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), PropertyContractDurationID varchar(50), LedgerAccountID int, Note nvarchar(1000)

## REsPropertyInvoices  (rows in demo: 0, MasterTableFlag)
Screens: Property Invoices / فواتير العقار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PropertyInvoiceDate datetime, PropertyInvoiceStatusID varchar(50), PropertyClaimID int, PropertyClaimTransID int, PropertyContractID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, PaymentTermID int, TaxGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TaxAmount decimal(18,6), NetTotalAfterTax decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), ReceiptAmount decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CashierID int, CashBookID int, LedgerVoucherID varchar(50), EmpTransID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)

## REsPropertyLevelTypes  (rows in demo: 3, SetupTableFlag)
Screens: Property Level Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyNeighborStatus  (rows in demo: 2, SetupTableFlag)
Screens: Property Neighbor Status / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyOrientationTypes  (rows in demo: 4, SetupTableFlag)
Screens: Property Orientation Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyPrices  (rows in demo: 0, MasterTableFlag)
Screens: Property Prices / أسعار العقار
Columns: ID int NOT NULL, CompanyID int, PropertyID int, Active bit, DurationID varchar(50), DescriptionEn varchar(250), DescriptionAr nvarchar(500), DurationNumber int, InstallmentNumber int, CurrencyID varchar(4), RentAmount decimal(18,6), SalesAmount decimal(18,6), UpdateDate datetime

## REsPropertyQuotationProperties  (rows in demo: 0)
Screens: Property Quotation Properties / 
Columns: ID int NOT NULL, CompanyID int, PropertyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), PropertyQuotationID int, OwnerContractID int
Links: PropertyID -> REsProperties.ID; PropertyQuotationID -> REsPropertyQuotations.ID

## REsPropertyQuotationServices  (rows in demo: 0)
Screens: Property Quotation Services / 
Columns: ID int NOT NULL, CompanyID int, PropertyID int, PropertyQuotationID int, PropertyServiceID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DurationID varchar(50), DurationNumber int, InstallmentNumber int, ServiceBeforeDiscount decimal(18,6), ServiceDiscount decimal(18,6), ServiceAfterDiscount decimal(18,6), TaxGroupID int, ServiceTaxAmount decimal(18,6), ServiceAfterTax decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyServiceAfterTax decimal(18,6), Note nvarchar(510)
Links: CurrencyID -> Currencies.ID; PropertyQuotationID -> REsPropertyQuotations.ID

## REsPropertyQuotationStatus  (rows in demo: 9, SetupTableFlag)
Screens: Property Quotation Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyQuotations  (rows in demo: 0, MasterTableFlag)
Screens: Property Quotations / عرض اسعار العقارات
Columns: ID int NOT NULL, CompanyID int, PropertyContractID int, Code varchar(50), PropertyQuotationDate datetime, PropertyQuotationStatusID varchar(50), PropertyContractTypeID int, PropertyContractMainTypeID varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, TaxGroupID int, OwnerContractID int, PropertyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PropertyPriceID int, PropertyContractDurationID varchar(50), DurationNumber int, InstallmentNumber int, PropertyContractStartDate datetime, PropertyContractEndDate datetime, ValidUntil datetime, CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), RentBeforeDiscount decimal(18,6), RentDiscount decimal(18,6), RentAfterDiscount decimal(18,6), RentTaxAmount decimal(18,6), RentAfterTax decimal(18,6), SalesBeforeDiscount decimal(18,6), SalesDiscount decimal(18,6), SalesAfterDiscount decimal(18,6), SalesTaxAmount decimal(18,6), SalesAfterTax decimal(18,6), ServiceNetTotalBeforeDiscount decimal(18,6), ServiceTotalDiscount decimal(18,6), ServiceNetTotalAfterDiscount decimal(18,6), ServiceTotalTax decimal(18,6), ServiceNetTotalAfterTax decimal(18,6), AutoRenewContract bit, PropertyManagement bit, NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyRentAfterTax decimal(18,6), MainCurrencySalesAfterTax decimal(18,6), MainCurrencyServiceNetTotalAfterTax decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)
Links: CurrencyID -> Currencies.ID; PropertyID -> REsProperties.ID; PropertyQuotationStatusID -> REsPropertyQuotationStatus.ID

## REsPropertyReceive  (rows in demo: 0, MasterTableFlag)
Screens: Property Receive / استلام العقار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PropertyReceiveDate datetime, PropertyReceiveStatusID varchar(50), PropertyContractID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PaymentTermID int, ContractAmount decimal(18,6), PenaltyAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), ReceiptAmount decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CashierID int, CashBookID int, PropertyContractClosingID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500)
Links: PropertyReceiveStatusID -> REsPropertyReceiveStatus.ID

## REsPropertyReceiveCustody  (rows in demo: 0)
Screens: Property Receive Custody / 
Columns: ID int NOT NULL, CompanyID int, PropertyReceiveID int, PropertyDeliveryID int, PropertyDeliveryCustodyID int, PropertyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), PropertyCustodyTypeID int, PropertyCustodyStatusID varchar(50), PropertyCustodyAmount decimal(18,6), InsuranceAmount decimal(18,6), PenaltyAmount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), Note nvarchar(510)
Links: PropertyDeliveryID -> REsPropertyDelivery.ID; PropertyDeliveryCustodyID -> REsPropertyDeliveryCustody.ID; PropertyReceiveID -> REsPropertyReceive.ID

## REsPropertyReceiveReceipts  (rows in demo: 0)
Screens: Property Receive Receipts / 
Columns: ID int NOT NULL, CompanyID int, PropertyReceiveID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, CurrencyID varchar(4), ReceiptAmount decimal(18,6), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), Note nvarchar(1000)
Links: PropertyReceiveID -> REsPropertyReceive.ID

## REsPropertyReceiveStatus  (rows in demo: 11, SetupTableFlag)
Screens: Property Receive Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyRequest  (rows in demo: 0)
Screens: Property Request / طلب العقار
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RequestDate datetime, RequisitionStatusID varchar(50), OrgID int, ProjectID int, EmpID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), RequestTypeID varchar(50), PropertyContractDurationID varchar(50), DurationNumber int, AllowOverBudget bit, Notes varchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## REsPropertyRequestTypes  (rows in demo: 2, SetupTableFlag)
Screens: REsPropertyRequestTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyReservations  (rows in demo: 0)
Screens: Property Reservations / 
Columns: ID int NOT NULL, CompanyID int, AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, ReceiptMethodID int, ReceiptMethodTypeID varchar(50), ReceiptAccountTypeID varchar(50), ReceiptAccountCode varchar(50), ReceiptAccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ReceiptBankNameID int, ReceiptChequeID int, ReceiptChequeNumber int, ReceiptChequeDate datetime, ReceiptAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyReceiptAmount decimal(18,6), CustPostingProfileID int, PropertyQuotationID int, PropertyContractID int, Note nvarchar(1000)

## REsPropertyRoofTypes  (rows in demo: 4, SetupTableFlag)
Screens: Property Roof Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyServices  (rows in demo: 0)
Screens: Property Services / 
Columns: ID int NOT NULL, CompanyID int, PropertyID int, PropertyPriceID varchar(255), PropertyServiceID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DurationID varchar(50), DurationNumber int, InstallmentNumber int, Amount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), Note nvarchar(510)

## REsPropertySpecificationTrans  (rows in demo: 0)
Screens: Property Specification Trans / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SpecificationID int, SpecificationTypeID int, SpecificationInformationID varchar(-1), Value int, PropertyID int

## REsPropertyStatus  (rows in demo: 5, SetupTableFlag)
Screens: Property Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsPropertyStatusTypes  (rows in demo: 6, SetupTableFlag)
Screens: Property Status Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyStreetTypes  (rows in demo: 4, SetupTableFlag)
Screens: Property Street Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsPropertyTypes  (rows in demo: 22, SetupTableFlag)
Screens: Property Types / انواع العقار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsServiceAllocationTypes  (rows in demo: 2, SetupTableFlag)
Screens: Service Allocation Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsServiceCategories  (rows in demo: 8, SetupTableFlag)
Screens: Service Categories / فئات الخدمات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## REsServiceContractStatus  (rows in demo: 9, SetupTableFlag)
Screens: Service Contract Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## REsServiceVendorContractInvoiceTrans  (rows in demo: 0)
Screens: Service Vendor Contract Invoice Trans / 
Columns: ID int NOT NULL, CompanyID int, ServiceContractInvoiceID int, PropertyContractID int, PropertyContractCode varchar(50), AccountTypeID varchar(50), AccountCode varchar(50), AccountID int, PropertyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), BuildingArea decimal(18,6), PlotArea decimal(18,6), PercentageArea decimal(18,6), Note nvarchar(1000)

## REsServiceVendorContractInvoices  (rows in demo: 0, MasterTableFlag)
Screens: Service Vendor Contract Invoices / فواتير عقود موردين الخدمات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ServiceInvoiceDate datetime, ServiceInvoiceStatusID varchar(50), PropertyServiceID int, ServiceContractID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CurrencyID varchar(4), NetTotalBeforeDiscount decimal(18,6), DiscountTotal decimal(18,6), NetTotalAfterDiscount decimal(18,6), TotalTax decimal(18,6), NetTotalAfterTax decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), MainCurrencyTotalTax decimal(18,6), MainCurrencyNetTotalAfterTax decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## REsServiceVendorContracts  (rows in demo: 0, MasterTableFlag)
Screens: Service Vendor Contracts / عقود موردين الخدمات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ServiceContractDate datetime, ServiceContractStatusID varchar(50), VendID int, PropertyServiceID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ServiceContractDurationID varchar(50), DurationNumber int, ServiceContractStartDate datetime, ServiceContractEndDate datetime, Amount decimal(18,6), CurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyID varchar(4), MainCurrencyAmount decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(510)

## REsServices  (rows in demo: 9, SetupTableFlag)
Screens: Services / الخدمات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ServiceCategoryID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), LedgerAccountID int, TaxGroupID int, ServiceAllocationTypeID varchar(50), Note nvarchar(510)
Links: ServiceAllocationTypeID -> REsServiceAllocationTypes.ID

## REsSpecificationInformations  (rows in demo: 42, SetupTableFlag)
Screens: Propert Specification Informations / معلومات مواصفات العقار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SpecificationID int, SpecificationTypeID int

## REsSpecificationTypes  (rows in demo: 15, SetupTableFlag)
Screens: Property Specification Types / انواع مواصفات العقار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), SpecificationID int

## REsSpecifications  (rows in demo: 28, SetupTableFlag)
Screens: Property Specifications / مواصفات العقار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500)

## Procedures
REsEvEvaluationContracts_Cancel
REsEvEvaluationContracts_Create
REsEvEvaluationContracts_Delete
REsEvEvaluationContracts_FinalApprove
REsEvEvaluationContracts_FirstApprove
REsEvEvaluationContracts_Reject
REsEvEvaluationContracts_Validate
REsEvEvaluationInvoices_Cancel
REsEvEvaluationInvoices_Create
REsEvEvaluationInvoices_Delete
REsEvEvaluationInvoices_FinalApprove
REsEvEvaluationInvoices_FirstApprove
REsEvEvaluationInvoices_Validate
REsEvEvaluationTransactionPrintOut_Create
REsEvEvaluationTransactionRpt_Create
REsEvEvaluationTransactions_Cancel
REsEvEvaluationTransactions_Create
REsEvEvaluationTransactions_Delete
REsEvEvaluationTransactions_FinalApprove
REsEvEvaluationTransactions_FirstApprove
REsEvEvaluationTransactions_Validate
REsEvEvaluatorContracts_Cancel
REsEvEvaluatorContracts_Create
REsEvEvaluatorContracts_Delete
REsEvEvaluatorContracts_FinalApprove
REsEvEvaluatorContracts_FirstApprove
REsEvEvaluatorContracts_Reject
REsEvEvaluatorContracts_Validate
REsMaintenanceContracts_Cancel
REsMaintenanceContracts_Create
REsMaintenanceContracts_Delete
REsMaintenanceContracts_FinalApprove
REsMaintenanceContracts_FirstApprove
REsMaintenanceContracts_Reject
REsMaintenanceContracts_ReturnBeginStep
REsMaintenanceContracts_Validate
REsMaintenanceRequest_Cancel
REsMaintenanceRequest_Create
REsMaintenanceRequest_Delete
REsMaintenanceRequest_FinalApprove
REsMaintenanceRequest_FirstApprove
REsMaintenanceRequest_Reject
REsMaintenanceRequest_ReturnBeginStep
REsMaintenanceRequest_Validate
REsOwnersContractInvoiceTrans_Create
REsOwnersContractInvoices_Clear
REsOwnersContractInvoices_Create
REsOwnersContractInvoices_Fetch
REsOwnersContractInvoices_FinalApprove
REsOwnersContractInvoices_FirstApprove
REsOwnersContractInvoices_Reject
REsOwnersContractInvoices_ReturnBeginStep
REsOwnersContractRpt_Create
REsOwnersContractsClosings_Create
REsOwnersContractsClosings_FinalApprove
REsOwnersContractsClosings_FirstApprove
REsOwnersContractsClosings_Reject
REsOwnersContractsClosings_ReturnBeginStep
REsOwnersContractsClosings_Validate
REsOwnersContractsRenewals_Calculate
REsOwnersContractsRenewals_Clear
REsOwnersContractsRenewals_Create
REsOwnersContractsRenewals_FinalApprove
REsOwnersContractsRenewals_FirstApprove
REsOwnersContractsRenewals_Reject
REsOwnersContractsRenewals_ReturnBeginStep
REsOwnersContracts_Calculate
REsOwnersContracts_Cancel
REsOwnersContracts_Clear
REsOwnersContracts_Create
REsOwnersContracts_Delete
REsOwnersContracts_FinalApprove
REsOwnersContracts_FirstApprove
REsOwnersContracts_Open
REsOwnersContracts_Reject
REsOwnersContracts_ReturnBeginStep
REsOwnersContracts_Validate
REsProperties_Create
REsPropertyAllocationTrans_Create
REsPropertyAllocation_Clear
REsPropertyAllocation_Create
REsPropertyAllocation_Fetch
REsPropertyAllocation_FinalApprove
REsPropertyAllocation_FirstApprove
REsPropertyAllocation_Reject
REsPropertyAllocation_ReturnBeginStep
REsPropertyClaimTrans_Create
REsPropertyClaim_Cancel
REsPropertyClaim_Clear
REsPropertyClaim_Create
REsPropertyClaim_Delete
REsPropertyClaim_Fetch
REsPropertyClaim_FinalApprove
REsPropertyClaim_FirstApprove
REsPropertyClaim_Reject
REsPropertyClaim_ReturnBeginStep
REsPropertyClaim_Validate
REsPropertyContractClosing_Cancel
REsPropertyContractClosing_Create
REsPropertyContractClosing_CreateReceive
REsPropertyContractClosing_Delete
REsPropertyContractClosing_FinalApprove
REsPropertyContractClosing_FirstApprove
REsPropertyContractClosing_Reject
REsPropertyContractClosing_ReturnBeginStep
REsPropertyContractClosing_Validate
REsPropertyContractStatusPrerequisite_Create
REsPropertyContractStatusTemp_Close
REsPropertyContractStatusTemp_Renewal
REsPropertyContractsRpt_Create
REsPropertyContracts_Calculate
REsPropertyContracts_Cancel
REsPropertyContracts_Clear
REsPropertyContracts_Create
REsPropertyContracts_Delete
REsPropertyContracts_FetchServices
REsPropertyContracts_FinalApprove
REsPropertyContracts_FirstApprove
REsPropertyContracts_Reject
REsPropertyContracts_ReturnBeginStep
REsPropertyContracts_Validate
REsPropertyDelivery_Cancel
REsPropertyDelivery_Clear
REsPropertyDelivery_Create
REsPropertyDelivery_Delete
REsPropertyDelivery_Fetch
REsPropertyDelivery_FinalApprove
REsPropertyDelivery_FirstApprove
REsPropertyDelivery_Reject
REsPropertyDelivery_ReturnBeginStep
REsPropertyDelivery_Validate
REsPropertyInvoiceReceipts_Create
REsPropertyInvoiceReceipts_CreateVoucher
REsPropertyInvoiceReceipts_FinalApprove
REsPropertyInvoiceReceipts_Validate
REsPropertyInvoiceTrans_Create
REsPropertyInvoices_Cancel
REsPropertyInvoices_Create
REsPropertyInvoices_Delete
REsPropertyInvoices_FinalApprove
REsPropertyInvoices_FinalApprove-Old
REsPropertyInvoices_FinalApprove_Backup
REsPropertyInvoices_FirstApprove
REsPropertyInvoices_Reject
REsPropertyInvoices_Validate
REsPropertyQuotations_Calculate
REsPropertyQuotations_Cancel
REsPropertyQuotations_Clear
REsPropertyQuotations_Create
REsPropertyQuotations_Delete
REsPropertyQuotations_FetchServices
REsPropertyQuotations_FinalApprove
REsPropertyQuotations_FirstApprove
REsPropertyQuotations_Reject
REsPropertyQuotations_ReturnBeginStep
REsPropertyQuotations_Validate
REsPropertyReceiveReceipts_Create
REsPropertyReceiveReceipts_CreateVoucher
REsPropertyReceiveReceipts_FinalApprove
REsPropertyReceiveReceipts_Validate
REsPropertyReceive_Cancel
REsPropertyReceive_Clear
REsPropertyReceive_Create
REsPropertyReceive_Delete
REsPropertyReceive_Fetch
REsPropertyReceive_FinalApprove
REsPropertyReceive_FirstApprove
REsPropertyReceive_Reject
REsPropertyReceive_ReturnBeginStep
REsPropertyReceive_Validate
REsServiceVendorContractInvoices_Calculate
REsServiceVendorContractInvoices_Cancel
REsServiceVendorContractInvoices_Clear
REsServiceVendorContractInvoices_Create
REsServiceVendorContractInvoices_Delete
REsServiceVendorContractInvoices_Fetch
REsServiceVendorContractInvoices_FinalApprove
REsServiceVendorContractInvoices_FirstApprove
REsServiceVendorContractInvoices_Reject
REsServiceVendorContractInvoices_ReturnBeginStep
REsServiceVendorContractInvoices_Validate
REsServiceVendorContracts_Cancel
REsServiceVendorContracts_Create
REsServiceVendorContracts_Delete
REsServiceVendorContracts_FinalApprove
REsServiceVendorContracts_FirstApprove
REsServiceVendorContracts_Reject
REsServiceVendorContracts_ReturnBeginStep
REsServiceVendorContracts_Validate
