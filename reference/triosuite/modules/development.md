# Triosuite module: Development

Tables: 75 · procedures: 16

## AuditRecordMenueWorkflowTemp  (rows in demo: 0)
Screens: AuditRecordMenueWorkflowTemp / 
Columns: ID int NOT NULL, RptID int, TableRecordID int, Description nvarchar(500)

## AuditRecordWorkflowRpt  (rows in demo: 0)
Screens: Audit Record Workflow Rpt / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, TableRecordID varchar(50), ReportDescription nvarchar(500), ReferenceTableName varchar(50), MenuName nvarchar(500)

## AuditRecordWorkflowTemp  (rows in demo: 0)
Screens: Audit Record Workflow / 
Columns: ID int NOT NULL, CompanyID int, RptID int, WorkflowID int NOT NULL, TransType varchar(255), WorkflowTransStatus varchar(10), CreatedBy int, CreatedDate datetime, CreatedDescription nvarchar(510), AssignedToType varchar(20), UserID varchar(250), UserName nvarchar(510), ActionDate datetime, ActionDescription nvarchar(510), WorkflowStepID int, MenuID int, ReturnedDate datetime, ReturnedDescription nvarchar(1000), RevokedDate datetime, RevokedDescription nvarchar(1000), ReverseDescription nvarchar(1000), ReversedDate datetime, ReversedBy int, RevokedBy int, DelegationNote varchar(-1), DelegationDate datetime, ActionBy int, Code varchar(50)

## DevImport  (rows in demo: 0)
Screens: Import Customers / استيراد العملاء; Import Employees / استيراد الموظفين; Import Vendors / استيراد الباعة; Import Products / استيراد المنتجات; Import Subscription Data / استيراد الاشتراكات
Columns: ID int NOT NULL, CompanyID int, ImportType varchar(50), DescriptionEn varchar(250), DescriptionAr varchar(250), Status varchar(255), CreatedDate datetime, CreatedUser varchar(50)

## DevImportCustomers  (rows in demo: 0)
Screens: Dev Import Customers / 
Columns: ID int NOT NULL, CompanyID int, ParentID int, Code varchar(50), CustGroupID int, CustTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvoiceCustID int, CustUserID int, AccountStatusID varchar(50), IndustryID int, CustPostingProfileID int, PaymentTermID int, ReceiptMethodID int, InvestorTypeID varchar(50), IgnoreCreditLimit bit, CurrencyID varchar(50), CreditLimit decimal(18,6), CreditLimitExceed decimal(18,6), AllowInvoicesTransactions bit, AllowReceiptsTransactions bit, ConsiderParentCredit bit, CreditBlocked bit, AllowOverdue bit, ExpiryDate datetime, Tel varchar(50), Mobile varchar(30), Fax varchar(50), WebSite varchar(50), Logo image, Email varchar(250), MapUrl varchar(-1), SalesManID int, OrgCategoryID int, Address nvarchar(500), CountryID varchar(5), CityID int, RegistrationNumber varchar(250), RegistrationCityOfIssue int, TaxNumber varchar(50), TaxGroupID int, TaxExemptionNumber varchar(50), VendID int, LegalName nvarchar(500), ImportID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## DevImportEmployee  (rows in demo: 0)
Screens: Dev Import Employee / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), NationalID varchar(50), UserID int, EmpCompanyID int, CurrencyID varchar(4), EmpStatusID varchar(50), PayrollSuspended bit, UnderLayoffProcessing bit, FullNameAr nvarchar(500), FirstNameAr nvarchar(100), SecondNameAr nvarchar(100), ThirdNameAr nvarchar(100), FamilyNameAr nvarchar(100), FullNameEn nvarchar(500), FirstNameEn nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEn nvarchar(100), OrgID int, PositionID int, EmpGroupID int, ProjectID int, CalendarID int, AutoFillTimeSheet bit, TimesheetManagerID int, ApplicantID int, InterviewID int, RankID int, GradeID int, GradeUpdated bit, ContractNo varchar(50), ContractDate datetime, ContractTypeID int, ContractDurationID int, ContractDuration int, ContractStartDate datetime, ContractEndDate datetime, ContractValidUntil datetime, StartWorkDateExpected datetime, StartWorkDate datetime, ProbationDurationID int, PermanentDate datetime, BasicSalary decimal(18,6), TotalPackage decimal(18,6), WorkingHours decimal(18,2), HourlyRate decimal(18,6), BussTripGroupID int, LeaveTypeID int, OverTimeTypeID int, LayoffTypeID int, VacationGroupID int, TicketsNumber int, TicketRouteDestinationID int, TicketClassID int, TicketsEveryYears int, TicketsAllowEncash bit, TicketsFixedPaidAmount decimal(18,6), TicketsPaidPercentage int, EOSDaysDuration int, EOSAmountDuration decimal(18,6), EOSLastDateCalculation datetime, EOSExcludedDuration int, EOSPaid decimal(18,6), EOSLastPaidDate datetime, LastUpdate datetime, LastCalculatedSalary datetime, LayoffDate datetime, NationalityID varchar(5), DateOfBirth datetime, CountryOfBirth varchar(50), ReligionID int, GenderID int, BloodTypeID int, MaritalStatusID int, NonSmoker bit, SponsorID int, HomeCountryID varchar(50), HomeCountryAddress nvarchar(-1), HomeCountryPhone varchar(50), HomeCountryMobile varchar(50), HomeCountryEmail varchar(50), WorkCountryID varchar(50), WorkCountryAddress nvarchar(-1), WorkCountryPhone varchar(50), WorkCountryMobile varchar(50), WorkCountryEmail varchar(50), SocialSecurityNumber varchar(50), SocialSecurityJoinDate datetime, SocialSecurityCanceledDate datetime, SocialSecurityNote varchar(250), EntryNo varchar(50), EntryDate datetime, EntryPortPassID int, ExitDate datetime, SalaryPaymentMethodID int, SalaryTransferFeesAmount decimal(18,6), IqamaProfessionID int, TicketsBalanceNumber int, TicketsBalanceAmount decimal(18,6), LayoffID int, FinalClearanceID int, AllowWebCheckin bit, Image varbinary, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(500), ImportID int
Links: TicketClassID -> HrTicketClass.ID

