# Triosuite module: CRM

Tables: 50 · procedures: 28

## CRMAccountConflictRpt  (rows in demo: 0, MasterTableFlag)
Screens: CRM Account Conflict Prerequisites / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), Mobile nvarchar(200), Tel nvarchar(200), DescriptionFlag bit, MobileFlag bit, TelFlag bit, CustomerFlag bit, AccountFlag bit

## CRMAccountConflictTemp  (rows in demo: 0)
Screens: CRM Account Conflict / تعارض حساب إدارة علاقات العملاء
Columns: ID int NOT NULL, CompanyID int, RptID int, Type varchar(50), CustID int, AccountID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Mobile nvarchar(200), Tel nvarchar(200)
Links: RptID -> CRMAccountConflictRpt.ID

## CRMAccountContacts  (rows in demo: 3, MasterTableFlag)
Screens: Contacts / جهات اتصال الحساب
Columns: ID int NOT NULL, CompanyID int, AccountID int NOT NULL, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PrimaryContact bit, RoleID int, ContactReferenceTypeID nvarchar(500), Telephone varchar(50), Mobile varchar(50), Email varchar(250), Note nvarchar(500)
Links: RoleID -> GenContactRoles.ID; AccountID -> CRMAccounts.ID

## CRMAccountTeams  (rows in demo: 0, MasterTableFlag)
Screens: Account Teams / فريق الحساب
Columns: ID int NOT NULL, CompanyID int, AccountID int, SalesManID int, ProductCategoryID int, MonthlyTarget decimal(18,7), Note nvarchar(510)
Links: AccountID -> CRMAccounts.ID

## CRMAccountTypes  (rows in demo: 4, SetupTableFlag)
Screens: Account Types / أنواع الحساب
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## CRMAccounts  (rows in demo: 3, MasterTableFlag)
Screens: Accounts / الحسابات
Columns: ID int NOT NULL, CompanyID int, AccountTypeID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ParentID int, PartnerID int, CustID int, CustGroupID int, TaxGroupID int, PaymentTermID int, IndustryID int, CountryID varchar(5), CityID int, SuburbID int, RegistrationNumber varchar(250), RegistrationCityOfIssue int, AccountManagerID int, LeadSourceID int, CompetitorID varchar(250), Telephone varchar(50), Mobile varchar(50), Fax varchar(50), WebSite varchar(250), Address nvarchar(500), Location varchar(250), LastActivityStatusID varchar(50), CreatedUser int, CreatedDate datetime, Region int, Note nvarchar(500)
Links: AccountTypeID -> CRMAccountTypes.ID

## CRMActivities  (rows in demo: 12)
Screens: Activities / انشطة العملاء
Columns: ID int NOT NULL, CompanyID int, ActivityTypeID int, ActivityStatusID varchar(20), CustID int, AccountID int, OpportunityID int, CampaignID int, ContactID int, ActivityReferenceID int, OldActivityID int, ActivityDate datetime, ResultTypeID int, PriorityID varchar(20), AssignedFrom int, AssignedTo varchar(255), Note nvarchar(1000), ActionTypeID int, ActionNote nvarchar(1000), ActionDate datetime, ActionTime datetime, LastUpdateDate datetime, WorkedHours decimal(18,6), ActivityRate decimal(18,6), MapUrl varchar(-1), CreatedUser int, CreatedDate datetime
Links: AccountID -> CRMAccounts.ID; PriorityID -> CRMPriorities.ID

## CRMActivitiesGrandTotalRpt  (rows in demo: 0)
Screens: Activities Grand Total Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(255), FromDate datetime, ToDate datetime, Employees varchar(250), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510)

## CRMActivitiesGrandTotalTemp  (rows in demo: 0)
Screens: Activities Grand Total / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID varchar(50), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), ActivityTypeID int, ActivityTypeDescriptionEn nvarchar(510), ActivityTypeDescriptionAr nvarchar(510), ActivityDate datetime, Qty int, GrandTotal int, Delay int, Indicator varbinary

## CRMActivityActionTypes  (rows in demo: 6, SetupTableFlag)
Screens: Action Types / انواع الاجراء
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ActivityTypeID int

## CRMActivityReferences  (rows in demo: 1, SetupTableFlag)
Screens: Activity Reference / مرجع النشاط
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMActivityResultTypes  (rows in demo: 3, SetupTableFlag)
Screens: Activity Result Types / انواع نتائج الانشطة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note text

## CRMActivityStatus  (rows in demo: 4, SetupTableFlag)
Screens: Activity Status / حالة النشاط
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMActivityTypes  (rows in demo: 4, SetupTableFlag)
Screens: Activity Types / أنواع النشاط
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int, Note text

