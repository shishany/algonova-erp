# Triosuite module: ERMS

Tables: 83 · procedures: 21

## ErmsActivities  (rows in demo: 0)
Screens: Activities / انشطة العملاء
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ActivityStatusID varchar(50), ProjectID int, ErmsActivityTypeID int, ActivityNumber varchar(50), DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), InstitutionID int, CityID int, CountryID varchar(50), Area varchar(50), ActivityAddress nvarchar(-1), TrainingStartDateEstimated date, TrainingEndDateEstimated date, ActualTrainingStartDate date, ActualTrainingEndDate date, TrainingDuration varchar(50), MinNumberOfParticipants int, ActualNumberOfParticipants int, MinAbsenceDays int, SupervisionAcademy varchar(50), NumberOfVisitsSupervision int, SupervisionStartDate date, SupervisionEndDate date, TrainerCompanyName varchar(50), SupervisorName varchar(50), TrainingDepartmentResponsibility bit, CurrencyID varchar(4), MainCurrencyID varchar(50), ExchangeRate decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(100)

## ErmsActivityAttendance  (rows in demo: 0)
Screens: Activity Attendance / نشاط الحضور
Columns: ID int NOT NULL, CompanyID int, ActivityID int, TransactionStatusID varchar(50), FromDate datetime, ToDate datetime, DescriptionEn varchar(50), DescriptionAr varchar(50), CloseActivity bit, CreatedUser int, CreatedDate datetime

## ErmsActivityAttendanceParticipantDetails  (rows in demo: 0)
Screens: Erms Activity Attendance Participant Details / 
Columns: ID int NOT NULL, CompanyID int, AttendenceParticipantID int, AttendenceID int, ActivityID int, ParticipantID int, Checked bit, Date date
Links: AttendenceID -> ErmsActivityAttendance.ID; AttendenceParticipantID -> ErmsActivityAttendanceParticipants.ID

## ErmsActivityAttendanceParticipants  (rows in demo: 0)
Screens: Erms Activity Attendance Participants / 
Columns: ID int NOT NULL, CompanyID int, AttendenceID int, ActivityID int, ParticipantID int, Checked bit, DescriptionEn varchar(50), DescriptionAr nvarchar(100), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: AttendenceID -> ErmsActivityAttendance.ID; ParticipantID -> ErmsParticipants.ID

## ErmsActivityGraduate  (rows in demo: 0)
Screens: Activity Graduate / خريج النشاط
Columns: ID int NOT NULL, CompanyID int, TransactionDate datetime, TransactionStatusID varchar(50), ActivityID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100), MinAttendenceDays int, FinalGraduate bit, CreatedUser int, CreatedDate datetime

## ErmsActivityGraduateParticipants  (rows in demo: 0)
Screens: Erms Activity Graduate Participants / 
Columns: ID int NOT NULL, CompanyID int, GraduateID int, ActivityID int, ParticipantID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100), NumberOfDaysAttend varchar(50), TransportationAllowancesAmount varchar(50), ReceivingCertificatesStatus bit, ReceivedTransaportation bit
Links: GraduateID -> ErmsActivityGraduate.ID

## ErmsActivityParticipantDetails  (rows in demo: 0)
Screens: Erms Activity Participant Details / 
Columns: ID int NOT NULL, CompanyID int, ActivityID int, ActivityParticipantID int, Requirement varchar(50), Yes bit, No bit, CreatedUser int, CreatedDate datetime
Links: ActivityID -> ErmsActivities.ID; ActivityParticipantID -> ErmsActivityParticipants.ID

## ErmsActivityParticipants  (rows in demo: 0)
Screens: Erms Activity Participants / 
Columns: ID int NOT NULL, CompanyID int, Checked bit, ActivityID int NOT NULL, ParticipantID int NOT NULL, DescriptionEn varchar(50), DescriptionAr nvarchar(100), Profession varchar(50), DescriptionOfProfession varchar(50), NameOfSupervisor varchar(50), PhoneNumberOfSupervisior int, AcceptedByCompany bit, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: ActivityID -> ErmsActivities.ID; ParticipantID -> ErmsParticipants.ID

## ErmsActivityStatus  (rows in demo: 6, SetupTableFlag)
Screens: Activity Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), Color int