## DevImportProducts  (rows in demo: 0)
Screens: Dev Import Products / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProductTemplateID int, ProductTypeID varchar(50), ParentProductID varchar(250), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LongDescription varchar(-1), LongDescriptionAr varchar(-1), InvStatusID varchar(50), UOMID int, SecondaryUOMID int, SecondaryUOMFactor decimal(18,6), InsuranceProductGroupID int, PrintingGroupID int, TargetGroupID int, ShowInCompany varchar(100), Sites varchar(-1), Stores varchar(-1), StatisticalUnit decimal(18,6), SerialControlAtPurchase bit, SerialControlAtSales bit, BatchControlAtPurchase bit, ConfigSNValidation bit, BatchControlAtSales bit, LocationLevelValidation bit, RackLevelValidation bit, ShelfLevelValidation bit, BinLevelValidation bit, InvDimensionValidation bit, PurchaseLeadTime int, SalesLeadTime int, ManufactureLeadTime int, ProductImage varbinary, SizeID int, ColorID int, StyleID int, BrandID int, BarCode varchar(100), BarcodeTemplateID int, ModelNumber varchar(255), TaxGroupID int, TaxExemptionNumber varchar(50), CostingPerID varchar(50), CostingTypeID varchar(50), CostingMethodID varchar(50), CountingTypeID varchar(50), CostPrice decimal(18,6), PurchasePrice decimal(18,6), SalesPrice decimal(18,6), PromotedSalesPrice decimal(18,6), SalesDiscount decimal(18,6), StandardIfNoCost bit, Markup decimal(18,0), SalesDeliveryPosting bit, AllowOverSalesDelivery bit, PurchaseDeliveryPosting bit, AllowOverPurchaseDelivery bit, LastSales decimal(18,6), LastCost decimal(18,6), LastPurchase decimal(18,6), ActivateApprovedVendor bit, TotalQty decimal(18,6), AvgCost decimal(18,6), ProductManagerID int, WarrantyMonthPeriods int, CountryOfOriginID varchar(50), Height decimal(18,6), Length decimal(18,6), Width decimal(18,6), Area decimal(18,6), AreaCube decimal(18,6), Weight decimal(18,6), Density decimal(18,6), StrengthID int, FamilyID varchar(250), ClassID int, ComponentValue varchar(50), ComponentID int, FA bit, LedgerAccountID int, SEOTitle varchar(250), SEODescription varchar(250), SEOKeywords varchar(250), QualityTestTemplateID int, Note nvarchar(510), CreatedUser int, CreatedDate datetime, ImportID int, UOMDescription varchar(250)

## DevImportServiceEquipmentSchedules  (rows in demo: 0)
Screens: Dev Import Service Equipment Schedules / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, EquipmentID int, EquipmentCode nvarchar(500), FAID int, ServiceTemplateID int, ServiceCheckListTemplateID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), OdometerTypeID int, CheckEveryOdometerValue decimal(18,6), LastOdometerValue decimal(18,6), NextOdometerValue decimal(18,6), PeriodTypeID varchar(50), NextServiceDate datetime, CheckEveryPeriodValue int, LastServiceDate datetime, ServiceCheckListTemplateDescriptionEn nvarchar(500), ValidateCheck bit, ValidateNote nvarchar(500), Note nvarchar(500)

## DevImportStatus  (rows in demo: 3, SetupTableFlag)
Screens: Dev Import Status / حالة DevImport
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## DevImportSubscriptionContractBOQ  (rows in demo: 0)
Screens: Dev Subscription Contract BOQ / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, OriginalContractID int, ContractID int, ContractCode varchar(50), ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, Qty decimal(18,6), AllocatedQty decimal(18,6), RemainingQty decimal(18,6), UOMID int, AmountPerUnit decimal(18,6), TotalAmount decimal(18,6), WarrantyMonthPeriod int, CurrencyID varchar(4)

## DevImportSubscriptionContracts  (rows in demo: 0)
Screens: Dev Subscription Contracts / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, OriginalContractID int, ContractID int, ContractCode varchar(50), ContractDate datetime, ContractStatusID varchar(50), CustID int, CustCode varchar(50), LegalName nvarchar(510), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvoiceCustID int, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), PlanTypeID int, PlanTypeValue int, Qty int, AdditionQty int, CanceledQty int, NetQty int, CurrencyID varchar(4), StartDate date, EndDate date, ActualStartDate datetime, ActualEndDate datetime, DiscountTypeID int, DiscountPercentage decimal(18,6), DiscountEndDate date, TempDeInstallDiscountPercentage decimal(18,6), SalesDivisionID int, SalesManID int, DemoFlag bit, ISPContract bit, ValidDemoDate datetime, LastCalculationDate date, ValidationSimCardFlag bit

## DevImportSubscriptionDeviceAdditions  (rows in demo: 0)
Screens: Dev Subscription Device Additions / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, OriginalContractID int, OriginalSubscriptionID int, OriginalDeviceID int, ContractID int, ContractCode varchar(50), SubscriptionID int, DeviceID int, ProductID int, ProductSN varchar(100), SerialID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StatusID varchar(50), Qty decimal(18,6), Amount decimal(18,6), MachineNumber int, PlateNumber nvarchar(100)

## DevImportSubscriptionDeviceDetails  (rows in demo: 0)
Screens: Dev Subscription Accessories / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, OriginalContractID int, OriginalSubscriptionID int, OriginalDeviceID int, OriginalDeviceDetailsID int, ContractID int, ContractCode varchar(50), SubscriptionID int, DeviceID int, ProductTemplateID int, ProductID int, ProductSN varchar(100), SerialID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, PlateNumber nvarchar(100), StatusID varchar(50), PackageTypeID varchar(50), PeriodTypeID varchar(50), Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), StartDate datetime, EndDate datetime, AuthorizationNumber nvarchar(510)

## DevImportSubscriptionDeviceDetailsAddition  (rows in demo: 0)
Screens: Dev Subscription Accessorie Additions / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, OriginalContractID int, OriginalSubscriptionID int, OriginalDeviceID int, OriginalDeviceDetailsID int, ContractID int, ContractCode varchar(50), SubscriptionID int, DeviceID int, DeviceDetailsID int, ProductID int, ProductSN varchar(100), SerialID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StatusID varchar(50), Qty int, Amount decimal(18,6), MachineNumber int, PlateNumber nvarchar(100)