## CRMBrokers  (rows in demo: 0, MasterTableFlag)
Screens: Brokers / السمسار
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CommisionPercentage decimal(18,0), CommisionNote varchar(255), CreatedUser int, CreatedDate datetime

## CRMCallsLogRpt  (rows in demo: 0)
Screens: Calls Log Prerequisit / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), IncludeSubscriptionTickets bit, Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(255), FromDate datetime, ToDate datetime, ActivityTypeID varchar(255), Employees varchar(250), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510)

## CRMCallsLogTemp  (rows in demo: 0)
Screens: Calls Log / 
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID varchar(50), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), ResultTypeID int, CustID int, CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), ActivityTypeID int, ActivityTypeDescriptionEn nvarchar(510), AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510), ActivityDate datetime, ActivityStatusID varchar(20), AssignedFrom int, ActivityTypeDescriptionAr nvarchar(510), ActivityStatusDescriptionEn nvarchar(510), ActivityStatusDescriptionAr nvarchar(510), ActionTypeID int, ActionTypeDescriptionEn nvarchar(510), ActionTypeDescriptionAr nvarchar(510), ResultTypeDescriptionEn nvarchar(510), Qty decimal(18,0), ContactID int, ContactDescriptionEn nvarchar(510), ContactDescriptionAr nvarchar(510), ResultTypeDescriptionAr nvarchar(510), Note nvarchar(1000), ReferenceType varchar(50)

## CRMCampaignAccounts  (rows in demo: 0)
Screens: Campaign Accounts / حسابات الحملة
Columns: ID int NOT NULL, CompanyID int, CampaignID int, AccountID int, AccountTypeID varchar(50), IndustryID int, MainContactEmail varchar(255), MainContactTel varchar(30)

## CRMCampaignNotifications  (rows in demo: 0)
Screens: Campaign Notifications / إشعارات الحملة
Columns: ID int NOT NULL, CompanyID int, CampaignID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SendEmail bit, EmailSubject varchar(255), EmailMessage varchar(1500), SendSMS bit, SMSMessage varchar(255), SentFlag bit

## CRMCampaignStatus  (rows in demo: 4, SetupTableFlag)
Screens: Campaign Status / حالة الحملة
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMCampaignTypes  (rows in demo: 8, SetupTableFlag)
Screens: Campaign Types / أنواع الحملة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMCampaigns  (rows in demo: 0)
Screens: Campaigns / الحملات
Columns: ID int NOT NULL, CompanyID int, CampaignTypeID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CampaignStatusID varchar(50), MediaTypeID varchar(50), TargetedIndustries varchar(50), PropertyID int, ProjectID int, StartDate datetime, EndDate datetime, CallsGoals int, EmailsGoals int, MeetingsGoals int, LeadsGoals int, SalesGoals decimal(18,6), CompletedNote varchar(1500), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## CRMCompetitors  (rows in demo: 0, MasterTableFlag)
Screens: Competitors / المنافسون
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Services varchar(255), Address nvarchar(510), Tel varchar(20), Mobile varchar(20), Web varchar(255), Strengths varchar(255), Weaknesses varchar(255)

## CRMDailyActivitiesRpt  (rows in demo: 0, MasterTableFlag)
Screens: CRM Daily Activities Prerequisit / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(255), FromDate datetime, ToDate datetime, ActivityTypes varchar(255), ActivityDescriptionEn nvarchar(510), ActivityDescriptionAr nvarchar(510), Employees varchar(250), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510)

## CRMDailyActivitiesTemp  (rows in demo: 0)
Screens: Daily Activities / الانشطة اليوميه
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID varchar(50), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), ResultTypeID int, EmpDescriptionAr nvarchar(510), CustID int, CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), ActivityStatusID varchar(255), ActivityTypeID int, ActivityTypeDescriptionAr nvarchar(510), ActivityTypeDescriptionEn nvarchar(510), ActivityDate datetime, ActivityStatusDescriptionEn nvarchar(510), ActivityStatusDescriptionAr nvarchar(510), ActionTypeID int, ActionTypeDescriptionEn nvarchar(510), ActionTypeDescriptionAr nvarchar(510), ResultTypeDescriptionEn nvarchar(510), ResultTypeDescriptionAr nvarchar(510), NumberOfActivity int, AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510), ContactID int, ContactDescriptionEn nvarchar(510), ContactDescriptionAr nvarchar(510), Note nvarchar(1000)
Links: RptID -> CRMDailyActivitiesRpt.ID

## CRMEmailTemplates  (rows in demo: 0)
Screens: Marketing Email Templates / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Industries varchar(255), AccountTypes varchar(255), ContactRoles varchar(255), Countries varchar(255), EmailSubject varchar(500), EmailHtmlBody varchar(-1), CreatedUser int, CreatedDate datetime

