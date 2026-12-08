-- SQL_STORED_PROCEDURE SchoolRegistration_Create
-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[SchoolRegistration_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN										-------------- DECLARE Students Registration -------------------
	DECLARE	@ApplicantCode							VARCHAR(50)			DECLARE	@StudentsRegistrationDate			DATE
	DECLARE	@ApplicantSeqID							INT					DECLARE	@StudentsRegistrationStatusID		VARCHAR(50)
	DECLARE @AcademicYearID							INT					DECLARE @SemesterID							INT	
	DECLARE @RegistrationDescriptionAr				NVARCHAR(255)		DECLARE @RegistrationDescriptionEn			NVARCHAR(255)
	DECLARE @SchoolID								INT					DECLARE	@DepartmentsID						INT
	DECLARE	@GradeID								INT					DECLARE @ClassID							INT
											------------------- DECLARE Students Table ----------------------
	DECLARE	@studentID								INT                 
											------------------- DECLARE Registration Trans ------------------
	DECLARE @RegistrationTransID					INT
	DECLARE	@ErrorMessage							VARCHAR(255)
	DECLARE @Count                                  INT 

											------------------- SELECT Students Registration -----------------
	SELECT	@ApplicantCode					= ApplicantCode				, 
			@StudentsRegistrationDate		= RegistrationDate			, 
			@AcademicYearID					= AcademicYearID			, 
			@SemesterID						= SemesterID				, 
			@StudentsRegistrationStatusID	= RegistrationStatusID		,
			@studentID						= StudentID					,
			@SchoolID						= SchoolID					,
			@DepartmentsID					= DepartmentID				,
			@GradeID						= GradeID					,
			@ClassID						= ClassID					,
			@ID								= ID						,
			@CompanyID						= CompanyID					,
			@UserID							= CreatedUser				,
			@RegistrationDescriptionEn      = DescriptionEn				,
			@RegistrationDescriptionAr      = DescriptionAr
		FROM SchoolRegistration
	WHERE ID = @ID

			---------------------- VALIDATION(1) : Check If The student already Registered At same Acadmic Year and Semester, And The Transaction is Approved ----------------

		SET @Count = 0
		SELECT	@Count	= COUNT(ID)
				FROM SchoolRegistration
		  WHERE AcademicYearID						= @AcademicYearID
		          AND SemesterID					= @SemesterID	
		          AND StudentID						= @StudentID  
		          AND @StudentsRegistrationStatusID	IN ('Approved', 'Posted')
		IF @Count > 0
		BEGIN
			IF @LanguageID = 1      
				SET @ErrorMessage = 'Sorry! The student already has been accepted At This Acadmisc Year'
			ELSE IF @LanguageID	= 2
				SET @ErrorMessage = 'عذراً ! تم قبول الطالب مسبقا في هذا الفصل الدراسي  '
			RAISERROR(@ErrorMessage, 18, 1)
			RETURN
		END

										-------------------------------------- GENERAT Sequences -------------------------------------------------
	IF @StudentsRegistrationStatusID = 'Created'
	BEGIN
		IF @ApplicantCode = '****' 
		BEGIN
			SELECT @ApplicantSeqID = ApplicantSeqID
				FROM SchoolParameter
			WHERE ID = 1

			IF @ApplicantSeqID IS NULL
			BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Sorry! Applicant Sequence Is Not Defined In School Parameters'
			ELSE 
			IF @LanguageID = 2
				SET @ErrorMessage = 'عذراً! تسلسل مقدم الطلب غير معرف فى متغيرات المدرسة' 
				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN
			END
			EXECUTE SysSequences_GenerateSequence			@ApplicantSeqID					, 
															@CompanyID						, @StudentsRegistrationDate				, 
															@ApplicantCode OUTPUT			, @ErrorMessage OUTPUT					, 1 
			IF(@ErrorMessage <> 'OK') 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END
			UPDATE SchoolRegistration
				SET ApplicantCode = @ApplicantCode
			WHERE ID = @ID
		END
	
										----------------------- Fetch The School Registration Fees For The Selected Student -------------------------
		EXECUTE SchoolRegistration_FetchPrices			@MenuID  , @ID  , @CompanyID  , @UserID  , @LanguageID 
	END
END 


-- SQL_STORED_PROCEDURE SchoolRegistration_FetchPrices
-- =============================================
-- Author:		<Marwa,Name>
-- Create date: <Create Date,,> 
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[SchoolRegistration_FetchPrices] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
								-------------- DECLARE Students Registration -------------------
	DECLARE	@ApplicantCode							VARCHAR(50)			DECLARE	@StudentsRegistrationDate			DATE
	DECLARE	@ApplicantSeqID							INT					DECLARE	@StudentsRegistrationStatusID		VARCHAR(50)
	DECLARE @AcademicYearID							INT					DECLARE @SemesterID							INT	
	DECLARE @RegistrationDescriptionAr				NVARCHAR(255)		DECLARE @RegistrationDescriptionEn			NVARCHAR(255)
	DECLARE @SchoolID								INT					DECLARE	@DepartmentsID						INT
	DECLARE	@GradeID								INT					DECLARE @ClassID							INT
								-------------- DECLARE Students Table -------------------
	DECLARE	@studentID								INT                 
								-------------- DECLARE Registration Trans -------------------
	DECLARE @RegistrationTransID					INT
	DECLARE	@ErrorMessage							VARCHAR(255)
	DECLARE @Count                                  INT 

								-------------- SELECT Students Admission -------------------
	SELECT	@ApplicantCode					= ApplicantCode				, 
			@StudentsRegistrationDate		= RegistrationDate			, 
			@AcademicYearID					= AcademicYearID			, 
			@SemesterID						= SemesterID				, 
			@StudentsRegistrationStatusID	= RegistrationStatusID		,
			@studentID						= StudentID					,
			@SchoolID						= SchoolID					,
			@DepartmentsID					= DepartmentID				,
			@GradeID						= GradeID					,
			@ClassID						= ClassID					,
			@ID								= ID						,
			@CompanyID						= CompanyID					,
			@UserID							= CreatedUser				,
			@RegistrationDescriptionEn      = DescriptionEn				,
			@RegistrationDescriptionAr      = DescriptionAr
		FROM SchoolRegistration
	WHERE ID = @ID
-------------------------DELETE Trans Data 
	DELETE FROM SchoolRegistrationTrans
		WHERE RegistrationID = @ID
------------------------- Insert Prices At Trans
	IF @StudentsRegistrationStatusID = 'Created'
	BEGIN
		INSERT INTO SchoolRegistrationTrans
			(	CompanyID		, RegistrationID	, RegistrationPricesID	, 
				DescriptionEn	, DescriptionAr		, 
				Amount			, CurrencyID
			)
		SELECT	@CompanyID		, @ID				, ID					,
				DescriptionEn	, DescriptionAr		, 
				Amount			, CurrencyID
			FROM SchoolRegistrationPrices 
		WHERE IsActive = 1
		  AND ISNULL(AcademicYearID		 , @AcademicYearID		)	= ISNULL(@AcademicYearID		, AcademicYearID		) 
		  AND ISNULL(SemesterID			 , @SemesterID			)	= ISNULL(@SemesterID			, SemesterID			) 
		  AND ISNULL(SchoolID			 , @SchoolID			)	= ISNULL(@SchoolID				, SchoolID				) 
		  AND ISNULL(DepartmentsID		 , @DepartmentsID		)	= ISNULL(@DepartmentsID			, DepartmentsID			) 
		  AND ISNULL(GradeID			 , @GradeID				)	= ISNULL(@GradeID				, GradeID				)
		  AND ISNULL(ClassID			 , @ClassID				)	= ISNULL(@ClassID				, ClassID				)

----------------------- UPDATE Status
		UPDATE SchoolRegistration
			SET RegistrationStatusID = 'Fetched'
		WHERE ID = @ID
	END
END 


-- SQL_STORED_PROCEDURE SchoolStudentFamily_Create
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SchoolStudentFamily_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
------------------------------Student Family Table
	DECLARE	@Code								VARCHAR(50)					DECLARE @FamilyStatusID						varchar(50)					
	DECLARE	@CustID								INT							DECLARE	@FamilyUserID						INT	
	DECLARE @CustGroup							INT							DECLARE @FamilyPostingProfile				INT
	DECLARE @FirstNameEn						varchar(255)				DECLARE @SecondNameEn						varchar(255)
	DECLARE @ThirdNameEn						varchar(255)				DECLARE @FamilyNameEn						varchar(255)
	DECLARE @FirstNameAr						varchar(255)				DECLARE @SecondNameAr						varchar(255)
	DECLARE @ThirdNameAr						varchar(255)				DECLARE @FamilyNameAr						varchar(255)
	DECLARE @DescriptionEn						varchar(255)				DECLARE @DescriptionAr						varchar(255)
	DECLARE @FamilyDate							DATE						DECLARE @FamilyPaymentTermID				INT
	DECLARE @FamilyReceiptMethodID				INT	
------------------------------ School Parameter
	DECLARE @StudentFamilySeq					INT
------------------------------
	DECLARE	@Count								INT								DECLARE @ErrorMessage				VARCHAR(255)
-------------------------------- Student Family Table
	SELECT  @Code					= Code								,
			@FamilyStatusID			= FamilyStatusID					,
			@FamilyUserID			= FamilyUserID						,
			@CustID					= CustID							,
			@CustGroup				= CustGroupID						,
			@FamilyPostingProfile	= FamilyPostingProfile				,
			@FirstNameEn			= FirstNameEn						,
			@SecondNameEn			= SecondNameEn						,
			@ThirdNameEn			= ThirdNameEn						,
			@FamilyNameEn			= FamilyNameEn						,
			@FirstNameAr			= FirstNameAr						,
			@SecondNameAr			= SecondNameAr						,
			@ThirdNameAr			= ThirdNameAr						,
			@FamilyNameAr			= FamilyNameAr						,
			@FamilyDate				= FamilyDate						,
			@FamilyReceiptMethodID	= FamilyReceiptMethodID				,
			@FamilyPaymentTermID	= FamilyPaymentTermID				,
			@DescriptionEn			= DescriptionEn						,
			@DescriptionAr			= DescriptionAr
		FROM SchoolStudentFamily
	WHERE ID = @ID
							--------------------------------------------------------------------------------------------------------------------

	IF @FamilyStatusID = 'Created'
	BEGIN
							------------------------------------------ GENERATE STUDENT CODE ----------------------------------------------------
		IF @Code = '****'
		BEGIN
			SELECT @StudentFamilySeq = StudentFamilySeq
				FROM SchoolParameter
			WHERE ID = 1

			IF ISNULL(@StudentFamilySeq, 0) = 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Sorry! Family ID Sequence Is Not Defined In School Parameters'
			
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'لطفاً! تسلسل رقم حركة الاقارب غير معرف فى شاشة متغيرات المدسة' 
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			EXECUTE SysSequences_GenerateSequence			@StudentFamilySeq			, 
															@CompanyID					, @FamilyDate		, 
															@Code OUTPUT				, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE SchoolStudentFamily
				SET Code = @Code
			WHERE ID = @ID
		END
							-------------------------------------- CREATE Customer -----------------------------------------------
		INSERT INTO CustTable 
			(	CompanyID					, CustGroupID				, Code					,
				DescriptionEn				, DescriptionAr				, ReceiptMethodID		,
				PaymentTermID			, CustPostingProfileID		, Address				,
				Tel							, Email						, AccountStatusID		,
				AllowInvoicesTransactions	, AllowReceiptsTransactions	,
				CreatedUser					, CreatedDate
			)
		SELECT	@CompanyID					, CustGroupID				, '****'				,
				DescriptionEn				, DescriptionAr				, FamilyReceiptMethodID	, 
				FamilyPaymentTermID			, FamilyPostingProfile		, Address				,
				Mobile						, NULL						, 'Created'				,
				1							, 1							,
				@UserID						, GETDATE()
			FROM SchoolStudentFamily
		WHERE ID = @ID
		
		SET @CustID = SCOPE_IDENTITY()
		
		EXECUTE CustTable_Create		NULL, @CustID	, @CompanyID , @UserID , @LanguageID

		EXECUTE CustTable_FinalApprove	NULL, @CustID	, @CompanyID , @UserID , @LanguageID
		
		UPDATE SchoolStudentFamily
			SET  CustID			= @CustID		
		WHERE ID = @ID
							-------------------------------------- Update Family status----------------------------------------------
		UPDATE SchoolStudentFamily
			SET FamilyStatusID = 'Active'
		WHERE ID = @ID
								
	END
END	


-- SQL_STORED_PROCEDURE SchoolStudentFamily_CreateUser

-- =============================================
-- Author:		<MARWA,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SchoolStudentFamily_CreateUser] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
------------------------------Student Family Table
	DECLARE	@Code								VARCHAR(50)					DECLARE @FamilyStatusID						varchar(50)					
	DECLARE	@CustID								INT							DECLARE	@FamilyUserID						INT	
	DECLARE @CustGroup							INT							DECLARE @FamilyPostingProfile				INT
	DECLARE @FirstNameEn						varchar(255)				DECLARE @SecondNameEn						varchar(255)
	DECLARE @ThirdNameEn						varchar(255)				DECLARE @FamilyNameEn						varchar(255)
	DECLARE @FirstNameAr						varchar(255)				DECLARE @SecondNameAr						varchar(255)
	DECLARE @ThirdNameAr						varchar(255)				DECLARE @FamilyNameAr						varchar(255)
	DECLARE @DescriptionEn						varchar(255)				DECLARE @DescriptionAr						varchar(255)
	DECLARE @FamilyDate							DATE						DECLARE @FamilyPaymentTermID				INT
	DECLARE @FamilyReceiptMethodID				INT							DECLARE	@Mobile								VARCHAR(255)				
	DECLARE @Email								VARCHAR(255)					
	DECLARE @Address							NVARCHAR(255)