## DevImportSubscriptionDevices  (rows in demo: 0)
Screens: Dev Subscription Devices / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, OriginalContractID int, OriginalSubscriptionID int, OriginalDeviceID int, ContractID int, ContractCode varchar(50), SubscriptionID int, DeviceID int, ProductTemplateID int, ProductID int, ProductSN varchar(100), SerialID int, SimOwnerID varchar(50), SimProviderID varchar(50), SimID int, SimNumber varchar(100), MachineNumber int, PlateNumber nvarchar(200), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StatusID varchar(50), PackageTypeID varchar(50), PeriodTypeID varchar(50), Qty decimal(18,6), Amount decimal(18,6), TotalAmount decimal(18,6), StartDate datetime, EndDate datetime, InstallPlace int, AuthorizationNumber nvarchar(510)

## DevImportSubscriptionServices  (rows in demo: 0)
Screens: Dev Subscription Services / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, OriginalContractID int, OriginalSubscriptionID int, ContractID int, ContractCode varchar(50), SubscriptionID int, VisitFlag bit, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MachineNumber int, PlateNumber nvarchar(100), TransStatusID varchar(50), ActiveOnNotification bit, ActiveOnSms bit, ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), Amount decimal(18,6), CurrencyID varchar(4), Details varchar(255), ProductClassificationID int, ProductGroupID int, ProductCategoryID int, LastCalculationDate date

## DevImportSubscriptions  (rows in demo: 0)
Screens: Dev Subscriptions / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, OriginalContractID int, OriginalSubscriptionID int, ContractID int, SubscriptionID int, ContractCode varchar(50), ProductTemplateID int, ProductID int, MachineNumber int, PlateNumber nvarchar(100), BatteryType int, BatteryStatus int, FuelType int, SubscriptionStatusID varchar(50), SubscriptionInstallationStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), UserAccess varchar(250), ContractTypeID int, PackageTypeID varchar(50), PeriodTypeID varchar(50), Amount decimal(18,6), DetailsAmount decimal(18,6), TotalAmount decimal(18,6), CurrencyID varchar(4), StartDate datetime, EndDate datetime, ActualStartDate datetime, ActualEndDate datetime, WarrantyMonthPeriod int, WarrantyEndDate datetime, ServerName int, ProductClassificationID int, ProductGroupID int, ProductCategoryID int, LastCalculationDate date

## DevImportUsers  (rows in demo: 0)
Screens: Dev Import Users / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, UserID int, UserCode varchar(255), UserName varchar(255), UserPassword varchar(255), Active bit, UserType varchar(255), UserGroupID varchar(255), Email varchar(255), Mobile varchar(30), Address nvarchar(-1)

## DevImportVendors  (rows in demo: 0)
Screens: Dev Import Vendors / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ParentID int, VendGroupID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), InvoiceVendID int, VendUserID int, AccountStatusID varchar(50), IndustryID int, VendPostingProfileID int, PaymentTermID int, PaymentMethodID int, CurrencyID varchar(50), IgnoreCreditLimit bit, CreditLimit decimal(18,6), CreditLimitExceed decimal(18,6), AllowInvoicesTransactions bit, AllowPaymentsTransactions bit, RegistrationNumber varchar(255), RegistrationCityOfIssue int, Tel varchar(50), Fax varchar(50), WebSite varchar(50), Logo image, EmailPO varchar(250), EmailInvoice varchar(250), MapUrl varchar(-1), CountryID varchar(5), CityID int, Address nvarchar(500), TaxNumber varchar(50), TaxGroupID int, TaxExemptionNumber varchar(50), ImportID int, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## DevTestScreen  (rows in demo: 0)
Screens: Dev Test Screen / 
Columns: ID int NOT NULL, CompanyID int, Image1 varbinary, ImageFileDB varbinary, DrawingFileDB varbinary, FileInDB varbinary, FileInDBname varchar(255), FileLocalPath varchar(255), TransTypeID int, DescriptionEn varchar(255), NationalID varchar(255), DescriptionAr varchar(255), PositionID int, Signeture varchar(255), SiteID int, EMPID int, OrgID int, Amount decimal(18,6), Remaining decimal(18,6), TechNote varchar(255), VisitDate datetime, TestField nchar(20), TestField2 varchar(255)

## DevTestWF  (rows in demo: 0)
Screens: Dev Test WF / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), RecStatus varchar(255), Code varchar(255), t1 varchar(255), TransTime datetime, Action varchar(255), Number decimal(18,0)

## SysActionLogs  (rows in demo: 0)
Screens: Action Logs / Action Logs
Columns: ID int NOT NULL, CompanyID int, MenuID int, RecordID int, FieldID int, ActionID int, ReturnedWebResult nvarchar(-1), CreatedDate datetime, CreatedUser int

## SysSequenceMissing  (rows in demo: 0)
Screens: Sequence Missing / Sequence Missing
Columns: ID int NOT NULL, CompanyID int, SequenceID int, MissingMask varchar(50), PreviousDate datetime, Date datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int
Links: SequenceID -> SysSequences.ID

## Sys_ActionParameters  (rows in demo: 132, SetupTableFlag)
Screens: Action Parameters / 
Columns: ID int NOT NULL, CompanyID int, ActionID int, ParameterType varchar(50), Description nvarchar(500), ParameterName nvarchar(500), ParameterValue nvarchar(500), ParameterValueQuery varchar(-1)
Links: ActionID -> Sys_Actions.ID

## Sys_Actions  (rows in demo: 1905, SetupTableFlag)
Screens: Actions / الاجراءات
Columns: ID int NOT NULL, CompanyID int, Active bit, MenuID int, FieldID int, Seq int, Description nvarchar(-1), ConditionQuery varchar(-1), ActionType nvarchar(100), StoredProcedureName nvarchar(510), APIType varchar(50), UrlLink nvarchar(3000), ExternalAccountID int, MessageType varchar(255), Message nvarchar(-1), MessageLabelID nvarchar(-1), MessageQuery varchar(-1), MessageTitle nvarchar(-1), CalledMenuID int, LinkedQuery nvarchar(-1), PopupFlag bit, AutomaticPrinting bit, Note nvarchar(500), UrlLinkQuery varchar(1000)