## ErmsActivityTopics  (rows in demo: 0)
Screens: Erms Activity Topics / 
Columns: ID int NOT NULL, CompanyID int, ActivityID int, ProjectID int, TrainerID int, TopicID int, Date datetime, TimeTypeID varchar(50), StartTime time, EndTime time, CountryID varchar(50), CityID int, Location varchar(50), TopicTrainingHours decimal(18,6), HourlyCurrentRate decimal(18,6), TrainingFees decimal(18,6), FocusInterviewsNumber decimal(18,6), FocusInterviewsRate decimal(18,6), FocusInterviewsAmount decimal(18,6), AcomendationNumber decimal(18,6), AcomendationRate decimal(18,6), AcomendationAmount decimal(18,6), Other decimal(18,6), PreperationFees decimal(18,6), TransportationAllowanceAmount decimal(18,6), PaymentAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(50), ExchangeRate decimal(18,6), MainCurrencyTrainingFees decimal(18,6), MainCurrencyFocusInterviewsAmount decimal(18,6), MainCurrencyAcomendationAmount decimal(18,6), MainCurrencyOther decimal(18,6), MainCurrencyPreperationFees decimal(18,6), MainCurrencyTransportationAllowanceAmount decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), LastInvoicedDate datetime
Links: ActivityID -> ErmsActivities.ID; TopicID -> ErmsTopics.ID; TrainerID -> ErmsTrainersTable.ID; ProjectID -> ProjectTable.ID

## ErmsActivityTypePrerequisite  (rows in demo: 0)
Screens: Erms Activity Type Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, PrerequisiteActivityTypeID int, ErmsActivityTypeID int, ProjectID int, DescriptionEn varchar(250), DescriptionAr nvarchar(100), OptionalCode varchar(50), Mandatory bit

## ErmsActivityTypeRequirement  (rows in demo: 0)
Screens: Erms Activity Type Requirement / 
Columns: ID int NOT NULL, CompanyID int, ActivityID int, ErmsActivityTypeID int, DescriptionEn varchar(250), DescriptionAr nvarchar(100), Mandetory bit

## ErmsActivityTypes  (rows in demo: 8, SetupTableFlag)
Screens: Activity Types / أنواع النشاط
Columns: ID int NOT NULL, CompanyID int NOT NULL, DescriptionEn nvarchar(1000), DescriptionAr nvarchar(1000), ProjectID int

## ErmsEducationalLevels  (rows in demo: 5, SetupTableFlag)
Screens: Educational Levels / المستويات التعليمية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(500), Note nvarchar(500)

## ErmsEvaluationForm  (rows in demo: 0)
Screens: Evaluation Forms / 
Columns: ID int NOT NULL, CompanyID int, TransactionDate datetime, EvaluationStatusID varchar(50), ProjectID int, ErmsActivityTypeID int, DescriptionEn varchar(-1), DescriptionAr varchar(-1), QuestionTypeID varchar(50), Question1 varchar(50), Question2 varchar(50), Question3 varchar(50), Question4 varchar(50), Question5 varchar(50), Question6 varchar(50), Question7 varchar(50), Question8 varchar(50), Question9 varchar(50), Question10 varchar(50), Question11 varchar(50), Question12 varchar(50), Question13 varchar(50), Question14 varchar(50), Question15 varchar(50), Question16 varchar(50), Question17 varchar(50), Question18 varchar(50), Question19 varchar(50), Question20 varchar(50), Question21 varchar(50), Question22 varchar(50), Question23 varchar(50), Question24 varchar(50), Question25 varchar(50), Question26 varchar(50), Question27 varchar(50), Question28 varchar(50), Question29 varchar(50), Question30 varchar(50), Question31 varchar(50), Question32 varchar(50), Question33 varchar(50), Question34 varchar(50), Question35 varchar(50), Question36 varchar(50), Question37 varchar(50), Question38 varchar(50), Question39 varchar(50), Question40 varchar(50), Question41 varchar(50), Question42 varchar(50), Question43 varchar(50), Question44 varchar(50), Question45 varchar(50), Question46 varchar(50), Question47 varchar(50), Question48 varchar(50), Question49 varchar(50), Question50 varchar(50), CreatedUser int NOT NULL, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(100)

## ErmsEvaluationFormQuestionTypes  (rows in demo: 2, SetupTableFlag)
Screens: ErmsEvaluationFormQuestionTypes / 
Columns: ID varchar(50) NOT NULL, DescriptionEn varchar(50), DescriptionAr varchar(50)

## ErmsEvaluationParticipantFormStatus  (rows in demo: 5, SetupTableFlag)
Screens: ErmsEvaluationParticipantFormStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color varchar(50), DescriptionEn varchar(50), DescriptionAr nvarchar(100)

## ErmsEvaluationParticipantStatusTrans  (rows in demo: 0)
Screens: ErmsEvaluationParticipantStatusTrans / 
Columns: ID int NOT NULL, CompanyID int, EvaluationID int, ParticipantID int, FormStatusID varchar(50), ParticipantNameAr nvarchar(100), ParticipantNameEn varchar(50), PreEvaluationID int, PostEvaluationID int, NationalID varchar(50), SecurityNumberID varchar(50), IsCalculated bit, ValidateCheck bit, ValidateNote nvarchar(100)
Links: EvaluationID -> ErmsEvaluationForm.ID; PostEvaluationID -> ErmsPostEvaluationImport.ID; PreEvaluationID -> ErmsPreEvaluationImport.ID

