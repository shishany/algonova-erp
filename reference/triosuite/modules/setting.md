# Triosuite module: Setting

Tables: 79 · procedures: 312

## DevCompanyWizard  (rows in demo: 0)
Screens: Company Wizard / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), RegistrationCode varchar(100), TaxNumber varchar(50), CompanyPrefix varchar(5), CurrencyID varchar(4), DateFormat varchar(255), TimeFormat int, Logo image, WebSite nvarchar(500), CompanyEmail nvarchar(500), Telephone nvarchar(100), Fax nvarchar(100), CountryID varchar(5), Address nvarchar(1000), TimeZone varchar(100), DecimalCount int, ThousandSeparator varchar(1)

## DevImportProductPrices  (rows in demo: 0)
Screens: Dev Import Product Price / 
Columns: ID int NOT NULL, CompanyID int, ImportID int, ProductTemplateID int, ProductID int, InvDimensionID int, SiteID int, StoreID int, CustGroupID int, CustID int, PeriodTypeID varchar(50), PackageTypeID varchar(50), StartDate datetime, EndDate datetime, MinimumQty decimal(18,6), SalesPrice decimal(18,6), PromotedSalesPrice decimal(18,6), DiscountPercentage decimal(18,6), Offer bit

## DevTestWfTrans  (rows in demo: 0)
Screens: Dev Test Wf Trans / 
Columns: ID int NOT NULL, CompanyID int, DevTestID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SelectFlag bit

## SysAPILogs  (rows in demo: 0)
Screens: API Logs / 
Columns: ID int NOT NULL, CompanyID int, APIID int, UserID int, IPaddress nvarchar(510), ApiParameters varchar(-1), StoredProcedureName varchar(50), StoredProcedureResult nvarchar(-1), ReturnedDataQuery varchar(-1), ReturnedReportPathQuery nvarchar(-1), CreatedDate datetime

## SysAPIParameters  (rows in demo: 0)
Screens: API Parameters / 
Columns: ID int NOT NULL, CompanyID int, APIID int, ParameterType varchar(50), Description nvarchar(510), ParameterName nvarchar(510), ParameterValue varchar(255), ParameterValueQuery varchar(-1)
Links: APIID -> SysAPIs.ID

## SysAPIUsers  (rows in demo: 444, SetupTableFlag)
Screens: API Users / 
Columns: ID int NOT NULL, CompanyID int, Active bit, APIID int, UserID int, SecurityCode varchar(255), RequireSSL bit, AllowedIPaddress varchar(-1), DelayPeriodInMinutes int, LastCalledDate datetime

## SysAPIs  (rows in demo: 435, SetupTableFlag)
Screens: APIs / 
Columns: ID int NOT NULL, CompanyID int, Active bit, ProtectedFromPublicSeen bit, ProjectID int, AppID int, ApiName nvarchar(510), Description nvarchar(510), AppModuleID int, APIType varchar(50), ApiParameters varchar(-1), ReturnedDataQuery varchar(-1), StoredProcedureName varchar(50), ReturnedReportPathQuery nvarchar(-1), Note nvarchar(1000), CreatedUser int, CreatedDate datetime

## SysAttachments  (rows in demo: 0)
Screens: Attachments / الملحقات
Columns: ID int NOT NULL, MenuID int, RecordID varchar(250), CategoryID int, Description varchar(255), FileName varchar(500), FilePath varchar(255), AttachmentFile varbinary, UrlLink varchar(-1), CreatedBy int, CreatedDate datetime, SupportID int, Password varchar(255), ApplicationID int, DeletedFlag bit, DeletedDate datetime

## SysAuthenticationCodes  (rows in demo: 0, SetupTableFlag)
Screens: Authentication Codes / 
Columns: ID int NOT NULL, CompanyID int, AuthenticationTypeID int, RequesterUserID int, AuthenticationCode varchar(30), ExpiryMinutes decimal(18,6), ExpiryDate datetime, CreatedUser int, CreatedDate datetime

## SysAuthenticationTypes  (rows in demo: 0, SetupTableFlag)
Screens: Authentication Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Prefix varchar(30), ExpiryMinutes decimal(18,6), CreatedUser int, CreatedDate datetime

## SysBatchTrans  (rows in demo: 0)
Screens: Batch Trans / 
Columns: ID int NOT NULL, CompanyID int, BatchID int NOT NULL, Description nvarchar(510), ConditionalQuery varchar(-1), StoredProcedureName nvarchar(100), UrlLink varchar(-1), DataQuery varchar(-1), ReportID varchar(50), ReportFilter varchar(-1), ReportFormat varchar(20), ReportStream varbinary, NotificationMessage varchar(1500), UserType varchar(50), UserID int, UserQuery varchar(-1), UserName nvarchar(500), SendEmail bit, EmailSettingID int, EmailTemplateID int, EmailSubject varchar(255), EmailAddress varchar(-1), EmailMessage varchar(-1), SendSMS bit, MobileNumber varchar(255), MobileMessage varchar(255), CreatedDate datetime, CompletionDate datetime, ErrorNotes varchar(-1), LogNotes varchar(-1)
Links: BatchID -> Sys_Batches.ID

## SysBatchTransUsers  (rows in demo: 0)
Screens: Batch Trans Users / 
Columns: ID int NOT NULL, CompanyID int, BatchID int NOT NULL, BatchTransID int NOT NULL, UserType varchar(50), UserID int, UserName nvarchar(500), WebServiceUrl varchar(-1), ReportFormat varchar(20), ReportFilter varchar(-1), ReportStream varbinary, NotificationMessage varchar(-1), SendEmail bit, EmailSubject varchar(255), EmailAddress varchar(-1), EmailMessage varchar(-1), SendSMS bit, MobileNumber varchar(500), MobileMessage varchar(-1), Archived bit, CreatedDate datetime, ErrorNotes varchar(-1), SendToType varchar(50), SendTo varchar(50)
Links: BatchTransID -> SysBatchTrans.ID

