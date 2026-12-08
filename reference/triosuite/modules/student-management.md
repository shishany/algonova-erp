# Triosuite module: Student Management

Tables: 223 · procedures: 339

## EdAbsenceTrans  (rows in demo: 0)
Screens: Absence Trans / حركات غيابات الطلاب; Absence Trans / حركات غيابات الطلاب
Columns: ID int NOT NULL, CompanyID int, AbsenceID int, AbsenceDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, AbsenceTypeID varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(-1), Absent bit
Links: StudentID -> EdStudentsTable.ID; AbsenceID -> EdAbsencesTable.ID; AbsenceTypeID -> EdAbsenceTypes.ID

## EdAbsenceTypes  (rows in demo: 2, SetupTableFlag)
Screens: Absence Types / أنواع الغيابات
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), Note nvarchar(1000)

## EdAbsencesTable  (rows in demo: 0)
Screens: Students Absences / غيابات الطلاب; Students Absences / غيابات الطلاب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AbsenceDate datetime, AbsenceStatusID varchar(255), AcademicYearID int, SemesterID int, CourseID int, CourseClassID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(255)
Links: AcademicYearID -> EdAcademicYears.ID; CourseID -> EdCourses.ID; SemesterID -> EdSemesters.ID

## EdAcademicYears  (rows in demo: 0, MasterTableFlag)
Screens: Academic Years / السنوات الاكاديمية
Columns: ID int NOT NULL, CompanyID int, AcademicYearDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), IsActive bit, StudentCodePrefix varchar(255), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## EdAccreditation  (rows in demo: 0, MasterTableFlag)
Screens: Accreditation / الاعتماد الاكاديمي
Columns: ID int NOT NULL, CompanyID int, AccreditationStatusID varchar(50), AccreditationDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, CollegeID int, DepartmentID int, MajorID int, StudentID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## EdAccreditationTrans  (rows in demo: 0)
Screens: Accreditation Trans / Accreditation Trans
Columns: ID int NOT NULL, CompanyID int, AccreditationID int, AcademicYearID int, SemesterID int, StudentID int, FacultyID int, DepartmentID int, MajorID int, CGPA decimal(18,4), SemesterGPA decimal(18,4), NumericalSemesterGPA decimal(18,6), NumericalCGPA decimal(18,6), TotalPassedHours int, TotalAttemptedHours int, SemesterRegisteredHours int, SemesterPassedHours int, TotalWithdrawalHours int, TotalSemesterhours int, ValidateCheck bit, ValidateNote nvarchar(-1)

## EdActivityReportRpt  (rows in demo: 0, MasterTableFlag)
Screens: Activity Report Prerequisite / متطلبات الاجراءات الجامعية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Courses varchar(-1), AbsenceFlag bit, MarksFlag bit

## EdActivityReportTemp  (rows in demo: 0)
Screens: Activity Report / تقرير الانشطه
Columns: ID int NOT NULL, CompanyID int, RptID int, CourseID int, CourseCode varchar(50), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, ClassCode varchar(50), ClassDescriptionEn nvarchar(510), ClassDescriptionAr nvarchar(510), InstructorID int, InstructorCode varchar(50), InstructorDescrupionEn varchar(255), InstructorDescriptionAr nvarchar(510), AbsenceFlag bit, MarksFlag bit
Links: RptID -> EdActivityReportRpt.ID

## EdAddDrop  (rows in demo: 0)
Screens: Add\Drop / السحب والاضافة; Students - Add/Drop / حركات السحب والاضافة; Students - Add/Drop / حركات السحب والاضافة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StudentUserID int, AddDropStatusID varchar(50), AddDropDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RevenueTypeID int, ExpenseTypeID int, AcademicYearID int, SemesterID int, StudentID int, ScholarshipTypeID int, TotalAmountBeforeDiscount decimal(18,4), TotalScholarshipDiscount decimal(18,4), TotalUniversityDiscount decimal(18,4), TotalDiscount decimal(18,4), TotalAmountAfterDiscount decimal(18,4), TotalDroppedCoursesAmount decimal(18,6), TotalAddedCoursesAmount decimal(18,6), TotalAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, LedgerVoucherID varchar(50), Note nvarchar(-1), ReferenceDocument varchar(255)
Links: LedgerVoucherID -> AccountJournals.VoucherID; AcademicYearID -> EdAcademicYears.ID; RevenueTypeID -> EdRevenueTypes.ID; ScholarshipTypeID -> EdScholarshipTypes.ID; SemesterID -> EdSemesters.ID; StudentID -> EdStudentsTable.ID; AddDropStatusID -> EdTransactionStatus.ID

## EdAddDropCourses  (rows in demo: 0)
Screens: Added/Dropped Courses / المواد المضافة/المسحوبة; Added/Dropped Courses / المواد المضافة/المسحوبة; Added/Dropped Courses / المواد المضافة/المسحوبة
Columns: ID int NOT NULL, CompanyID int, DropFlag bit, AddDropID int, CourseStatusID varchar(50), StudentID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CourseGroupID int, CourseID int, CoursePrice decimal(18,6), ScholarshipDiscountPercentage decimal(18,6), ScholarshipDiscountAmount decimal(18,6), UniversityDiscountPercentage decimal(18,6), UniversityDiscountAmount decimal(18,6), TotalDiscountAmount decimal(18,6), CoursePriceAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), CourseClassID int, ClassRoomID int, MajorID int, DepartmentID int, CollegeID int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Friday bit, Saturday bit, ReferenceTableName varchar(255), ReferenceRecordID int, Note varchar(500)
Links: AddDropID -> EdAddDrop.ID; ClassRoomID -> EdClassRooms.ID; CollegeID -> EdColleges.ID; CourseGroupID -> EdCourseGroupTypes.ID; CourseClassID -> EdCoursesClasses.ID; StudentID -> EdStudentsTable.ID

## EdAddDropDiscounts  (rows in demo: 0)
Screens: AddDrop Discounts / 
Columns: ID int NOT NULL, CompanyID int, AddDropID int, DiscountTypeID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DiscountPercentage decimal(18,3), DiscountAmount decimal(18,6), Note varchar(500), CreatedUser int, CreatedDate datetime, Active bit

## EdAddDropOperationsStatus  (rows in demo: 5, SetupTableFlag)
Screens: Add/Drop Operation Status / حالة حركة السحب والاضافة
Columns: ID varchar(20) NOT NULL, CompanyID int NOT NULL, Color int, DescriptionEn varchar(255) NOT NULL, DescriptionAr nvarchar(500), Seq int NOT NULL, Note varchar(255)

## EdAdmissionPrices  (rows in demo: 0)
Screens: Admission Prices / أسعار القبول
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RevenueTypeID int, Amount decimal(18,4), AcademicYearID int, SemesterID int, MajorID int, StudentGroupID varchar(50), CreatedUser int, CreatedDate datetime, Note varchar(255), CurrencyID varchar(255), StudentStudyProgramID int, LedgerAccountID int, IsActive bit, CanReturn bit, ReturnAmount varchar(255), ReturnPercentage varchar(255)

## EdAnnouncements  (rows in demo: 0)
Screens: My Announcements / إعلاناتي; My Announcements / إعلاناتي; Announcements / الإعلانات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AnnouncementDate datetime, AnnouncementStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AssignedtoUserGroup varchar(255), AnnouncementDescription nvarchar(-1), CreatedUser int, CreatedDate datetime, StudentUserID int, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## EdAppliedStatus  (rows in demo: 2, SetupTableFlag)
Screens: Applied Status / الحالات المطبقة على الطالب
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Notes varchar(-1), Color int

## EdBuildings  (rows in demo: 0, MasterTableFlag)
Screens: Buildings / الابنية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SiteID int, CreatedUser int, CreatedDate datetime, Note varchar(255), NumberOfFloors decimal(18,0)
Links: SiteID -> InvSites.ID

## EdCalenderActions  (rows in demo: 0, MasterTableFlag)
Screens: Calender Actions / اجراءات التقويم الجامعي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Percentage decimal(18,4), FeeAmount decimal(18,6), GeneralFlag bit, RegistrationPeriod bit, AddDropPeriod bit, WithdrawWithRefundPeriod bit, WithdrawWithoutRefundPeriod bit, StudentMarks bit, AbsencePeriod bit, ExamsSchedulePeriod bit, CurrencyID varchar(4), CreatedUser int, CreatedDate datetime, Note nvarchar(-1), LevelExamPeriod bit, AddDropWithRefundPeriod bit

## EdClassMarksRpt  (rows in demo: 0, MasterTableFlag)
Screens: Class Marks Prerequisite / متطلبات علامات الطلاب; Class Marks Prerequisite / متطلبات علامات الطلاب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), InstructorID int, InstructorDescriptionEn nvarchar(510), InstructorDescriptionAr nvarchar(510), CourseID int, CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, ClassDescriptionEn nvarchar(510), ClassDescriptionAr nvarchar(510), IsPassFail bit, CreatedUser int, CreatedDate datetime

## EdClassMarksTemp  (rows in demo: 0)
Screens: Class Marks / علامات الشعبه
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), StudentID int, StudentCode varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), InstructorID int, InstructorDescriptionEn nvarchar(510), InstructorDescriptionAr nvarchar(510), CourseID int, CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, ClassDescriptionEn nvarchar(510), ClassDescriptionAr nvarchar(510), FirstMark decimal(18,4), SecondMark decimal(18,4), MidMark decimal(18,4), WorkMark decimal(18,4), FinalMark decimal(18,4), TotalMark decimal(18,4), GradePoints decimal(18,4), LetterGradeID varchar(4), ResultStatusID varchar(50)
Links: RptID -> EdClassMarksRpt.ID

## EdClassRooms  (rows in demo: 0, MasterTableFlag)
Screens: Classrooms / الغرف الصفية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), BuildingID int, NumberOfSeats decimal(18,0), ClassLocation varchar(-1), AdditionalInfo varchar(-1), CreatedUser int, CreatedDate datetime, Note nvarchar(-1), FloorNo varchar(255), SeatsExceededTo decimal(18,0)
Links: BuildingID -> EdBuildings.ID

## EdClassesCancellation  (rows in demo: 0, MasterTableFlag)
Screens: Classes Cancellation / الغاء الشعب
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), CancellationStatusID varchar(50), CancellationDate datetime, DescriptionEn varchar(255), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, CourseID int, CourseClassID int, ClassRoomID int, StartTime datetime, EndTime datetime, RevenueTypeID int, CreatedUser int, CreatedDate datetime, PostedDate datetime, PostedUser int, LedgerVoucherID varchar(50), Note varchar(255)

## EdClassesCancellationRegisteredStudents  (rows in demo: 0)
Screens: Classes Cancellation Registered Students / Classes Cancellation Registered Students
Columns: ID int NOT NULL, CompanyID int, CancellationID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, ReferenceTableName nvarchar(510), ReferenceRecordID int, Note nvarchar(-1), CoursePrice decimal(18,6), ScholarshipDiscountPercentage decimal(18,6), ScholarshipDiscountAmount decimal(18,6), UniversityDiscountPercentage decimal(18,6), UniversityDiscountAmount decimal(18,6), TotalDiscount decimal(18,6), CoursePriceAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), ScholarshipTypeID int, UniversityDiscountTypeID int, LedgerVoucherID varchar(50)

## EdClassesTimeTypes  (rows in demo: 2, SetupTableFlag)
Screens: EdClassesTimeTypes / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## EdClassroomConflicts  (rows in demo: 0)
Screens: Classroom Conflicts / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), CourseID int, ClassRoomID int, InstructorID int, StartTime datetime, EndTime datetime, CourseClassID int, ExamID decimal(18,0)

## EdClassroomTimetableRpt  (rows in demo: 0, MasterTableFlag)
Screens: Classroom Timetable Prerequisite / متطلبات جدول الغرفة الصفية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), InstructorID int, InstructorDescriptionEn nvarchar(510), InstructorDescriptionAr nvarchar(510), ClassroomID int, ClassroomDescriptionEn nvarchar(510), ClassroomDescriptionAr nvarchar(510), BuildingID int, BuildingDescriptionEn nvarchar(510), BuildingDescriptionAr nvarchar(510)
Links: AcademicYearID -> EdAcademicYears.ID; CollegeID -> EdColleges.ID; DepartmentID -> EdDepartments.ID; SemesterID -> EdSemesters.ID; UniversityID -> EdUniversities.ID; InstructorID -> HrEmpTable.ID

## EdClassroomTimetableTemp  (rows in demo: 0)
Screens: Classroom Timetable / الجدول الزمني للفصول الدراسية
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn varchar(255), AcademicYearDescriptionAr varchar(255), SemesterID int, SemesterDescriptionEn varchar(255), SemesterDescriptionAr varchar(255), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), CourseID int, CourseCode varchar(255), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, ClassDescriptionEn nvarchar(510), ClassDescriptionAr nvarchar(510), InstructorID int, InstructorCode varchar(50), InstructorDescriptionEn nvarchar(510), InstructorDescriptionAr nvarchar(510), BuildingID int, BuildingDescriptionEn nvarchar(510), BuildingDescriptionAr nvarchar(510), ClassroomID int, ClassroomDescriptionEn nvarchar(500), ClassroomDescriptionAr nvarchar(500), ClassLocation varchar(-1), CreditHours int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Fri bit, Sat bit
Links: RptID -> EdClassroomTimetableRpt.ID

## EdClassroomsAvailabilityRpt  (rows in demo: 0, MasterTableFlag)
Screens: Classroom availability Prerequisite / متطلبات توافرية الغرف الصفية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), BuildingID int, BuildingDescriptionEn varchar(255), BuildingDescriptionAr nvarchar(510), ClassroomID int, ClassroomDescriptionEn varchar(255), ClassroomDescriptionAr nvarchar(510), StartTime datetime, EndTime datetime

## EdClassroomsAvailabilityTemp  (rows in demo: 0)
Screens: Classrooms Availability / الغرف الصفيه المتاحه
Columns: ID int NOT NULL, CompanyID int, RptID int, ClassroomID int, ClassroomDescriptionEn varchar(255), ClassroomDescriptionAr nvarchar(510), ClassroomLocation varchar(-1), BuildingID int, BuildingDescriptionEn varchar(255), BuildingDescriptionAr nvarchar(510), StartTime datetime, EndTime datetime, Day varchar(50), Sun bit, Mon bit, Tue bit, Wed bit, Thu bit, Fri bit, Sat bit, Temp int
Links: RptID -> EdClassroomsAvailabilityRpt.ID

## EdColleges  (rows in demo: 0, MasterTableFlag)
Screens: Faculty / الكليات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), UniversityID int, FacultyDeanID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: UniversityID -> EdUniversities.ID

## EdComplaints  (rows in demo: 0)
Screens: My Complaints / شكاويي; My Complaints / شكاويي; Complaints / الشكاوى
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StudentUserID int, ComplaintDate datetime, ComplaintStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ComplaintDescription nvarchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## EdCourseEquivalents  (rows in demo: 0)
Screens: EdCourseEquivalents / 
Columns: ID int NOT NULL, Code varchar(50), CompanyID int, DescriptionEn varchar(255), CourseID int, DescriptionAr varchar(255), EquivalentcourseID int

## EdCourseGroupCourses  (rows in demo: 0)
Screens: Course Group Courses / موتد مجموعات الخطة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CourseID int, CourseGroupID int, Indicator bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: CourseGroupID -> EdCourseGroupTypes.ID; CourseID -> EdCourses.ID

## EdCourseGroupTypes  (rows in demo: 0, MasterTableFlag)
Screens: Course Groups / مجموعات المواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CollegeID int, DepartmentID int, MajorID int, UniversityID int, Hours decimal(18,0), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: CollegeID -> EdColleges.ID; MajorID -> EdMajors.ID; UniversityID -> EdUniversities.ID