## Sys_AppModuleFunctions  (rows in demo: 271, SetupTableFlag)
Screens: AppModule Functions / 
Columns: ID int NOT NULL, CompanyID int, ModuleID int NOT NULL, ObjectName varchar(250)

## Sys_AppModuleLinks  (rows in demo: 118, SetupTableFlag)
Screens: App Module Links / 
Columns: ID int NOT NULL, CompanyID int, ModuleID int, TableName varchar(250), FieldName varchar(250)

## Sys_AppModuleNotes  (rows in demo: 0, SetupTableFlag)
Screens: App Module Notes / 
Columns: ID int NOT NULL, CompanyID int, ModuleID int, Description nvarchar(3000), NoteSeq int
Links: ModuleID -> Sys_AppModules.ID

## Sys_AppModulePrefix  (rows in demo: 28, SetupTableFlag)
Screens: App Module Prefix / اختصارات انظمة التطبيق
Columns: ID int NOT NULL, CompanyID int, AppModuleID int, Prefix varchar(10), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Seq int
Links: AppModuleID -> Sys_AppModules.ID

## Sys_AppModuleProcedures  (rows in demo: 5020, SetupTableFlag)
Screens: App Module Procedures / 
Columns: ID int NOT NULL, CompanyID int, ModuleID int, ObjectName varchar(250)

## Sys_AppModuleTables  (rows in demo: 3270, SetupTableFlag)
Screens: App Module Tables / 
Columns: ID int NOT NULL, CompanyID int, ModuleID int, TableName varchar(250), TableSeq int, SetupTableFlag bit, MasterTableFlag bit, ResetIDflag bit, TransferSelect bit, TransferSeq int, DeleteDataFirst bit
Links: ModuleID -> Sys_AppModules.ID

## Sys_AppModuleViews  (rows in demo: 328, SetupTableFlag)
Screens: App Module Views / 
Columns: ID int NOT NULL, CompanyID int, ModuleID int, ObjectName varchar(250)

## Sys_AppModules  (rows in demo: 33, SetupTableFlag)
Screens: App Modules / انظمة التطبيق
Columns: ID int NOT NULL, CompanyID int, Seq int, Description nvarchar(500), LayerID varchar(3)

## Sys_AppParameters  (rows in demo: 1, SetupTableFlag)
Screens: App Parameters / متغيرات النظام
Columns: ID int NOT NULL, CompanyID int, BackupProcedure varchar(255), BackupPath varchar(255), LastBackupDate datetime, UserEmailQuery varchar(-1), ShowChat bit, MaxExportedRecords int, AllowWebDevelopment bit, TrioBaseDB varchar(50), AutoGeneratedUserID bit, UserCodeFormat varchar(255), TempPassword varchar(50), AppUrl varchar(255), DimensionMenuID int, LoginLogsMenuID int, AnnouncementMenuID int, PendingWorkflowMenuID int, BatchMenuID int, NotificationsMenuID int, APIMenuID int, APILogsMenuID int, MenuDrillDownMenuID int, MenuRulesMenuID int, FieldActionsMenuID int, FieldDrillDownMenuID int, CrossDocumentMenuID int, CrossWorkflowsMenuID int, MenuDetailsMenuID int, SLAMenuID int, WorkflowskMenuID int, HealthCheckMenuID int, LoginEmailSettingID int, CloseAllWhenChangeCompany bit

## Sys_Apps  (rows in demo: 10, SetupTableFlag)
Screens: Applications / التطبيقات
Columns: ID int NOT NULL, CompanyID int, AppName varchar(255)

## Sys_AttachmentCategories  (rows in demo: 7, SetupTableFlag)
Screens: Attachment Category / تصنيف الملحقات
Columns: ID int NOT NULL, CompanyID int, Description nvarchar(510), SaveInDB bit, SaveInSupportDB bit, DefaultLocation varchar(500), ExternalAccountID int, UrlLink varchar(-1)

## Sys_Batches  (rows in demo: 16, SetupTableFlag)
Screens: Batches / الدفعات
Columns: ID int NOT NULL, CompanyID int, LanguageID int, Active bit, LastRun datetime, ModuleID int, Description nvarchar(510), ConditionalQuery varchar(-1), PeriodValueQuery varchar(-1), PeriodValue int, PeriodType varchar(10), StoredProcedureName nvarchar(100), UrlLink varchar(-1), UrlLinkQuery varchar(1000), DataQuery varchar(-1), ReportID int, ReportFormat varchar(20), ReportFilter varchar(-1), NotificationMessage varchar(-1), UserType varchar(50), UserID int, UserQuery varchar(-1), UserName nvarchar(500), SendEmail bit, SenderName varchar(50), EmailFrom varchar(2500), EmailSubject varchar(250), EmailAddress varchar(-1), EmailMessage varchar(-1), EmailCC varchar(500), EmailBCC varchar(500), EmailSettingID int, EmailTemplateID int, SendSMS bit, MobileNumber varchar(255), MobileMessage varchar(255)
Links: ModuleID -> Sys_AppModules.ID

## Sys_CalendarSources  (rows in demo: 10, SetupTableFlag)
Screens: Calendar Sources / مصادر التقويم
Columns: ID int NOT NULL, CompanyID int, Active bit, Sequence int, Description nvarchar(510), MenuID int, DataQuery_All varchar(-1), DataQuery_Pending varchar(-1), DateFieldName varchar(255), SelectedFieldString varchar(-1), Color int, UserGroups varchar(250)

## Sys_CompanyBranches  (rows in demo: 0, SetupTableFlag)
Screens: Company Branches / فروع الشركة
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), MainBranch bit, Telephone varchar(30), CityID int, CountryID varchar(5), Mobile varchar(50), Address nvarchar(1000), Note nvarchar(1000), TimeZone varchar(200), Barcode varchar(100), MapUrl varchar(-1), AllowedDistanceVariance int, Image varbinary