## ErmsEvaluationResultTrans  (rows in demo: 0)
Screens: ErmsEvaluationResultTrans / 
Columns: ID int NOT NULL, CompanyID int, EvaluationAnalysisResults varchar(50), Value int, EvaluationID int

## ErmsEvaluationStatus  (rows in demo: 0, SetupTableFlag)
Screens: ErmsEvaluationStatus / 
Columns: ID varchar(50), CompanyID int, DescriptionEn varchar(50), DescriptionAr varchar(50), Color varchar(50)

## ErmsInstitutionCard  (rows in demo: 0, MasterTableFlag)
Screens: Company Card / بطاقة الشركة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransactionDate datetime, InstitutionNameAr nvarchar(500), InstitutionNameEn varchar(250), InstitutionID varchar(50), SectorTypeID int, InstitutionAddress nvarchar(500), CountryID varchar(50), CityID varchar(50), InstitutionEmail nvarchar(500), InstitutionFax nvarchar(500), InstitutionPhone nvarchar(500), Municiapility nvarchar(100), EmployerFormTemplateID int, InstitutionEmployeeNumber decimal(18,6), InstitutionEmployeeNumberPartTime decimal(18,6), WomanWorkingNumber decimal(18,6), EmployeeSpecialNeeds decimal(18,6), RecruitTypesInCompany int, ContractTypesInComapny int, Location nvarchar(100), ProjectID int, CBO bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## ErmsInstitutionCardBranchContact  (rows in demo: 0)
Screens: ErmsInstitution Card Contact / 
Columns: ID int NOT NULL, CompanyID int, Name nvarchar(500), RoleID int, Mobile varchar(50), Email varchar(250), InstitutionID int
Links: InstitutionID -> ErmsInstitutionCard.ID

## ErmsInstitutionCardBranchTrans  (rows in demo: 0)
Screens: ErmsInstitutionCardBranchTrans / 
Columns: ID int NOT NULL, CompanyID int, BranchesName nvarchar(500), BranchAddress nvarchar(500), BranchCountry nchar(20), BranchCity nchar(20), InstitutionID int
Links: InstitutionID -> ErmsInstitutionCard.ID

## ErmsInstitutionCardCheckList  (rows in demo: 0)
Screens: Institution Card CheckList / قائمة التحقق من بطاقة المؤسسة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), TemplateID int

## ErmsInstitutionCardEmployerForm  (rows in demo: 0)
Screens: ErmsInstitutionCardEmployerFom / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr varchar(50), Yes bit, No bit, InstitutionID int, Note varchar(50), InstitutionCheckListID int, TemplateID int
Links: InstitutionID -> ErmsInstitutionCard.ID; InstitutionCheckListID -> ErmsInstitutionCardCheckList.ID

## ErmsInstitutionCardEmployerFormTemplate  (rows in demo: 0)
Screens: Institution Card Employer Form Template / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100)

## ErmsInstitutionCardJobOpportunities  (rows in demo: 0)
Screens: Job Opprtunities / فرص تشغيليه
Columns: ID int NOT NULL, CompanyID int, InstitutionID int, JobRoleID int, ExactProfessionDescription nvarchar(-1), GenderID int, NationalityID varchar(50), SalaryRangeStart decimal(18,6), SalaryRangeEnd decimal(18,6), WorkingHours decimal(18,6), SocialSecurity bit, Insurance bit, NumberOfParticipants int, NumberOfContractedParticipants int, RemainingParticipants int, TrainingDuration decimal(18,6), TotalTraineerRecruitment int, Areas Of Outreach varchar(50), Notes varchar(-1)
Links: InstitutionID -> ErmsInstitutionCard.ID

## ErmsInstitutionCardNationalityTrans  (rows in demo: 0)
Screens: Erms Company Nationalites / 
Columns: ID int NOT NULL, CompanyID int, EmployeesNationalityID varchar(50), NumberOfNationalities int, InstitutionID int

## ErmsInstitutionContractTypes  (rows in demo: 4, SetupTableFlag)
Screens: Institution Contract Types / أنواع عقود المؤسسة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ErmsInstitutionRecruitmentTypes  (rows in demo: 3, SetupTableFlag)
Screens: Company Recruitment Types / أنواع التوظيف في المؤسسة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ErmsInterviewCheckList  (rows in demo: 0)
Screens: Interview Check List / 
Columns: ID int NOT NULL, CompanyID int, InterviewID int, TemplateID int, TemplateCheckListID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Yes bit, No bit
Links: InterviewID -> ErmsInterviews.ID; TemplateID -> ErmsInterviewTemplate.ID; TemplateCheckListID -> ErmsInterviewTemplateCheckList.ID