## EdCoursePrerequisites  (rows in demo: 0)
Screens: Courses  Prerequisites / متطلبات المواد السابقة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CourseID int, PrerequisiteCourseID int, PrerequisiteCourseCode varchar(50), PrerequisiteTypeID varchar(50), CreatedUser int, CreatedDate datetime, Note nvarchar(-1), PrerequisiteExamID int
Links: CourseID -> EdCourses.ID; PrerequisiteCourseID -> EdCourses.ID; PrerequisiteTypeID -> EdPrerequisitesTypes.ID

## EdCourseStatus  (rows in demo: 12, SetupTableFlag)
Screens: Course Status / حالة المادة
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1), Color int

## EdCourseTypes  (rows in demo: 4, SetupTableFlag)
Screens: Course Types / أنواع المواد
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## EdCourses  (rows in demo: 0, MasterTableFlag)
Screens: Courses / المواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), CourseOrder decimal(18,0), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CollegeID int, CreditHours decimal(18,6), WeeklyAcademicHours decimal(18,6), WeeklyApplicationHours decimal(18,6), PassMark decimal(18,6), ScholarShipDiscount bit, IsPassFail bit, FirstSecondFinalExam bit, MidFinalExam bit, Works bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1), FirstPassMark decimal(18,6), SecondPassMark decimal(18,6), FinalPassMark decimal(18,6), MidPassMark decimal(18,6), CourseTypeID int, CourseCoordinatorID int, CompulsoryForNationalityID int, UniversityDiscount bit
Links: CollegeID -> EdColleges.ID

## EdCoursesClasses  (rows in demo: 0)
Screens: Classes / الشعب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, CourseID int, ClassRoomID int, OccupiedSeats int, InstructorID int, NumberOfSessions int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1), AllowedForGenderID int, AllowedForNationalities varchar(255)
Links: AcademicYearID -> EdAcademicYears.ID; ClassRoomID -> EdClassRooms.ID; SemesterID -> EdSemesters.ID; InstructorID -> HrEmpTable.ID

## EdCoursesClassesTimes  (rows in demo: 0)
Screens: EdCoursesClassesTimes / 
Columns: ID int NOT NULL, CompanyID int, ClassesID int, TimeTypeID varchar(50), StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Fri bit, Sat bit

## EdDepartments  (rows in demo: 0, MasterTableFlag)
Screens: Departments / الاقسام
Columns: ID int NOT NULL, CompanyID int, Code varchar(50) NOT NULL, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CollegeID int, HeadOfDepartmentID int, HeadOfDepartmentDeputyID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: CollegeID -> EdColleges.ID

## EdDiscountsRecalculation  (rows in demo: 0, MasterTableFlag)
Screens: Discounts Recalculation / إعادة حساب الخصومات
Columns: ID int NOT NULL, CompanyID int, Code varchar(255), RecalculationStatusID varchar(50), RecalculationDate datetime, StudentID int, DescriptionEn varchar(255), DescriptionAr varchar(255), CurrentAcademicYearID int, CurrentSemesterID int, ForAcademicYears varchar(255), ForSemesters varchar(255), PreviousDiscountTypeID int, NewDiscountTypeID int, NetTotalVarianceAmount decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, PostedUser int, PostedDate datetime, CreatedDate datetime, Note varchar(255)

## EdDiscountsRecalculationTrans  (rows in demo: 0)
Screens: Discounts Recalculation Trans / Discounts Recalculation Trans
Columns: ID int NOT NULL, CompanyID int, RecalculationID int, ConfirmationFlag bit, DescriptionEn varchar(255), DescriptionAr varchar(255), AcademicYearID int, SemesterID int, ReferenceTableName nvarchar(510), ReferenceRecordID int

## EdDiscountsRecalculationTransDetails  (rows in demo: 0)
Screens: Discounts Recalculation Trans Details / Discounts Recalculation Trans Details
Columns: ID int NOT NULL, CompanyID int, TransID int, RecalculationID int, DescriptionEn varchar(255), DescriptionAr varchar(255), CourseID int, CoursePrice decimal(18,6), PreviousUniversityDiscountPercentage decimal(18,6), PreviousUniversityDiscountAmount decimal(18,6), PreviousTotalDiscount decimal(18,6), PreviousCoursePriceAfterDiscount decimal(18,6), NewUniversityDiscountPercentage decimal(18,6), NewUniversityDiscountAmount decimal(18,6), NewTotalDiscount decimal(18,6), NewCoursePriceAfterDiscount decimal(18,6), VarianceAmount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), CreditHours int

## EdELIClassesRpt  (rows in demo: 1, SetupTableFlag)
Screens: ELI Classes Prerequisite / متطلبات طلبة شعب البرامج التأهيلية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), FoundationProgramID int, ProgramDescriptionEn nvarchar(500), ProgramDescriptionAr nvarchar(500), LevelID int, LevelDescriptionEn nvarchar(500), LevelDescriptionAr nvarchar(500), CourseClassID int, ClassDescriptionEn nvarchar(500), ClassDescriptionAr nvarchar(500)

## EdELIClassesTemp  (rows in demo: 0)
Screens: ELI Classes / طلبة شعب البرامج التاهيلية
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentCode varchar(50), StudentDescriptionEn varchar(255), StudentDescriptionAr nvarchar(510), FoundationProgramID int, ProgramCode varchar(50), ProgramDescriptionEn varchar(255), ProgramDescriptionAr nvarchar(510), LevelID int, LevelCode varchar(50), LevelDescriptionEn varchar(255), LevelDescriptionAr nvarchar(510), CourseClassID int, ClassDescriptionEn varchar(255), ClassDescriptionAr nvarchar(510)

## EdELIStudentsDetailsRpt  (rows in demo: 1, SetupTableFlag)
Screens: ELI Students Details Prerequisite / متطلبات تفاصيل طلبة البرامج التأهيلية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), FoundationProgramID int, ProgramDescriptionEn nvarchar(500), ProgramDescriptionAr nvarchar(500), LevelID int, LevelDescriptionEn nvarchar(500), LevelDescriptionAr nvarchar(500), StudentID int, StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500)

## EdELIStudentsDetailsTemp  (rows in demo: 0)
Screens: ELI Students Details / تفاصيل طلاب ELI
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentCode varchar(50), StudentDescriptionEn varchar(255), StudentDescriptionAr nvarchar(510), FoundationProgramID int, ProgramCode varchar(50), ProgramDescriptionEn varchar(255), ProgramDescriptionAr nvarchar(510), LevelID int, LevelCode varchar(50), LevelDescriptionEn varchar(255), LevelDescriptionAr nvarchar(510), Mark decimal(18,4), ExamStatusID varchar(50), Date date

## EdELIStudentsListRpt  (rows in demo: 0, MasterTableFlag)
Screens: List Of ELI Students Prerequisite / متطلبات ثائمة طلبة الرامج التأهيلية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), FoundationProgramID int, ProgramDescriptionEn nvarchar(500), ProgramDescriptionAr nvarchar(500), LevelID int, LevelDescriptionEn nvarchar(500), LevelDescriptionAr nvarchar(500)

## EdELIStudentsListTemp  (rows in demo: 0)
Screens: ELI Students List / قائمة طلاب ELI
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentCode varchar(50), StudentDescriptionEn varchar(255), StudentDescriptionAr nvarchar(510), FoundationProgramID int, ProgramCode varchar(50), ProgramDescriptionEn varchar(255), ProgramDescriptionAr nvarchar(510), LevelID int, LevelCode varchar(50), LevelDescriptionEn varchar(255), LevelDescriptionAr nvarchar(510)
Links: RptID -> EdELIStudentsListRpt.ID

## EdEquipments  (rows in demo: 0, MasterTableFlag)
Screens: Equipment / المعدات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## EdExamStatus  (rows in demo: 8, SetupTableFlag)
Screens: Exam Status / حالة الامتحان
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## EdExamTypes  (rows in demo: 5, SetupTableFlag)
Screens: Exam Types / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## EdExamsScheduleRpt  (rows in demo: 1, SetupTableFlag)
Screens: Exams Schedule Prerequisite / متطلبات جدول الامتحانات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, CollegeID int, DepartmentID int, MajorID int, AcademicYearID int, SemesterID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), InstructorID int, InstructorDescriptionEn nvarchar(500), InstructorDescriptionAr nvarchar(500), CourseID int, CourseDescriptionEn nvarchar(500), CourseDescriptionAr nvarchar(500), CourseClassID int, CourseClassDescriptionEn nvarchar(500), CourseClassDescriptionAr nvarchar(500), ClassroomID int, ClassroomDescriptionEn nvarchar(500), ClassroomDescriptionAr nvarchar(500)

## EdExamsScheduleTemp  (rows in demo: 0)
Screens: Exams Schedule / الامتحانات المجدوله
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn varchar(255), AcademicYearDescriptionAr varchar(255), SemesterID int, SemesterDescriptionEn varchar(255), SemesterDescriptionAr varchar(255), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), InstructorID int, InstructorCode varchar(50), InstructorDescriptionEn nvarchar(510), InstructorDescriptionAr nvarchar(510), CourseID int, CourseCode varchar(255), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, CourseClassDescriptionEn nvarchar(510), CourseClassDescriptionAr nvarchar(510), ClassRoomID int, ClassRoomDescriptionEn nvarchar(510), ClassRoomDescriptionAr nvarchar(510), CreditHours int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Fri bit, Sat bit, Temp int
Links: RptID -> EdExamsScheduleRpt.ID

## EdExamsScheduling  (rows in demo: 0)
Screens: Exams Scheduling / جدولة الامتحانات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ExamSchedulingDate datetime, AcademicYearID int, SemesterID int, CourseID int, CourseClassID int, ClassRoomID int, Capacity int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Fri bit, Sat bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1), ExamDate datetime, ApproveInstructorsConflicts bit, ApproveStudentsConflicts bit, ApproveClassroomConflicts bit, ExamSchedulingStatusID nvarchar(510), ExamType int
Links: AcademicYearID -> EdAcademicYears.ID; ClassRoomID -> EdClassRooms.ID; CourseID -> EdCourses.ID; CourseClassID -> EdCoursesClasses.ID; SemesterID -> EdSemesters.ID

## EdExpectedGraduatesRpt  (rows in demo: 0, MasterTableFlag)
Screens: Expected Graduates Prerequisite / متطلبات المتوقع تخرجهم
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), StudentID int, StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500)
Links: AcademicYearID -> EdAcademicYears.ID; CollegeID -> EdColleges.ID; DepartmentID -> EdDepartments.ID; SemesterID -> EdSemesters.ID; StudentID -> EdStudentsTable.ID; UniversityID -> EdUniversities.ID

## EdExpectedGraduatesTemp  (rows in demo: 0)
Screens: Expected Graduates / المتوقع تخرجهم
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), RegisteredHours decimal(18,0), HoursPerYear decimal(18,0), PlanHours decimal(18,0), StudentNumber varchar(50), GPA decimal(18,6)
Links: AcademicYearID -> EdAcademicYears.ID; CollegeID -> EdColleges.ID; DepartmentID -> EdDepartments.ID; RptID -> EdExpectedGraduatesRpt.ID; SemesterID -> EdSemesters.ID; StudentID -> EdStudentsTable.ID; UniversityID -> EdUniversities.ID

## EdExpenseTypes  (rows in demo: 0, MasterTableFlag)
Screens: Expense Types / أنواع المصاريف الدراسية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), ExpenseTypeID int, CreatedUser int, CreatedDate datetime, Note varchar(250)
Links: ExpenseTypeID -> CashExpenseTypes.ID

## EdFamilies  (rows in demo: 0, MasterTableFlag)
Screens: Families / عائلات الطلاب
Columns: ID int NOT NULL, CompanyID int, FamilyCode varchar(50) NOT NULL, FamilyDate datetime, FamilyStatusID varchar(50), StudentID int, MemberOrderID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: StudentID -> EdStudentsTable.ID; FamilyStatusID -> EdTransactionStatus.ID

## EdFamilyMembers  (rows in demo: 0)
Screens: Family Members / أفراد العائلة
Columns: ID int NOT NULL, CompanyID int, FamilyID int, StudentID int, EmpID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RelationTypeID varchar(50), MemberOrderID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: FamilyID -> EdFamilies.ID; RelationTypeID -> EdFamilyRelationTypes.ID; StudentID -> EdStudentsTable.ID

## EdFamilyRelationTypes  (rows in demo: 4, SetupTableFlag)
Screens: Family Relation Types / أنواع درجة القرابة العائلية
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Notes varchar(-1)

## EdFieldsTypes  (rows in demo: 3, SetupTableFlag)
Screens: Fields Types / أنواع فروع الثانوية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500)

## EdForecastingRpt  (rows in demo: 0, MasterTableFlag)
Screens: Forecastings Prerequisite / متطلبات عمليات التنبؤ
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), StudentID int, StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500), NNumberOfCourses int, FromCreditHours int, ToCreditHours int, CreatedUser int, CreatedDate datetime

## EdForecastingTemp  (rows in demo: 0)
Screens: Forecasting / التنبؤ
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), CourseID int, CourseCode varchar(50), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), StudentID int, StudentCode varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), StudentFinishedCreditHours decimal(18,6), EstimatedNumberOfStudents decimal(18,6)
Links: RptID -> EdForecastingRpt.ID

## EdFoundationExams  (rows in demo: 0)
Screens: Foundation Exams / الامتحانات التاهيلية; Foundation Exams / الامتحانات التاهيلية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ExamDate datetime, ExamStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RegisteredDate datetime, FoundationProgramID int, LevelID int, StudentID int, ExamMark decimal(18,2), PricePerProgram bit, PricePerStudentType bit, ProgramRegID int, RevenueTypeID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: ExamStatusID -> EdExamStatus.ID; FoundationProgramID -> EdFoundationPrograms.ID; LevelID -> EdProgramLevels.ID; RevenueTypeID -> EdRevenueTypes.ID; StudentID -> EdStudentsTable.ID

## EdFoundationExamsMarkModifications  (rows in demo: 0)
Screens: Foundation Exams Mark Modification / تعديل علامة الامتحانات التأهيلية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), FoundationExamMarkModificationStatusID varchar(50), FoundationExamMarkModificationDate datetime, DescriptionEn varchar(250), DescriptionAr nvarchar(500), StudentID int, FoundationExamID int, FoundationProgramID int, LevelID int, OldMark decimal(18,2), NewMark decimal(18,2), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(500)
Links: FoundationExamID -> EdFoundationExams.ID; FoundationProgramID -> EdFoundationPrograms.ID; LevelID -> EdProgramLevels.ID; StudentID -> EdStudentsTable.ID

## EdFoundationProgramStatus  (rows in demo: 5, SetupTableFlag)
Screens: Foundation Program Status / حالة البرنامج التأهيلي
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(510)

## EdFoundationPrograms  (rows in demo: 0)
Screens: Foundation Programs / البرامج التأهيلية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProgramStatusID varchar(50), ProgramDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RevenueTypeID int, CoursePrice decimal(18,4), ExamPrice decimal(18,4), ExamNameEn nvarchar(510), ExamNameAr nvarchar(510), PricePerCourse bit, AllowedDaysRefund decimal(18,2), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: RevenueTypeID -> EdRevenueTypes.ID

## EdGradeScales  (rows in demo: 8, SetupTableFlag)
Screens: Grade Scales / تقدير العلامات
Columns: ID int NOT NULL, CompanyID int, GradeScaleStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LetterGradeID varchar(50), MinNumericalGrade decimal(18,4), MaxNumericalGrade decimal(18,4), GradePoints decimal(18,6), CreatedUser int, CreatedDate datetime, Note nvarchar(510)
Links: LetterGradeID -> EdLetterGrades.ID