------------------------------ School Parameter
	DECLARE @StudentFamilySeq					INT
------------------------------
	DECLARE	@Count								INT								DECLARE @ErrorMessage				VARCHAR(255)
	DECLARE @LastUserID							INT
-------------------------------- Student Family Table
	SELECT  @Code					= Code								,
			@FamilyStatusID			= FamilyStatusID					,
			@FamilyUserID			= FamilyUserID						,
			@CustID					= CustID							,
			@CustGroup				= CustGroupID						,
			@FamilyPostingProfile	= FamilyPostingProfile				,
			@FirstNameEn			= FirstNameEn						,
			@SecondNameEn			= SecondNameEn						,
			@ThirdNameEn			= ThirdNameEn						,
			@FamilyNameEn			= FamilyNameEn						,
			@FirstNameAr			= FirstNameAr						,
			@SecondNameAr			= SecondNameAr						,
			@ThirdNameAr			= ThirdNameAr						,
			@FamilyNameAr			= FamilyNameAr						,
			@FamilyDate				= FamilyDate						,
			@FamilyReceiptMethodID	= FamilyReceiptMethodID				,
			@FamilyPaymentTermID	= FamilyPaymentTermID				,
			@DescriptionEn			= DescriptionEn						,
			@DescriptionAr			= DescriptionAr						,
			@Address				= Address							,
			@Mobile					= Mobile							,
			@Email					= Email								
		FROM SchoolStudentFamily
	WHERE ID = @ID
					
	--------------------------------------------------- SELECT  The last User ID -------------------------------------------------------------
	SELECT	@LastUserID	= MAX(ID)
		FROM TrioUsers
	SET @LastUserID = @LastUserID + 1

	--------------------------------------------------- CREATE UsER For Student --------------------------------------------------------------
	IF @FamilyStatusID	= 'Active'  
	BEGIN
		IF @FamilyUserID IS NULL  
		BEGIN		

			EXECUTE SysUser_Create 	@LastUserID		, @Code				, @DescriptionEn	,
									'123'			, 'External'		, 1					, 
									1				, @CompanyID		, @LanguageID		, 
									@Mobile			, @Email			, @Address			,
									NULL			, @DescriptionEn

			UPDATE SchoolStudentFamily
				SET FamilyUserID	= @LastUserID
			WHERE ID = @ID
		END
	END