## SysChangeWF  (rows in demo: 0)
Screens: Change Wf User / تغيير سير عمل المستخدم
Columns: ID int NOT NULL, CompanyID int, FromUserID int, ToUserID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime

## SysChangeWfDetails  (rows in demo: 0)
Screens: Sys Change Wf Details / 
Columns: ID int NOT NULL, CompanyID int, ChangeWfID int, WorkflowTransID int, OldUserID varchar(500)

## SysChatChannelMembers  (rows in demo: 0)
Screens: Chat Channel Members / اعضاء قناة المحادثة
Columns: ID int NOT NULL, CompanyID int, ChannelID int, MemberUserID int, OwnerMember bit, UnfollowDate datetime, MuteDate datetime, IsDeleted bit, CreatedDate datetime, SeenDate datetime

## SysChatChannelMessages  (rows in demo: 0)
Screens: Chat Channel Messages / رسائل قنوات المحادثة
Columns: ID int NOT NULL, CompanyID int, ChannelID int, PostMessage varchar(-1), CreatedUser int, CreatedDate datetime

## SysChatChannels  (rows in demo: 0)
Screens: Chat Channels / قنوات المحادثة
Columns: ID int NOT NULL, CompanyID int, ChannelName nvarchar(200), ChannelDescription nvarchar(-1), GroupChannel bit, DeletedFlag bit, CreatedUser int, CreatedDate datetime

## SysDashboardTemplateDetails  (rows in demo: 67, SetupTableFlag)
Screens: Dashboard Template Details / تفاصيل نماذج اللوحات
Columns: ID int NOT NULL, CompanyID int, TemplateID int, DashboardID int, DashboardPosition varchar(100), DashboardSize varchar(100)
Links: TemplateID -> SysDashboardTemplates.ID

## SysDashboardTemplates  (rows in demo: 29, SetupTableFlag)
Screens: Dashboard Templates / نماذج اللوحات
Columns: ID int NOT NULL, CompanyID int, Description nvarchar(510), AssignedToUserGroups varchar(255), AssignedToUsers varchar(255), AssignedToOrgs varchar(255), AssignedJobRoles varchar(255), CanUpdate bit, Note varchar(-1), CreatedUser int, CreatedDate datetime

## SysDashboardUsers  (rows in demo: 0, MasterTableFlag)
Screens: Dashboard Users / مستخدمي اللوحات
Columns: ID int NOT NULL, CompanyID int, UserID int, DashboardID int, DashboardPosition varchar(100), DashboardSize varchar(100)

## SysDashboards  (rows in demo: 84, SetupTableFlag)
Screens: Dashboard / اللوحة
Columns: ID int NOT NULL, CompanyID int, Active bit, Description nvarchar(510), AppModuleID int, ParentDashboardID int, LabelID varchar(50), Icon varbinary, DashboardType varchar(50), ChartLayout varchar(-1), ValueFields varchar(-1), ZValueFields varchar(-1), GroupByFields varchar(-1), DataQuery varchar(-1), StoredProcedureName varchar(50), LinkedMenuID int, MenuIDQuery varchar(500), FilterQuery varchar(-1), UserGroups varchar(250), ShowPeriodRanges bit, PeriodRangeID varchar(50), ShowInsert bit, ForDevelopers bit, Note nvarchar(500), CreatedUser int, CreatedDate datetime

## SysEmails  (rows in demo: 0, MasterTableFlag)
Screens: Emails / البريد الالكتروني
Columns: ID int NOT NULL, CompanyID int, EmailSettingID int, FolderName varchar(50), MailDate datetime, EmailUID varchar(500), EmailFrom varchar(500), EmailTo varchar(2500), EmailCC varchar(2500), EmailBCC varchar(500), EmailSubject varchar(500), EmailTextBody varchar(-1), EmailHtmlBody varbinary, CreatedDate datetime, CreatedNote varbinary

## SysExternalAccountParameters  (rows in demo: 13, SetupTableFlag)
Screens: External Account Parameters / 
Columns: ID int NOT NULL, CompanyID int, ExternalAccountID int, ParameterName nvarchar(510), ParameterValue varchar(255), ParameterValueQuery varchar(-1)
Links: ExternalAccountID -> SysExternalAccounts.ID

## SysExternalAccounts  (rows in demo: 13, SetupTableFlag)
Screens: External Accounts / حسابات خارجية
Columns: ID int NOT NULL, CompanyID int, Active bit, AccountName nvarchar(500), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), SocialChannel bit

## SysIndicatorDetails  (rows in demo: 64, SetupTableFlag)
Screens: Indicator Details / 
Columns: ID int NOT NULL, CompanyID int, IndicatorID int, FromValue float, ToValue float, IndicatorImage varbinary, Note nvarchar(1000)
Links: IndicatorID -> SysIndicators.ID

## SysIndicators  (rows in demo: 27, SetupTableFlag)
Screens: Indicator / مؤشر
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## SysIntegrationTrans  (rows in demo: 0)
Screens: Integration Trans / 
Columns: ID int NOT NULL, CompanyID int, TableIntegrationID int, Description nvarchar(510), TableGroupID int, SourceBranchID int, DestinationBranchID int, RunAtBranchID int, CreatedDate datetime, CompletionDate datetime, ErrorNotes varchar(-1)

## SysIntegrationTransDetails  (rows in demo: 0, SetupTableFlag)
Screens: Integration Trans Details / 
Columns: ID int NOT NULL, CompanyID int, TableIntegrationID int, IntegrationTransID int, TableName varchar(255), MappedTableName varchar(255), Description nvarchar(510), RecordCounts int, CreatedDate datetime, CompletionDate datetime, ErrorNotes varchar(-1)