## EdGraduatesRpt  (rows in demo: 0, MasterTableFlag)
Screens: Graduates Prerequisite / متطلبات الخريجون
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), Companies varchar(50), CompaniesDescriptionEn nvarchar(-1), CompaniesDescriptionAr nvarchar(-1), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500)
Links: AcademicYearID -> EdAcademicYears.ID; CollegeID -> EdColleges.ID; DepartmentID -> EdDepartments.ID; SemesterID -> EdSemesters.ID; UniversityID -> EdUniversities.ID

## EdGraduatesTemp  (rows in demo: 0)
Screens: Graduates / الخريجين
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentNumber varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), GPA decimal(18,6)
Links: RptID -> EdGraduatesRpt.ID

## EdGraduation  (rows in demo: 0, MasterTableFlag)
Screens: Graduation / التخرج
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), GraduationCode varchar(255), GraduationStatusID varchar(50), GraduationDate datetime, StudentID int, DescriptionAr varchar(255), AcademicYearID int, SemesterID int, CreatedUser int, PostedUser int, PostedDate datetime, LedgerVoucherID varchar(50), StdPaymentTermID int, RevenueTypeID int, ReferenceDocument varchar(255), ReferenceDate datetime, CreatedDate datetime, Note varchar(255)

## EdGraduationFees  (rows in demo: 4, SetupTableFlag)
Screens: Graduation Fees / رسوم التخرج
Columns: ID int NOT NULL, CompanyID int, IsActive bit, DescriptionEn varchar(255), DescriptionAr nvarchar(500), RevenueTypeID int, Amount decimal(18,4), AcademicYearID int, SemesterID int, MajorID int, StudentGroupID varchar(50), CreatedUser int, CreatedDate datetime, Note varchar(255), CurrencyID varchar(255), StudentStudyProgramID int, LedgerAccountID int

## EdGraduationTransaction  (rows in demo: 0)
Screens: Graduation Transaction / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), GraduationID int, GraduationFeesID int, DescriptionAr nvarchar(510), Amount decimal(18,4), CurrencyID nvarchar(8), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6)

## EdHighSchoolSubjects  (rows in demo: 4, SetupTableFlag)
Screens: High School Subjects / مواد الدراسة الثانوية
Columns: ID int NOT NULL, CompanyID int, FieldID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Notes varchar(-1)

## EdHighSchoolYears  (rows in demo: 17, SetupTableFlag)
Screens: High School Years / سنوات الدراسة الثانوية
Columns: ID int NOT NULL, CompanyID int, FromDate datetime, ToDate datetime, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## EdHourEquivalence  (rows in demo: 0)
Screens: Hour Equivalence / معادلة المواد
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), HourEquivalenceStatusID varchar(50), HourEquivalenceDate datetime, InstituteRequestID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, StudentOriginalMajor varchar(255), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: StudentID -> EdStudentsTable.ID; HourEquivalenceStatusID -> EdTransactionStatus.ID

## EdHourPriceDetails  (rows in demo: 0)
Screens: Hour Price Details / تفاصيل أسعار المواد
Columns: ID int NOT NULL, CompanyID int, CollegeID int, DepartmentID int, MajorID int, MinorID int, CourseID int, FromDate datetime, ToDate datetime, HourPrice decimal(18,6), StudentStudyProgramID int, AcademicYearID int, CurrencyID varchar(4), NationallityID varchar(10), GraduatedFrom int
Links: CollegeID -> EdColleges.ID; CourseID -> EdCourses.ID; DepartmentID -> EdDepartments.ID; MajorID -> EdMajors.ID

## EdHoursEquivelanceCourses  (rows in demo: 0)
Screens: Hours Equivelance Courses / المواد المعادلة
Columns: ID int NOT NULL, CompanyID int, HourEquivalenceID int, Checked bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), InstitutionCourseName nvarchar(500), CourseID int, EquivalentCourseID int
Links: EquivalentCourseID -> EdCourses.ID

## EdIncompleteCompletion  (rows in demo: 0)
Screens: Incomplete Completions / اكمال غير المكتملين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), IncompleteCompletionStatusID varchar(50), IncompleteCompletionDate date, IncompleteTarnsactionID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, StudentID int, CourseID int, MarkTypesID nvarchar(510), Mark decimal(18,6), Result decimal(18,6), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: AcademicYearID -> EdAcademicYears.ID; CourseID -> EdCourses.ID; IncompleteTarnsactionID -> EdIncompletes.ID; SemesterID -> EdSemesters.ID; StudentID -> EdStudentsTable.ID; IncompleteCompletionStatusID -> EdTransactionStatus.ID

## EdIncompletes  (rows in demo: 0)
Screens: Incompletes / الغير مكتملين
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), IncompleteStatusID varchar(50), IncompleteDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, StudentID int, CourseID int, MarkTypesID nvarchar(510), Reason varchar(-1), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: AcademicYearID -> EdAcademicYears.ID; CourseID -> EdCourses.ID; SemesterID -> EdSemesters.ID; StudentID -> EdStudentsTable.ID; IncompleteStatusID -> EdTransactionStatus.ID

## EdInstructorTimetableRpt  (rows in demo: 0, MasterTableFlag)
Screens: Instructor Timetable Prerequisite / متطلبات جدول المدرس; Instructor Timetable Prerequisite / متطلبات جدول المدرس
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, CollegeID int, DepartmentID int, MajorID int, AcademicYearID int, SemesterID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), InstructorID int, InstructorDescriptionEn nvarchar(500), InstructorDescriptionAr nvarchar(500)

## EdInstructorTimetableTemp  (rows in demo: 0)
Screens: Instructor Timetable / الجدول الزمني للمدرسيين
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn varchar(255), AcademicYearDescriptionAr varchar(255), SemesterID int, SemesterDescriptionEn varchar(255), SemesterDescriptionAr varchar(255), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), InstructorID int, InstructorCode varchar(50), InstructorDescriptionEn nvarchar(510), InstructorDescriptionAr nvarchar(510), CourseID int, CourseCode varchar(255), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, ClassDescriptionEn nvarchar(510), ClassDescriptionAr nvarchar(510), ClassRoomID int, ClassRoomDescriptionEn nvarchar(510), ClassRoomDescriptionAr nvarchar(510), CreditHours int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Fri bit, Sat bit, Temp int
Links: RptID -> EdInstructorTimetableRpt.ID

## EdInstructorWorkLoadRpt  (rows in demo: 0, MasterTableFlag)
Screens: Instructor Workload Prerequisite / متطلبات عبء المدرس التدريسي
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, CollegeID int, DepartmentID int, MajorID int, AcademicYearID int, SemesterID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), InstructorID int, InstructorDescriptionEn nvarchar(500), InstructorDescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## EdInstructorWorkLoadTemp  (rows in demo: 0)
Screens: Instructor WorkLoad / عبء عمل المدرس
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn varchar(255), AcademicYearDescriptionAr varchar(255), SemesterID int, SemesterDescriptionEn varchar(255), SemesterDescriptionAr varchar(255), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), InstructorID int, InstructorCode varchar(50), InstructorDescriptionEn nvarchar(510), InstructorDescriptionAr nvarchar(510), CourseID int, CourseCode varchar(255), CreditHours int, CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, ClassDescriptionEn nvarchar(510), ClassDescriptionAr nvarchar(510)
Links: RptID -> EdInstructorWorkLoadRpt.ID

## EdInstructorsConflicts  (rows in demo: 0)
Screens: Instructors Conflicts / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), CourseID int, InstructorID int, StartTime datetime, EndTime datetime, CourseClassID int, ExamID decimal(18,0)

## EdLateRegistrationsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Late Registrations Prerequisite / متطلبات حركات التسجيل المتأخرة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, SemesterID int, UniversityID int, CollegeID int, DepartmentID int, MajorID int, StudentID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500)

## EdLateRegistrationsTemp  (rows in demo: 0)
Screens: Late Registrations / الطلبه المسجلون متأخرا
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentNumber varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), CourseID int, CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), RegistrationDate date, MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), RegPeriodFrom date, RegPeriodTo date, AddDropPeriodFrom date, AddDropPeriodTo date
Links: RptID -> EdLateRegistrationsRpt.ID

## EdLetterGrades  (rows in demo: 15, SetupTableFlag)
Screens: LetterGrades / رموز العلامة
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1), Color int

## EdLevelExamEquivalence  (rows in demo: 0, MasterTableFlag)
Screens: Level Exam Equivalence / معادلة امتحانات المستوى
Columns: ID int NOT NULL, Code varchar(50), CompanyID int, DescriptionEn varchar(255), StudentID int, DescriptionAr varchar(255), LevelExamID int, EquivalenceExam int, ExamEquivalenceStatusID varchar(50), ExamEquivalenceDate datetime, ExamMark decimal(18,0)

## EdLevelExamEquivalenceExams  (rows in demo: 0)
Screens: Level Exam Equivalence Exams / الامتحانات التي تعادل امتحانات المستوى
Columns: ID int NOT NULL, CompanyID int, LevelExamID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcceptanceScore decimal(18,6)

## EdLevelExamResults  (rows in demo: 0, MasterTableFlag)
Screens: Level Exam Results / نتائج امتحانات المستوى
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), ExamResultStatusID varchar(50), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, LevelExamID int, MajorID int, ConfirmAll bit

## EdLevelExamResultsStudents  (rows in demo: 0)
Screens: Level Exam Results Students / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), ConfirmationFlag bit, ResultStatusID varchar(50), Score decimal(18,0), LevelExamID int, StudentID int, DescriptionAr nvarchar(500), LevelExamResultsID varchar(255), MajorID int

## EdLevelExams  (rows in demo: 4, SetupTableFlag)
Screens: Level Exam / إمتحان مستوى
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn varchar(255), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, MajorID int, MinimumScore decimal(18,6), StudentsCanRepeat bit, HighSchoolFieldID int, RelatedCourseID int

## EdMajorTranscriptRpt  (rows in demo: 0)
Screens: Major Transcript Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime

## EdMajorTranscriptTemp  (rows in demo: 0)
Screens: Major Transcript / كشف علامات التخصص
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), RptID int, AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), StudentID int, StudentNumber varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), CGPA decimal(18,4), CreditEarned decimal(18,1), CreditAttempted decimal(18,1), SemesterGPA decimal(18,4), SemesterCreditsAttemtped decimal(18,1), SemesterCreditsEarned decimal(18,1)

## EdMajors  (rows in demo: 0, MasterTableFlag)
Screens: Majors / التخصصات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), AdvisorID int, DepartmentID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), MajorYearsNo decimal(18,0), Capacity int, MaxAllowedSemestersNo int, TotalOccupancy int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: DepartmentID -> EdDepartments.ID; AdvisorID -> HrEmpTable.ID

## EdMajorsRules  (rows in demo: 0)
Screens: EdMajorsRules / 
Columns: ID int NOT NULL, CompanyID int, MajorID int, AcademicYearID int, SemesterID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), NationallityID varchar(50), FieldID int, HighSchoolYearID int, RoundID int, MinimumAcceptedGradeAverage decimal(18,0), Note nvarchar(3000), CreatedUser int, CreatedDate datetime

## EdMarkTypes  (rows in demo: 5, SetupTableFlag)
Screens: Mark Types / 
Columns: ID varchar(255) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510)

## EdMinors  (rows in demo: 0, SetupTableFlag)
Screens: Minors / التخصصات (ماينورز)
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), Code varchar(50), AdvisorID int, MajorID int, DescriptionAr nvarchar(500), MinorYearsNo decimal(18,0), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## EdNRegisteredStudentsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Registered Students Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, SemesterID int, UniversityID int, CollegeID int, DepartmentID int, MajorID int, StudentID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500), RegisteredHours decimal(18,0)

## EdNRegisteredStudentsTemp  (rows in demo: 0)
Screens: Number of Registered Students / عدد الطلاب المسجلين
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentNumber varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), RegisteredHours decimal(18,0), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510)
Links: RptID -> EdNRegisteredStudentsRpt.ID

## EdParameter  (rows in demo: 1, SetupTableFlag)
Screens: Education Parameter / متغيرات التعليم
Columns: ID int NOT NULL, CompanyID int, EdRegistrationsJN int, ProgramsPlacementExamJN int, FoundationExamJN int, AddDropJN int, WithdrawJN int, ProgramRegistrationJN int, ProgramRefundJN int, StudentsMarksModificationSeqID int, EdRegistrationsSeqID int, PlacementExamsSeqID int, FoundationProgramSeqID int, StatusModificationSeqID int, ComplaintSeqID int, ScholarshipSeqID int, StudentsMarksSeqID int, WithdrawSeqID int, IncompleteSeqID int, IncompleteCompletionSeqID int, AddDropSeqID int, StudentMajorModificationSeqID int, HourEquivalenceSeqID int, TranscriptSeqID int, ProgramRegistrationSeqID int, ProgramRegistrationAutomaticSeqID int, FoundationExamSeqID int, ProgramRefundSeqID int, FoundationExamMarkModificationSeqID int, ProgramCourseClassSeqID int, StudentInformationModificationSeqID int, StudentStudyInformationModificationSeqID int, AnnouncementSeq int, FamiliesSeqID int, AbsenceTableSeqID int, StudentDeActivationSeqID int, ForecastingSeqID int, PlacementExamRevenueTypeID int, ProgramRegistrationRevenueTypeID int, FoundationExamRevenueTypeID int, ProgramRefundRevenueTypeID int, RegistrationsRevenueTypeID int, AddDropRevenueTypeID int, AddDropExpenseTypeID int, WithdrawlExpenseTypeID int, StdReceiptMethodID int, StdPaymentTermID int, ELICommunityExamPrice decimal(18,6), ELIAcademyExamPrice decimal(18,6), ApplicantSeqID int, EdAdmissionsJN int, PenaltiesandFinesSeqID int, PenaltiesandFinesRevenueTypeID int, EdPenaltiesandFinesJN int, LevelExamEquivalenceSeqID int, GraduationSeqID int, EdGraduationJN int, ClearanceSeqID int, StudentsApplicantsSeqID int, PostponementSeqID int, MaximumPostponedSemesters int, AllowedAbsencePercentage decimal(18,0), GradeAppealsSeqID int, ClassesCancellationSeqID int, RecalculationSeqID int, MinDownPayment decimal(18,6)
Links: ID -> EdParameter.ID

## EdPenaltiesAndFinesExceptions  (rows in demo: 0)
Screens: EdPenaltiesAndFinesExceptions / 
Columns: ID int NOT NULL, CompanyID int, PenalityID nvarchar(510), MajorYearsNumber int, CreditHours int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510)

## EdPenaltiesandFines  (rows in demo: 0)
Screens: Penalties and Fines / العقوبات والغرامات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PenaltyStatusID varchar(50), Penaltydate datetime, StudentID int, PenaltyType int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, StdPaymentTermID int, MajorID int, PenaltyActionTypeID varchar(50), RevenueTypeID int, Amount decimal(18,6), CurrencyID varchar(250), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), Reason int, LedgerVoucherID varchar(50), ReferenceDocument varchar(255), ReferenceDate datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(255)

## EdPenaltiesandFinesReasons  (rows in demo: 0)
Screens: Penalties And Fines Reasons / أسباب الجزاءات والغرامات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## EdPenaltiesandFinesTransaction  (rows in demo: 0)
Screens: Penalties and Fines Transaction / 
Columns: ID int NOT NULL, CompanyID int, PenaltiesandFinesID int, StudentID int, PenaltyType int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, StdPaymentTermID int, MajorID int, PenaltyActionTypeID varchar(50), RevenueTypeID int, Amount decimal(18,6), CurrencyID varchar(250), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), Reason int, LedgerVoucherID varchar(50), ReferenceDocument varchar(255), ReferenceDate datetime, Note varchar(255)