END



-- SQL_STORED_PROCEDURE SchoolStudentsTable_Create
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SchoolStudentsTable_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
------------------------------Student Table
	DECLARE	@StudentCode						VARCHAR(50)					DECLARE	@NationalID							VARCHAR(50)					
	DECLARE @StudentStatusID					varchar(50)					DECLARE	@CustID								INT
	DECLARE	@StudentUserID						INT							DECLARE @StudentDate						DATE
	DECLARE @CustGroup							INT							DECLARE @StudentPostingProfile				INT
	DECLARE @FirstNameEn						varchar(255)				DECLARE @SecondNameEn						varchar(255)
	DECLARE @ThirdNameEn						varchar(255)				DECLARE @FamilyNameEn						varchar(255)
	DECLARE @FirstNameAr						varchar(255)				DECLARE @SecondNameAr						varchar(255)
	DECLARE @ThirdNameAr						varchar(255)				DECLARE @FamilyNameAr						varchar(255)
----------------------------- School Parameter
	DECLARE @StudentSeqID					INT
------------------------------
	DECLARE	@Count							INT							DECLARE @ErrorMessage				VARCHAR(255)
	DECLARE @FamilyID						INT
-------------------------------- Students Table
	SELECT  @StudentCode			= Code								,
			@StudentStatusID		= StudentStatusID					,
			@StudentUserID			= StudentUserID						,
			@NationalID				= NationalID						,
			@CustID					= CustID							,
			@StudentDate			= StudentDate						,
			@FirstNameEn			= FirstNameEn						,
			@SecondNameEn			= SecondNameEn						,
			@ThirdNameEn			= ThirdNameEn						,
			@FamilyNameEn			= FamilyNameEn						,
			@FirstNameAr			= FirstNameAr						,
			@SecondNameAr			= SecondNameAr						,
			@ThirdNameAr			= ThirdNameAr						,
			@FamilyNameAr			= FamilyNameAr	
		FROM SchoolStudentsTable
	WHERE ID = @ID


							-------------------------------VALIDATION(1): SURE THAT National ID IS UNIQUE-----------------------------------
	SET @Count = 0
	SELECT @Count = COUNT(ID)
		FROM SchoolStudentsTable
	WHERE ID				<> @ID
	  AND NationalID		= @NationalID
	  AND @StudentStatusID	= 'Registered'

	IF @Count > 0
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry! National ID already registered to another Student' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لطفاً! رقم الهوية بالفعل مسجله لطالب اخر ' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
							--------------------------------------------------------------------------------------------------------------------
	IF @StudentStatusID = 'Created'
	BEGIN
							------------------------------------------ GENERATE STUDENT CODE ----------------------------------------------------
		IF @StudentCode = '****'
		BEGIN
			SELECT @StudentSeqID = StudentSeqID
				FROM SchoolParameter
			WHERE ID = 1

			IF ISNULL(@StudentSeqID, 0) = 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Sorry! Student ID Sequence Is Not Defined In School Parameters'
			
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'لطفاً! تسلسل رقم حركة الطالب غير معرف فى شاشة متغيرات المدسة' 
			
				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN
			END

			EXECUTE SysSequences_GenerateSequence			@StudentSeqID			, 
															@CompanyID			, @StudentDate		, 
															@StudentCode OUTPUT		, @ErrorMessage OUTPUT	, 1 
			IF(@ErrorMessage <> 'OK') 
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1 )
				RETURN
			END

			UPDATE SchoolStudentsTable
				SET Code = @StudentCode
			WHERE ID = @ID
		END
							-------------------------------------- Update Student status----------------------------------------------
		--UPDATE SchoolStudentsTable
		--	SET StudentStatusID = 'Approved'
		--WHERE ID = @ID
	END					