## SysLogTable  (rows in demo: 65)
Screens: Table Logs / سجلات الجداول
Columns: ID int NOT NULL, CompanyID int, UserLogID int, LogType varchar(20), TableName varchar(50), MenuID int, FieldName varchar(255), RecordID varchar(50), OldData varchar(-1), NewData varchar(-1), CreatedUser int, CreatedDate datetime, FieldID int

## SysLookUpDetails  (rows in demo: 3060, SetupTableFlag)
Screens: LookUp Details / تفاصيل ارتباط الشاشات
Columns: ID int NOT NULL, CompanyID int, LookUpID varchar(50) NOT NULL, Seq int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(1000)
Links: LookUpID -> SysLookUps.ID

## SysLookUps  (rows in demo: 32, SetupTableFlag)
Screens: Lookups / ارتباط الشاشات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), LayerID varchar(4)

## SysMenuCommentLikes  (rows in demo: 0)
Screens: Menu Comment Likes / قائمة إعجابات التعليق; Menu Comment Likes / 
Columns: ID int NOT NULL, CompanyID int NOT NULL, CommentID int NOT NULL, LikeFlag bit, DislikeFlag bit, CreatedUser int, CreatedDate datetime

## SysMenuComments  (rows in demo: 0)
Screens: Menu Comments / قائمة التعليقات
Columns: ID int NOT NULL, CompanyID int, Description nvarchar(2000), Sequence int, MenuID int, RecordID varchar(500), ParentCommentID int, DeletedFlag bit, CreatedUser int, CreatedDate datetime, ModifiedDate datetime, DeletedDate datetime

## SysMenuNotificationTrans  (rows in demo: 0)
Screens: Menu Notification Trans / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, RecordID varchar(250), FieldID int, MenuNotificationID int, SourceType varchar(50), SourceID int, SeenFlag bit, SeenDate datetime, ShowInSystem bit, Description nvarchar(1000), ConditionQuery varchar(-1), UserType varchar(50), UserID int, UserQuery varchar(-1), UserName nvarchar(1000), ReportID int, ReportFormat varchar(20), ReportFilter varchar(-1), UrlLink varchar(500), UrlLinkQuery varchar(1000), SendEmail bit, EmailSubject varchar(255), EmailMessage varchar(1500), EmailAddress varchar(500), SenderName varchar(50), EmailFrom varchar(2500), EmailCC varchar(2500), EmailBCC varchar(500), SendSMS bit, MobileNumber varchar(500), MobileMessage varchar(255), CreatedDate datetime, CreatedUser int, SendToType varchar(50), SendTo varchar(50), WebServiceUrl varchar(-1)

## SysMenuUserComments  (rows in demo: 0)
Screens: Menu User Comments / قائمة تعليقات المستخدم
Columns: ID int NOT NULL, CompanyID int, MenuID int, RecordID varchar(255), UserID int, UnFollow bit, UnfollowDate datetime, CreatedDate datetime, CreatedUser int, LastCommentDate datetime, LastComment varchar(255), LastViewDate datetime

## SysNotes  (rows in demo: 0)
Screens: Notes / ملاحظات
Columns: ID int NOT NULL, CompanyID int, MenuID int, RecordID varchar(250), Description nvarchar(3000), CreatedBy int, CreatedDate datetime, PrivateFlag bit, ReminderDate datetime, Completed bit, CompletedDate datetime, NoteTypeID varchar(1000), AssignedToUsers varchar(250), AssignedToUserGroups varchar(250), DeletedFlag bit, DeletedDate datetime
Links: MenuID -> Sys_Menus.ID

## SysNotificationIdentities  (rows in demo: 274, SetupTableFlag)
Screens: SysNotificationIdentities / 
Columns: ID int NOT NULL, UserID int, NotificationToken varchar(1000), AppSource varchar(20), DeviceInfo varchar(-1), IPAddress varchar(20), CreatedDate datetime, DeactivatedDate datetime

## SysOtpLogs  (rows in demo: 0)
Screens: OTP Logs / 
Columns: ID int NOT NULL, CompanyID int, LogStatusID varchar(50), ReferenceTableName varchar(-1), ReferenceRecordID int, ReferenceUserType varchar(50), ReferenceUserName varchar(50), ReferenceUserID int, LogDate datetime, ReferenceUserMobile varchar(50), SentSMSCode varchar(30), ReferenceUserEmail varchar(50), SentEmailCode varchar(30), ReferenceCreatedUserID int, ReferenceCreatedUserName varchar(50)

## SysPeriodTypes  (rows in demo: 6, SetupTableFlag)
Screens: Period Types / أنواع الفترة
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SysPostingTypes  (rows in demo: 5, SetupTableFlag)
Screens: Posting Types / نوع الترحيل
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SysSequenceCompanies  (rows in demo: 573, SetupTableFlag)
Screens: Sequence Companies / 
Columns: ID int NOT NULL, CompanyID int, SequenceID int, NextSequence int, LastMask varchar(50), LastDate datetime, LastReferenceTableName varchar(250), LastReferenceTableRecordID int, LastNote nvarchar(500)
Links: SequenceID -> SysSequences.ID

## SysSequenceLogs  (rows in demo: 38973, SetupTableFlag)
Screens: Sequence Logs / سجلات التسلسل
Columns: ID int NOT NULL, CompanyID int, SequenceID int, PreviousSequence int, CurrentSequence int, NextSequence int, PreviousMask varchar(50), CurrentMask varchar(50), ErrorMessage varchar(250), CompanyFlag bit, Date datetime
Links: SequenceID -> SysSequences.ID