## Sys_CompanyInfo  (rows in demo: 3, SetupTableFlag)
Screens: Companies / الشركات
Columns: ID int NOT NULL, CompanyID int, CompanyPrefix varchar(5), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), RegistrationCode varchar(50), LegalDescriptionEn nvarchar(500), LegalDescriptionAr nvarchar(500), TaxNumber varchar(50), VirtualCompany bit, ParentCompanies varchar(50), CurrencyID varchar(4), DateFormat varchar(250), TimeFormat int, TimeZone varchar(100), CompanyFacebookAccount nvarchar(500), CompanyInstagramAccount nvarchar(500), CompanyYoutubeAccount nvarchar(500), CompanyEmail nvarchar(500), CountryDialingCodes varchar(10), Telephone nvarchar(100), Mobile varchar(50), Fax nvarchar(100), WebSite nvarchar(500), Logo image, MapUrl varchar(-1), CountryID varchar(5), State nvarchar(100), CityID int, DistrictID int, Street nvarchar(500), PostCode nvarchar(100), UnitNo nvarchar(100), BuildingNo nvarchar(100), AdditionalNo nvarchar(100), ShortAddress nvarchar(100), Address nvarchar(500), DecimalCount int, ThousandSeparator varchar(1), MaxAttachSize int, AllowedFileExtensions varchar(500), smtpPort int, smtpHost varchar(250), smtpEnableSsl bit, SenderName nvarchar(500), smtpUserName nvarchar(500), smtpPassword varchar(250), SmsExternalAccountID int, SmsBaseUrl varchar(500), SupportEmail nvarchar(500), GeneralPath nvarchar(500), DashboardsPath nvarchar(500), ReportsPath nvarchar(500), ReportBackgroundImage image, MandatoryColor int, LabelStyleID varchar(30), LabelMandatoryStyleID varchar(30), HelpURL varchar(1000), LogisticTypeID varchar(30), Note nvarchar(1000)
Links: CurrencyID -> Currencies.ID

## Sys_CrossWorkflows  (rows in demo: 17, SetupTableFlag)
Screens: Cross Workflow / عبر سير العمل
Columns: ID int NOT NULL, Active bit, MenuID int, FieldID int, WorkflowStepID int, MenuSLAID int, Description nvarchar(510), ConditionQuery varchar(-1), NewWorkflowQuery varchar(-1), ConsiderNewID bit, NewWorkflowUserQuery varchar(-1)

## Sys_DevelopmentLogs  (rows in demo: 26)
Screens: Development Logs / سجلات التطوير
Columns: ID int NOT NULL, CompanyID int, Seq int, LogType varchar(20), Description nvarchar(510), Criticality varchar(20), MenuID int, FieldName varchar(255), Note nvarchar(1000), AssignedTo int, DueDate datetime, AttachmentFile varchar(-1), AttachmentName nvarchar(100), CompletedDate datetime, CompletionNote varchar(500), CreatedUser int, CreatedDate datetime, LastModifiedBy int, LastModifiedDate datetime, ChangedSource varchar(50), ChangedType varchar(50), FieldID int, OldData varchar(-1), NewData varchar(-1), UserLogID int

## Sys_EmailSettings  (rows in demo: 0)
Screens: Email Settings / إعدادات البريد الإلكتروني
Columns: ID int NOT NULL, CompanyID int, Active bit, Description nvarchar(510), UserID int, UserGroupID int, PositionID int, smtpHost varchar(255), smtpPort int, smtpUserName nvarchar(510), smtpPassword varchar(255), smtpEnableSsl bit, SenderName varchar(50), EmailFrom varchar(2500), EmailCC varchar(2500), EmailBCC varchar(2500), EmailSignature varchar(-1), PreAppLoginSetting bit

## Sys_EmailTemplates  (rows in demo: 12, SetupTableFlag)
Screens: Email Templates / قوالب البريد الإلكتروني
Columns: ID int NOT NULL, CompanyID int, Active bit, Description nvarchar(510), HtmlBody varchar(-1), AttachmentReportPath varchar(500)

## Sys_FieldActions  (rows in demo: 10277, SetupTableFlag)
Screens: Field Actions / 
Columns: ID int NOT NULL, CompanyID int, LayerID varchar(3), Active bit, Seq int, MenuID int, FieldID int, FieldName varchar(255), ConditionQuery varchar(-1), ActionType varchar(15), SetFieldName nvarchar(510), SetChildFieldName nvarchar(510), SetFieldValueQuery varchar(-1), ErrorMessage varchar(1500), ErrorLabelID varchar(250), StoredProcedureName nvarchar(100), ClearValueFlag bit
Links: FieldID -> Sys_Fields.ID

## Sys_FieldDataTypes  (rows in demo: 1111, SetupTableFlag)
Screens: Field Data Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, LayerID varchar(3), FieldDataTypeID varchar(50), FieldType varchar(50), FieldCaption varchar(255), PasswordMask char(1), Description nvarchar(510), ControlType varchar(50), ContainerName varchar(255), LabelID nvarchar(100), LanguageID int, FieldGroup varchar(50), BackColor varchar(255), Enabled bit, Visible bit, Mandatory bit, DisplayImage varbinary, DefaultValue varchar(-1), TimeField bit, Format varchar(20), Minimum float, Maximum float, SaveRecordFirst bit, PopupFlag bit, CloseFlag bit, OnClickMessageLabelID_ varchar(50), OnClickProcedure_ varchar(255), OnClickCalledMenu_ int, OnCompleteMessageLabelID_ varchar(50), LinkedMenuID int, ShowAllColumnInMain bit, AllowInsert bit, AllowUpdate bit, AllowDelete bit, AllowDuplicate bit, LinkedField varchar(50), LinkedCalledMenuField varchar(50), LinkedQuery varchar(500), ListQuery varchar(-1), LovListQuery varchar(-1), ListID varchar(255), FilterQuery varchar(-1), StyleID varchar(30), BackColorQuery varchar(250), RowLocation int, ColLocation int, ColumnSpan int, RowSpan int, ColumnWidth int, ShowInPrint bit, ParentFieldName nvarchar(100), SearchQuery varchar(500), FileType varchar(10), SaveInDB bit, FilePath varchar(250), FileNameField varchar(250), MultiValuesFlag bit, DataSourceFilterQuery varchar(255), OrderByQuery varchar(255)
Links: LabelID -> Sys_Labels.LabelID