## CRMIndustries  (rows in demo: 19, SetupTableFlag)
Screens: Industries / قطاعات الصناعة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMLeadSources  (rows in demo: 7, SetupTableFlag)
Screens: Lead Source / مصدر العميل المحتمل
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), PersonSourceType bit, Note nvarchar(500)

## CRMMediaTypes  (rows in demo: 7, SetupTableFlag)
Screens: Media Types / أنواع الوسائط
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMNewCustomerFollowUpRpt  (rows in demo: 0)
Screens: New Customer Follow up Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(255), FromDate datetime, ToDate datetime, Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), Employees varchar(250), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510)

## CRMNewCustomerFollowUpTemp  (rows in demo: 0)
Screens: New Customer Follow up / متابعة العملاء الجدد
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID varchar(50), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510), Mobile varchar(30), LeadSourceID int, LeadSourceDescriptionAr varchar(255), LeadSourceDescriptionEn varchar(255), IndustryID int, IndustryDescriptionAr varchar(255), IndustryDescriptionEn varchar(255), Qty decimal(18,0), ActivityDate datetime, ActivityStatusID varchar(255), ActivityTypeID int, ActivityTypeDescriptionEn varchar(255), ActivityTypeDescriptionAr varchar(255), Note nvarchar(510)

## CRMNewsLetterStatus  (rows in demo: 4, SetupTableFlag)
Screens: News Letter Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## CRMNewsLetterTrans  (rows in demo: 0)
Screens: News Letter Trans / 
Columns: ID int NOT NULL, CompanyID int, NewsLetterID int, ContactName nvarchar(510), ContactEmail varchar(255), ContactTel varchar(255), OpenedDate datetime, LinkString varchar(55), CreatedUser int, CreatedDate datetime

## CRMNewsLetters  (rows in demo: 0)
Screens: News Letters / النشرة الإخبارية
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), EmailTemplateID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CampaignID int, Industries varchar(255), AccountTypes varchar(255), ContactRoles varchar(255), Countries varchar(255), EmailSubject varchar(500), EmailHtmlBody varchar(-1), CreatedUser int, CreatedDate datetime, SentUser int, SentDate datetime

## CRMOpportunities  (rows in demo: 1)
Screens: Opportunities / فرص العملاء
Columns: ID int NOT NULL, CompanyID int, SalesQuotationID int, CustID int, AccountID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), OpportunityTypeID int, StageID int, SalesDivisionID int, SalesManID int, LeadSourceID int, OpportunityValue decimal(18,6), ExchangeRate decimal(18,6), CurrencyID varchar(4), MainCurrencyOpportunityValue decimal(18,6), MainCurrencyID varchar(4), CostingAmount decimal(18,6), ProfitAmount decimal(18,0), CustomerBudgetAmount decimal(18,0), BrokerID int, CommisionPercentage decimal(18,0), CommisionNote varchar(255), EstimatedClosingDate datetime, EstimatedClosingQuarter varchar(255), ActualClosingDate datetime, ActualClosingQuarter varchar(255), SiteID int, StoreID int, Country varchar(50), NextStepNote varchar(500), Note nvarchar(1000), LastUpdatedDate datetime, CreatedUser int, CreatedDate datetime
Links: AccountID -> CRMAccounts.ID; CustID -> CustTable.ID

## CRMOpportunityProducts  (rows in demo: 0, MasterTableFlag)
Screens: Opportunity Products / منتجات الفرصه
Columns: ID int NOT NULL, CompanyID int, OpportunityID int, ProductTemplateID int, ProductID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), UOMID int, Qty decimal(18,6), AvailableQty decimal(18,6), SiteID int, StoreID int
Links: ProductID -> InvProducts.ID; ProductTemplateID -> InvProductTemplates.ID

## CRMOpportunityStages  (rows in demo: 7, SetupTableFlag)
Screens: Opportunity Stages / مراحل الفرصه
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## CRMOpportunityTypes  (rows in demo: 3, SetupTableFlag)
Screens: Opportunity Types / انواع الفرص
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMParameter  (rows in demo: 1, SetupTableFlag)
Screens: Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, AccountSeqID int, OpportunitySeqID int

## CRMPriorities  (rows in demo: 3, SetupTableFlag)
Screens: Priorities / الأولويات
Columns: ID varchar(20) NOT NULL, CompanyID int, Sequence int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMRegion  (rows in demo: 5, SetupTableFlag)
Screens: Regions / المناطق
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## CRMSocialPostStatus  (rows in demo: 3, SetupTableFlag)
Screens: Social Post Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## CRMSocialPostTypes  (rows in demo: 5, SetupTableFlag)
Screens: Social Post Types / انواع المشاركات الاجتماعية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## CRMSocialPosts  (rows in demo: 3, SetupTableFlag)
Screens: Social Posts / المشاركات الاجتماعية
Columns: ID int NOT NULL, CompanyID int, PostTypeID int, DescriptionEn nvarchar(3000), DescriptionAr nvarchar(500), PostStatusID varchar(50), CampaignID int, PostDate datetime, Website bit, Facebook bit, Twitter bit, LinkedIn bit, Youtube bit, Image varbinary, Note nvarchar(1000), PostReplyNote varchar(1500), CreatedUser int, CreatedDate datetime, PublishedDate datetime

## CRMTargetStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Target Status Prerequisites / 
Columns: ID int NOT NULL, CompanyID int, TargetID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime

## CRMTargetStatusTemp  (rows in demo: 0)
Screens: Target Status Report / تقرير حالة الاهداف التسويقية
Columns: ID int NOT NULL, CompanyID int, RptID int, TargetID int, ParentID int, PositionID int, EmpID int, PeriodTypeID varchar(255), DescriptionEn varchar(255), DescriptionAr varchar(255), AccountTypeID varchar(50), OpportunityTypeID int, ActivityTypeID int, TargetQty decimal(18,0), TargetValue decimal(18,0), PeriodCount decimal(18,3), PeriodTargetQty decimal(18,0), PeriodActualQty decimal(18,0), PeriodDifferenceQty decimal(18,0), QtyIndicator varbinary, PeriodTargetValue decimal(18,0), PeriodActualValue decimal(18,0), PeriodDifferenceValue decimal(18,0), ValueIndicator varbinary

## CRMTargetTrans  (rows in demo: 0)
Screens: Marketing Target Trans / حركات الاهداف التسويقية
Columns: ID int NOT NULL, CompanyID int, TargetID int, PeriodTypeID varchar(50), AccountTypeID varchar(50), ActivityTypeID int, OpportunityTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Qty int, Value decimal(18,6), PositionID nvarchar(200), PerUser bit, PerPosition bit, Note nvarchar(1000)

## CRMTargets  (rows in demo: 0, MasterTableFlag)
Screens: Market Targets / الاهداف التسويقية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Active bit, FromDate datetime, ToDate datetime, Note nvarchar(1000), CreatedUser int, CreatedDate datetime, SalesDivision varchar(255)

## CRMperformanceActivitiesRpt  (rows in demo: 0)
Screens: Performance Activities Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), PeriodRangeID varchar(255), FromDate datetime, ToDate datetime, Employees varchar(250), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), EmpDescriptionAr nvarchar(510), Customers varchar(250), CustomersDescriptionEn nvarchar(-1), CustomersDescriptionAr nvarchar(-1), AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510)

## CRMperformanceActivitiesTemp  (rows in demo: 0)
Screens: Performance Activities / تقرير اداء الانشطة
Columns: ID int NOT NULL, CompanyID int, RptID int, EmpID varchar(50), EmpCode varchar(50), EmpDescriptionEn nvarchar(510), ResultTypeID int, EmpDescriptionAr nvarchar(510), CustID int, CustDescriptionEn nvarchar(500), CustDescriptionAr nvarchar(500), ActivityStatusID varchar(255), ActivityTypeID int, ActivityTypeDescriptionAr nvarchar(510), ActivityTypeDescriptionEn nvarchar(510), ActivityDate datetime, ActivityStatusDescriptionEn nvarchar(510), ActivityStatusDescriptionAr nvarchar(510), ActionTypeID int, ActionTypeDescriptionEn nvarchar(510), ActionTypeDescriptionAr nvarchar(510), ResultTypeDescriptionEn nvarchar(510), ResultTypeDescriptionAr nvarchar(510), AccountID int, AccountDescriptionEn nvarchar(510), AccountDescriptionAr nvarchar(510), ContactID int, ContactDescriptionEn nvarchar(510), ContactDescriptionAr nvarchar(510), Delay int, Indicator varbinary, Note nvarchar(1000)

## Procedures
CRMAccountConflictRpt_Create
CRMAccounts_Create
CRMAccounts_CreateCustomer
CRMActivitiesGrandTotalRpt_Create
CRMActivities_Create
CRMActivities_CreateOpportunity
CRMActivities_DelegateActivity
CRMActivities_FinalApprove
CRMActivities_FirstApprove
CRMActivities_Reject
CRMActivities_Revoke
CRMCampaigns_Create
CRMCampaigns_GetAccounts
CRMCampaigns_Start
CRMDailyActivitiesRpt_Create
CRMEmailAccountTypeList
CRMEmailContactRoleList
CRMEmailCountryList
CRMEmailIndustrtFilter
CRMEmailIndustryList
CRMMyActivities_Approve
CRMMyActivities_Reject
CRMNewCustomerFollowUpRpt_Create
CRMOpportunities_Create
CRMOpportunities_CreateSQ
CRMSocialPosts_Post
CRMTargetStatusRpt_Create
CRMperformanceActivitiesRpt_Create