## ErmsInterviewTemplate  (rows in demo: 0)
Screens: Interview Template / نموذج المقابله
Columns: ID int NOT NULL, InterviewTypeID varchar(50), CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), DefaultFlag bit, ActiveFlag bit, CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## ErmsInterviewTemplateCheckList  (rows in demo: 0)
Screens: Interview Template CheckList / قائمة التحقق من قالب المقابلة
Columns: ID int NOT NULL, DescriptionEn varchar(250), DescriptionAr nvarchar(500), TemplateID int, CompanyID int

## ErmsInterviewTypes  (rows in demo: 5, SetupTableFlag)
Screens: Interview Types / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## ErmsInterviews  (rows in demo: 0)
Screens: Interviews / المقابلات
Columns: ID int NOT NULL, CompanyID int, ParticipantID int, ProjectID int, InterviewDate datetime, InterviewStatusID varchar(50), InterviewTemplateID int, InterviewTypeID varchar(50), InterviewResultID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NationalityID varchar(50), NationalID varchar(50), SecurityNumberID varchar(50), BirthDate datetime, ParticipantAddress varchar(250), PhoneNumber varchar(50), MaritalStatusID int, GenderID int, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: InterviewTemplateID -> ErmsInterviewTemplate.ID; InterviewTypeID -> ErmsInterviewTypes.ID; ParticipantID -> ErmsParticipants.ID; ProjectID -> ProjectTable.ID

## ErmsMajorsTable  (rows in demo: 0, MasterTableFlag)
Screens: Majors Table / جدول التخصصات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100)

## ErmsMaritalParentStatus  (rows in demo: 4, SetupTableFlag)
Screens: Marita Parent Status / الحالة الزوجية للأبوين
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ErmsParameters  (rows in demo: 1, SetupTableFlag)
Screens: Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, ParticipantProjectEnrolledSeqID int, InstitutionEmployerCardSeqID int, ParticipantSeqID int, TrainerSeq int, ParticipantContractSeq int, ProjectCheckListSeq int, TrainersInvoiceSeq int

## ErmsParametersActivitySeq  (rows in demo: 0)
Screens: ErmsParametersActivitySeq / 
Columns: ID int NOT NULL, CompanyID int, ProjectID int, SeqID varchar(50), ParameterID int

## ErmsParticipantApplicationForms  (rows in demo: 0)
Screens: Participant Application Forms / 
Columns: ID int NOT NULL, CompanyID int, ParticipantID int, ParticipantCheckListID int, TemplateID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), Yes bit, No bit, NotApplicable bit, Note nvarchar(100)
Links: ParticipantCheckListID -> ErmsParticipantCheckList.ID; ParticipantID -> ErmsParticipants.ID

## ErmsParticipantApplicationFormsTemplate  (rows in demo: 0)
Screens: Participant Application Forms Template / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100)

## ErmsParticipantCheckList  (rows in demo: 0)
Screens: Participant Check List / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500), TemplateID int

## ErmsParticipantContracts  (rows in demo: 0)
Screens: Participant Contracts / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ParticipantID int, InstitutionCardID int, ProjectID int, TransactionDate datetime, TransactionStatusID varchar(50), DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NationalID varchar(50), NationalityID varchar(5), SocialSecurityID int, JobRoleID int, GenderID int, DateOfBirth datetime, MaritalStatusID int, ContractNo varchar(50), ContractDuration int, ContractDurationID int, ContractStartDate datetime, ContractEndDate datetime, BasicSalary decimal(18,6), WorkingHours decimal(18,2), CreatedUser int, CreatedDate datetime

## ErmsParticipantContractsVolunters  (rows in demo: 0)
Screens: Participant Contracts Volunters / 
Columns: ID int NOT NULL, CompanyID int, CashFlowStart datetime, CashFlowEnd datetime, CashFlowMonth varchar(50), NumberOfWorkingHours varchar(50), CashFlowAmountJD varchar(50), ContractID int

## ErmsParticipantDropOut  (rows in demo: 0)
Screens: Participant DropOut / انسحاب المشارك
Columns: ID int NOT NULL, CompanyID int, TransactionStatusID varchar(50), WithdrawnDate datetime, ProjectID int, ParticipantID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Reason varchar(50), BlockUser bit, CreatedUser int, CreatedDate datetime, Note varchar(-1)

## ErmsParticipantEvaluationLogs  (rows in demo: 0)
Screens: Participant Evaluation Logs / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(-1), DescriptionAr varchar(-1), PreEvaluationDate datetime, PostEvaluationDate datetime, EvaluationID int, ParticipantID int

## ErmsParticipantExperience  (rows in demo: 0)
Screens: Participant Experience / 
Columns: ID int NOT NULL, CompanyID int, ParticipantID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), StartDate datetime, EndDate datetime, Location varchar(250), CompanyIndustry int, CompanyName nvarchar(500), Note nvarchar(1000)
Links: ParticipantID -> ErmsParticipants.ID