## Sys_FieldDrillDown  (rows in demo: 124, SetupTableFlag)
Screens: Field Drill Down / 
Columns: ID int NOT NULL, CompanyID int, Active bit, MenuID int, FieldID int, Seq int, Description nvarchar(510), LabelID varchar(50), LinkedMenuID int, LinkedQuery varchar(500), ForDevelopers bit, MenuIDQuery varchar(500)
Links: FieldID -> Sys_Fields.ID

## Sys_FieldListValues  (rows in demo: 188008, SetupTableFlag)
Screens: Field List Values / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, FieldID int, FieldDataTypeID varchar(50), LanguageID int NOT NULL, ListValue varchar(255) NOT NULL
Links: FieldID -> Sys_Fields.ID; LanguageID -> Sys_Languages.ID

## Sys_Fields  (rows in demo: 66357, SetupTableFlag)
Screens: Fields / الحقول
Columns: ID int NOT NULL, CompanyID int, LayerID varchar(3), MenuID int, Seq int, FieldDataTypeID varchar(50), FieldType varchar(50), FieldName varchar(255), AliaseName nvarchar(100), FieldCaption varchar(255), PasswordMask char(1), ControlType varchar(50), ContainerName varchar(255), LabelID nvarchar(100), LanguageID int, FieldGroup varchar(50), ForDevelopers bit, BackColor int, BackColorQuery varchar(250), Enabled bit, Visible bit, Mandatory bit, DisplayImage varbinary, DefaultValue varchar(-1), TimeField bit, Format varchar(20), Minimum float, Maximum float, ObjectAction bit, ShowInPrint bit, SaveRecordFirst bit, PopupFlag bit, ShowInGrid bit, CloseFlag bit, OnClickMessageLabelID varchar(50), OnClickProcedure varchar(255), OnClickCalledMenu int, OnClickCalledMenuQuery varchar(-1), OnClickAction varchar(50), WebServiceUrl varchar(-1), OnCompleteMessageLabelID varchar(50), LinkedMenuID int, LinkedField varchar(50), LinkedCalledMenuField varchar(50), AllowInsert bit, AllowUpdate bit, AllowDelete bit, AllowInsertQuery varchar(2000), AllowUpdateQuery varchar(2000), AllowDeleteQuery varchar(2000), AllowDuplicate bit, ShowAllColumnInMain bit, LinkedQuery varchar(-1), ListQuery varchar(-1), ListID varchar(255), MultiValuesFlag bit, DataSourceFilterQuery varchar(-1), FilterQuery varchar(-1), OrderByQuery varchar(-1), LovListQuery varchar(-1), SearchQuery varchar(500), ParentFieldName nvarchar(100), StyleID varchar(30), RowLocation int, ColLocation int, ColumnSpan int, RowSpan int, ColumnWidth int, ShowInMobile bit, SaveHeaderFlag bit, FileType varchar(10), SaveInDB bit, FilePath varchar(250), FileNameField varchar(250), VisibleQuery varchar(-1), MandatoryQuery varchar(-1), EnabledQuery varchar(-1), Note nvarchar(-1), NewLineAfterActions bit, ShowInTile bit, ShowInTrail bit, ShowInBreadCrumbTree bit, FreezeColumn bit, AutomaticPrinting bit, UrlLink varchar(-1), SummaryType varchar(10), BarCodeField bit, FocusedField bit
Links: LabelID -> Sys_Labels.LabelID; MenuID -> Sys_Menus.ID; OnClickCalledMenu -> Sys_Menus.ID

## Sys_GlobalSearch  (rows in demo: 3, SetupTableFlag)
Screens: Global Search / بحث عام
Columns: ID int NOT NULL, CompanyID int, Active bit, Sequence int, Description nvarchar(510), TableName nvarchar(510), MenuID int, FilterQuery varchar(-1), SelectedFieldString varchar(-1), RecordCounts int, AlertNote varchar(-1)

## Sys_LabelDetails  (rows in demo: 128121, SetupTableFlag)
Screens: Label Details / 
Columns: ID int NOT NULL, CompanyID int, LabelID nvarchar(100) NOT NULL, LanguageID int, Caption nvarchar(510), ToolTip nvarchar(510), ToolTiplUrl nvarchar(1000)
Links: LabelID -> Sys_Labels.LabelID; LanguageID -> Sys_Languages.ID

## Sys_Labels  (rows in demo: 19977, SetupTableFlag)
Screens: Labels / تسميات
Columns: ID int NOT NULL, LabelID nvarchar(100) NOT NULL, CompanyID int, Note nvarchar(3000), SystemFlag bit, ErrorFlag bit, Apps varchar(500)

## Sys_Languages  (rows in demo: 11, SetupTableFlag)
Screens: Languages / اللغات
Columns: ID int NOT NULL, CompanyID int, Description nvarchar(510), RightToLeft bit, FieldSuffix varchar(10), LanguageImage image

## Sys_MenuCrossDocuments  (rows in demo: 34, SetupTableFlag)
Screens: Menu Cross Documents / وثائق متقاطعه للقوائم
Columns: ID int NOT NULL, CompanyID int, Active bit, Description nvarchar(100), Seq int, MenuID int, LinkedField varchar(50), LinkedMenuID int, LinkedCalledMenuField varchar(50), ShowAttachments bit, ShowNotes bit, ShowComments bit, LinkedQuery varchar(-1), AutoCall bit

## Sys_MenuDetails  (rows in demo: 469, SetupTableFlag)
Screens: Menu Details / تفاصيل الشاشة
Columns: ID int NOT NULL, CompanyID int, Active bit, MenuID int, Description nvarchar(510), LanguageID int, MenuPath varchar(500), MenuPathQuery varchar(-1)

## Sys_MenuDrillDown  (rows in demo: 1749, SetupTableFlag)
Screens: Menu Drill Down / القوائم المنسدلة للقوائم
Columns: ID int NOT NULL, CompanyID int, Active bit, MenuID int, Seq int, Description nvarchar(510), LabelID varchar(50), LinkedMenuID int, LinkedQuery varchar(500), ForDevelopers bit, MenuIDQuery varchar(500), AddConditionQuery varchar(-1), ShowInsert bit, SummaryQuery varchar(-1), SpecialFlag varchar(255)
Links: MenuID -> Sys_Menus.ID