END	


-- SQL_STORED_PROCEDURE SchoolStudentsTable_CreateUser

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SchoolStudentsTable_CreateUser] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	------------------------------Student Table
	DECLARE	@StudentCode						VARCHAR(50)					DECLARE	@NationalID							VARCHAR(50)					
	DECLARE @StudentStatusID					varchar(50)					DECLARE	@CustID								INT
	DECLARE	@StudentUserID						INT							DECLARE @StudentDate						DATE
	DECLARE @CustGroup							INT							DECLARE @StudentPostingProfile				INT
	DECLARE @FirstNameEn						varchar(255)				DECLARE @SecondNameEn						varchar(255)
	DECLARE @ThirdNameEn						varchar(255)				DECLARE @FamilyNameEn						varchar(255)
	DECLARE @FirstNameAr						varchar(255)				DECLARE @SecondNameAr						varchar(255)
	DECLARE @ThirdNameAr						varchar(255)				DECLARE @FamilyNameAr						varchar(255)
	DECLARE	@Mobile								VARCHAR(255)				DECLARE @Email								VARCHAR(255)					
	DECLARE @Address							NVARCHAR(255)				DECLARE	@UserImage							VARBINARY(MAX)	
	DECLARE @FullNameEn							varchar(255)
----------------------------- School Parameter
	DECLARE @StudentSeqID					INT