## SysSequences  (rows in demo: 417, SetupTableFlag)
Screens: Sequences / التسلسلات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ModuleID int, Prefix varchar(10), NumberLength int, CompanyBased bit, CompanyFlag bit, CompanySeparator varchar(1), YearFlag bit, YearSeparator varchar(1), MonthFlag bit, MonthSeparator varchar(1), NextsSeqType varchar(10), NextSequence int, DateControl bit, LastMask varchar(50), LastDate datetime, LastReferenceTableName varchar(250), LastReferenceTableRecordID int, LastNote nvarchar(500)

## SysSequencesMonth  (rows in demo: 6876)
Screens: Sequences Month / 
Columns: ID int NOT NULL, CompanyID int, SequenceID int, SequenceYearID int, Year int, Month int, Prefix varchar(10), NumberLength int, CompanyFlag bit, CompanySeparator varchar(1), YearFlag bit, YearSeparator varchar(1), MonthFlag bit, MonthSeparator varchar(1), NextSequence int, LastMask varchar(50), LastDate datetime, LastReferenceTableName varchar(250), LastReferenceTableRecordID int, LastNote nvarchar(500)
Links: SequenceYearID -> SysSequencesYear.ID

## SysSequencesYear  (rows in demo: 573)
Screens: Sequences Year / 
Columns: ID int NOT NULL, CompanyID int, SequenceID int, Year int, Prefix varchar(10), NumberLength int, CompanyFlag bit, CompanySeparator varchar(1), YearFlag bit, YearSeparator varchar(1), MonthFlag bit, MonthSeparator varchar(1), NextSequence int, LastMask varchar(50), LastDate datetime, LastReferenceTableName varchar(250), LastReferenceTableRecordID int, LastNote nvarchar(500)
Links: SequenceID -> SysSequences.ID

## SysTableRecordCountsLog  (rows in demo: 0)
Screens: Table Record Counts Log / عدد سجلات الجدول
Columns: ID int NOT NULL, CompanyID int NOT NULL, TableName varchar(100), RecordCounts int, CreatedDate datetime

## SysToDo  (rows in demo: 0)
Screens: To Do / 
Columns: ID int NOT NULL, CompanyID int, UserID int, Completed bit, Description nvarchar(510), Notes varchar(1500), DueDate datetime, CreatedDate datetime, CompletedDate datetime

## SysUsedRecords  (rows in demo: 193)
Screens: Used Records / السجلات المستخدمة
Columns: ID int NOT NULL, CompanyID int, MenuID int, TableName varchar(250), RecordID varchar(250), UserID int, OpenedDateTime datetime, ClosedDateTime datetime, KilledBy int, UserLogID int, ApplicationSource varchar(50)

## SysUser  (rows in demo: 6, SetupTableFlag)
Screens: Users / المستخدمين
Columns: ID int NOT NULL, CompanyID int, UserCode varchar(255), UserName varchar(255), Active bit, UserType varchar(255), UserGroupID int, TempPassword varchar(50), FullInquiriesFlag bit, SettingAdminFlag bit, FullAdminFlag bit, DeveloperFlag bit, LanguageID int, Email varchar(255), Mobile varchar(30), Address nvarchar(-1), ShowCloseMessage bit, DoubleClick varchar(50), UserImage varbinary, SelfRegistered bit, CreatedSource varchar(50), LocalIPaddress varchar(50), GlobalIPaddress varchar(50), MachineName varchar(100), MobileSN varchar(100), StartDate datetime, EndDate datetime, StartTime datetime, EndTime datetime, MobileAccess bit, AllowChangeSetting bit, FontSize int, GridFontSize int, SecondAuthByEmail bit, SentEmailDate datetime, SentEmailCode varchar(50), UserTimeZone varchar(100), EmailSignature varchar(-1), CreatedDate datetime, CreatedUser int, Note text

## SysUserAssociates  (rows in demo: 0, MasterTableFlag)
Screens: User Associates / شركاء المستخدمين
Columns: ID int NOT NULL, CompanyID int, UserID int, AssociateUserID int, FromDate datetime, ToDate datetime, Note nvarchar(3000), Active bit

## SysUserAssociatesMenus  (rows in demo: 0, MasterTableFlag)
Screens: User Associates Menus / القوائم المرتبطة بمستخدم
Columns: ID int NOT NULL, CompanyID int, AssociateID int, UserID int, AssociateUserID int, MenuID int, Note nvarchar(3000)
Links: MenuID -> Sys_Menus.ID; AssociateID -> SysUserAssociates.ID

## SysUserCompanies  (rows in demo: 11, MasterTableFlag)
Screens: User Companies / شركات المستخدمين
Columns: ID int NOT NULL, CompanyID int, UserID int
Links: UserID -> SysUser.ID

## SysUserFields  (rows in demo: 0, MasterTableFlag)
Screens: User Fields / 
Columns: ID int NOT NULL, CompanyID int, UserID int, MenuID int, FieldName varchar(255)

## SysUserGroupMenuFields  (rows in demo: 0, MasterTableFlag)
Screens: User Group Menu Fields / 
Columns: ID int NOT NULL, CompanyID int, ActiveFlag bit NOT NULL, UserGroupID int NOT NULL, MenuID int NOT NULL, FieldName varchar(30), ViewFlag bit, EditFlag bit, ViewQuery varchar(1000), EditQuery varchar(1000), Note text
Links: MenuID -> Sys_Menus.ID; UserGroupID -> SysUserGroups.ID

## SysUserGroupMenus  (rows in demo: 4871, SetupTableFlag)
Screens: User Group Menus / 
Columns: ID int NOT NULL, CompanyID int, UserGroupID int NOT NULL, MenuID int NOT NULL, ViewFlag bit, EditFlag bit, InsertFlag bit, DeleteFlag bit, FilterQuery varchar(1000), Note text
Links: MenuID -> Sys_Menus.ID; UserGroupID -> SysUserGroups.ID