## EdPenaltyActionType  (rows in demo: 3, SetupTableFlag)
Screens: Penalty Action Type / 
Columns: ID varchar(255) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr nvarchar(510)

## EdPenaltyType  (rows in demo: 8, SetupTableFlag)
Screens: Penalty Types / أنواع العقوبات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), PenaltyActionTypeID nvarchar(500), NumberOfSuspendedSemesters int, LedgerAccountID int, NextActionID int, MaxSemesterGPA decimal(18,6), Note nvarchar(1000), ConvertToProgramID int, CanceledAfterSemester decimal(18,0), FromUniversity bit, ExceptionFirstSemester bit

## EdPlanCourseGroups  (rows in demo: 0)
Screens: Plan Course Groups / مجموعات مواد الخطة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CourseGroupTypeID int, CourseGroupCode varchar(50), UniversityID int, CollegeID int, PlanID int, DepartmentID int, MajorID int, RequiredHours decimal(18,0), CreatedUser int, CreatedDate datetime, Note nvarchar(-1), MaxHours decimal(18,0)
Links: CollegeID -> EdColleges.ID; CourseGroupTypeID -> EdCourseGroupTypes.ID; DepartmentID -> EdDepartments.ID; MajorID -> EdMajors.ID; PlanID -> EdStudyPlans.ID; UniversityID -> EdUniversities.ID

## EdPostponement  (rows in demo: 0, MasterTableFlag)
Screens: Postponement / التأجيل
Columns: ID int NOT NULL, CompanyID int, PostponementCode varchar(255), PostponementStatusID varchar(50), PostponementDate datetime, StudentID int, DescriptionEn varchar(255), DescriptionAr varchar(255), CurrentAcademicYearID int, CurrentSemesterID int, PostponedAcademicYearID int, PostponedSemesterID int, CreatedUser int, PostedUser int, PostedDate datetime, CreatedDate datetime, Note varchar(255), PostponementReason varchar(255)

## EdPrerequisitesTypes  (rows in demo: 3, SetupTableFlag)
Screens: Prerequisites Types / انواع متطلبات المادة
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Notes varchar(-1)

## EdPricingMethods  (rows in demo: 5, SetupTableFlag)
Screens: Pricing Methods / طرق التسعير
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Notes varchar(-1)

## EdProgramCourseClasses  (rows in demo: 0)
Screens: Program Course Classes / شعب البرامج التأهيلية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), FoundationProgramID int, LevelID int, ClassRoomID int, InstructorID int, ClassStartDate datetime, OccupiedSeats decimal(18,0), StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Friday bit, Saturday bit
Links: ClassRoomID -> EdClassRooms.ID; FoundationProgramID -> EdFoundationPrograms.ID; LevelID -> EdProgramLevels.ID; InstructorID -> HrEmpTable.ID

## EdProgramLevels  (rows in demo: 0)
Screens: Program Levels / مراحل البرنامج التأهيلي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Seq int, LevelCode varchar(50), FoundationProgramID int, CourseID int, CoursePrice decimal(18,4), FromMark decimal(18,4), ToMark decimal(18,4), PassMark decimal(18,6), RequiredExam bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: CourseID -> EdCourses.ID; FoundationProgramID -> EdFoundationPrograms.ID

## EdProgramPlacementExamTrans  (rows in demo: 0)
Screens: Program Placement Exam Trans / حركات امتحان تحديد المستوى
Columns: ID int NOT NULL, CompanyID int, StudentPlacementExamStatusID varchar(50), StudentID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), ProgramPrice decimal(18,6), ScholarshipTypeID int, ScholarshipDiscount decimal(18,6), ScholarshipPercentage decimal(18,6), ProgramPriceAfterDiscount decimal(18,6), LevelID int, Result decimal(18,4), ExamID int, CreatedUser int, CreatedDate datetime, Note varchar(-1)
Links: LevelID -> EdProgramLevels.ID; ExamID -> EdProgramsPlacementExams.ID; ScholarshipTypeID -> EdScholarshipTypes.ID; StudentID -> EdStudentsTable.ID

## EdProgramsPlacementExams  (rows in demo: 0)
Screens: Placement Exams / امتحان المستوى
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), PlacementExamDate datetime, PlacementExamStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), FoundationProgramID int, RevenueTypeID int, PricePerProgram bit, PricePerStudentType bit, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes varchar(-1), Note nvarchar(-1)
Links: PlacementExamStatusID -> EdExamStatus.ID; FoundationProgramID -> EdFoundationPrograms.ID; RevenueTypeID -> EdRevenueTypes.ID

## EdProgramsRefund  (rows in demo: 0)
Screens: Program Refund / اعادة رسوم البرامج التأهيلية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RefundStatusID varchar(50), RefundDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, FoundationProgramID int, ProgramPrice decimal(18,6), ScholarshipTypeID int, ScholarshipDiscount decimal(18,6), ProgramPriceAfterDiscount decimal(18,6), LevelID int, RevenueTypeID int, LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: FoundationProgramID -> EdFoundationPrograms.ID; LevelID -> EdProgramLevels.ID; RevenueTypeID -> EdRevenueTypes.ID; ScholarshipTypeID -> EdScholarshipTypes.ID; StudentID -> EdStudentsTable.ID; RefundStatusID -> EdTransactionStatus.ID

## EdProgramsRegisteredStudents  (rows in demo: 0)
Screens: Programs Registered Students / الطلاب المسجلين في البرنامج التأهيلي
Columns: ID int NOT NULL, CompanyID int, ProgramStatusID varchar(50), ProgramRegistrationID int, FoundationProgramID int, ProgramPrice decimal(18,6), ScholarshipDiscount decimal(18,6), ScholarshipDiscountPercentage decimal(18,6), ProgramPriceAfterDiscount decimal(18,6), LevelID int, CourseID int, InstructorID int, LevelClassID int, Room int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Friday bit, Saturday bit
Links: CourseID -> EdCourses.ID; ProgramStatusID -> EdCourseStatus.ID; FoundationProgramID -> EdFoundationPrograms.ID; LevelClassID -> EdProgramCourseClasses.ID; LevelID -> EdProgramLevels.ID; InstructorID -> HrEmpTable.ID

## EdProgramsRegistration  (rows in demo: 0)
Screens: Programs Registration / التسجيل في البرامج التأهيلية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ProgramRegStatusID varchar(50), ProgramRegDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, FoundationProgramID int, ProgramPrice decimal(18,6), ScholarshipTypeID int, ScholarshipDiscount decimal(18,6), ScholarshipDiscountPercentage decimal(18,6), ProgramPriceAfterDiscount decimal(18,6), LevelID int, CourseID int, LevelClassID int, ClassRoomID int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Friday bit, Saturday bit, RevenueTypeID int, PricePerProgram bit, PricePerStudentType bit, PlacementExamID int, LedgerVoucherID varchar(50), AutomaticRegistrationFlag bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: ClassRoomID -> EdClassRooms.ID; CourseID -> EdCourses.ID; FoundationProgramID -> EdFoundationPrograms.ID; LevelClassID -> EdProgramCourseClasses.ID; LevelID -> EdProgramLevels.ID; PlacementExamID -> EdProgramsPlacementExams.ID; RevenueTypeID -> EdRevenueTypes.ID; ScholarshipTypeID -> EdScholarshipTypes.ID; StudentID -> EdStudentsTable.ID; ProgramRegStatusID -> EdTransactionStatus.ID

## EdRegisteredCourses  (rows in demo: 0)
Screens: Registration Exception Registered Courses / المواد المسجلة في شاشة استثناءات التسجيل; Registered Courses / الطلاب المسجلين في شاشة التسجيل; Registered Courses / الطلاب المسجلين في شاشة التسجيل; Registered Courses / الطلاب المسجلين في شاشة التسجيل
Columns: ID int NOT NULL, CompanyID int, RegID int, CourseStatusID varchar(50), StudentID int, CourseGroupID int, CourseID int, CoursePrice decimal(18,6), ScholarshipDiscountPercentage decimal(18,6), ScholarshipDiscountAmount decimal(18,6), UniversityDiscountPercentage decimal(18,6), UniversityDiscountAmount decimal(18,6), TotalDiscount decimal(18,6), CoursePriceAfterDiscount decimal(18,6), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), CourseClassID int, ClassRoomID int, MajorID int, DepartmentID int, CollegeID int, NumberOfSeats decimal(18,0), OccupiedSeats int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Friday bit, Saturday bit, Note nvarchar(1000), Register varchar(255)
Links: ClassRoomID -> EdClassRooms.ID; CollegeID -> EdColleges.ID; CourseGroupID -> EdCourseGroupTypes.ID; CourseID -> EdCourses.ID; CourseClassID -> EdCoursesClasses.ID; CourseStatusID -> EdCourseStatus.ID; RegID -> EdRegistrations.ID; StudentID -> EdStudentsTable.ID

## EdRegisteredStudents  (rows in demo: 0)
Screens: Registered Students / الطلاب المسجلين; Registered Students / الطلاب المسجلين
Columns: ID int NOT NULL, CompanyID int, ConfirmationFlag bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CourseID int, StudentMarksID int, StudentID int, FirstMark decimal(18,4), SecondMark decimal(18,4), MidMark decimal(18,4), WorkMark decimal(18,4), FinalMark decimal(18,4), TotalMark decimal(18,4), GradePoints decimal(18,4), ResultStatusID varchar(50), LetterGradeID varchar(50), MarkTypesID nvarchar(510), CreatedUser int, CreatedDate date, ReferenceTableName nvarchar(510), ReferenceRecordID int, Note nvarchar(-1)
Links: CourseID -> EdCourses.ID; LetterGradeID -> EdLetterGrades.ID; StudentID -> EdStudentsTable.ID

## EdRegisteredStudentsMarksNew  (rows in demo: 0)
Screens: Registered Students Marks New / علامات الطلاب المسجلين الجديدة
Columns: ID int NOT NULL, CompanyID int, ConfirmationFlag bit, StudentsMarksModificationID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CourseID int, StudentMarksID int, RegisteredStudentsID int, StudentID int, FirstMark decimal(18,4), SecondMark decimal(18,4), MidMark decimal(18,4), WorkMark decimal(18,4), FinalMark decimal(18,4), TotalMark decimal(18,4), LetterGradeID varchar(50), GradePoints decimal(18,4), ResultStatusID varchar(50), ReferenceTableName nvarchar(510), ReferenceRecordID int, Note nvarchar(-1)
Links: CourseID -> EdCourses.ID; LetterGradeID -> EdLetterGrades.ID; ResultStatusID -> EdStudentExamResultStatus.ID; StudentMarksID -> EdStudentsMarks.ID; StudentsMarksModificationID -> EdStudentsMarksModifications.ID; StudentID -> EdStudentsTable.ID

## EdRegisteredStudentsMarksPrevious  (rows in demo: 0)
Screens: Registered Students Marks Previous / علامات الطلاب المسجلين السابقة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentsMarksModificationID int, CourseID int, StudentMarksID int, StudentID int, FirstMark decimal(18,4), SecondMark decimal(18,4), MidMark decimal(18,4), WorkMark decimal(18,4), FinalMark decimal(18,4), TotalMark decimal(18,4), GradePoints decimal(18,4), LetterGradeID varchar(50), ResultStatusID varchar(50), ReferenceTableName nvarchar(510), ReferenceRecordID int, Note nvarchar(-1)
Links: CourseID -> EdCourses.ID; LetterGradeID -> EdLetterGrades.ID; ResultStatusID -> EdStudentExamResultStatus.ID; StudentMarksID -> EdStudentsMarks.ID; StudentsMarksModificationID -> EdStudentsMarksModifications.ID; StudentID -> EdStudentsTable.ID

## EdRegistrationRequest  (rows in demo: 0, MasterTableFlag)
Screens: Registration  Request / طلب التسجيل
Columns: ID int NOT NULL, CompanyID int, RequestStatusID varchar(50), StudentID int, MajorID int, CourseID int, CourseClassID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(1000)

## EdRegistrationTypes  (rows in demo: 2, SetupTableFlag)
Screens: RegistrationTypes / 
Columns: ID varchar(55) NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255)

## EdRegistrations  (rows in demo: 0)
Screens: Registration Exceptions / استثناءات التسجيل; Registrations / التسجيلات; Students - Registration / حركات التسجيل; Students - Registration / حركات التسجيل
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), RegistrationDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RegistrationStatusID varchar(50), StudentUserID int, StudentID int, ScholarshipTypeID int, AcademicYearID int, SemesterID int, RevenueTypeID int, TotalAmountBeforeDiscount decimal(18,4), TotalScholarshipDiscount decimal(18,6), TotalUniversityDiscount decimal(18,6), TotalDiscount decimal(18,6), TotalAmountAfterDiscount decimal(18,4), TotalAmountBeforeServices decimal(18,4), TotalAmountAfterServices decimal(18,4), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6), RegistrationException bit, LedgerVoucherID varchar(50), SemesterGPA decimal(18,4), TotalPassedHours int, TotalAttemptedHours int, SemesterRegisteredcourses int, SemesterPassedCourses int, CGPA decimal(18,1), TotalAddedCourses int, TotalDroppedCourses int, TotalWithdrawalCourses int, TotalSemesterhours int, StudyType varchar(255), Note varchar(-1), ReferenceDocument varchar(255), ReferenceDate datetime, FeeAmount decimal(18,6), PenalityID int, CalendarID varchar(255), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: AcademicYearID -> EdAcademicYears.ID; RevenueTypeID -> EdRevenueTypes.ID; ScholarshipTypeID -> EdScholarshipTypes.ID; SemesterID -> EdSemesters.ID; StudentID -> EdStudentsTable.ID; RegistrationStatusID -> EdTransactionStatus.ID

## EdRegistrationsDiscounts  (rows in demo: 0)
Screens: Registrations Discounts / 
Columns: ID int NOT NULL, CompanyID int, RegID int, DiscountTypeID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DiscountPercentage decimal(18,3), DiscountAmount decimal(18,6), Note varchar(500), CreatedUser int, CreatedDate datetime, Active bit

## EdRegistrationsTrans  (rows in demo: 0)
Screens: Registration Transaction / 
Columns: ID int NOT NULL, CompanyID int, RegID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Amount decimal(18,6), CurrencyID varchar(50), DiscountPercentage decimal(18,6), DiscountAmount decimal(18,6), AmountAfterDiscount decimal(18,6), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyNetTotalAfterDiscount decimal(18,6)

## EdReservedEquipments  (rows in demo: 0)
Screens: Reserved Equipment / المعدات المحجوزة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CourseID int, EquipmentID int, ClassRoomID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: ClassRoomID -> EdClassRooms.ID; CourseID -> EdCourses.ID; EquipmentID -> EdEquipments.ID

## EdRevenueTypes  (rows in demo: 28, SetupTableFlag)
Screens: Revenue Types / انواع الايرادات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CustInvoiceTransTypesID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: CustInvoiceTransTypesID -> CustInvoiceTransTypes.ID