------------------------------
	DECLARE	@Count							INT							DECLARE @ErrorMessage				VARCHAR(255)
	DECLARE @FamilyID						INT
------------------------------- Sys User Table
	DECLARE @LastUserID						INT
-------------------------------- Students Table
	SELECT  @StudentCode			= Code								,
			@StudentStatusID		= StudentStatusID					,
			@StudentUserID			= StudentUserID						,
			@NationalID				= NationalID						,
			@CustID					= CustID							,
			@StudentDate			= StudentDate						,
			@FirstNameEn			= FirstNameEn						,
			@SecondNameEn			= SecondNameEn						,
			@ThirdNameEn			= ThirdNameEn						,
			@FamilyNameEn			= FamilyNameEn						,
			@FirstNameAr			= FirstNameAr						,
			@SecondNameAr			= SecondNameAr						,
			@ThirdNameAr			= ThirdNameAr						,
			@FamilyNameAr			= FamilyNameAr						,
			@Address				= Address							,
			@Mobile					= Telephone1						,
			@Email					= Email								,
			@UserImage				= StudentPhoto						,
			@FullNameEn				= FullNameEn						
		FROM SchoolStudentsTable
	WHERE ID = @ID
	------------------------------------- VALIDATION(1) : Check The Student Registration Is Approved ----------------------------------------

	--------------------------------------------------- SELECT  The last User ID -------------------------------------------------------------
	SELECT	@LastUserID	= MAX(ID)
		FROM TrioUsers
	SET @LastUserID = @LastUserID + 1

					--------------------------------------------------- CREATE UsER For Student --------------------------------------------------------------
	IF @StudentStatusID	= 'Created'  
	BEGIN
		IF @StudentUserID IS NULL  
		BEGIN		

			EXECUTE SysUser_Create 	@LastUserID		, @StudentCode		, @FullNameEn	,
									'123'			, 'External'		, 1				, 
									1				, @CompanyID		, @LanguageID	, 
									@Mobile			, @Email			, @Address		,
									@UserImage		, @FullNameEn

			UPDATE SchoolStudentsTable
				SET StudentUserID	= @LastUserID
			WHERE ID = @ID
		END
	END
END



-- SQL_STORED_PROCEDURE SchoolStudentsTable_FinalApprove
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SchoolStudentsTable_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
------------------------------Student Table
	DECLARE	@StudentCode					VARCHAR(50)					DECLARE	@NationalID					VARCHAR(50)					
	DECLARE @StudentStatusID				varchar(50)					DECLARE	@CustID						INT
	DECLARE	@StudentUserID					INT							DECLARE @StudentDate				DATE
	DECLARE @CustGroup						INT							DECLARE @StudentPostingProfile		INT
------------------------------
	DECLARE	@Count							INT							DECLARE @ErrorMessage				VARCHAR(255)
		
-------------------------------- Students Table
	SELECT  @StudentCode			= Code								,
			@StudentStatusID		= StudentStatusID					,
			@StudentUserID			= StudentUserID						,
			@NationalID				= NationalID						,
			@CustID					= CustID							,
			--@CustGroup				= CustGroupID						,
			--@StudentPostingProfile	= StudentPostingProfileID			,
			@StudentDate			= StudentDate		
		FROM SchoolStudentsTable
	WHERE ID = @ID

	IF @StudentStatusID = 'Approved'
	BEGIN

						---------------------------Update Student status----------------------------
		UPDATE SchoolStudentsTable
			SET StudentStatusID = 'Registered'
		WHERE ID = @ID
	END
END