## ErmsParticipantFamilyInfo  (rows in demo: 0)
Screens: Participant Family Info / 
Columns: ID int NOT NULL, CompanyID int, ParticipantID int, FullNameEn nvarchar(500), FullNameAr nvarchar(500), GenderID int, Disability bit, DisabilityDescription nvarchar(500), DateOfBirth date
Links: ParticipantID -> ErmsParticipants.ID

## ErmsParticipantLogStatus  (rows in demo: 0, SetupTableFlag)
Screens: ErmsParticipantLogStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100)

## ErmsParticipantLogs  (rows in demo: 0)
Screens: Erms Participant Logs / تتبع المشاركين
Columns: ID int NOT NULL, CompanyID int, ParticipantID int, StatusID varchar(250), LogDate datetime, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ErmsActivityTypeID int, ActivityStartDate datetime, ActivityEndDate datetime, ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, Note nvarchar(3000)

## ErmsParticipantProjectEnrolled  (rows in demo: 0)
Screens: Participant Project Enrolled / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), EnrolledDate datetime, EnrolledStatusID varchar(50), ProjectID int, ParticipantID int, ParticipantInterviewID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: EnrolledStatusID -> ErmsParticipantProjectEnrolledStatus.ID; ParticipantID -> ErmsParticipants.ID; ProjectID -> ProjectTable.ID

## ErmsParticipantProjectEnrolledStatus  (rows in demo: 6, SetupTableFlag)
Screens: Participant Project Enrolled Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), Color int

## ErmsParticipantStatus  (rows in demo: 7, SetupTableFlag)
Screens: ErmsParticipantStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Color int

## ErmsParticipantSummaryRpt  (rows in demo: 0)
Screens: Erms Participant Summary Prerequisit / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(100), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Projects varchar(250), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), Participants varchar(250), ParticipantsDescriptionEn nvarchar(500), ParticipantsDescriptionAr nvarchar(500), Activities varchar(250), ActivitiesDescriptionEn nvarchar(500), ActivitiesDescriptionAr nvarchar(500), CountryID varchar(250), CountryDescriptionEn nvarchar(500), CountryDescriptionAr nvarchar(500), CityID varchar(250), CityDescriptionEn nvarchar(500), CityDescriptionAr nvarchar(500), Nationalities varchar(250), NationalitiesDescriptionEn nvarchar(500), NationalitiesDescriptionAr nvarchar(500), Genders varchar(250), GendersDescriptionEn nvarchar(500), GendersDescriptionAr nvarchar(500), MaritalStatusID varchar(250), MaritalStatusDescriptionEn nvarchar(100), MartitalStatuesDescriptionAr nvarchar(100), LogStatus varchar(250), LogStatusDescriptionEn nvarchar(500), LogStatusDescriptionAr nvarchar(500), Disability bit

## ErmsParticipantSummaryTemp  (rows in demo: 0)
Screens: Erms Participant Summary / 
Columns: ID int NOT NULL, CompanyID int, RptID int, ParticipantID int, FullNameEn nvarchar(500), FullNameAr nvarchar(500), ProjectID varchar(250), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), GenderID int, GenderDescriptionEn varchar(50), GenderDescriptionAr varchar(50), MaritalStatusID int, MaritalStatusDescriptionEn varchar(50), MartitalStatuesDescriptionAr varchar(50), CountryID varchar(50), CountryDescriptionEn varchar(50), CountryDescriptionAr varchar(50), CityID int, CityDescriptionEn varchar(50), CityDescriptionAr varchar(50), NationalityID varchar(50), NationalityDescriptionEn varchar(50), NationalityDescriptionAr varchar(50), ActivityID int, ActivityDescriptionEn varchar(50), ActivityDescriptionAr varchar(50), LogStatusID varchar(250), SumofEnrolled int, SumOfGraduated int, SumOfDroupOut int, SumOfEmployed int
Links: RptID -> ErmsParticipantSummaryRpt.ID

## ErmsParticipants  (rows in demo: 0, MasterTableFlag)
Screens: Participants / المشاركين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ParticipantStatusID varchar(50), ParticipantDate datetime, FullNameEn nvarchar(500), FullNameAr nvarchar(500), NationalityID varchar(5), NationalID varchar(50), SecurityNumberID nvarchar(100), MaritalStatusID int, ReligionID int, GenderID int, CountryID varchar(5), CityID varchar(5), BirthDate datetime, Address nvarchar(-1), AlternateMobile varchar(50), Mobile varchar(50), FamilyWorkMember int, MaritalParentStatuesID int, Email nvarchar(100), ProfessionalSector int, EducationalLevel int, UniversityName varchar(50), MajorID int, ApplicationFormTemplateID int, FamilyNumber int, FirstNameEn nvarchar(100), SecondNameEn nvarchar(100), ThirdNameEn nvarchar(100), FamilyNameEn nvarchar(100), FirstNameAr nvarchar(100), ThirdNameAr nvarchar(100), SecondNameAr nvarchar(100), FamilyNameAr nvarchar(100), GraduationDate datetime, Location nvarchar(500), FacebookName nvarchar(100), Disability bit, CreatedDate datetime, CreatedUser int, Note nvarchar(-1)