## SysUserGroups  (rows in demo: 18, SetupTableFlag)
Screens: User Groups / مجموعات المستخدمين
Columns: ID int NOT NULL, CompanyID int, Description nvarchar(510), AssociatedFlag bit, EnableAssignedTo bit, ActiveDirOrg varchar(255)

## SysUserLogs  (rows in demo: 0)
Screens: SysUserLogs / 
Columns: ID int NOT NULL, CompanyID int, UserCode varchar(255), UserName varchar(255), Active bit, UserType varchar(255), UserGroupID int, TempPassword varchar(50), FullInquiriesFlag bit, SettingAdminFlag bit, FullAdminFlag bit, DeveloperFlag bit, LanguageID int, Email varchar(255), Mobile varchar(30), Address nvarchar(-1), ShowCloseMessage bit, DoubleClick varchar(50), UserImage varbinary, SelfRegistered bit, CreatedSource varchar(50), LocalIPaddress varchar(50), GlobalIPaddress varchar(50), MachineName varchar(100), MobileSN varchar(100), StartDate datetime, EndDate datetime, StartTime datetime, EndTime datetime, MobileAccess bit, AllowChangeSetting bit, FontSize int, GridFontSize int, SecondAuthByEmail bit, SentEmailDate datetime, SentEmailCode varchar(50), UserTimeZone varchar(100), Note text, CreatedDate datetime, CreatedUser int

## SysUserMenuFavourites  (rows in demo: 0)
Screens: User Menu Favourites / 
Columns: ID int NOT NULL, CompanyID int, UserID varchar(50), MenuID int, TableViewID int, Seq int

## SysUserMenuLayouts  (rows in demo: 162, SetupTableFlag)
Screens: User Menu Layouts / 
Columns: ID int NOT NULL, CompanyID int, UserID int, MenuID int, LayoutName varchar(100), ColLayout varchar(-1)

## SysUserPrintLog  (rows in demo: 0)
Screens: User Print Log / سجلات طباعة المستخدمين
Columns: ID int NOT NULL, CompanyID int, MenuID int, UserID int, ReferenceTableRecordID int, PrintCount int, ActionDate datetime

## SysUserSOS  (rows in demo: 0)
Screens: User SOS / 
Columns: ID int NOT NULL, CompanyID int, CompanyBranchID int, UserID int, Date datetime

## SysWebNotificationIdentities  (rows in demo: 76, SetupTableFlag)
Screens: SysWebNotificationIdentities / 
Columns: ID int NOT NULL, UserID int, NotificationToken varchar(1000), CreatedDate datetime, DeviceInfo varchar(-1), IPAddress varchar(20)

## SysWorkflowInitiations  (rows in demo: 0)
Screens: Workflow Initiations / بدء سير العمل
Columns: ID int NOT NULL, CompanyID int, Description varchar(255), AssignedToMenuID int, TableName varchar(100), AssignedToUserID int, CreatedUser int, CreatedDate datetime

## SysWorkflowMyTeamRpt  (rows in demo: 0, MasterTableFlag)
Screens: SysWorkflowMyTeamRpt / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), PeriodRangeID varchar(50), StartDate datetime, EndDate datetime, UserID varchar(250), MyTeam bit

## SysWorkflowMyTeamTemp  (rows in demo: 0)
Screens: MyTeam Workflow / سير العمل الخاص بفريقي
Columns: ID int NOT NULL, CompanyID int, WorkflowID int, TransType varchar(50), WorkflowTransStatus varchar(50), CreatedBy int, CreatedDate datetime, CreatedDescription varchar(250), AssignedToType varchar(50), UserID varchar(250), UserName varchar(250), ActionDate datetime, ActionDescription varchar(250), WorkflowStepID int, ReportID int, ReportFormat varchar(250), ReportFilter varchar(250), ReportStream varchar(50), SendEmail bit, EmailSubject varchar(50), EmailAddress varchar(50), EmailMessage varchar(250), SendSMS bit, MobileNumber varchar(50), MobileMessage varchar(250), NotificationSent bit, ErrorNotes varchar(250), DeletedBySystem bit, MenuID int, ReturnedDate datetime, ReturnedDescription varchar(250), RevokedDate datetime, RevokedDescription varchar(250), SwapNote varchar(250), WaitAnotherWorkflow bit, WaitingNotes varchar(250), ReverseDescription varchar(250), ReversedDate datetime, ReversedBy int, RevokedBy int, SplitedUserID int

## SysWorkflowTrans  (rows in demo: 0)
Screens: Workflow Trans / 
Columns: ID int NOT NULL, CompanyID int, WorkflowID int NOT NULL, TransType varchar(255), WorkflowTransStatus varchar(10), CreatedBy int, CreatedDate datetime, CreatedDescription nvarchar(510), AssignedToType varchar(20), UserID varchar(250), UserName nvarchar(510), ActionDate datetime, ActionDescription nvarchar(510), WorkflowStepID int, ReportID int, ReportFormat varchar(20), ReportFilter varchar(-1), ReportStream varbinary, SendEmail bit, EmailSubject varchar(255), EmailAddress varchar(500), EmailMessage varchar(1500), SendSMS bit, MobileNumber varchar(255), MobileMessage varchar(255), NotificationSent bit, ErrorNotes varchar(1500), DeletedBySystem int, MenuID int, Recalled bit, ReturnedDate datetime, ReturnedDescription nvarchar(1000), RevokedDate datetime, RevokedDescription nvarchar(1000), SwapNote varchar(1500), WaitAnotherWorkflow bit, WaitingNotes varchar(1500), ReverseDescription nvarchar(1000), ReversedDate datetime, ReversedBy int, RevokedBy int, DelegationNote varchar(-1), DelegationDate datetime, LastSeenDate datetime, ActionBy int
Links: WorkflowID -> SysWorkflows.ID

