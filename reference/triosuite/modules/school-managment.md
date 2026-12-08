# Triosuite module: School Managment

Tables: 34 · procedures: 14

## SchoolAcademicYear  (rows in demo: 1, SetupTableFlag)
Screens: Academic Year / العام الدراسي
Columns: ID int NOT NULL, CompanyID int, AcademicYearDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), IsActive bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolAnnouncement  (rows in demo: 0, MasterTableFlag)
Screens: School Announcement / اعلانات المدرسة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AnnouncementDate datetime, AnnouncementStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AssignedtoUserGroup varchar(255), AnnouncementDescription nvarchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## SchoolAnnouncementStatus  (rows in demo: 2, SetupTableFlag)
Screens: Announcement Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SchoolClasses  (rows in demo: 0, MasterTableFlag)
Screens: Classes / الشعب
Columns: ID int NOT NULL, CompanyID int, GradeID int, DepartmentID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SupervisorID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolCourses  (rows in demo: 0, MasterTableFlag)
Screens: Courses / الدورات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SchoolID int, DepartmentID int, GradeID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolDepartments  (rows in demo: 0, MasterTableFlag)
Screens: Departments / الأقسام
Columns: ID int NOT NULL, CompanyID int, SchoolID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolExamStatus  (rows in demo: 8, SetupTableFlag)
Screens: Exam Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SchoolExams  (rows in demo: 0, MasterTableFlag)
Screens: Exams / الامتحانات; My Exams / اختباراتي
Columns: ID int NOT NULL, CompanyID int, ExamStatusID varchar(50), ExameDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, SchoolID int, DepartmentsID int, GradeID int, ClassID int, CourseID int, TeacherID int, StartTime datetime, EndTime datetime, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolFamilyRelationType  (rows in demo: 5, SetupTableFlag)
Screens: Family Relation Type / 
Columns: ID int NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Notes nvarchar(500)

## SchoolFeesType  (rows in demo: 4, SetupTableFlag)
Screens: Fees Type / نوع الرسوم
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CustInvoiceTransTypesID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolGrades  (rows in demo: 0, MasterTableFlag)
Screens: Grades / الدرجات
Columns: ID int NOT NULL, CompanyID int, DepartmentID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolLessonLogs  (rows in demo: 0)
Screens: Lessons Logs / تسجيلات الدروس
Columns: ID int NOT NULL, CompanyID int, StatusID varchar(50), Time datetime, StudentID int, TeacherID int, LessonID int, Date date

## SchoolLessonStudents  (rows in demo: 0)
Screens: Lesson Students / 
Columns: ID int NOT NULL, CompanyID int, StudentID int, CheckIn datetime, LessonDate date, LessonID int

## SchoolLessons  (rows in demo: 0, MasterTableFlag)
Screens: Lessons / الدروس; My Lessons / دروسي; My Lessons / دروسي
Columns: ID int NOT NULL, CompanyID int, LessonsStatusID varchar(50), LessonDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, SchoolID int, DepartmentsID int, GradeID int, ClassID int, CourseID int, TeacherID int, StartTime datetime, EndTime datetime, RecordSession bit, AllowStudentVideo bit, CreatedUser int, CreatedDate datetime, TimeTableID int, Note nvarchar(-1)

## SchoolLessonsStatus  (rows in demo: 4, SetupTableFlag)
Screens: Lesson Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SchoolParameter  (rows in demo: 1, SetupTableFlag)
Screens: Parameters / المتغيرات
Columns: ID int NOT NULL, CompanyID int, StudentSeqID int, ApplicantSeqID int, StudentFamilySeq int

## SchoolQuizzes  (rows in demo: 0, MasterTableFlag)
Screens: Quizzes / الاختبارات القصيرة; My Quizzes / اختباراتي القصيرة
Columns: ID int NOT NULL, CompanyID int, QuizeStatusID varchar(50), QuizeDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), AcademicYearID int, SemesterID int, SchoolID int, DepartmentsID int, GradeID int, ClassID int, CourseID int, TeacherID int, Question1 nvarchar(510), Answer1 nvarchar(510), Question2 nvarchar(510), Answer2 nvarchar(510), CreatedUser int, CreatedDate datetime

## SchoolRegistration  (rows in demo: 0, MasterTableFlag)
Screens: School Registration / التسجيل في المدرسة
Columns: ID int NOT NULL, CompanyID int, ApplicantCode varchar(255), RegistrationStatusID varchar(50), RegistrationDate datetime, StudentID int, DescriptionEn varchar(255), DescriptionAr varchar(255), AcademicYearID int, SemesterID int, SchoolID int, DepartmentID int, GradeID int, ClassID int, SupervisorID int, LedgerVoucherID varchar(50), StudentPaymentTermID int, CreatedDate datetime, CreatedUser int, PostedUser int, PostedDate datetime, Note varchar(255)

## SchoolRegistrationPrices  (rows in demo: 2, SetupTableFlag)
Screens: Registration Prices / أسعار التسجيل
Columns: ID int NOT NULL, CompanyID int, IsActive bit, FeesTypeID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Amount decimal(18,4), CurrencyID varchar(255), AcademicYearID int, SemesterID int, SchoolID int, DepartmentsID int, GradeID int, ClassID int, CreatedUser int, CreatedDate datetime, Note varchar(255)