## EdRoundTypes  (rows in demo: 5, SetupTableFlag)
Screens: Round Types / أنواع الدورات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## EdScholarshipTypes  (rows in demo: 5, SetupTableFlag)
Screens: Scholarship Types / أنواع المنح
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LedgerAccountID int, MinGPA decimal(18,4), HoursPassed decimal(18,0), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## EdScholarships  (rows in demo: 0)
Screens: Scholarships and Sponsorships / منح وكفالات الطلاب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ScholershipStatusID varchar(50), ScholarshipDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, SponsorID int, ScholarshipTypeID int, ScholarshipPercentage decimal(18,4), SponsorshipPercentage decimal(18,4), MinGPA decimal(18,4), ActiveFrom datetime, ActiveTo datetime, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1), CustID int, NumberOfScholarshipHours int, RemainingHours int, ConsumedHours int, CurrentlyReservedConsumedHours int, CurrentlyReservedRemainingHours int
Links: SponsorID -> CustTable.ID; ScholarshipTypeID -> EdScholarshipTypes.ID; StudentID -> EdStudentsTable.ID; ScholershipStatusID -> EdTransactionStatus.ID

## EdScholarshipsSponsorshipsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Scholarships And Sponsorships Prerequisite / متطلبات المنح وكفالات الطلاب; Scholarships Prerequisite / متطلبات منح الطلاب; SponsorshipsPrerequisite / متطلبات كفالات الطلاب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), StudentID int, StudentFullNameEn nvarchar(500), StudentFullNameAr nvarchar(500), ScholarshipTypeID int, ScholarshipTypeDescriptionEn nvarchar(500), ScholarshipTypeDescriptionAr nvarchar(500)

## EdScholarshipsSponsorshipsTemp  (rows in demo: 0)
Screens: Scholarships and Sponsorships / المنح الدراسية والكفالات
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentNumber varchar(50), StudentDescriptionAr nvarchar(510), StudentDescriptionEn nvarchar(510), MajorID int, MajorDescriptionAr nvarchar(510), MajorDescriptionEn nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), ScholarshipTypeID int, ScholarshipTypeDescriptionEn nvarchar(510), ScholarshipTypeDescriptionAr nvarchar(510), ScholarshipPercentage int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SponsorID int, SponsorFullNameEn nvarchar(500), SponsorFullNameAr nvarchar(500), SponsorshipPercentage int, MinGPA decimal(18,6), GPA decimal(18,6)

## EdSemesterCalendarfor  (rows in demo: 4, SetupTableFlag)
Screens: Semester Calendar for / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## EdSemesterCalender  (rows in demo: 0)
Screens: Academic Calendar / التقويم الجامعي
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, CalenderActionID int, CalenderFromDate datetime, CalenderToDate datetime, CalenderFromTime datetime, CalenderToTime datetime, CalendarforID varchar(50), AcademicYears varchar(255), Colleges varchar(255), MinimumCGPA decimal(18,0), CreatedUser int, CreatedDate datetime, Notes varchar(-1)
Links: AcademicYearID -> EdAcademicYears.ID; CalenderActionID -> EdCalenderActions.ID; SemesterID -> EdSemesters.ID

## EdSemesterCalenderRpt  (rows in demo: 0, MasterTableFlag)
Screens: Semester Calender Prerequisite / متطلبات التقويم الجامعي
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500)

## EdSemesterCalenderTemp  (rows in demo: 0)
Screens: Semester Calender / التقويم الفصلي
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), ActivityFromDate datetime, ActivityToDate datetime, ActivityDescriptionEn nvarchar(510), ActivityDescriptionAr nvarchar(510), Notes varchar(-1)
Links: RptID -> EdSemesterCalenderRpt.ID

## EdSemesterGPARules  (rows in demo: 0)
Screens: Semester GPA Rules / شروط المعدل لكل فصل
Columns: ID int NOT NULL, CompanyID int, AcademicYearID int, SemesterID int, MinimumGPA decimal(18,6), MaximumGPA decimal(18,6), FullMinHours decimal(18,0), FullMaxHours decimal(18,0), PartMinHours decimal(18,0), PartMaxHours decimal(18,0), GraduatesMinHours decimal(18,0), GraduatesMaxHours decimal(18,0)
Links: AcademicYearID -> EdAcademicYears.ID; SemesterID -> EdSemesters.ID

## EdSemesterStudentServices  (rows in demo: 0)
Screens: Semester Student Services / خدمات الطلاب الفصلية
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), SemesterID int, StudentServicesID int, RevenueTypeID int, CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: RevenueTypeID -> EdRevenueTypes.ID; SemesterID -> EdSemesters.ID; StudentServicesID -> EdStudentServices.ID

## EdSemesterTypes  (rows in demo: 3, SetupTableFlag)
Screens: Semester Types / انواع الفصل الدراسي
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## EdSemesters  (rows in demo: 0, MasterTableFlag)
Screens: Semesters / الفصول الدراسية
Columns: ID int NOT NULL, CompanyID int, SemesterDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterTypeID varchar(50), PartMaxHours decimal(18,0), PartMinHours decimal(18,0), FullMaxHours decimal(18,0), FullMinHours decimal(18,0), PrivateMaxHours decimal(18,0), SemesterStartDate datetime, SemesterEndDate datetime, IsActive bit, CreatedUser int, CreatedDate datetime, Note nvarchar(-1), StudentCodePrefix varchar(255)
Links: AcademicYearID -> EdAcademicYears.ID; SemesterTypeID -> EdSemesterTypes.ID

## EdStudentAppealReasons  (rows in demo: 0)
Screens: Student Appeal Reasons / أسباب طلب الاعتراض
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn varchar(250), DescriptionAr nvarchar(500)

## EdStudentDiscountTypeDetails  (rows in demo: 0)
Screens: Student Discount Type Details / تفاصيل انواع خصومات الطلاب
Columns: ID int NOT NULL, CompanyID int, DiscountTypeID int, MinimumCGPA decimal(18,4), MinimumRegisteredHours int, MinimumPassedHours int, AfterNoOfSemesters varchar(255)
Links: DiscountTypeID -> EdStudentDiscountTypes.ID

## EdStudentDiscountTypes  (rows in demo: 0, MasterTableFlag)
Screens: Discount Types / انواع الخصومات
Columns: ID int NOT NULL, CompanyID int, Active bit, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), LedgerAccountID int, DiscountPercentage decimal(18,3), DiscountAmount decimal(18,6), MajorID int, FromAcademicYearID int, ToAcademicYearID int, FromSemesterID int, ToSemesterID int, GraduatedFrom int, NationallityID varchar(50), HighSchoolGradeFrom decimal(18,6), HighSchoolGradeTo decimal(18,6), FromCGPA decimal(18,6), ToCGPA decimal(18,6), NumberOfFamilyMembers int, EmployeesWorkTermInYears int, IncludesRepeatedCourses bit, ForMemberID int, Note nvarchar(-1), CreatedUser int, CreatedDate datetime
Links: LedgerAccountID -> LedgerTable.ID

## EdStudentExamResultStatus  (rows in demo: 5, SetupTableFlag)
Screens: Student Exam Result Status / حالة نتيجة إمتحان الطالب
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1), color int

## EdStudentGraduationTypes  (rows in demo: 8, SetupTableFlag)
Screens: Graduation Types / انواع التخرج
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## EdStudentGroups  (rows in demo: 3, SetupTableFlag)
Screens: Student Groups / مجموعات الطلاب
Columns: ID varchar(50) NOT NULL, CompanyID int, StudentSequanceID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## EdStudentInformationModification  (rows in demo: 0)
Screens: Student Information Modification / تعديل معلومات الطالب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationDate datetime, StudentInformationModificationStatusID varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, OldUserID int, StudentUserID int, AppliedStatusID varchar(50), StudentsTypeID varchar(50), AdvisorID int, StudentPhoto image, GenderID int, DateOfBirth datetime, CountryOfBirth varchar(5), ReligionID int, NationallityID varchar(5), CountryOfCitizenship varchar(5), PassPortNumber varchar(255), PassPortIssuedDate datetime, PassPortExpiryDate datetime, IDCardNum varchar(255), IDCardIssuedDate datetime, Telephone1 varchar(255), Telephone2 varchar(255), Address nvarchar(-1), Email varchar(-1), Ethnicity int, GraduatedFrom int, NameOfSchool nvarchar(510), AttemptsatGrade12 int, Year int, Round int, Grade10 decimal(18,0), Grade11 decimal(18,0), Grade12 decimal(18,0), AvgTotal decimal(18,0), Field varchar(50), Kurdish varchar(255), Arabic decimal(18,0), English decimal(18,0), Math decimal(18,0), Biology decimal(18,0), Chemistry decimal(18,0), Physics decimal(18,0), Geography decimal(18,0), Economics decimal(18,0), Total decimal(18,0), History decimal(18,0), Other varchar(255), Subject1 varchar(255), Subject2 varchar(255), Subject3 varchar(255), Subject4 varchar(255), Subject5 varchar(255), Subject6 varchar(255), Subject7 varchar(255), Subject8 varchar(255), Grade1 decimal(18,0), Grade2 decimal(18,0), Grade3 decimal(18,0), Grade4 decimal(18,0), Grade5 decimal(18,0), Grade6 decimal(18,0), Grade7 decimal(18,0), Grade8 decimal(18,0), InstituteGradesTotal decimal(18,0), KnowingAboutTypesID int, OtherMethod varchar(255), StdPaymentTermID int, StdReceiptMethodID int, StdGroupID int, ExpSemesterID int, ExpAcademicYearID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, ReferenceDocument varchar(255), ReferenceDate varchar(255), Note nvarchar(-1)
Links: StdReceiptMethodID -> CashReceiptMethods.ID; StdGroupID -> CustGroups.ID; Round -> EdRoundTypes.ID; ExpSemesterID -> EdSemesters.ID; GraduatedFrom -> EdStudentGraduationTypes.ID; StudentID -> EdStudentsTable.ID; StudentsTypeID -> EdStudentTypes.ID; Ethnicity -> GenEthnicities.ID; GenderID -> SysLookUpDetails.ID; ReligionID -> SysLookUpDetails.ID; KnowingAboutTypesID -> SysLookUpDetails.ID

## EdStudentInformationRpt  (rows in demo: 0, MasterTableFlag)
Screens: Student Information Prerequisite / متطلبات معلومات الطالب الشخصية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), StudentID int, StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500)

## EdStudentInformationTemp  (rows in demo: 0)
Screens: Student Information / معلومات الطالب
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentUniversityNumber varchar(255), StudentID int, StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), StudentStatusID varchar(50), StudentStatusDescriptionEn nvarchar(510), StudentStatusDescriptionAr nvarchar(510), StudentGroupID varchar(50), StudentGroupDescriptionEn nvarchar(510), StudentGroupDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), AdvisorID int, AdvisorDescriptionEn nvarchar(510), AdvisorDescriptionAr nvarchar(510), Email varchar(255), StudentPhoto varbinary, IDCardNum varchar(255), InstitutionTypeID int, InstitutionTypeDescriptionEn nvarchar(510), InstitutionTypeDescriptionAr nvarchar(510), InstitutionGraduationYear int, InstitutionGraduationAvg decimal(18,0), TotalPlanHours int, GenderID varchar(50), GenderDescriptionEn nvarchar(510), GenderDescriptionAr nvarchar(510), NationallityID varchar(255), NationallityDescriptionEn nvarchar(510), NationallityDescriptionAr nvarchar(510), StudyTypeID varchar(20), StudyTypeDescriptionEn nvarchar(510), StudyTypeDescriptionAr nvarchar(510), AppliedStatusID varchar(50), AppliedStatusDescriptionEn nvarchar(510), AppliedStatusDescriptionAr nvarchar(510), StudentsTypeID varchar(50), StudentsTypeDescriptionEn nvarchar(510), StudentsTypeDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), PassedHours int, FailedHours int, Credit decimal(18,6), Debit decimal(18,6), WithdrawnHoursCurrentSemester int, WithdrawnHoursAllSemesters int, SemesterGPA decimal(18,6), CGPA decimal(18,6)
Links: RptID -> EdStudentInformationRpt.ID

## EdStudentLogs  (rows in demo: 0)
Screens: Student Logs / 
Columns: ID int NOT NULL, CompanyID int, SystemLog bit, StatusID varchar(250), StudentID int, DescriptionEn nvarchar(500), DescriptionAr nvarchar(500), Note nvarchar(3000), CreatedUser int, CreatedDate datetime, AcademicYearID int, SemesterID int, MajorID int, LogDate datetime

## EdStudentMajorModification  (rows in demo: 0)
Screens: Major Modification / تغير التخصص
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ModificationStatusID varchar(50), ModificationDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, CurrentMajorID int, NewMajorID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: StudentID -> EdStudentsTable.ID; ModificationStatusID -> EdTransactionStatus.ID; CurrentMajorID -> EdMajors.ID; NewMajorID -> EdMajors.ID

## EdStudentMajorModificationDetails  (rows in demo: 0)
Screens: Student Major Modification Details / تفاصيل حركة تعديل تخصص الطالب
Columns: ID int NOT NULL, CompanyID int, OldCourseID int, NewCourseID int, ModificationID int, Checked bit
Links: OldCourseID -> EdCourses.ID; NewCourseID -> EdCourses.ID; ModificationID -> EdStudentMajorModification.ID

## EdStudentReferences  (rows in demo: 0)
Screens: Student References / مراجع الطالب; Student References / مراجع الطالب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, ReferenceRelation varchar(255), TelephoneNo varchar(255), Address varchar(255), Email varchar(255), CreatedUser int, CreatedDate datetime, Note nvarchar(-1), ApplicantID int
Links: StudentID -> EdStudentsTable.ID

## EdStudentServices  (rows in demo: 0, MasterTableFlag)
Screens: Student Services / خدمات الطلاب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RevenueTypeID int, Amount decimal(18,4), NationallityID varchar(50), MajorID int, StudentAcademicYearID int, CurrencyID varchar(50), DiscountPercentage decimal(18,3), DiscountAmount decimal(18,6), CreatedUser int, CreatedDate datetime, Note varchar(255)
Links: RevenueTypeID -> EdRevenueTypes.ID

## EdStudentStatementRpt  (rows in demo: 0, MasterTableFlag)
Screens: Student Statement Prerequisite / متطلبات كشف حساب الطالب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), PeriodRangeID varchar(50), FromDate datetime, ToDate datetime, UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), StudentID int, StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500)

## EdStudentStatementTemp  (rows in demo: 0)
Screens: Student Statement / كشف حساب الطالب
Columns: ID int NOT NULL, CompanyID int, RptID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), StudentID int, StudentNumber varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), TransDate datetime, Debit decimal(18,6), MainCurrencyDebit decimal(18,6), Credit decimal(18,6), MainCurrencyCredit decimal(18,6), Settled decimal(18,6), MainCurrencySettled decimal(18,6), Remaining decimal(18,6), MainCurrencyRemaining decimal(18,6), Temp bit
Links: RptID -> EdStudentStatementRpt.ID

## EdStudentStatusModificationAction  (rows in demo: 6, SetupTableFlag)
Screens: Student Status Modification Action / حالة تغيير حالة الطالب
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## EdStudentStudyInformationModification  (rows in demo: 0)
Screens: Student Study Information Modification / تعديل معلومات الطالب الدراسية
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StudentStudyInformationModificationStatusID varchar(50), StudentStudyInformationModificationDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentID int, StudyTypeID varchar(20), StudentStudyProgramID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: StudentID -> EdStudentsTable.ID; StudentStudyInformationModificationStatusID -> EdTransactionStatus.ID

## EdStudentStudyPrograms  (rows in demo: 4, SetupTableFlag)
Screens: Student Study Program / برنامج دراسة الطالب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), DescriptionAr varchar(255), PricingMethodID varchar(255), MinAllowedGPA decimal(18,6), ConvertToProgramID int, ExceptionFromPostponementRule bit