## SysWorkflowTransDetails  (rows in demo: 0)
Screens: Workflow Trans Details / 
Columns: ID int NOT NULL, CompanyID int, MenuWorkflowID int, RecordID int, TableName varchar(100), WorkflowStepID int, UserID int, WorkflowStatus varchar(10), CreatedDate datetime, ActionDate datetime, WorkflowTransID int

## SysWorkflows  (rows in demo: 0)
Screens: Workflows / سير العمل
Columns: ID int NOT NULL, CompanyID int, MenuWorkflowID int, MenuID int, LinkedMenuID int, RecordID varchar(255), Description nvarchar(510), CreatedBy int, CreatedDate datetime, LastModifiedDate datetime, WorkflowStatus varchar(10), ReferenceWorkflowID int, LinkedWorkflowID int, ErrorNotes varchar(1500)
Links: MenuID -> Sys_Menus.ID

## Sys_UserCompanyBranches  (rows in demo: 0)
Screens: User Branches / 
Columns: ID int NOT NULL, CompanyID int, CompanyBranchID int, UserID int, Active bit

## TrioAPIs  (rows in demo: 656, SetupTableFlag)
Screens: Trio API / 
Columns: ID int NOT NULL, CompanyID int, ApplicationID int, ApiName nvarchar(500), AppID int

## TrioApplications  (rows in demo: 0, SetupTableFlag)
Screens: Trio Applications / 
Columns: ID int NOT NULL, CompanyID int, ServerID int, AccountID int, AppStatus varchar(15), Description varchar(255), SolutionID int, SolutionVersion varchar(255), UsersCount varchar(500), LimitedUsersCount varchar(500), ExternalUsersCount varchar(500), LicenseStartDate varchar(500), LicenseEndDate varchar(500), AllowMobileNotifications varchar(500), LayerID varchar(500), SQLServerName varchar(255), PublicSQLServerName varchar(255), DatabaseType varchar(50), DBName varchar(255), SQLUserID varchar(255), SQLPassword varchar(255), ManualConnString varchar(1000), ReportingSQLServerName varchar(255), ReportingDBName varchar(255), ReportingSQLUserID varchar(255), ReportingSQLPassword varchar(255), SupportSQLServerName varchar(255), SupportDBName varchar(255), SupportSQLUserID varchar(255), SupportSQLPassword varchar(255), SuperUserID int, SecurityCode varchar(500), RunBatches bit, BatchServerName varchar(255), LastUpdateDate datetime, CreatedDate datetime

## TrioPublicLinks  (rows in demo: 0, SetupTableFlag)
Screens: Trio Public Links / 
Columns: ID int NOT NULL, CompanyID int, Description varchar(250), AppID int, MenuID int, UrlLink varchar(50), FullUrlLink varchar(250)

## TrioServerInformation  (rows in demo: 1, SetupTableFlag)
Screens: Trio Server Information / 
Columns: ID varchar(50) NOT NULL, CompanyID int, AccountID int, ServerCode varchar(250), ServerName varchar(250), PublicServerName varchar(250), PublicSQLServerName varchar(250), SQLServerName varchar(250), EnforceActiveDirDomain bit, ActiveDirDomain varchar(250), CreatedDate datetime, LastActivationDate datetime, LastUpdateDate datetime

## TrioUserApplications  (rows in demo: 52, SetupTableFlag)
Screens: Trio User Applications / 
Columns: ID int NOT NULL, CompanyID int, UserID int NOT NULL, ApplicationID int NOT NULL, SecurityCode varchar(500)

## TrioUserDeviceStatus  (rows in demo: 4, SetupTableFlag)
Screens: User Device Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq nchar(20), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int, Note nvarchar(500)

## TrioUserDevices  (rows in demo: 0, MasterTableFlag)
Screens: User Devices / 
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), UserID int, ApplicationName varchar(50), DeviceType varchar(150), DeviceName varchar(150), BrowserName varchar(150), AppUserSecurityCode varchar(250), LatLng nvarchar(500), Country nvarchar(500), City nvarchar(500), IPAddress nvarchar(500), MoreDeviceInfo nvarchar(1000), CreatedDate datetime, Note nvarchar(500)

## TrioUserLogs  (rows in demo: 0, MasterTableFlag)
Screens: Trio User Logs / 
Columns: ID int NOT NULL, CompanyID int, Status varchar(50), UserID int, ApplicationSource varchar(50), AppID int, AppVersion varchar(50), BrowserName varchar(255), BrowserVersion varchar(255), LogInTime datetime, LogInNote varchar(255), LogOutTime datetime, IPaddress varchar(100), MachineName varchar(100), TriedPassword varchar(100), BlockIPaddress bit, BlockMachine bit, KilledBy int, KilledTime datetime, KillNote varchar(-1)

## TrioUsers  (rows in demo: 31, SetupTableFlag)
Screens: Trio Users / 
Columns: ID int NOT NULL, CompanyID int, TrioActive bit, UserCode varchar(255), UserName varchar(255), Password varchar(50), EncryptedPassword varchar(255), PasswordHint varchar(255), ActiveDirUser varchar(100), Email varchar(255), Mobile varchar(30), Address nvarchar(-1), SentEmailDate datetime, SentEmailCode nvarchar(100)

## TriotracerParameter  (rows in demo: 1, SetupTableFlag)
Screens: Triotracer Parameter / 
Columns: ID int NOT NULL, CompanyID int, LatestIOSVersion varchar(50), LatestAndroidVersion varchar(50), EnforceBracode bit, AutoCheckEveryMinutes int, AllowedDistanceVariance int, AllowOffline bit