## Sys_MenuNotifications  (rows in demo: 90, SetupTableFlag)
Screens: Menu Notifications / تنبيهات القوائم
Columns: ID int NOT NULL, CompanyID int, Active bit, Seq int, MenuID int, FieldID int, WorkflowStepID int, MenuSLAID int, Description nvarchar(510), ConditionQuery varchar(-1), DataQuery varchar(-1), UserType varchar(50), UserQuery varchar(-1), UserID int, UserName nvarchar(1000), ReportID int, ReportFormat varchar(20), ReportFilter varchar(-1), UrlLink varchar(500), UrlLinkQuery varchar(1000), ShowInSystem bit, SendEmail bit, EmailSubject varchar(255), EmailAddress varchar(500), EmailMessage varchar(1500), SendFromUserMail bit, ShowEmailPopup bit, EmailFrom varchar(500), EmailCC varchar(500), EmailBCC varchar(500), EmailSettingID int, EmailTemplateID int, SendSMS bit, MobileNumber varchar(500), MobileMessage varchar(255), SenderName varchar(50), WebServiceUrl varchar(-1)

## Sys_MenuProcess  (rows in demo: 12, SetupTableFlag)
Screens: Menu Process / عمليات القائمة
Columns: ID int NOT NULL, CompanyID int, MenuID int, Description nvarchar(500), LinkedMenuID int, NextStepID int, Location varchar(50), RowLocation int, ColLocation int

## Sys_MenuRules  (rows in demo: 4748, SetupTableFlag)
Screens: Menu Rules / تعليمات القوائم
Columns: ID int NOT NULL, CompanyID int, MenuID int NOT NULL, LayerID varchar(3), Active bit, Seq int, Description nvarchar(500), ConditionQuery varchar(-1), ActionType varchar(50), FieldName varchar(50), ErrorMessage varchar(1500), ErrorLabelID varchar(250), WithAttachmentFlag bit, WithNoteFlag bit, Note nvarchar(3000)
Links: MenuID -> Sys_Menus.ID

## Sys_MenuSLA  (rows in demo: 8, SetupTableFlag)
Screens: Menu SLA / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, WorkflowStepID int, Active bit, Description nvarchar(510), ConditionQuery varchar(-1), PeriodValue int, PeriodValueQuery varchar(-1), PeriodType varchar(10), WorkflowAction varchar(20), ActionQuery varchar(-1), StoredProcedureName nvarchar(100), WebServiceUrl varchar(-1), UserID int, UserIdQuery varchar(-1)
Links: MenuID -> Sys_Menus.ID

## Sys_MenuTasks  (rows in demo: 15, SetupTableFlag)
Screens: Menu Tasks / 
Columns: ID int NOT NULL, CompanyID int, Active bit, Description nvarchar(510), LabelID varchar(50), MenuID int, CountQuery varchar(-1), FilterQuery varchar(500), Icon varbinary, UserGroups varchar(250)

## Sys_MenuVersions  (rows in demo: 118, SetupTableFlag)
Screens: Sys_MenuVersions / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, MenuName varchar(250), MenuDataSet varchar(-1), Note varchar(500), CreatedDate datetime, CreatedUser int

## Sys_MenuWorkflowSteps  (rows in demo: 519, SetupTableFlag)
Screens: Menu Workflow Steps / 
Columns: ID int NOT NULL, CompanyID int, MenuWorkflowID int NOT NULL, Sequence int, Active bit, StepType varchar(20), Description nvarchar(510), AssignedToType varchar(20), UserID varchar(250), UserName nvarchar(1000), UserIdQuery varchar(-1), UserNameQuery nvarchar(3000), PassedFieldName nvarchar(510), ConditionQuery varchar(-1), StoredProcedureName nvarchar(100), ActionQuery varchar(-1), AllowReject bit, AllowPass bit, AllowReturn bit, ReturnType varchar(20), OnReturnedProcedure varchar(255), AllowRecall bit, TrueNextStepID int, FalseNextStepID int, FinalActionStep bit, EditableFields varchar(-1), EditableFieldDetails varchar(-1), WaitAnotherWorkflow bit, NewWorkflowQuery varchar(-1), ConsiderNewID bit, NewWorkflowUserQuery varchar(-1), ReleaseWorkflowQuery varchar(-1), Location varchar(50), RowLocation int, ColLocation int, Note nvarchar(3000), CreatedUser int, CreatedDate datetime, EnableNote bit, EnableAttachment bit
Links: MenuWorkflowID -> Sys_MenuWorkflows.ID

## Sys_MenuWorkflows  (rows in demo: 202, SetupTableFlag)
Screens: Workflows / سير العمل
Columns: ID int NOT NULL, CompanyID int, Active bit, MenuID int NOT NULL, Description nvarchar(510), StartConditionQuery varchar(-1), Note text, Companies varchar(100)
Links: MenuID -> Sys_Menus.ID