## EdStudentTimetableRpt  (rows in demo: 0, MasterTableFlag)
Screens: Student Timetable Prerequisite / متطلبات جدول الطالب; Student Timetable Prerequisite / متطلبات جدول الطالب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, SemesterID int, UniversityID int, CollegeID int, DepartmentID int, MajorID int, StudentID int, AcademicYearDescriptionEn varchar(255), AcademicYearDescriptionAr varchar(255), SemesterDescriptionEn varchar(255), SemesterDescriptionAr varchar(255), UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), StudentFullNameEn nvarchar(510), StudentFullNameAr nvarchar(510), CreatedUser int, CreatedDate datetime

## EdStudentTimetableTemp  (rows in demo: 0)
Screens: Student Timetable / جدول الطالب
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn varchar(255), AcademicYearDescriptionAr varchar(255), SemesterID int, SemesterDescriptionEn varchar(255), SemesterDescriptionAr varchar(255), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), StudentID int, StudentNumber varchar(50), StudentFullNameEn nvarchar(510), StudentFullNameAr nvarchar(510), CourseID int, CourseCode varchar(255), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, ClassDescriptionEn nvarchar(510), ClassDescriptionAr nvarchar(510), CreditHours int, StartTime datetime, EndTime datetime, Sun bit, Mon bit, Tues bit, Wed bit, Thu bit, Fri bit, Sat bit, ClassRoomID int, ClassRoomDescriptionEn nvarchar(510), ClassRoomDescriptionAr nvarchar(510), InstructorID int, InstructorDescriptionEn nvarchar(510), InstructorDescriptionAr nvarchar(510)
Links: RptID -> EdStudentTimetableRpt.ID

## EdStudentTypes  (rows in demo: 2, SetupTableFlag)
Screens: Student Types / أنواع الطالب
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Notes varchar(-1)

## EdStudentesConflicts  (rows in demo: 0)
Screens: Studentes Conflicts / تعارض الطلاب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255)

## EdStudentsAbsencePercentageRpt  (rows in demo: 0, MasterTableFlag)
Screens: Students Absence Percentage Prerequisite / متطلبات نسب غيابات الطلاب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), CourseID int, CourseDescriptionEn nvarchar(500), CourseDescriptionAr nvarchar(500), CourseClassID int, ClassDescriptionEn nvarchar(500), ClassDescriptionAr nvarchar(500), StudentID int, StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500), AbsenceTypeID varchar(50)

## EdStudentsAbsencePercentageTemp  (rows in demo: 0)
Screens: Students Absence Percentage / نسبة غياب الطلبه
Columns: ID int NOT NULL, CompanyID int, RptID int, UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), CourseID int, CourseCode varchar(50), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseClassID int, ClassDescriptionEn nvarchar(510), ClassDescriptionAr nvarchar(510), StudentID int, StudentCode varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), AbsenceTypeID varchar(50), NumberOfSessions decimal(18,4), NumberOfAbsences decimal(18,0), AbsencePercentage decimal(18,6), Temp int
Links: RptID -> EdStudentsAbsencePercentageRpt.ID

## EdStudentsAdmissionTrans  (rows in demo: 0)
Screens: Student Admission Transaction / 
Columns: ID int NOT NULL, CompanyID int, AdmissionID int, AdmissionPricesID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), Amount decimal(18,4), CurrencyID nvarchar(8), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6)

## EdStudentsAdmissions  (rows in demo: 0)
Screens: Students Admissions / 
Columns: ID int NOT NULL, CompanyID int, ApplicantCode varchar(255), AdmissionsStatusID varchar(50), AdmissionsDate datetime, StudentID int, DescriptionEn varchar(255), DescriptionAr varchar(255), AcademicYearID int, SemesterID int, CreatedUser int, PostedUser int, PostedDate datetime, LedgerVoucherID varchar(50), StdPaymentTermID int, RevenueTypeID int, ReferenceDocument varchar(255), ReferenceDate datetime, CreatedDate datetime, Note varchar(255)

## EdStudentsApplicants  (rows in demo: 0, MasterTableFlag)
Screens: Enrollment Applicants / المتقدمون للالتحاق
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), ApplyingStatusID varchar(50), ApplyingDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentPostingProfileID int, AcademicYearID int, SemesterID int, DesiredMajorID int, AppliedStatusID varchar(50), StudentsTypeID varchar(50), StudentPhoto varbinary, GenderID int, DateOfBirth datetime, CountryOfBirth varchar(5), ReligionID int, NationallityID varchar(250), CountryOfCitizenship varchar(5), PassPortNumber varchar(255), PassPortIssuedDate datetime, PassPortExpiryDate datetime, IDCardNum varchar(255), IDCardIssuedDate datetime, Telephone1 varchar(255), Telephone2 varchar(255), Address varchar(255), Email varchar(255), GraduatedFrom int, NameOfSchool varchar(255), YearID int, StudyTypeID varchar(20), Grade10 decimal(18,0), Grade11 decimal(18,0), Grade12 decimal(18,0), AvgTotal decimal(18,0), KnowingAboutTypesID int, OtherMethod varchar(255), StdGroupID int, StudentStudyProgramID int, FirstName varchar(255), SecondName varchar(255), ThirdName varchar(255), StudentGroupID varchar(255), FamilyName varchar(255), FirstNameAr varchar(255), SecondNameAr varchar(255), ThirdNameAr varchar(255), FamilyNameAr varchar(255), MotherFullNameEn varchar(255), MotherFullNameAr varchar(255), MotherIDCardNum varchar(255), DepartmentID int, HighSchoolRate decimal(18,0), HighSchoolRateAfterException decimal(18,0), FieldID int, StdPaymentTermID int, StdReceiptMethodID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Notes varchar(255), StudentID int, Fax varchar(255), POBox varchar(255), PostalCode varchar(255), BirthCertificate varchar(255), BirthCertificateName varchar(255), CopyOfTheID varchar(255), CopyOfTheIDName varchar(255), Script varchar(255), ScriptName varchar(255), CountryOfCertificate varchar(5), HighDiplomaAverage decimal(18,6), HighDiplomaYear varchar(255), HighDiplomaSpecialization varchar(255), HighDiplomaCountry varchar(255), HighDiplomaNameOfTheCollege varchar(255), PreviousUniversityCumulativeAverage decimal(18,6), PreviousUniversityEarnedHours decimal(18,6), PreviousUniversityCountry varchar(255), PreviousUniversityName varchar(255), PreviousUniversitySpecialization varchar(255), ResidenceCityID int, DistrictID int, CountryID varchar(50), BuildingsNo varchar(255), StreetName varchar(255), MotherNationallityID varchar(250), Round int

## EdStudentsApplicantsDiscounts  (rows in demo: 0)
Screens: Students Applicants Discounts / خصومات الطلبة المتقدمين
Columns: ID int NOT NULL, CompanyID int, ApplicantID int, DiscountTypeID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DiscountPercentage decimal(18,3), DiscountAmount decimal(18,6), Note varchar(500), CreatedUser int, CreatedDate datetime, Active bit

## EdStudentsApplicantsStatus  (rows in demo: 4, SetupTableFlag)
Screens: Students Applicants Status / 
Columns: ID varchar(50) NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Color int

## EdStudentsClearance  (rows in demo: 0)
Screens: Students Clearance / مخالصة الطلاب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), ClearanceCode varchar(50), ClearanceDate datetime, ClearanceStatusID varchar(50), StudentID int, GrduationID nvarchar(500), AcademicYearID int, SemesterID int, MajorID int, DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(500)

## EdStudentsConflicts  (rows in demo: 0)
Screens: Students Conflicts / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), CourseID int, ClassRoomID int, InstructorID int, StartTime datetime, EndTime datetime, CourseClassID int, StudentID int, ExamID int, ExamDate datetime

## EdStudentsContactsInformationRpt  (rows in demo: 0, MasterTableFlag)
Screens: Student Contacts Information Prerequisite / متطلبات جهات اتصال االطالب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), StudentID int, StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500)

## EdStudentsContactsInformationTemp  (rows in demo: 0)
Screens: Students Contacts Information / معلومات جهات اتصال الطلاب
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn varchar(255), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn varchar(255), SemesterDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn varchar(255), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn varchar(255), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn varchar(255), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn varchar(255), MajorDescriptionAr nvarchar(510), StudentID int, StudentNumber varchar(50), StudentDescriptionEn varchar(255), StudentDescriptionAr nvarchar(510), StudentPhoto image, Telephone1 varchar(255), Telephone2 varchar(255), Email varchar(255), Address nvarchar(-1)
Links: RptID -> EdStudentsContactsInformationRpt.ID

## EdStudentsDeActivation  (rows in demo: 0)
Screens: Students Deactivation / الغاء تفعيل الطالب
Columns: ID int NOT NULL, CompanyID int, DeactivationStatusID varchar(50), Code varchar(50), DeactivationDate datetime, DescriptionEn varchar(250), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(1000)

## EdStudentsDeActivationDetails  (rows in demo: 0)
Screens: Student Deactivation Details / تفاصيل الغاء تفعيل الطلاب
Columns: ID int NOT NULL, CompanyID int, StudentDeActiveID int, StudentID int, CheckFlag bit
Links: StudentDeActiveID -> EdStudentsDeActivation.ID; StudentID -> EdStudentsTable.ID

## EdStudentsFoundationExamGradeAppeals  (rows in demo: 0)
Screens: Students Foundation Exam Grade Appeals / الاعتراض على علامة طلاب البرامج
Columns: ID int NOT NULL, CompanyID int, StudentAppealDate datetime, StudentAppealStatusID varchar(50), StudentID int, FoundationProgramID int, LevelID int, LevelClassID int, FoundationExamID int, Reason varchar(250), GradeReceived decimal(18,2)
Links: FoundationExamID -> EdFoundationExams.ID; FoundationProgramID -> EdFoundationPrograms.ID; LevelClassID -> EdProgramCourseClasses.ID; LevelID -> EdProgramLevels.ID; StudentID -> EdStudentsTable.ID

## EdStudentsGPAsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Students GPAs Prerequisite / متطلب معدلات الطلاب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), GPAFrom decimal(18,6), GPATo decimal(18,6)

## EdStudentsGPAsTemp  (rows in demo: 0)
Screens: Students GPAs / معدلات الطلاب
Columns: ID int NOT NULL, CompanyID int, RptID int, AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), StudentID int, StudentNumber varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), GPA decimal(18,6)
Links: RptID -> EdStudentsGPAsRpt.ID

## EdStudentsGradeAppeals  (rows in demo: 0)
Screens: Students Grade Appeals / طلبات الاعتراض على العلامة
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StudentAppealDate datetime, StudentAppealStatusID varchar(50), StudentID int, AcademicYearID int, SemesterID int, CourseID int, CourseClassID int, GradeReceived decimal(18,2), Reason varchar(250), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime
Links: AcademicYearID -> EdAcademicYears.ID; CourseID -> EdCourses.ID; CourseClassID -> EdCoursesClasses.ID; SemesterID -> EdSemesters.ID; StudentID -> EdStudentsTable.ID

## EdStudentsGradeAppealsPrices  (rows in demo: 6, SetupTableFlag)
Screens: Grade Appeals Prices / اسعار استئناف العلامات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), RevenueTypeID int, Amount decimal(18,4), AcademicYearID int, SemesterID int, MajorID int, StudentGroupID varchar(50), CreatedUser int, CreatedDate datetime, Note varchar(255), CurrencyID varchar(255), StudentStudyProgramID int, LedgerAccountID int, IsActive bit

## EdStudentsGradeAppealsTrans  (rows in demo: 0)
Screens: Students Grade Appeals Transaction / 
Columns: ID int NOT NULL, CompanyID int, GradeAppealsID int, GradeAppealsPricesID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(510), Amount decimal(18,4), CurrencyID nvarchar(8), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6)

## EdStudentsHighSchoolSubjects  (rows in demo: 0)
Screens: Students High School Subjects / مواد الدراسة الثانوية
Columns: ID int NOT NULL, CompanyID int, StudentID int, FieldID varchar(250), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Score decimal(18,6), Notes varchar(-1), ApplicantID int

## EdStudentsLevelExams  (rows in demo: 0, MasterTableFlag)
Screens: Student Level Exams / امتحان المستوى للطلاب
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), Code varchar(50), DescriptionAr nvarchar(500), AdmissionID int, ResultStatusID varchar(50), Score decimal(18,0), LevelExamID int, LevelExamResultsID varchar(255), StudentID int, AcademicYearID int, SemesterID int, MajorID int

## EdStudentsListRpt  (rows in demo: 0, MasterTableFlag)
Screens: Students Data Prerequisite / متطلبات معلومات الطلبة
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), GenderID int, GenderDescriptionEn nvarchar(500), GenderDescriptionAr nvarchar(500), StudentStatusID varchar(50), StudentTypeID varchar(50)

## EdStudentsListTemp  (rows in demo: 0)
Screens: Students List / قائمة الطلاب
Columns: ID int NOT NULL, CompanyID int, RptID int, UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), GenderID int, GenderDescriptionEn varchar(2550), GenderDescriptionAr nvarchar(510), StudentStatusID varchar(50), StudentTypeID varchar(50), StudentID int, StudentCode varchar(50), StudentDescriptionEn varchar(255), StudentDescriptionAr nvarchar(510)
Links: RptID -> EdStudentsListRpt.ID

## EdStudentsMarks  (rows in demo: 0)
Screens: Students Marks / علامات الطلاب; Students Marks / علامات الطلاب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StudentsMarkStatusID varchar(50), StudentsMarkDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, MarkTypesID nvarchar(510), CourseID int, CourseClassID int, FirstSecondFinalExam bit, MidFinalExam bit, Works bit, IsPassFail bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: AcademicYearID -> EdAcademicYears.ID; CourseID -> EdCourses.ID; CourseClassID -> EdCoursesClasses.ID; SemesterID -> EdSemesters.ID; StudentsMarkStatusID -> EdTransactionStatus.ID

## EdStudentsMarksModifications  (rows in demo: 0)
Screens: Marks Modification / تعديل علامات الطلاب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StudentMarksModificationStatusID varchar(50), StudentMarksModificationDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, CourseID int, CourseClassID int, FirstSecondFinalExam bit, MidFinalExam bit, MarkTypeID varchar(250), Works bit, IsPassFail bit, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: AcademicYearID -> EdAcademicYears.ID; CourseID -> EdCourses.ID; SemesterID -> EdSemesters.ID; StudentMarksModificationStatusID -> EdTransactionStatus.ID

## EdStudentsStatusModifications  (rows in demo: 0)
Screens: Students Status Modifications / تغيير حالة الطالب
Columns: ID int NOT NULL, CompanyID int, ModificationStatus varchar(50), ModificationCode varchar(50), ModificationDate date, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, StudentID int, OldStatus varchar(50), NewStatus varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)
Links: AcademicYearID -> EdAcademicYears.ID; SemesterID -> EdSemesters.ID; NewStatus -> EdStudentStatusModificationAction.ID; StudentID -> EdStudentsTable.ID; ModificationStatus -> EdTransactionStatus.ID

## EdStudentsStudyPlansStatusRpt  (rows in demo: 0, MasterTableFlag)
Screens: Students Study Plans Status Prerequisite / متطلبات حالة خطة الطالب الدراسية; Students Study Plans Status Prerequisite / متطلبات حالة خطة الطالب الدراسية; Degree Audit Prerequisite / متطلبات مراجعة درجات الطالب
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, CollegeID int, DepartmentID int, MajorID int, StudentID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), StudentFullNameEn nvarchar(500), StudentFullNameAr nvarchar(500), CreatedUser int, CreatedDate datetime