## ErmsPostEvaluationImport  (rows in demo: 0)
Screens: ErmsPostEvaluationImport / 
Columns: ID int NOT NULL, CompanyID int, EvaluationID int, EvaluationDate datetime, ParticipantID int, ParticipantNameEn varchar(50), ParticipantNameAr nvarchar(100), NationalID varchar(50), SecurityNumberID nvarchar(100), CityID int, Question1 varchar(50), Question2 varchar(50), Question3 varchar(50), Question4 varchar(50), Question5 varchar(50), Question6 varchar(50), Question7 varchar(50), Question8 varchar(50), Question9 varchar(50), Question10 varchar(50), Question11 varchar(50), Question12 varchar(50), Question13 varchar(50), Question14 varchar(50), Question15 varchar(50), Question16 varchar(50), Question17 varchar(50), Question18 varchar(50), Question19 varchar(50), Question20 varchar(50), Question21 varchar(50), Question22 varchar(50), Question23 varchar(50), Question24 varchar(50), Question25 varchar(50), Question26 varchar(50), Question27 varchar(50), Question28 varchar(50), Question29 varchar(50), Question30 varchar(50), Question31 varchar(50), Question32 varchar(50), Question33 varchar(50), Question34 varchar(50), Question35 varchar(50), Question36 varchar(50), Question37 varchar(50), Question38 varchar(50), Question39 varchar(50), Question40 varchar(50), Question41 varchar(50), Question42 varchar(50), Question43 varchar(50), Question44 varchar(50), Question45 varchar(50), Question46 varchar(50), Question47 varchar(50), Question48 varchar(50), Question49 varchar(50), Question50 varchar(50), ParticipantStatusTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: EvaluationID -> ErmsEvaluationForm.ID; ParticipantStatusTransID -> ErmsEvaluationParticipantStatusTrans.ID; ParticipantID -> ErmsParticipants.ID

## ErmsPreEvaluationImport  (rows in demo: 0)
Screens: ErmsPreEvaluationImport / 
Columns: ID int NOT NULL, CompanyID int, EvaluationID int, EvaluationDate datetime, ParticipantID int, ParticipantNameEn varchar(50), ParticipantNameAr nvarchar(100), NationalID varchar(50), SecurityNumberID nvarchar(100), CityID int, Question1 varchar(50), Question2 varchar(50), Question3 varchar(50), Question4 varchar(50), Question5 varchar(50), Question6 varchar(50), Question7 varchar(50), Question8 varchar(50), Question9 varchar(50), Question10 varchar(50), Question11 varchar(50), Question12 varchar(50), Question13 varchar(50), Question14 varchar(50), Question15 varchar(50), Question16 varchar(50), Question17 varchar(50), Question18 varchar(50), Question19 varchar(50), Question20 varchar(50), Question21 varchar(50), Question22 varchar(50), Question23 varchar(50), Question24 varchar(50), Question25 varchar(50), Question26 varchar(50), Question27 varchar(50), Question28 varchar(50), Question29 varchar(50), Question30 varchar(50), Question31 varchar(50), Question32 varchar(50), Question33 varchar(50), Question34 varchar(50), Question35 varchar(50), Question36 varchar(50), Question37 varchar(50), Question38 varchar(50), Question39 varchar(50), Question40 varchar(50), Question41 varchar(50), Question42 varchar(50), Question43 varchar(50), Question44 varchar(50), Question45 varchar(50), Question46 varchar(50), Question47 varchar(50), Question48 varchar(50), Question49 varchar(50), Question50 varchar(50), ParticipantStatusTransID int, ValidateCheck bit, ValidateNote nvarchar(-1)
Links: EvaluationID -> ErmsEvaluationForm.ID; ParticipantStatusTransID -> ErmsEvaluationParticipantStatusTrans.ID; ParticipantID -> ErmsParticipants.ID

## ErmsProfessionalSector  (rows in demo: 9, SetupTableFlag)
Screens: Professional Sector / القطاع المهني
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ErmsProjectCheckList  (rows in demo: 0)
Screens: Project Check List / 
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CheckListStatusID varchar(50), DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), PrepareDate datetime, ProjectID int, CountryID varchar(50), CityID int, CheckListTemplateID int, ActivityID int, ActualTrainingStartDate datetime, ActualTrainingEndDate datetime, CreatedDate datetime, CreatedUser int