-- SQL_STORED_PROCEDURE SchoolTimeTable_Create
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SchoolTimeTable_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
------------------------------DECLARE SchoolTimeTable
	DECLARE	@AcademicYearID					INT							DECLARE	@SemesterID					INT					
	DECLARE @SchoolID						INT							DECLARE	@DepartmentsID				INT
	DECLARE	@GradeID						INT							DECLARE @ClassID					INT
	DECLARE @CourseID						INT							DECLARE @TeacherID					INT
	DECLARE @StartTime						DATETIME					DECLARE @EndTime					DATETIME
	DECLARE @LessonDate						DATETIME
	DECLARE @Sun							BIT							DECLARE @MON						BIT
	DECLARE @Tues							BIT							DECLARE @Wed						BIT
	DECLARE @Thu							BIT							DECLARE @Fri						BIT
	DECLARE @Sat							BIT							
-----------------------------------------------------
	DECLARE	@Count							INT							DECLARE @ErrorMessage				VARCHAR(255)
--------------------------------SELECT SchoolTimeTable
	SELECT  @AcademicYearID		= AcademicYearID	,											
			@SemesterID			= SemesterID		,
			@SchoolID			= SchoolID			,
			@DepartmentsID		= DepartmentsID		,
			@GradeID			= GradeID			,			
			@ClassID			= ClassID			,
			@CourseID			= CourseID			,							
			@TeacherID			= TeacherID			,
			@StartTime			= StartTime			,					
			@EndTime			= EndTime			,
			@Sun				= Sun				,
			@MON				= MON				,
			@Tues				= Tues				,
			@Wed				= Wed				,
			@Thu				= Thu				,
			@Sat				= Sat				,
			@Fri				= Fri				
		FROM SchoolTimeTable
	WHERE ID = @ID
						---------------------	VALIDATION (1) : Should Chose One Day At Least ------------------------
	IF	 ISNULL( @Sun ,0)	= 0				
	AND  ISNULL( @MON ,0)	= 0				
	AND  ISNULL( @Tues ,0)	= 0				
	AND  ISNULL( @Wed ,0)	= 0				
	AND  ISNULL( @Thu ,0)	= 0					
	AND  ISNULL( @Sat ,0)	= 0				
	AND  ISNULL( @Fri ,0)	= 0	
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Have Chose One Day At Least  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! يجب اختيار يوم واحد عالاقل' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END 
					---------------------	VALIDATION (2) : Should Chose Course Time (Start Time and End Time) ------------------------
	IF @StartTime IS Null AND @EndTime IS Null
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Have Chose Course Time  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! يجب اختيار وقت الحصة' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
	IF @StartTime IS Null AND @EndTime IS NOT Null
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Have Chose Start Time  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! يجب اختيار وقت بداية الحصة' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
	IF @StartTime IS NOT Null AND @EndTime IS Null
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Have Chose End Time  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! يجب اختيار وقت نهاية الحصة' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
					-------------------------	VALIDATION (3) :Check If End Time Befor Start Time ! -------------------------------
	IF CONVERT(TIME, @StartTime) > CONVERT(TIME, @EndTime) 
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry! Start time must be less than end time'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! وقت البداية يجب ان يكون اقل من وقت النهاية'
		RAISERROR(@ErrorMessage, 18, 1)
		RETURN
	END

					---------------------	VALIDATION (4) :Check If There Is Conflict Courses For Student ------------------------
															--NOT YET 
	--IF @Sun = 1
	--	BEGIN
	--		SET @Count = 0
	--		SELECT	@Count	= COUNT(ID)
	--			FROM SchoolTimeTable
	--				INNER JOIN EdRegistrations R
	--					ON RC.RegID = R.ID
	--				INNER JOIN EdCoursesClasses CC
	--					ON CC.ID	= RC.CourseClassID
	--		WHERE CONVERT(TIME, @StartTime)	< CONVERT(TIME, CC.EndTime)
	--	      AND CONVERT(TIME, @EndTime)	> CONVERT(TIME, CC.StartTime) 
	--	      AND RC.CourseStatusID			= 'Registered'
	--	      AND CC.Sun					= @Sun 
	--	      AND R.AcademicYearID			= @AcademicYearID
	--	      AND R.SemesterID				= @SemesterID
	--	      AND R.StudentID				= @StudentID

	--		IF @Count > 1
	--		BEGIN
				
	--			SET @ErrorMessage = '$EdOverlapping-0001$'  + @CourseDescriptionEn --'The Course - '  + @CourseDescriptionEn + ' overlaps with another course'
	--			RAISERROR(@ErrorMessage, 18, 1)
	--			RETURN

	--		END
	--	END

	--	IF @Mon = 1
	--	BEGIN

	--		SET @Count = 0

	--		SELECT	@Count	= COUNT(RC.ID)
	--			FROM EdRegisteredCourses RC
	--				INNER JOIN EdRegistrations R
	--					ON RC.RegID = R.ID
	--				INNER JOIN EdCoursesClasses CC
	--					ON CC.ID	= RC.CourseClassID
	--		WHERE CONVERT(TIME, @StartTime)	< CONVERT(TIME, CC.EndTime)
	--		  AND CONVERT(TIME, @EndTime)	> CONVERT(TIME, CC.StartTime) 
	--		  AND RC.CourseStatusID			= 'Registered'
	--		  AND CC.Mon					= @Mon	
	--		  AND R.AcademicYearID			= @AcademicYearID
	--		  AND R.SemesterID				= @SemesterID
	--		  AND R.StudentID				= @StudentID

	--		IF @Count > 1
	--		BEGIN

	--			SET @ErrorMessage = '$EdOverlapping-0001$'  + @CourseDescriptionEn --'The Course - '  + @CourseDescriptionEn + ' overlaps with another course'
	--			RAISERROR(@ErrorMessage, 18, 1)
	--			RETURN
	--		END

	--	END
	
	--	IF @Tues = 1
	--	BEGIN
		
	--		SET @Count = 0

	--		SELECT	@Count	= COUNT(RC.ID)
	--			FROM EdRegisteredCourses RC
	--				INNER JOIN EdRegistrations R
	--					ON RC.RegID = R.ID
	--				INNER JOIN EdCoursesClasses CC
	--					ON CC.ID	= RC.CourseClassID
	--		WHERE CONVERT(TIME, @StartTime)	< CONVERT(TIME, CC.EndTime)
	--		  AND CONVERT(TIME, @EndTime)	> CONVERT(TIME, CC.StartTime) 
	--		  AND RC.CourseStatusID			= 'Registered'
	--		  AND CC.Tues					= @Tues	
	--		  AND R.AcademicYearID			= @AcademicYearID
	--		  AND R.SemesterID				= @SemesterID
	--		  AND R.StudentID				= @StudentID

	--		IF @Count > 1
	--		BEGIN
				
	--			SET @ErrorMessage = '$EdOverlapping-0001$'  + @CourseDescriptionEn --'The Course - '  + @CourseDescriptionEn + ' overlaps with another course'
	--			RAISERROR(@ErrorMessage, 18, 1)
	--			RETURN
	--		END

	--	END

	--	IF @Wed = 1
	--	BEGIN
		
	--		SET @Count = 0

	--		SELECT	@Count	= COUNT(RC.ID)
	--			FROM EdRegisteredCourses RC
	--				INNER JOIN EdRegistrations R
	--					ON RC.RegID = R.ID
	--				INNER JOIN EdCoursesClasses CC
	--					ON CC.ID	= RC.CourseClassID
	--		WHERE CONVERT(TIME, @StartTime)	< CONVERT(TIME, CC.EndTime)
	--		  AND CONVERT(TIME, @EndTime)	> CONVERT(TIME, CC.StartTime) 
	--		  AND RC.CourseStatusID			= 'Registered'
	--		  AND CC.Wed					= @Wed	
	--		  AND R.AcademicYearID			= @AcademicYearID
	--		  AND R.SemesterID				= @SemesterID
	--		  AND R.StudentID				= @StudentID

	--		IF @Count > 1
	--		BEGIN
				
	--			SET @ErrorMessage = '$EdOverlapping-0001$'  + @CourseDescriptionEn --'The Course - '  + @CourseDescriptionEn + ' overlaps with another course'
	--			RAISERROR(@ErrorMessage, 18, 1)
	--			RETURN
	--		END
	--	END

	--	IF @Thu = 1
	--	BEGIN
		
	--		SET @Count = 0

	--		SELECT	@Count	= COUNT(RC.ID)
	--			FROM EdRegisteredCourses RC
	--				INNER JOIN EdRegistrations R
	--					ON RC.RegID = R.ID
	--				INNER JOIN EdCoursesClasses CC
	--					ON CC.ID	= RC.CourseClassID
	--		WHERE CONVERT(TIME, @StartTime)	< CONVERT(TIME, CC.EndTime)
	--		  AND CONVERT(TIME, @EndTime)	> CONVERT(TIME, CC.StartTime) 
	--		  AND RC.CourseStatusID			= 'Registered'
	--		  AND CC.Thu					= @Thu
	--		  AND R.AcademicYearID			= @AcademicYearID
	--		  AND R.SemesterID				= @SemesterID
	--		  AND R.StudentID				= @StudentID	

	--		IF @Count > 1
	--		BEGIN
				
	--			SET @ErrorMessage = '$EdOverlapping-0001$'  + @CourseDescriptionEn --'The Course - '  + @CourseDescriptionEn + ' overlaps with another course'
	--			RAISERROR(@ErrorMessage, 18, 1)
	--			RETURN
	--		END
	--	END

	--	IF @Fri = 1
	--	BEGIN
		
	--		SET @Count = 0

	--		SELECT	@Count	= COUNT(RC.ID)
	--			FROM EdRegisteredCourses RC
	--				INNER JOIN EdRegistrations R
	--					ON RC.RegID = R.ID
	--				INNER JOIN EdCoursesClasses CC
	--					ON CC.ID	= RC.CourseClassID
	--		WHERE CONVERT(TIME, @StartTime)	< CONVERT(TIME, CC.EndTime)
	--		  AND CONVERT(TIME, @EndTime)	> CONVERT(TIME, CC.StartTime) 
	--		  AND RC.CourseStatusID			= 'Registered'
	--		  AND CC.Fri					= @Fri	
	--		  AND R.AcademicYearID			= @AcademicYearID
	--		  AND R.SemesterID				= @SemesterID
	--		  AND R.StudentID				= @StudentID

	--		IF @Count > 1
	--		BEGIN
				
	--			SET @ErrorMessage = '$EdOverlapping-0001$'  + @CourseDescriptionEn --'The Course - '  + @CourseDescriptionEn + ' overlaps with another course'
	--			RAISERROR(@ErrorMessage, 18, 1)
	--			RETURN
	--		END

	--	END

	--	IF @Sat = 1
	--	BEGIN
		
	--		SET @Count = 0

	--		SELECT	@Count	= COUNT(RC.ID)
	--			FROM EdRegisteredCourses RC
	--				INNER JOIN EdRegistrations R
	--					ON RC.RegID = R.ID
	--				INNER JOIN EdCoursesClasses CC
	--					ON CC.ID	= RC.CourseClassID
	--		WHERE CONVERT(TIME, @StartTime)	< CONVERT(TIME, CC.EndTime)
	--		  AND CONVERT(TIME, @EndTime)	> CONVERT(TIME, CC.StartTime) 
	--		  AND RC.CourseStatusID			= 'Registered'
	--		  AND CC.Sat					= @Sat	
	--		  AND R.AcademicYearID			= @AcademicYearID
	--		  AND R.SemesterID				= @SemesterID
	--		  AND R.StudentID				= @StudentID

	--		IF @Count > 1
	--		BEGIN
				
	--			SET @ErrorMessage = '$EdOverlapping-0001$'  + @CourseDescriptionEn --'The Course - '  + @CourseDescriptionEn + ' overlaps with another course'
	--			RAISERROR(@ErrorMessage, 18, 1)
	--			RETURN
	--		END

	--	END
	--END

					---------------------	VALIDATION (5) :Check If There Is Conflict Courses For Teacher ------------------------