## SchoolRegistrationStatus  (rows in demo: 4, SetupTableFlag)
Screens: Registration Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SchoolRegistrationTrans  (rows in demo: 0)
Screens: School Registration / التسجيل في المدرسة
Columns: ID int NOT NULL, CompanyID int, RegistrationID int, RegistrationPricesID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), Amount decimal(18,4), CurrencyID nvarchar(8)

## SchoolSemester  (rows in demo: 0, MasterTableFlag)
Screens: Semester / الفصل الدراسي
Columns: ID int NOT NULL, CompanyID int, SemesterDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterTypeID varchar(50), SemesterStartDate datetime, SemesterEndDate datetime, IsActive bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolSemesterType  (rows in demo: 2, SetupTableFlag)
Screens: Semester Type / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SchoolStudentFamily  (rows in demo: 0, MasterTableFlag)
Screens: Student Family / عائلة الطالب
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), FamilyDate date, FamilyStatusID varchar(255), RelationTypeID varchar(50), FirstNameEn varchar(255), SecondNameEn varchar(255), ThirdNameEn varchar(255), FamilyNameEn varchar(255), DescriptionEn nvarchar(510), FirstNameAr varchar(255), SecondNameAr varchar(255), ThirdNameAr varchar(255), FamilyNameAr varchar(255), DescriptionAr nvarchar(500), CustID int, CustGroupID int, FamilyPostingProfile int, FamilyUserID int, FamilyPaymentTermID int, FamilyReceiptMethodID int, Address varchar(255), Mobile varchar(50), Email varchar(50)

## SchoolStudentFamilyStatus  (rows in demo: 3, SetupTableFlag)
Screens: Student Family Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500)

## SchoolStudentLogs  (rows in demo: 0)
Screens: Student Logs / تسجيلات الطالب
Columns: ID int NOT NULL, CompanyID int, SystemLog bit, StatusID varchar(250), StudentID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, GradeID int, ClassID nchar(20), Note nvarchar(3000), CreatedUser int, CreatedDate datetime, LogDate datetime

## SchoolStudentsStatus  (rows in demo: 5, SetupTableFlag)
Screens: Students Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(500)

## SchoolStudentsTable  (rows in demo: 0, MasterTableFlag)
Screens: Students / الطلاب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StudentStatusID varchar(50), StudentDate datetime, FirstNameEn varchar(255), SecondNameEn varchar(255), ThirdNameEn varchar(255), FamilyNameEn varchar(255), FullNameEn nvarchar(510), FirstNameAr varchar(255), SecondNameAr varchar(255), ThirdNameAr varchar(255), FamilyNameAr varchar(255), FullNameAr nvarchar(500), NationalID varchar(50), GenderID int, DateOfBirth datetime, NationallityID varchar(250), BloodType int, StudentPhoto varbinary, Telephone1 varchar(255), Telephone2 varchar(255), Address varchar(255), Email varchar(255), CustID int, StudentUserID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(255), FamilyID int

## SchoolTable  (rows in demo: 0, MasterTableFlag)
Screens: Schools / المدارس
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ParentID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolTimeAttendanceRpt  (rows in demo: 0)
Screens: Time Attendace Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), AcademicYearID int, SemesterID int, SchoolID int, DepartmentsID int, GradeID int, ClassID int, CourseID int, LessonID int, TeacherID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolTimeAttendanceTemp  (rows in demo: 0)
Screens: SchoolTimeAttendanceTemp / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), GradeID int, ClassID int, CourseID int, LessonID int, TeacherID int, CheckIn datetime, CourseStartTime datetime, CourseEndTime datetime

## SchoolTimeTable  (rows in demo: 0, MasterTableFlag)
Screens: Classes Schedule / جدول الحصص; My TimeTable / جدول الحصص; My TimeTable / جدول الحصص
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, SchoolID int, DepartmentsID int, GradeID int, ClassID int, CourseID int, TeacherID int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Fri bit, Sat bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolTimeTableRpt  (rows in demo: 0)
Screens: TimeTable Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), AcademicYearID int, SemesterID int, SchoolID int, DepartmentsID int, GradeID int, ClassID int, CourseID int, TeacherID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## SchoolTimeTableTemp  (rows in demo: 0)
Screens: SchoolTimeTableTemp / 
Columns: ID int NOT NULL, RptID int, CompanyID int, AcademicYearID int, SemesterID int, SchoolID int, DepartmentsID int, GradeID int, ClassID int, CourseID int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Fri bit, Sat bit, TeacherID int, StudentID int

## Procedures
SchoolLessonLogs _CreateAutomatic
SchoolLessons _EndSession
SchoolLessons _Join
SchoolLessons _JoinSession
SchoolLessons _StartSession
SchoolRegistration_Create
SchoolRegistration_FetchPrices
SchoolStudentFamily_Create
SchoolStudentFamily_CreateUser
SchoolStudentsTable_Create
SchoolStudentsTable_CreateUser
SchoolStudentsTable_FinalApprove
SchoolTimeTable_Create
SchoolTimeTable_StartLessons