## ErmsProjectCheckListStatus  (rows in demo: 0, SetupTableFlag)
Screens: ErmsProjectCheckListStatus / 
Columns: ID varchar(50), CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), Color int

## ErmsProjectCheckListTemplate  (rows in demo: 0)
Screens: ErmsProjectCheckListTemplate / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), ProjectID int

## ErmsProjectCheckListTemplateTrans  (rows in demo: 0)
Screens: ErmsProjectCheckListTemplateTrans / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), TemplateID int

## ErmsProjectCheckListTemplateTransDetails  (rows in demo: 0)
Screens: ErmsProjectCheckListTemplateTransDetails / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), TemplateTransID int, TemplateID int

## ErmsProjectCheckListTrans  (rows in demo: 0)
Screens: ErmsProjectCheckListTrans / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), EmpID int, Available bit, NotAvailable bit, FollowUpDate datetime, ImplmentDate datetime, AuditingDate datetime, CheckListID int, CheckListTemplateTransID int, Note varchar(250)

## ErmsProjectCheckListTransDetails  (rows in demo: 0)
Screens: ErmsProjectCheckListTransDetails / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), EmpID int, Available bit, NotAvailable bit, FollowUpDate datetime, ImplmentDate datetime, AuditingDate datetime, CheckListID int, CheckListTransID int, Note varchar(250)

## ErmsSectorTypes  (rows in demo: 4, SetupTableFlag)
Screens: Sector Types / انواع القطاعات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ErmsSocialMediaTypes  (rows in demo: 3, SetupTableFlag)
Screens: Social Media Types / انواع مواقع التواصل الاجتماعي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## ErmsTopics  (rows in demo: 0, MasterTableFlag)
Screens: Topics / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100)

## ErmsTrainerLevels  (rows in demo: 0)
Screens: Trainer Levels / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr varchar(50)

## ErmsTrainerStatus  (rows in demo: 2, SetupTableFlag)
Screens: ErmsTrainerStatus / 
Columns: ID varchar(50), CompanyID int, DescriptionEn nvarchar(100), DescriptionAr nvarchar(100), Color int

## ErmsTrainersCertificate  (rows in demo: 0)
Screens: ErmsTrainersCertificate / 
Columns: ID int NOT NULL, CompanyID int, TrainerID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), SkillLevelID int, ExperienceYearsID int, LastUsedID int

## ErmsTrainersCourses  (rows in demo: 0)
Screens: ErmsTrainersCourses / 
Columns: ID int NOT NULL, CompanyID int, TopicID int, TrainerID int

## ErmsTrainersExperience  (rows in demo: 0)
Screens: ErmsTrainersExperience / 
Columns: ID int NOT NULL, CompanyID int, TrainerID int, DescriptionAr nvarchar(500), DescriptionEn nvarchar(500), StartDate datetime, EndDate datetime, Location varchar(250), Address nvarchar(500), CompanyIndustry int, CompanyName nvarchar(500), Note nvarchar(1000)

## ErmsTrainersInvoice  (rows in demo: 0)
Screens: Trainers Invoice / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100), Code varchar(50), TransactionDate datetime, InvoiceStatusID varchar(50), TrainerID int, Projects varchar(250), Topics varchar(250), Activities varchar(250), Countries varchar(250), Cities varchar(250), PONumber int, CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), TotalTrainingFees decimal(18,6), TotalFocusInterviewsAmount decimal(18,6), TotalAcomendationAmount decimal(18,6), TotalOther decimal(18,6), TotalPreperationFees decimal(18,6), TotalTransportationAllowanceAmount decimal(18,6), TotalPaymentAmount decimal(18,6), TotalMainCurrencyTrainingFees decimal(18,6), TotalMainCurrencyFocusInterviewsAmount decimal(18,6), TotalMainCurrencyAcomendationAmount decimal(18,6), TotalMainCurrencyOther decimal(18,6), TotalMainCurrencyPreperationFees decimal(18,6), TotalMainCurrencyTransportationAllowanceAmount decimal(18,6), TotalMainCurrencyPaymentAmount decimal(18,6), CreatedDate datetime, CreatedUser int, Note varchar(250)

## ErmsTrainersInvoiceStatus  (rows in demo: 4, SetupTableFlag)
Screens: ErmsTrainersInvoiceStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID varchar(50), DescriptionEn varchar(50), DescriptionAr nvarchar(100), Color int