END 


-- SQL_STORED_PROCEDURE SchoolTimeTable_StartLessons
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SchoolTimeTable_StartLessons] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
------------------------------DECLARE SchoolTimeTable
	DECLARE	@AcademicYearID					INT							DECLARE	@SemesterID					INT					
	DECLARE @SchoolID						INT							DECLARE	@DepartmentsID				INT
	DECLARE	@GradeID						INT							DECLARE @ClassID					INT
	DECLARE @CourseID						INT							DECLARE @TeacherID					INT
	DECLARE @StartTime						DATETIME					DECLARE @EndTime					DATETIME
	DECLARE @LessonDate						DATETIME
	DECLARE @Sun							BIT							DECLARE @MON						BIT
	DECLARE @Tues							BIT							DECLARE @Wed						BIT
	DECLARE @Thu							BIT							DECLARE @Fri						BIT
	DECLARE @Sat							BIT							
-----------------------------------------------------
	DECLARE	@Count							INT							DECLARE @ErrorMessage				VARCHAR(255)
--------------------------------SELECT SchoolTimeTable
	SELECT  @AcademicYearID		= AcademicYearID	,											
			@SemesterID			= SemesterID		,
			@SchoolID			= SchoolID			,
			@DepartmentsID		= DepartmentsID		,
			@GradeID			= GradeID			,			
			@ClassID			= ClassID			,
			@CourseID			= CourseID			,							
			@TeacherID			= TeacherID			,
			@StartTime			= StartTime			,					
			@EndTime			= EndTime			,
			@Sun				= Sun				,
			@MON				= MON				,
			@Tues				= Tues				,
			@Wed				= Wed				,
			@Thu				= Thu				,
			@Sat				= Sat				,
			@Fri				= Fri				
		FROM SchoolTimeTable
	WHERE ID = @ID
						---------------------	VALIDATION (1) : Should Chose One Day At Least ------------------------
	IF	 ISNULL( @Sun ,0)	= 0				
	AND  ISNULL( @MON ,0)	= 0				
	AND  ISNULL( @Tues ,0)	= 0				
	AND  ISNULL( @Wed ,0)	= 0				
	AND  ISNULL( @Thu ,0)	= 0					
	AND  ISNULL( @Sat ,0)	= 0				
	AND  ISNULL( @Fri ,0)	= 0	
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Have Chose One Day At Least  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! يجب اختيار يوم واحد عالاقل' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END 
					---------------------	VALIDATION (2) : Should Chose Course Time (Start Time and End Time) ------------------------
	IF @StartTime IS Null AND @EndTime IS Null
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Have Chose Course Time  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! يجب اختيار وقت الحصة' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
	IF @StartTime IS Null AND @EndTime IS NOT Null
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Have Chose Start Time  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! يجب اختيار وقت بداية الحصة' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
	IF @StartTime IS NOT Null AND @EndTime IS Null
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Have Chose End Time  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! يجب اختيار وقت نهاية الحصة' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END

					---------------------	VALIDATION (3) :Check If There Is Conflict Courses For Student ------------------------
	


					---------------------	VALIDATION (4) :Check If There Is Conflict Courses For Teacher ------------------------

END 