## Procedures
API_ActivateBranch
API_ActivateUser
API_ActivateUserBranch
API_AddBranch
API_AddCalendar
API_AddCalendarTrans
API_AddCalendarTransType
API_AddCustomer
API_AddNotification
API_AddToCart
API_AddToFavorite
API_AddUser
API_AddUserBranches
API_ApplyCoupon
API_ApplyLoyaltyPoint
API_BlockUserDevice
API_BulkLogs
API_CV_CheckEmpPassword
API_CV_CheckEmpUserCode
API_CV_CheckUserInfo
API_CV_Delivery_Close
API_CV_Delivery_Confirm
API_CV_Delivery_GetClose
API_CV_Delivery_Reject
API_CV_Delivery_SetOrderLogs
API_CV_Merch_AddCustomer
API_CV_Merch_GetVisits
API_CV_Merch_SetVisitsAttachment
API_CV_Merch_SubmitVisitToLogs
API_CV_SalesQuotationTrans_Add
API_CV_SalesQuotations_Add
API_ChangePassword
API_CheckIn
API_CheckOut_Backup
API_CheckUserData
API_CheckUserDeviceValidity
API_CheckUserPassword
API_Checkout
API_CmsCreateSubscriber
API_CmsProductCoupons_Check
API_CmsProposalTrans_Create
API_CmsSignIn
API_CmsSubmitContactUs
API_CmsSubmitProposals
API_CmsSubscriptionCreate
API_CmsSubscriptionTrans_Create
API_CmsUserRegister
API_ConfirmDevice
API_ConfirmInfo
API_ConfirmPayment
API_CreatTicketeFake
API_CreateTicket
API_DeactivateBranch
API_DeactivateUser
API_DeactivateUserBranch
API_DeleteBranch
API_DeleteCalendar
API_DeleteCalendarTrans
API_DeleteCalendarTransType
API_DeleteDevice
API_DeleteProduct
API_DeleteUserBranch
API_DeleteUserLocation
API_DiscountCode
API_ERMS_Employee_CheckInfo
API_ERMS_GenUsers_CheckInfo
API_ERMS_GenUsers_Update
API_ERMS_GetInstitutionCardBranchContact
API_ERMS_GetInstitutionCardBranches
API_ERMS_GetInstitutionCardJobOpportunities
API_ERMS_GetParticipantExperience
API_ERMS_GetParticipantFmailyInfo
API_ERMS_InstitutionCardBranchContact_Create
API_ERMS_InstitutionCardBranches_Create
API_ERMS_InstitutionCardEmployeeForm_Create
API_ERMS_InstitutionCardJobOpportunities_Create
API_ERMS_InstitutionCard_Create
API_ERMS_ParticipantApplicationForms_Create
API_ERMS_ParticipantExperience_Create
API_ERMS_ParticipantFamilyInfo_Create
API_ERMS_Participant_Create
API_ERMS_Participant_ProjectEnroll
API_ERMS_Participant_Registeration
API_ERMS_Trainers_UpLoadCV
API_ERMS_Users_Login
API_EditBranch
API_EditCalendar
API_EditCalendarTrans
API_EditCalendarTransType
API_EditUser
API_EmptyTheCart
API_Gen_Employee_ChangeImage
API_Gen_GenUsers_ChangeImage
API_Gen_GenUsers_ChangePassword
API_Gen_Users_ChangePassword
API_GetBestSellerProducts
API_GetCustomerDataCheckIn
API_GetEmailSettings
API_GetEmailSettings_Portal
API_GetLanguages
API_GetProducts
API_GetVisitedProducts
API_LOG_CustomerContact_Create
API_LOG_Customer_Create
API_LOG_DeleteSalesBasket
API_LOG_Delivery_Close
API_LOG_Delivery_Confirm
API_LOG_Delivery_GetClose
API_LOG_Delivery_Reject
API_LOG_Delivery_SetOrderLogs
API_LOG_EndVisit_Update
API_LOG_EndtRoute_Update
API_LOG_GetAllCustomers
API_LOG_GetAllSettlement
API_LOG_GetAvailableQty
API_LOG_GetCollection
API_LOG_GetCustomerContact
API_LOG_GetCustomerSettlement
API_LOG_GetDirectSalesInvoices
API_LOG_GetInventory
API_LOG_GetMaterialRequestion
API_LOG_GetProducts
API_LOG_GetPromotions
API_LOG_GetReceiptMaterials
API_LOG_GetReceiptMethods
API_LOG_GetReceivePurchases
API_LOG_GetReservations
API_LOG_GetSalesBasket
API_LOG_GetSalesDelivery
API_LOG_GetSalesDiscount
API_LOG_GetSalesInvoice
API_LOG_GetSalesOrder
API_LOG_GetSalesQuotation
API_LOG_GetSendMaterial
API_LOG_GetStores
API_LOG_GetTodayVisitCustomers
API_LOG_GetVisits
API_LOG_InvCountingItems_Create
API_LOG_InventoryCounting_Create
API_LOG_LookUps
API_LOG_MaterialRequestion_Create
API_LOG_Merch_Customer_Add
API_LOG_Merch_GetVisits
API_LOG_Merch_SetVisitsAttachment
API_LOG_Merch_VisitLogs
API_LOG_PurchaseReceiveTrans
API_LOG_PurchaseReceiveTrans_Approve
API_LOG_PurchaseReceive_Create
API_LOG_ReceivePurchases_Update
API_LOG_Reservation_Update
API_LOG_SalesInvoice_Create
API_LOG_SalesOrderTrans_Create
API_LOG_SalesOrder_Create
API_LOG_SalesQuotationTrans_Add
API_LOG_SalesQuotations_Create
API_LOG_SalesReplacement_Create
API_LOG_SalesReturn_Create
API_LOG_SendMaterial_Update
API_LOG_StartRoute_Check
API_LOG_StartRoute_Update
API_LOG_StartVisit_Update
API_LOG_UserInfo_Check
API_LOG_UserSignIn
API_Logistics_InvCountingItems_Create
API_POS_CashBook_CashierCustody
API_POS_CashBook_Create
API_POS_CashBook_Trans
API_POS_CashBook_Verify
API_POS_CashTransfer_Create
API_POS_Customer_Edit
API_POS_GetCashBook
API_POS_GetCoupon
API_POS_GetInvoiceLookUps
API_POS_GetLoyaltyCard
API_POS_GetProducts
API_POS_GetReceiptMethods
API_POS_Printer_Edit
API_POS_ProductBatch_Check
API_POS_ProductBatch_Create
API_POS_ProductSerial_Check
API_POS_ProductSerial_Create
API_POS_RetailDivisionTables
API_POS_RetailInvoiceHeader_Create
API_POS_RetailInvoiceTransDetails_Create
API_POS_RetailInvoiceTrans_Create
API_POS_RetailInvoice_Create
API_POS_RetailInvoice_Void
API_POS_RetailPayment
API_POS_SignDeviceOut
API_POS_SignIn
API_POS_SignOut
API_POS_UserInfo_Check
API_P_GetMyOrderInfo
API_RemoveFromCart
API_RemoveFromFavorite
API_Request
API_ResetPassword
API_ResetPasswordSendSMSCode
API_ResetPasswordSubmitSMSCode
API_SaveServiceLocation
API_SaveUserLocation
API_SeenNottification
API_SetDefaultLocation
API_SetMerchandisingNotificationsSeen
API_SetNotificationsSeen
API_SignUpSendSMSCode
API_SubmitMerchandising
API_TTS_AccountContact_Delete
API_TTS_AccountContact_Edit
API_TTS_Account_Edit
API_TTS_ActivateBranch
API_TTS_ActivateUser
API_TTS_ActivateUserBranch
API_TTS_Activity_Edit
API_TTS_Activity_End
API_TTS_Activity_Start
API_TTS_AddBranch
API_TTS_AddCalendar
API_TTS_AddCalendarTrans
API_TTS_AddCalendarTransType
API_TTS_AddCustomer
API_TTS_AddTastTimeSheet
API_TTS_AddUser
API_TTS_AddUserBranches
API_TTS_BulkLogs
API_TTS_CalendarPeriods_Edit
API_TTS_CalendarType_Edit
API_TTS_CalendarTypes_Delete
API_TTS_Calendar_Edit
API_TTS_Calendars_Delete
API_TTS_ChangePassword
API_TTS_CheckIn
API_TTS_CheckOut
API_TTS_CheckOut_Backup
API_TTS_CheckUserData
API_TTS_CheckUserDeviceValidity
API_TTS_CheckUserInfo
API_TTS_CompleteTask
API_TTS_ConfirmSubscription
API_TTS_DeactivateBranch
API_TTS_DeactivateUser
API_TTS_DeactivateUserBranch
API_TTS_DeleteBranch
API_TTS_DeleteCalendarTrans
API_TTS_DeleteCalendarTransType
API_TTS_DeleteUserBranch
API_TTS_Device_Confirm
API_TTS_Device_Delete
API_TTS_EditBranch
API_TTS_EditTask
API_TTS_GetAccountContacts
API_TTS_GetAccounts
API_TTS_GetAccountsFilter
API_TTS_GetAccountsLookUps
API_TTS_GetActivities
API_TTS_GetActivitiesFilter
API_TTS_GetActivitiesLookUps
API_TTS_GetCustomerDataCheckIn
API_TTS_GetDailylogs
API_TTS_GetDailylogsDetails
API_TTS_GetEmployeeCalendar
API_TTS_GetEmployeeCalenderLookUps
API_TTS_GetLastUserAttendanceLog
API_TTS_GetUserAttendLogs
API_TTS_GetUserCalendarLogs
API_TTS_GetUserCalendarLogsDetails
API_TTS_GetUserTasks
API_TTS_Notification_Create
API_TTS_ProjectTask_Complete
API_TTS_ProjectTask_Start
API_TTS_SeenNottification
API_TTS_TaskChecklist_Update
API_TTS_TaskTimeSheet_Delete
API_TTS_TaskTimeSheet_Edit
API_TTS_UpdateUserInfo
API_TTS_UserAttendance_Check
API_TTS_UserCustomerVisitCheckIn
API_TTS_UserCustomerVisitCheckOut
API_TTS_UserDevice_Block
API_TTS_UserLogOut
API_TTS_UserProfile_Edit
API_TTS_UserSOS
API_TTS_UserSignIn
API_TTS_User_Edit
API_ToggleFavorite
API_TraklinkNew
API_Trio_CheckDomain
API_Trio_CheckProxyUrl
API_UpdateUserInfo
API_UpdateUserLanguage
API_UpdateUserSetting
API_UserCustomerVisitCheckIn
API_UserCustomerVisitCheckOut
API_UserLogOut
API_UserSOS
API_UserService
API_UserSignIn
API_UserSignOut
API_UserSignUp
API_VisitedProducts
Api_SubmitReport
Api_Subscription
DashboardProfitAndLossPreviuosYear_Create
DashboardProfitAndLoss_Create
SysAPI_Publish
SysOtpLogs_CreateAutomatic
SysParseJSON_Test
SysParseJSON_TestNationalID
SysSequenceMissing_Create
SysSequences_GenerateSequence_NEW
SysUser_Activate
SysUser_ResetPass
