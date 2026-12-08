# Triosuite module: LMS

Tables: 15 · procedures: 0

## LmsCourseLessons  (rows in demo: 0)
Screens: Course Lessons / دروس الدورة
Columns: ID int NOT NULL, CompanyID int, CourseID int, UnitID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Active bit, Note varchar(255)

## LmsCourseStatus  (rows in demo: 5, SetupTableFlag)
Screens: Course Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color int, Note varchar(255)

## LmsCourses  (rows in demo: 0, MasterTableFlag)
Screens: Courses / الدورات
Columns: ID int NOT NULL, CompanyID int, CourseStatusID varchar(50), PackageID int, SubjectID int, DescriptionEn varchar(255), DescriptionAr varchar(255), StartDate datetime, EndDate datetime, InstructorID int, CountryID int, CityID int, Address varchar(255), Note varchar(255), CreatedUser int, CreatedDate datetime, PreReqCourseID int

## LmsPackageDetails  (rows in demo: 0)
Screens: Package Details / تفاصيل الحزم
Columns: ID int NOT NULL, CompanyID int, Active bit, PackageID int, Seq int, SubjectID int, CourseID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Note varchar(255)

## LmsPackages  (rows in demo: 0, MasterTableFlag)
Screens: Packages / الحزم
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn varchar(255), DescriptionAr varchar(255), AllowDirectRegistration bit, LmsQuizID int, Note varchar(255), CreatedUser int, CreatedDate datetime

## LmsQuiz1  (rows in demo: 0)
Screens: Design Quiz / تصميم الاختبار
Columns: ID int NOT NULL, CompanyID int, WhichSystem varchar(255), ReferenceTableName varchar(250), ReferenceTableRecordID int, CreatedUser int, CreatedDate datetime, ExplainYourSelf varchar(255), CarLicense bit

## LmsQuiz2  (rows in demo: 0)
Screens: SQL Quiz / اختبار SQL
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255)

## LmsQuizzes  (rows in demo: 0, MasterTableFlag)
Screens: Quizzes / الاختبارات القصيرة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Active bit, LinkedMenuID int, Note varchar(255), CreatedUser int, CreatedDate datetime

## LmsRegistrationLessons  (rows in demo: 0)
Screens: Registration Lessons / دروس التسجيل
Columns: ID int NOT NULL, CompanyID int, RegistrationID int, UnitID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Active bit, Note varchar(255)

## LmsRegistrationStatus  (rows in demo: 5, SetupTableFlag)
Screens: LmsRegistrationStatus / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Color int, Note varchar(255)

## LmsRegistrations  (rows in demo: 0, MasterTableFlag)
Screens: Registrations / التسجيلات
Columns: ID int NOT NULL, CompanyID int, RegistrationStatusID varchar(50), UserID int, PackageID int, SubjectID int, CourseID int, DescriptionEn varchar(255), DescriptionAr varchar(255), StartDate datetime, EndDate datetime, Note varchar(255), CreatedUser int, CreatedDate datetime

## LmsSubjectCategories  (rows in demo: 4, SetupTableFlag)
Screens: Subject Categories / تصنيفات المواد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Note varchar(255)

## LmsSubjectLessons  (rows in demo: 0)
Screens: Subject Lessons / دروس المواد
Columns: ID int NOT NULL, CompanyID int, SubjectID int, UnitID int, Seq int, DescriptionEn varchar(255), DescriptionAr varchar(255), Active bit, Note varchar(255)

## LmsSubjectUnits  (rows in demo: 2, SetupTableFlag)
Screens: Subject Units / وحدات المواد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), Note varchar(255)

## LmsSubjects  (rows in demo: 0, MasterTableFlag)
Screens: Subjects / المواد
Columns: ID int NOT NULL, CompanyID int, Active bit, SubjectCategoryID int, DescriptionEn varchar(255), DescriptionAr varchar(255), InstructorID int, AllowDirectRegistration bit, SubjectDescriptionEn varchar(-1), SubjectDescriptionAr varchar(-1), Note varchar(255), CreatedUser int, CreatedDate datetime

## Procedures

