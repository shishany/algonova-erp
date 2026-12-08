# Triosuite module: Managment

Tables: 14 · procedures: 17

## AuditRecordMenuWorkflowLogTemp  (rows in demo: 0)
Screens: AuditRecordMenuWorkflowLogTemp / 
Columns: ID int NOT NULL, RptID int, TableRecordID int, Description nvarchar(500)

## AuditRecordWorkflowLogRpt  (rows in demo: 0)
Screens: AuditRecordWorkflowLogRpt / 
Columns: ID int NOT NULL, CompanyID int, MenuID int, TableRecordID varchar(50), ReportDescription nvarchar(500), ReferenceTableName varchar(50), MenuName nvarchar(500)

## AuditRecordWorkflowLogTemp  (rows in demo: 0)
Screens: Record Workflow Logs / 
Columns: ID int NOT NULL, CompanyID int, RptID int, UserName nvarchar(510), Position varchar(250), Action nvarchar(510), ActionDate datetime, UserID varchar(250), MenuID int, RecordID int

## ManagAnnouncementStatus  (rows in demo: 5, SetupTableFlag)
Screens: Announcement Status / حالة الإعلان
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color int, Note varchar(255)

## ManagAnnouncementSubjects  (rows in demo: 3, SetupTableFlag)
Screens: Announcements / الإعلانات
Columns: ID int NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color int, Note varchar(255)

## ManagAnnouncementUsers  (rows in demo: 0)
Screens: Announcement Users / الاعلان للمستخدمين; My Announcements / إعلاناتي
Columns: ID int NOT NULL, CompanyID int, AnnouncementID int, UserID int, CustUserID int, AnnouncementStatusID varchar(50), CreatedDate datetime, SeenDate datetime, ConfirmationDate datetime, WebLink varchar(255), GenUserID int, Note varchar(-1)

## ManagAnnouncements  (rows in demo: 0, MasterTableFlag)
Screens: Announcements / الإعلانات
Columns: ID int NOT NULL, CompanyID int, Active bit, AnnouncementTypeID varchar(50), StatusID varchar(50), SubjectTypeID int, DescriptionEn nvarchar(3000), DescriptionAr nvarchar(3000), WebLink varchar(255), Note varchar(-1), AssignedToUserGroups varchar(255), AssignedToUsers varchar(255), AssignedToOrgs varchar(255), AssignedToBranches varchar(255), AssignedJobRoles varchar(255), EnforceConfirmation bit, GraceDays int, GenUsers varchar(250), CreatedUser int, CreatedDate datetime

## ManagDocumentType  (rows in demo: 2, SetupTableFlag)
Screens: Document Type / نوع الوثيقة
Columns: ID int NOT NULL, CompanyID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), Color int

## ManagDocuments  (rows in demo: 0, MasterTableFlag)
Screens: Documents Management / إدارة المستندات
Columns: ID int NOT NULL, CompanyID int, ParentDocumentID int, DocumentTypeID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AssignedToUserGroups varchar(50), AssignedToUsers varchar(50), IssueDate datetime, ExpiryDate datetime, CreatedUser int, CreatedDate datetime

## ManagEmployees  (rows in demo: 0)
Screens: Employees / الموظفين
Columns: ID int NOT NULL, CompanyID int, LedgerPeriodYearID int, CompanyName nvarchar(510), UpToDate datetime, EmployeesCount int, EmployeeSalaries decimal(18,6), LastSalaryDate datetime

## ManagMeetingLogs  (rows in demo: 0)
Screens: Meeting Logs / سجلات الاجتماع
Columns: ID int NOT NULL, CompanyID int, EmployeeID int, StatusID varchar(50), Date date, Time datetime, MeetingID int

## ManagMeetingStatus  (rows in demo: 4, SetupTableFlag)
Screens: Meeting Status / حالة الاجتماع
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(-1), Color int

## ManagOverview  (rows in demo: 0)
Screens: Overview / نظرة عامة
Columns: ID int NOT NULL, CompanyID int, LedgerPeriodYearID int, CompanyName nvarchar(510), UpToDate datetime, CashOnHand decimal(18,6), CashInBanks decimal(18,6), Customers int, Sales decimal(18,6), Vendors int, Purchasing decimal(18,6), StockAmount decimal(18,6)

## ManagPostStatus  (rows in demo: 5, SetupTableFlag)
Screens: Post Status / حالة النشر
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(-1), Color int

## Procedures
ManOrders_CreateManufactringOrder
ManOrders_ReSchedule
ManResourceStatus_Create
ManagAnnouncementUsers_Open
ManagAnnouncement_FinalApprove
ManagAnnouncement_FirstApprove
ManagAnnouncements_Confirm
ManagAnnouncements_ConfirmAll
ManagEmployees_Open
ManagMeetingLogs_CreateAutomatic
ManagMeeting_EndMeeting
ManagMeeting_JoinMeeting
ManagMeeting_StartMeeting
ManagOverview_Open
ManagPosts_Create
ManagPosts_FinalApprove
ManagPosts_FirstApprove