## ErmsTrainersInvoiceTrans  (rows in demo: 0)
Screens: ErmsTrainersInvoiceTrans / 
Columns: ID int NOT NULL, CompanyID int, ActivityID int, ProjectID int, TrainerID int, TopicID int, Date datetime, TimeTypeID varchar(50), StartTime datetime, EndTime datetime, CountryID varchar(50), CityID int, Location varchar(50), TopicTrainingHours decimal(18,6), HourlyCurrentRate decimal(18,6), TrainingFees decimal(18,6), FocusInterviewsNumber decimal(18,6), FocusInterviewsRate decimal(18,6), FocusInterviewsAmount decimal(18,6), AcomendationNumber decimal(18,6), AcomendationRate decimal(18,6), AcomendationAmount decimal(18,6), Other decimal(18,6), PreperationFees decimal(18,6), TransportationAllowanceAmount decimal(18,6), PaymentAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(50), ExchangeRate decimal(18,6), MainCurrencyTrainingFees decimal(18,6), MainCurrencyFocusInterviewsAmount decimal(18,6), MainCurrencyAcomendationAmount decimal(18,6), MainCurrencyOther decimal(18,6), MainCurrencyPreperationFees decimal(18,6), MainCurrencyTransportationAllowanceAmount decimal(18,6), MainCurrencyPaymentAmount decimal(18,6), Selected bit, ReferenceTableName varchar(250), ReferenceTableRecordID int, TrainerInvoiceID int

## ErmsTrainersSummaryRpt  (rows in demo: 0)
Screens: Erms Trainers Summary Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(100), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, Projects varchar(250), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), Trainers varchar(250), TrainersDescriptionEn nvarchar(500), TrainersDescriptionAr nvarchar(500), Activities varchar(250), ActivitiesDescriptionEn nvarchar(500), ActivitiesDescriptionAr nvarchar(500), CountryID varchar(250), CountryDescriptionEn nvarchar(500), CountryDescriptionAr nvarchar(500), CityID varchar(250), CityDescriptionEn nvarchar(500), CityDescriptionAr nvarchar(500)
Links: ID -> ErmsTrainersSummaryRpt.ID

## ErmsTrainersSummaryTemp  (rows in demo: 0)
Screens: Erms Trainers Summary / 
Columns: ID int NOT NULL, CompanyID int, RptID int, TrainerID int, TrainerNameAr nvarchar(100), TrainerNameEn varchar(50), ProjectID varchar(250), ProjectDescriptionEn nvarchar(500), ProjectDescriptionAr nvarchar(500), ActivityID int, ActivityDescriptionEn varchar(50), ActivityDescriptionAr varchar(50), TopicID int, TopicDescriptionEn varchar(50), TopicDescriptionAr varchar(50), TrainingHours int, TotalPaymentAmount int, InvoiceCode varchar(50), PONumber varchar(50), TransactionDate datetime
Links: RptID -> ErmsTrainersSummaryRpt.ID

## ErmsTrainersTable  (rows in demo: 0, MasterTableFlag)
Screens: Trainers / المدربين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TrainerStatusID varchar(50), TransactionDate datetime, TrainerNameAr nvarchar(100), TrainerNameEn varchar(50), CountryID varchar(10), CityID varchar(10), EducationalLevelID varchar(50), TrainerLevelID int, MajorID int, HourlyCurrentRate decimal(18,4), TrainingHours int, FreeHours int, GenderID int, MobilePhone varchar(50), Email varchar(50), CreatedUser int, CreatedDate datetime

## ErmsTransactionStatus  (rows in demo: 3, SetupTableFlag)
Screens: ErmsTransactionStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## ErmsUniversityTable  (rows in demo: 0, MasterTableFlag)
Screens: University Table / جدول الجامعة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(50), DescriptionAr nvarchar(100)

## ErmsUsers  (rows in demo: 0, MasterTableFlag)
Screens: Erms Users / 
Columns: ID int NOT NULL, CompanyID int, LanguageID int, Active bit, UserName nvarchar(500), NationalityID varchar(5), DateOfBirth datetime, GenderID int, Email varchar(255), Mobile varchar(30), Password nvarchar(100), SentEmailDate datetime, SentEmailCode varchar(30), SentSMSDate datetime, SentSMSCode varchar(30), CreatedDate datetime, CreatedSource varchar(50), CustID int, Note text

## Procedures
ErmsAbsenceWorkshop_Clear
ErmsAbsenceWorkshop_Create
ErmsAbsenceWorkshop_Fetch
ErmsAbsenceWorkshop_FinalApprove
ErmsCvMatchingRpt_Create
ErmsGraduateWorkshop_Clear
ErmsGraduateWorkshop_Create
ErmsGraduateWorkshop_Fetch
ErmsGraduateWorkshop_FinalApprove
ErmsInstitutionCard_Create
ErmsInterviews_Accepted
ErmsInterviews_Create
ErmsInterviews_Rejected
ErmsInterviews_Schedule
ErmsParticipationRequest_Create
ErmsWorkShop_Clear
ErmsWorkShop_Create
ErmsWorkShop_Fetch
ErmsWorkShop_FinalApprove
ErmsWorkShop_FirstApprove
ErmsWorkShop_Reject