## EdStudentsStudyPlansStatusTemp  (rows in demo: 0)
Screens: Students Study Plans Status / حالة خطة الطالب
Columns: ID int NOT NULL, CompanyID int, RptID int, PlanID int, PlanDescriptionEn nvarchar(510), PlanDescriptionAr nvarchar(510), PlanTotalHours decimal(18,0), GroupID int, GroupDescriptionEn nvarchar(510), GroupDescriptionAr nvarchar(510), GroupTotalHours decimal(18,0), GroupRequiredHours decimal(18,0), CompletedHours decimal(18,6), TotalCompletedHours decimal(18,6), CourseID int, CourseCode varchar(50), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseHours int, CourseStatus varchar(50), PrerequisiteCourseCode varchar(-1), Indicator bit, CourseMark decimal(18,6), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), StudentID int, StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510)

## EdStudentsTable  (rows in demo: 0, MasterTableFlag)
Screens: Students / الطلاب
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), StudentStatusID varchar(50), StudentDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), StudentPostingProfileID int, AcademicYearID int, SemesterID int, MajorID int, PlanID int, PlanHours decimal(18,0), AdvisorID int, StudentGroupID varchar(50), AppliedStatusID varchar(50), StudentsTypeID varchar(50), StudentPhoto varbinary, GenderID int, DateOfBirth datetime, CountryOfBirth varchar(5), ReligionID int, NationallityID varchar(250), CountryOfCitizenship varchar(5), MotherFullNameEn varchar(255), MotherFullNameAr varchar(255), MotherIDCardNum varchar(255), PassPortNumber varchar(255), PassPortIssuedDate datetime, PassPortExpiryDate datetime, IDCardNum varchar(255), IDCardIssuedDate datetime, Telephone1 varchar(255), Telephone2 varchar(255), Address varchar(255), Email varchar(255), Ethnicity int, GraduatedFrom int, NameOfSchool varchar(255), AttemptsatGrade12 int, YearID int, Round int, StudyTypeID varchar(20), Grade10 decimal(18,0), Grade11 decimal(18,0), Grade12 decimal(18,0), AvgTotal decimal(18,0), KnowingAboutTypesID int, OtherMethod varchar(255), StdPaymentTermID int, StdReceiptMethodID int, StdGroupID int, ExpSemesterID varchar(50), ExpAcademicYearID varchar(50), CustID int, StudentUserID int, CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, ReferenceDocument varchar(255), ReferenceDate datetime, Note varchar(255), Notes varchar(255), FirstName varchar(255), SecondName varchar(255), ThirdName varchar(255), FamilyName varchar(255), FirstNameAr varchar(255), SecondNameAr varchar(255), ThirdNameAr varchar(255), FamilyNameAr varchar(255), ApplicantCode varchar(255), DepartmentID int, HighSchoolRate decimal(18,0), HighSchoolRateAfterException decimal(18,0), StudentStudyProgramID int, FieldID int, ApplicantID int, Fax varchar(255), POBox varchar(255), PostalCode varchar(255), CountryOfCertificate varchar(5), HighDiplomaAverage decimal(18,6), HighDiplomaYear varchar(255), HighDiplomaSpecialization varchar(255), HighDiplomaCountry varchar(255), HighDiplomaNameOfTheCollege varchar(255), PreviousUniversityCumulativeAverage decimal(18,6), PreviousUniversityEarnedHours decimal(18,6), PreviousUniversityCountry varchar(255), PreviousUniversityName varchar(255), PreviousUniversitySpecialization varchar(255), CheckMotherNationalityFirst bit, MotherNationallityID varchar(50), FamilyID int, PenalityTypeID int, MinDownPayment decimal(18,6)
Links: AcademicYearID -> EdAcademicYears.ID; AppliedStatusID -> EdAppliedStatus.ID; MajorID -> EdMajors.ID; SemesterID -> EdSemesters.ID; StudentGroupID -> EdStudentGroups.ID; StudentStatusID -> EdStudentsTableStatus.ID; StudentsTypeID -> EdStudentTypes.ID; PlanID -> EdStudyPlans.ID; AdvisorID -> HrEmpTable.ID; GenderID -> SysLookUpDetails.ID

## EdStudentsTableDiscounts  (rows in demo: 0)
Screens: Students Table Discounts / خصومات الطالب
Columns: ID int NOT NULL, CompanyID int, StudentID int, DiscountTypeID int, DescriptionEn varchar(255), DescriptionAr nvarchar(500), DiscountPercentage decimal(18,3), DiscountAmount decimal(18,6), Note varchar(500), CreatedUser int, CreatedDate datetime, Active bit

## EdStudentsTableStatus  (rows in demo: 14, SetupTableFlag)
Screens: Student Status / حالة الطالب
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, Color int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## EdStudentsTableTranscriptSummary  (rows in demo: 0)
Screens: Students Transcript Summary / ملخص كشف علامات الطالب
Columns: ID int NOT NULL, CompanyID int, AcademicYearID int, SemesterID int, StudentID int, MajorID int, CGPA decimal(18,4), SemesterGPA decimal(18,4), NumericalSemesterGPA decimal(18,6), NumericalCGPA decimal(18,6), TotalPassedHours int, TotalAttemptedHours int, SemesterRegisteredHours int, SemesterPassedHours int, TotalWithdrawalHours int, TotalSemesterhours int

## EdStudentsTests  (rows in demo: 0)
Screens: Students Tests / امتحانات الطلاب; Students Tests / امتحانات الطلاب
Columns: ID int NOT NULL, CompanyID int, ExamDate datetime, Test int, StudentID int, Score decimal(18,4), CreatedUser int, CraetedDate datetime, Note nvarchar(-1), ApplicantID int
Links: StudentID -> EdStudentsTable.ID; Test -> EdTestTypes.ID

## EdStudyAtAnotherInstituteRequest  (rows in demo: 0, MasterTableFlag)
Screens: Study At Another Institute Request / طلب الدراسة في معهد اخر
Columns: ID int NOT NULL, CompanyID int, RequestStatusID varchar(50), RequestDate date, DescriptionEn varchar(255), DescriptionAr varchar(255), StudentID int, MajorID int, DepartmentID int, StudentNumber varchar(255), CurrentAcademicYearID int, CurrentSemesterID int, CreditHoursEarnedAtUniversity int, CreditsHoursTransferredFromOtherInstitutions int, NameOfIinstitution nvarchar(510), CountryID varchar(55), OfficialWebsiteAddress varchar(255), AcademicYearID int, SemesterID int, CreatedUser int, CreatedDate datetime, Note varchar(255), PostedUser int, PostedDate datetime

## EdStudyAtAnotherInstituteRequestTrans  (rows in demo: 0)
Screens: Hour Equivalence Request Trans / Hour Equivalence Request Trans
Columns: ID int NOT NULL, CompanyID int, RequestID int, InstitutionCourseCode varchar(50), InstitutionCourseName varchar(250), EquivalentCourseID int, EquivalentCourseCode varchar(250), EquivalentCourseName varchar(250), ApproveFlag bit

## EdStudyPlans  (rows in demo: 0, MasterTableFlag)
Screens: Study Plans / الخطط الدراسية
Columns: ID int NOT NULL, CompanyID int, ActivationDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), MajorID int, HoursNo decimal(18,0), ActivePlan bit, CreatedUser int, CreatedDate datetime, Note varchar(255)
Links: MajorID -> EdMajors.ID

## EdStudyPlansRpt  (rows in demo: 0, MasterTableFlag)
Screens: Study Plans Prerequisite / متطابات الخطط الدراسية
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeID int, CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentID int, DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorID int, MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), StudentID int, StudentFullNameEn nvarchar(500), StudentFullNameAr nvarchar(500), ActivePlan bit

## EdStudyPlansStatus  (rows in demo: 3, SetupTableFlag)
Screens: Study Plan Status / حالة الخطة الدراسية
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1)

## EdStudyPlansTemp  (rows in demo: 0)
Screens: Study Plans / الخطة الدراسية
Columns: ID int NOT NULL, CompanyID int, RptID int, PlanID int, PlanDescriptionEn nvarchar(510), PlanDescriptionAr nvarchar(510), PlanTotalHours decimal(18,0), GroupID int, GroupDescriptionEn nvarchar(510), GroupDescriptionAr nvarchar(510), GroupTotalHours decimal(18,0), GroupRequiredHours decimal(18,0), CourseID int, CourseCode varchar(50), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), CourseHours int, PrerequisiteCourseCode varchar(-1), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510)
Links: RptID -> EdStudyPlansRpt.ID

## EdStudyTypes  (rows in demo: 2, SetupTableFlag)
Screens: Study Types / انواع دراسة الطالب
Columns: ID varchar(20) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Notes varchar(-1)

## EdTestTypes  (rows in demo: 4, SetupTableFlag)
Screens: Test Types / انواع الاختبارات
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)

## EdTransactionStatus  (rows in demo: 20, SetupTableFlag)
Screens: Transaction Status / حالة الحركة
Columns: ID varchar(50) NOT NULL, CompanyID int, Seq int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), Note nvarchar(-1), Color int

## EdTranscriptRpt  (rows in demo: 0, MasterTableFlag)
Screens: Transcript Prerequisite / متطلبات كشف العلامات; Transcript Prerequisite / متطلبات كشف العلامات; Transcript Prerequisite / متطلبات كشف العلامات
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), UniversityID int, CollegeID int, DepartmentID int, MajorID int, AcademicYearID int, SemesterID int, StudentID int, UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), StudentDescriptionEn nvarchar(500), StudentDescriptionAr nvarchar(500), IncludeEqualedCourses bit, CreatedUser int, CreatedDate datetime

## EdTranscriptSemestersCourses  (rows in demo: 0)
Screens: Transcript Semesters Courses / مواد كشف العلامات الفصلي
Columns: ID int NOT NULL, CompanyID int, TranscriptID int, CourseStatusID varchar(50), CourseID int, SemesterID int, Letter varchar(50), Grades decimal(18,4), GradePoints decimal(18,4), QualityPoints decimal(18,4), IgnoreCourse bit, MarkBeforeEqualization decimal(18,2), ReferenceRecordID int, ReferenceTableName nvarchar(510)
Links: CourseID -> EdCourses.ID; CourseStatusID -> EdCourseStatus.ID; Letter -> EdLetterGrades.ID; SemesterID -> EdSemesters.ID; TranscriptID -> EdTranscripts.ID

## EdTranscriptSummaryRpt  (rows in demo: 0)
Screens: Transcript Summary Prerequisite / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), AcademicYearID int, SemesterID int, StudentID int, MajorID int, DepartmentID int, CollegeID int, UniversityID int

## EdTranscriptSummaryTemp  (rows in demo: 0)
Screens: Transcript Summary / ملخص كشف العلامات
Columns: ID int NOT NULL, CompanyID int, AcademicYearID int, SemesterID int, StudentID int, MajorID int, CGPA decimal(18,4), SemesterGPA decimal(18,4), TotalPassedHours int, TotalAttemptedHours int, SemesterRegisteredcourses int, SemesterPassedCourses int, TotalWithdrawalCourses int, RptID int, TotalSemesterhours int, AcademicYear varchar(255)

## EdTranscriptTemp  (rows in demo: 0)
Screens: Transcript / كشف العلامات
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentNameEn nvarchar(510), StudentNameAr nvarchar(510), StudentCode varchar(50), AdvisorID int, AdvisorDescriptionEn nvarchar(510), AdvisorDescriptionAr nvarchar(510), Email varchar(255), CGPA decimal(18,4), CreditEarned decimal(18,1), CreditAttempted decimal(18,1), AcademicYearID int, AcademicYearDescritpionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescritpionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), SemesterCreditsAttemtped decimal(18,1), SemesterCreditsEarned decimal(18,1), SemesterGPA decimal(18,4), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), CourseID int, CourseCode varchar(50), CourseStatusID varchar(50), CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), IncludeEqualedCourses bit, Grade decimal(18,4), Credits decimal(18,0), GradePoints decimal(18,4), QualityPoints decimal(18,4)

## EdTranscripts  (rows in demo: 0)
Screens: Transcripts / كشوفات العلامات
Columns: ID int NOT NULL, CompanyID int, TranscriptStatusID varchar(50), TranscriptDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, StudentID int, MajorID int, CGPA decimal(18,4), SemesterGPA decimal(18,4), NumericalGPA decimal(18,6), NumericalCGPA decimal(18,6), CreditEarned decimal(18,0), CreditAttempted decimal(18,0), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note nvarchar(-1)

## EdTranscriptsStudents  (rows in demo: 0)
Screens: Transcripts Students / 
Columns: ID int NOT NULL, CompanyID int, DescriptionEn varchar(255), AcademicYearID int, SemesterID int, StudentID int, MajorID int, CGPA decimal(18,4), SemesterGPA decimal(18,4), CreditEarned decimal(18,0), CreditAttempted decimal(18,0), TranscriptID decimal(18,0)

## EdUniversities  (rows in demo: 0, MasterTableFlag)
Screens: Universities / الجامعات
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), CreatedUser int, CreatedDate datetime, Note nvarchar(-1)
Links: ID -> EdUniversities.ID

## EdUnregisteredStudentsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Unregistered Students Prerequisite / متطلبات الطلبة غير المسجلين
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, SemesterID int, UniversityID int, CollegeID int, DepartmentID int, MajorID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500)

## EdUnregisteredStudentsTemp  (rows in demo: 0)
Screens: Unregistered Students / الطلاب الغير مسجلين
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentNumber varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), MajoID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn varchar(255), AcademicYearDescriptionAr varchar(255), SemesterID int, SemesterDescriptionEn varchar(255), SemesterDescriptionAr varchar(255), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510)
Links: RptID -> EdUnregisteredStudentsRpt.ID

## EdWithdrawCourses  (rows in demo: 0)
Screens: Withdrawn Courses / المواد المسقطة; Withdrawn Courses / المواد المسقطة; Withdrawn Courses / المواد المسقطة
Columns: ID int NOT NULL, CompanyID int, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), WithdrawID int, CourseClassID int, CourseID int, CoursePrice decimal(18,4), ScholarshipDiscountPercentage decimal(18,6), ScholarshipDiscountAmount decimal(18,6), UniversityDiscountPercentage decimal(18,6), UniversityDiscountAmount decimal(18,6), DiscountTotal decimal(18,6), CoursePriceAfterDiscount decimal(18,4), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyAmount decimal(18,6), MainCurrencyAmountAfterWithdrawn decimal(18,6), AmountAfterWithdrawn decimal(18,6), DiscountTypeID int, ScholarshipTypeID int, WithdrawFlag bit, ReferenceRecordID int, ReferenceTableName varchar(255)
Links: CourseID -> EdCourses.ID; WithdrawID -> EdWithdraws.ID

## EdWithdrawalsRpt  (rows in demo: 0, MasterTableFlag)
Screens: Withdrawals Prerequisite / متطلبات حركات الاسقاط
Columns: ID int NOT NULL, CompanyID int, ReportDescription nvarchar(500), AcademicYearID int, SemesterID int, UniversityID int, CollegeID int, DepartmentID int, MajorID int, AcademicYearDescriptionEn nvarchar(500), AcademicYearDescriptionAr nvarchar(500), SemesterDescriptionEn nvarchar(500), SemesterDescriptionAr nvarchar(500), UniversityDescriptionEn nvarchar(500), UniversityDescriptionAr nvarchar(500), CollegeDescriptionEn nvarchar(500), CollegeDescriptionAr nvarchar(500), DepartmentDescriptionEn nvarchar(500), DepartmentDescriptionAr nvarchar(500), MajorDescriptionEn nvarchar(500), MajorDescriptionAr nvarchar(500), StudentID int, StudentFullNameEn nvarchar(500), StudentFullNameAr nvarchar(500)