## Sys_Menus  (rows in demo: 4871, SetupTableFlag)
Screens: Menus / القوائم
Columns: ID int NOT NULL, CompanyID int, LayerID varchar(3), SelectFlag bit, MenuType varchar(15), ParentMenuID int, MenuName nvarchar(510), Seq int, MenuCode varchar(50), MainTableName nvarchar(510), FilterQuery varchar(-1), OpenAsDialog bit, UnderDevelopment bit, CompanyBased bit, BigDataFlag bit, TempTableName nvarchar(510), ExcelNote varchar(1500), ViewName nvarchar(510), ApplyDimensions bit, AutoSaveOnTabChange bit, LinkedMenuID int, LabelID nvarchar(100), Icon varbinary, MenuPath varchar(500), MenuPathQuery varchar(-1), DefaultPageSize int, ColorQuery varchar(-1), ParameterFlag bit, ExternalWebUrl varchar(1000), PrerequisiteMenuID int, SelectQuery varchar(-1), ReportFilterQuery varchar(-1), OrderByQuery varchar(-1), SeqFieldName varchar(50), ApplyCostCenters bit, BarCodeField varchar(50), ShowFilters bit, AutoSaveGridRecord bit, OnOpenProcedure varchar(250), onSaveProcedure varchar(255), onDeleteProcedure varchar(255), AutoRefreshPeriod int, ShowAllColumnInMain bit, AllowInsert bit, AllowUpdate bit, AllowDelete bit, AllowUpdateID bit, AllowComments bit, AllowDuplicate bit, AllowMultipleSelect bit, AllowedExportFormat varchar(255), MaximumSQLTimeOut int, ActivateLog bit, ApplyWorkflow bit, OnFirstApproveProcedure varchar(255), OnApproveProcedure varchar(255), OnFinalApproveProcedure varchar(255), ApplyWfActionDate bit, ApplyWfActionValue bit, OnApproveActionQuery varchar(-1), ShowWfColumns bit, CloseOnApproval bit, CreatedUserLock bit, OnRejectProcedure varchar(255), RejectAnotherWfQuery varchar(-1), OnReturnProcedure varchar(255), OnReturnToBeginProcedure varchar(250), AllowRevoke bit, OnRevokeProcedure varchar(255), RevokeUserQuery varchar(500), AllowSwap bit, OnSwapProcedure varchar(250), SwapUserQuery varchar(-1), SwapToUserQuery varchar(-1), AllowReverse bit, OnReverseProcedure varchar(50), ReverseUserQuery varchar(-1), TileFieldName varchar(50), AllowTileDrag bit, TileProcedureName varchar(50), TreeMenu bit, TreeID varchar(255), TreeParentID varchar(255), TreeEnableDrag bit, TreeMaxLevel int, TreeProcedure varchar(255), TreeFields varchar(500), CalendarFieldID varchar(50), CalendarFieldDescription nvarchar(100), CalendarFieldStart varchar(50), CalendarFieldEnd varchar(50), CalendarAllowEdit bit, CalendarListField varchar(50), CalendarColorField varchar(50), HelpStream varbinary, HelpURL varchar(1000), LayoutStream varchar(-1), WizardMenu bit, OnOpenRecordProcedure varchar(50), MenuNote varchar(-1), MenuRecordNote varchar(-1), Tags varchar(-1), OnApprovalCalledMenuQuery varchar(-1), GanttFlag bit, GanttTitleField varchar(250), GanttFields varchar(-1), GanttStartDate varchar(250), GanttEndDate varchar(250), GanttDependentField varchar(250), DefaultViewType varchar(50), AllowedFileExtensions varchar(500), AllowEditThroughExcel bit, FreezeFirstRecord bit
Links: LabelID -> Sys_Labels.LabelID

## Sys_NoteTypes  (rows in demo: 4, SetupTableFlag)
Screens: Note Types / أنواع المذكرة
Columns: ID int NOT NULL, CompanyID int, Active bit, Description nvarchar(510)

## Sys_ObjectSearch  (rows in demo: 2210, SetupTableFlag)
Screens: Object Search / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, SearchName nvarchar(500), CreatedBy varchar(50), CreatedDate datetime, PrivateFlag bit, DefaultFlag bit

## Sys_ObjectSearchDetails  (rows in demo: 4041, SetupTableFlag)
Screens: Object Search Details / 
Columns: ID int NOT NULL, CompanyID int, SearchID int, Seq int, MenuID int, SelectFlag bit, AndOr varchar(10), FieldID int, FieldType varchar(50), FieldName varchar(255), AliaseName nvarchar(100), Operater varchar(50), FilterValue varchar(500)
Links: SearchID -> Sys_ObjectSearch.ID

## Sys_ReportFilters  (rows in demo: 58, SetupTableFlag)
Screens: Report Filters / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, SelectFlag bit, AndOr varchar(10), FieldName varchar(50), FieldType varchar(10), Operater varchar(10), FilterValue varchar(500)

## Sys_TableGroupColumns  (rows in demo: 7, SetupTableFlag)
Screens: Table Group Columns / 
Columns: ID int NOT NULL, CompanyID int, TableGroupID int, TableGroupDetailID int, ColumnName varchar(250), MappedColumnName varchar(250), ValidatedColumn bit

## Sys_TableGroupDetails  (rows in demo: 2, SetupTableFlag)
Screens: Table Group Details / 
Columns: ID int NOT NULL, CompanyID int, TableGroupID int, TableName nvarchar(500), MappedTableName nvarchar(500)

## Sys_TableGroups  (rows in demo: 2, SetupTableFlag)
Screens: Table Groups / محموعات الجداول
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500)

## Sys_TableIntegrations  (rows in demo: 1, SetupTableFlag)
Screens: Table Integrations / تكامل الجداول
Columns: ID int NOT NULL, CompanyID int, Active bit, Description nvarchar(510), TableGroupID int, SourceBranchID int, DestinationBranchID int, RunAtBranchID int, EveryPeriod int, PeriodType varchar(10), BothWayIntegration bit, LastRun datetime

## Sys_TableViews  (rows in demo: 257, SetupTableFlag)
Screens: Table Views / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, PrivateFlag bit, LayoutName nvarchar(510), GridLayout varchar(-1), PivotLayout varchar(-1), TreeLayout varchar(-1), WebGridLayout varchar(-1), WebPivotLayout varchar(-1), WebTreeLayout varchar(-1), WebChartLayout varchar(-1), CreatedBy int, CreatedDate datetime
Links: MenuID -> Sys_Menus.ID

## Sys_WebStyles  (rows in demo: 7, SetupTableFlag)
Screens: Web Style / أسلوب الويب
Columns: ID varchar(30) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Style varchar(-1)

## Procedures
API_CreateCustomer
DevImportServiceSchedules_FinalApprove
DevImportServiceSchedules_ImportXLS
DevImportSubacriptions_FinalApprove
DevImportUsers_FinalApprove
DevImport_Clear
DevImport_Reject
DevTestWFTrans_Create
DevTestWF_Approve
DevTestWF_Check
DevTestWF_Create
DevTestWF_FinalApprove
DevTestWF_Reject
DevTestWF_Return
DevTestWF_Return_begin
DevTestWF_Revesre