## EdWithdrawalsTemp  (rows in demo: 0)
Screens: Withdrawals / المنسحبيين
Columns: ID int NOT NULL, CompanyID int, RptID int, StudentID int, StudentNumber varchar(50), StudentDescriptionEn nvarchar(510), StudentDescriptionAr nvarchar(510), MajorID int, MajorDescriptionEn nvarchar(510), MajorDescriptionAr nvarchar(510), DepartmentID int, DepartmentDescriptionEn nvarchar(510), DepartmentDescriptionAr nvarchar(510), UniversityID int, UniversityDescriptionEn nvarchar(510), UniversityDescriptionAr nvarchar(510), CollegeID int, CollegeDescriptionEn nvarchar(510), CollegeDescriptionAr nvarchar(510), AcademicYearID int, AcademicYearDescriptionEn nvarchar(510), AcademicYearDescriptionAr nvarchar(510), SemesterID int, SemesterDescriptionEn nvarchar(510), SemesterDescriptionAr nvarchar(510), CourseID int, CourseDescriptionEn nvarchar(510), CourseDescriptionAr nvarchar(510), WithdrawDate date
Links: RptID -> EdWithdrawalsRpt.ID

## EdWithdraws  (rows in demo: 0)
Screens: Students - Withdrawal / حركات الاسقاط; Withdrawls / الاسقاطات; Students - Withdrawal / حركات الاسقاط
Columns: ID int NOT NULL, CompanyID int, Code varchar(50), TransactionStatusID varchar(50), WithdrawnDate datetime, DescriptionEn nvarchar(510), DescriptionAr nvarchar(500), AcademicYearID int, SemesterID int, RevenueTypeID int, StudentID int, StudentCode varchar(255), StudentUserID int, ScholarshipTypeID int, TotalAmountAfterWithdrawn decimal(18,6), LedgerVoucherID varchar(50), CreatedUser int, CreatedDate datetime, PostedUser int, PostedDate datetime, Note varchar(-1), ReferenceDocument varchar(255), CurrencyID varchar(4), MainCurrencyID varchar(4), ExchangeRate decimal(18,6), MainCurrencyTotalAmountAfterWithdrawn decimal(18,6)
Links: AcademicYearID -> EdAcademicYears.ID; RevenueTypeID -> EdRevenueTypes.ID; SemesterID -> EdSemesters.ID; StudentID -> EdStudentsTable.ID; TransactionStatusID -> EdTransactionStatus.ID

## Procedures
EdAbsenceTable_Clear
EdAbsenceTable_Create
EdAbsenceTable_Fetch
EdAbsenceTable_FinalApprove
EdAbsenceTable_Validate
EdAbsencesTable_Delete
EdAcademicYears_Create
EdAcademicYears_Delete
EdActivityReportRpt_Create
EdAddDropCourses_Create
EdAddDrop_Create
EdAddDrop_Delete
EdAddDrop_FinalApprove
EdAddDrop_FinalApprove_Backup
EdAddDrop_FirstApprove
EdAddDrop_Reject
EdAddDrop_Return
EdAddDrop_ReturnBeginStep
EdAddDrop_ReturnLastStep
EdAddDrop_Validate
EdAnnouncements_Create
EdAnnouncements_FinalApprove
EdAnnouncements_Reject
EdCalendarActions_Create
EdClassMarksRpt_Create
EdClassesCancellation_Clear
EdClassesCancellation_Create
EdClassesCancellation_Fetch
EdClassesCancellation_FinalApprove
EdClassesCancellation_Reject
EdClassroomTimeTableRpt_Create
EdClassroomsAvailabilityRpt_Create
EdClassrooms_Create
EdColleges_Create
EdComplaints_Create
EdComplaints_FinalApprove
EdComplaints_Reject
EdCourseGroupTypes_Create
EdCoursesClasses_Create
EdCourses_CheckPrerequisite
EdCourses_CheckPrerequisite_Backup
EdCourses_Create
EdDegreeAuditRptPrintOut_Create
EdDegreeAuditRpt_Create
EdDepartments_Create
EdDiscountsRecalculationTransDetails_Create
EdDiscountsRecalculation_Clear
EdDiscountsRecalculation_Create
EdDiscountsRecalculation_Fetch
EdDiscountsRecalculation_FinalApprove
EdDiscountsRecalculation_FirstApprove
EdDiscountsRecalculation_Reject
EdELIClassesRpt_Create
EdELIStudentsDetailsRpt_Create
EdELIStudentsListRpt_Create
EdExamsScheduleRpt_Create
EdExamsScheduling_Clear
EdExamsScheduling_Create
EdExamsScheduling_Fetch
EdExamsScheduling_FinalApprove
EdExpectedGraduatesRpt_Create
EdFamilies_Approve
EdFamilies_Create
EdFamilies_Delete
EdFamilies_Open
EdForecastingDetailsRpt_Create
EdForecastingRpt_Create
EdFoundationExamsMarkModifications_Create
EdFoundationExamsMarkModifications_Delete
EdFoundationExamsMarkModifications_FinalApprove
EdFoundationExamsMarkModifications_FirstApprove
EdFoundationExamsMarkModifications_Reject
EdFoundationExamsMarkModifications_ReturnBeginStep
EdFoundationExamsMarkModifications_ReturnLastStep
EdFoundationExamsMarkModifications_Validate
EdFoundationExams_Create
EdFoundationExams_Delete
EdFoundationExams_FinalApprove
EdFoundationExams_FinalApprove_OLD
EdFoundationExams_Reject
EdFoundationExams_Return
EdFoundationExams_ReturnBeginStep
EdFoundationExams_ReturnLastStep
EdFoundationExams_Validate
EdFoundationPrograms_Activate
EdFoundationPrograms_Create
EdFoundationPrograms_Deactivate
EdFoundationPrograms_Delete
EdFoundationPrograms_FinalApprove
EdFoundationPrograms_Open
EdFoundationPrograms_Reject
EdFoundationPrograms_Validate
EdGradeScales_Create
EdGraduatesRpt_Create
EdGraduationTransaction_Create
EdGraduation_Clear
EdGraduation_Create
EdGraduation_FetchPrices
EdGraduation_FinalApprove
EdGraduation_FirstApprove
EdHourEquivalence_Clear
EdHourEquivalence_Create
EdHourEquivalence_Delete
EdHourEquivalence_Fetch
EdHourEquivalence_FinalApprove
EdHourEquivalence_FinalApprove_Backup
EdHourEquivalence_Reject
EdHourEquivalence_ReturnBeginStep
EdHourEquivalence_ReturnLastStep
EdHourPriceDetails_Create
EdIncompleteCompletion_Create
EdIncompleteCompletion_Delete
EdIncompleteCompletion_FinalApprove
EdIncompleteCompletion_Reject
EdIncompleteCompletion_ReturnBeginStep
EdIncompleteCompletion_ReturnLastStep
EdIncompletes_Create
EdIncompletes_Delete
EdIncompletes_FinalApprove
EdIncompletes_ReturnBeginStep
EdIncompletes_ReturnLastStep
EdIncomplets_Reject
EdInstructorTimeTableRpt_Create
EdInstructorWorkLoadRpt_Create
EdLateRegistrationsRpt_Create
EdLevelExamEquivalence_Create
EdLevelExamEquivalence_FinalApprove
EdLevelExamResults_Clear
EdLevelExamResults_Create
EdLevelExamResults_FinalApprove
EdMajorTranscriptRpt_Create
EdMajors_Create
EdMinors_Create
EdNRegisteredStudentsRpt_Create
EdPenaltiesandFinesTransaction_Create
EdPenaltiesandFines_Create
EdPenaltiesandFines_FinalApprove
EdPenaltiesandFines_FirstApprove
EdPostponement_Create
EdPostponement_FinalApprove
EdPostponement_Validate
EdProgramCourseClasses_Create
EdProgramCourseClasses_Delete
EdProgramLevels_Create
EdProgramPlacementExamTrans_Create
EdProgramsPlacementExams_Create
EdProgramsPlacementExams_Delete
EdProgramsPlacementExams_FinalApprove
EdProgramsPlacementExams_FirstApprove
EdProgramsPlacementExams_Reject
EdProgramsPlacementExams_ReturnBeginStep
EdProgramsPlacementExams_ReturnLastStep
EdProgramsPlacementExams_Validate
EdProgramsRefund_Create
EdProgramsRefund_Delete
EdProgramsRefund_FinalApprove
EdProgramsRefund_Reject
EdProgramsRefund_ReturnBeginStep
EdProgramsRefund_ReturnLastStep
EdProgramsRefund_Validate
EdProgramsRegisteredStudents_Create
EdProgramsRegistration_Create
EdProgramsRegistration_Delete
EdProgramsRegistration_FinalApprove
EdProgramsRegistration_FirstApprove
EdProgramsRegistration_Reject
EdProgramsRegistration_Return
EdProgramsRegistration_ReturnBeginStep
EdProgramsRegistration_ReturnLastStep
EdProgramsRegistration_Validate
EdRegisteredCourses_CheckPrerequisite
EdRegisteredCourses_Create
EdRegisteredStudentsMarksNew_Create
EdRegisteredStudents_Create
EdRegistrationExceptionCourses_Create
EdRegistrationExceptions_Create
EdRegistrationExceptions_FinalApprove
EdRegistrationExceptions_FirstApprove
EdRegistrationExceptions_Reject
EdRegistrationExceptions_Validate
EdRegistrationsTrans_Create
EdRegistrations_CalculateDiscounts
EdRegistrations_CalculateDiscounts_Backup
EdRegistrations_Create
EdRegistrations_Delete
EdRegistrations_FinalApprove
EdRegistrations_FinalApprove_Backup
EdRegistrations_FirstApprove
EdRegistrations_GetCoursePrice
EdRegistrations_GetCoursePrice_Backup
EdRegistrations_Reject
EdRegistrations_Return
EdRegistrations_ReturnBeginStep
EdRegistrations_ReturnLastStep
EdRegistrations_Validate
EdScholarshipsRpt_Create
EdScholarshipsSponsorshipsRpt_Create
EdScholarships_Create
EdScholarships_Delete
EdScholarships_FinalApprove
EdScholarships_Reject
EdScholarships_Return
EdScholarships_ReturnBeginStep
EdScholarships_ReturnLastStep
EdSemesterCalendar_Create
EdSemesterCalenderRpt_Create
EdSemesters_Create
EdSetup_Delete
EdSponsorshipsRpt_Create
EdStudentDiscountTypes_Create
EdStudentInformationModifications_Create
EdStudentInformationModifications_Delete
EdStudentInformationModifications_FinalApprove
EdStudentInformationModifications_FirstApprove
EdStudentInformationModifications_Reject
EdStudentInformationModifications_ReturnBeginStep
EdStudentInformationModifications_ReturnLastStep
EdStudentInformationModifications_Validate
EdStudentInformationRpt_Create
EdStudentInformationRpt_Create_OLD
EdStudentLogs_Create
EdStudentStatementRpt_Create
EdStudentStudyInformationModification_Create
EdStudentStudyInformationModification_Delete
EdStudentStudyInformationModification_FinalApprove
EdStudentStudyInformationModification_Reject
EdStudentStudyInformationModification_ReturnBeginStep
EdStudentStudyInformationModification_ReturnLastStep
EdStudentTimeTablePrintOutRpt_Create
EdStudentTimeTableRpt_Create
EdStudentsAbsencePercentageRpt_Create
EdStudentsAdmissionTrans_Create
EdStudentsAdmission_Clear
EdStudentsAdmission_Create
EdStudentsAdmission_FetchLevelExams
EdStudentsAdmission_FetchPrices
EdStudentsAdmission_FirstApprove
EdStudentsAdmissions_FinalApprove
EdStudentsApplicants_Create
EdStudentsApplicants_CreateStudent
EdStudentsApplicants_FinalApprove
EdStudentsApplicants_FirstApprove
EdStudentsApplicants_Reject
EdStudentsApplicants_Validate
EdStudentsClearance_Create
EdStudentsClearance_FinalApprove
EdStudentsClearance_UserDeactivation
EdStudentsContactsInformationRpt_Create
EdStudentsDeactivation_Clear
EdStudentsDeactivation_Create
EdStudentsDeactivation_Delete
EdStudentsDeactivation_Fetch
EdStudentsDeactivation_FinalApprove
EdStudentsDeactivation_FirstApprove
EdStudentsDeactivation_Reject
EdStudentsDeactivation_ReturnBeginStep
EdStudentsDeactivation_ReturnLastStep
EdStudentsDeactivation_SelectAll
EdStudentsDeactivation_Validate
EdStudentsGPAsRpt_Create
EdStudentsGradeAppealsTrans_Create
EdStudentsGradeAppeals_Create
EdStudentsGradeAppeals_FinalApprove
EdStudentsLevelExams_Create
EdStudentsListRpt_Create
EdStudentsMajorModification_Clear
EdStudentsMajorModification_Create
EdStudentsMajorModification_Delete
EdStudentsMajorModification_FinalApprove
EdStudentsMajorModification_Reject
EdStudentsMarksModifications_Create
EdStudentsMarksModifications_Delete
EdStudentsMarksModifications_FinalApprove
EdStudentsMarksModifications_FirstApprove
EdStudentsMarksModifications_Reject
EdStudentsMarksModifications_Return
EdStudentsMarksModifications_ReturnBeginStep
EdStudentsMarksModifications_ReturnLastStep
EdStudentsMarksModifications_Validate
EdStudentsMarks_Clear
EdStudentsMarks_Create
EdStudentsMarks_Delete
EdStudentsMarks_Fetch
EdStudentsMarks_FinalApprove
EdStudentsMarks_Reject
EdStudentsMarks_Return
EdStudentsMarks_ReturnBeginStep
EdStudentsMarks_ReturnLastStep
EdStudentsStatusModifications_Create
EdStudentsStatusModifications_Delete
EdStudentsStatusModifications_FinalApprove
EdStudentsStatusModifications_Reject
EdStudentsStudyPlansStatusRptPrintOut_Create
EdStudentsStudyPlansStatusRpt_Create
EdStudentsTable_Approve
EdStudentsTable_ApproveAll
EdStudentsTable_Create
EdStudentsTable_CreateUser
EdStudentsTable_Create_OLD
EdStudentsTable_Delete
EdStudentsTable_FinalApprove
EdStudentsTable_FirstApprove
EdStudentsTable_Reject
EdStudentsTable_Return
EdStudentsTable_ReturnBeginStep
EdStudentsTable_ReturnLastStep
EdStudentsTable_Validate
EdStudyAtAnotherInstituteRequestTrans_Create
EdStudyAtAnotherInstituteRequest_Create
EdStudyAtAnotherInstituteRequest_FinalApprove
EdStudyAtAnotherInstituteRequest_FirstApprove
EdStudyPlanCourseGroups_Create
EdStudyPlansRpt_Create
EdStudyPlans_Create
EdTranscriptRptPrintout_Create
EdTranscriptRpt_Create
EdTranscriptRpt_Create_OLD
EdTranscriptSummaryRpt_Create
EdTranscripts_Calculate
EdTranscripts_Calculate_Backup
EdTranscripts_Calculate_BackupN
EdTranscripts_Clear
EdTranscripts_Create
EdTranscripts_Fetch
EdTranscripts_ReCalculate
EdUnregisteredStudentsRpt_Create
EdWithdrawCourses_Create
EdWithdrawalsRpt_Create
EdWithdrawals_Create
EdWithdrawals_Delete
EdWithdrawals_FinalApprove
EdWithdrawals_Reject
EdWithdrawals_Return
EdWithdrawals_ReturnBeginStep
EdWithdrawals_ReturnLastStep
Ed_CheckConflicts
Ed_CheckConflicts_Backup
Ed_CheckOverlapping
StudentLogs_Create
