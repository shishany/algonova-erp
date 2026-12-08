-- SQL_STORED_PROCEDURE API_ActivateBranch


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_ActivateBranch] 
	 @CompanyID				INT				, @LanguageID	INT				, @AdminUserID	 INT			, @BranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ############### CHECK  Account VALIDATION  #############
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
---- VALIDATION(3): CHECK THE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM AccountUsers 
	WHERE AccountID = @AccountID
	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
			IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Number of User Is Full, Please Contact The support system'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'عدد المستخدمين قد اكتمل، يرجى الاتصال بفريق الدعم'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END

---#####  DEACTIVATE BRANCHE ######
	UPDATE AccountBranches
		SET StatusID = 'Active'
	WHERE AccountID = @AccountID 
	AND ID = @BranchID

---#####  DEACTIVATE USRER BRANCHE ######
	UPDATE AccountBranchUsers
		SET StatusID = 'Active'
	WHERE AccountID = @AccountID 
	AND BranchID = @BranchID

END



-- SQL_STORED_PROCEDURE API_ActivateUser


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_ActivateUser] 
	 @CompanyID				INT				, @LanguageID	INT				, @AdminUserID	 INT			, @UserID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### (2) Account  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	----CHECKTHE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM AccountUsers 
	WHERE AccountID = @AccountID
	AND StatusID = 'Active'

	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
		SET @ErrorMassege	= 'Number of User Is Full, Please Contact The support system'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

---#####  ACTIVATE BRANCHE ######
	UPDATE AccountUsers
		SET StatusID = 'Active'
	WHERE AccountID = @AccountID 
	AND ID = @UserID

END



-- SQL_STORED_PROCEDURE API_ActivateUserBranch


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_ActivateUserBranch] 
	 @CompanyID				INT				, @LanguageID	INT				, @UserID	 INT			, @UserBranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID			= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @UserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END

---#####  DELETE Users BRANCHE ######
	UPDATE AccountBranchUsers
		SET StatusID = 'Active'
	WHERE ID = @UserBranchID
END



-- SQL_STORED_PROCEDURE API_AddBranch


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================	
CREATE PROCEDURE[dbo].[API_AddBranch] 
	 @CompanyID				INT				, @LanguageID	INT				, @AdminUserID	 INT			, @BrancheName		VARCHAR(50), 
	 @Latitude				DECIMAL(18,6)	, @Longitude	DECIMAL(18,6)	, @zoom			 DECIMAL(18,6)	, @Barcode			varchar(255), 
	 @Tel					varchar(30)		, @Mobile		varchar(40)		, @TimeZone		 varchar(50)	, @MainBranch		BIT			,
	 @CountryID				varchar(5)		, @CityID		INT				, @CalendarID	 INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewBranchID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'

---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### CHECK IF USER VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE 
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE 
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END


------ ADD BRANCHE
	INSERT INTO AccountBranches
	(CompanyID				, AccountID				, DescriptionEn		, DescriptionAr		, StatusID	, Tel					, MainBranch	,
	 Mobile					, CountryID				, CityID			, Address			, MapUrl	, Barcode				, TimeZone		,
	 CalendarID				)
	 VALUES
	(@CompanyID				, @AccountID			, @BrancheName		, @BrancheName		, 'Active'	, ISNULL(@Tel,'')		, ISNULL(@MainBranch,0),
	 ISNULL(@Mobile , '')	, ISNULL(@CountryID,'')	, ISNULL(@CityID,0)	, NULL				, @MapUrl	, ISNULL(@Barcode ,'')	, ISNULL(@TimeZone , ''),
	 @CalendarID			)

	SET @NewBranchID = SCOPE_IDENTITY ()
	
	UPDATE AccountBranches
		SET Barcode = @NewBranchID
	WHERE ID = @NewBranchID

----- IF THE BRANCH IS A MAIN BRANCH
	IF ISNULL(@MainBranch,0) > 0 
	BEGIN 
		INSERT INTO AccountBranchUsers
		(CompanyID, AccountID, BranchID, UserID, StatusID )
		SELECT 
		@CompanyID , @AccountID , @NewBranchID , ID , 'Active'
			FROM AccountUsers
		WHERE AccountID = @AccountID
		AND StatusID = 'Active'
	END
-------------------------------------	
	SELECT @NewBranchID
	RETURN
END



-- SQL_STORED_PROCEDURE API_AddCalendar


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================CompanyID, LanguageID , AdminUserID , CalendarDescription
CREATE PROCEDURE[dbo].[API_AddCalendar] 
	 @CompanyID		INT			, @LanguageID	INT			, @AdminUserID		INT	, @CalendarDescription		VARCHAR(200)	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


--- ######### Account Validation  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	
--- ######## Edit The Calendr Info ########### 
	
	INSERT INTO AccountUserCalendars
	( CompanyID	, DescriptionEn			, DescriptionAr			, AccountID)
	VALUES 
	( 1			, @CalendarDescription	, @CalendarDescription	, @AccountID)

END

  



-- SQL_STORED_PROCEDURE API_AddCalendarTrans


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_AddCalendarTrans] 
	 @CompanyID		INT			, @LanguageID	INT			, @AdminUserID		INT	, @CalendarID		INT , @CalendarTransTypeID	INT,
	 @StartTime		DATETIME	, @EndTime		DATETIME	, @Saturday			BIT	, @Sunday			BIT	, @Monday				BIT, 
	 @Tuesday		BIT			, @Wednesday	BIT			, @Thursday			BIT	, @Friday			BIT 
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


--- ######### Account Validation  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	
--- ######## Edit The Calendr Info ########### 
	
	INSERT INTO AccountUserCalendarTrans
	(CompanyID		, CalendarID		, CalendarTransTypeID	, StartTime		, EndTime	, Saturday		, 
	Sunday			, Monday			, Tuesday				, Wednesday		, Thursday	, Friday		)
	VALUES 
	( @CompanyID	, @CalendarID		, @CalendarTransTypeID	, @StartTime	, @EndTime	, @Saturday		, 
	  @Sunday		, @Monday			, @Tuesday				, @Wednesday	, @Thursday	, @Friday		)

END

  



-- SQL_STORED_PROCEDURE API_AddCalendarTransType


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_AddCalendarTransType] 
	 @CompanyID		INT			, @LanguageID	INT			, @AdminUserID		INT	, @CalendarTransTypeID	INT ,
	 @ToDate		DATETIME	, @FromDate		DATETIME	, @BreakFlag		BIT	, @TypeDescription		VARCHAR(200)	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


--- ######### Account Validation  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	
--- ######## Edit The Calendr Info ########### 
	
	INSERT INTO AccountUserCalendarTransTypes
	( CompanyID	, DescriptionEn		, DescriptionAr		, FromDate		, ToDate		, BreakFlag		, AccountID)
	VALUES 
	( 1			, @TypeDescription	, @TypeDescription	, @FromDate		, @ToDate		, @BreakFlag	, @AccountID)

END

  



-- SQL_STORED_PROCEDURE API_AddCustomer


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_AddCustomer] 
	 @CompanyID				INT				, @LanguageID	INT				, @UserID		 INT			,
	 @CustomerName			nvarchar(250)	, @Mobile		varchar(50)		, @Tel			 varchar(50)	, 
	 @Email					varchar(250)	, @Latitude		DECIMAL(18,6)	, @Longitude	 DECIMAL(18,6)	, @zoom			 DECIMAL(18,6)	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)
	DECLARE @AllowAddCustomer			BIT
	DECLARE @ErrorMessage				VARCHAR(MAX)
	DECLARE @CustomerCount				INT

	SET @Date = GETDATE()
	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'


---FETCH User Data
	SELECT @AccountID			= AccountID ,
		   @AllowAddCustomer	= AllowAddCustomers  
		FROM AccountUsers 
	WHERE ID = @UserID


--- IF Customer Already Exist 
	SELECT @CustomerCount=  COUNT(ID) 
		FROM AccountCustomers
	WHERE AccountID = @AccountID
		AND Mobile	= @Mobile
		AND Email	= @Email

---INSERT NEW CUSTOMER
	IF ISNULL(@AllowAddCustomer , 0 ) = 1
	BEGIN
		INSERT INTO AccountCustomers 
		( CompanyID, AccountID, DescriptionEn	, DescriptionAr	, StatusID, Tel	, Mobile	, Email, MapUrl, CreatedUserID)
		VALUES 
		(@CompanyID , @AccountID, @CustomerName	, @CustomerName	, 'Active', @Tel , @Mobile	, @Email , @MapUrl , @UserID) 
	END
	ELSE 
	BEGIN 
		SET @ErrorMessage = 'You Can not Add Customer '
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE API_AddNotification


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================	
CREATE PROCEDURE[dbo].[API_AddNotification] 
	 @CompanyID				INT			, @LanguageID	INT				, @AdminUserID		INT				, 
	 @Subject				VARCHAR(200), @Details		VARCHAR(MAX)	, @AssignedUsers	VARCHAR(200)	, @AssignedBranches VARCHAR(200)
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @NotifiationID				INT

---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### CHECK IF USER VALIDATION  ##########
	------VALIDATION(1): CHECK IF USER ACTIVE ------ 
	IF @UserStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your User is Not Active, Please contact Your  Manager'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	------ VALIDATION(2): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	------ VALIDATION(3):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END

------ CREATE NOTTIFICATION
	INSERT INTO AccountNottifications
	( CompanyID, AccountID, NottificationStatusID, DescriptionEn, DescriptionAr, AssignedToUsers, AssignedToBranch, Note, CreatedUser, CreatedDate )
	VALUES
	( @CompanyID, @AccountID, 'Created', @Subject, @Subject, @AssignedUsers, @AssignedBranches, @Details, @AdminUserID, GETDATE() )

	SET @NotifiationID = SCOPE_IDENTITY () 

	EXECUTE AccountNottification_FinalApprove NULL , @NotifiationID , @CompanyID , @AdminUserID , @LanguageID



END



-- SQL_STORED_PROCEDURE API_AddToCart

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_AddToCart]	 @CompanyID INT, @LanguageID	INT, @UserID INT, @OrderID	INT, @ProductID INT, @Qty INT
AS
BEGIN
	DECLARE @Count								INT							DECLARE @CurrencyID							varchar(4)
	DECLARE @CountProduct						INT							DECLARE @CustID								INT
	DECLARE @InvoiceID							INT							DECLARE @SalesOrderID				INT
	DECLARE @ProductCost						DECIMAL(18,6)				DECLARE @PromotedSalesPrice					DECIMAL(18,6)
	DECLARE @SalesPrice							DECIMAL(18,6)				DECLARE @CustomerNameEn						VARCHAR(250)
	DECLARE @CustomerNameAr						VARCHAR(250)				DECLARE @MainCurrencyID						VARCHAR(250)
	DECLARE @Date								DATETIME					DECLARE @Code								VARCHAR(50)
	DECLARE @CustGroupID						INT							DECLARE @CountVisitedProduct				INT
	DECLARE @DiscountPerUnit					DECIMAL(18,6)
	DECLARE @CashDiscount						DECIMAL(18,6)				DECLARE @InvoiceDiscount					DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount				DECIMAL(18,6)				DECLARE @TotalDiscount						DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount				DECIMAL(18,6)				DECLARE @TotalTax							DECIMAL(18,6)
	DECLARE @NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @ReturnValue						VARCHAR(250)
	DECLARE @DiscountPercentage					DECIMAL(18,6)
	DECLARE @TransID							INT							DECLARE @ProductClassificationID			INT
	DECLARE @TransNetTotalBeforeDiscount		DECIMAL(18,6)				DECLARE @DiscountAmount						DECIMAL(18,6)
	DECLARE @DiscountDescriptionEn				VARCHAR(250)				DECLARE @DiscountDescriptionAr				VARCHAR(250)
	DECLARE @ReferenceDiscountID				INT
	DECLARE @CashAmount							DECIMAL(18,6)				DECLARE @LocationID							INT 

	--##### Fetch The Customer ID from UserID #####
	SELECT @CustID			=  ID			,
			@CustomerNameEn	= DescriptionEn	,
			@CustomerNameAr	= DescriptionAr , 
			@CustGroupID	= CustGroupID
		FROM CustTable 
	WHERE ID = (SELECT ReferenceID 
					FROM GenUsers 
				WHERE ID					= @UserID 
				  AND UserReferenceTypeID	= 'Customers')

	--###### Fetch The Sales Price of product According To Customer Group ##### 
	SELECT 	@PromotedSalesPrice = IIF (ISNULL(PP.PromotedSalesPrice,0) = 0 ,ISNULL(P.PromotedSalesPrice,0)  , PP.PromotedSalesPrice ) ,
			@SalesPrice			= IIF (ISNULL(PP.SalesPrice,0) = 0 ,ISNULL(P.SalesPrice,0)  , PP.SalesPrice )  
			FROM InvProducts P
				LEFT JOIN (SELECT ProductID									, 
								  ISNULL(SalesPrice,0)SalesPrice			, 
								  ISNULL(PromotedSalesPrice,0)PromotedSalesPrice 
								FROM  InvProductPrices 
							WHERE ISNULL(OFFER , 0) =0 
							 AND (CustID			IS NULL 
								OR CustID			= @CustID)
							 AND (CustGroupID		IS NULL 
								OR CustGroupID		= @CustGroupID )) pp on pp.ProductID = P.ID 
	WHERE P.ID = @ProductID

	IF @PromotedSalesPrice = 0 
	BEGIN
		SET @ProductCost = @SalesPrice
	END
	IF @PromotedSalesPrice < @SalesPrice AND @PromotedSalesPrice > 0
	BEGIN
		SET @ProductCost = @PromotedSalesPrice
	END

	---##### IN CASE IF QTY IS NULL THEN QTY WILL BE ADDED BY 1 #######
	IF ISNULL(@QTY,0) = 0
	BEGIN 
		SET @QTY = 1
	END
	

	--###### Fetch The Currency from the Company #####
	SELECT @CurrencyID = CurrencyID
		FROM Sys_CompanyInfo 
	WHERE ID = @CompanyID
		
	--###### Select the Invoice from the user ######
	 SELECT @Count = COUNT(ID)
		FROM SalesOrders 
	WHERE SalesOrderStatusID	= 'Created'
	AND CustID					= @CustID
	AND CreatedSource			= 'TrioPlaza'
	AND CompanyID				= @CompanyID

	--##### Add the product to most Visited Products #####
	EXECUTE [dbo].[API_VisitedProducts ] @CompanyID , @LanguageID	, @UserID ,  @ProductID 

	---- IF Count = 1 that Mean there is already Invoice >> Add the Product at the Invoice Trans
	IF @Count = 1
	BEGIN
		SELECT @SalesOrderID = ID
			FROM SalesOrders 
		WHERE SalesOrderStatusID	= 'Created'
		AND CustID					= @CustID
		AND CreatedSource			= 'TrioPlaza'
		AND CompanyID				= @CompanyID

		--- Check if the Product is already exisit 
		SELECT @CountProduct = COUNT(ID)
			FROM SalesOrderTrans 
		WHERE SalesOrderID = @SalesOrderID
		AND ProductID = @ProductID

		IF ISNULL(@CountProduct ,0) = 1
		BEGIN
			UPDATE SalesOrderTrans
				SET Qty				= @QTY									,
					Amount			= @ProductCost							
			WHERE SalesOrderID		= @SalesOrderID
			AND ProductID			= @ProductID

			EXECUTE [dbo].[SalesOrders_Create] NULL , @SalesOrderID , @CompanyID , @UserID, @LanguageID
		END

		IF ISNULL(@CountProduct ,0) = 0
		BEGIN
			INSERT INTO SalesOrderTrans
			(CompanyID		, SalesOrderID			,TransactionTypeID  , ProductID		, DescriptionEn	, 
			DescriptionAr	, UOMID					, Qty				, Amount		, CurrencyID	) 
			SELECT 
			@CompanyID		, @SalesOrderID			,'Product'			, @ProductID	, DescriptionEn	, 
			DescriptionAr	, UOMID					, @QTY				, @ProductCost	, @CurrencyID
				FROM InvProducts
			WHERE ID = @ProductID

			EXECUTE [dbo].[SalesOrders_Create] NULL , @SalesOrderID , @CompanyID, @UserID, @LanguageID
		END 		
	END

	----- IF Count = 0 that mean there is no invoice that created from this customer >> Create new Invoice
	IF @Count = 0
	BEGIN
		SET @Date = GETDATE()
		SET @MainCurrencyID =  DBO.Currency_GetMainCurrency(@CompanyID)

		SELECT @Code  =MAX(ID)
			FROM SalesOrders
		WHERE CreatedSource = 'TrioPlaza'

		SET @Code= ISNULL(@Code,0)+1

		INSERT INTO SalesOrders
		(Code				, CompanyID			, CustID			, DescriptionEn		, DescriptionAr		, SalesOrderStatusID		, 
		CreatedSource		, CreatedUser		, CreatedDate		, CurrencyID		, SalesOrderDate	)
		VALUES 
		('Plaza'+ @Code		, @CompanyID		, @CustID			, @CustomerNameEn	, @CustomerNameAr	, 'Created'					, 
		'TrioPlaza'			, 1					, @Date				, @CurrencyID		, @Date										)

		SET @SalesOrderID = SCOPE_IDENTITY()

		INSERT INTO SalesOrderTrans
		(CompanyID			, SalesOrderID		, TransactionTypeID , ProductID			, DescriptionEn		, DescriptionAr				, 
		UOMID				, Qty				, Amount			, CurrencyID) 
		SELECT
		@CompanyID			, @SalesOrderID		, 'Product'			, @ProductID		, DescriptionEn		, DescriptionAr				, 
		UOMID				, @QTY				, @ProductCost		, @CurrencyID
			FROM InvProducts
		WHERE ID = @ProductID

		EXECUTE [dbo].[SalesOrders_Create] NULL , @SalesOrderID , @CompanyID , @UserID, @LanguageID
		
		--SELECT @SalesOrderID
		--RETURN
	END

	----- Calculate the Invoice Discount If Exist : 
		DELETE FROM SalesOrderTransDiscounts
			WHERE SalesOrderID = @SalesOrderID 
			AND ISNULL(CashDiscount,0) = 0 

		DECLARE SalesOrderTrans CURSOR FOR 
			SELECT SOT.ID ,P.ProductClassificationID ,  SOT.NetTotalBeforeDiscount
				FROM SalesOrderTrans SOT
				LEFT JOIN InvProducts P ON P.ID = SOT.ProductID
					WHERE SalesOrderID	= @SalesOrderID
					AND TransactionTypeID	= 'Product'
			
		OPEN SalesOrderTrans 
		FETCH NEXT FROM SalesOrderTrans INTO @TransID ,@ProductClassificationID, @TransNetTotalBeforeDiscount 
		
		WHILE @@FETCH_STATUS = 0 
		BEGIN

			DECLARE CustGroupDiscounts CURSOR FOR 
			SELECT ID , DiscountPercentage , DescriptionEn , DescriptionAr
					FROM SalesDiscountStructure 
				WHERE (CustGroupID = (SELECT CustGroupID FROM CustTable WHERE ID = (SELECT ReferenceID	
																						FROM GenUsers 
																					WHERE ID					= @UserID 
																					  AND UserReferenceTypeID	= 'Customers'))
												OR( ISNULL(CustGroupID,'')=''))
				AND (ProductClassificationID = @ProductClassificationID OR( ISNULL(ProductClassificationID,'')=''))
				AND DiscountPercentage > 0
				AND CompanyID = @CompanyID
			
			OPEN CustGroupDiscounts 
			FETCH NEXT FROM CustGroupDiscounts INTO @ReferenceDiscountID , @DiscountPercentage , @DiscountDescriptionEn , @DiscountDescriptionAr
		
			WHILE @@FETCH_STATUS = 0 
			BEGIN

				IF ISNULL(@DiscountPercentage,0) > 0 
				BEGIN 
					SET @DiscountAmount =(SELECT  @TransNetTotalBeforeDiscount *  CAST ( @DiscountPercentage AS DECIMAL(18,6)) / 100 )

					INSERT INTO SalesOrderTransDiscounts
					(CompanyID				, DescriptionEn				, DescriptionAr				, DiscountPercentage	, DiscountAmount	, 
					SalesOrderID			, SalesOrderTransID			, CashDiscount				, ReferenceDiscountID						)
					VALUES
					(@CompanyID				, @DiscountDescriptionEn	, @DiscountDescriptionEn	, @DiscountPercentage	, @DiscountAmount	, 
					@SalesOrderID			, @TransID					, 0							, @ReferenceDiscountID						)
				END

				FETCH NEXT FROM CustGroupDiscounts INTO @ReferenceDiscountID , @DiscountPercentage , @DiscountDescriptionEn , @DiscountDescriptionAr
				 
			END
			CLOSE CustGroupDiscounts 
			DEALLOCATE CustGroupDiscounts

			FETCH NEXT FROM SalesOrderTrans INTO @TransID ,@ProductClassificationID , @TransNetTotalBeforeDiscount 
	
		END
		CLOSE SalesOrderTrans 
		DEALLOCATE SalesOrderTrans

		EXECUTE [dbo].[SalesOrders_Create] NULL , @SalesOrderID , @CompanyID , @UserID, @LanguageID


------ Recalculate the Cash Discount IF Exist : 
--- Return Values
	SELECT @CashDiscount = SUM(SOT.CashDiscount)
		FROM SalesOrders SO
	LEFT JOIN SalesOrderTrans SOT ON SO.ID = SOT.SalesOrderID
	WHERE SOT.SalesOrderID = @SalesOrderID
	
	SELECT @InvoiceDiscount =  SUM(SOT.DiscountPerUnit * Qty)
		FROM SalesOrders SO
	LEFT JOIN SalesOrderTrans SOT ON SO.ID = SOT.SalesOrderID
	WHERE SOT.SalesOrderID = @SalesOrderID
	
	SELECT @NetTotalBeforeDiscount	= NetTotalBeforeDiscount	,
		   @TotalDiscount			= DiscountTotal				,
		   @NetTotalAfterDiscount	= NetTotalAfterDiscount		, 
		   @TotalTax				= TotalTax					, 
		   @NetTotalAfterTax		= NetTotalAfterTax
		FROM SalesOrders 
	WHERE ID = @SalesOrderID
	
	SET @ReturnValue =  'OrderID:' + CONVERT(VARCHAR(100),ISNULL(@SalesOrderID,0))+ ';'+'NetTotalBeforeDiscount:'+ CONVERT(VARCHAR(100),ISNULL(@NetTotalBeforeDiscount,0))
						+ ';'+'CashDiscount:'+ CONVERT(VARCHAR(100),ISNULL(@CashDiscount,0))+ ';'+'InvoiceDiscount:'+ CONVERT(VARCHAR(100), ISNULL(@InvoiceDiscount,0)) 
						+ ';'+'TotalDiscount:'+ CONVERT(VARCHAR(100),ISNULL(@TotalDiscount,0))+';' +'NetTotalAfterDiscount:'+ CONVERT(VARCHAR(100),ISNULL(@NetTotalAfterDiscount,0))
						+ ';'+'TotalTax:'+ CONVERT(VARCHAR(100),ISNULL(@TotalTax,0)) +  ';'+'NetTotalAfterTax:'+ CONVERT(VARCHAR(100),ISNULL(@NetTotalAfterTax,0)) 
	SELECT @ReturnValue
	RETURN
END



-- SQL_STORED_PROCEDURE API_AddToFavorite

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_AddToFavorite]	 @CompanyID INT, @LanguageID	INT, @UserID INT,  @ProductID INT
AS
BEGIN
	DECLARE @DescriptionEn			VARCHAR(50)
	DECLARE @DescriptionAr			VARCHAR(50)
	DECLARE @Date					DATETIME
	DECLARE @COUNT					INT

	SELECT @DescriptionEn	 = DescriptionEn , 
		   @DescriptionAr	 = DescriptionAr
		FROM InvProducts
	WHERE ID = @ProductID

	SET @Date = GETDATE()
	SET @COUNT = 0

	IF @UserID > 0 
	BEGIN
		---- CHECK IF THIS PRODUCT IS ALREADY ADDED 
		SELECT @COUNT = COUNT (ID) 
			FROM InvUserProducts
		WHERE ProductID = @ProductID
		AND ID = (	SELECT ReferenceID 
						FROM GenUsers 
					WHERE ID					= @UserID 
					  AND UserReferenceTypeID	= 'Customers')
		AND Type = 'Favorite'
	
		IF @COUNT = 0
		BEGIN 
			INSERT INTO InvUserProducts 
			( CompanyID		, DescriptionEn		, DescriptionAr		, Type			, CustUserID		, ProductID		, CreatedDate	)
			VALUES 
			( @CompanyID	, @DescriptionEn	, @DescriptionAr	, 'Favorite'	, @UserID			 , @ProductID	, @Date	)
		END
	END
END



-- SQL_STORED_PROCEDURE API_AddUser


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_AddUser] 
	 @CompanyID					INT			, @LanguageID		INT			, @AdminUserID				INT		, @UserName					VARCHAR(200) , 
	 @Mobile					VARCHAR(50) , @Email			VARCHAR(50)	, @UserBranchValidation		BIT		, @WorkAtHome				BIT			 , 
	 @HomeMapUrl				VARCHAR(50) , @SOSAllowed		BIT			, @AllowOffline				BIT		, @AutoCheckEveryMinutes	INT			 ,
	 @Password					VARCHAR(50)	, @CalendarID		INT			, @AdminFlag				BIT		, @AllowCustomerVisits		BIT			 ,
	 @AllowAddCustomers			BIT			, @TimeZone			VARCHAR(50)
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### (1) USERS  ##########
	---- CHECK IF THE User IS Exist
	SET @UserCount = 0 

	SELECT @UserCount =  COUNT(ID)
		FROM AccountUsers 
	WHERE Mobile = @Mobile
	or Email = @Email

	IF ISNULL(@UserCount,0) > 0
	BEGIN
		SET @ErrorMassege	= 'User is already Exist'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END 
	

--- ######### (2) Account  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	----CHECKTHE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM AccountUsers 
	WHERE AccountID = @AccountID
	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
		SET @ErrorMassege	= 'Number of User Is Full, Please Contact The support system'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

	INSERT INTO AccountUsers
	(CompanyID		, AccountID			, DescriptionEn				, DescriptionAr		, StatusID				, Email					, 
	 Mobile			, Password			, AutoCheckEveryMinutes		, AdminFlag			, UserBranchValidation	, WorkAtHome			, 
	 HomeMapUrl		, CalendarID		, SOSAllowed				, AllowOffline		, AllowAddCustomers		, AllowCustomerVisits	,
	 TimeZone		)
	 VALUES
	 (@CompanyID	, @AccountID		, @UserName					, @UserName			, 'Active'				, @Email				,
	  @Mobile		, @Password			, @AutoCheckEveryMinutes	, @AdminFlag		, @UserBranchValidation	, @WorkAtHome			, 
	  @HomeMapUrl	, @CalendarID		, @SOSAllowed				, @AllowOffline		, @AllowAddCustomers	, @AllowCustomerVisits 	,
	  @TimeZone		)

	SET @NewUserID = SCOPE_IDENTITY ()
	SELECT @NewUserID
	RETURN

END



-- SQL_STORED_PROCEDURE API_AddUserBranches


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_AddUserBranches] 
	 @CompanyID				INT, @LanguageID	INT, @AdminUserID		 INT, @UserID			INT, @BranchID			INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


--- ######### (1) Account  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	----CHECKTHE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM AccountUsers 
	WHERE AccountID = @AccountID
	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
		SET @ErrorMassege	= 'Number of User Is Full, Please Contact The support system'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

	SET @CountUserBranch = 0 

	SELECT @CountUserBranch = COUNT(ID) 
		FROM AccountBranchUsers
	WHERE UserID = @UserID 
	AND BranchID = @BranchID
	
	IF ISNULL(@CountUserBranch,0)  > 0
	BEGIN
		SET @ErrorMassege	= 'The Selected Branch Is already added to this User'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	ELSE 
	BEGIN 
		INSERT INTO AccountBranchUsers
		( CompanyID,			AccountID,				BranchID,				UserID,					StatusID)
		 VALUES
		( @CompanyID,			@AccountID,				@BranchID,				@UserID,				'Active')
	END

END



-- SQL_STORED_PROCEDURE API_ApplyCoupon

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ApplyCoupon]	@CompanyID	INT, @LanguageID	INT, @UserID INT	, 
											@OrderID	INT, @CouponID		INT, @Amount DECIMAL
AS
BEGIN
	DECLARE @DiscountCodeID						INT						DECLARE @RemainingAmount					DECIMAL(18, 6)
	DECLARE @CustID								INT						DECLARE @CustomerGroup						INT 
	DECLARE @ErrorMassege						VARCHAR(200)			DECLARE @Count								INT
	DECLARE @ExpiryDate							DATETIME				DECLARE @Date								DATETIME
	DECLARE	@CurrencyID							VARCHAR(4)	
	DECLARE	@CouponStatus						VARCHAR(200)	
		
	SELECT  @CouponStatus			= CouponStatusID		,
			@RemainingAmount		= RemainingAmount		,	             
			@ExpiryDate				= ExpiryDate			             
		FROM SalesCoupons
	WHERE ID = @CouponID

	SET @Date = GETDATE()

--###### Fetch The Customer ID from UserID ######
	SELECT  @CustID			=  ID ,
			@CustomerGroup	=  CustGroupID			
		FROM CustTable 
	WHERE ID = (SELECT ReferenceID 
					FROM GenUsers 
				WHERE ID					= @UserID 
				  AND UserReferenceTypeID	= 'Customers')

--###### FETCH  INVOICE ID ######
	 SELECT @OrderID = ID
		FROM RetailSalesInvoices 
	WHERE SalesInvoiceStatusID = 'Created'
	AND CustID = @CustID
	AND CreatedSource = 'TrioPlaza'

--###### Fetch The Currency ID from Company ######
	SELECT @CurrencyID = CurrencyID
		FROM Sys_CompanyInfo
	WHERE ID = @CompanyID

--#### COUPON VALIDATION  ###### 
--1) IF COUPON IS EXPIRED
	IF CONVERT(DATE,@ExpiryDate) = CONVERT(DATE, GETDATE())
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMassege = 'This Coupon is Expired'
		ELSE IF @LanguageID = 2
			SET @ErrorMassege = 'هذا الكوبون منتهي الصلاحية' 
		
		RAISERROR(@ErrorMassege , 18 , 1 )
		RETURN
	END
--2) IF Selected Coupon Amount is More than Remaining 
	IF @Amount > @RemainingAmount
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMassege = 'Amount Is Greater than Remaining Amount'
		ELSE IF @LanguageID = 2
			SET @ErrorMassege = 'المبلغ المختار اكبر من المبلغ المتبقي' 
		
		RAISERROR(@ErrorMassege , 18 , 1 )
		RETURN
	END

--#### INSERT PAYMENT METHODE: COUPON ####
	DELETE FROM RetailPayments 
	WHERE RetailSalesInvoiceID = @OrderID
	AND PaymentType = 'Coupon' 

	INSERT INTO RetailPayments
		(CompanyID		, RetailSalesInvoiceID	, PaymentType	, ReceiptAccountCode	, Amount	, 
		 PaymentDate	, ReceiptMethodID		, CreatedUser	, CreatedDate						)
	VALUES 
		(@CompanyID		, @OrderID				, 'Coupon'		, @CouponID				, @Amount	, 
		 @DATE			, 19					, @UserID		, @DATE								)
 
END



-- SQL_STORED_PROCEDURE API_ApplyLoyaltyPoint

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ApplyLoyaltyPoint]	@CompanyID	INT, @LanguageID  INT, @UserID INT, @OrderID  INT, @UsedPoints  INT
AS
BEGIN
	DECLARE @RemaininPoints						DECIMAL(18, 6)
	DECLARE @PointsAmount						DECIMAL(18, 6)
	DECLARE @LoyaltyCardID						INT 
	DECLARE @CustID								INT 
	DECLARE @CustomerGroup						INT 
	DECLARE @ErrorMassege						VARCHAR(200)
	DECLARE @Count								INT
	DECLARE @ExpiryDate							DATETIME
	DECLARE @Date								DATETIME
	DECLARE	@CurrencyID							VARCHAR(4)	
	DECLARE @LoyaltyPointsPerCurrency			DECIMAL(18, 6)

	--###### Fetch The Customer ID from UserID ######
	SELECT  @CustID			=  ID ,
			@CustomerGroup	=  CustGroupID			
		FROM CustTable 
	WHERE ID = (SELECT ReferenceID 
					FROM GenUsers 
				WHERE ID					= @UserID 
				  AND UserReferenceTypeID	= 'Customers')

--###### FETCH  INVOICE ID ######
	 SELECT @OrderID = ID
		FROM RetailSalesInvoices 
	WHERE SalesInvoiceStatusID = 'Created'
	AND CustID = @CustID
	AND CreatedSource = 'TrioPlaza'

--###### Fetch The Currency ID from Company ######
	SELECT @CurrencyID = CurrencyID
		FROM Sys_CompanyInfo
	WHERE ID = @CompanyID
	
---###### Loyalty Card  #######
	SELECT @LoyaltyCardID	= ID , 
		   @RemaininPoints	= RemainingPoints 
		FROM SalesLoyaltyCards
	WHERE CustID = @CustID

--- Check If the UsedPoints Is Greater than Remaining Points
	IF @RemaininPoints < @UsedPoints
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMassege = 'Sorry! Used Points is Greater Than The Remaining Points'
		ELSE IF @LanguageID = 2
			SET @ErrorMassege =  'عذراً! النقاط المستخدمة اكبر من النقاط المتبقية'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END

---##### Points Amount ##########
	SELECT @LoyaltyPointsPerCurrency = LoyaltyPointsPerCurrency
		FROM RetailParameter
	WHERE ID = 1

	IF ISNULL(@LoyaltyPointsPerCurrency,0) = 0 
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMassege = 'Please Contact Support Team to Solve the Problem of defining the Amount per Points '
		ELSE IF @LanguageID = 2
			SET @ErrorMassege =  'يرجى الاتصال بفريق الدعم لحل مشكلة تحديد المبلغ لكل نقطة'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END
	SET @PointsAmount = ISNULL(@UsedPoints,0) * ISNULL(@LoyaltyPointsPerCurrency,0)

--#### INSERT PAYMENT METHODE: LOYALTY ####
	DELETE FROM RetailPayments 
	WHERE RetailSalesInvoiceID = @OrderID
	AND PaymentType = 'Loyalty' 

	IF @PointsAmount > 0 
	BEGIN
		INSERT INTO RetailPayments
			(CompanyID		, RetailSalesInvoiceID	, PaymentType	, ReceiptAccountCode	, Amount		, 
			 PaymentDate	, ReceiptMethodID		, CreatedUser	, CreatedDate							)
		VALUES 
			(@CompanyID		, @OrderID				, 'Loyalty'		, @LoyaltyCardID		, @PointsAmount	, 
			 @DATE			, 20					, @UserID		, @DATE									)
	END
	
END



-- SQL_STORED_PROCEDURE API_BlockUserDevice

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_BlockUserDevice] 
	 @CompanyID INT, @LanguageID INT,  @AdminUserID	INT, @UserDeviceID INT
AS
BEGIN
	UPDATE AccountUserDevices
		SET StatusID = 'Blocked'
	WHERE ID = @UserDeviceID
END



-- SQL_STORED_PROCEDURE API_BulkLogs


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_BulkLogs]
		@CompanyID		INT				, @LanguageID			INT				, @TransType	VARCHAR(250)	,
		@UserID			INT				, @DeviceMacAddress		VARCHAR(250)	, @UserTime		DATETIME		,
		@Latitude		DECIMAL(18,6)	, @Longitude			DECIMAL(18,6)	, @zoom			DECIMAL(18,6)	, @Barcode varchar(255)		
AS
BEGIN
	DECLARE @AccountID					INT
	DECLARE @BranchID					INT
	DECLARE @DATE						DATETIME
	DECLARE @IssueNote					VARCHAR(200)
	DECLARE @MapUrl						varchar(MAX)
	DECLARE @AccountMapUrl				varchar(MAX)
	DECLARE @DistanceVariance			DECIMAL(18,6)

	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	
	---- ######### FETCH DATA FROM User #########
	SELECT @AccountID = AccountID 	
		FROM AccountUsers
	WHERE ID = @UserID

	---- ######### CHECK THE BRANCH TAHT CHECKED IN BY USER #########
	SELECT @BranchID = BranchID 
		FROM AccountBranchUsers
	WHERE UserID = @UserID


	SET @IssueNote = 'Offline Log'

	INSERT INTO AccountUserLogs  
	(CompanyID	, AccountID		, BranchID	, UserID	, CheckType		, UserTime	, 
	 ServerTime	, TransTime		, MapUrl	, AtHome	, IssueFlag		, IssueNote	, Barcode	, OfflineFlag	)
	VALUES
	(@CompanyID	, @AccountID	, @BranchID	, @UserID	, @TransType	, @UserTime	, 
	 NULL		, NULL			, @MapUrl	, 0			, 0 			, NULL		, @Barcode	, 1				)	
END



-- SQL_STORED_PROCEDURE API_ChangePassword
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ChangePassword]
		@CompanyID		INT				, @LanguageID		INT				, 	
		@UserID			INT				, @OldPassword		VARCHAR(250)	,
		@NewPassword	VARCHAR(250)					
AS
BEGIN
	DECLARE @OldUserPassword	VARCHAR(250)
	DECLARE @ErrorMassege		VARCHAR(200)

	SELECT @OldUserPassword = Password
		FROM GenUsers 
	WHERE ID					= @UserID 
	  AND UserReferenceTypeID	= 'Customers'
	
	IF 	@OldUserPassword = @OldPassword
	BEGIN

		UPDATE GenUsers
			SET	 Password = @NewPassword
		WHERE ID = @UserID
	

		SELECT 'Updated Successfully '
		RETURN 
	END
	ELSE 
	BEGIN
		IF @LanguageID = 1 
		BEGIN 
			SET @ErrorMassege	= 'The Old Password is Wrong...'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		IF @LanguageID =2 
		BEGIN 
			SET @ErrorMassege	= '...كلمة المرور السابقة غير صحيحة'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	END
END



-- SQL_STORED_PROCEDURE API_CheckIn


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CheckIn] 
	 @CompanyID		INT				, @LanguageID		INT				, @UserID			INT				, @UserTime datetime,  
	 @Latitude		DECIMAL(18,6)	, @Longitude		DECIMAL(18,6)	, @zoom				DECIMAL(18,6)	, @Barcode	varchar(255),
	 @DeviceID		VARCHAR(250)	, @DeviceType		VARCHAR(250)	, @DeviceMacAddress VARCHAR(250)
AS
BEGIN
	DECLARE @AccountID				INT					DECLARE @BranchID					INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage			VARCHAR(MAX)		DECLARE @ReturnValue				VARCHAR(MAX)			DECLARE @UserMapUrl					varchar(MAX)
	DECLARE @AccountMapUrl			varchar(MAX)		DECLARE @DistanceVariance			DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus				VARCHAR(200)		DECLARE @AccountStatus				VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime				DATETIME			DECLARE @UserBranchValidation		BIT						DECLARE @CalendarID					INT											
	DECLARE @IssuedNote				varchar(MAX)		DECLARE @OverTimeMinutes			DECIMAL(18,2)			DECLARE @IssuedNote1				varchar(MAX)		
	DECLARE @IssuedNote2			varchar(MAX)		DECLARE @LeaveMinutes				DECIMAL(18,2)			DECLARE @IssuedNote3				varchar(MAX)
	DECLARE @IssuedNoteAr			varchar(MAX)		DECLARE @IssuedNote1Ar				varchar(MAX)		
	DECLARE @IssuedNote2Ar			varchar(MAX)		DECLARE @IssuedNote3Ar				varchar(MAX)
	DECLARE @LateMinutes			DECIMAL(18,2)		DECLARE @EarlyMinutes				DECIMAL(18,2)
	DECLARE @IssuedFlag				BIT					DECLARE @UserHomeMapUrl				VARCHAR(MAX)			DECLARE @WorkAtHome					BIT
	DECLARE @UserHomeLatitude		DECIMAL(18,6)		DECLARE @UserHomeLongitude			DECIMAL(18,6)			DECLARE @UserHomezoom				DECIMAL(18,6)		
	DECLARE @AtHome					BIT					DECLARE @UserBranchMapUrl			varchar(MAX)			DECLARE @BranchMapUrl				VARCHAR(MAX)
	DECLARE @UserBranchLatitude		DECIMAL(18,6)		DECLARE @UserBranchLongitude		DECIMAL(18,6)			DECLARE @UserBranchzoom				DECIMAL(18,6)	
	DECLARE @BranchLatitude			DECIMAL(18,6)		DECLARE @BranchLongitude			DECIMAL(18,6)			DECLARE @NotUserBranchDescriptionEn	VARCHAR(200)		
	DECLARE @Branchzoom				DECIMAL(18,6)		DECLARE @AccountLatitude			DECIMAL(18,6)			DECLARE @AccountLongitude			DECIMAL(18,6)
	DECLARE @Accountzoom			DECIMAL(18,6)		DECLARE @AllowedDistanceVariance	DECIMAL(18,6)			DECLARE @CountUserBranch			INT					
	DECLARE @UserBranchID			INT					DECLARE @CountNotUserBranch			INT						DECLARE @NotUserBranchID			INT
	DECLARE @ErrorMassege			VARCHAR(200)		DECLARE @ReturnedErrorMassege		VARCHAR(200)			DECLARE @NotUserBranchDescriptionAr	VARCHAR(200)
	DECLARE @DateName				VARCHAR(200)
	DECLARE @CalendarTransTypeID	INT					DECLARE @FromDate					DATETIME				DECLARE @ToDate						DATETIME
	DECLARE @StartTime				DATETIME			DECLARE @EndTime					DATETIME				DECLARE @CalendarTransID			INT
	DECLARE @Friday					BIT					DECLARE @Saturday					BIT						DECLARE @Sunday						BIT	
	DECLARE @Monday					BIT					DECLARE @Tuesday					BIT						DECLARE @Wednesday					BIT	
	DECLARE @Thursday				BIT					DECLARE @BreakFlag					BIT						
	DECLARE @UserStartTime			DATETIME			DECLARE @UserEndTime				DATETIME
	DECLARE @CountUserDevice		INT					DECLARE @UserDeviceID				INT						DECLARE @CountOnHoldUserDevice		INT
	DECLARE @EnforceBracode			BIT					DECLARE @UserBranchBarcode			varchar(255)			DECLARE @AccountBranchBarcode		varchar(255)
	DECLARE @CountBarcodeDigit		INT					DECLARE @FinalBarcode				varchar(255)

	SET @UserMapUrl	 = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE		 = (SELECT GETDATE())
	SET @DateName	 = (SELECT DATENAME(W,(SELECT GETDATE())) )

---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.StatusID								, 
			@AccountStatus				= A.StatusID								,	 
			@ExpiryDate					= A.ExpiryDate								,
			@AccountID					= A.ID										,
			@CalendarID					= AU.CalendarID								,
			@UserBranchValidation		= ISNULL(AU.UserBranchValidation	, 0 )	,
			@AllowedDistanceVariance	= ISNULL(A.AllowedDistanceVariance	, 0)	, 
			@UserHomeMapUrl				= AU.HomeMapUrl								,
			@WorkAtHome					= ISNULL(AU.WorkAtHome				, 0 )	,
			@EnforceBracode				= ISNULL(EnforceBracode				, 0 )	
		FROM   AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE AU.ID = @UserID

------######## BRACODE SUBSTRING: DELETE THE LAST CHARACTER ONLY ########
	IF ISNULL(@Barcode , '' ) <> ''
	BEGIN
		SET @CountBarcodeDigit	= (SELECT LEN (@Barcode))

		IF @CountBarcodeDigit > 1
		BEGIN
			SET @FinalBarcode		= (SELECT SUBSTRING(@Barcode, 1	, (@CountBarcodeDigit - 1))) 
			SET @Barcode = @FinalBarcode
		END
	END

----- (2) IF The Device is blocked 
	SET @CountOnHoldUserDevice = 0 

	SELECT @UserDeviceID = ID 
		FROM AccountUserDevices
	WHERE DeviceMacAddress	= @DeviceMacAddress
	AND DeviceID			= @DeviceID
	AND UserID				= @UserID

	IF ISNULL(@UserDeviceID,0) > 0 
	BEGIN
		SELECT @CountOnHoldUserDevice = COUNT(ID)
			FROM AccountUserDevices
		WHERE ID		= @UserDeviceID
		AND StatusID	IN ( 'OnHold' , 'Blocked' , 'Deleted' )

		IF ISNULL(@CountOnHoldUserDevice,0) > 0
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage	= '10: ' + 'Sorry! This Device is not Confirmed , Please contact Administration Team' 
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage	= '10: ' + 'عذراً! هذا الجهاز غير مفعل ، يرجى التواصل مع فريق الادارة' 
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END
	ELSE IF ISNULL(@UserDeviceID,0) = 0   --- Code 20 : that mean at front end will call api : CheckDeviceValidaty
	BEGIN
		--INSERT INTO AccountUserDevices
		--	( CompanyID		, UserID		, StatusID	, DeviceType	, DeviceMacAddress , DeviceID)
		--VALUES
		--	( @CompanyID	, @UserID		, 'OnHold'	, @DeviceType	, @DeviceMacAddress , @DeviceID)
		 
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage	= '20: ' + 'Please Wait the Administartion Team to Confirm your device, Thanks' 
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage	= '20: ' +'يرجى التواصل مع الادارة لاعتماد جهازك' 
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END
--- ######### CHECK IF USER VALIDATION  ##########
	------VALIDATION(1): CHECK IF USER ACTIVE ------ 
	IF @UserStatus <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage = '40: ' +'Your User is Not Active, Please contact Your  Manager'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage = '40: ' +'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END
	------ VALIDATION(2): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatus <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage = '50: ' +'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage = '50: ' +'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END
	------ VALIDATION(3):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < CONVERT(DATE,@DATE)
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage =  '60: ' +'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage =  '60: ' +'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

	------ VALIDATION(4): CHECK IF BRANCH USER VALIDATION ------
	IF ISNULL(@UserBranchValidation , 0 ) = 1
	BEGIN
		SET @CountUserBranch = 0 
		
		SELECT @CountUserBranch = COUNT(ID)
			FROM AccountBranchUsers
		WHERE UserID = @UserID

		IF ISNULL(@CountUserBranch,0) = 0 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = '80: ' +'You Can not Check-In, While your user is not assigned to any Branch, Please contact your Manager'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = '80: ' +'لا يمكنك تسجيل الدخول  بينما المستخدم الخاص بك غير معرف على اي فرع ، يرجى التواصل مع الادارة '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END
	------ VALIDATION(5): CHECK IF ENFORCE BARCODE IS ONE WHILE BARCODE IS NULL------
	IF ISNULL(@EnforceBracode , 0 ) = 1 AND ISNULL(@Barcode, '') = '' 
	BEGIN

		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage =  '90: ' +'You should Sign In Again '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage =  '90: ' +'يرجى تسجيل الدخول مرة اخرى '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(6): CHECK IF ENFORCE BARCODE IS ON WHILE BARCODE IS NULL------
	IF ISNULL(@EnforceBracode , 0 ) = 1
	BEGIN
		SELECT @AccountBranchBarcode = Barcode 
			FROM AccountBranches 
		WHERE AccountID = @AccountID

		IF ISNULL(@AccountBranchBarcode, '') = '' 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage =  '100: ' +'Please contact your Manager to define your branch Barcode beacause you must check-in by Barcode'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =  '100: ' +' يرجى التواصل مع الادارة لتعريف الباركود للافرع الخاصة بك ، بحيث وجب الدخول عن طريق الباركود فقط '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END
----- ######### USER CALENDAR #########
	IF ISNULL(@CalendarID , 0 )  > 0 
	BEGIN
		DECLARE AccountUserCalendarTrans CURSOR FOR
			SELECT  CT.ID , CalendarTransTypeID , StartTime , EndTime  , FromDate, ToDate , Friday , Saturday , Sunday , Monday , Tuesday , Wednesday , Thursday , BreakFlag
				FROM AccountUserCalendarTrans CT
				LEFT JOIN AccountUserCalendars C ON C.ID = CT.CalendarID
				LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
			WHERE	C.AccountID	= @AccountID
				AND C.ID		= @CalendarID
				AND (FromDate	IS NOT NULL OR ToDate IS NOT NULL) 
				AND CONVERT(DATE, @DATE) BETWEEN CONVERT(DATE,FromDate ) AND  CONVERT(DATE,ToDate)
				AND ISNULL(CTT.BreakFlag , 0 ) = 0 
		
		OPEN AccountUserCalendarTrans
			
		FETCH NEXT FROM AccountUserCalendarTrans INTO	@CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime		, @FromDate		, @ToDate	 , 
														@Friday				, @Saturday					, @Sunday		, @Monday		, @Tuesday		, @Wednesday , 
														@Thursday			, @BreakFlag
		WHILE @@FETCH_STATUS = 0
		BEGIN
			 IF ISNULL(@Friday,0) = 0 AND @DateName = 'Friday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Saturday,0) = 0 AND @DateName = 'Saturday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Sunday,0) = 0 AND @DateName = 'Sunday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Monday,0) = 0 AND @DateName = 'Monday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Tuesday,0) = 0 AND @DateName = 'Tuesday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Wednesday,0) = 0 AND @DateName = 'Wednesday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Thursday,0) = 0 AND @DateName = 'Thursday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 	
		FETCH NEXT FROM AccountUserCalendarTrans INTO	 @CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime	, @FromDate		, @ToDate	 , 
														 @Friday			, @Saturday					, @Sunday		, @Monday	, @Tuesday		, @Wednesday , 
														 @Thursday			, @BreakFlag 
		END
		CLOSE AccountUserCalendarTrans
		DEALLOCATE AccountUserCalendarTrans
	END
	--ELSE 
	--BEGIN
	--	SET @ErrorMessage = 'You Are Not Assigned to Any Calendar which is valid for today , Please contact Your Account Manager'
	--	RAISERROR(@ErrorMessage , 18 , 2)
	--	RETURN
	--END

---- IF THERE IS NO DATE DEFINED AT TYPE (Example: Work ) 
	IF @UserEndTime IS NULL AND @CalendarID IS NOT NULL
	BEGIN 
		SET @UserEndTime = (SELECT EndTime
								FROM AccountUserCalendarTrans CT
								LEFT JOIN AccountUserCalendars C ON C.ID = CT.CalendarID
								LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
							WHERE	C.AccountID	= @AccountID
								AND C.ID		= @CalendarID
								AND (FromDate	IS NULL AND ToDate IS NULL) 
								AND ISNULL(CTT.BreakFlag , 0 ) = 0 )
	END


---- ######### USER LOCATION VALIDATION  #########
	---1) CHECK BRANCH THAT ASSIGNED To USER
	SET @CountUserBranch		= 0 

	SELECT @CountUserBranch		= COUNT(ID) 
		FROM AccountBranchUsers
	WHERE UserID = @UserID

	IF ISNULL(@CountUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranchUsers CURSOR FOR
			SELECT  B.ID ,  MapUrl 
				FROM AccountBranches B
				LEFT JOIN AccountBranchUsers BU ON  BU.BranchID = B.ID
			WHERE B.AccountID = @AccountID
			AND BU.UserID	  = @UserID
		
		OPEN AccountBranchUsers
			
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID , @UserBranchMapUrl
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @UserBranchLatitude = ( SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"latitude":', @UserBranchMapUrl) + LEN('"latitude":'), 
							CHARINDEX(',"longitude":', @UserBranchMapUrl) 
							- CHARINDEX('"latitude":', @UserBranchMapUrl) - LEN('"latitude":')))

			SET @UserBranchLongitude = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"longitude":', @UserBranchMapUrl) + LEN('"longitude":'), 
							CHARINDEX(',"zoom":', @UserBranchMapUrl) 
							- CHARINDEX('"longitude":', @UserBranchMapUrl) - LEN('"longitude":')) )

			SET @UserBranchzoom = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"zoom":', @UserBranchMapUrl) + LEN('"zoom":'), 
							CHARINDEX('}', @UserBranchMapUrl) 
							- CHARINDEX('"zoom":',@UserBranchMapUrl) - LEN('"zoom":')))
			
			SET @DistanceVariance = 0
			SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserBranchLatitude, @Latitude, @UserBranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = @UserBranchID
			END
		
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID, @UserBranchMapUrl 
		 
		END
		CLOSE AccountBranchUsers
		DEALLOCATE AccountBranchUsers
	END

	---2) CHECK USER HOME MAP URL 
	IF @WorkAtHome = 1 
	BEGIN
		IF ISNULL(@UserHomeMapUrl , '' ) <> ''
		BEGIN
			SET @UserHomeLatitude = ( SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"latitude":', @UserHomeMapUrl) + LEN('"latitude":'), 
									CHARINDEX(',"longitude":', @UserHomeMapUrl) 
									- CHARINDEX('"latitude":', @UserHomeMapUrl) - LEN('"latitude":')))

			SET @UserHomeLongitude = (SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"longitude":', @UserHomeMapUrl) + LEN('"longitude":'), 
									CHARINDEX(',"zoom":', @UserHomeMapUrl) 
									- CHARINDEX('"longitude":', @UserHomeMapUrl) - LEN('"longitude":')) )

			SET @UserHomezoom		= (SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"zoom":', @UserHomeMapUrl) + LEN('"zoom":'), 
									CHARINDEX('}', @UserHomeMapUrl) 
									- CHARINDEX('"zoom":',@UserHomeMapUrl) - LEN('"zoom":')))

			SET @DistanceVariance = 0
			SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserHomeLatitude, @Latitude, @UserHomeLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = 0
				SET @AtHome = 1 
			END
		END
	END
	---3) CHECK BRANCH THAT NOT ASSIGNED To USER
	SET @CountNotUserBranch		= 0 

	SELECT  @CountNotUserBranch		= COUNT(B.ID) 
		FROM AccountBranches B
		LEFT JOIN (SELECT ID, BranchID FROM AccountBranchUsers WHERE UserID = @UserID)BU ON BU.BranchID = B.ID
	WHERE B.AccountID = @AccountID
	AND BU.ID IS NULL

	IF ISNULL(@CountNotUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranches CURSOR FOR
			SELECT  B.ID ,  MapUrl , B.DescriptionEn , B.DescriptionAr
				FROM AccountBranches B
				LEFT JOIN (SELECT ID, BranchID FROM AccountBranchUsers WHERE UserID = @UserID)BU ON BU.BranchID = B.ID
			WHERE B.AccountID = @AccountID
			AND BU.ID IS NULL
		
		OPEN AccountBranches
			
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF ISNULL(@BranchMapUrl , '' ) <> '' 
			BEGIN
				SET @BranchLatitude = ( SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"latitude":', @BranchMapUrl) + LEN('"latitude":'), 
									CHARINDEX(',"longitude":', @BranchMapUrl) 
									- CHARINDEX('"latitude":', @BranchMapUrl) - LEN('"latitude":')))

				SET @BranchLongitude = (SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"longitude":', @BranchMapUrl) + LEN('"longitude":'), 
									CHARINDEX(',"zoom":', @BranchMapUrl) 
									- CHARINDEX('"longitude":', @BranchMapUrl) - LEN('"longitude":')) )

				SET @Branchzoom		= (SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"zoom":', @BranchMapUrl) + LEN('"zoom":'), 
									CHARINDEX('}', @BranchMapUrl) 
									- CHARINDEX('"zoom":',@BranchMapUrl) - LEN('"zoom":')))
				
				SET @DistanceVariance = 0
				SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@BranchLatitude, @Latitude, @BranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID	 = @NotUserBranchID
					
					SET @IssuedNote1	 = 'User Signed In From Branch '+ @NotUserBranchDescriptionEn +' that Not Assigned to him'
					SET @IssuedNote1Ar	 = 'تم تسجيل دخول المستخدم من فرع '+ @NotUserBranchDescriptionAr +'غير المصرح له '
				END
			END
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID, @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
		 
		END
		CLOSE AccountBranches
		DEALLOCATE AccountBranches
	END

	---4) CHECK BRANCH VALIDATION CONTROL FOR USER
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
		AND ISNULL(@UserBranchValidation	, 0		)	= 1
	BEGIN 
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege	= 'لا يمكنك تسجيل الدخول خارج افرع الشركة الخاصة بك'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN		
		END
		ELSE IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege	= 'You Can not Check-In outside Of Your Branches'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN	
		END
	END

	---5) If There is no control at Branch Validation 
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
	BEGIN 
		SET @IssuedNote3Ar = 'تم تسجيل الدخول من خارج افرع الشركة'	
		SET @IssuedNote3 = 'Checked-In Outside of Your Company Branch Locations'
		
	END

	
	----6) CHECK IF Enforce Barcode Is On for User's Account
	IF ISNULL(@EnforceBracode , 0 ) = 1 AND ( ISNULL(@Barcode,'') <> '' OR @Barcode = 'null') AND ISNULL(@BranchID, 0)> 0
	BEGIN
		SELECT @UserBranchBarcode = Barcode 
			FROM AccountBranches 
		WHERE ID = @BranchID

		IF ISNULL(@Barcode,0) <> ISNULL(@UserBranchBarcode,0) 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = 'The Barcode is wrong'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = 'رقم الباركود المدخل خاطىء '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END


---- ######### CHECK ISSUES #########
---(1) IF USER CHECKED IN BEFORE START TIME 
	IF CONVERT(TIME,@UserTime) > CONVERT(TIME,@StartTime)
	BEGIN
		SET @LateMinutes = DATEDIFF(MINUTE,@UserTime , @StartTime)

		--SET @IssuedNote2 = 'Late Minutes =' + CONVERT(VARCHAR(200),@LateMinutes) + ' Minutes  '
	END
---(2) IF USER CHECKED IN AFTER START TIME 
	IF CONVERT(TIME,@UserTime) < CONVERT(TIME,@StartTime)
	BEGIN
		SET @EarlyMinutes = DATEDIFF(HOUR,@UserTime , @StartTime)

		--SET @IssuedNote2 = 'Early Minutes =' + CONVERT(VARCHAR(200),@EarlyMinutes) + ' Minutes  '
	END

---- ######### INSERT AT User Logs #########
	SET @TransTime = DATEDIFF (Minute , @DATE , @UserTime)
	
	IF ISNULL(@IssuedNote1 , '' ) <> ''
	BEGIN 
		SET @IssuedNote	  = '- ' + @IssuedNote1
		SET @IssuedNoteAr = '- ' + @IssuedNote1Ar
		SET @IssuedFlag = 1
	END
	IF ISNULL(@IssuedNote2 , '' ) <> ''
	BEGIN 
		SET @IssuedNote		= ISNULL(@IssuedNote , '')	 + '- '+ @IssuedNote2 
		SET @IssuedNoteAr	= ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote2Ar 
		SET @IssuedFlag = 1
	END
	IF ISNULL(@IssuedNote3 , '' ) <> ''
	BEGIN 
		SET @IssuedNote	  = ISNULL(@IssuedNote , '') + '- '+ @IssuedNote3
		SET @IssuedNoteAr = ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote3Ar
		SET @IssuedFlag = 1
	END

	INSERT INTO AccountUserLogs
	( CompanyID		, AccountID		, BranchID		, UserID		, CheckType		, CheckTypeAr		, UserTime		, 
	  ServerTime	, TransTime		, MapUrl		, AtHome		, IssueFlag		, IssueNote			, IssueNoteAr	, Barcode)
	VALUES 
	(@CompanyID		, @AccountID	, @BranchID		, @UserID		, 'CheckIn'		, 'دخول'			, @UserTime		, 
	 @DATE			, @TransTime	, @UserMapUrl	, @AtHome		, @IssuedFlag	, @IssuedNote		, @IssuedNoteAr	, @Barcode)

END



-- SQL_STORED_PROCEDURE API_Checkout


-- =============================================
-- Author:		<MARWA,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_Checkout]	@CompanyID			INT, @UserID		INT, @OrderID			INT ,
										@LanguageID			INT, @LocationID	INT
AS
BEGIN
	DECLARE @Count								INT					DECLARE @CountProduct						INT
	DECLARE @CustID								INT					DECLARE @InvoiceID							INT
	DECLARE @RetailSalesInvoiceID				INT					DECLARE @CountPromotion						INT
	DECLARE @ProductCost						DECIMAL(18,6)		DECLARE @RemainingAmount					DECIMAL(18,6)
	DECLARE @CustomerNameEn						VARCHAR(250)		DECLARE @NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @CustomerNameAr						VARCHAR(250)		DECLARE @TotalPaymnet						DECIMAL(18,6)
	DECLARE @MainCurrencyID						VARCHAR(250)		DECLARE @Date								DATETIME
	DECLARE @Code								VARCHAR(50)			DECLARE @CreditBalance						DECIMAL(18,6)
	DECLARE @ErrorMessage						VARCHAR(MAX)		DECLARE @LoyaltyPoints						DECIMAL(18,6)

	SET @Date = GETDATE()

	--------- CHECK IF USER ID IS NOT NULL ---------
	IF ISNULL(@UserID ,0) = 0 
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'حدث خطأ ، الرجاء تسجيل الدخول مرة اخرى او مراجعة فريق الدعم للمساعدة'
		ELSE 
			SET @ErrorMessage = 'An Error has occurred, Please Sign In again or contact the support team for help'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	--------- Fetch The Customer ID from UserID---------
	SELECT  @CustID			=  ID			,
			@CustomerNameEn	= DescriptionEn	,
			@CustomerNameAr	= DescriptionAr 
		FROM CustTable 
	WHERE ID IN  (SELECT ReferenceID 
					FROM GenUsers 
				WHERE ID					= @UserID 
				  AND UserReferenceTypeID	= 'Customers')

	SELECT	@OrderID			= ID 
		FROM RetailSalesInvoices
	WHERE CustID = @CustID
	AND SalesInvoiceStatusID = 'Created'

	--------- CHECK IF CUSTOMER IS NOT DEFINED ---------
	IF ISNULL(@CustID ,0) = 0 
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'حدث خطأ ، الرجاء تسجيل الدخول مرة اخرى او مراجعة فريق الدعم للمساعدة'
		ELSE 
			SET @ErrorMessage = 'An Error has occurred, Please Sign In again or contact the support team for help'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	--------- FINAL APPROVE  ---------
	UPDATE RetailSalesInvoices
		SET DeliveryDate = GETDATE()
	WHERE ID = @OrderID
	
		--لاحقا يجب نقلها قبل الخطوة الاخيرة من عملية الشراء، نظرا لانه يجب تطبيق الخصم ، منتج اضافي الخ من مميزات  قبل اتمام الخطوة الاخيرة ليشاهدها العميل
	--------- APPLY PROMOTION  --------- ( Points  حاليا فقط لل )
	SELECT @CountPromotion = COUNT(ID)
		FROM RetailSalesInvoicePromotions
	WHERE RetailSalesInvoiceID = @OrderID
	 
	IF  ISNULL(@CountPromotion , 0) > 0 
	BEGIN 
		SELECT @LoyaltyPoints = SUM(TotalLoyaltyPoints)
			FROM RetailSalesInvoicePromotions
		WHERE RetailSalesInvoiceID = @OrderID
		
		
		UPDATE RetailSalesInvoices
			SET LoyaltyPoints = @LoyaltyPoints
		WHERE ID = @OrderID

		UPDATE SalesLoyaltyCards
			SET TotalPoints			= TotalPoints +  @LoyaltyPoints		,
				RemainingPoints		= RemainingPoints + @LoyaltyPoints	
		WHERE CustID = @CustID
		AND CardStatusID =  'Active'
		  
		--------- APPLY PROMOTION  --------- ( Points  حاليا فقط لل )
		INSERT INTO ManagAnnouncementUsers
		(CompanyID	, AnnouncementID	, UserID, CustUserID	, AnnouncementStatusID	, CreatedDate			, SeenDate	, ConfirmationDate	, Note			)
		SELECT 
		@CompanyID	, 1					, NULL	, @UserID		, 'Created'				, (SELECT GETDATE())	, NULL		, NULL				, DescriptionEn
			FROM RetailSalesInvoicePromotions
		WHERE RetailSalesInvoiceID = @OrderID
	END


	EXECUTE [dbo].[RetailSalesInvoices_Create] NULL , @OrderID ,@CompanyID , @UserID, 1
	EXECUTE [dbo].[RetailSalesInvoices_Print] NULL , @OrderID , @CompanyID , @UserID, 1



END



-- SQL_STORED_PROCEDURE API_CheckOut_Backup


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CheckOut_Backup] 
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @UserTime datetime, @Latitude DECIMAL(18,6) ,@Longitude DECIMAL(18,6), @zoom DECIMAL(18,6), @Barcode varchar(255)
AS
BEGIN
	DECLARE @AccountID				INT						DECLARE @BranchID					INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage			VARCHAR(MAX)			DECLARE @ReturnValue				VARCHAR(MAX)			DECLARE @UserMapUrl					varchar(MAX)
	DECLARE @AccountMapUrl			varchar(MAX)			DECLARE @DistanceVariance			DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus				VARCHAR(200)			DECLARE @AccountStatus				VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime				DATETIME				DECLARE @UserBranchValidation		BIT						DECLARE @CalendarID					INT											
	DECLARE @IssuedNote				varchar(MAX)			DECLARE @OverTimeMinutes			DATETIME				DECLARE @IssuedNote1				varchar(MAX)		
	DECLARE @IssuedNote2			varchar(MAX)			DECLARE @LeaveMinutes				DATETIME				DECLARE @IssuedNote3				varchar(MAX)
	DECLARE @IssuedFlag				BIT						DECLARE @UserHomeMapUrl				VARCHAR(MAX)			DECLARE @WorkAtHome					BIT
	DECLARE @UserHomeLatitude		DECIMAL(18,6)			DECLARE @UserHomeLongitude			DECIMAL(18,6)			DECLARE @UserHomezoom				DECIMAL(18,6)		
	DECLARE @AtHome					BIT						DECLARE @UserBranchMapUrl			varchar(MAX)			DECLARE @BranchMapUrl				VARCHAR(MAX)
	DECLARE @UserBranchLatitude		DECIMAL(18,6)			DECLARE @UserBranchLongitude		DECIMAL(18,6)			DECLARE @UserBranchzoom				DECIMAL(18,6)	
	DECLARE @BranchLatitude			DECIMAL(18,6)			DECLARE @BranchLongitude			DECIMAL(18,6)			DECLARE @NotUserBranchDescription	VARCHAR(200)		
	DECLARE @Branchzoom				DECIMAL(18,6)			DECLARE @AccountLatitude			DECIMAL(18,6)			DECLARE @AccountLongitude			DECIMAL(18,6)
	DECLARE @Accountzoom			DECIMAL(18,6)			DECLARE @AllowedDistanceVariance	DECIMAL(18,6)			DECLARE @CountUserBranch			INT					
	DECLARE @UserBranchID			INT						DECLARE @CountNotUserBranch			INT						DECLARE @NotUserBranchID			INT
	DECLARE @ErrorMassege			VARCHAR(200)
	DECLARE @DateName				VARCHAR(200)
	DECLARE @CalendarTransTypeID	INT						DECLARE @FromDate					DATETIME				DECLARE @ToDate						DATETIME
	DECLARE @StartTime				DATETIME				DECLARE @EndTime					DATETIME				DECLARE @CalendarTransID			INT
	DECLARE @Friday					BIT						DECLARE @Saturday					BIT						DECLARE @Sunday						BIT	
	DECLARE @Monday					BIT						DECLARE @Tuesday					BIT						DECLARE @Wednesday					BIT	
	DECLARE @Thursday				BIT						DECLARE @BreakFlag					BIT						
	DECLARE @UserStartTime			DATETIME				DECLARE @UserEndTime				DATETIME																
																

	SET @UserMapUrl	= '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE		= CONVERT(DATE,GETDATE())
	SET @DateName	= (SELECT DATENAME(W,(SELECT GETDATE())) )
	
---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.StatusID								, 
			@AccountStatus				= A.StatusID								,	 
			@ExpiryDate					= A.ExpiryDate								,
			@AccountID					= A.ID										,
			@CalendarID					= AU.CalendarID								,
			@UserBranchValidation		= ISNULL(AU.UserBranchValidation , 0 )		,
			@AllowedDistanceVariance	= ISNULL(A.AllowedDistanceVariance,0)		, 
			@UserHomeMapUrl				= AU.HomeMapUrl								,
			@WorkAtHome					= ISNULL(AU.WorkAtHome , 0) 
		FROM   AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE AU.ID = @UserID

----- ######### USER CALENDAR #########
	IF ISNULL(@CalendarID , 0 )  > 0 
	BEGIN
		DECLARE AccountUserCalendarTrans CURSOR FOR
			SELECT  CT.ID , CalendarTransTypeID , StartTime , EndTime  , FromDate, ToDate , Friday , Saturday , Sunday , Monday , Tuesday , Wednesday , Thursday , BreakFlag
				FROM AccountUserCalendarTrans CT
				LEFT JOIN AccountUserCalendars C ON C.ID = CT.CalendarID
				LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
			WHERE	C.AccountID	= @AccountID
				AND C.ID		= @CalendarID
				AND (FromDate	IS NOT NULL OR ToDate IS NOT NULL) 
				AND CONVERT(DATE, @DATE) BETWEEN CONVERT(DATE,FromDate ) AND  CONVERT(DATE,ToDate)
				AND ISNULL(CTT.BreakFlag , 0 ) = 0 
		
		OPEN AccountUserCalendarTrans
			
		FETCH NEXT FROM AccountUserCalendarTrans INTO	@CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime		, @FromDate		, @ToDate	 , 
														@Friday				, @Saturday					, @Sunday		, @Monday		, @Tuesday		, @Wednesday , 
														@Thursday			, @BreakFlag
		WHILE @@FETCH_STATUS = 0
		BEGIN
			 IF ISNULL(@Friday,0) = 0 AND @DateName = 'Friday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Saturday,0) = 0 AND @DateName = 'Saturday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Sunday,0) = 0 AND @DateName = 'Sunday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Monday,0) = 0 AND @DateName = 'Monday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Tuesday,0) = 0 AND @DateName = 'Tuesday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Wednesday,0) = 0 AND @DateName = 'Wednesday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Thursday,0) = 0 AND @DateName = 'Thursday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 	
		FETCH NEXT FROM AccountUserCalendarTrans INTO	 @CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime	, @FromDate		, @ToDate	 , 
														 @Friday			, @Saturday					, @Sunday		, @Monday	, @Tuesday		, @Wednesday , 
														 @Thursday			, @BreakFlag 
		END
		CLOSE AccountUserCalendarTrans
		DEALLOCATE AccountUserCalendarTrans
	END
	ELSE 
	BEGIN
		SET @ErrorMessage = 'You Are Not Assigned to Any Calendar which is valid for today , Please contact Your Account Manager'
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END

---- IF THERE IS NO DATE DEFINED AT TYPE (Example: Work ) 
	IF @UserEndTime IS NULL 
	BEGIN 
		SET @UserEndTime = (SELECT EndTime
								FROM AccountUserCalendarTrans CT
								LEFT JOIN AccountUserCalendars C ON C.ID = CT.CalendarID
								LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
							WHERE	C.AccountID	= @AccountID
								AND C.ID		= @CalendarID
								AND (FromDate	IS NULL AND ToDate IS NULL) 
								AND ISNULL(CTT.BreakFlag , 0 ) = 0 )
	END

--- ######### CHECK IF USER VALIDATION  ##########
	------VALIDATION(1): CHECK IF USER ACTIVE ------ 
	IF @UserStatus <> 'Active' 
	BEGIN
		SET @ErrorMessage = 'You Are Not Active, Please contact Your Account Manager'
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
	------ VALIDATION(2): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatus <> 'Active' 
	BEGIN
		SET @ErrorMessage = 'Your Account is Not Active, Please contact Your Account Manager'
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
	------ VALIDATION(3):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		SET @ErrorMessage = 'Your Account is Expired, Please contact The Administration Team'
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
	------ VALIDATION(4): CHECK IF BRANCH USER VALIDATION ------
	IF ISNULL(@UserBranchValidation , 0 ) = 1
	BEGIN
		SET @CountUserBranch = 0 
		
		SELECT @CountUserBranch = COUNT(ID)
			FROM AccountBranchUsers
		WHERE UserID = @UserID

		IF ISNULL(@CountUserBranch,0) = 0 
		BEGIN
			SET @ErrorMessage = 'You Can not Check-Out when User Branch Validation is On, While you are not assigned to any Branch, Please contact Account Manager'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

---- ######### USER LOCATION VALIDATION  #########
	---1) CHECK BRANCH THAT ASSIGNED To USER
	SET @CountUserBranch		= 0 

	SELECT @CountUserBranch		= COUNT(ID) 
		FROM AccountBranchUsers
	WHERE UserID = @UserID

	IF ISNULL(@CountUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranchUsers CURSOR FOR
			SELECT  B.ID ,  MapUrl 
				FROM AccountBranches B
				LEFT JOIN AccountBranchUsers BU ON  BU.BranchID = B.ID
			WHERE B.AccountID = @AccountID
			AND BU.UserID	  = @UserID
		
		OPEN AccountBranchUsers
			
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID , @UserBranchMapUrl 
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @UserBranchLatitude = ( SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"latitude":', @UserBranchMapUrl) + LEN('"latitude":'), 
							CHARINDEX(',"longitude":', @UserBranchMapUrl) 
							- CHARINDEX('"latitude":', @UserBranchMapUrl) - LEN('"latitude":')))

			SET @UserBranchLongitude = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"longitude":', @UserBranchMapUrl) + LEN('"longitude":'), 
							CHARINDEX(',"zoom":', @UserBranchMapUrl) 
							- CHARINDEX('"longitude":', @UserBranchMapUrl) - LEN('"longitude":')) )

			SET @UserBranchzoom = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"zoom":', @UserBranchMapUrl) + LEN('"zoom":'), 
							CHARINDEX('}', @UserBranchMapUrl) 
							- CHARINDEX('"zoom":',@UserBranchMapUrl) - LEN('"zoom":')))
			
			SET @DistanceVariance = 0
			SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserBranchLatitude, @Latitude, @UserBranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = @UserBranchID
				INSERT INTO TEST
				(ReturnValue , BranchID , Note ) 
				VALUES 
				(@DistanceVariance , @BranchID , 'CHECK BRANCH THAT ASSIGNED To USER') 
			END
		
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID, @UserBranchMapUrl 
		 
		END
		CLOSE AccountBranchUsers
		DEALLOCATE AccountBranchUsers
	END

	---2) CHECK USER HOME MAP URL 
	IF @WorkAtHome = 1 
	BEGIN
		IF ISNULL(@UserHomeMapUrl , '' ) = ''
		BEGIN
			SET @ErrorMessage = 'Admin Should define your home location Since Work at home Feature is Allowed to you. Please contact The Administration Team  '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE 
		BEGIN
			SET @UserHomeLatitude = ( SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"latitude":', @UserHomeMapUrl) + LEN('"latitude":'), 
									CHARINDEX(',"longitude":', @UserHomeMapUrl) 
									- CHARINDEX('"latitude":', @UserHomeMapUrl) - LEN('"latitude":')))

			SET @UserHomeLongitude = (SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"longitude":', @UserHomeMapUrl) + LEN('"longitude":'), 
									CHARINDEX(',"zoom":', @UserHomeMapUrl) 
									- CHARINDEX('"longitude":', @UserHomeMapUrl) - LEN('"longitude":')) )

			SET @UserHomezoom = (SELECT SUBSTRING(@UserHomeMapUrl, 
								CHARINDEX('"zoom":', @UserHomeMapUrl) + LEN('"zoom":'), 
								CHARINDEX('}', @UserHomeMapUrl) 
								- CHARINDEX('"zoom":',@UserHomeMapUrl) - LEN('"zoom":')))

			SET @DistanceVariance = 0
			SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserHomeLatitude, @Latitude, @UserHomeLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = 0
				SET @AtHome = 1 
				INSERT INTO TEST
				(ReturnValue , BranchID , Note ) 
				VALUES 
				(@DistanceVariance , @BranchID ,'CHECK USER HOME MAP URL' ) 
			END
		END
	END
	---3) CHECK BRANCH THAT NOT ASSIGNED To USER
	SET @CountNotUserBranch		= 0 

	SELECT  @CountNotUserBranch		= COUNT(B.ID) 
		FROM AccountBranches B
		LEFT JOIN (SELECT ID, BranchID FROM AccountBranchUsers WHERE UserID = @UserID)BU ON BU.BranchID = B.ID
	WHERE B.AccountID = @AccountID
	AND BU.ID IS NULL

	IF ISNULL(@CountNotUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranches CURSOR FOR
			SELECT  B.ID ,  MapUrl , B.DescriptionEn
				FROM AccountBranches B
				LEFT JOIN (SELECT ID, BranchID FROM AccountBranchUsers WHERE UserID = @UserID)BU ON BU.BranchID = B.ID
			WHERE B.AccountID = @AccountID
			AND BU.ID IS NULL
		
		OPEN AccountBranches
			
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescription
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF ISNULL(@BranchMapUrl , '' ) <> '' 
			BEGIN
				SET @BranchLatitude = ( SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"latitude":', @BranchMapUrl) + LEN('"latitude":'), 
								CHARINDEX(',"longitude":', @BranchMapUrl) 
								- CHARINDEX('"latitude":', @BranchMapUrl) - LEN('"latitude":')))

				SET @BranchLongitude = (SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"longitude":', @BranchMapUrl) + LEN('"longitude":'), 
								CHARINDEX(',"zoom":', @BranchMapUrl) 
								- CHARINDEX('"longitude":', @BranchMapUrl) - LEN('"longitude":')) )

				SET @Branchzoom = (SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"zoom":', @BranchMapUrl) + LEN('"zoom":'), 
								CHARINDEX('}', @BranchMapUrl) 
								- CHARINDEX('"zoom":',@BranchMapUrl) - LEN('"zoom":')))
				
				SET @DistanceVariance = 0
				SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@BranchLatitude, @Latitude, @BranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID	 = @NotUserBranchID
					SET @IssuedNote1	 = 'User Signed From Branch '+ @NotUserBranchDescription +' that Not Assigned to him'
					INSERT INTO TEST
					(ReturnValue , BranchID , Note) 
					VALUES 
					(@DistanceVariance , @BranchID , 'CHECK BRANCH THAT NOT ASSIGNED To USER') 
				END
			END
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID, @BranchMapUrl , @NotUserBranchDescription
		 
		END
		CLOSE AccountBranches
		DEALLOCATE AccountBranches
	END

	---4) CHECK BRANCH VALIDATION CONTROL FOR USER
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
		AND ISNULL(@UserBranchValidation	, 0		)	= 1
	BEGIN 
		SET @ErrorMassege	= 'You Can not Check-Out out Of Your Account Branches'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

	---5) If There is no control at Branch Validation 
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
	BEGIN 
		SET @IssuedNote3 = 'You Checked-Out outside of Your Account Branch locations'
	END

	--INSERT INTO TEST
	--(BranchID,  Note) 
	--VALUES 
	--(11112, CONVERT(VARCHAR(20), @UserEndTime))

---- ######### CHECK ISSUES #########
---(1) IF USER CHECKED Out BEFORE START TIME 
	IF CONVERT(TIME,@UserTime)  > CONVERT(TIME, @UserEndTime )
	BEGIN
		SET @OverTimeMinutes = DATEDIFF(MINUTE,@UserTime , @UserEndTime)

		SET @IssuedNote2 = 'OverTime Minutes =' + CONVERT(VARCHAR(200),@OverTimeMinutes) 
	END
---(2) IF USER CHECKED Out AFTER START TIME 
	IF CONVERT(TIME,@UserTime)  < CONVERT(TIME, @UserEndTime )
	BEGIN
		SET @LeaveMinutes = DATEDIFF(MINUTE,@UserTime , @UserEndTime)

		SET @IssuedNote2 = 'Leave Minutes =' + CONVERT(VARCHAR(200),CONVERT(TIME,@LeaveMinutes) )

		INSERT INTO TEST
		(BranchID,  Note) 
		VALUES 
		(11111, @IssuedNote2)  
	END

---- ######### INSERT AT User Logs #########
	SET @TransTime = DATEDIFF (Minute , @DATE , @UserTime)
	SET @IssuedNote = ISNULL(@IssuedNote1,'') + '' + ISNULL(@IssuedNote2,'') + '' + ISNULL(@IssuedNote3,'')

	IF ISNULL(@IssuedNote1 , '' ) <> ''
	OR ISNULL(@IssuedNote2 , '' ) <> ''
	OR ISNULL(@IssuedNote3 , '' ) <> ''
	BEGIN 
		SET @IssuedFlag = 1
	END

	INSERT INTO AccountUserLogs
	( CompanyID		, AccountID		, BranchID		, UserID		, CheckType		, UserTime		, 
	  ServerTime	, TransTime		, MapUrl		, AtHome		, IssueFlag		, IssueNote		)
	VALUES 
	(@CompanyID		, @AccountID	, @BranchID		, @UserID		, 'CheckOut'		, @UserTime		, 
	 @DATE			, @TransTime	, @UserMapUrl	, @AtHome		, @IssuedFlag	, @IssuedNote	)

END



-- SQL_STORED_PROCEDURE API_CheckUserData


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CheckUserData] 
	 @CompanyID INT, @LanguageID INT,  @UserID INT , @DeviceMacAddress VARCHAR(250)
AS
BEGIN
	DECLARE @AllowGPS					BIT
	
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ReturnValue				VARCHAR(100)
	DECLARE @AccountAllowOffline		BIT
	DECLARE @UserAllowOffline			BIT
	DECLARE @AccountID					INT
	DECLARE @BranchID					INT
	DECLARE @DATE						DATETIME
	DECLARE @ExpiryDate					DATETIME
	DECLARE @ReturnedMsg				VARCHAR(200)
	DECLARE @UserStatus					VARCHAR(200)
	DECLARE @AccountStatus				VARCHAR(200)
	DECLARE @DeviceUserStatus			VARCHAR(200)
	
	SET @DATE = GETDATE() 

	SELECT  @UserStatus				= AU.StatusID	 , 
			@AccountStatus			= A.StatusID	 ,	 
			@DeviceUserStatus		= AUD.StatusID	 ,
			@AccountAllowOffline	= A.AllowOffline , 
			@UserAllowOffline		= AU.AllowOffline ,
			@ExpiryDate				= A.ExpiryDate
		FROM   AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
			LEFT JOIN AccountUserDevices AUD ON AUD.UserID = AU.ID
	WHERE AU.ID = @UserID
	AND AUD.DeviceMacAddress = DeviceMacAddress

--- ######### CHECK IF USER ACTIVE ##########
	IF @UserStatus <> 'Active' 
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg = 'Your User is Not Active, Please contact Your  Manager'
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg = 'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
		END
	END
	
---- ######### CHECK IF ACCOUNT ACTIVE  #########
	IF @AccountStatus <> 'Active' 
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg = 'Your Manager Account is Not Active, Please contact The Administration Team'
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
		END
	END

---- ######### CHECK IF ACCOUNT Expired  #########
	IF CONVERT(DATE,@ExpiryDate) < CONVERT(DATE,@DATE)
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg = 'Your Manager Account is Expired, Please contact The Administration Team'
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
		END
	END

---- ######### CHECK IF USER DEVICE IS CONFIRMED  #########
	IF @DeviceUserStatus <> 'Confirmed' 
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg = 'This Device is not Confirmed, Please contact Your Manager'
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg = 'جهاز المستخدم الخاص بك غير مفعل، يرجى التواصل مع الادارة'
		END
	END


--- ######### ERROR MSG VALUE ##########
	--SET @ErrorMassege = 'ErrorMassege:'+ @ReturnedMsg

	--SET  @ReturnValue = @ErrorMassege

	SELECT @ReturnedMsg
	RETURN
	
END



-- SQL_STORED_PROCEDURE API_CheckUserDeviceValidity


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CheckUserDeviceValidity] 
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @DeviceID VARCHAR(250), @DeviceType  VARCHAR(250), @DeviceMacAddress VARCHAR(250)
AS
BEGIN
	DECLARE @AccountID					INT
	DECLARE @BranchID					INT
	DECLARE @DATE						DATETIME
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ReturnedMsg				VARCHAR(200)
	DECLARE @MapUrl						varchar(MAX)
	DECLARE @AccountMapUrl				varchar(MAX)
	DECLARE @UserDeviceID				INT
	DECLARE @Count						INT
	DECLARE @NewDeviceID				INT
	DECLARE @UserDeviceStatus			varchar(250)
	

---- ######### FETCH DATA FROM User #########
	SELECT @AccountID			= AccountID								
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE AU.ID = @UserID


---- ######### CHECK IF DEVICE IS CONFIERMED OR ONHOLD #########
	SELECT @UserDeviceID = ID 
		FROM AccountUserDevices
	WHERE DeviceMacAddress	= @DeviceMacAddress
	AND DeviceID			= @DeviceID
	AND UserID				= @UserID
	 
	IF ISNULL(@UserDeviceID,0) > 0 
	BEGIN
		SELECT @Count = COUNT(ID)
			FROM AccountUserDevices
		WHERE ID		= @UserDeviceID
		AND StatusID	IN( 'OnHold' , 'Deleted' , 'Blocked')

		IF ISNULL(@Count,0) > 0
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ReturnedMsg	= 'Sorry! This Device is not Confirmed , Please contact Administration Team' 
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ReturnedMsg	= 'عذراً! هذا الجهاز غير مفعل ، يرجى التواصل مع فريق الادارة' 
			END

			SELECT @ReturnedMsg
			RETURN 
		END
	END

	IF ISNULL(@UserDeviceID,0) = 0  
	BEGIN

		INSERT INTO AccountUserDevices
			( CompanyID		, UserID		, StatusID	, DeviceType	, DeviceMacAddress , DeviceID)
		VALUES
			( @CompanyID	, @UserID		, 'OnHold'	, @DeviceType	, @DeviceMacAddress , @DeviceID)

		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg	= 'Please Wait the Administartion Team to Confirm your device, Thanks' 
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg	= 'يرجى التواصل مع الادارة لاعتماد جهازك' 
		END

		SELECT @ReturnedMsg
		RETURN 
		
	END
END



-- SQL_STORED_PROCEDURE API_CheckUserPassword

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CheckUserPassword] 
	 @CompanyID INT, @LanguageID INT,  @UserID INT , @Password varchar(100)
AS
BEGIN
	DECLARE @Source								VARCHAR(255)	
	DECLARE @ID									INT		
	DECLARE @ErrorMassege						VARCHAR(200)
	DECLARE @ApplicationID						INT
	DECLARE @ApplicationSource					VARCHAR(250)
	DECLARE @CountID							INT
	DECLARE @TIME								DATETIME
	DECLARE @CustID								INT
	DECLARE @ActiveCustID						INT
	DECLARE @CustomerNameEn						VARCHAR(250)
	DECLARE @CustomerNameAr						VARCHAR(250)
	DECLARE @UserPassword						varchar(100)

--- ######### CHECK PASSWORD ##########
	SELECT @UserPassword = Password 
		FROM  CustomersUser
	WHERE ID		= @UserID	

	SELECT @TIME = CONVERT(VARCHAR(8),GETDATE(),108)

	IF @UserPassword <> @Password 
	BEGIN
		INSERT INTO GenUserLogs
		(  Status	, GenUserID	, ApplicationSource		, AppID			, LogInTime		, LogInNote, LogOutTime, TriedPassword)
		VALUES 
		( 'LogIn'	, @UserID		, 'TrioPlaza'			, NULL			, @TIME			, NULL		, NULL		, @Password			) 
		
		IF @LanguageID = 1 
		BEGIN 
			SET @ErrorMassege	= 'Password is not Correct ...'
		END
		ELSE IF @LanguageID = 2  
		BEGIN
			SET @ErrorMassege	= '...كلمة المرور غير صحيحة'
		END
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	
	ELSE 
		BEGIN
		INSERT INTO GenUserLogs
		(  Status	, GenUserID		, ApplicationSource		, AppID			, LogInTime		, LogInNote, LogOutTime, TriedPassword)
		VALUES 
		( 'LogIn'	, @UserID			, 'TrioPlaza'			, NULL			, @TIME			, NULL		, NULL		, NULL			)

		SELECT convert(varchar, 'Login Successfully')
		RETURN
	END

END



-- SQL_STORED_PROCEDURE API_CmsCreateSubscriber



-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CmsCreateSubscriber] 
	@CompanyID		INT				, @LanguageID		INT				, @FullName			varchar(50)	,
	@CompanyName	varchar(50)		, @Email			varchar(50)		, @Phone			varchar(50)	,
	@SourceNote		varchar(255)
AS
BEGIN

	DECLARE @ErrorMessage		VARCHAR(250)

	IF  ISNULL( @FullName , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال الاسم' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert your name' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	IF  ISNULL( @Email , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال البريد الالكتروني' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert your Email' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	IF  ISNULL( @Phone , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال رقم الهاتف' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert your Mobile' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END

	INSERT INTO dbo.CmsSubscribers
	(
		CompanyID		,FullName		,EmailAddress	,Mobile		,
		CompanyName		,CreatedDate	,SourceNote				
	)
	VALUES
	(
		@CompanyID		,@FullName		,@Email			,@Phone		,
		@CompanyName	,GETDATE()		,@SourceNote				
	)

END



-- SQL_STORED_PROCEDURE API_CmsProductCoupons_Check




-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CmsProductCoupons_Check] 
	@CompanyID		INT			 , @LanguageID		INT			, @CouponCode	varchar(50)		, @AccountID		INT
  
AS
BEGIN

	DECLARE @CouponStatusID			VARCHAR(255)
	DECLARE @CouponID				VARCHAR(50)
	DECLARE @OneUsePerAccount		BIT
	DECLARE @LimitNumberOfUse		INT
	DECLARE @ExpiryDate				DATE
	DECLARE @CouponCodeNo			INT
	DECLARE @DateNow				DATETIME
	DECLARE @Accounts				VARCHAR(255)
	DECLARE @IDAccount				INT
	DECLARE @RemainingAmount		DECIMAL(18, 6)
	DECLARE @DiscountPercentage		DECIMAL(18, 6)
	DECLARE @ErrorMessage			VARCHAR(250)
	
	SET @DateNow=CONVERT(DATE,GETDATE())

	 IF  ISNULL( @AccountID , 0 ) = 0
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='الرجاء تسجيل الدخول' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Plaese login ' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	 IF  ISNULL( @CouponCode , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال القسيمة الشرائيه' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert Coupon Number' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	ELSE
	BEGIN

		SELECT	CompanyID, CouponPrintingID, CouponStatusID, 
				Barcode, ExpiryDate, CouponPriceAmount, 
				ChargeAmount, UsedAmount, RemainingAmount, 
				CurrencyID, MainCurrencyID, ExchangeRate, 
				MainCurrencyChargeAmount, MainCurrencyCouponPriceAmount, SiteID, 
				StoreID, UserID, EmpID, CreatedUser, CreatedDate
			FROM SalesCoupons

		SELECT *
			FROM SalesCouponStatus

		 SELECT @CouponID = ID  ,
				@CouponStatusID = CouponStatusID ,
				--@Active = Active ,
				--@LimitNumberOfUse=LimitNumberOfUse,
				@ExpiryDate = CONVERT(DATE,ExpiryDate ),
				--@Accounts=Accounts,
				@RemainingAmount = RemainingAmount,
				@DiscountPercentage= RemainingAmount / 100
			FROM SalesCoupons 
		WHERE Barcode = @CouponCode

		IF  ISNULL( @CouponID ,0 ) = 0
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage ='القسيمة الشرائية غير موجوده' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Coupon is not found' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END

		 IF  @CouponStatusID <> 'Available'
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage ='القسيمة الشرائية غير متاحة' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Coupon is not Available ' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END

		--IF  ISNULL( @FromDate , 0 ) = 0
		--BEGIN
		--	IF @LanguageID = 2
		--	BEGIN
		--		SET @ErrorMessage =' القسيمة الشرائية منتهية الصلاحية' 	
		--		RAISERROR (@ErrorMessage, 18, 1)
		--		RETURN
		--	END

		--	SET @ErrorMessage ='Coupon is expired ' 	
		--	RAISERROR (@ErrorMessage, 18, 1)
		--	RETURN

		--END
		
		IF @DateNow > @ExpiryDate 
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =' القسيمة الشرائية منتهية الصلاحية' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Coupon is expired' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END

		--IF  ISNULL( @Accounts ,'' ) != ''
		--BEGIN		
		--	SELECT @IDAccount= ID
		--		FROM ConvertFromStringToIntArray(@Accounts)
		--	WHERE ID IN(@AccountID) 

		--	IF  ISNULL( @IDAccount , 0 ) = 0
		--	BEGIN
		--		IF @LanguageID = 2
		--		BEGIN
		--			SET @ErrorMessage =' القسيمة الشرائية غير تابعة لهذا الحساب' 	
		--			RAISERROR (@ErrorMessage, 18, 1)
		--			RETURN
		--		END

		--		SET @ErrorMessage ='Coupon for not this accounts ' 	
		--		RAISERROR (@ErrorMessage, 18, 1)
		--		RETURN

		--	END

		--END

		-- SELECT @CouponCodeNo = COUNT(CouponID) 		
		--	FROM SalesCouponLogs 
		--WHERE CouponID = @CouponID

		--IF  ISNULL( @CouponCodeNo ,0 ) > @LimitNumberOfUse
		--BEGIN
		--	IF @LanguageID = 2
		--	BEGIN
		--		SET @ErrorMessage ='القسيمة الشرائية لعدد محدود من الاستخدام' 	
		--		RAISERROR (@ErrorMessage, 18, 1)
		--		RETURN
		--	END

		--	SET @ErrorMessage ='Coupon for limit number of use ' 	
		--	RAISERROR (@ErrorMessage, 18, 1)
		--	RETURN

		--END

	END

	SELECT	@CouponID CouponID,@RemainingAmount RemainingAmount,@DiscountPercentage DiscountPercentage			
	RETURN
	

END



-- SQL_STORED_PROCEDURE API_CmsProposalTrans_Create



-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
CREATE PROCEDURE[dbo].[API_CmsProposalTrans_Create] 
	@CompanyID		INT			, @LanguageID			INT				, @ProposalID			INT		, @PackageElementID INT	,
	@Qty			INT			, @PaymentPlanID		INT				, @PackageID			INT
AS
BEGIN

	DECLARE @ErrorMessage			VARCHAR(250)
	DECLARE @Price					decimal(18, 5)
	DECLARE @TotalAmount			decimal(18, 5)
	DECLARE @DiscountAmount			decimal(18, 5)
	DECLARE @NetTotal				decimal(18, 5)
	DECLARE @DiscountPercentage		decimal(18, 5)
	DECLARE @TotalProposal		    decimal(18, 5)
	DECLARE @DiscountProposal		decimal(18, 5)
	DECLARE @NetTotalProposal		decimal(18, 5)
	DECLARE @IDProposal				INT
	DECLARE @IDPackageElement		INT
	DECLARE @IDElement				INT
	DECLARE @IDCategory				INT
	DECLARE @IDPaymentsPlan			INT
	DECLARE @NumberMounthes			INT
	DECLARE @PaymentPlans			varchar(500)
	


	
	IF  ISNULL( @PackageElementID , 0 ) = 0
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='العنصر غير موجود' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Element is not found' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	ELSE
	BEGIN
		 SELECT @IDPackageElement=ID ,@IDCategory=CategoryID
			 FROM PortalProductElements
			 WHERE ID=@PackageElementID

		 IF  ISNULL( @IDPackageElement ,0 ) = 0
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage ='العنصر غير موجود' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Element is not found' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END

	END
	IF  ISNULL( @ProposalID , 0 ) = 0
	BEGIN
		
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='الاقتراح غير معرف' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Proposal is not found' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	ELSE
	BEGIN
		 SELECT @IDProposal=ID
			FROM PortalProductProposals
		WHERE ID = @ProposalID

		 IF  ISNULL( @IDProposal ,0 ) = 0
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage ='الاقتراح غير معرف' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Proposal is not found' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END
	END	
	BEGIN

		SELECT @PaymentPlans=PaymentPlans
			FROM PortalProductCategories
		WHERE ID=@IDCategory

		SELECT @IDPaymentsPlan= ID
			FROM ConvertFromStringToIntArray(@PaymentPlans)
		WHERE ID IN(@PaymentPlanID) 

	IF  ISNULL( @IDPaymentsPlan ,0 ) = 0
		BEGIN
			SELECT @Price=Price,
				   @IDElement=ID
				FROM PortalProductPackageElements
				WHERE ElementID=@PackageElementID and PackageID=@PackageID

			SET @TotalAmount= @Price * @Qty
			SET @DiscountAmount= @TotalAmount * 0
			SET @NetTotal = @TotalAmount - @DiscountAmount
		END
	ELSE
		BEGIN
			SELECT @DiscountPercentage=DiscountPercentage,
					@NumberMounthes=NumberOfMonths		
				FROM PortalProductPaymentPlans
			WHERE ID=@IDPaymentsPlan

			SELECT @Price=Price	,
				   @IDElement=ID
				FROM PortalProductPackageElements
			WHERE ElementID=@PackageElementID and PackageID=@PackageID

			SET @TotalAmount= @Price * @Qty * @NumberMounthes
			SET @DiscountAmount= @TotalAmount * (@DiscountPercentage/100)
			SET @NetTotal = @TotalAmount - @DiscountAmount

		END
	END

	INSERT INTO dbo.PortalProductProposalTrans
	(
		CompanyID	,DescriptionEn	,ProposalID				,PackageElementID	,Price			,
		Qty			,TotalAmount	,DiscountPercentage		,DiscountAmount		,NetTotal
	)
	VALUES
	(
		@CompanyID	,NULL			,@ProposalID			,@IDElement			,@Price			,
		@Qty		,@TotalAmount	,@DiscountPercentage	,@DiscountAmount	,@NetTotal
	)



	SELECT @TotalProposal=SUM(TotalAmount)
		FROM  PortalProductProposalTrans
	WHERE ProposalID=@ProposalID

	SELECT @DiscountProposal=SUM(DiscountAmount)
		FROM  PortalProductProposalTrans
	WHERE ProposalID=@ProposalID

	SELECT @NetTotalProposal=SUM(NetTotal)
		FROM  PortalProductProposalTrans
	WHERE ProposalID=@ProposalID

   UPDATE dbo.PortalProductProposals
   SET
      TotalAmount				= @TotalProposal		,
      TotalTransDiscount		= @DiscountProposal		,
      TotalAfterTransDiscount	= @NetTotalProposal		,
	  PackageID					= @PackageID			,
	  PaymentPlanID				= @PaymentPlanID
   WHERE ID=@ProposalID

END



-- SQL_STORED_PROCEDURE API_CmsSignIn




-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CmsSignIn] 
	@CompanyID		INT			 , @LanguageID		INT				, @Email	varchar(255)	, @Password		nvarchar(50)	,	
    @BrowserName	varchar(255) , @BrowserVersion	varchar(255)		
	
AS
BEGIN

	DECLARE @UserID				INT
	DECLARE @AccountID			INT
	DECLARE @ErrorMessage		VARCHAR(250)
	DECLARE @UserPassword		nvarchar(50)
	


	 IF  ISNULL( @Password , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال الرقم السري' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert your Password' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	ELSE IF  ISNULL( @Email , '' ) = ''
	BEGIN
		
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='البريد الالكتروني غير معرف' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Email is not found' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	ELSE
	BEGIN
		 SELECT @UserPassword = PASSWORD ,
				@UserID = ID			 ,
				@AccountID=TrioUserID
			FROM GenUsers
		WHERE Email = @Email

		 IF  ISNULL( @UserID ,0 ) = 0
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage ='المستخدم غير موجود' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='User is not found' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END

		IF  ISNULL( @Password , '' ) != @UserPassword
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =' الرقم السري غير صحيح' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Password not correct' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END

		INSERT INTO dbo.GenUserLogs
		(
			CompanyID , GenUserID , ApplicationSource	, AppID				, LogInNote
		)
		VALUES
		(
			@CompanyID , @UserID , @BrowserName			, @BrowserVersion	, ''
		)

		SELECT  @UserID USERID ,@AccountID AccountID
		RETURN

	END
END



-- SQL_STORED_PROCEDURE API_CmsSubmitContactUs
-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CmsSubmitContactUs] 
	@CompanyID		INT			, @LanguageID		INT			, @ContactName	varchar(50)	,
	@CompanyName	varchar(50)	, @Email			varchar(50)	, @Phone		varchar(50)	,
	@ContactMessage	varchar(255)
AS
BEGIN

	DECLARE @ErrorMessage		VARCHAR(250)

	IF  ISNULL( @ContactName , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال الاسم' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert your name' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END

	INSERT INTO CmsContactUs
	(	CompanyID	,MessageStatus		,ContactName	,CompanyName	,Email		,
		Phone		,ContactMessage		,ActionNote		,CreatedDate	,ClosedDate
	)
     VALUES
	(	@CompanyID	,'Created'			,@ContactName	, @CompanyName	, @Email	,
		@Phone		,@ContactMessage	, NULL			, GETDATE()		, NULL 
	)

END



-- SQL_STORED_PROCEDURE API_CmsSubmitProposals



-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_CmsSubmitProposals]
	@CompanyID		INT			, @LanguageID		INT				, @UserName			VARCHAR(50)	,
	@CompanyName	VARCHAR(50)	, @Email			VARCHAR(50)		, @Phone			VARCHAR(50)	,
	@UserID			INT			, @PartnerID		INT				, @ProductID		INT
	
	
AS
BEGIN

	DECLARE @ProposalID		    INT
	DECLARE @IDUser				INT
	DECLARE @AccountID			INT
	DECLARE @IDPartner			INT
	DECLARE @CurrencyID			VARCHAR(50)	
	DECLARE @ErrorMessage		VARCHAR(250)

	


	IF  ISNULL( @UserID , 0 )! = 0
	BEGIN
			 SELECT @IDUser = ID ,
					@AccountID = TrioUserID,
					@UserName=UserName,
					@Phone=Mobile,
					@Email=Email
				FROM GenUsers
			WHERE ID = @UserID
			
			 IF  ISNULL( @IDUser ,0 ) = 0
			BEGIN
				IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage ='المستخدم غير موجود' 	
					RAISERROR (@ErrorMessage, 18, 1)
					RETURN
				END

				SET @ErrorMessage ='User is not found' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN

			END

			SELECT @CompanyName=DescriptionEn 
				FROM PortalAccounts
			WHERE ID = @AccountID
	END	
	Else
	BEGIN
		IF  ISNULL( @UserName , '' ) = ''
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage ='يجب ادخال الاسم' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Must be insert your name' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END	
	END

	IF  ISNULL( @PartnerID , 0 ) != 0
		BEGIN

			SELECT @IDPartner=ID
				FROM PortalAccounts
			WHERE ID=@PartnerID

			IF  ISNULL( @IDPartner , 0 ) = 0
			BEGIN
				IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage ='الرمز غير موجود' 	
					RAISERROR (@ErrorMessage, 18, 1)
					RETURN
				END

				SET @ErrorMessage ='Partner code is not found' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN

			END

		END
	IF  ISNULL( @ProductID , 0 ) != 0
	BEGIN
			SELECT @CurrencyID=CurrencyID
				FROM PortalProducts
			WHERE ID=@ProductID
	END


	INSERT INTO dbo.PortalProductProposals
	(
		CompanyID				,AccountID					,ProductID		,PartnerID		,PackageID			,PaymentPlanID		,
		UserName				,UserEmail					,UserMobile		,CompanyNameEn	,CompanyNameAr		,TotalAmount		,
		TotalTransDiscount		,TotalAfterTransDiscount	,TaxPercentage	,TaxAmount		,TotalAfterTax		,CurrencyID			,
		Note					,CreatedUser				,CreatedDate
	)
	VALUES
	(
		@CompanyID				,@AccountID					,@ProductID		,@PartnerID		,Null				,Null				,
		@UserName				,@Email						,@Phone			,@CompanyName	,@CompanyName		,Null				,
		Null					,Null						,Null			,Null			,Null				,@CurrencyID		,
		Null					,Null						,GETDATE()
	)

	SET		@ProposalID = SCOPE_IDENTITY()
	SELECT	@ProposalID ProposalID
	RETURN
END



-- SQL_STORED_PROCEDURE API_CmsSubscriptionCreate




-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
CREATE PROCEDURE[dbo].[API_CmsSubscriptionCreate] 
	@CompanyID		INT			, @LanguageID		INT			, @UserID			INT		, @CouponID		INT		,
	@ProductID		INT			, @PackageID		INT			, @PaymentPlanID	INT
AS
BEGIN

	DECLARE @UserName		    nvarchar(250)
	DECLARE @Email				VARCHAR(250)
	DECLARE @Mobile				VARCHAR(50)
	DECLARE @AccountID			INT
	DECLARE @CurrencyID			VARCHAR(50)	
	DECLARE @ErrorMessage		VARCHAR(250)
	DECLARE @SubscriptionID		INT
	DECLARE @NumberOfDays		INT
	DECLARE @NumberOfMonths		INT
	DECLARE @EndDate			date
	

	IF  ISNULL( @UserID , 0 ) = 0
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='المستخدم غير موجود' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='User is not found' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END

	IF  ISNULL( @PaymentPlanID , 0 ) = 0
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='لم يتم تعريف خطة العمل' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Plan work is not defiend' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	ELSE
	BEGIN
		SELECT @NumberOfDays=NumberOfDays,
				@NumberOfMonths=NumberOfMonths
			FROM CashPaymentTerms
		WHERE ID=@PaymentPlanID
		IF  ISNULL( @NumberOfDays , 0 ) != 0
		BEGIN
			SET @EndDate=DATEADD(DAY,@NumberOfDays, GETDATE())
			--GETDATE() will replace by start date 
		END
		ELSE
		BEGIN
			SET @EndDate=DATEADD(month,@NumberOfMonths, GETDATE())
			--GETDATE() will replace by start date 
		END

	END

	--SELECT @CurrencyID=CurrencyID
	--	FROM InvProductClassifications
	--WHERE ID=@ProductID

	SELECT  @UserName=UserName,
			@Email=Email,
			@Mobile=Mobile,
			@AccountID=TrioUserID
		FROM    GenUsers
	  WHERE ID=@UserID

	begin tran

	INSERT INTO dbo.CustSubscriptions
	(
		CompanyID					,CustID					,ProductID				,SalesPackageTypeID	,PaymentTermID			,SubscriptionStatusID		,
		Description					,ServerName				,SQLServerName			,ServerCode			,DomainName				,ServerWebLink				,
		LastActivationDate			,StartDate				,EndDate				,TotalAmount		,TotalTransDiscount		,TotalAfterTransDiscount	,
		CouponDiscountPercentage	,CouponDiscountAmount	,TotalAfterDiscount		,TaxPercentage		,TaxAmount				,TotalAfterTax				,
		CurrencyID					,MaxActiveApps			,TrioTracerURL			,TrioLogisticsURL	,TrioPlazaURL			,TrioPOSURL					,
		Note						,CreatedUser			,CreatedDate
	)
	VALUES
	(
		@CompanyID					,@AccountID				,@ProductID				,@PackageID			,@PaymentPlanID			,'NEW'		,
		@UserName					,NULL					,NULL					,NULL				,NULL					,NULL		,
		NULL						,GETDATE()				,@EndDate				,NULL				,NULL					,NULL		,
		NULL						,NULL					,NULL					,NULL				,NULL					,NULL		,
		@CurrencyID					,NULL					,NULL					,NULL				,NULL					,NULL		,
		NULL						,NULL					,GETDATE()
	)

	SET		@SubscriptionID = SCOPE_IDENTITY()

	IF  ISNULL( @CouponID , 0 ) != 0
	BEGIN
		
		INSERT INTO SalesCouponLogs
	(

		CompanyID		,TransDate				,CouponID			,UserID					,ReferenceTableRecordID

	)
	VALUES
	(
		@CompanyID		,GETDATE()				,@CouponID			,@AccountID				,@SubscriptionID
	)

	END

	commit;
	SELECT (SELECT	@SubscriptionID SubscriptionID for json Path)
	RETURN
END



-- SQL_STORED_PROCEDURE API_CmsSubscriptionTrans_Create




-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
CREATE PROCEDURE[dbo].[API_CmsSubscriptionTrans_Create] 
	@CompanyID		INT			, @LanguageID			INT				, @SubscriptionID		INT		,@PackageElementID	INT		,
	@Qty			INT			, @PaymentPlanID		INT				, @PackageID			INT		,@CouponID			INT		
AS
BEGIN

	DECLARE @ErrorMessage					VARCHAR(250)
	DECLARE @Price							decimal(18, 5)
	DECLARE @TotalAmount					decimal(18, 5)
	DECLARE @DiscountAmount					decimal(18, 5)
	DECLARE @NetTotal						decimal(18, 5)
	DECLARE @DiscountPercentage				decimal(18, 5)
	DECLARE @Amt							decimal(18, 5)
	DECLARE @IDSubsription					INT
	DECLARE @IDPackageElement				INT
	DECLARE @IDCategory						INT
	DECLARE @IDPaymentsPlan					INT
	DECLARE @IDCoupon						INT	
	DECLARE @PaymentTerms					varchar(500)
	DECLARE @NumberMounthes					INT
	DECLARE @CouponMaximumDiscountAmount	DECIMAL(18, 6)
	DECLARE @CouponDiscountPercentage		DECIMAL(18, 6)
	DECLARE @SubTotalAmount					DECIMAL(18, 6)
	DECLARE @SubTotalTransDiscount			DECIMAL(18, 6)
	DECLARE @SubTotalAfterTransDiscount		DECIMAL(18, 6)
	DECLARE @SubTotalAfterDiscount			DECIMAL(18, 6)
	
	
	IF  ISNULL( @PackageElementID , 0 ) = 0
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='العنصر غير موجود' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Element is not found1' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	ELSE
	BEGIN
		 SELECT @IDPackageElement=ID ,@IDCategory=ProductCategoryID
			 FROM InvProducts
			 WHERE ID=@PackageElementID

		 IF  ISNULL( @IDPackageElement ,0 ) = 0
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage ='العنصر غير موجود' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Element is not found2' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END

	END
	IF  ISNULL( @SubscriptionID ,0 ) = 0
	BEGIN
		
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='الاشتراك غير معرف' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Subscription is not found3' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	ELSE
	BEGIN
		 SELECT @IDSubsription=ID
			FROM CustSubscriptions
		WHERE ID = @SubscriptionID

		 IF  ISNULL( @IDSubsription ,0 ) = 0
		BEGIN
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage ='الاشتراك غير معرف' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN
			END

			SET @ErrorMessage ='Subscription is not found4' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN

		END
	END	
	BEGIN

		SELECT @PaymentTerms=PaymentTerms
			FROM InvProductGroups
		WHERE ID=@IDCategory

		SELECT @IDPaymentsPlan= ID
			FROM ConvertFromStringToIntArray(@PaymentTerms)
		WHERE ID IN(@PaymentPlanID) 

	IF  ISNULL( @IDPaymentsPlan ,0 ) = 0
		BEGIN
			--SELECT @Price=SalesPrice
			--	FROM InvProducts
			--WHERE ElementID=@PackageElementID and PackageID=@PackageID

			SET	@Amt =	@Price * @Qty
			SET @TotalAmount= @Price * @Qty
			SET @DiscountAmount= @TotalAmount * 0
			SET @NetTotal = @TotalAmount - @DiscountAmount
		END
	ELSE
		BEGIN
			SELECT @DiscountPercentage=DiscountPercentage ,
				   @NumberMounthes=NumberOfMonths				  
				FROM CashPaymentTerms
			WHERE ID=@IDPaymentsPlan


			--SELECT @Price=SalesPrice
			--	FROM InvProducts
			--WHERE ElementID=@PackageElementID and PackageID=@PackageID

			SET	@Amt =	@Price * @Qty
			SET @TotalAmount= @Price * @Qty * @NumberMounthes	
			SET @DiscountAmount= @TotalAmount * (@DiscountPercentage/100)
			SET @NetTotal = @TotalAmount - @DiscountAmount
			
		END
	END
	
	SELECT        ID, CompanyID, SubscriptionID, ProductID, Qty, Amount, TotalAmount, NumberOfMonths, NetTotalAmount, DiscountPercentage, DiscountAmount, TotalAfterDiscount, Note
FROM            CustSubscriptionTrans

	INSERT INTO dbo.CustSubscriptionTrans
	(
		CompanyID			,SubscriptionID		,ProductID		,Qty						,Amount		,

		NumberOfMonths		,TotalAmount		,DiscountPercentage		,DiscountAmount		,TotalAfterDiscount
	)
	VALUES
	(
		@CompanyID			,@SubscriptionID	,@PackageElementID		,@Qty				,@Amt		,

		@NumberMounthes		,@TotalAmount		,@DiscountPercentage	,@DiscountAmount	,@NetTotal
	)
	BEGIN
		SELECT @SubTotalAmount=SUM(TotalAmount) ,
			   @SubTotalAfterTransDiscount = SUM(TotalAfterDiscount),
			   @SubTotalTransDiscount = SUM(DiscountAmount)
			FROM CustSubscriptionTrans
		WHERE  SubscriptionID=@SubscriptionID


		IF  ISNULL( @CouponID ,0 ) != 0
		BEGIN

			 SELECT @IDCoupon=ID 
				 FROM SalesCoupons
				 WHERE ID=@CouponID

			 IF  ISNULL( @IDCoupon ,0 ) = 0
			BEGIN
				IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage ='القسيمة الشرائيه غير موجود' 	
					RAISERROR (@ErrorMessage, 18, 1)
					RETURN
				END

				SET @ErrorMessage ='Coupon is not found' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN

			END

			SELECT @CouponMaximumDiscountAmount = RemainingAmount,
				   @CouponDiscountPercentage = RemainingAmount/100
				FROM SalesCoupons
				WHERE ID=@CouponID

				IF  ISNULL( @CouponMaximumDiscountAmount ,0 ) != 0
				BEGIN				
					SET @SubTotalAfterDiscount = @SubTotalAfterTransDiscount - @CouponMaximumDiscountAmount
				END
				IF  ISNULL( @CouponDiscountPercentage ,0 ) != 0
				BEGIN
					SET @CouponDiscountPercentage = @CouponDiscountPercentage/100;				
					SET @SubTotalAfterDiscount = @SubTotalAfterTransDiscount - @SubTotalAfterTransDiscount * @CouponDiscountPercentage 
				END
		END
		ELSE
		BEGIN
			SET @SubTotalAfterDiscount = @SubTotalAfterTransDiscount  
		END

		UPDATE dbo.CustSubscriptions
		   SET 
			TotalAmount = 	@SubTotalAmount			 ,
			TotalTransDiscount = @SubTotalTransDiscount		 ,
			TotalAfterTransDiscount = @SubTotalAfterTransDiscount	 ,
			CouponDiscountPercentage =	@CouponDiscountPercentage * 100	 ,
			CouponDiscountAmount =	@CouponMaximumDiscountAmount	 ,
			TotalAfterDiscount =	@SubTotalAfterDiscount	     
		 WHERE ID=@SubscriptionID
	END
END
	
	



-- SQL_STORED_PROCEDURE API_CmsUserRegister



-- =============================================
-- Author:		<Reem,Name>
-- Create date: <Create Date,30/10/2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CmsUserRegister] 
	@CompanyID		INT			 , @LanguageID	INT			, @CompanyName		NVARCHAR(250)	, @UserName	   NVARCHAR(250)	,
	@Email			VARCHAR(255) , @Mobile		VARCHAR(30)	, @Password			NVARCHAR(50)	, @PartnerID   INT
	
AS
BEGIN

	DECLARE @AccountID			INT
	DECLARE @UserID				INT
	DECLARE @IDPartner			INT
	DECLARE @ErrorMessage		VARCHAR(250)

	IF  ISNULL( @UserName , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال الاسم' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert your name' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	IF  ISNULL( @Email , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال البريد الالكتروني' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert your Email' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	IF  ISNULL( @CompanyName , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال اسم الشركة ' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END

		SET @ErrorMessage ='Must be insert your company' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	IF  ISNULL( @Password , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال الرقم السري' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END
		
		SET @ErrorMessage ='Must be insert your Password' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	IF  ISNULL( @Mobile , '' ) = ''
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage ='يجب ادخال الرقم الهاتف' 	
			RAISERROR (@ErrorMessage, 18, 1)
			RETURN
		END
		
		SET @ErrorMessage ='Must be insert your mobile' 	
		RAISERROR (@ErrorMessage, 18, 1)
		RETURN

	END
	BEGIN
		IF  ISNULL( @PartnerID , 0 ) != 0
		BEGIN
			SELECT @IDPartner=ID
				FROM PortalAccounts
			WHERE ID=@PartnerID

			IF  ISNULL( @IDPartner , 0 ) = 0
			BEGIN
				IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage ='الرمز غير موجود' 	
					RAISERROR (@ErrorMessage, 18, 1)
					RETURN
				END

				SET @ErrorMessage ='Partner code is not found' 	
				RAISERROR (@ErrorMessage, 18, 1)
				RETURN

			END
		END
	END

	BEGIN TRAN

	INSERT INTO dbo.PortalAccounts
	(
		CompanyID			,Active		,PartnerID		,AccountTypeID		,DescriptionEn		,DescriptionAr		,LegalName		,CurrencyID	,
		RegistrationNumber	,IndustryID	,Tel			,Mobile				,Fax				,WebSite			,Logo			,Email		,
		CountryID			,CityID		,Address		,MapUrl				,ActivatedBy		,MaxActiveServers	,CreatedUser	,CreatedDate
	)
     VALUES
	(
		@CompanyID			,1			,@PartnerID		,'Customer'			,@CompanyName		,@CompanyName		,NULL			,NULL		,
		NULL				,NULL		,NULL			,NULL				,NULL				,NULL				,NULL			,NULL		,
		NULL				,NULL		,NULL			,NULL				,NULL				,NULL				,NULL			,GETDATE()
	)
	
	SET @AccountID =SCOPE_IDENTITY()

	INSERT INTO dbo.GenUsers
	(
		CompanyID		,Active		,TrioUserID		,UserName		,Email			,Password		,
		Mobile			,UserImage	,DateOfBirth	,SentEmailDate	,SentEmailCode	,SentSMSDate	,SentSMSCode	,
		CreatedSource	,Note		,CreatedDate	,CreatedUser
	)
		 VALUES
	(
		@CompanyID		,1			,@AccountID		,@UserName		,@Email			,@Password		,
		@Mobile			,NULL		,NULL			,NULL			,NULL			,NULL			,NULL			,
		NULL			,NULL		,GETDATE()		,NULL
	)

	SET @UserID=SCOPE_IDENTITY();
	COMMIT;
END



-- SQL_STORED_PROCEDURE API_ConfirmDevice


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_ConfirmDevice] 
	 @CompanyID INT, @LanguageID INT,  @AdminUserID	INT, @UserDeviceID INT
AS
BEGIN
	UPDATE AccountUserDevices
		SET StatusID = 'Confirmed'
	WHERE ID = @UserDeviceID
END



-- SQL_STORED_PROCEDURE API_ConfirmInfo

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ConfirmInfo]	@CompanyID	INT, @LanguageID	INT, @UserID INT	, 
											@OrderID	INT, @CouponID		INT, @Amount DECIMAL
AS
BEGIN
	DECLARE @DiscountCodeID						INT						DECLARE @RemainingAmount					DECIMAL(18, 6)
	DECLARE @CustID								INT						DECLARE @CustomerGroup						INT 
	DECLARE @ErrorMassege						VARCHAR(200)			DECLARE @Count								INT
	DECLARE @ExpiryDate							DATETIME				DECLARE @Date								DATETIME
	DECLARE	@CurrencyID							VARCHAR(4)	
	DECLARE	@CouponStatus						VARCHAR(200)	
		
	SELECT  @CouponStatus			= CouponStatusID		,
			@RemainingAmount		= RemainingAmount		,	             
			@ExpiryDate				= ExpiryDate			             
		FROM SalesCoupons
	WHERE ID = @CouponID

	SET @Date = GETDATE()

--###### Fetch The Customer ID from UserID ######
	SELECT  @CustID			=  ID ,
			@CustomerGroup	=  CustGroupID			
		FROM CustTable 
	WHERE ID  = (SELECT ReferenceID
					FROM GenUsers
				WHERE ID					= @UserID
				  AND UserReferenceTypeID	= 'Customers')

--###### FETCH  INVOICE ID ######
	 SELECT @OrderID = ID
		FROM RetailSalesInvoices 
	WHERE SalesInvoiceStatusID = 'Created'
	AND CustID = @CustID
	AND CreatedSource = 'TrioPlaza'

--###### Fetch The Currency ID from Company ######
	SELECT @CurrencyID = CurrencyID
		FROM Sys_CompanyInfo
	WHERE ID = @CompanyID

--#### COUPON VALIDATION  ###### 
--1) IF COUPON IS EXPIRED
	IF CONVERT(DATE,@ExpiryDate) = CONVERT(DATE, GETDATE())
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMassege = 'This Coupon is Expired'
		ELSE IF @LanguageID = 2
			SET @ErrorMassege = 'هذا الكوبون منتهي الصلاحية' 
		
		RAISERROR(@ErrorMassege , 18 , 1 )
		RETURN
	END
--2) IF Selected Coupon Amount is More than Remaining 
	IF @Amount > @RemainingAmount
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMassege = 'Amount Is Greater than Remaining Amount'
		ELSE IF @LanguageID = 2
			SET @ErrorMassege = 'المبلغ المختار اكبر من المبلغ المتبقي' 
		
		RAISERROR(@ErrorMassege , 18 , 1 )
		RETURN
	END

--#### INSERT PAYMENT METHODE: COUPON ####
	INSERT INTO RetailPayments
		(CompanyID		, RetailSalesInvoiceID	, PaymentType	, ReceiptAccountCode	, Amount	, 
		 PaymentDate	, ReceiptMethodID		, CreatedUser	, CreatedDate						)
	VALUES 
		(@CompanyID		, @OrderID				, 'Coupon'		, @CouponID				, @Amount	, 
		 @DATE			, 19					, @UserID		, @DATE								)
 
END



-- SQL_STORED_PROCEDURE API_ConfirmPayment

-- =============================================
-- Author:		<MARWA,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ConfirmPayment]	
@CompanyID		INT				, @UserID			INT , @OrderID		INT				, @LanguageID		INT , 
@LocationID		INT				, @CashOnDelivery	BIT , @CashAmount	DECIMAL(18,6)	, @OnAccountFlag	BIT	, 
@CardAmount		DECIMAL(18,6)
AS
BEGIN
	DECLARE @Count									INT							DECLARE @CountProduct						INT
	DECLARE @CustID									INT							DECLARE @InvoiceID							INT
	DECLARE @SalesOrderID							INT							DECLARE @DeliveryFeesAmount					DECIMAL(18,6)
	DECLARE @MainCurrencyID							VARCHAR(250)				DECLARE @Date								DATETIME
	DECLARE @OrderDate								DATETIME
	DECLARE @Code									VARCHAR(50)					DECLARE @CashDiscountAmount					DECIMAL(18,6)
	DECLARE @DiscountPercentage						DECIMAL(18,6)				DECLARE @DiscountPercentagePerProduct		DECIMAL(18,6)
	DECLARE @TransID								INT							DECLARE @SUM_NetTotalBeforeDiscount			INT		
	DECLARE	@Count_Lines							INT							DECLARE @PaymentID							INT 
	DECLARE @CountDeliveryProduct					INT							DECLARE @RETURN								VARCHAR(250)
	DECLARE @TotalPaymnet							DECIMAL(18,6)				DECLARE @CountCashPayment					INT
	DECLARE @RemainingAmount						DECIMAL(18,6)				DECLARE @NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @CashDiscountPercentage					DECIMAL(18,6)				DECLARE @NetTotalBeforeDiscount				DECIMAL(18,6)
	DECLARE @TransNetTotalBeforeDiscount			DECIMAL(18,6)
	DECLARE @CashDiscount							DECIMAL(18,6)
	DECLARE @MinimumInvoiceAmountForFreeDelivery	DECIMAL(18,6)
	DECLARE @CountPaymentLines						INT
	DECLARE @ErrorMessage							VARCHAR(100)


	SET @Date = GETDATE()

--###### Fetch The Customer ID from UserID ######
	SELECT @MainCurrencyID = CurrencyID 
		FROM Sys_CompanyInfo
	WHERE ID = @CompanyID

--###### Fetch The Customer ID from UserID ######
	SELECT @CustID			=  ID			
		FROM CustTable 
	WHERE ID = (SELECT ReferenceID
					FROM GenUsers
				WHERE ID					= @UserID
				  AND UserReferenceTypeID	= 'Customers')

--###### Fetch The Invoice ID For User ######
	SELECT @OrderID						= ID						, 
		   @OrderDate					= SalesOrderDate			,
		   @NetTotalAfterTax			= NetTotalAfterTax			,
		   @NetTotalBeforeDiscount		= NetTotalBeforeDiscount
		FROM SalesOrders
	WHERE CustID = @CustID
	AND SalesOrderStatusID = 'Created'

--###### Fetch The Delivery Fee From LocationID ######
	SELECT  @DeliveryFeesAmount					 = DeliveryFeesAmount ,		
			@MinimumInvoiceAmountForFreeDelivery = MinimumInvoiceAmountForFreeDelivery
		FROM RetailSalesDeliveryAddresses D
			LEFT JOIN CustLocations L ON D.ID = L.DeliveryAddressID
	WHERE L.ID = @LocationID
	
--###### Add Delivery Fee at the Invoice as a product ######
	SET @CountDeliveryProduct = 0

	SELECT @CountDeliveryProduct = COUNT(ID)
		FROM SalesOrderTrans
	WHERE SalesOrderID		 = @OrderID
	AND TransactionTypeID	 = 'DeliveryFee'

	IF @CountDeliveryProduct = 0 AND ISNULL(@MinimumInvoiceAmountForFreeDelivery ,0) >  ISNULL(@NetTotalAfterTax , 0 )
	--AND (ISNULL(@MinimumInvoiceAmountForFreeDelivery ,0) < = ISNULL(@NetTotalAfterTax , 0 ))
	BEGIN
		INSERT INTO SalesOrderTrans
		(SalesOrderID				,TransactionTypeID	, ProductID					, DescriptionEn			,
		 DescriptionAr				, UOMID				, Qty						, Amount				, CurrencyID) 
		SELECT  
		@OrderID					,'DeliveryFee'		, DeliveryFeeProductID		, P.DescriptionEn		, 
		 P.DescriptionAr			, P.UOMID			, 1							, @DeliveryFeesAmount	, @MainCurrencyID
			FROM RetailParameter RP
				LEFT JOIN InvProducts P ON P.ID = RP.DeliveryFeeProductID
 		
		EXECUTE [dbo].[SalesOrders_Create] NULL	, @OrderID , @CompanyID , @UserID, @LanguageID
	END
--#### DELETE DELIVERY FEE IF TOTAL INVOICE AMOUNT IS GREATER THEN MINIMUM INVOICE TO DELIVERY FREE #####
	IF ISNULL(@MinimumInvoiceAmountForFreeDelivery ,0) < = ISNULL(@NetTotalAfterTax , 0 )
	BEGIN
		DELETE FROM SalesOrderTrans
			WHERE SalesOrderID = @OrderID
			AND TransactionTypeID = 'DeliveryFee'
	END
--##### Check Payment Method : Cash or OnAccount ######

	---- DELETE FROM Payment Table where Payments in (Card , Cash, On Account) ..... Other Payment methods have a spacefic API 
	DELETE FROM SalesOrderPayments 
		WHERE SalesOrderID = @OrderID AND PaymentType IN ('Cash', 'Card')

	SET @TotalPaymnet	= 0
	SET @RemainingAmount = 0
	SET @CountCashPayment = 0

	SELECT @TotalPaymnet = SUM(Amount ) 
		FROM SalesOrderPayments
	WHERE SalesOrderID = @OrderID

	SET @RemainingAmount = ISNULL(@NetTotalAfterTax,0) - ISNULL(@TotalPaymnet,0)

	---- DELETE FROM Payment Table where Payments in (Card , Cash, On Account) ..... Other Payment methods have a spacefic API 
	DELETE FROM SalesOrderPayments 
		WHERE SalesOrderID = @OrderID AND PaymentType IN ('Cash', 'Card')

	IF ISNULL(CONVERT(BIT,@CashOnDelivery),0) = 1 AND ISNULL(@CashAmount,0) > 0
	BEGIN
		 INSERT INTO SalesOrderPayments
		(CompanyID		, SalesOrderID		, PaymentType	, Amount		, PaymentDate	, ReceiptMethodID	 )
		VALUES 
		(@CompanyID		, @OrderID			, 'Cash'		, @CashAmount	, @DATE			, 6					 ) 
		
	END
	IF  ISNULL(@CardAmount,0) > 0
	BEGIN
		INSERT INTO SalesOrderPayments
		(CompanyID		, SalesOrderID			, PaymentType	, Amount		, PaymentDate	, ReceiptMethodID		 )
		VALUES 
		(@CompanyID		, @OrderID				, 'Card'		, @CardAmount	, @DATE			, 4						 ) 
		
	END
		
	IF ISNULL(CONVERT(BIT,@CashOnDelivery),0) =0 AND ISNULL(CONVERT(BIT,@OnAccountFlag),0) =1
	BEGIN
		DELETE FROM SalesOrderPayments WHERE SalesOrderID = @OrderID AND PaymentType = 'Cash'
		
		DELETE FROM SalesOrderTransDiscounts WHERE ISNULL(CashDiscount,0) = 1 AND SalesOrderID = @OrderID
	END

	IF ISNULL(CONVERT(BIT,@CashOnDelivery),0) =0 AND ISNULL(CONVERT(BIT,@OnAccountFlag),0) =0 AND ISNULL(@CardAmount , 0) = 0
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'You Should Choose Payment Method ' 
		ELSE 
			IF @LanguageID = 2
		SET @ErrorMessage = 'يجب اختيار طريقة الدفع ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
----##### Check Payment Method : Cash or OnAccount ######
--	SET @TotalPaymnet	= 0
--	SET @RemainingAmount = 0
--	SET @CountCashPayment = 0

--	SELECT @TotalPaymnet = SUM(Amount ) 
--		FROM SalesOrderPayments
--	WHERE SalesOrderID = @OrderID

--	SET @RemainingAmount = ISNULL(@NetTotalAfterTax,0) - ISNULL(@TotalPaymnet,0)

--	IF ISNULL(CONVERT(BIT,@CashOnDelivery),0) = 1 AND ISNULL(@CashAmount,0) > 0
--	BEGIN
--		 DELETE FROM SalesOrderPayments WHERE SalesOrderID = @OrderID

--		INSERT INTO SalesOrderPayments
--		(CompanyID		, SalesOrderID	, PaymentType	, ReceiptAccountCode	, Amount	, 
--		 PaymentDate	, ReceiptMethodID		, CreatedUser	, CreatedDate						)
--		VALUES 
--		(@CompanyID		, @OrderID				, 'Cash'		, NULL				, @CashAmount	, 
--		@DATE			, 6						, @UserID		, @DATE								) 
		
--	END
	
--	IF ISNULL(CONVERT(BIT,@CashOnDelivery),0) =0 AND ISNULL(CONVERT(BIT,@OnAccountFlag),0) =1
--	BEGIN
--		DELETE FROM SalesOrderPayments WHERE SalesOrderID = @OrderID AND PaymentType = 'Cash'
		
--		DELETE FROM RetailSalesInvoiceDiscountTrans WHERE ISNULL(CashDiscount,0) = 1 AND SalesOrderID = @OrderID
--	END

--	IF ISNULL(CONVERT(BIT,@CashOnDelivery),0) =0 AND ISNULL(CONVERT(BIT,@OnAccountFlag),0) =0
--	BEGIN
--		IF @LanguageID = 1
--			SET @ErrorMessage = 'You Should Choose Payment Method' 
--		ELSE 
--			IF @LanguageID = 2
--		SET @ErrorMessage = 'يجب اختيار طريقة الدفع ' 

--		RAISERROR(@ErrorMessage , 18 , 1)
--		RETURN
--	END 
--###### Fetch Cash Discount  If it Exist ######
	SET @CashDiscountPercentage  = 0
	SET @CountPaymentLines		 = 0

	SELECT @CountPaymentLines = COUNT(ID) 
		FROM SalesOrderPayments
	WHERE SalesOrderID = @OrderID

	IF ISNULL(@CountPaymentLines,0) >0 
	BEGIN
		DECLARE	SalesOrderPayments CURSOR FOR 
		SELECT RP.ID , RCD.DiscountPercentage
			FROM SalesOrderPayments	RP
			INNER JOIN (SELECT ID FROM CashReceiptMethods WHERE (SELECT CustGroupID FROM CustTable WHERE ID  = (SELECT ReferenceID
																													FROM GenUsers
																												WHERE ID					= @UserID
																												  AND UserReferenceTypeID	= 'Customers')) 
					IN (SELECT ID FROM ConvertFromStringToIntArray (CustGroups) )
				OR( ISNULL(CustGroups,'')='')  ) R ON R.ID = RP.ReceiptMethodID
			INNER JOIN (SELECT ID ,DiscountPercentage, ReceiptMethodID from CashReceiptMethodCashDiscounts where 
					CustGroupID =  (SELECT CustGroupID FROM CustTable WHERE ID = (SELECT ReferenceID
																						FROM GenUsers
																					WHERE ID					= @UserID
																						AND UserReferenceTypeID	= 'Customers')))  RCD ON RCD.ReceiptMethodID = R.ID
			WHERE RP.SalesOrderID = @OrderID
		OPEN SalesOrderPayments

		FETCH NEXT FROM SalesOrderPayments INTO @PaymentID , @DiscountPercentage 
		WHILE @@FETCH_STATUS = 0
		BEGIN
				
			SET @CashDiscountPercentage = @DiscountPercentage + @CashDiscountPercentage
				
			FETCH NEXT FROM SalesOrderPayments INTO @PaymentID , @DiscountPercentage 
		END
		CLOSE SalesOrderPayments
		DEALLOCATE SalesOrderPayments
	

--###### Allocate Cash Discount At Products If it Exist ######
		SET @CashDiscountAmount	= 0 
	
		SET @CashDiscountAmount =  (SELECT ISNULL(@NetTotalBeforeDiscount , 0 ) * (CAST(IsNull(@CashDiscountPercentage , 0) as DECIMAL(18,0)) / 100))
	 
		IF ISNULL(@CashDiscountAmount,0) > 0 and ISNULL(@CountPaymentLines,0) > 0 
		BEGIN 
			DELETE FROM SalesOrderTransDiscounts 
			WHERE ISNULL(CashDiscount,0) = 1 AND SalesOrderID = @OrderID

			SET @Count_Lines				= 0
			SET	@SUM_NetTotalBeforeDiscount	= 0
				
			SELECT	@Count_Lines				= COUNT(ID)						,
					@SUM_NetTotalBeforeDiscount	= SUM(NetTotalBeforeDiscount)			
				FROM SalesOrderTrans
					WHERE SalesOrderID	= @OrderID
						AND Qty					> 0 
						AND TransactionTypeID	= 'Product'
			 
			IF  ISNULL(@SUM_NetTotalBeforeDiscount, 0)> 0
			BEGIN
				
				SET @DiscountPercentagePerProduct = @CashDiscountAmount / @SUM_NetTotalBeforeDiscount
			
				DECLARE SalesOrderTrans CURSOR FOR 
						SELECT ID , NetTotalBeforeDiscount
							FROM SalesOrderTrans
								WHERE SalesOrderID	= @OrderID
								AND TransactionTypeID	= 'Product'
						
					OPEN SalesOrderTrans 
					FETCH NEXT FROM SalesOrderTrans INTO @TransID , @TransNetTotalBeforeDiscount
					
					WHILE @@FETCH_STATUS = 0 
					BEGIN
						SET @CashDiscount = ISNULL(@DiscountPercentagePerProduct,0) * ISNULL(@TransNetTotalBeforeDiscount,0)


						SET @CashDiscount	= DBO.Currency_GetRoundedValue(@CashDiscount, @MainCurrencyID, -1)

						INSERT INTO SalesOrderTransDiscounts 
						( CompanyID, DescriptionEn		, DescriptionAr		, DiscountPercentage, DiscountAmount, SalesOrderTransID	, CashDiscount ,SalesOrderID )
						VALUES
						( @CompanyID, 'Cash Discount'	, 'كاش نقدي'		, Null				, @CashDiscount	, @TransID			, 1				, @OrderID)

						FETCH NEXT FROM SalesOrderTrans INTO @TransID ,@TransNetTotalBeforeDiscount
		
				END
				CLOSE SalesOrderTrans 
				DEALLOCATE SalesOrderTrans
			END

			EXECUTE [dbo].[SalesOrders_Create] NULL , @OrderID , @CompanyID , @UserID, @LanguageID
		END		
	END

	EXECUTE [dbo].[SalesOrders_Create] NULL , @OrderID , @CompanyID , @UserID, @LanguageID

---##### RETURN VALUES #######
	SET @RETURN = 'InvoiceID:' + CONVERT(VARCHAR(200),@OrderID) + ','+ 'InvoiceDate:' + CONVERT(VARCHAR(200), CONVERT(DATE,@OrderDate))
		
	SELECT @RETURN
	RETURN
END



-- SQL_STORED_PROCEDURE API_CreateTicket

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_CreateTicket]	 @LanguageID			INT				, @TrioProjectCode		VARCHAR(200)	, @ApplicationID		VARCHAR(200)	,
											 @TicketStatus			VARCHAR(200)	, @DescriptionEn		VARCHAR(200)	, @DescriptionAr		VARCHAR(200)	, 
											 @DueDate				DATETIME		, @TicketNote			NVARCHAR(MAX)	, @CreatedUserID		VARCHAR(200)	, 
											 @CreatedUserName		VARCHAR(200)	, @CreatedDate			DATETIME		, @TicketID				INT
AS
BEGIN
	DECLARE @CustomerProjectCode		VARCHAR(200)
	DECLARE @ErrorMessage				NVARCHAR(MAX)
	DECLARE @ProjectID					INT 
	DECLARE @CountSLA					INT 
	DECLARE @SLAID						INT 
	DECLARE @Date						DATETIME
	
	SET @Date = (SELECT GetDate())


	-- VALIDATION(1) :  Make sure that the Project code at customer is the the same project code at Trio
	SELECT  @CustomerProjectCode = Code
		FROM ProjectTable 
	WHERE CustomerApplicationID = @ApplicationID

	IF ISNULL(@TrioProjectCode , '') <> ISNULL(@CustomerProjectCode , '')
	BEGIN
		
		SET @ErrorMessage	= 'Make sure that Trio Project Code is correct, Contact with support team '
		IF @LanguageID = 2  
			SET @ErrorMessage	= 'يرجى التأكد من كود المشروع التابع لتريو ،الرجاء التواصل مع فريق الدعم '

		--RAISERROR(@ErrorMessage , 18 , 1)
		--RETURN
	END
	ELSE IF ISNULL(@TrioProjectCode , '') = ISNULL(@CustomerProjectCode , '') 
	BEGIN 
		SELECT @ProjectID = ID
			FROM ProjectTable 
		WHERE  Code = @TrioProjectCode
	END

	-- VALIDATION(2) :  Make sure that this is a new ticket and is not sent before (You need to check the status "" since customer might resend to Trio)
	IF @TicketStatus = 'SentToTrio'
	BEGIN
		UPDATE ProjectTickets
			SET DescriptionEn	= @DescriptionEn ,
				DescriptionAr	= @DescriptionAr ,
				TicketNote		= @TicketNote	 , 
				DueDate			= @DueDate
		WHERE CustomerTicketID = @TicketID
	END



	-- VALIDATION(3) :  Make sure that this customer has a SLA 
	SET @CountSLA = 0 

	SELECT @CountSLA = COUNT(ID) 
		FROM ProjectSLA 
	WHERE ProjectID = @ProjectID 
	
	IF ISNULL(@CountSLA ,0) = 0
	BEGIN 
		
		SET @ErrorMessage	= 'Sorry you can not send ticket while you dont have a Service agreement between your company and Trio....'

		IF @LanguageID = 2  
			SET @ErrorMessage	= 'عذراً ، لا يمكنك ارسال تذكرة بينما لا يوجد اتفاقية خدمة بين شركتك و شركة تريو '
		
		--RAISERROR(@ErrorMessage , 18 , 1)
		--RETURN
	END

	-- VALIDATION(4) :  Make sure that this customer has an Active SLA 
	SELECT @SLAID = ID  
		FROM ProjectSLA 
	WHERE ProjectID = @ProjectID 
	AND SLAStatusID = 'Active'
	AND CONVERT(DATE,@Date) BETWEEN CONVERT(DATE, StartDate) AND CONVERT(DATE, EndDate) 
	
	IF ISNULL(@SLAID ,0) = 0
	BEGIN 
		SET @ErrorMessage	= 'Sorry you can not send ticket while you dont have an Active Service agreement between your company and Trio....'

		IF @LanguageID = 2  
			SET @ErrorMessage	= 'عذراً ، لا يمكنك ارسال تذكرة بينما لا يوجد اتفاقية خدمة فعالة بين شركتك و شركة تريو '
		
		--RAISERROR(@ErrorMessage , 18 , 1)
		--RETURN
	END

	IF @ErrorMessage IS NOT NULL
	BEGIN
		SELECT @ErrorMessage
		RETURN
	END
	ELSE 

	-- If everything is ok then insert the ticket
	BEGIN
		INSERT INTO ProjectTickets
		( ProjectID			, DescriptionEn		, DescriptionAr  	, DueDate				,TicketNote					, 
		  CustomerUserID	, CustomerUserName	, CreatedDate		, TicketSourceID		,CustomerTicketID	)
		VALUES
		(@ProjectID			, @DescriptionEn	, @DescriptionAr 	, @DueDate				, @TicketNote				, 
		 @CreatedUserID		, @CreatedUserName	, @CreatedDate		, 'Trio'				, @TicketID					)
	END


END



-- SQL_STORED_PROCEDURE API_CreatTicketeFake
Create PROCEDURE  [dbo].[API_CreatTicketeFake]
@DescriptionEn nvarchar(max),
@Image1 varbinary(max)
as
begin
insert into DevTestScreen (DescriptionEn, Image1) values (@DescriptionEn, @Image1)
end



-- SQL_STORED_PROCEDURE API_DeactivateBranch


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeactivateBranch] 
	 @CompanyID				INT				, @LanguageID	INT				, @AdminUserID	 INT			, @BranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ############### CHECK  Account VALIDATION  #############
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
---- VALIDATION(3): CHECK THE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM AccountUsers 
	WHERE AccountID = @AccountID
	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
			IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Number of User Is Full, Please Contact The support system'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'عدد المستخدمين قد اكتمل، يرجى الاتصال بفريق الدعم'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END


---#####  DEACTIVATE BRANCHE ######
	UPDATE AccountBranches
		SET StatusID = 'InActive'
	WHERE AccountID = @AccountID 
	AND ID = @BranchID

---#####  DEACTIVATE USRER BRANCHE ######
	UPDATE AccountBranchUsers
		SET StatusID = 'InActive'
	WHERE AccountID = @AccountID 
	AND BranchID = @BranchID

END



-- SQL_STORED_PROCEDURE API_DeactivateUser


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeactivateUser] 
	 @CompanyID				INT				, @LanguageID	INT				, @AdminUserID	 INT			, @UserID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### (2) Account  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	----CHECKTHE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM AccountUsers 
	WHERE AccountID = @AccountID
	AND StatusID = 'Active'

	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
		SET @ErrorMassege	= 'Number of User Is Full, Please Contact The support system'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

---#####  ACTIVATE BRANCHE ######
	UPDATE AccountUsers
		SET StatusID = 'InActive'
	WHERE AccountID = @AccountID 
	AND ID = @UserID

END



-- SQL_STORED_PROCEDURE API_DeactivateUserBranch


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeactivateUserBranch] 
	 @CompanyID				INT				, @LanguageID	INT				, @UserID	 INT			, @UserBranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID			= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @UserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END

---#####  DELETE Users BRANCHE ######
	UPDATE AccountBranchUsers
		SET StatusID = 'InActive'
	WHERE ID = @UserBranchID
END



-- SQL_STORED_PROCEDURE API_DeleteBranch


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeleteBranch] 
	 @CompanyID				INT				, @LanguageID	INT				, @AdminUserID	 INT			, @BranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	
---#####  DELETE BRANCHE ######
	DELETE FROM AccountBranches
	WHERE AccountID = @AccountID 
	AND ID = @BranchID

---#####  DELETE Users BRANCHE ######
	DELETE FROM AccountBranchUsers
	WHERE AccountID = @AccountID 
	AND BranchID = @BranchID

END



-- SQL_STORED_PROCEDURE API_DeleteCalendar


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeleteCalendar] 
	 @CompanyID						INT			  , @LanguageID		INT			, @AdminUserID		INT		, @CalendarID		INT

AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


--- ######### Account Validation  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	
--- ######## DELETE The SELECTED Calendr ########### 
	DELETE FROM AccountUserCalendars
		WHERE ID = @CalendarID

--- ######## DELETE The  Calendr Trans ########### 
	DELETE FROM AccountUserCalendarTrans
		WHERE CalendarID = @CalendarID

END
 



-- SQL_STORED_PROCEDURE API_DeleteCalendarTrans


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeleteCalendarTrans] 
	 @CompanyID						INT			  , @LanguageID		INT			, @AdminUserID		INT		, @CalendarTransID		INT

AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	
	 

--- ######## DELETE The SELECTED Calendr Trans ########### 
	DELETE FROM AccountUserCalendarTrans
		WHERE ID = @CalendarTransID

END
 



-- SQL_STORED_PROCEDURE API_DeleteCalendarTransType


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeleteCalendarTransType] 
	 @CompanyID						INT			  , @LanguageID		INT			, @AdminUserID		INT		, @CalendarTransTypeID		INT

AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


--- ######### CHECK  Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	

--- ######## DELETE The SELECTED Calendr Trans TYPE ########### 
	DELETE FROM AccountUserCalendarTransTypes
		WHERE ID = @CalendarTransTypeID

--- ######## DELETE ALL Calendr Trans THAT USER THIS CALENDAR TYPE ########### 
	DELETE FROM AccountUserCalendarTrans
		WHERE CalendarTransTypeID = @CalendarTransTypeID
		

END
 



-- SQL_STORED_PROCEDURE API_DeleteDevice


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeleteDevice] 
	 @CompanyID INT, @LanguageID INT,  @AdminUserID	INT, @UserDeviceID INT
AS
BEGIN
	--UPDATE AccountUserDevices
	--	SET StatusID = 'Deleted'
	--WHERE ID = @UserDeviceID

	DELETE FROM AccountUserDevices
	WHERE ID = @UserDeviceID
END



-- SQL_STORED_PROCEDURE API_DeleteProduct

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_DeleteProduct]	  @CompanyID INT, @UserID INT, @OrderID	INT, @ProductID INT 
AS
BEGIN
	DECLARE @CustID								INT							DECLARE @RetailSalesInvoiceID				INT
	DECLARE @CashDiscount						DECIMAL(18,6)				DECLARE @InvoiceDiscount					DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount				DECIMAL(18,6)				DECLARE @TotalDiscount						DECIMAL(18,6)
	DECLARE @NetTotalBeforeDiscount				DECIMAL(18,6)				DECLARE @TotalTax							DECIMAL(18,6)
	DECLARE @NetTotalAfterTax					DECIMAL(18,6)
	DECLARE @ReturnValue						VARCHAR(250)


	SELECT @RetailSalesInvoiceID = ID
		FROM RetailSalesInvoices 
	WHERE SalesInvoiceStatusID = 'Created'
	AND CustID = (SELECT ReferenceID
					FROM GenUsers
				WHERE ID					= @UserID
				  AND UserReferenceTypeID	= 'Customers')
	AND CreatedSource = 'TrioPlaza'
	AND CompanyID = @CompanyID


	DELETE FROM RetailSalesInvoiceTrans 
	WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
	AND ProductID = @ProductID

	EXECUTE [dbo].[RetailSalesInvoices_Create] NULL , @RetailSalesInvoiceID , @CompanyID , @UserID, 1

	SELECT @CashDiscount = SUM(RIT.CashDiscount)
		FROM RetailSalesInvoices RI
	LEFT JOIN RetailSalesInvoiceTrans RIT ON RI.ID = RIT.RetailSalesInvoiceID
	WHERE RIT.RetailSalesInvoiceID = @RetailSalesInvoiceID
	
	SELECT @InvoiceDiscount =  SUM(RIT.DiscountPerUnit * Qty)
		FROM RetailSalesInvoices RI
	LEFT JOIN RetailSalesInvoiceTrans RIT ON RI.ID = RIT.RetailSalesInvoiceID
	WHERE RIT.RetailSalesInvoiceID = @RetailSalesInvoiceID
	
	SELECT @NetTotalBeforeDiscount	= NetTotalBeforeDiscount	,
		   @TotalDiscount			= DiscountTotal				,
		   @NetTotalAfterDiscount	= NetTotalAfterDiscount		, 
		   @TotalTax				= TotalTax					, 
		   @NetTotalAfterTax		= NetTotalAfterTax
		FROM RetailSalesInvoices 
	WHERE ID = @RetailSalesInvoiceID
	
	SET @ReturnValue =  'OrderID:' + CONVERT(VARCHAR(100),ISNULL(@RetailSalesInvoiceID,0))+ ';'+'NetTotalBeforeDiscount:'+ CONVERT(VARCHAR(100),ISNULL(@NetTotalBeforeDiscount,0))
						+ ';'+'CashDiscount:'+ CONVERT(VARCHAR(100),ISNULL(@CashDiscount,0))+ ';'+'InvoiceDiscount:'+ CONVERT(VARCHAR(100), ISNULL(@InvoiceDiscount,0)) 
						+ ';'+'TotalDiscount:'+ CONVERT(VARCHAR(100),ISNULL(@TotalDiscount,0))+';' +'NetTotalAfterDiscount:'+ CONVERT(VARCHAR(100),ISNULL(@NetTotalAfterDiscount,0))
						+ ';'+'TotalTax:'+ CONVERT(VARCHAR(100),ISNULL(@TotalTax,0)) +  ';'+'NetTotalAfterTax:'+ CONVERT(VARCHAR(100),ISNULL(@NetTotalAfterTax,0)) 
	SELECT @ReturnValue
	RETURN

END



-- SQL_STORED_PROCEDURE API_DeleteUserBranch


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_DeleteUserBranch] 
	 @CompanyID				INT				, @LanguageID	INT				, @UserID	 INT			, @UserBranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID			= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @UserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END

---#####  DELETE Users BRANCHE ######
	DELETE FROM AccountBranchUsers
	WHERE ID		 = @UserBranchID

END



-- SQL_STORED_PROCEDURE API_DeleteUserLocation

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_DeleteUserLocation]	 @CompanyID	INT , @UserID	INT, @LocationID	INT	
AS
BEGIN
	DELETE FROM CustLocations
		WHERE ID	= @LocationID
		AND CustID	= (SELECT ReferenceID
					FROM GenUsers
				WHERE ID					= @UserID
				  AND UserReferenceTypeID	= 'Customers')	
		AND CompanyID = @CompanyID
END



-- SQL_STORED_PROCEDURE API_DiscountCode

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_DiscountCode]	@CompanyID	INT, @LanguageID  INT, @UserID INT, @OrderID  INT, @DiscountCode  VARCHAR(50)
AS
BEGIN
	DECLARE @DiscountCodeID						INT						DECLARE @DiscountPercentage					DECIMAL(18, 6)
	DECLARE @MaximumDiscountAmount				DECIMAL(18, 6)			DECLARE @OneUsePerCustomer					BIT
	DECLARE @LimitNumberOfUse					INT						DECLARE @FromDate							DATETIME
	DECLARE @ToDate								DATETIME				DECLARE @CustomerGroups						VARCHAR(255)
	DECLARE @Customers							VARCHAR(255)			DECLARE @Active								BIT
	DECLARE @CustID								INT						DECLARE @CustomerGroup						INT 
	DECLARE @ErrorMassege						VARCHAR(200)			DECLARE @Count								INT
	DECLARE @NumberOfUsed						INT						DECLARE @NumberOfUser						INT
	DECLARE @Date								DATETIME				DECLARE @DiscountTotal						DECIMAL(18, 6)
	DECLARE @NetTotalAfterDiscount				DECIMAL(18, 6)			DECLARE @NetTotalAfterTax					DECIMAL(18, 6)
	DECLARE	@Count_Lines						INT						DECLARE @DiscountPercentagePerProduct		DECIMAL(18, 6)			
	DECLARE	@Qty								DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)
	DECLARE	@CurrencyID							VARCHAR(4)					
	DECLARE	@TransID							INT	

	SELECT  @DiscountCodeID			= ID					,			@Active					= Active				, 
			@DiscountCode			= DiscountCode			, 			@DiscountPercentage		= DiscountPercentage	, 
			@MaximumDiscountAmount	= MaximumDiscountAmount	, 			@OneUsePerCustomer		= MaximumDiscountAmount	, 
			@LimitNumberOfUse		= LimitNumberOfUse		, 			@FromDate				= FromDate				, 
			@ToDate					= ToDate				, 			@Customers				= Customers				,
			@CustomerGroups			= CustomerGroups	             
		FROM SalesDiscountCodes
	WHERE DiscountCode = @DiscountCode



--###### Fetch The Customer ID from UserID ######
	SELECT  @CustID			=  ID ,
			@CustomerGroup	=  CustGroupID			
		FROM CustTable 
	WHERE ID = (SELECT ReferenceID
					FROM GenUsers
				WHERE ID					= @UserID
				  AND UserReferenceTypeID	= 'Customers')

--###### FETCH  INVOICE ID ######
	 SELECT @OrderID = ID
		FROM RetailSalesInvoices 
	WHERE SalesInvoiceStatusID = 'Created'
	AND CustID = @CustID
	AND CreatedSource = 'TrioPlaza'

--###### Fetch The Currency ID from Company ######
	SELECT @CurrencyID = CurrencyID
		FROM Sys_CompanyInfo
	WHERE ID = @CompanyID

--###### VALIDATION ######
-----(1) Check IF Code Is not wrong.
	SELECT @Count = COUNT (ID) 
		FROM SalesDiscountCodes
	WHERE DiscountCode = @DiscountCode

	IF @Count = 0 
	BEGIN
		IF @LanguageID = 1
		BEGIN  
			SET @ErrorMassege	= 'Sorry! There is no Discount code like this'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		IF @LanguageID = 2
		BEGIN  
			SET @ErrorMassege	= 'عذرا! كود الخصم غير موجود '
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	END 

-----(2) Check IF Code Is Active.
	IF ISNULL(@Active,0)  = 0
	BEGIN 
		IF @LanguageID = 1
		BEGIN  
			SET @ErrorMassege	= 'Sorry! This Code Is Not Valid Anymore...'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		IF @LanguageID = 2
		BEGIN  
			SET @ErrorMassege	= 'عذرا! كود الخصم غير فعال حاليا'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	END 

-----(3) Check If Used Before from same User and one Use per Customer is checked. 
	IF ISNULL(@OneUsePerCustomer, 0) = 1
	BEGIN
		SELECT @NumberOfUsed = COUNT(ID) 
			FROM RetailSalesInvoices
		WHERE CustID = @CustID
		AND DiscountCodeID = @DiscountCodeID

		IF @NumberOfUsed = 1 
		BEGIN
			IF @LanguageID = 1
			BEGIN		
				SET @ErrorMassege	= 'Sorry! You Already Used This Code Before...'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
			IF @LanguageID = 2
			BEGIN		
				SET @ErrorMassege	= 'عذراً! لقد استخدمت كود الخصم بالفعل'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
		END
	END

-----(4) Check If Expired.
	SET @Date = GETDATE () 

	IF CONVERT(DATE,@Date) NOT BETWEEN  CONVERT(DATE,@FromDate ) AND CONVERT(DATE,@ToDate) 
	BEGIN 
		IF @LanguageID = 1
		BEGIN 
			SET @ErrorMassege	= 'Sorry! This Code Is Expired ... '
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		IF @LanguageID = 2
		BEGIN 
			SET @ErrorMassege	= 'عذراً! هذا الخصم منتهي الصلاحية'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	END


-----(5) Limit Number of User.
	SELECT @NumberOfUser = COUNT(ID) 
		FROM RetailSalesInvoices
	WHERE DiscountCodeID = @DiscountCodeID

	IF @NumberOfUser = @LimitNumberOfUse
	BEGIN
		IF @LanguageID = 1 
		BEGIN
			SET @ErrorMassege	= 'Sorry! This Code Is Limited ... '
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		IF @LanguageID = 2 
		BEGIN
			SET @ErrorMassege	= 'عذراً! كود الخصم محدود'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	END

-----(6) IF The Code is for spacefic Customer.
	IF ISNULL(@Customers,'') <> ''
	BEGIN 
		SELECT ID AS CustID , DescriptionEn , DescriptionAr INTO #Customers
			FROM CustTable
		WHERE @Customers LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
		   OR @Customers LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
		   OR @Customers LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
		   OR @Customers LIKE			CONVERT(VARCHAR(10) , ID)
		  
		 IF @CustID NOT IN (SELECT CustID FROM #Customers )
		 BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMassege	= 'Sorry! You Can not Used This Code ... '
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMassege	= 'عذراً! لا يمكنك استخدام هذا الكود'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
		 END
	END

-----(7) IF The Code is for spacefic Customer Group. 
	IF ISNULL(@CustomerGroups,'')<> ''
	BEGIN 
		SELECT ID AS CustGroupID , DescriptionEn , DescriptionAr INTO #CustomerGroups
			FROM CustGroups
		WHERE @CustomerGroups LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
		   OR @CustomerGroups LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
		   OR @CustomerGroups LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
		   OR @CustomerGroups LIKE			CONVERT(VARCHAR(10) , ID)
		  
		 IF @CustomerGroup NOT IN (SELECT CustGroupID FROM #CustomerGroups )
		 BEGIN
			IF @LanguageID = 1 
			BEGIN
				SET @ErrorMassege	= 'Sorry! You Can not Used This Code... '
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
			IF @LanguageID = 2 
			BEGIN
				SET @ErrorMassege	= 'عذراً! لا يمكنك استخدام هذا الكود '
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
		END
	END


------- ########### Activation The Discount Code ######### ------

	SET @Count_Lines			= 0
			
	SELECT	@Count_Lines		= COUNT(ID)		 
		FROM RetailSalesInvoiceTrans
	WHERE RetailSalesInvoiceID	= @OrderID

	IF  ISNULL(@Count_Lines , 0 ) > 0
	BEGIN
		SET @DiscountPercentagePerProduct = @DiscountPercentage / @Count_Lines
	END


	DECLARE RetailSalesInvoiceTrans CURSOR FOR 
		SELECT  ID,  Qty , NetTotalBeforeDiscount
			FROM RetailSalesInvoiceTrans
				WHERE RetailSalesInvoiceID = @OrderID
	OPEN RetailSalesInvoiceTrans 

	FETCH NEXT FROM RetailSalesInvoiceTrans INTO @TransID, @Qty , @NetTotalBeforeDiscount
		
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		SET @DiscountPercentagePerProduct	= DBO.Currency_GetRoundedValue(@DiscountPercentagePerProduct, @CurrencyID, -1)

		UPDATE RetailSalesInvoiceTrans
			SET DiscountPercentage = @DiscountPercentagePerProduct
		WHERE ID = @TransID

	FETCH NEXT FROM RetailSalesInvoiceTrans INTO  @TransID, @Qty , @NetTotalBeforeDiscount

	END
	CLOSE RetailSalesInvoiceTrans
	DEALLOCATE RetailSalesInvoiceTrans

	EXECUTE [dbo].[RetailSalesInvoices_Create] NULL , @OrderID , @CompanyID , @UserID, @LanguageID

	SELECT 'Applied Successfully'
	RETURN 
END



-- SQL_STORED_PROCEDURE API_EditBranch


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_EditBranch] 
	 @CompanyID		INT				, @LanguageID	INT			, @AdminUserID		 INT, @BranchID			INT , @BranchDescription	VARCHAR(200), @Tel			varchar(50), 
	 @Mobile		varchar(50)		, @CountryID	varchar(5)	, @CityID			 INT, @MainBranch		BIT	, @Latitude				DECIMAL(18,6), @Longitude	DECIMAL(18,6)	,
	 @zoom			DECIMAL(18,6)	, @TimeZone		varchar(50)	, @CalendarID		 INT,
	 @Barcode		varchar(100)
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


--- ######### CHECK IF USER VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE 
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE 
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END

	
--- ######## Edit The Branch Info ########### 
		UPDATE AccountBranches
			SET DescriptionEn		 = ISNULL(@BranchDescription , '')	,
				DescriptionAr		 = ISNULL(@BranchDescription , '')	,
				Tel					 = ISNULL(@Tel				 , '')	,
				Mobile				 = ISNULL(@Mobile			 , '')	,
				CountryID			 = ISNULL(@CountryID		 , '')	,
				CityID				 = ISNULL(@CityID			 , '')	,
				MainBranch			 = ISNULL(@MainBranch		 , 0 )	,
				TimeZone			 = ISNULL(@TimeZone			 , '')	,
				Barcode				 = ISNULL(@Barcode			 , '')	,
				MapUrl				 = ISNULL(@MapUrl			 , '')	,
				CalendarID			 = ISNULL(@CalendarID		 , 0 )
		WHERE ID = @BranchID

----- IF THE BRANCH IS A MAIN BRANCH
	IF ISNULL(@MainBranch,0) > 0 
	BEGIN 
		INSERT INTO AccountBranchUsers
		(CompanyID, AccountID, BranchID, UserID, StatusID )
		SELECT 
		@CompanyID , @AccountID , @BranchID , ID , 'Active'
			FROM AccountUsers
		WHERE AccountID = @AccountID
		AND StatusID = 'Active'
		AND ID NOT IN (SELECT UserID FROM AccountBranchUsers WHERE BranchID = @BranchID )
	END

END



-- SQL_STORED_PROCEDURE API_EditCalendar


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_EditCalendar] 
	 @CompanyID				INT, @LanguageID	INT, @AdminUserID		 INT, @CalendarID			INT , @CalendarDescription	VARCHAR(200)	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	
--- ######## Edit The Calendr Info ########### 
	IF ISNULL(@CalendarDescription,'') <> ''
	BEGIN
		UPDATE AccountUserCalendars
			SET DescriptionEn = @CalendarDescription
		WHERE ID		= @CalendarID
		--AND AccountID	= (SELECT ID FROM Accounts WHERE UserID = @AdminUserID)
	END
END



-- SQL_STORED_PROCEDURE API_EditCalendarTrans


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_EditCalendarTrans] 
	 @CompanyID		INT			, @LanguageID	INT			, @AdminUserID		INT	, @CalendarTransID	INT , @CalendarTransTypeID	INT,
	 @StartTime		DATETIME	, @EndTime		DATETIME	, @Saturday			BIT	, @Sunday			BIT	, @Monday				BIT, 
	 @Tuesday		BIT			, @Wednesday	BIT			, @Thursday			BIT	, @Friday			BIT 
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### CHECK  Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	
--- ######## Edit The Calendr Info ########### 
	UPDATE AccountUserCalendarTrans
		SET StartTime				= @StartTime	,
			EndTime					= @EndTime		,
			Saturday				= @Saturday		, 
			Sunday					= @Sunday		,
			Monday					= @Monday		,
			Tuesday					= @Tuesday		,
			Wednesday				= @Wednesday	,
			Thursday				= @Thursday		, 
			Friday					= @Friday
	WHERE ID		= @CalendarTransID
		
END

 



-- SQL_STORED_PROCEDURE API_EditCalendarTransType


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_EditCalendarTransType] 
	 @CompanyID						INT			  , @LanguageID		INT			, @AdminUserID		INT		, @CalendarTransTypeID		INT,
	 @TypeDescription				 Varchar(200) , @FromDate		DATETIME	, @ToDate			DATETIME, @BreakFlag				BIT	

AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
		LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID

--- ######### CHECK  Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	
--- ######## Edit The Calendr Type Info ########### 
		UPDATE AccountUserCalendarTransTypes
			SET BreakFlag		= @BreakFlag		,
				DescriptionEn	= @TypeDescription  ,
				DescriptionAr	= @TypeDescription	,
				ToDate			= @ToDate			,
				FromDate		= @FromDate
		WHERE ID = @CalendarTransTypeID

END


 



-- SQL_STORED_PROCEDURE API_EditUser


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_EditUser] 
	 @CompanyID					INT			, @LanguageID			INT			, @AdminUserID		INT			, @UserID					INT	, 
	 @UserName					VARCHAR(200), @Mobile				VARCHAR(50) , @Email			VARCHAR(50)	, @UserBranchValidation		BIT	, 
	 @WorkAtHome				BIT			, @HomeMapUrl			VARCHAR(50) , @SOSAllowed		BIT			, @AllowOffline				BIT	,
	 @AutoCheckEveryMinutes		INT			, @Password				VARCHAR(50)	, @CalendarID		INT			, @AdminFlag				BIT	, 
	 @AllowCustomerVisits		BIT			, @AllowAddCustomers	BIT			, @TimeZone			VARCHAR(50)
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @AdminUserID


--- ############### CHECK  Account VALIDATION  #############
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
---- VALIDATION(3): CHECK THE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM AccountUsers 
	WHERE AccountID = @AccountID
	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
			IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Number of User Is Full, Please Contact The support system'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'عدد المستخدمين قد اكتمل، يرجى الاتصال بفريق الدعم'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END

--- ############ Edit The User Info ############## 
		UPDATE AccountUsers
			SET DescriptionEn			= @UserName					,
				DescriptionAr			= @UserName					, 
				Mobile					= @Mobile					,
				Email					= @Email					,
				UserBranchValidation	= @UserBranchValidation		,
				WorkAtHome				= @WorkAtHome				,
				HomeMapUrl				= @HomeMapUrl				, 
				SOSAllowed				= @SOSAllowed				,
				AllowOffline			= @AllowOffline				, 
				AutoCheckEveryMinutes	= @AutoCheckEveryMinutes	, 
				Password				= @Password					,
				CalendarID				= @CalendarID				, 
				AdminFlag				= @AdminFlag				, 
				AllowCustomerVisits		= @AllowCustomerVisits		, 
				AllowAddCustomers		= @AllowAddCustomers		, 
				TimeZone				= @TimeZone
		WHERE ID = @UserID

END



-- SQL_STORED_PROCEDURE API_EmptyTheCart
--CompanyID, LanguageID, UserID, OrderID, ProductID, Qty
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_EmptyTheCart]	 @CompanyID INT, @LanguageID	INT, @UserID INT, @OrderID	INT
AS
BEGIN
	DECLARE @CustID			INT
	DECLARE @SalesOrderID		INT
	DECLARE @Qty			INT

		------- FETCH THE INVOICE FOR THIS USER
	SELECT @SalesOrderID = ID
		FROM RetailSalesInvoices 
	WHERE SalesInvoiceStatusID	= 'Created'
	AND CustID					= (SELECT ReferenceID
										FROM GenUsers
									WHERE ID					= @UserID
									  AND UserReferenceTypeID	= 'Customers')
	AND CreatedSource			= 'TrioPlaza'
	AND CompanyID				= @CompanyID 
	
	DELETE FROM SalesorderTrans 
		WHERE SalesOrderID = @SalesOrderID
	
	DELETE FROM SalesOrderPayments
		WHERE SalesOrderID = @SalesOrderID

	EXECUTE [dbo].[SalesOrders_Create] NULL , @SalesOrderID , @CompanyID , @UserID, @LanguageID
END



-- SQL_STORED_PROCEDURE API_ERMS_Employee_CheckInfo

-- =============================================
-- Author:		<Author,Alabdullah alfuqaha,Name>
-- Create date: <Create Date, 8/27/2021,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ERMS_Employee_CheckInfo]			
		@UserID				INT	, @Password			VARCHAR(250)	,
		@LanguageID			INT				
AS
BEGIN

	DECLARE @ActiveUserID				BIT
	DECLARE @CompanyID					INT
	DECLARE @UserType					INT
	DECLARE @EmpID						INT
	DECLARE @ActiveEmpID				varchar(100)
	DECLARE	@UserPassword				varchar(250)
	DECLARE @Source						VARCHAR(250)
	DECLARE @ErrorMessage				VARCHAR(200)

	SELECT  @ActiveUserID	= Active
		FROM SysUser
	WHERE   ID	 = @UserID	

	SELECT Top(1) @CompanyID = CompanyID 
		FROM SysUserCompanies
	WHERE UserID = @UserID

	SELECT @UserPassword = Password
		FROM TrioUsers
	WHERE ID = @UserID

	IF @UserID IS NOT NULL
	BEGIN 	

		IF @ActiveUserID =	1
		BEGIN
			----CHECK EmpID 
		  	SELECT	@EmpID		 =  ID			,
					@ActiveEmpID = EmpStatusID
				FROM HrEmpTable 
			WHERE UserID		 = @UserID	

			IF ISNULL(@EmpID,0) > 0
			BEGIN

			IF @ActiveEmpID = 'On Duty'
				BEGIN

					SELECT @UserPassword	 = Password
							FROM  TrioUsers
						WHERE ID	 = @UserID

						IF @UserPassword <> @Password
						BEGIN

							INSERT INTO  TrioUserLogs
								(  Status		, UserID		, ApplicationSource	,
								   AppID		, LogInTime		, LogInNote			,
								   LogOutTime	, TriedPassword	
								)
							VALUES 
								( 'LogIn'		, @UserID		, @Source			, 
									NULL		, GETDATE()		, NULL				, 
									NULL		, @Password		
								) 

							SET @ErrorMessage	= 'Password is not Correct ...'

							IF @LanguageID = 2  
								SET @ErrorMessage	= '...كلمة المرور غير صحيحة'
		
							RAISERROR( @ErrorMessage , 18 , 1)
							RETURN

						END

						ELSE IF @Password = @UserPassword
						BEGIN

							INSERT INTO TrioUserLogs
								(  Status		, UserID		, ApplicationSource	,
									AppID		, LogInTime		, LogInNote			, 
									LogOutTime	, TriedPassword	
								)
							VALUES 
								( 'LogIn'		, @UserID		, @Source			, 
									NULL		, GETDATE()		, NULL				, 
									NULL		, @Password	
								)


							SELECT userID , @CompanyID CompanyID ,IIF( @languageID = 2 , FullNameAr , FullNameEn ) AS FullName , Image ,
									WorkCountryPhone Mobile ,WorkCountryEmail Email
								FROM  HrEmpTable
							WHERE UserID  = @UserID	

						END

				END

				ELSE
				BEGIN

					SET @ErrorMessage	= 'Employee is not Active,  Please Contact The Support Team'

					IF @LanguageID = 2
						SET @ErrorMessage	= 'الموظف غير مفعل  . الرجاء التواصل مع فريق الدعم'

					RAISERROR( @ErrorMessage , 18 , 1)
					RETURN
				END

			END

			ELSE
			BEGIN

				SET @ErrorMessage	= 'User is not Registered as a Employee,  Please Contact The Support Team'

				IF @LanguageID = 2
					SET @ErrorMessage	= 'المستخدم غير مسجل كموظف . الرجاء التواصل مع فريق الدعم'

				RAISERROR( @ErrorMessage , 18 , 1)
				RETURN

			END

		END

	END

	ELSE IF @UserID IS NULL
	BEGIN

		SET @ErrorMessage	= 'User is not Registered ,  Please Contact The Support Team'

		IF @LanguageID = 2
			SET @ErrorMessage	= 'المستخدم غير مسجل  . الرجاء التواصل مع فريق الدعم'

		RAISERROR( @ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE API_ERMS_GenUsers_CheckInfo
--CompanyID, LanguageID
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,8-30-2021 ,>
-- Description:	<Description, API_GenUsers_CheckInfo,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_GenUsers_CheckInfo]
		@UserID			INT	, @Password			VARCHAR(250)	,
		@LanguageID		INT		
AS 
BEGIN

	DECLARE	@UserPassword				VARCHAR(250)		DECLARE @Email							VARCHAR(250)
	DECLARE @ActiveUserID				BIT					DECLARE @UserTypeID						INT			
	DECLARE @CompanyID					INT					DECLARE @UserName						VARCHAR(200)			
	DECLARE @Source						VARCHAR(250)		DECLARE @Image							VARBINARY(max)			
	DECLARE @EmpID						INT					DECLARE @languageGenID					INT						
	DECLARE @ActiveEmpID				VARCHAR(100)		Declare @NationalityID					varchar(10)			
	DECLARE @Mobile 					varchar(50)			DECLARE @ErrorMessage					VARCHAR(200)						
	DECLARE @ReferenceID 				INT						
	DECLARE @UserTypeDescription		VARCHAR(250)			

	SELECT  @UserPassword	= Password	,		
			@ActiveUserID	= Active	,
			@Mobile			= Mobile	,
			@Email			=	Email	,
			@NationalityID	= NationalityID
		FROM GenUsers
	WHERE  ID = @UserID	
	
	SELECT @ActiveUserID = ParticipantStatusID  
		FROM ErmsParticipants 
	WHERE  ID = @ReferenceID

	SELECT	@UserTypeID = UserType	, @ReferenceID = ReferenceID	,
			@UserName=UserName		, @Image= UserImage				,
			@CompanyID=CompanyID	, @languageGenID=LANGUAGEID
		FROM   GenUsers 
	WHERE ID = @UserID

	IF @ActiveUserID =	1
	BEGIN
			
		IF @UserPassword <> @Password
		BEGIN

			INSERT INTO  TrioUserLogs
				(  Status		, UserID		, ApplicationSource	,
				   AppID		, LogInTime		, LogInNote			,
				   LogOutTime	, TriedPassword	
				)
			VALUES 
				( 'LogIn'		, @UserID		, @Source			, 
					NULL		, GETDATE()		, NULL				, 
					NULL		, @Password		
				) 

			SET @ErrorMessage		= 'Password is not Correct ...'

			IF @LanguageID = 2  
				SET @ErrorMessage	= '...كلمة المرور غير صحيحة'
		
			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @Password = @UserPassword
		BEGIN

			SELECT @UserTypeDescription = DescriptionEn
				FROM GenUserTypes 
			WHERE  ID = @UserTypeID
		
		
			INSERT INTO TrioUserLogs
					(  Status		, UserID		, ApplicationSource	,
						AppID		, LogInTime		, LogInNote			, 
						LogOutTime	, TriedPassword	
					)

			VALUES 
					( 'LogIn'		, @UserID		, @Source			, 
						NULL		, GETDATE()		, NULL				, 
						NULL		, @Password	
					)

				
			IF @UserTypeDescription = 'Participant'
			BEGIN 
				
				SELECT	@CompanyID  CompanyID		, @UserID  UserID	, @UserName  UserName			, @Image  Image			, 
						@Mobile		UserMobile		, @Email	UserEmail, @NationalityID		UserNationalityID				,			
						ID							, Code				, ParticipantStatusID			, ParticipantDate		, 
						MaritalStatusID				, ReligionID		, GenderID						, CityID , BirthDate	, 
						MaritalParentStatuesID		, Email				, ProfessionalSector			, EducationalLevel		, 
						FirstNameEn,SecondNameEn	, ThirdNameEn		, FamilyNameEn					, FirstNameAr			, 
						FullNameAr 					, NationalID		, SecurityNumberID				, AlternateMobile		, 
						MajorID						, FamilyNumber		, ThirdNameAr					, FamilyNameAr			,  
						FacebookName				, Disability		, @languageGenID  languageID	, FullNameEn			,
						 Address					, UniversityName	, SecondNameAr					, Mobile				, 							
						GraduationDate				, Location			, FamilyWorkMember				, NationalityID								
				FROM ErmsParticipants 									 
				WHERE ID = @ReferenceID									 
				RETURN													 
			END															 

				
			ELSE IF @UserTypeDescription = 'Company'
			BEGIN 
				
				SELECT	@CompanyID  CompanyID		, @UserID  UserID				, @UserName  UserName		, @Image  Image						,
						@Mobile		UserMobile		, @Email	UserEmail			, @NationalityID	UserNationalityID							,
						ID							, Code							, TransactionDate			, InstitutionNameAr					, 									
						InstitutionAddress			, CountryID , CityID			, InstitutionEmail			, InstitutionFax					,
						@languageGenID  languageID	, InstitutionNameEn				, InstitutionID				, SectorTypeID						,
						InstitutionPhone			, InstitutionEmployeeNumber		, ContractTypesInComapny	,
						EmployeeSpecialNeeds		, Location						, ProjectID					, InstitutionEmployeeNumberPartTime	,
						RecruitTypesInCompany		
					FROM ErmsInstitutionCard
				WHERE ID = @ReferenceID
				RETURN

			END

			ELSE IF @UserTypeDescription = 'Trainers'
			BEGIN 
							
				SELECT	@CompanyID AS CompanyID , @UserID as UserID , @UserName as UserName , @Image as Image		, @languageGenID as languageID	,
						@Mobile		UserMobile	, @Email	UserEmail						, @NationalityID		UserNationalityID			,
						ID	, Code				, TransactionDate	, TrainerNameAr			, TrainerNameEn			, 
						CountryID				, CityID			, EducationalLevelID	, MajorID , 
						TrainingHours			, FreeHours			, TrainerStatusID		, 
						MobilePhone				, Email  
					FROM ErmsTrainersTable
				WHERE ID = @ReferenceID
				RETURN	
				
			END
			
		ELSE
		BEGIN
	
			SET @ErrorMessage	= 'AcountType Is Not Define , ....  '
	
			IF @LanguageID = 2
				SET @ErrorMessage	= ' ...... , خطاء نوع الحساب غير معرف  .'
	
			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN
	
		END
			
			SELECT UserID , iiF( @languageID = 2 , FullNameAr , FullNameEn ) AS FullName , Image 
			
				FROM  HrEmpTable
			WHERE UserID = @UserID	
	
		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage	= 'Wrong email or phone number ,  Please Contact The Support Team'

		IF @LanguageID = 2
			SET @ErrorMessage	= 'خطاء في الايميل او رقم الهاتف . الرجاء التواصل مع فريق الدعم'

		RAISERROR( @ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE API_ERMS_GenUsers_Update
CREATE  PROCEDURE [dbo].[API_ERMS_GenUsers_Update]
		@UserID				INT					, @UserName			VARCHAR(255)	,
		@Email				VARCHAR(255)		, @Mobile			VARCHAR(50)		,
		@NationalityID		VARCHAR(255)		, @Image			VARBINARY(MAX)	, 
		@LanguageID			INT
		

AS
BEGIN

	DECLARE @OtherMobile		VARCHAR(50)				
	DECLARE @OtherEmail			VARCHAR(50)
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT @OtherMobile= Mobile
	FROM GenUsers
	WHERE ID <> @UserID and Mobile = @Mobile

	SELECT @OtherEmail= Email
	FROM GenUsers
	WHERE ID <> @UserID and Email = @Email

	IF ISNULL( @OtherMobile, '') = ''  and  ISNULL(@OtherEmail , '') = ''
	BEGIN
	
		UPDATE GenUsers
			SET UserName		= @UserName		,
				Email			= @Email		,
				Mobile			= @Mobile		,
				NationalityID	= @NationalityID ,
				UserImage		= @Image
		WHERE	ID = @UserID 


		SELECT	ID UserID		, UserName			,
				Email UserEmail , Mobile UserMobil	,
				NationalityID UserNationalityID		, UserImage Image 
		FROM GenUsers
		WHERE ID = @UserID	
		RETURN
		

	END 
	ELSE
	BEGIN

	SET @ErrorMessage = 'Mobile OR Email Already Existe '
				
	IF @LanguageID = 2
		SET @ErrorMessage = 'الهاتف او الايميل موجود مسبقاً  '
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE API_ERMS_GetInstitutionCardBranchContact
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-25-2021 ,>
-- Description:	<Description,API_ERMS_GetInstitutionCardBranchContac,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_GetInstitutionCardBranchContact]
	@InstitutionID						INT

AS
BEGIN

	SELECT Row_number() over( order by Name  ) AS LocalID	, ID		,
			CompanyID		,	 InstitutionID				, Name		,
			RoleID 			,	Mobile						, Email  
	INTO #ErmsInstitutionCardBranchContact
		FROM ErmsInstitutionCardBranchContact
	WHERE  InstitutionID=@InstitutionID	
	
	SELECT  * 
		FROM #ErmsInstitutionCardBranchContact
	RETURN

	DROP TABLE #ErmsInstitutionCardBranchContact

END


-- SQL_STORED_PROCEDURE API_ERMS_GetInstitutionCardBranches
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-25-2021 ,>
-- Description:	<Description,API_ERMS_GetInstitutionCardBranches>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_GetInstitutionCardBranches]
	@InstitutionID						INT

AS
BEGIN

	SELECT Row_number() over( order by BranchesName  ) AS LocalID	, ID	,
			CompanyID		,	 InstitutionID						, BranchesName	 ,
			BranchAddress	,	 BranchCountry						, BranchCity	  
	INTO #ErmsParticipantExperience
		FROM ErmsInstitutionCardBranchTrans
	WHERE  InstitutionID=@InstitutionID	

	SELECT  * 
			FROM #ErmsParticipantExperience
	RETURN

DROP TABLE #ErmsParticipantExperience

END


-- SQL_STORED_PROCEDURE API_ERMS_GetInstitutionCardJobOpportunities
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-25-2021 ,>
-- Description:	<Description,API_ERMS_GetInstitutionCardJobOpportunities>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_GetInstitutionCardJobOpportunities]

@InstitutionID						INT

AS
BEGIN

	DECLARE @TableLength			INT 
	DECLARE @Counter				INT 
	
	SET @Counter=1
	
	SELECT Row_number() over( order by ExactProfessionDescription ) AS LocalID	, ID	,
			CompanyID		,	 InstitutionID			,	JobRoleID	 ,
		ExactProfessionDescription	,	TotalTraineerRecruitment	,	GenderID ,
		NationalityID , WorkingHours , SocialSecurity , TrainingDuration , NumberOfParticipants Number ,
		Insurance , SalaryRangeStart , SalaryRangeEnd , RemainingParticipants
	INTO #ErmsInstitutionCardJobOpportunities
		FROM ErmsInstitutionCardJobOpportunities
	WHERE  InstitutionID=@InstitutionID	

	SELECT @TableLength = COUNT(ID) 
		FROM #ErmsInstitutionCardJobOpportunities

	 SELECT  * 
			FROM #ErmsInstitutionCardJobOpportunities
	RETURN

DROP TABLE #ErmsInstitutionCardJobOpportunities

END


-- SQL_STORED_PROCEDURE API_ERMS_GetParticipantExperience
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-25-2021 ,>
-- Description:	<Description,API_ERMS_GetParticipantExperience>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_GetParticipantExperience]

@ParticipantID						INT

AS
BEGIN

	SELECT Row_number() over( order by DescriptionEn,DescriptionAr  ) AS LocalID		, ID		, 
			CompanyID	, ParticipantID		, DescriptionEn	, DescriptionAr	, StartDate	, EndDate	, 
			Location	, CompanyIndustry	, CompanyName	, Note
	INTO #ErmsParticipantExperience
		FROM ErmsParticipantExperience
	WHERE  ParticipantID=@ParticipantID	

	 SELECT  * 
			FROM #ErmsParticipantExperience
	RETURN

DROP TABLE #ErmsParticipantExperience

END


-- SQL_STORED_PROCEDURE API_ERMS_GetParticipantFmailyInfo
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-25-2021 ,>
-- Description:	<Description,API_ERMS_GetParticipantFmailyInfo,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_GetParticipantFmailyInfo]

@ParticipantID						INT

AS
BEGIN

	DECLARE @TableLength			INT 
	DECLARE @Counter				INT 
	
	SET @Counter=1
	
	SELECT Row_number() over( order by FullNameEn,FullNameAr  ) AS LocalID,	ID	,CompanyID	,
		ParticipantID ,	FullNameEn			  , 
		FullNameAr	,  GenderID	 ,  Disability	  ,	DisabilityDescription ,
		DateOfBirth
	INTO #ErmsParticipantFamilyInfo
		FROM ErmsParticipantFamilyInfo
	WHERE  ParticipantID=@ParticipantID	

	SELECT @TableLength = COUNT(ID) 
		FROM #ErmsParticipantFamilyInfo

	 SELECT  * 
			FROM #ErmsParticipantFamilyInfo
	RETURN

	DROP TABLE #ErmsParticipantFamilyInfo

END


-- SQL_STORED_PROCEDURE API_ERMS_InstitutionCard_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_ERMS_InstitutionCard_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_InstitutionCard_Create]
			@ID							INT																		,
			@CompanyID					INT				, @Code									VARCHAR(50)		,
			@InstitutionID				VARCHAR(50)		, @SectorTypeID							INT				,
			@InstitutionNameAr			NVARCHAR(250)	, @InstitutionNameEn					VARCHAR(250)	,
			@CityID						VARCHAR(50)		, @InstitutionEmail						VARCHAR(250)	,
		    @RecruitTypesInCompany		INT				, @ContractTypesInComapny				INT				,
			@InstitutionAddress			VARCHAR(250)	, @CountryID							VARCHAR(50)		,
			@InstitutionFax				VARCHAR(250)	, @InstitutionPhone						VARCHAR(250)	,
			@InstitutionEmployeeNumber	DECIMAL(18,6)	, @InstitutionEmployeeNumberPartTime	DECIMAL(18,6)	,
			@WomanWorkingNumber			DECIMAL(18,6)	, @EmployeeSpecialNeeds					DECIMAL(18,6)	,
			@Location					NVARCHAR(50)	, @CreatedUser							INT				,
			@Note						NVARCHAR(MAX)
AS
BEGIN

	DECLARE @InstitutionCardSeqID			INT
	DECLARE @ErrorMessage					VARCHAR(250)
	DECLARE @CEREATEDATE					DATETIME

	SET @CEREATEDATE = GETDATE()

	IF ISNULL(	@Code	,''	)	=	''
	BEGIN

	SELECT	@InstitutionCardSeqID	= InstitutionEmployerCardSeqID
		FROM ErmsParameters
	WHERE ID = 1

	EXECUTE SysSequences_GenerateSequence		@InstitutionCardSeqID		,
												@CompanyID					,  @CEREATEDATE				, 
												@Code OUTPUT				, @ErrorMessage OUTPUT	, 1

	INSERT INTO ErmsInstitutionCard
        (   CompanyID							, Code								, InstitutionNameAr		, InstitutionNameEn			, 
			InstitutionID						, InstitutionAddress				, CountryID				, CityID					, 
			InstitutionEmail					, InstitutionFax					, InstitutionPhone		, InstitutionEmployeeNumber	,
			InstitutionEmployeeNumberPartTime	, WomanWorkingNumber				, EmployeeSpecialNeeds	, Location					, 
			CreatedUser							, Note								, CreatedDate			, SectorTypeID				,
			RecruitTypesInCompany				, ContractTypesInComapny
		)

	VALUES 
		(	@CompanyID							, @Code					, @InstitutionNameAr	, @InstitutionNameEn					,
			@InstitutionID						, @InstitutionAddress	, @CountryID			, @CityID								, 
			@InstitutionEmail					, @InstitutionFax		, @InstitutionPhone		, @InstitutionEmployeeNumber			,
			@InstitutionEmployeeNumberPartTime	, @WomanWorkingNumber	, @EmployeeSpecialNeeds	, @Location								, 
			@CreatedUser						, @Note 				, @CEREATEDATE, IIF( @SectorTypeID = 0 , NULL  , @SectorTypeID) , 
			IIF( @RecruitTypesInCompany = 0 , NULL  , @RecruitTypesInCompany) , IIF( @ContractTypesInComapny = 0 , NULL  , @ContractTypesInComapny)
		) 

		SET @ID = SCOPE_IDENTITY()

	END
	
	ELSE 
	BEGIN
	
		UPDATE ErmsInstitutionCard	
		SET	InstitutionNameAr					=	@InstitutionNameAr													,
			InstitutionNameEn					=	@InstitutionNameEn													, 
			InstitutionID						=	@InstitutionID														,
			SectorTypeID						=	IIF( @SectorTypeID = 0 , NULL  , @SectorTypeID)						,
			InstitutionAddress					=	@InstitutionAddress													,
			CountryID							=	@CountryID															,
			CityID								=	@CityID																,
			InstitutionEmail					=	@InstitutionEmail													,
			InstitutionFax						=	@InstitutionFax														,
			InstitutionPhone					=	@InstitutionPhone													,
			InstitutionEmployeeNumber			=	@InstitutionEmployeeNumber											,
			InstitutionEmployeeNumberPartTime	=	@InstitutionEmployeeNumberPartTime									,
			WomanWorkingNumber					=	@WomanWorkingNumber													,
			EmployeeSpecialNeeds				=	@EmployeeSpecialNeeds												,
			RecruitTypesInCompany				=	IIF( @RecruitTypesInCompany = 0 , NULL  , @RecruitTypesInCompany)	, 
			ContractTypesInComapny				=	IIF( @ContractTypesInComapny = 0 , NULL  , @ContractTypesInComapny)	, 
			Location							=	@Location															, 
			Note								=	@Note									
		WHERE Code	=	@Code

	SELECT @ID =ID
		FROM	ErmsInstitutionCard
	WHERE Code	=	@Code

	END
	
	SELECT @ID AS InstitutionID , @Code AS Code
	RETURN

END


-- SQL_STORED_PROCEDURE API_ERMS_InstitutionCardBranchContact_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-25-2021 ,>
-- Description:	<Description,API_ERMS_InstitutionCardBranchContact_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_InstitutionCardBranchContact_Create]

	@ID				INT				, @CompanyID		INT				,
	@Name			NVARCHAR(250)	, @Mobile			VARCHAR(50)		,
	@RoleID			INT				, @Email			VARCHAR(250)	,
	@InstitutionID	INT					


AS 
BEGIN 

	IF ISNULL(	@ID		, 0	)	=	0
	BEGIN

		INSERT INTO  ErmsInstitutionCardBranchContact
		(
			CompanyID		, Name		,	RoleID				,
			Mobile			, Email		,	InstitutionID
		)
	
		VALUES
		(
			@CompanyID		, @Name		,	 IIF( @RoleID = 0 , NULL  , @RoleID)			,	
			@Mobile			, @Email	,	 @InstitutionID
		)

		SET @ID = SCOPE_IDENTITY()

	END
	 
	ELSE
	BEGIN

		UPDATE ErmsInstitutionCardBranchContact
			 SET	
				Name				=	@Name								 ,
				RoleID				=	 IIF( @RoleID = 0 , NULL  , @RoleID) ,
				Mobile				=	@Mobile								 ,
				Email				=	@Email			
		WHERE ID = @ID

	END

	SELECT @ID ID
	RETURN 

END


-- SQL_STORED_PROCEDURE API_ERMS_InstitutionCardBranches_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-26-2021 ,>
-- Description:	<Description, API_ERMS_InstitutionCardBranches_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_InstitutionCardBranches_Create]
		@ID					INT				, @CompanyID		INT			,
		@BranchesName		NVARCHAR(50)	, @CityID			NCHAR(10) 	, 
		@CountryID			NCHAR(10)		, @BranchAddress	NVARCHAR(250), 
		@InstitutionID		INT					
			
AS
BEGIN
	IF ISNULL(	@ID		, 0	)	=	0
	BEGIN

		INSERT INTO  ErmsInstitutionCardBranchTrans
		(
			CompanyID		,	 InstitutionID		,	BranchesName	 ,
			BranchAddress	,	 BranchCountry		,	BranchCity	  
		)
	
		VALUES
		(
			@CompanyID		,	 @InstitutionID		, @BranchesName		, 
			@BranchAddress	,	 @CountryID			, @CityID	  
		)

		SET @ID = SCOPE_IDENTITY()

	END
	 
	ELSE
	BEGIN

		UPDATE ErmsInstitutionCardBranchTrans
		 SET 
			 BranchesName		=	@BranchesName		,
			 BranchAddress		=	@BranchAddress		,
			 BranchCountry		=	@CountryID			,
			 BranchCity			=	@CityID
		WHERE ID = @ID

	END
	
	SELECT @ID ID
	RETURN 

END


-- SQL_STORED_PROCEDURE API_ERMS_InstitutionCardEmployeeForm_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_ERMS_InstitutionCardEmmployeeForm_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_InstitutionCardEmployeeForm_Create]
		@CompanyID				INT				, @InstitutionID		INT		, 	
		@InstitutionCheckListID	INT				, @Yes					BIT		,
		@No						Bit				
AS
BEGIN

	DECLARE @DescriptionEn VARCHAR(255)
	DECLARE @DescriptionAr VARCHAR(255)
	DECLARE @ID				INT

	SELECT @ID = ID
		FROM ErmsInstitutionCardTrans
	WHERE InstitutionCheckListID = @InstitutionCheckListID AND 
				InstitutionID	 = @InstitutionID
	
	IF ISNULL(	@ID	, 0	)	= 0 
	BEGIN

		SELECT @DescriptionEn = DescriptionEn ,@DescriptionAr = DescriptionAr 
			FROM ErmsInstitutionCardCheckList

			INSERT INTO  ErmsInstitutionCardTrans
			(
				CompanyID		,	 InstitutionID		,	InstitutionCheckListID		,
				Yes				,	 No					,	DescriptionEn				,
				DescriptionAr
			)
		
			VALUES
			(
				@CompanyID		,	 @InstitutionID		,	 @InstitutionCheckListID 	, 
				@Yes			,	 @No				,	@DescriptionEn				,
				@DescriptionAr
			)

			SET @InstitutionID			= SCOPE_IDENTITY()
			SET @InstitutionCheckListID = SCOPE_IDENTITY()
		 
	END
	 
	ELSE
	BEGIN

		UPDATE ErmsInstitutionCardTrans
		 SET 
			 InstitutionID				=	@InstitutionID															,
			 InstitutionCheckListID		=	@InstitutionCheckListID 	,
			 Yes						=	@Yes																	,
			 No							=	@No								
		WHERE	InstitutionID			=	@InstitutionID	AND 
				InstitutionCheckListID	=	@InstitutionCheckListID	

	END
	
	SELECT @InstitutionID  InstitutionID , @InstitutionCheckListID  InstitutionCheckListID
	RETURN 


END


-- SQL_STORED_PROCEDURE API_ERMS_InstitutionCardJobOpportunities_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_ERMS_InstitutionCardJobOpportunities_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_InstitutionCardJobOpportunities_Create]
		@ID							INT				, @CompanyID				INT	,	@ExactProfessionDescription		NVARCHAR(MAX)	,
		@InstitutionID				INT				, @JobRoleID				INT ,	@NationalityID					VARCHAR(50)		, 
		@TotalTraineerRecruitment	INT				, @GenderID					INT ,	@TrainingDuration				Decimal(18, 6)	, 
		@WorkingHours				Decimal(18, 6)	, @SocialSecurity			Bit	,	@SalaryRangeStart				Decimal(18, 6)	,  
		@Number						INT				, @Insurance				Bit	,	 
		@SalaryRangeEnd				Decimal(18, 6)	, @RemainingParticipants	INT
AS
BEGIN
	
	IF ISNULL(	@ID		, 0	)	=	0
	BEGIN

		INSERT INTO  ErmsInstitutionCardJobOpportunities
			(
				CompanyID					,	 InstitutionID				,	JobRoleID			,
				ExactProfessionDescription	,	 TotalTraineerRecruitment	,	GenderID			,
				NationalityID				,	 WorkingHours				,	SocialSecurity		, 
				TrainingDuration			,	 NumberOfParticipants		,	Insurance			,
				SalaryRangeStart			,	 SalaryRangeEnd				,	RemainingParticipants
			)
	
		VALUES
			(
				@CompanyID					,	 @InstitutionID				,	IIF( @JobRoleID = 0 , NULL , @JobRoleID)			,
				@ExactProfessionDescription	,	 @TotalTraineerRecruitment	,	IIF( @GenderID = 0	, NULL  , @GenderID)			,
				@NationalityID				,	 @WorkingHours				,	@SocialSecurity		, 
				@TrainingDuration			,	 @Number					,	@Insurance			,
				@SalaryRangeStart			,	 @SalaryRangeEnd			,	@RemainingParticipants
			)

		SET @ID= SCOPE_IDENTITY()

	END
	 
	ELSE
	BEGIN

		 UPDATE ErmsInstitutionCardJobOpportunities
			 SET 
				JobRoleID					=	IIF( @JobRoleID = 0 , NULL , @JobRoleID)	,
				ExactProfessionDescription	=	@ExactProfessionDescription					,
				TotalTraineerRecruitment	=	@TotalTraineerRecruitment					,
				GenderID					=	IIF( @GenderID = 0 , NULL  , @GenderID)		,
				NationalityID				=	@NationalityID								,
				WorkingHours				=	@WorkingHours								,
				SocialSecurity				=	@SocialSecurity								,
				TrainingDuration			=	@TrainingDuration							,
				NumberOfParticipants		=	@Number										,
				Insurance					=	@Insurance									,
				SalaryRangeStart			=	@SalaryRangeStart							,
				RemainingParticipants		=   @RemainingParticipants
		WHERE ID = @ID

	END

	SELECT @ID ID
	RETURN 

END


-- SQL_STORED_PROCEDURE API_ERMS_Participant_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,8-16-2021 ,>
-- Description:	<Description,API_ERMS_Participant_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_Participant_Create]
	@CompanyID					INT				 ,	 @Code								VARCHAR(50)	 ,
	@NationalityID				VARCHAR(5)		 ,	 @NationalID						VARCHAR(50)	 ,
	@SecurityNumberID			NVARCHAR(50)	 ,	 @MaritalStatusID					INT			 ,
	@ReligionID					INT				 ,	 @GenderID							INT			 ,
	@CountryID					VARCHAR(5)		 ,	 @CityID							VARCHAR(5)	 ,
	@BirthDate					DATETIME		 ,	 @Address							VARCHAR(5)	 ,
	@AlternateMobile			VARCHAR(50)		 ,	 @Mobile							VARCHAR(50)	 ,
	@FamilyWorkMember			INT				 ,	 @MaritalParentStatuesID			INT			 ,
	@Email						NVARCHAR(50)	 ,	 @ProfessionalSector				INT			 ,
	@EducationalLevel			INT				 ,	 @UniversityName					VARCHAR(50)	 ,
	@MajorID					INT				 ,	 @ParticipantDate					DATETIME	 ,
	@FamilyNumber				INT				 ,	 @ParticipantStatusID				VARCHAR(50)	 ,
	@FirstNameEn				NVARCHAR(50)	 ,	 @SecondNameEn						NVARCHAR(50) ,
	@ThirdNameEn				NVARCHAR(50)	 ,	 @FamilyNameEn						NVARCHAR(50) ,
	@FirstNameAr				NVARCHAR(50)	 ,	 @ThirdNameAr						NVARCHAR(50) ,
	@SecondNameAr				NVARCHAR(50)	 ,	 @FamilyNameAr						NVARCHAR(50) ,
	@GraduationDate				DATETIME		 ,	 @Location							NVARCHAR(50) ,
	@FacebookName				NVARCHAR(50)	 ,	 @Disability						BIT			 ,
	@CreatedUser				INT				 ,	 
	@Note						NVARCHAR(MAX)			  
AS
BEGIN

	DECLARE @ParticipantID			INT		
	DECLARE @ParticipantSeqID		INT	
	DECLARE @FullNameEn				NVARCHAR(250)	
	DECLARE @FullNameAr				NVARCHAR(250)	
	DECLARE @USERtYPEID				INT
	DECLARE @UserName				VARCHAR(250)
	DECLARE @UserID					INT

	DECLARE @ErrorMessage			VARCHAR(250)

	SET @FullNameEn=CONCAT(@FirstNameEn,' ',@SecondNameEn,' ',@ThirdNameEn,' ',@FamilyNameEn)

	SET @FullNameAr=CONCAT(@FirstNameAr,' ',@SecondNameAr,' ',@ThirdNameAr,' ',@FamilyNameAr)

	SET @UserName = CONCAT(@FirstNameEn,' ',@FamilyNameEn)

	IF ISNULL(	@Code	,''	)	=	''
	BEGIN

		SELECT @ParticipantSeqID = ParticipantSeqID
			FROM ErmsParameters
		WHERE ID = 1

		EXECUTE SysSequences_GenerateSequence	@ParticipantSeqID	,
												@CompanyID			, @ParticipantDate		, 
												@Code OUTPUT		, @ErrorMessage OUTPUT	, 1

		INSERT INTO ErmsParticipants
				(	CompanyID			, Code						, FullNameEn		, FullNameAr			, 
					NationalityID		, NationalID				, SecurityNumberID	, CountryID				, 
					CityID				, BirthDate					, Address			, AlternateMobile		, 
					Mobile				, FamilyWorkMember			,  Email			, EducationalLevel		, 
					UniversityName		, MajorID					, ParticipantDate	, FamilyNumber			, 
					ParticipantStatusID	, FirstNameEn				, SecondNameEn		, ThirdNameEn			, 
					FamilyNameEn		, FirstNameAr				, ThirdNameAr		, SecondNameAr			, 
					FamilyNameAr		, GraduationDate			, Location			, FacebookName			, 
					Disability			, CreatedDate				, CreatedUser		, Note					, 
					MaritalStatusID		, ReligionID				, GenderID			, MaritalParentStatuesID, 
					ProfessionalSector	
					
				)

		VALUES	(	@CompanyID														, @Code					, @FullNameEn		,
					@FullNameAr														, @NationalityID		, @NationalID		, 
					@SecurityNumberID												,  @CountryID			, @CityID			,
					@BirthDate														, @Address				, @AlternateMobile	, 
					@Mobile															, @FamilyWorkMember		, @Email			,  
					@EducationalLevel												, @UniversityName		, @MajorID			,
					@ParticipantDate												, @FamilyNumber			, 'Created'			,
					@FirstNameEn													, @SecondNameEn			, @ThirdNameEn		, 
					@FamilyNameEn													, @FirstNameAr			, @ThirdNameAr		, 
					@SecondNameAr													, @FamilyNameAr			, @GraduationDate	,
					@Location														, @FacebookName			, @Disability		,
					GETDATE()														, @CreatedUser			, @Note				,
					IIF( @MaritalStatusID = 0 , NULL  , @MaritalStatusID)			,
					IIF( @ReligionID = 0	, NULL  , @ReligionID)					,
					IIF( @GenderID = 0	, NULL  , @GenderID)						,
					IIF( @MaritalParentStatuesID= 0 , NULL, @MaritalParentStatuesID), 
					IIF( @ProfessionalSector = 0 , NULL  , @ProfessionalSector) 	
				)

		SET @ParticipantID = SCOPE_IDENTITY()

	SELECT     @USERtYPEID	=   ID
		FROM  GenUserTypes
	where DescriptionEn = 'Participant'
	

	EXECUTE ErmsParticipants_FinalApprove null , @ParticipantID,@CompanyID ,@CreatedUser , 1

	END

	ELSE IF @Code <> ''
	BEGIN

		SELECT @ParticipantID = ID 
			FROM ErmsParticipants
		WHERE Code = @Code

		UPDATE ErmsParticipants
			SET CompanyID				= @CompanyID			,
				NationalityID			= @NationalityID		, NationalID				= @NationalID			, 
				BirthDate				= @BirthDate			, Address					= @Address				, 
				FamilyWorkMember		= @FamilyWorkMember		, EducationalLevel			= @EducationalLevel		, 
				UniversityName			= @UniversityName		, FirstNameEn				= @FirstNameEn			, 
				SecondNameEn			= @SecondNameEn			, FirstNameAr				= @FirstNameAr			,
				ThirdNameAr				= @ThirdNameAr			, GraduationDate			= @GraduationDate		,
				Location				= @Location				, FullNameEn				= @FullNameEn			,
				FullNameAr				= @FullNameAr			, SecurityNumberID			= @SecurityNumberID		, 
				CountryID				= @CountryID			, CityID					= @CityID				,
				AlternateMobile			= @AlternateMobile		, Mobile					= @Mobile				,
				Email					= @Email				, MajorID					= @MajorID				,
				ParticipantDate			= @ParticipantDate		, FamilyNumber				= @FamilyNumber			, 
				ParticipantStatusID		= @ParticipantStatusID	, ThirdNameEn				= @ThirdNameEn			,
				FamilyNameEn			= @FamilyNameEn			, SecondNameAr				= @SecondNameAr			, 
				FamilyNameAr			= @FamilyNameAr			, FacebookName				= @FacebookName			,
				Disability				= @Disability			, Note						= @Note					,
				ReligionID				= IIF( @ReligionID				= 0	, NULL  , @ReligionID)					,
				GenderID				= IIF( @GenderID				= 0	, NULL  , @GenderID)					,	
				MaritalParentStatuesID	= IIF( @MaritalParentStatuesID	= 0 , NULL	, @MaritalParentStatuesID)		, 
				MaritalStatusID			= IIF( @MaritalStatusID			= 0 , NULL  , @MaritalStatusID)				,
				ProfessionalSector		= IIF( @ProfessionalSector		= 0 , NULL  , @ProfessionalSector)			
		WHERE Code = @Code

	END

	SELECT @ParticipantID AS ParticipantID , @Code AS Code

	RETURN

END


-- SQL_STORED_PROCEDURE API_ERMS_Participant_ProjectEnroll
CREATE  PROCEDURE [dbo].[API_ERMS_Participant_ProjectEnroll]

@CompanyID				INT		,			@ParticipantID			INT		,					
@ProjectID				INT		,			@LanguageID				INT

AS
BEGIN

	DECLARE @Code						VARCHAR(50)				DECLARE	@EnrolledSeqID				INT
	DECLARE @EnrolledStatusID			VARCHAR(50)				DECLARE @EnrolledDate      			DATE
	DECLARE @ProjectStatusID			VARCHAR(50)				DECLARE @DescriptionAr				VARCHAR(250)
	DECLARE @ParticipantStatusID		VARCHAR(50)				DECLARE @ErrorMessage				VARCHAR(250)
	DECLARE @DescriptionEn				VARCHAR(250)			DECLARE @ProjectEnrolled			INT
	DECLARE @TransCount					INT						

	SELECT @ProjectStatusID = ProjectStatusID
		FROM ProjectTable
	WHERE ID = @ProjectID

	IF @ProjectStatusID NOT IN ('Created','Started')
	BEGIN
		
		SET @ErrorMessage = 'Project status should be created or started'

		IF @LanguageID = 2
			SET @ErrorMessage = 'Project status should be created or started'
	
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SELECT @ParticipantStatusID = ParticipantStatusID,
			@DescriptionEn		= CONCAT('Enroll In The Project Is Done' ,' ',FullNameEn) ,
			@DescriptionAr		= CONCAT('تم التسجيل في المشروع' ,' ',FullNameAr) 

		FROM ErmsParticipants
	WHERE ID = @ParticipantID

	IF @ParticipantStatusID NOT IN ('Active', 'Requested')
	BEGIN
		
		SET @ErrorMessage = 'Participant status should be active or requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'Participant status should be active or requested'
	
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM ErmsParticipantProjectEnrolled
	WHERE  ParticipantID			= @ParticipantID
		 AND EnrolledStatusID		NOT IN('Rejected' , 'Approved')

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		SET @ErrorMessage = ' This participant is enrolled in another project. ' 

		IF @LanguageID = 2
			SET @ErrorMessage = ' هذا المشارك  مسجل  في مشروع آخر ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM ErmsParticipantProjectEnrolled
	WHERE ParticipantID			= @ParticipantID
	  AND ProjectID				= @ProjectID
	  AND EnrolledStatusID		= 'Approved'

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		SET @ErrorMessage = 'this Participant already exists in this project Enrolled' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'this Participant already exists in this project Enrolled' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(PPE.ID)
		FROM ErmsParticipantProjectEnrolled PPE
	WHERE  PPE.ParticipantID		= @ParticipantID
	  AND EXISTS(SELECT 1
					FROM ProjectTable PT
						WHERE PT.ID				= PPE.ProjectID
						  AND ProjectStatusID	<> 'Closed')

	IF ISNULL(@TransCount, 0) > 0
	BEGIN

		SET @ErrorMessage = 'There is this Participant in another Project status not closed' 

		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد هذا المشارك في مشروع آخر وحالة المشروع غير مغلقة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SELECT	@EnrolledSeqID = ParticipantProjectEnrolledSeqID
		FROM ErmsParameters
	WHERE ID = 1

	IF 	@EnrolledSeqID IS NULL
	BEGIN

		SET @ErrorMessage = 'Project Enrolled Seq ID Is Not Defined In ERMS Parameter'

		IF @LanguageID = 2
			SET @ErrorMessage = 'Project Enrolled Seq ID Is Not Defined In ERMS Parameter'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	set @EnrolledDate	=GETDATE()
	
	EXECUTE SysSequences_GenerateSequence  	@EnrolledSeqID		, 
											@CompanyID			, @EnrolledDate			, 
											@Code		OUTPUT	, @ErrorMessage OUTPUT	,	1 
			
	INSERT INTO ErmsParticipantProjectEnrolled
		(
			CompanyID		, Code			 , EnrolledDate			  , EnrolledStatusID , 
			ProjectID		, ParticipantID	 , ParticipantInterviewID , DescriptionEn	 ,
			DescriptionAr	, CreatedDate
		)
	VALUES
		(
			@CompanyID		, @Code				, GETDATE()				, 'Created'			,
			@ProjectID		, @ParticipantID	, Null					, @DescriptionEn	,
			@DescriptionAr	, GETDATE()													
		)

	
	UPDATE ErmsParticipants
		SET ParticipantStatusID = 'Requested' --approve \\ Created --
	WHERE ID =  @ParticipantID

	SET @DescriptionEn = 'Participant requested'
	SET @DescriptionAr = 'Participant requested'

	EXECUTE ErmsParticipantLogs_CreateAutomatic @ParticipantID						, 'Requested'				, 
												NULL								,
												@DescriptionEn						, @DescriptionAr			,
												NULL								, NULL						,
												NULL								, NULL						,
												NULL								, NULL						,
												'ErmsParticipantProjectEnrolled'	, 0							,
												@CompanyID							, 0							,
												@LanguageID							, @ErrorMessage	 OUTPUT

	SELECT 'Request IN Process'
	RETURN

END



	
	




-- SQL_STORED_PROCEDURE API_ERMS_Participant_Registeration
CREATE PROCEDURE [dbo].[API_ERMS_Participant_Registeration]
	@UserName		VARCHAR(50)		,
	@NationalityID	VARCHAR(50)		, @Mobile 		VARCHAR(50)	,
	@Email			VARCHAR(50)		, @Password		VARCHAR(200)
AS
BEGIN
	DECLARE @CompanyID								INT			
	DECLARE @Code									VARCHAR(50)			DECLARE @ParticipationRequestSeqID				INT
	DECLARE @ErmsParticipationRequestStatusID		VARCHAR(50)			DECLARE @ParticipanID							INT		
	DECLARE @ParticipantSeqID						INT					DECLARE @Date									DATETIME		
	DECLARE	@UserReferenceTypeID					VARCHAR(250)		DECLARE @FoundMobile							VARCHAR(50)		
	DECLARE @UserID									INT					DECLARE	@ErrorMessage							NVARCHAR(250)		
	Declare @FoundEmail								varchar(255)		DECLARE @USERtYPEID								INT		
	DECLARE @languageID								INT 

	SET @Date = GETDATE()
	SET @Code = '****'
	SET @FoundMobile= ''
	SET @languageID = 1
	SET @FoundEmail = ''
	SET @CompanyID=1

	-- ##  check mobile number ## --
	SELECT @FoundMobile = Mobile
		FROM GenUsers
	WHERE Mobile = @Mobile

	IF ISNULL( @FoundMobile ,'')<>'' 
	BEGIN
		SET @ErrorMessage = 'Mobile already exist'
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	SELECT @foundEmail = Email
		FROM GenUsers
	WHERE Email = @Email

	IF ISNULL( @FoundEmail ,'')<>'' 
	BEGIN
		SET @ErrorMessage = 'Email already exist'
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	SELECT	@ParticipationRequestSeqID	= ParticipantSeqID
		FROM ErmsParameters
	WHERE ID = 1

	IF 	@ParticipationRequestSeqID IS NULL
	BEGIN

		SET @ErrorMessage = 'ERMS Participation Request Seq ID Is Not Defined In ERMS Parameter'
				
	IF @LanguageID = 2
		SET @ErrorMessage = 'ERMS Participation Request Seq ID Is Not Defined In ERMS Parameter'
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	EXECUTE SysSequences_GenerateSequence  	@ParticipationRequestSeqID	, 
											@CompanyID					, @Date					, 
											@Code			OUTPUT		, @ErrorMessage OUTPUT	, 1

	IF @ErrorMessage <> 'OK'
	BEGIN
		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN
	END
	
	SELECT     @USERtYPEID	=   ID
		FROM  GenUserTypes
	where DescriptionEn = 'Participant'
	

	INSERT INTO GenUsers
		(	
			CompanyID			, LanguageID			, Active		, UserType		,
			UserName			, NationalityID			, DateOfBirth	, GenderID		,
			Email				, Mobile				, Password		, UserImage		,
			SentEmailDate		, SentEmailCode			, SentSMSDate	, SentSMSCode	,
			CreatedSource		, UserReferenceTypeID	, ReferenceID	, CreatedDate	,
			CreatedUser			, Note					
		)
	VALUES
		(	
			@CompanyID			, @languageID			, 1				, @USERtYPEID	,
			@UserName			, @NationalityID		, NULL			, NULL			,
			@Email				, @Mobile				, @Password		, NULL			,
			NULL				, NULL					, NUll			, NULL			,
			'ERMS_APP'			, 'ERMS'				, NULL			, @Date			,
			NULL				, NULL					 
		)

		SET @UserID = SCOPE_IDENTITY()

	

	INSERT INTO ErmsParticipants
		(	
			CompanyID				, Code									,
			Mobile					, Email				, ParticipantDate	,
			ParticipantStatusID		, NationalityID		, CreatedDate
		)
	VALUES
		(	
			@CompanyID				,  @Code								, 
			@Mobile					, @Email			, @Date				,
			'Created'				, @NationalityID	, @Date	
		)
		
		SET @ParticipanID = SCOPE_IDENTITY()

		UPDATE  GenUsers
		SET ReferenceID = @ParticipanID
			WHERE ID = @UserID
	
		SELECT	@CompanyID  CompanyID		, @UserID  UserID			, @UserName  UserName			, UserImage					, 
				ErmsParticipants.ID			, Code						, ParticipantStatusID			, ParticipantDate			, 
				MaritalStatusID				, ReligionID				, ErmsParticipants.GenderID		, CityID , BirthDate		, 
				MaritalParentStatuesID		, ErmsParticipants.Email	, ProfessionalSector			, EducationalLevel			, 
				FirstNameEn,SecondNameEn	, ThirdNameEn				, FamilyNameEn					, FirstNameAr				, 
				FullNameAr 					, NationalID				, SecurityNumberID				, AlternateMobile			, 
				MajorID						, FamilyNumber				, ThirdNameAr					, FamilyNameAr				,  
				FacebookName				, Disability				, languageID					, FullNameEn				,
				 Address					, UniversityName			, SecondNameAr					, ErmsParticipants.Mobile	, 							
				GraduationDate				, Location					, FamilyWorkMember												
			FROM  GenUsers	GU
			LEFT JOIN ErmsParticipants ON ErmsParticipants.Id = GU.ReferenceID 
		WHERE GU.ID =  @UserID
END



-- SQL_STORED_PROCEDURE API_ERMS_ParticipantApplicationForms_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_ERMS_ParticipantApplicationForms_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_ParticipantApplicationForms_Create]
		@CompanyID				INT				, @ParticipantID		INT		, 	
		@ParticipantCheckListID	INT				, @Yes					BIT		,
		@No						Bit				, @NotApplicable		BIT		

AS
BEGIN

	DECLARE @DescriptionEn VARCHAR(255)
	DECLARE @DescriptionAr VARCHAR(255)
	DECLARE @ID				INT

	SELECT @ID = ID
		FROM ErmsParticipantApplicationForms
		WHERE ParticipantCheckListID = @ParticipantCheckListID and 
				participantID = @ParticipantID

	IF ISNULL(	@ID , 0	)	=	0
	BEGIN

	SELECT @DescriptionEn = DescriptionEn , @DescriptionAr =   DescriptionAr 
		FROM ErmsParticipantCheckList

		INSERT INTO  ErmsParticipantApplicationForms
		(
			CompanyID		,	ParticipantID		,	ParticipantCheckListID		,
			Yes				,	No					,	NotApplicable				,
			DescriptionEn	,	DescriptionAr
		)
	
		VALUES
		(
			@CompanyID		,	 @ParticipantID		,	 @ParticipantCheckListID	, 
			@Yes			,	 @No				,	 @NotApplicable				,
			@DescriptionEn	,	 @DescriptionAr
		)

		SET @ParticipantID			= SCOPE_IDENTITY()
		SET @ParticipantCheckListID = SCOPE_IDENTITY()
	 

	END
	 
	ELSE
	BEGIN

		UPDATE ErmsParticipantApplicationForms
		 SET 
			 ParticipantID				= @ParticipantID				,
			 ParticipantCheckListID		= @ParticipantCheckListID		,
			 Yes						= @Yes							,
			 No							= @No							,
			 NotApplicable				= @NotApplicable
		WHERE	ParticipantID			= @ParticipantID	AND 
				ParticipantCheckListID	= @ParticipantCheckListID	

	END
	

	SELECT @ParticipantID  ParticipantID , @ParticipantCheckListID  ParticipantCheckListID
	RETURN 

END


-- SQL_STORED_PROCEDURE API_ERMS_ParticipantExperience_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-25-2021 ,>
-- Description:	<Description,API_ERMS_ParticipantExperience_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_ParticipantExperience_Create]

	 @ID						INT				,	 @CompanyID 				INT				,
	 @ParticipantID				INT				,	 @DescriptionEn				NVARCHAR(250)	, 
	 @DescriptionAr				NVARCHAR(250)	,	 @StartDate					DATETIME		,
	 @EndDate					DATETIME		,	 @Location					VARCHAR(250)	,
	 @CompanyIndustry			INT				,	 @CompanyName				NVARCHAR(250)	,
	 @Note						NVARCHAR(500)

AS
BEGIN

	IF ISNULL(	@ID		, 0	)	=	0
	BEGIN

		INSERT INTO ErmsParticipantExperience
				(
					CompanyID	, ParticipantID		, DescriptionEn	 , DescriptionAr		,
					StartDate	, EndDate			, Location		 , CompanyIndustry		, 
					CompanyName	, Note
				)
		VALUES        
				(
					@CompanyID   , @ParticipantID	, @DescriptionEn	 , @DescriptionAr	 ,
					@StartDate	 , @EndDate			, @Location			 , iif (@CompanyIndustry = 0 , NULL , @CompanyIndustry) 	 , 
					@CompanyName , @Note
				)

		SET @ID=SCOPE_IDENTITY()
				
	END

	ELSE 
	BEGIN

		UPDATE ErmsParticipantExperience
			SET  CompanyID			= @CompanyID												,
				 ParticipantID		= @ParticipantID											,
				 DescriptionEn		= @DescriptionEn											, 
				 DescriptionAr		= @DescriptionAr											,
				 StartDate			= @StartDate												,
				 EndDate			= @EndDate													,
				 Location			= @Location													,
				 CompanyIndustry	= iif (@CompanyIndustry = 0 , NULL , @CompanyIndustry)		,
				 CompanyName		= @CompanyName												,
				 Note				= @Note			 
		WHERE ID = @ID

	END

	SELECT  @ID ID 
	RETURN 


END


-- SQL_STORED_PROCEDURE API_ERMS_ParticipantFamilyInfo_Create
--CompanyID, LanguageID
-- =============================================
-- Author:		<ABDULLAH,,Name>
-- Create date: <Create Date,8-25-2021 ,>
-- Description:	<Description,API_ERMS_ParticipantfamilyInfor_Create,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_ParticipantFamilyInfo_Create]

	@ID								INT				, @CompanyID 						INT					,
	@ParticipantID					INT				, @GenderID							INT					,
	@FullNameEn						VARCHAR(255)	, @FullNameAr						VARCHAR(255)		,											 
	@DateOfBirth					DATE			, @DisabilityDescription			VARCHAR(255)		,
	@Disability						BIT				
	
AS
BEGIN

	IF ISNULL(	@ID		, 0	)	=	0
	BEGIN

		INSERT INTO ErmsParticipantFamilyInfo
		 (
			CompanyID	,  ParticipantID ,	FullNameEn			  , 
			FullNameAr	,  GenderID		,  Disability	  ,	DisabilityDescription ,
			DateOfBirth							  
		 )
		VALUES 
		(
			@CompanyID	, @ParticipantID	,	@FullNameEn		,
			@FullNameAr	, @GenderID			,	@Disability		,	@DisabilityDescription	,
			@DateOfBirth
		)

		SET @ID=SCOPE_IDENTITY()

	END

	ELSE
	BEGIN

		UPDATE ErmsParticipantFamilyInfo
			SET  CompanyID				 = @CompanyID						 ,
				 ParticipantID			 = @ParticipantID					 , 
				 FullNameEn				 = @FullNameEn						 ,
				 FullNameAr				 = @FullNameAr						 , 
				 GenderID				 = @GenderID						 ,
				 Disability				 = @Disability		  				 , 
				 DisabilityDescription	 = @DisabilityDescription			 , 
				 DateOfBirth			 = @DateOfBirth
		WHERE ID = @ID
		 
	END

	SELECT  @ID ID 
	RETURN 

END


-- SQL_STORED_PROCEDURE API_ERMS_Trainers_UpLoadCV
CREATE  PROCEDURE [dbo].[API_ERMS_Trainers_UpLoadCV]	
	@UserID				INT		, @File				VARBINARY(MAX)	,
	@LanguageID			INT				
	
AS
BEGIN

	DECLARE @ErrorMessage	varchar(255)
	DECLARE @FileID			INT
	DECLARE @RecordID		INT

	SET @RecordID = @UserID
	
	
	IF @File IS NOT NULL
	BEGIN

		INSERT INTO SysAttachments	
		         (	MenuID			, RecordID		, CategoryID		, Description	,
					FileName		, FilePath		, AttachmentFile	, UrlLink		,
					CreatedBy		, CreatedDate	, SupportID			, Password		, 
					ApplicationID	, DeletedFlag	, DeletedDate
				 )

		VALUES       
				(	27193			, @RecordID		, 3					, ''			,
					NULL			, NULL			, @File				, NULL			,
					NULL			, GETDATE()		, 0					, NULL			,
					NULL			, NULL			, GETDATE()
				)

		SET @FileID	=	SCOPE_IDENTITY()

	END

	ELSE
	BEGIN

		SET @ErrorMessage = ' ERROR UPLOAD FILE  '
					
		IF @LanguageID = 2
			SET @ErrorMessage = 'خطاء في تحميل الملف  '
					
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
	END

END


-- SQL_STORED_PROCEDURE API_ERMS_Users_Login
--CompanyID, LanguageID
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_Gen_UserLogin,>
-- =============================================
CREATE PROCEDURE [dbo].[API_ERMS_Users_Login]
		@UserCode	VARCHAR(250)	, @Password			VARCHAR(250)	,
		@UserType	VARCHAR(250)	, @LanguageID		INT		
AS 
BEGIN

	DECLARE @UserID					INT						DECLARE	@UserPassword					VARCHAR(250)
	DECLARE @ActiveUserID			BIT						DECLARE @ErrorMessage					VARCHAR(200)
	DECLARE @CompanyID				INT						DECLARE @Email							VARCHAR(250)
	DECLARE @Source					VARCHAR(250)			DECLARE @UserTypeID						VarCHAR(250)
	DECLARE @EmpID					INT						DECLARE @UserName						VARCHAR(200)
	DECLARE @ActiveEmpID			VARCHAR(100)			DECLARE @Image							VARBINARY(max)
	DECLARE @Mobile 				varchar(50)				DECLARE @languageGenID					INT						
	DECLARE @ReferenceID 			INT						Declare @NationalityID					varchar(10)
	DECLARE @UserTypeDescription	VARCHAR(250)

 IF @UserType <> 'Employee'
 BEGIN

	SELECT  @UserPassword	= Password	,
			@UserID			= ID		,
			@ActiveUserID	= Active	,
			@Mobile			= Mobile	,
			@Email			=	Email	,
			@NationalityID	= NationalityID
		FROM GenUsers
	WHERE  Mobile = @UserCode OR  Email = @UserCode
	
	SELECT @ActiveUserID = ParticipantStatusID  
		FROM ErmsParticipants 
	WHERE  ID = @ReferenceID

	SELECT	@UserTypeID = UserType		, @ReferenceID	 = ReferenceID	,
			@UserName	= UserName		, @Image		 = UserImage	,
			@CompanyID	= CompanyID		, @languageGenID = LANGUAGEID
		FROM GenUsers 
	WHERE ID = @UserID

	IF @ActiveUserID =	1
	BEGIN
			
		IF @UserPassword <> @Password
		BEGIN

			INSERT INTO  TrioUserLogs
							(  Status		, UserID		, ApplicationSource	,
							   AppID		, LogInTime		, LogInNote			,
							   LogOutTime	, TriedPassword	
							)
						VALUES 
							( 'LogIn'		, @UserID		, @Source			, 
								NULL		, GETDATE()		, NULL				, 
								NULL		, @Password		
							) 

			SET @ErrorMessage		= 'Password is not Correct ...'

			IF @LanguageID = 2  
				SET @ErrorMessage	= '...كلمة المرور غير صحيحة'
		
			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN
			END

			ELSE IF @Password = @UserPassword
			BEGIN

			
			SELECT @UserTypeDescription = DescriptionEn
				FROM GenUserTypes 
			WHERE  ID = @UserTypeID
			
			
				INSERT INTO TrioUserLogs
								(  Status		, UserID		, ApplicationSource	,
									AppID		, LogInTime		, LogInNote			, 
									LogOutTime	, TriedPassword	
								)
				VALUES 
								( 'LogIn'		, @UserID		, @Source			, 
									NULL		, GETDATE()		, NULL				, 
									NULL		, @Password	
								)

			IF @UserTypeDescription <> @UserType
			BEGIN
					SET @ErrorMessage	= ConCat(@UserType, ' wrong Information  ...')

						IF @LanguageID = 2  
							SET @ErrorMessage	= ConCat(@UserType, ' خطاء في المعلومات .....')
		
						RAISERROR( @ErrorMessage , 18 , 1)
						RETURN
						END

				IF @UserTypeDescription = 'Participant'
				BEGIN 
					
					SELECT	@CompanyID  CompanyID		, @UserID  UserID	, @UserName  UserName			, @Image  Image			,
							@Mobile		UserMobile		, @Email	UserEmail, @NationalityID		UserNationalityID				,
							ID							, Code				, ParticipantStatusID			, ParticipantDate		, 
							MaritalStatusID				, ReligionID		, GenderID						, CityID , BirthDate	, 
							MaritalParentStatuesID		, Email				, ProfessionalSector			, EducationalLevel		, 
							FirstNameEn,SecondNameEn	, ThirdNameEn		, FamilyNameEn					, FirstNameAr			, 
							FullNameAr 					, NationalID		, SecurityNumberID				, AlternateMobile		, 
							MajorID						, FamilyNumber		, ThirdNameAr					, FamilyNameAr			,  
							FacebookName				, Disability		, @languageGenID  languageID	, FullNameEn			,
							 Address					, UniversityName	, SecondNameAr					, Mobile				, 							
							GraduationDate				, Location			, FamilyWorkMember				, NationalityID									
					FROM ErmsParticipants 									 
					WHERE ID = @ReferenceID									 
					RETURN													 
				END															 

				
				ELSE IF @UserTypeDescription = 'Company'
				BEGIN 
					
					SELECT	@CompanyID  CompanyID		, @UserID  UserID				, @UserName  UserName		, @Image  Image						, 
							@Mobile		UserMobilr		, @Email	UserEmail, @NationalityID		UserNationalityID						,
							ID							, Code							, TransactionDate			, InstitutionNameAr					, 									
							InstitutionAddress			, CountryID , CityID			, InstitutionEmail			, InstitutionFax					,
							@languageGenID  languageID	, InstitutionNameEn				, InstitutionID				, SectorTypeID						,
							InstitutionPhone			, InstitutionEmployeeNumber		, ContractTypesInComapny	,
							EmployeeSpecialNeeds		, Location						, ProjectID					, InstitutionEmployeeNumberPartTime	,
							RecruitTypesInCompany		
						FROM ErmsInstitutionCard
					WHERE ID = @ReferenceID
					RETURN

				END

				ELSE IF @UserTypeDescription = 'Trainer'
				BEGIN 
								
					SELECT	@CompanyID AS CompanyID , @UserID as UserID , @UserName as UserName , @Image as Image		, @languageGenID as languageID	,
							@Mobile		UserMobile		, @Email	UserEmail, @NationalityID		UserNationalityID						,
							ID	, Code				, TransactionDate	, TrainerNameAr			, TrainerNameEn			, 
							CountryID				, CityID			, EducationalLevelID	, MajorID , 
							TrainingHours			, FreeHours			, TrainerStatusID		, 
							MobilePhone				, Email  
						FROM ErmsTrainersTable
					WHERE ID = @ReferenceID
					RETURN		
				END
				
				

				ELSE
				BEGIN

					SET @ErrorMessage	= 'AcountType Is Not Define , ....  '

					IF @LanguageID = 2
						SET @ErrorMessage	= ' ...... , خطاء نوع الحساب غير معرف  .'

					RAISERROR( @ErrorMessage , 18 , 1)
					RETURN

				END

			END
		END

		ELSE
		BEGIN

			SET @ErrorMessage	= 'Wrong email or phone number ,  Please Contact The Support Team'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'خطاء في الايميل او رقم الهاتف . الرجاء التواصل مع فريق الدعم'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END
	END

	Else IF @UserType = 'Employee'
	BEGIN
	--#######################################		login employee  ####################################################################--

	SELECT  @UserID			= ID		,
			@ActiveUserID	= Active
		FROM SysUser
	WHERE   UserCode = @UserCode

	SELECT Top(1) @CompanyID = CompanyID 
		FROM SysUserCompanies
	WHERE UserID = @UserID

	SELECT @UserPassword = Password
		FROM TrioUsers
	WHERE UserCode = @UserCode

	IF @UserID IS NOT NULL
	BEGIN 	

		IF @ActiveUserID =	1
		BEGIN
			----CHECK EmpID 
		  	SELECT	@EmpID		 =  ID			,
					@ActiveEmpID = EmpStatusID
				FROM HrEmpTable 
			WHERE UserID		 = @UserID	

			IF ISNULL(@EmpID,0) > 0
			BEGIN

			IF @ActiveEmpID = 'On Duty'
				BEGIN

					SELECT @UserPassword = Password
							FROM  TrioUsers
						WHERE UserCode = @UserCode

						IF @UserPassword <> @Password
						BEGIN

							INSERT INTO  TrioUserLogs
									(  Status		, UserID		, ApplicationSource	,
									   AppID		, LogInTime		, LogInNote			,
									   LogOutTime	, TriedPassword	
									)
							VALUES 
									( 'LogIn'		, @UserID		, @Source			, 
										NULL		, GETDATE()		, NULL				, 
										NULL		, @Password		
									) 

							SET @ErrorMessage	= 'Password is not Correct ...'

							IF @LanguageID = 2  
								SET @ErrorMessage	= '...كلمة المرور غير صحيحة'
		
							RAISERROR( @ErrorMessage , 18 , 1)
							RETURN

						END

						ELSE IF @Password = @UserPassword
						BEGIN

							INSERT INTO TrioUserLogs
									(  Status		, UserID		, ApplicationSource	,
										AppID		, LogInTime		, LogInNote			, 
										LogOutTime	, TriedPassword	
									)
							VALUES 
									( 'LogIn'		, @UserID		, @Source			, 
										NULL		, GETDATE()		, NULL				, 
										NULL		, @Password	
									)


							SELECT userID , @CompanyID CompanyID ,IIF( @languageID = 2 , FullNameAr , FullNameEn ) AS FullName , Image ,
									WorkCountryPhone Mobile , WorkCountryEmail Email
								FROM  HrEmpTable
							WHERE UserID  = @UserID	


						END
				END

				ELSE
				BEGIN

					SET @ErrorMessage	= 'Employee is not Active,  Please Contact The Support Team'

					IF @LanguageID = 2
						SET @ErrorMessage	= 'الموظف غير مفعل  . الرجاء التواصل مع فريق الدعم'

					RAISERROR( @ErrorMessage , 18 , 1)

					RETURN
				END

			END

			ELSE
			BEGIN

				SET @ErrorMessage	= 'User is not Registered as a Employee,  Please Contact The Support Team'

				IF @LanguageID = 2
					SET @ErrorMessage	= 'المستخدم غير مسجل كموظف . الرجاء التواصل مع فريق الدعم'

				RAISERROR( @ErrorMessage , 18 , 1)

				RETURN

			END
		END
	END

		ELSE IF @UserID IS NULL
		BEGIN

			SET @ErrorMessage	= 'User is not Registered ,  Please Contact The Support Team'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'المستخدم غير مسجل  . الرجاء التواصل مع فريق الدعم'

			RAISERROR( @ErrorMessage , 18 , 1)

			RETURN
		END

	END

END


-- SQL_STORED_PROCEDURE API_Gen_Employee_ChangeImage
--CompanyID, LanguageID
-- =============================================
-- Author:		<Abdullah,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_TrioUsers_ChangeImage,>
-- =============================================
CREATE PROCEDURE [dbo].[API_Gen_Employee_ChangeImage]
	@UserID			INT			, @LanguageID		INT		,
	@Image			VARBINARY(MAX)				
AS
BEGIN

	DECLARE @ErrorMassege		VARCHAR(255)
	
	IF ISNULL(	@Image		,0) = 0 
	BEGIN
		UPDATE HrEmpTable
			SET	 Image = CONVERT(VARBINARY(MAX), @Image)
		WHERE ID = @UserID
	END
	
	ELSE 
	BEGIN
		IF @LanguageID = 1 
		BEGIN 
			SET @ErrorMassege	= 'Image is Wrong...'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	
		IF @LanguageID =2 
		BEGIN 
			SET @ErrorMassege	= '...الصورة  السابقة غير صحيحة'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	
		SELECT 'Updated Successfully' Done
		RETURN 
	END

END



-- SQL_STORED_PROCEDURE API_Gen_GenUsers_ChangeImage
--CompanyID, LanguageID
-- =============================================
-- Author:		<Abdullah,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_GenUsers_ChangeImage,>
-- =============================================
CREATE  PROCEDURE [dbo].[API_Gen_GenUsers_ChangeImage]
		@UserID			INT					, @LanguageID		INT				,
		@Image			varbinary(MAX)				
AS
BEGIN

	DECLARE @ErrorMassege		VARCHAR(255)
	
	IF ISNULL(	@Image		,0) = 0 
	BEGIN
		UPDATE GenUsers
			SET	 UserImage = CONVERT(VARBINARY(MAX), @Image)
		WHERE ID = @UserID
	END

	ELSE 
	BEGIN
		IF @LanguageID = 1 
		BEGIN 
			SET @ErrorMassege	= 'The Image is Wrong...'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END

		IF @LanguageID =2 
		BEGIN 
			SET @ErrorMassege	= '...الصورة  السابقة غير صحيحة'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	
		SELECT 'Updated Successfully ' Done
		RETURN 
	END


END


### SQL_STORED_PROCEDURE dbo.API_Gen_GenUsers_ChangePassword 
--CompanyID, LanguageID
-- =============================================
-- Author:		<Abdullah,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_Users_ChangePassword,>
-- =============================================
CREATE  PROCEDURE [dbo].[API_Gen_GenUsers_ChangePassword]
		@UserID			INT				,  @OldPassword		VARCHAR(250)	,
		@NewPassword	VARCHAR(250)	,  @LanguageID		INT							
AS
BEGIN

	DECLARE @OldUserPassword	VARCHAR(250)
	DECLARE @ErrorMassege		VARCHAR(200)

	SELECT @OldUserPassword = Password
		FROM  GenUsers
	WHERE ID = @UserID
	
	IF 	@OldUserPassword = @OldPassword
	BEGIN
		UPDATE GenUsers
			SET	 Password = @NewPassword
		WHERE ID = @UserID
	
		SELECT @UserID ID
		RETURN 
	END

	ELSE 
	BEGIN
		IF @LanguageID = 1 
		BEGIN 
			SET @ErrorMassege	= 'The Old Password is Wrong...'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END

		IF @LanguageID =2 
		BEGIN 
			SET @ErrorMassege	= '...كلمة المرور السابقة غير صحيحة'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END

	END 
		
END



-- SQL_STORED_PROCEDURE API_Gen_Users_ChangePassword
--CompanyID, LanguageID
-- =============================================
-- Author:		<Abdullah,,Name>
-- Create date: <Create Date,8-17-2021 ,>
-- Description:	<Description, API_Users_ChangePassword,>
-- =============================================
CREATE  PROCEDURE [dbo].[API_Gen_Users_ChangePassword]
		@UserID			INT				,  @OldPassword		VARCHAR(250)	,
		@NewPassword	VARCHAR(250)	,  @LanguageID		INT							
AS
BEGIN

	DECLARE @OldUserPassword	VARCHAR(250)
	DECLARE @ErrorMassege		VARCHAR(200)

	SELECT @OldUserPassword = Password
		FROM  TrioUsers
	WHERE ID = @UserID
	
	IF 	@OldUserPassword = @OldPassword
	BEGIN
		UPDATE TrioUsers
			SET	 Password = @NewPassword
		WHERE ID = @UserID
	

		SELECT @UserID ID
		RETURN 
	END

	ELSE 
	BEGIN
		IF @LanguageID = 1 
		BEGIN 
			SET @ErrorMassege	= 'The Old Password is Wrong...'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END

		IF @LanguageID =2 
		BEGIN 
			SET @ErrorMassege	= '...كلمة المرور السابقة غير صحيحة'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END

	END 
		
END



-- SQL_STORED_PROCEDURE API_GetBestSellerProducts

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_GetBestSellerProducts]	@CompanyID INT, @LanguageID	INT, @UserID INT
AS
BEGIN

	DECLARE @DescriptionEn						VARCHAR(50)
	DECLARE @DescriptionAr						VARCHAR(50)
	DECLARE @Date								DATETIME
	DECLARE @CountVisitedProduct				INT
	DECLARE @CustGroupID						INT

	IF ISNULL(@UserID ,0) <> 0
	BEGIN
		SELECT @CustGroupID = CustGroupID
			FROM CustTable
		WHERE ID IN (SELECT ReferenceID
						FROM GenUsers
					WHERE ID					= @UserID
					  AND UserReferenceTypeID	= 'Customers')
	END 
	ELSE 
	BEGIN 
		SET @CustGroupID = 1
	END 

	SELECT DISTINCT
			P.ID																		ProductID							, 
			IIF(@LanguageID = 1, P.DescriptionEn , P.DescriptionAr )					ProductName							,
			P.ProductTypeID																ProductTypeID						,
			P.ProductImage																ProductImage						, 
			IIF (ISNULL(PP.SalesPrice		 , 0) = 0 ,
				 ISNULL(P.SalesPrice		 , 0)	  , 
						PP.SalesPrice				  )									SalesPrice							, 
			IIF (ISNULL(PP.PromotedSalesPrice, 0) = 0 ,
				 ISNULL(P.PromotedSalesPrice , 0)	  ,
				  PP.PromotedSalesPrice )												PromotedSalesPrice					,
			IIF (ISNULL(PP.PromotedSalesPrice + 
				( PP.PromotedSalesPrice* TC.TaxPercentage/100) ,0) = 0 
				,ISNULL(P.PromotedSalesPrice + 
				(P.PromotedSalesPrice* TC.TaxPercentage/100),0)  , 
				PP.PromotedSalesPrice + 
				( PP.PromotedSalesPrice* TC.TaxPercentage/100)  ) 						PromotedSalesPriceAfterTax			,
			IIF (ISNULL(PP.SalesPrice 
				+ (PP.SalesPrice* TC.TaxPercentage/100),0)	= 0 ,
				ISNULL(P.SalesPrice + (P.SalesPrice* TC.TaxPercentage/100),0) ,		
				PP.SalesPrice + (PP.SalesPrice* TC.TaxPercentage/100) )					SalesPriceAfterTax					,		   
			IIF (F.Type = 'Favorite',1 , 0 ) 											FavoriteFlag						,
			ISNULL(PO.Offer,0)															OffersFlag							,
			IIF (CPI.Qty > 0 , CPI.Qty , 0)												Qty									,
			ISNULL(UnitAmount,0)														UnitAmount							, 
			ISNULL(NetTotalBeforeDiscount,0)											NetTotalBeforeDiscount				, 
			ISNULL(Discount ,0) 														Discount							,
			ISNULL(CashDiscount,0)														CashDiscount						,
			ISNULL(NetTotalAfterDiscount,0)												NetTotalAfterDiscount				, 
			ISNULL(TotalTax	 ,0)														TotalTax							,
			ISNULL(NetTotalAfterTax	,0)													NetTotalAfterTax					, 
			ISNULL(P.ParentProductID,0)													ParentProductID						,
			CONVERT(INT , 0)															NumberOfVisited						,
			--ISNULL(UP.NumberOfVisited , 0)											NumberOfVisited						,
			--CONVERT(DATE, UP.CreatedDate)												CreatedDate							, 
			P.ImageFileName																ImageFileName
			INTO #InvUserProducts
			FROM InvUserProducts UP
			LEFT JOIN InvProducts P ON UP.ProductID = P.ID
			LEFT JOIN (SELECT ProductID , Type
								FROM InvUserProducts WHERE Type = 'Favorite' AND CustUserID = @UserID) F ON UP.ProductID = F.ProductID 
			LEFT JOIN (SELECT ProductID , ISNULL(SalesPrice,0) SalesPrice , ISNULL(PromotedSalesPrice,0) PromotedSalesPrice 
								FROM  InvProductPrices 
							WHERE ISNULL(OFFER , 0) = 0 
							  AND (CustGroupID		= @CustGroupID)) pp on pp.ProductID = P.ID 

			LEFT JOIN (SELECT ProductID , Offer 
								FROM API_CheckOffersofProduct(@CompanyID, NULL ,@UserID) ) PO ON PO.ProductID = P.ID 
			LEFT JOIN (SELECT * 
								FROM API_GetCartProductInfo (@CompanyID , NULL, @UserID, 'P_GetBestSellerProducts' )) CPI ON CPI.ProductID = P.ID 
			LEFT JOIN LedgerTaxCodes TC ON TC.ID	= P.TaxCodeID
	WHERE UP.Type			= 'Visit'
	  AND P.CompanyID		= @CompanyID
	  AND P.ProductTypeID	= 'Item'
	--ORDER BY CONVERT(DATE, UP.CreatedDate)

	SELECT SUM(NumberOfVisited) TotalNumberOfVisited , ProductID
		INTO #NumberOfVisitedProducts 
		FROM #InvUserProducts
	GROUP BY ProductID
		
	UPDATE	#InvUserProducts
		SET  NumberOfVisited = TotalNumberOfVisited
	FROM  #InvUserProducts U
	LEFT JOIN   #NumberOfVisitedProducts N ON N.ProductID = U.ProductID
	


	SELECT  TOP 10 
			ProductID				, ProductName		, ProductTypeID					, ProductImage				, SalesPrice	,
			PromotedSalesPrice		, FavoriteFlag		, OffersFlag					, Qty						, UnitAmount	, 
			NetTotalBeforeDiscount	, Discount			, CashDiscount					, NetTotalAfterDiscount		, TotalTax		, 
			NetTotalAfterTax		, ParentProductID	, PromotedSalesPriceAfterTax	, SalesPriceAfterTax		, ImageFileName
	FROM #InvUserProducts
	WHERE SalesPrice > 0
	ORDER BY ISNULL(NumberOfVisited , 0) DESC

	DROP TABLE #InvUserProducts
	DROP TABLE #NumberOfVisitedProducts

END



-- SQL_STORED_PROCEDURE API_GetCustomerDataCheckIn


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- ============================================= 
CREATE PROCEDURE[dbo].[API_GetCustomerDataCheckIn] 
	 @CompanyID		INT				, @LanguageID			INT				, @UserID		INT				,  
	 @Latitude		DECIMAL(18,6)	, @Longitude			DECIMAL(18,6)	, @zoom			DECIMAL(18,6)	
AS
BEGIN
	DECLARE @AccountID					INT						DECLARE @BranchID							INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage				VARCHAR(MAX)			DECLARE @ReturnValue						VARCHAR(MAX)			DECLARE @UserMapUrl					varchar(MAX)
	DECLARE @AccountMapUrl				varchar(MAX)			DECLARE @DistanceVariance					DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus					VARCHAR(200)			DECLARE @AccountStatus						VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime					DATETIME				DECLARE @UserBranchValidation				BIT						DECLARE @CalendarID					INT			
	DECLARE @LastVisitID				INT						DECLARE @Duration							DECIMAL(18,6)			DECLARE @CheckInTime				DATETIME
	DECLARE @CustomerLatitude			DECIMAL(18,6)			DECLARE @CustomerLongitude					DECIMAL(18,6)			DECLARE @Customerzoom				DECIMAL(18,6)
	DECLARE @CustomerMapURL				varchar(MAX)			DECLARE @AllowedDistanceVariance			DECIMAL(18,6)
	DECLARE @CustomerID					INT
	DECLARE @SelectedCustomerID			INT						DECLARE @SelectedCustomerDescription		INT
	DECLARE @ReasonOfVisitID			INT
	DECLARE @Note						varchar(MAX)
	
	SET @UserMapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE		= CONVERT(DATE,GETDATE())

	---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.EmpStatusID								, 
			@AccountID					= A.CompanyID										,
			@CalendarID					= AU.CalendarID								,
			@UserBranchValidation		= ISNULL(AU.UserBranchValidation , 0 )		,
			@AllowedDistanceVariance	= ISNULL(A.AllowedDistanceVariance,0)		
		FROM   HrEmpTable AU
			LEFT JOIN TrioTracerParameter A ON A.ID = AU.CompanyID
	WHERE AU.ID = @UserID

	SELECT	C.ID							CustID				,
			C.MapUrl						MapURL				,  
			A.AllowedDistanceVariance		DistanceVariance	,
			@UserID							UserID 
		INTO #UserCustomer
	FROM CustTable C
	LEFT JOIN TrioTracerParameter A ON A.ID = C.CompanyID
	WHERE 1 = 2

	DELETE FROM #UserCustomer

	
	BEGIN
		DECLARE AccountCustomers CURSOR FOR
			SELECT  ID , MapUrl
				FROM CustTable
			WHERE	CompanyID	= @AccountID
				
		OPEN AccountCustomers
			
		FETCH NEXT FROM AccountCustomers INTO	@CustomerID , @CustomerMapURL
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @CustomerLatitude = ( SELECT SUBSTRING(@CustomerMapURL, 
							CHARINDEX('"latitude":', @CustomerMapURL) + LEN('"latitude":'), 
							CHARINDEX(',"longitude":', @CustomerMapURL) 
							- CHARINDEX('"latitude":', @CustomerMapURL) - LEN('"latitude":')))

			SET @CustomerLongitude = (SELECT SUBSTRING(@CustomerMapURL, 
							CHARINDEX('"longitude":', @CustomerMapURL) + LEN('"longitude":'), 
							CHARINDEX(',"zoom":', @CustomerMapURL) 
							- CHARINDEX('"longitude":', @CustomerMapURL) - LEN('"longitude":')) )

			SET @Customerzoom = (SELECT SUBSTRING(@CustomerMapURL, 
							CHARINDEX('"zoom":', @CustomerMapURL) + LEN('"zoom":'), 
							CHARINDEX('}', @CustomerMapURL) 
							- CHARINDEX('"zoom":',@CustomerMapURL) - LEN('"zoom":')))
			
			SET @DistanceVariance = 0
			--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@CustomerLatitude, @Latitude, @CustomerLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				INSERT INTO #UserCustomer
				(CustID			, MapURL			, DistanceVariance  , UserID)
				VALUES 
				(@CustomerID	, @CustomerMapURL	, @DistanceVariance , @UserID )
			END

		FETCH NEXT FROM AccountCustomers INTO  @CustomerID , @CustomerMapURL
		END
		CLOSE AccountCustomers
		DEALLOCATE AccountCustomers
	END

	SET @SelectedCustomerID = (SELECT TOP 1 CustID  FROM #UserCustomer 
		ORDER BY ISNULL(DistanceVariance , 0) ASC )
	
	SELECT	C.ID							CustID				,
			C.MapUrl						MapURL				,  
			A.AllowedDistanceVariance		DistanceVariance		
		INTO #ReturnedUserCustomer
	FROM CustTable C
	LEFT JOIN TrioTracerParameter A ON A.ID = C.CompanyID
	WHERE 1 = 2

	DELETE FROM #UserCustomer
	WHERE UserID = @UserID
	
	SELECT ID As CustomerID, DescriptionEn AS CustomerName , CONVERT(DATE,(SELECT GETDATE())) AS DATE , CONVERT(Time,(SELECT GETDATE())) AS Time ,
		MapUrl , @ReasonOfVisitID AS ReasonOfVisitID , @Note As Note ,
		IIF (ID = ISNULL(@SelectedCustomerID,0) , 1 , 0 ) As NearestCustomerFlag
		from  CustTable 
	WHERE CompanyID = @AccountID


END



-- SQL_STORED_PROCEDURE API_GetEmailSettings

CREATE PROCEDURE [dbo].[API_GetEmailSettings]

	 @CompanyID INT 
AS
BEGIN
DECLARE @EnableSsl		  INT
DECLARE @Host			  varchar(255)
DECLARE @Port			  INT
DECLARE @ServerUserName   varchar(255)
DECLARE @ServerPassword   varchar(255)


   SELECT @EnableSsl	  = smtpEnableSsl   , 
		  @Host			  =	smtpHost		,
		  @ServerPassword = smtpPassword	,
		  @ServerUserName = smtpUserName	,
		  @Port			  = smtpPort
   FROM Sys_CompanyInfo
   WHERE ID = @CompanyID

   SELECT @EnableSsl EnableSsl, @Host Host, @ServerPassword ServerPassword, @ServerUserName ServerUserName, @Port Port
   RETURN 

END



-- SQL_STORED_PROCEDURE API_GetEmailSettings_Portal


create PROCEDURE [dbo].[API_GetEmailSettings_Portal]

	 @CompanyID INT, @EmailSettingID INT = 0, @EmailTemplateID INT = 0 
AS
BEGIN
	DECLARE @EnableSsl		  INT
	DECLARE @Host			  varchar(255)
	DECLARE @Port			  INT
	DECLARE @ServerUserName   varchar(255)
	DECLARE @ServerPassword   varchar(255)
	DECLARE @EmailSubject   varchar(255)
	DECLARE @EmailBody   varchar(max)
	DECLARE @AttachmentReportPath   varchar(500)
	

    /************************************************************************************************
	If no @EmailSettingID is received, or if received but no data is found in Sys_EmailSettings, 
	then return general email settings from Sys_CompanyInfo 
	*************************************************************************************************/
	
	DECLARE @RETURN_GENERAL_SETTING BIT = 0
   
    IF @EmailSettingID = 0
    BEGIN
		SET @RETURN_GENERAL_SETTING = 1
    END
    ELSE
    BEGIN
		SELECT @EnableSsl	  = smtpEnableSsl   , 
			  @Host			  =	smtpHost		,
			  @ServerPassword = smtpPassword	,
			  @ServerUserName = smtpUserName	,
			  @Port			  = smtpPort
	    FROM Sys_EmailSettings
	    WHERE ID = @EmailSettingID

	    IF @@ROWCOUNT = 0
		BEGIN
			SET @RETURN_GENERAL_SETTING = 1
		END
    END


    IF @RETURN_GENERAL_SETTING = 1
    BEGIN
	   SELECT @EnableSsl	  = smtpEnableSsl   , 
			  @Host			  =	smtpHost		,
			  @ServerPassword = smtpPassword	,
			  @ServerUserName = smtpUserName	,
			  @Port			  = smtpPort
	   FROM Sys_CompanyInfo
	   WHERE ID = @CompanyID
	END
   
    /* Get the Email template if EmailTemplateID has value: */
    IF @EmailTemplateID > 0
	Begin
		Declare @CompanyReportsPath VARCHAR(500)
		SELECT @EmailSubject = [Description], @EmailBody = HtmlBody, @AttachmentReportPath = ISNULL(AttachmentReportPath,''), @CompanyReportsPath = ISNULL(ReportsPath,'') FROM Sys_CompanyInfo C  LEFT JOIN Sys_EmailTemplates ET ON ET.CompanyID = C.ID WHERE C.ID = 1 AND ET.ID = @EmailTemplateID
		set @AttachmentReportPath = @CompanyReportsPath + @AttachmentReportPath
		--TODO
		--If the EmailBody needs any replacement from a record, do it here
	END

    SELECT @EnableSsl EnableSsl, @Host Host, @ServerPassword ServerPassword, @ServerUserName ServerUserName, @Port Port, @EmailSubject EmailSubject, @EmailBody EmailBody, @AttachmentReportPath AttachmentReportPath
    RETURN 

END



-- SQL_STORED_PROCEDURE API_GetLanguages

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================

CREATE PROCEDURE  [dbo].[API_GetLanguages]		@CompanyID INT, @UserID		INT
AS
BEGIN

	SELECT L.ID , Description , LanguageImage , IIF(LanguageID = L.ID , 1, 0)As SelectedFlag ,IIF(RightToLeft = 1 , 'rtl' ,'ltr')As Direction
		FROM Sys_Languages L
		LEFT JOIN (SELECT LanguageID 
						FROM GenUsers
					WHERE ID					= @UserID
					  AND UserReferenceTypeID	= 'Customers')CU ON L.ID = CU.LanguageID
	where L.ID in (1,2)


END



-- SQL_STORED_PROCEDURE API_GetProducts

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_GetProducts] 
	@CompanyID INT, @LanguageID INT, @UserID INT, @CategoryID VARCHAR(250)
AS
BEGIN

	DECLARE @DescriptionEn						VARCHAR(50)
	DECLARE @DescriptionAr						VARCHAR(50)
	DECLARE @Date								DATETIME
	DECLARE @CountVisitedProduct				INT

	SELECT DISTINCT
			P.ID														ProductID					,
			IIF(@LanguageID = 1 ,P.DescriptionEn , P.DescriptionAr )	ProductName					,
			ProductTypeID												ProductTypeID				,
			PP.SalesPrice												SalesPrice					, 
			PP.PromotedSalesPrice										PromotedSalesPrice			, 
			IIF (UP.Type = 'Favorite',1 , 0 ) 							FavoriteFlag				,
			ISNULL(PO.Offer,0) 											OffersFlag					, 
			IIF(CPI.Qty > 0 , CPI.Qty , 0)								Qty							, 
			UnitAmount													UnitAmount					, 
			NetTotalBeforeDiscount										NetTotalBeforeDiscount		,
			Discount													Discount					,
			CashDiscount												CashDiscount				, 
			NetTotalAfterDiscount										NetTotalAfterDiscount		, 
			TotalTax													TotalTax					,
			NetTotalAfterTax											NetTotalAfterTax			,
			P.ParentProductID  											ParentProductID  
	 FROM InvProducts P
			LEFT JOIN (SELECT ProductID, Type 
						FROM InvUserProducts 
							WHERE Type ='Favorite' AND CustUserID = @UserID)									UP ON P.ID = UP.ProductID
			LEFT JOIN (SELECT * 
							FROM API_GetProductPrices ( @CompanyID, @CategoryID, @UserID, 'P_GetProducts' ))	PP ON PP.ProductID = P.ID
			LEFT JOIN (SELECT ProductID , Offer 
							FROM API_CheckOffersofProduct(@CompanyID, @CategoryID, @UserID))					PO ON PO.ProductID = P.ID
			LEFT JOIN (SELECT * 
							FROM API_GetCartProductInfo (@CompanyID, @CategoryID, @UserID, 'P_GetProducts'))	CPI ON CPI.ProductID = P.ID
	WHERE @CategoryID				IN (SELECT ID CatID FROM DBO.ConvertFromStringToIntArray(P.ParentProductID))
	  AND CompanyID					= @CompanyID
	  AND ISNULL(PP.SalesPrice,0)	> 0

END


### SQL_STORED_PROCEDURE dbo.API_GetVisitedProducts 

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_GetVisitedProducts ]	@CompanyID INT, @LanguageID	INT, @UserID INT
AS
BEGIN

	DECLARE @DescriptionEn						VARCHAR(50)
	DECLARE @DescriptionAr						VARCHAR(50)
	DECLARE @Date								DATETIME
	DECLARE @CountVisitedProduct				INT

	SELECT DISTINCT
			P.ID																				ProductID					, 
			IIF(@LanguageID = 1, P.DescriptionEn , P.DescriptionAr )							ProductName					,
			P.ProductTypeID																		ProductTypeID				,
			P.ProductImage																		ProductImage				, 
			IIF (ISNULL(PP.SalesPrice		 , 0) = 0 ,
				 ISNULL(P.SalesPrice		 , 0)	  , 
						PP.SalesPrice				  )											SalesPrice					, 
			IIF (ISNULL(PP.PromotedSalesPrice, 0) = 0 ,
				 ISNULL(P.PromotedSalesPrice , 0)	  ,
				  PP.PromotedSalesPrice )														PromotedSalesPrice			,
			IIF (ISNULL(PP.PromotedSalesPrice + 
				( PP.PromotedSalesPrice* TC.TaxPercentage/100) ,0) = 0 
				,ISNULL(P.PromotedSalesPrice + 
				(P.PromotedSalesPrice* TC.TaxPercentage/100),0)  , 
				PP.PromotedSalesPrice + 
				( PP.PromotedSalesPrice* TC.TaxPercentage/100)  ) 								PromotedSalesPriceAfterTax	,
			IIF (ISNULL(PP.SalesPrice 
				+ (PP.SalesPrice* TC.TaxPercentage/100),0)	= 0 ,
				ISNULL(P.SalesPrice + (P.SalesPrice* TC.TaxPercentage/100),0) ,		
				PP.SalesPrice + (PP.SalesPrice* TC.TaxPercentage/100) )							SalesPriceAfterTax			,
			IIF (F.Type = 'Favorite',1 , 0 ) 													FavoriteFlag				,
			ISNULL(PO.Offer,0)																	OffersFlag					,
			IIF (CPI.Qty > 0 , CPI.Qty , 0)														Qty							,
			UnitAmount																			UnitAmount					, 
			NetTotalBeforeDiscount																NetTotalBeforeDiscount		, 
			Discount																			Discount					,
			CashDiscount																		CashDiscount				,
			NetTotalAfterDiscount																NetTotalAfterDiscount		, 
			TotalTax																			TotalTax					,
			NetTotalAfterTax																	NetTotalAfterTax			, 
			P.ParentProductID																	ParentProductID				,
			ISNULL(UP.NumberOfVisited , 0)														NumberOfVisited				,
			CONVERT(DATE, UP.CreatedDate)														CreatedDate					,
			P.ImageFileName																		ImageFileName			
			INTO #InvUserProducts
			FROM InvUserProducts UP
			LEFT JOIN InvProducts P ON UP.ProductID = P.ID
			LEFT JOIN (SELECT ProductID , Type	FROM InvUserProducts WHERE Type = 'Favorite' AND CustUserID = @UserID) F ON UP.ProductID = F.ProductID 
			LEFT JOIN (SELECT * FROM API_GetProductPrices (@CompanyID, Null, @UserID, 'P_GetVisitedProducts' )) pp on pp.ProductID = P.ID
			LEFT JOIN (SELECT ProductID , Offer FROM API_CheckOffersofProduct(@CompanyID, NULL ,@UserID) ) PO ON PO.ProductID = P.ID 
			LEFT JOIN (SELECT * FROM API_GetCartProductInfo ( @CompanyID , NULL, @UserID, 'P_GetVisitedProducts' )) CPI ON CPI.ProductID = P.ID 
			LEFT JOIN LedgerTaxCodes TC ON TC.ID	= P.TaxCodeID
	WHERE UP.Type		= 'Visit'
	  AND CustUserID	= @UserID
	  AND P.CompanyID	= @CompanyID
	ORDER BY CONVERT(DATE, UP.CreatedDate)

	SELECT TOP 10
			ProductID				, ProductName			, ProductTypeID		, ProductImage					, SalesPrice			, PromotedSalesPrice	, FavoriteFlag				,
			OffersFlag				, Qty					, UnitAmount		, NetTotalBeforeDiscount		, Discount				, CashDiscount			, NetTotalAfterDiscount		,
			TotalTax				, NetTotalAfterTax		, ParentProductID	, PromotedSalesPriceAfterTax	, SalesPriceAfterTax	, ImageFileName
	FROM #InvUserProducts
	ORDER BY ISNULL(NumberOfVisited , 0) DESC

	DROP TABLE #InvUserProducts

END



-- SQL_STORED_PROCEDURE API_LOG_Customer_Create
CREATE PROCEDURE [dbo].[API_LOG_Customer_Create] 
	 @CompanyID				INT				, @UserID			INT				, @CustID				INT				, 
	 @CustDescription		varchar(250)	, @Address			VARCHAR(250)	, @Mobile				VARCHAR(250)	,
	 @Email					varchar(250)	, @CustGroupID		INT				, @PaymentTermID		INT				, 
	 @CustTypeID			INT				, @TaxNumber		INT				, @CreditLimitExceed	INT				,
	 @RegistrationNumber	INT				, @LanguageID		INT	
AS
BEGIN

	--SELECT COUNT(ID)
	--	FROM CustTable	
	--WHERE ID = @CustID

	--IF( @CustID = 0 )
	--BEGIN

	--INSERT INTO CustTable
 --        (	ParentID					, Code							, CustGroupID			, CustTypeID				, 
	--			DescriptionEn				, DescriptionAr					, LegalName				, InvoiceCustID				, 
	--			CustUserID					, AccountStatusID				, IndustryID			, CustPostingProfileID		,
	--			PaymentTermID				, ReceiptMethodID				, InsuranceCustGroupID	, InvestorTypeID			, 
	--			CurrencyID					, ConsiderParentCredit			, CreditBlocked			, AllowOverdue				,
	--			IgnoreCreditLimit			, CreditLimit					, CreditLimitExceed		, AllowInvoicesTransactions	,
	--			AllowReceiptsTransactions	, IncludeNonWithdrawnCheques	, ExpiryDate			, RegistrationNumber		, 
	--			RegistrationCityOfIssue		, Tel							, Mobile				, Fax						,
	--			WebSite						, Logo							, Email					, EmailSO					,
	--			EmailInvoice				, LinkedIn						, MapUrl				, CountryID					,
	--			State						, CityID						, DistrictID			, Street					,
	--			PostCode					, BuildingNo					, SecondaryNo			, ShortAddress				, 
	--			Address						, SalesManID					, OrgCategoryID			, TaxNumber					,
	--			TaxGroupID					, TaxExemptionNumber			, VendID				, OldCustNum				,
	--			Note
	--	)
	--VALUES        
	--	(		0							, '***'							, @CustGroup			, @CustType					,
	--			@CustName					, @CustName						, null					, 0							,
	--			0							, null							, 0						, 0							,
	--			@PaymentTerm				, 0								, 0						, null						,
	--			null						, 0								, 0						, 0							,
	--			0							, 0								, 0						, 0							,
	--			0							, 0								, null					, null						,
	--			0							, null							, @Mobile				, null						,
	--			null						, null							, @Email				, null						,
	--			null						, null							, null					, null						,
	--			null						, 0								, 0						, null						,
	--			null						, null							, null					, null						,
	--			@Address					, 0	 							, 0						, null						,
	--			0							, null							, 0						, null						,
	--			null
	--	) 
		
	--	set @CustID = SCOPE_IDENTITY()

	--	EXECUTE CustTable_Create null,@CustID , @companyID , @UserID , @languageID   

	--END
	--ELSE
	--BEGIN

	--	UPDATE CustTable
	--		SET DescriptionEn	= @CustName		,
	--			DescriptionAr	= @CustName		,
	--			Address			= @Address		,
	--			Mobile			= @Mobile		,
	--			Email			= @Email		,
	--			Code			= @Code			,
	--			CustGroupID		= @CustGroup	,
	--			PaymentTermID	= @PaymentTerm	,
	--			CustTypeID		= @CustType
	--		WHERE ID = @CustID 
	--END

	SELECT(SELECT TOP(1) ID CustID		, IIF(1 = 1 ,DescriptionEn, DescriptionAr) CustomerName		,
						 Address		, Mobile													, 
						 Email			, Code														,
						 CustGroupID	, PaymentTermID												,
						 CustTypeID	
		FROM CustTable
	for json Path , WITHOUT_ARRAY_WRAPPER)

END


-- SQL_STORED_PROCEDURE API_LOG_CustomerContact_Create
CREATE PROCEDURE [dbo].[API_LOG_CustomerContact_Create] 
	 @CompanyID			INT					, @UserID			INT					, @CustContactID		INT					,
	 @CustID			INT					, @Description		VARCHAR(250)		, @Email				varchar(250)		, 
	 @Mobile			VARCHAR(250)		, @LanguageID		INT	
AS
BEGIN

	--SELECT COUnt(ID)
	--	FROM CustContacts
	--WHERE ID = @CustContactID	

	--IF( @CustContactID = 0 )
	--BEGIN

	--	INSERT INTO CustContacts
 --            (
	--			CompanyID				, CustID				, DescriptionEn		,
	--			DescriptionAr			, PrimaryContact		, RoleID			,
	--			ContactReferenceTypeID	, Telephone				, Mobile			, 
	--			Fax						, Email					, Address			, 
	--			Note
	--		)
	--	VALUES        
	--		(	@CompanyID				, @CustID				, @DescriptionEn	,
	--			@DescriptionEn			, NULL					, NULL				,
	--			NULL					, NULL					, @Mobile			,
	--			NULL					, @Email				, NULL				,
	--			NULL
	--		)

	--END
	--ELSE
	--BEGIN

	--UPDATE CustContacts
	--	SET DescriptionEn	= @DescriptionEn	, 
	--		DescriptionAr	= @DescriptionEn	,
	--		Mobile			= @Mobile			,
	--		Email			= @Email
	--	WHERE ID = @CustContactID

	--END


	SELECT(	 SELECT TOP(1) ID as ContactID , IIF( 1 = 1 ,DescriptionEn, DescriptionAr) ContactName ,	
				 '0786214695' Mobile		, 'redacted@example.com' Email			
			FROM CustContacts
			FOR JSON PATH , WITHOUT_ARRAY_WRAPPER )


ENd


-- SQL_STORED_PROCEDURE API_LOG_DeleteSalesBasket
CREATE PROCEDURE [dbo].[API_LOG_DeleteSalesBasket] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	 	
AS
BEGIN

	select *
	from SalesInvoiceTrans

	--delete from SalesInvoiceTrans
	--	where id=@salesInvoiceID
END


-- SQL_STORED_PROCEDURE API_LOG_Delivery_Close
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,2-1-2021,>
-- Description:	<CashVan Sataus Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CV_Delivery_Close] 
		@CompanyID INT, @LanguageID INT, @UserID INT
AS
BEGIN
	DECLARE @ReturendValue				VARCHAR(250)
	DECLARE	@ErrorMessage				VARCHAR(250)
	DECLARE @DeliveryID					INT
	DECLARE @ClosingID					INT
	DECLARE @SalesManID					INT

	SET @SalesManID =	@UserID

		SELECT	@ClosingID	=	 ISNULL(ID,0)
			FROM SalesDeliveryClosing
		WHERE	CONVERT(DATE, ClosingDate)	 =	CONVERT(DATE, GETDATE())  
				AND SalesManID				 =	@SalesManID

	--##############SalesDeliveryClosing##############

	IF ISNULL(@ClosingID,0) = 0
	BEGIN

		INSERT INTO SalesDeliveryClosing
					(	CompanyID		, ClosingStatusID	, ClosingDate	, DescriptionEn		,
						DescriptionAr	, SalesManID		, CashierID		, CreatedDate		,
						CreatedUser		, PostedDate		, PostedUser	)
			VALUES	
					(	@CompanyID		, 'Created'			, GETDATE()		, ''				,
						''				, @SalesManID		, NULL			, GETDATE()			,
						@SalesManID		, NULL				, NULL			)

		SET @ClosingID =SCOPE_IDENTITY()
	END

	--##############SalesDeliveryCashClosing##############

	INSERT INTO SalesDeliveryCashClosing
			(	CompanyID					, SelectFlag		, SalesDeliveryID			,
				TotalAmount					, TotalProducts		, SalesDeliveyClosingID		
			)        
	SELECT		SD.CompanyID				, 0					, SD.ID						,
				SD.NetTotalAfterDiscount	, COUNT(SDT.ID)		, @ClosingID
		FROM    SalesDelivery SD
			INNER JOIN SalesDeliveryTrans SDT ON SD.ID=SDT.SalesDeliveryID
		WHERE	SD.SalesManID				=	@SalesManID	
			AND SD.SalesDeliveryStatusID	=	'Delivered'	
			AND SD.ID NOT IN	(SELECT SalesDeliveryID 
									FROM	SalesDeliveryCashClosing)				
				Group By SD.CompanyID	, SD.ID		, SD.NetTotalAfterDiscount

	--##############SalesDeliveryReturnClosing##############

	INSERT INTO SalesDeliveryReturnClosing
					(	CompanyID					, SelectFlag		, SalesDeliveryID		,
						TotalAmount					, TotalProducts		, SalesDeliveyClosingID	,
						RejectionReasonID			, ClosingActionID	
					)        
	SELECT				SD.CompanyID				, 0					, SD.ID					,
						SD.NetTotalAfterDiscount	, COUNT(SDT.ID)		, @ClosingID			,
						SD.RejectionReasonID		, 0
		FROM    SalesDelivery SD
			INNER JOIN SalesDeliveryTrans SDT ON SD.ID=SDT.SalesDeliveryID
		WHERE	SD.SalesManID					=	@SalesManID	
			AND SD.SalesDeliveryStatusID		=	'Picked'		
			AND ISNULL(SD.RejectionReasonID,0)	>	0
			AND SD.ID NOT IN	(SELECT SalesDeliveryID 
									FROM	SalesDeliveryReturnClosing)
				Group By SD.CompanyID	, SD.ID		, SD.NetTotalAfterDiscount	,SD.RejectionReasonID
		
		SET @ReturendValue	= 'Done'
		
		RETURN
END


-- SQL_STORED_PROCEDURE API_LOG_Delivery_Confirm
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,2-1-2021,>
-- Description:	<CashVan Sataus Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_LOG_Delivery_Confirm] 
		@CompanyID INT, @LanguageID INT, @OrderID INT , @StatusID VARCHAR(50) , @UserID INT
AS
BEGIN


	
	DECLARE @ReturendValue				VARCHAR(250)
	DECLARE @RejectionReason			NVARCHAR(250)
	DECLARE	@ErrorMessage				VARCHAR(250)
	DECLARE @DeliveryID					INT

	SET @DeliveryID	=	@OrderID

	IF @StatusID IS NOT NULL
	BEGIN

		IF @StatusID = 'Fetched'
		BEGIN

			UPDATE SalesDelivery
				SET	SalesDeliveryStatusID	= 'Picked'		,
					PostedUser				= @UserID		,
					PostedDate				= GETDATE()
			WHERE ID = @DeliveryID

		END

		ELSE IF @StatusID = 'Picked' AND @RejectionReason IS NULL
		BEGIN

			EXECUTE SalesDelivery_FinalApprove NULL , @DeliveryID  , @CompanyID  , @UserID  , @LanguageID

		END

		ELSE
		BEGIN

			SET @ErrorMessage = 'Status Must Be Fetched Or Picked'

			IF @LanguageID = 2
				SET @ErrorMessage = 'لابد ان تكون الحالة مجلوبة أو سحبت '
		
			RAISERROR(@ErrorMessage , 18 , 1)

			RETURN
		END

		EXECUTE API_LOG_DELIVERY_SetOrderLogs @OrderID ,@StatusID , @UserID

		SET @ReturendValue = 'Done'
		
		RETURN

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Must Be Fetched'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مجلوبة'
		
		RAISERROR(@ErrorMessage , 18 , 1)

		RETURN

	END

END


-- SQL_STORED_PROCEDURE API_LOG_Delivery_GetClose
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,2-1-2021,>
-- Description:	<CashVan Sataus Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CV_Delivery_GetClose] 
		@CompanyID INT, @LanguageID INT, @UserID	INT 
AS
BEGIN

	DECLARE @DeliveryID					INT				DECLARE @SalesManID					INT
	
	DECLARE	@UnderDeliveryCount			INT				DECLARE	@DeliveredCount				INT
	DECLARE	@RejectedCount				INT				DECLARE	@CashOnHandCount			INT

	DECLARE	@UnderDeliveryAmount		DECIMAL(18,8)	DECLARE	@DeliveredAmount			DECIMAL(18,8)
	DECLARE	@RejectedAmount				DECIMAL(18,8)	DECLARE	@CashOnHandAmount			DECIMAL(18,8)



	DECLARE	@ErrorMessage				VARCHAR(250)

	SET @SalesManID = @UserID

	SELECT	@UnderDeliveryCount		= COUNT(ID)					, 
			@UnderDeliveryAmount	= SUM(NetTotalAfterDiscount)
		FROM SalesDelivery
	WHERE SalesDeliveryStatusID			= 'Picked'
	  AND ISNULL(RejectionReasonID,-1)	<= 0 
	  AND SalesManID					= @SalesManID
	 

	SELECT	@DeliveredCount		= COUNT(ID)					, 
			@DeliveredAmount	= SUM(NetTotalAfterDiscount)
		FROM SalesDelivery 
	WHERE SalesDeliveryStatusID = 'Delivered'
	  AND SalesManID			= @SalesManID
	  AND ID NOT IN	(SELECT SalesDeliveryID 
									FROM	SalesDeliveryCashClosing)
		
	SELECT	@RejectedCount	= COUNT(ID)						, 
			@RejectedAmount	= SUM(NetTotalAfterDiscount)
		FROM SalesDelivery 
	WHERE SalesDeliveryStatusID = 'Picked'
	  AND RejectionReasonID > 0  
	  AND SalesManID = @SalesManID
	  AND ID NOT IN	(SELECT SalesDeliveryID 
									FROM	SalesDeliveryReturnClosing)

	SELECT	@CashOnHandCount		= COUNT(ID)					, 
			@CashOnHandAmount	= SUM(CODAmount)
			FROM SalesDelivery 
	WHERE SalesDeliveryStatusID = 'Delivered'
	  AND SalesManID			= @SalesManID
	  AND ID NOT IN	(SELECT SalesDeliveryID 
									FROM	SalesDeliveryCashClosing)

	CREATE TABLE #CloseTemp
		(	ID				INT				,
			DescriptionEn	VARCHAR(255)	, 
			OrdersCount		INT				,
			Amount			DECIMAL(18,8)	
		)

	INSERT INTO #CloseTemp
		( ID	, DescriptionEn		, OrdersCount					,  Amount							)
	VALUES
		( 1		, 'Under Delivery'	, ISNULL(@UnderDeliveryCount,0)	,  ISNULL(@UnderDeliveryAmount,0)	),
		( 2		, 'Delivered'		, ISNULL(@DeliveredCount,0)		,  ISNULL(@DeliveredAmount,0)		),
		( 3		, 'Rejected'		, ISNULL(@RejectedCount,0)		,  ISNULL(@RejectedAmount,0)		),
		( 4		, 'Cash on hand'	, ISNULL(@CashOnHandCount,0)	,  ISNULL(@CashOnHandAmount,0)		)

	SELECT * FROM #CloseTemp 

	RETURN

	DROP Table #CloseTemp
	

END


-- SQL_STORED_PROCEDURE API_LOG_Delivery_Reject
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,2-1-2021,>
-- Description:	<CashVan Sataus Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CV_Delivery_Reject] 
		@CompanyID INT, @LanguageID INT, @UserID	INT , @OrderID INT , @RejectionReasonID INT
AS
BEGIN
	DECLARE	@ErrorMessage				VARCHAR(250)
	DECLARE @DeliveryID					INT
	DECLARE @SalesManID					INT

	SET @DeliveryID	=	@OrderID

	-- UPDATE THE DELIVERY ORDER: THE REJECTION REASON 
	UPDATE SalesDelivery 
		SET RejectionReasonID = @RejectionReasonID
	WHERE ID = @DeliveryID							

END


-- SQL_STORED_PROCEDURE API_LOG_Delivery_SetOrderLogs

-- =============================================
-- Author:		<Author,,Ali Samih>
-- Create date: <Create Date, 2020-12-22,>
-- Description:	<Description, OrderStatus,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_CV_DELIVERY_SetOrderLogs]	@OrderID INT ,@StatusID VARCHAR(100) ,@SalesManID INT
AS
BEGIN
	IF @SalesManID IS NOT NULL AND @OrderID IS NOT NULL
	BEGIN 
		INSERT INTO RetailSalesInvoiceLogs 
		( RetailSalesInvoiceID		, Date		, RetailSalesInvoiceStatus		, SalesMan			)
		VALUES 
		( @OrderID					, GETDATE()	, @StatusID						, @SalesManID		)
	END
END



-- SQL_STORED_PROCEDURE API_LOG_EndtRoute_Update
CREATE PROCEDURE [dbo].[API_LOG_EndtRoute_Update] 
	 @CompanyID		INT			, @UserID			INT			, @Date			DATETIME , @LanguageID			INT	 	
AS
BEGIN

	--UPDATE SalesRouteDaliySchedualTrans
	--	SET RouteEndDate	= ''		,
	--		RouteEndTime	= ''		,
	--		RouteStatusID	= '' 
	--WHERE salesmanID = (SELECT ID  FROM HrEmpTable WHERE UserID = @UserID )	
	--AND DailySchedualID IN (SELECT ID  FROM SalesRouteDaliySchedual WHERE DailySchedualDate = @DATE )	

	select (SELECT  ID , RouteID				, CompanyID		, DailySchedualID	, DescriptionEn	,
			DescriptionAr	, SalesManID	, 'EndRoute' as RouteStatusID	, 
			 GETDATE() RouteEndDate  		,GETDATE() RouteEndTime
			FROM            SalesRouteDaliySchedualTrans
			--WHERE salesmanID = (SELECT ID  FROM HrEmpTable WHERE UserID = @UserID )	
		FOR JSON PATH )
		

END




-- SQL_STORED_PROCEDURE API_LOG_EndVisit_Update
CREATE PROCEDURE [dbo].[API_LOG_EndVisit_Update] 
	 @CompanyID		INT				, @UserID			INT			 	, @CustID				INT ,
	 @Date			DATETIME		, @EndReasons		VARCHAR(250)	, @LanguageID			INT	
AS
BEGIN

	--INSERT INTO SalesEndingVisitsReasons
 --          (
	--			CompanyID	, DescriptionEn	, DescriptionAr
	--		)
	--VALUES
	--		(
	--			@CompanyID	, @EndReasons	, @EndReasons
	--		)

	--UPDATE SalesRouteDaliySchedualTransDetails
	--	SET CheckOutTime	= ''
	--WHERE ID = @CustID


	SELECT (SELECT Top(1)   CustID,
					DescriptionEn as CustomerDescription , GETDATE() AS CheckInTime ,GETDATE() AS CheckOutTime		,
					 2.0 VisitDuration	, 
					 DailySchedualID	, DailySchedualTransID , CONVERT(Bit,1 ) as OutOfRoute	,
					 1 EndOfVisitReasonID
				FROM            SalesRouteDailySchedualTransDetails 
				--WHERE CustID = @custID
				FOR JSON PATH )

END





-- SQL_STORED_PROCEDURE API_LOG_GetAllCustomers
CREATE PROCEDURE [dbo].[API_LOG_GetAllCustomers] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	
AS
BEGIN

	select ( SELECT	CT.Id,  Code,  CT.CustTypeID,IIF(1 = 1 ,CT.DescriptionEn , CT.DescriptionAr) Customer ,   CT.PaymentTermID, CT.ReceiptMethodID, 
                          CreditLimit,  
                      Mobile,  Email, MapUrl, CountryID,  CityID, Street,  Address, RegistrationNumber
                           TaxNumber, CT.TaxGroupID,  IIF(1 = 1 ,CG.DescriptionEn , CG.DescriptionAr) CustomerGroup
			
				FROM  CustTable CT	
				LEFT JOIN CustGroups CG								ON CT.CustGroupID	= CG.ID
				WHERE CT.AccountStatusID	= 'Active'
				 for json Path 
				 )

END 


-- SQL_STORED_PROCEDURE API_LOG_GetAllSettlement
CREATE PROCEDURE [dbo].[API_LOG_GetAllSettlement] 
	 @CompanyID		INT				, @UserID		INT				, @LanguageID	INT	 	 
AS
BEGIN

	 SELECT (
				select convert(INT,12) as ID , convert(varchar(250),1657882) InvoiceNumber ,  convert(INT,15) as CustID ,
						convert(DATE,getdate()) as Date ,  convert(decimal(18,6),124) as Amount ,
						 convert(decimal(18,6),200) as TotalAmount  ,
						convert(varchar(250),'Ahmad') CustDescription
	FOR JSON PATH )


	--select *
	--from CustSettlement

END


-- SQL_STORED_PROCEDURE API_LOG_GetAvailableQty
CREATE PROCEDURE [dbo].[API_LOG_GetAvailableQty] 
	 @CompanyID				INT			, @UserID			INT	 , @ProductID		INT ,   @LanguageID			INT
AS
BEGIN

	DECLARE @AvailableQty					DECIMAL(18,6)
	DECLARE @SiteID							INT						DECLARE @StoreID							INT

	SELECT @SiteID = SiteID , @StoreID = StoreID 
		FROM InvPositionStores
	WHERE UserID = @UserID 


	SET @AvailableQty	= DBO.InvProduct_GetAvailableQty	(	@ProductID		, @SiteID		, @StoreID		,
																NULL			, NULL			, NULL			,
																NULL			, NULL			, @CompanyID	)	

	SELECT  @AvailableQty AS AvailableQty
	RETURN


END


-- SQL_STORED_PROCEDURE API_LOG_GetCollection
create PROCEDURE [dbo].[API_LOG_GetCollection] 
	 @CompanyID		INT				, @UserID		INT				, @CustID			INT		, 
	 @code			varchar(250)	, @Product		nvarchar(MAX)	, @ReturnReasons	INT		 ,
	  @StatusID		INT				, @LanguageID	INT	 	 
AS
BEGIN

	 SELECT (
				select convert(INT,12) as ID , convert(varchar(250),1657882) InvoiceNumber ,  convert(INT,15) as CustID ,
						convert(DATE,getdate()) as Date ,  convert(decimal(18,6),124) as RemeningAmount ,
						convert(decimal(18,6),124) as PaidAmount	
	FOR JSON PATH )


	select *
	from CustSettlement

END


-- SQL_STORED_PROCEDURE API_LOG_GetCustomerContact
CREATE PROCEDURE [dbo].[API_LOG_GetCustomerContact] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	 	, @CustID  INT 
AS
BEGIN

	
	SELECT	Top(10) CT.ID			, IIF(1 = 1 ,CT.DescriptionEn , CT.DescriptionAr) Customer	,
			IIF(1 = 1 ,CC.DescriptionEn , CC.DescriptionAr) CutomerContact	, 
			  CC.Mobile,  'Amman' as Address ,CustID
		FROM CustTable							CT
		INNER  JOIN CustContacts					CC		ON CT.ID	= CC.CustID
		for json path 
		
	
			
END


-- SQL_STORED_PROCEDURE API_LOG_GetCustomerSettlement
CREATE PROCEDURE [dbo].[API_LOG_GetSettlement] 
	 @CompanyID		INT				, @UserID		INT				, @CustID			INT		, 
	  @LanguageID	INT	 	 
AS
BEGIN

	 SELECT (
				select convert(INT,12) as ID , convert(varchar(250),1657882) InvoiceNumber ,  convert(INT,15) as CustID ,
						convert(DATE,getdate()) as Date ,  convert(decimal(18,6),124) as RemeningAmount ,
						convert(decimal(18,6),124) as PaidAmount	
	FOR JSON PATH )


	--select *
	--from CustSettlement

END


-- SQL_STORED_PROCEDURE API_LOG_GetDirectSalesInvoices
CREATE PROCEDURE [dbo].[API_LOG_GetDirectSalesInvoices] 
	 @CompanyID		INT			, @UserID			INT	, @CustID		INT		, @LanguageID			INT	 	
AS
BEGIN

	select (SELECT TOP(5) SI.Code, SalesInvoiceDate ,  5 as CustID, SI.DescriptionEn as CustomerDescription , SI.SalesInvoiceStatusID  ,
			SI.NetTotalAfterTax  , SI.TotalTax ,SI.DiscountTotal , SI.NetTotalBeforeDiscount , 
			(select   ProductID , p.DescriptionEn as ProductDescription	, Qty , Amount , NetTotalAfterTax,'JOD' CurrencyID
				from SalesInvoiceTrans SOT
				left join InvProducts P on p.id = sot.ProductID 
			where SOT.SalesOrderID = SI.ID for Json Path ) Products 
		FROM SalesInvoices				SI 
		for json Path )


END


-- SQL_STORED_PROCEDURE API_LOG_GetInventory
CREATE PROCEDURE [dbo].[API_LOG_GetInventory] 
	 @CompanyID				INT		, @UserID			INT		, @StoreID		INT ,
	 @LanguageID			INT	
AS
BEGIN

	SELECT (	SELECT  PSQ.ID ID  , PSQ.SiteID , PSQ.StoreID ,  ST.DescriptionEn  ,
							 (	SELECT 	ProductID ,
									IIF (1= 1,P.DescriptionEn,P.DescriptionAr ) ProductDescription ,
									p.SalesPrice , p.Code , P.TotalQty , (P.TotalQty*p.SalesPrice) Amount ,
									U.ID UOMID ,IIF (1= 1,U.DescriptionEn,U.DescriptionAr ) UOM , Convert(Decimal,1) Tax 
								FROM InvProducts	P	
								LEFT JOIN InvUOM		U	ON P.UOMID = U.ID
								WHERE   P.ID = PSQ.ProductID 
								FOR JSON PATH  ) Product
					FROM InvProductStockQty	PSQ
					LEFT JOIN InvStores		ST	ON PSQ.StoreID = ST.ID 
					WHERE PSQ.StoreID = 2
				FOR JSON PATH  )

END




-- SQL_STORED_PROCEDURE API_LOG_GetMaterialRequestion
Create PROCEDURE [dbo].[API_LOG_GetMaterialRequestion] 
	 @CompanyID				INT		, @UserID			INT	, 		 @StoreID			INT	, 
	 @LanguageID			INT
AS
BEGIN


	select (
			SELECT Mr.ID ,MR.Code ,SI.DescriptionEn as Site , So.DescriptionEn Store , Mr.DescriptionEn DescriptionEn 	,
				(select MRT.ID , p.DescriptionEn , Qty , ReserveQty ,  Amount , RequisitionID
					from InvMaterialRequisitionTrans	MRT
					Left Join InvProducts				P on p.ID = MRT.ProductID	
					where Mrt.ID between 96 and 108
					for json Path ) as Product
			FROM InvMaterialRequisitions	MR
			left join InvSites				SI on MR.SiteID = SI.ID
			left join InvStores				So on MR.StoreID = So.ID
			where Mr.ID between 140 and 150

		For json Path )

END


-- SQL_STORED_PROCEDURE API_LOG_GetProducts
CREATE PROCEDURE [dbo].[API_LOG_GetProducts] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	
AS
BEGIN

	DECLARE @CategoryID						INT
	DECLARE @ProductQuery					VARCHAR(255)
	DECLARE	@ErrorMessage					VARCHAR(500)
	DECLARE @Query							VARCHAR(MAX)

	-- InvProducts
	SELECT	InvP.ID																AS ProductID				,
			ProductTypeID														AS ProductTypeID			,
			--InvP.ProductCategoryID											AS ProductCategoryID		,
			InvP.ProductGROUPID													AS ProductGROUPID			,
			IIF(1=1,InvP.DescriptionEn,InvP.DescriptionAr)						AS Description				,
			ISNULL(InvP.ImageFileName,'')										AS Image					,
			InvP.PrintingGroupID												AS PrintingGroupID			,
			BarCode																AS ProductBarCode			,
			InvP.UOMID															AS ProductUOMID				,
			IIF( (	SELECT COUNT(IPA.ID)
						FROM  InvProductAdditions IPA
					WHERE  IPA.ProductID = InvP.ID)	> 0	,
					Convert(BIT,1),Convert(BIT,0))								AS HaveAdditions			,
			CONVERT(DECIMAL(18, 6)	, ISNULL(SUM(LTC.TaxPercentage)/100	, 0))	AS TaxCode					,
			CONVERT(DECIMAL(18, 6)	, ISNULL(InvP.SalesPrice			, 0))	AS SalesPrice				,
			CONVERT(DECIMAL(18, 6)	, ISNULL(PromotedSalesPrice			, 0))	AS PromotedSalesPrice		,
			CONVERT(BIT				, ISNULL(BatchControlAtSales		, 0))	AS BatchControlAtSales		,
			CONVERT(BIT				, ISNULL(SerialControlAtSales		, 0))	AS SerialControlAtSales		,
			CONVERT(DECIMAL(18, 6)	,6	)										AS AvailableQty				,
			InvP.SalesDiscount													AS SalesDiscount			
		INTO #InvProducts
			FROM InvProducts InvP
			--Left JOIN LedgerTaxCodes LTC		ON LTC.ID= InvP.TaxCodeID
			Left Join InvProductAdditions IPA	ON IPA.ProductID = InvP.ID  
			Left Join LedgerTaxGroupCodes LTGC	ON  LTGC.TaxGroupID = InvP.TaxGroupID AND LTGC.CompanyID =1
			Left Join LedgerTaxCodes LTC		ON  LTC.ID = LTGC.TaxCodeID  		
		WHERE ProductTypeID = 'Item'
		AND		InvP.CompanyID	= @CompanyID
		--AND ProductImage IS NOT NULL 
			Group By	InvP.ID				, ProductTypeID			, InvP.ProductGROUPID 		,	
						InvP.DescriptionEn	, InvP.DescriptionAr	, InvP.ImageFileName		, 
						PrintingGroupID		, BarCode				, UOMID						,
						InvP.SalesPrice		, PromotedSalesPrice	, BatchControlAtSales		,
						SerialControlAtSales, InvP.UOMDescription	, InvP.SalesDiscount		, ProductGROUPID

	-- RetailButtonDetails
	SELECT Distinct	PG.ID																	As CategoryID				,
			PG.CompanyID																	As CompanyID				,
			IIF(@LanguageID=1,PG.DescriptionEn,PG.DescriptionAr)							AS Description				
		INTO #LOGCategories
		FROM  InvProductGroups PG
		left Join InvProducts	P ON PG.ID = P.ProductGROUPID 
		WHERE PG.CompanyID	= @CompanyID
		--WHERE PG.ProductTypeID = 'Item'
		
				
	--Create TempTable
	CREATE table #LOGProducts
		(	ProductID				INT				, CategoryID			INT				, ProductGROUPID 		INT				,
			Description				NVARCHAR(250)	, Image					NVARCHAR(250)	, PrintingGroupID		INT				,
			ProductBarCode			NVARCHAR(250)	, ProductUOMID			INT				, HaveAdditions			BIT				,
			TaxCode					Decimal(18,6)	, SalesPrice			Decimal(18,6)	, PromotedSalesPrice	Decimal(18,6)	,
			BatchControlAtSales		Bit				, SerialControlAtSales	Bit				, ProductTypeID			VARCHAR(250)	,
			AvailableQty			DECIMAL(18, 6)
		)

	DECLARE LOGProducts CURSOR FOR
		SELECT  CategoryID
			FROM #LOGCategories
				WHERE CompanyID	= @CompanyID
				
				
	OPEN LOGProducts 
			 
	FETCH NEXT FROM LOGProducts INTO @CategoryID 
	

	WHILE @@FETCH_STATUS = 0 
	BEGIN
		
		SET @Query	=	'INSERT INTO #LOGProducts'																				+
						'(ProductID					, CategoryID								, ProductTypeID			,'		+
						' ProductGROUPID 			, Description								, HaveAdditions			,'		+
						' ProductBarCode			, ProductUOMID								, TaxCode				,'		+
						' Image						, SalesPrice								, PromotedSalesPrice	,'		+
						' BatchControlAtSales		, SerialControlAtSales						, PrintingGroupID		,
							AvailableQty'		+
						')'																										+
						' SELECT '																								+
						' ProductID					, ' + CONVERT(VARCHAR(10) , @CategoryID) + ', ProductTypeID			,'		+
						' ProductGROUPID 			, Description								, HaveAdditions			,'		+
						' ProductBarCode			, ProductUOMID								, TaxCode				,'		+
						' Image						, SalesPrice								, PromotedSalesPrice	,'		+
						' BatchControlAtSales		, SerialControlAtSales						, PrintingGroupID		,
							AvailableQty'		+
						' FROM  #InvProducts InvP'																				+
						' WHERE NOT EXISTS(SELECT 1 FROM #LOGProducts Temp WHERE Temp.ProductID = InvP.ProductID)'				+
						' AND ProductGROUPID  =  '+ CONVERT(VARCHAR(10) , @CategoryID)

		EXECUTE (@Query)


		FETCH NEXT FROM LOGProducts INTO @CategoryID

	END


	CLOSE LOGProducts 
	DEALLOCATE LOGProducts

	SELECT (SELECT	(	SELECT * 
							FROM #LOGCategories
						For Json Path , INCLUDE_NULL_VALUES ) Categories	,
					(	SELECT * 
							FROM #LOGProducts POSProducts
						Order By ProductID 
						For Json Path , INCLUDE_NULL_VALUES ) Products
				For Json Path ,WITHOUT_ARRAY_WRAPPER , INCLUDE_NULL_VALUES
			)
	RETURN 

	DROP Table #InvProducts
	DROP Table #LOGProducts
	Drop Table #LOGCategories

END

		
 


-- SQL_STORED_PROCEDURE API_LOG_GetPromotions
create PROCEDURE [dbo].[API_LOG_GetSalesSalesPromotions] 
	 @CompanyID		INT			, @UserID			INT	,  @LanguageID			INT	 	 
AS
BEGIN

	 SELECT (SELECT   1 as ID , 22 as ProductID , 'honey'  as ProductDescription , 'buy one' as Condition , 
				'Get one for free ' as Obtains
		--FROM SalesInvoices	SO
		--left Join CustTable CT On CT.ID = So.CustPO
		----where SO.SalesManID = @UserID
		----@custid
	FOR JSON PATH )



END


-- SQL_STORED_PROCEDURE API_LOG_GetReceiptMaterials
CREATE PROCEDURE [dbo].[API_LOG_GetReceiptMaterials] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	 	 
AS
BEGIN


	select (		
			select IT.ID	, Code , TransferDate , TransferStatusID , FromStoreID,
					(select P.ID , P.DescriptionEn , ITT.Qty , p.SalesPrice 
						from InvTransferTrans	ITT
						left Join	InvProducts		P	on ITT.ProductID = P.id
							where ITT.TransferID = IT.id for json Path) Product 
				from InvTransfer		IT
				left join InvStores		SO On IT.FromStoreID = SO.ID


				for json Path )

END




-- SQL_STORED_PROCEDURE API_LOG_GetReceiptMethods
CREATE PROCEDURE [dbo].[API_LOG_GetReceiptMethods] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	 	
AS
BEGIN

	 select ( SELECT  MethodTypeID ,IIF( 1 =1 , DescriptionEn, DescriptionAr) Description
				FROM CashReceiptMethods	
				for json Path 
				)
 
END


-- SQL_STORED_PROCEDURE API_LOG_GetReceivePurchases
CREATE PROCEDURE [dbo].[API_LOG_GetReceivePurchases] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	 	 
AS
BEGIN


	select (	

			select PD.ID , PD.Code , PD.VendID , VT.DescriptionEn Vender , PD.StoreID ,So.DescriptionEn ,
					(select PDT.ID , PDT.ProductID , P.DescriptionEn , QtyOrdered , Qty QtyReceived 
						from PurchaseDeliveryTrans	PDT
						left Join InvProducts		P	On PDT.ProductID = P.ID
						where PDT.PurchDeliveryID = PD.ID
							For json Path) Prt
				from PurchaseDelivery	PD
				left Join VendTable		VT On PD.VendID = VT.ID
				left Join InvStores		SO On PD.StoreID = SO.ID
					for json Path )



	--select (SELECT Top(1)   
	--				1 ID , 'We-51265' Code , 5 VendorID  ,'Ahmad' VendorName , 1 StoreID ,'Marka' Store ,
	--				( SELECT Top(10)   ProductID , p.DescriptionEn as ProductDescription, 1000 RequiredQuantity , 2000 ReceiveQuantity
	--					FROM SalesOrderTrans SOT
	--					left join InvProducts P on p.id = sot.ProductID 
	--						 for Json Path ) Products
	--			FROM            SalesRouteDaliySchedualTransDetails 
	--			--where CustID = @custID
	--			for json Path )

END




-- SQL_STORED_PROCEDURE API_LOG_GetReservations
CREATE PROCEDURE [dbo].[API_LOG_GetReservations] 
	 @CompanyID		INT			, @UserID				INT		, @Qty					INT ,
	 @ProductID		INT			, @AvailableQty			INT		, @LanguageID			INT	
AS
BEGIN

		SELECT (

			SELECT  ProductID		, GPQ.SiteID			, SI.DescriptionEn SiteDescription	,
					GPQ.StoreID		, SO.DescriptionEn StoreDescription		,
					AvailableQty	, ReservedQty			, NetAvailableQty	, 
					OnDemandQty		, AvailableQtyForOrder	, ProposedQty		,
					(
						SELECT	IR.ProductID					 , IR.ReserveQty as Qty					, IR.SiteID				, IR.StoreID			,
								CT.DescriptionEn as CustomerName , Hr.FullNameEn as SalesManName		, Hr.WorkCountryMobile 
							FROM InvReservations		IR
							left join SalesOrderTrans	SOT on IR.ReferenceTransID	= SOT.ID 
							left Join SalesOrders		SO	on SO.ID				= SOT.SalesOrderID
							left Join HrEmpTable		HR	on HR.ID				= SO.SalesManID
							left Join CustTable			CT	on CT.ID				= SO.CustID
						WHERE	IR.ProductID	= GPQ.ProductID
						AND		IR.SiteID		= GPQ.SiteID	
						AND		IR.StoreID		= GPQ.StoreID
						FOR JSON PATH 
					) Contacts
				FROM            dbo.Log_GetProductQty(@ProductID, @Qty, NULL, NULL, GETDATE(), NULL, NULL, NULL, @CompanyID, @UserID) GPQ
				left Join InvSites		SI On GPQ.SiteID	= SI.ID
				Left join InvStores		SO On GPQ.StoreID	= SO.ID
		FOR JSON PATH , Include_Null_Values  )

	
	


	----IF( @Qty > @AvailableQty	)
	----BEGIN
	--		SELECT (
	--				SELECT TOP(5) R.ID as ID , R.SiteID	, SI.DescriptionEn SiteDescription
	--								, StoreID	, So.DescriptionEn as 	 StoreDescription
	--								, AvailableQty		, OnDemandQty , ReservedQty , AvailableQtyForOrder ,  ReserveQty ,
	--								(	SELECT  1  SalesManID , 'Mohammad' as SalesManName , 6 CustID , 'Kareem' as CustomerName ,
	--												'077777777' AS SalesManMobile , 20 AS  Qty 
	--										--where site , store , productid
	--													for json path
	--													) Contact
	--					FROM InvReservations R
	--					left Join InvSites	 SI	on R.SiteID = SI.ID
	--					left Join InvStores	 So	on r.StoreID = SO.ID
	--				--WHERE AvailableQtyForOrder >= @Qty ---------------------------------المخازن التي تحتوي على الكمية المطلوبة---------------------------
	--		FOR JSON PATH )
	----END
	----ELSE
	----BEGIN

	----	Select 'OPEN ADD'
	----	Return



	----END
		
END


-- SQL_STORED_PROCEDURE API_LOG_GetSalesBasket
CREATE PROCEDURE [dbo].[API_LOG_GetSalesBasket] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	 	
AS
BEGIN

	SELECT IIF(1=1,IP.DescriptionEn , IP.DescriptionAr) Product , SIT.SalesAmount , SIT.Qty ,
			SIT.NetTotalBeforeDiscount , SIT.TaxAmount , SIT.NetTotalAfterTax
		FROM		SalesInvoiceTrans SIT
		LEFT JOIN	InvProducts		IP	ON SIT.ProductID = IP.ID  
 
END



-- SQL_STORED_PROCEDURE API_LOG_GetSalesDelivery
CREATE PROCEDURE [dbo].[API_LOG_GetSalesDelivery] 
	 @CompanyID		INT			, @UserID			INT	, @CustID		Int		, @LanguageID			INT	 	 
AS
BEGIN

	SELECT (SELECT top(5) 1 ID , '212126126' Code ,'Created' SalesDeliveryStatusID , '2' CustomerID , 'Mohammad ' as CustomerDescription , 
							'12/12/2020'SalesDeliveryDate , 25.5 NetTotalAfterTax  ,
					(SELECT Top(10) '5'  ProductID , 'Iphone'  ProductDescription	, SOT.QtyOrdered , sot.QtyDelivered 
						FROM SalesDeliveryTrans SOT
						left join InvProducts P on p.id = sot.ProductID 
					WHERE SOT.SalesOrderID = So.ID for Json Path ) Products
		FROM SalesDelivery	So
		left Join CustTable CT On CT.ID = So.CustID
		--where SO.SalesManID = 947
		--@custid
		FOR JSON PATH )


		


END


-- SQL_STORED_PROCEDURE API_LOG_GetSalesDiscount
CREATE PROCEDURE [dbo].[API_LOG_GetSalesDiscount] 
	 @CompanyID		INT			, @UserID			INT	,  @LanguageID			INT	 	 
AS
BEGIN

	 SELECT (SELECT   1 as ID , 22 as ProductID , 'Honey'  as Description , convert(decimal(18,6), 10) as BeforDiscount , convert(varchar(max), '--') as Image ,
				convert(decimal(18,6), 0.5) as DiscountPercentage , convert(Int, 10)  as DiscountTypeID	, convert(Varchar(250), '50%' ) as DiscountType , 
				convert(decimal(18,6), 9.5) as AfterDiscount 
		--FROM SalesInvoices	SO
		--left Join CustTable CT On CT.ID = So.CustPO
		----where SO.SalesManID = @UserID
		----@custid
		FOR JSON PATH )




END


-- SQL_STORED_PROCEDURE API_LOG_GetSalesInvoice
cREATE PROCEDURE [dbo].[API_LOG_GetSalesinvoice] 
	 @CompanyID		INT			, @UserID			INT	, @CustID		INT		, @LanguageID			INT	 	 
AS
BEGIN

	 SELECT (SELECT top (5) 1 ID , so.Code , so.SalesInvoiceStatusID , CT.ID as CustomerID ,CT.DescriptionEn as CustomerDescription , 
							CT.Address  address,so.SalesInvoiceDate , so.NetTotalAfterTax  , so.TotalTax ,so.DiscountTotal ,
							so.NetTotalBeforeDiscount , 
					(SELECT SOT.ID ,  ProductID , p.DescriptionEn as ProductDescription	, Qty , Amount , P.SalesPrice , SOT.CurrencyID
						FROM SalesInvoiceTrans SOT
						left join InvProducts P on p.id = sot.ProductID 
					WHERE SOT.SalesOrderID = So.ID for Json Path ) Products
		FROM SalesInvoices	SO
		left Join CustTable CT On CT.ID = So.CustPO
		--where SO.SalesManID = @UserID
		--@custid
	FOR JSON PATH )


END


-- SQL_STORED_PROCEDURE API_LOG_GetSalesOrder
CREATE PROCEDURE [dbo].[API_LOG_GetSalesOrder] 
	 @CompanyID		INT			, @UserID			INT	, @CustID		INT		, @LanguageID			INT	 	 
AS
BEGIN

	 SELECT (SELECT top (5) 1 ID , so.Code , so.SalesOrderStatusID , CT.ID as CustomerID ,CT.DescriptionEn as CustomerDescription , 
							CT.Address  address,so.SalesOrderDate , so.NetTotalAfterTax  , so.TotalTax ,so.DiscountTotal ,
							so.NetTotalBeforeDiscount , 
					(SELECT SOT.ID ,  ProductID , p.DescriptionEn as ProductDescription	, Qty , Amount , P.SalesPrice , SOT.CurrencyID
						FROM SalesOrderTrans SOT
						left join InvProducts P on p.id = sot.ProductID 
					WHERE SOT.SalesOrderID = So.ID for Json Path ) Products
		FROM SalesOrders	SO
		left Join CustTable CT On CT.ID = So.CustID
		--where SO.SalesManID = @UserID
		--@custid
	FOR JSON PATH )


END


-- SQL_STORED_PROCEDURE API_LOG_GetSalesQuotation
CREATE PROCEDURE [dbo].[API_LOG_GetSalesQuotation] 
	 @CompanyID		INT			, @UserID			INT	, @CustID		INT		, @LanguageID			INT	 	 
AS
BEGIN

	SELECT (SELECT  So.ID ,  SO.Code , So.SalesQuotationStatusID , So.CustID ,CT.DescriptionEn , 
							SO.SalesQuotationDate ,so.NetTotalAfterTax  , Ct.Address ,
							so.TotalTax as TotalTax , so.DiscountTotal ,
					(SELECT   ProductID ,P.DescriptionEn, SOT.Qty , SOT.Amount , p.SalesPrice  , SOT.CurrencyID
						FROM SalesQuotationTrans SOT
						left join InvProducts P on p.id = SOT.ProductID 
					 for Json Path ) Products
		FROM SalesQuotations	So
		left Join CustTable CT On CT.ID = So.CustID
		--where SO.SalesManID = 947
		--@custid
		FOR JSON PATH )
		
END




-- SQL_STORED_PROCEDURE API_LOG_GetSendMaterial
CREATE PROCEDURE [dbo].[API_LOG_GetSendMaterial] 
	 @CompanyID		INT			, @UserID			INT			, @LanguageID			INT	 	 
AS
BEGIN

	
	select (		
			select IT.ID	, Code , TransferDate , TransferStatusID , FromStoreID,
					(select P.ID , P.DescriptionEn ,  ITT.AvailableQty ,
						SentQty		, TotalQty RequiredQty
						from InvTransferTrans	ITT
						left Join	InvProducts		P	on ITT.ProductID = P.id
							where ITT.TransferID = IT.id for json Path) Product 
				from InvTransfer		IT
				left join InvStores		SO On IT.FromStoreID = SO.ID


				for json Path )







	--select (SELECT Top(5)   
	--				1 ID , 'We-51265' Code , 'Created' Status , '20/11/2021' Date , 1 StoreID ,'Marka' Store ,
	--				(SELECT Top(10)  ProductID , p.DescriptionEn as ProductDescription, 500 AvailableQuantity	,1000 RequiredQuantity , 2000 Quantitysent
	--					FROM SalesOrderTrans SOT
	--					left join InvProducts P on p.id = sot.ProductID 
	--						 for Json Path ) Products
	--			FROM            SalesRouteDaliySchedualTransDetails 
	--			--where CustID = @custID
	--			for json Path )

END






-- SQL_STORED_PROCEDURE API_LOG_GetStores
CREATE PROCEDURE [dbo].[API_LOG_GetStores] 
	 @CompanyID				INT					, @UserID			INT	, 	 @LanguageID		INT
AS
BEGIN

	
	SELECT DescriptionEn, DescriptionAr, ID  FROM InvStores
		WHERE SiteID IN ( 
						SELECT  ID  
							FROM InvSites
						WHERE (ISNULL(PositionValidation , 0) = 0
								OR ID IN (SELECT SiteID FROM InvPositionStores WHERE UserID = @UserID 
								OR PositionID = (SELECT PositionID FROM HrEmpTable WHERE UserID = @UserID))) 
								AND InvStatusID = 'Active' AND DBO.Gen_MultiCheckBox_Compare(Companies , 1) = 1
							   )

END















	


-- SQL_STORED_PROCEDURE API_LOG_GetTodayVisitCustomers
CREATE PROCEDURE [dbo].[API_LOG_GetTodayVisitCustomers] 
	 @CompanyID		INT			, @UserID			INT			, @Date		DateTime  ,
	 @CustID		INT			, @LanguageID		INT	 
	  
AS
BEGIN


	 
	-----------------------## CUSTOMER INFORMATION ##---------------------------------------------------------------
	SELECT (SELECT 
				(SELECT	CT.ID ,Code	,  CT.CustTypeID,'Cash'as  CustTypeDescription,IIF(1 = 1 ,CT.DescriptionEn , CT.DescriptionAr) Customer ,
						IIF(1 = 1 ,CG.DescriptionEn , CG.DescriptionAr) CustomerGroup	,
						CT.PaymentTermID,
			            100.00 as CreditLimit, 100.0 as  AvailableBalance , 1 as CashPaymentID ,'30 Days' CashPaymentDescription , 
			            CT.Mobile,  CT.Email, CT.MapUrl, CT.CountryID,  CT.CityID, CT.Street,  CT.Address, CT.RegistrationNumber,
			            CT.TaxNumber, CT.TaxGroupID  ,
						CONVERT(Bit,IIF( CT.ID IN ( SELECT SDTD.CustID
														FROM SalesRouteDailySchedual SD
														LEFT JOIN SalesRouteDailySchedualTrans SDT			ON SD.ID			= SDT.DailySchedualID
														LEFT JOIN SalesRouteDailySchedualTransDetails SDTD	ON SDT.ID			= SDTD.DailySchedualTransID 
													WHERE CONVERT(DATE,SD.DailySchedualDate) = CONVERT(DATE , DailySchedualDate	)) , 1 ,0 )) IsTodayVisit
					from CustTable CT	
					LEFT JOIN SalesRouteCustomers SRC ON CT.ID		= SRC.CustID
					LEFT  JOIN CustGroups CG	ON CT.CustGroupID	= CG.ID
					where CT.AccountStatusID = 'Active'
				FOR JSON PATH) CustomerInfo ,
			---------------------------------## CUSTOMER CONTACT ###--------------------------------------------------------------
			--(SELECT	 IIF(1 = 1 ,CC.DescriptionEn , CC.DescriptionAr) CutomerContacts	, 
			--		CC.ID,  CC.Mobile, 'Amman' as Address
			--	FROM  CustContacts CC	
			----where CustID = @CustID
			--FOR JSON PATH) CustomerContact 


			(SELECT	Top(10) CT.ID			, IIF(1 = 1 ,CT.DescriptionEn , CT.DescriptionAr) Customer	,
			IIF(1 = 1 ,CC.DescriptionEn , CC.DescriptionAr) CutomerContact	, 
			  CC.Mobile, CC.Email, 'Amman' as Address ,CustID
		FROM CustTable							CT
		INNER  JOIN CustContacts					CC		ON CT.ID	= CC.CustID
	FOR JSON PATH) CustomerContact 		

	
		FOR JSON PATH,WITHOUT_ARRAY_WRAPPER,INCLUDE_NULL_VALUES)

		
		
END


-- SQL_STORED_PROCEDURE API_LOG_GetVisits
CREATE PROCEDURE [dbo].[API_LOG_GetVisits] 
	 @CompanyID		INT			, @UserID			INT		, @CustID		INT	, @LanguageID			INT	 	 
AS
BEGIN



	SELECT ( SELECT Top(5)   ID , DescriptionEn, DescriptionAr, GETDATE() CheckInTime,  GETDATE() CheckOutTime,
								convert(decimal(18,6) , 12) VisitDuration 
				FROM  SalesRouteDailySchedualTransDetails
				WHERE CustID = @CustID
				FOR JSON PATH )

END


-- SQL_STORED_PROCEDURE API_LOG_InvCountingItems_Create
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,15-2-2021,>
-- Description:	<Logistics Add Product to InvContingItems Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_LOG_InvCountingItems_Create]
			@CompanyID			INT				, @LanguageID			INT	, @CountingID		INT	,
			@BarCode			VARCHAR(250)	, @Qty					INT	, @UserID			INT	,
			@LastItemFlag		BIT				, @CloseFlage			BIT
AS
BEGIN

	DECLARE @CountingImportID					INT					DECLARE @ProductID							INT

	DECLARE @ReturendValue						INT					DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT @ProductID = ID
		FROM InvProducts 
	WHERE BarCode  = @BarCode

	SELECT UserID = UserID
		FROM HrEmpTable
	WHERE UserID = @UserID
	
	--IF @ProductID > 0
	--BEGIN
		
	INSERT INTO InvCountingImport
		(	CompanyID	, CountingID	, BarCode		, ProductID		,
			Qty			, Note			, CreatedUser	, CreatedDate	)
	VALUES
		(	@CompanyID	, @CountingID	, @BarCode		, @ProductID	,
			@Qty		, NULL			, @UserID		, GETDATE()		)

	SET @CountingImportID = SCOPE_IDENTITY()		

	SET @ReturendValue = @CountingImportID

	SELECT @ReturendValue

	RETURN

	IF @LastItemFlag = 1
	BEGIN
			
		IF @CloseFlage = 1
			EXECUTE InvCounting_Complete NULL , @CountingID , @CompanyID , @UserID , @LanguageID

	END
	--END

	--ELSE
	--BEGIN
		
	--	SET @ErrorMessage = 'Product is Not define'

	--	IF @LanguageID = 2
	--		SET @ErrorMessage = 'السلعة غير معرفة'

	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN

	--END

END


-- SQL_STORED_PROCEDURE API_LOG_InventoryCounting_Create
CREATE PROCEDURE [dbo].[API_LOG_InventoryCounting_Create] 
	 @CompanyID				INT					, @UserID			INT	, @CountedQty		Decimal(16,8)		,		
	 @QtyOnHand				Decimal(16,8)		, @CountingID		INT , @LanguageID		INT
AS
BEGIN


	DECLARE @InvCounting				INT
	DECLARE @InvCountingTrans			INT

	--IF @CountingID = 0 
	--Begin 

--	INSERT INTO InvCounting
--			(	CompanyID				, Code				, CountingToDate			, CountingStatusID	,
--				ProductClassifications	, ProductGroups		, ProductCategories			, Products			,
--				Sites					, Stores			, NetTotal					, ReferenceDocument	, 
--				ReferenceDate			, LedgerVoucherID	, CreatedUser				, CreatedDate		, 
--				PostedUser				, PostedDate		, Note
--			)
--	VALUES  (							,					,							,					,	
--										,					,							,					,
--										,					,							,					,
--										,					,							,					,
--										,					,												

--			)


--	set @InvCounting = scope_identity()



--INSERT INTO InvCountingTrans
--        (	CompanyID						, CountingID					, OrginalTransCompanyID		, TransCompanyID		, 
--			OrginalProductID				, ProductID						, ProductCode				, ModelNumber			,
--			BarCode							, DescriptionEn					, DescriptionAr				, MainUOMID				,
--			QtyOnHandUpToDate				, QtyOnHand						, CountedQty				, QtyDifference			,
--			Amount							, NetTotal						, MainCurrencyCostPerUnit	, MainCurrencyCostTotal	,
--			MainCurrencyCostPerUnit_Temp	, MainCurrencyCostTotal_Temp	, OrginalSiteID				, OrginalStoreID		, 
--			OrginalLocationID				, OrginalRackID					, OrginalShelfID			, OrginalBinID			, 
--			SiteID							, StoreID						, LocationID				, RackID				,
--			ShelfID							, BinID							, CountedBy					, FilledBy				, 
--			ValidateCheck					, ValidateNote					, Note
--		)			
--VALUES  (									,								,							,						,
--											,								,							,						,
--											,								,							,						,
--											,								,							,						,
--											,								,							,						,
--											,								,							,						,
--											,								,							,						,
--											,								,							,						,
--											,								,							,						,
--											,								,													

--		)

--		set @InvCountingTrans = scope_identity()
	--END
	--ELSE
	--Begin

	--	Update InvCountingTrans 
	--	set 
			


	--End

	select  IC.ID ,P.Code ,  P.DescriptionEn , 'GroupA' as ProductGroups ,
			ICT.QtyOnHand , CountedQty 
		from InvCounting			IC
		Left Join InvCountingTrans  ICT	on IC.ID = ICT.CountingID
		Left Join InvProducts		P	on ICT.ProductID = P.ID



END


-- SQL_STORED_PROCEDURE API_LOG_LookUps
CREATE PROCEDURE [dbo].[API_LOG_LookUps] 
	 @CompanyID		INT			, @UserID			INT	,  @LanguageID			INT	 	 
AS
BEGIN

	
		SELECT ID , IIF(1=1 , DescriptionEn , DescriptionAr ) Description , 'Cust Groups' as Type   
			FROM CustGroups
		UNION
		SELECT ID , IIF(1=1 , DescriptionEn , DescriptionAr ) Description , 'Customer Types' as Type  
			FROM CustTypes
		UNION
		SELECT ID , IIF(1=1 , DescriptionEn , DescriptionAr ) Description , 'Payment Terms' as Type  
			FROM CashPaymentTerms
		UNION
		SELECT ID , IIF(1=1 , DescriptionEn , DescriptionAr ) Description , 'Discount Types' as Type  
			FROM CustDiscountTypes
		UNION
		SELECT ID , IIF(1=1 , DescriptionEn , DescriptionAr ) Description , 'Return Reasons' as Type  
			FROM  SalesReturnReasons
		UNION
		SELECT ID , IIF(1=1 , DescriptionEn , DescriptionAr ) Description , 'Return Status' as Type  -------------------------حالة الارجاع سوف بتم أضافتها  ---------------------
			FROM  SalesReturnReasons


END


-- SQL_STORED_PROCEDURE API_LOG_MaterialRequestion_Create
CREATE PROCEDURE [dbo].[API_LOG_MaterialRequestion_Create] 
	 @CompanyID				INT		, @UserID			INT	, @Qty				Decimal(16,8)		,		
	 @ProductID				INT		, @StoreID			INT	, @Amount			Decimal(16,8)		,
	 @LanguageID		INT
AS
BEGIN


	DECLARE @InvCounting				INT
	DECLARE @InvCountingTrans			INT

	INSERT INTO InvMaterialRequisitions
	         (	CompanyID					, Code					, RequisitionStatusID		, DepartmentID		, 
				EmpID						, ProjectID				, ServiceOrderID			, EquipmentGroupID	,
				MaterialRequestTypeID		, DescriptionEn			, DescriptionAr				, DueDate			, 
				MaterialRequisitionActionID	, InvJournalNameID		, SiteID					, StoreID			, 
				FromStoreID					, ToStoreID				, Vendors					, VendID			, 
				AcknowledgeID				, Notes					, CreatedUser				, CreatedDate		, 
				PostedUser					, PostedDate
			)
	VALUES        
			(	@CompanyID					,'****'					,'Created'					,Null				,
				Null						,Null					,Null						,Null				,
				Null						,Null					,Null						,GetDate()			,
				Null						,Null					,Null						,@StoreID			,
				Null						,Null					,Null						,Null				,
				null						,Null					,Null						,GetDate()			,
				null						,GetDate()

			)

	SET @InvCounting = SCOPE_IDENTITY()

	EXECUTE InvMaterialRequisitions_Create null,@invCounting,@companyID,@userId,@LanguageID


		INSERT INTO InvMaterialRequisitionTrans
            (	CompanyID			, RequisitionID				, RequisitionType		, ProductID				, 
				ProductCode			, DescriptionEn				, DescriptionAr			, SiteID				, 
				StoreID				, ProductClassificationID	, ProductGroupID		, ProductCategoryID		,
				ManufacturerCode	, BrandID					, Qty					, ReserveQty			, 
				AvailableQty		, CompanyStock				, UOMID					, Amount				,
				NetTotal			, CurrencyID				, CostAmount			, NetTotalCostAmount	,
				ArrivalDate			, Note
			)
	VALUES  (	@CompanyID			, @CompanyID				, Null					, @ProductID 			,
				Null				, Null						, Null					, Null					,
				Null				, Null						, Null					, Null					,
				Null				, Null						, @Qty					, Null					,
				Null				, Null						, Null					, @Amount				,
				null				, null						, Null					, Null 					,
				null				, null															
			)


	SET @InvCountingTrans = scope_identity()




		--select (
		--	SELECT Mr.ID ,MR.Code ,SI.DescriptionEn as Site , So.DescriptionEn Store , Mr.DescriptionEn DescriptionEn 	,
		--		(select MRT.ID , p.DescriptionEn , Qty , ReserveQty ,  Amount , RequisitionID
		--			from InvMaterialRequisitionTrans	MRT
		--			Left Join InvProducts				P on p.ID = MRT.ProductID	
		--			where Mrt.ID between 96 and 108
		--			for json Path ) as Product
		--	FROM InvMaterialRequisitions	MR
		--	left join InvSites				SI on MR.SiteID = SI.ID
		--	left join InvStores				So on MR.StoreID = So.ID
		--	where Mr.ID between 140 and 150

		--	For json Path )




END


-- SQL_STORED_PROCEDURE API_LOG_Merch_Customer_Add
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,7-1-2021,>
-- Description:	<CashVan Add New Customer Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CV_Merch_AddCustomer]		@CompanyID			INT				, @LanguageID			INT				, @CustomerName		nvarchar(255),
													@Tel				varchar(255)	, @Mobile				varchar(255)	, @Email			varchar(255)	,
													@UserID				INT				, @Latitude				DECIMAL(10,6)	, @Longitude		DECIMAL(10,6)	, 
													@Zoom				Float 
													
AS
BEGIN

	DECLARE @CustMainID							INT
	DECLARE @ReturendValue						INT	
	DECLARE @TransID							INT
	DECLARE @MapURL								VARCHAR(255)
	DECLARE	@ErrorMessage						VARCHAR(250)

	IF   @CustomerName  IS NOT NULL
	BEGIN
		SET @MapURL = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'

		INSERT INTO CustTable
			   (	CompanyID		, DescriptionEn			, DescriptionAr		, Code				,
					Tel				, Mobile				, Email				, MapUrl			,
					SalesManID		, CreatedUser			, CreatedDate		, AccountStatusID	)
		 VALUES
			   (	@CompanyID		, @CustomerName			, @CustomerName		, '****'			,
					@Tel			, @Mobile				, @Email			, @MapURL 			,
					@UserID			, @UserID				, GETDATE()			, 'Created'			)
		SET @CustMainID = SCOPE_IDENTITY()		

		EXECUTE CustTable_Create		NULL		, @CustMainID		, @CompanyID		, 1		, @LanguageID

		EXECUTE CustTable_FinalApprove	NULL		, @CustMainID		, @CompanyID		, 1		, @LanguageID
	
		SET @ReturendValue = CONVERT(INT,@CustMainID)

		SELECT @ReturendValue

		RETURN

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Please Enter Customer Name'
		IF @LanguageID = 2
			SET @ErrorMessage = 'الرجاء أدخال أسم العميل'

		RAISERROR(@ErrorMessage , 18 , 1)

		RETURN

	END

END





-- SQL_STORED_PROCEDURE API_LOG_Merch_GetVisits

-- =============================================
-- Author:		<Author,Ali Samih,Name>
-- Create date: <Create Date, 12/22/2020,>
-- Description:	<Description, Cash Van,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_LOG_Merch_GetVisits]	@CompanyID		INT, @LanguageID		INT, @UserID			INT, @Date			DATETIME
AS
BEGIN

	DECLARE @Source								VARCHAR(255)	
	DECLARE @DailySchadualID					INT
	DECLARE @DailySchadualTransID				INT	
	DECLARE @ErrorMassege						VARCHAR(200)





	SET @Source = 'CashVan'


  	--- ######### CHECK Daily Schdual AND DailySchedualTrans  ##########

	SELECT		@DailySchadualID			= SalesRouteDailySchedual.ID		,
				@DailySchadualTransID		= SalesRouteDailySchedualTrans.ID 
		FROM		SalesRouteDailySchedual 
		INNER JOIN	SalesRouteDailySchedualTrans ON	SalesRouteDailySchedualTrans.DailySchedualID=SalesRouteDailySchedual.ID 
	WHERE SalesRouteDailySchedual.StatusID ='Approved'
			AND (CONVERT(DATE,DailySchedualDate) = CONVERT(DATE,@Date) )
			AND SalesRouteDailySchedual.ID IN ( SELECT	DailySchedualID 
													FROM	SalesRouteDailySchedualTrans 
												WHERE	SalesManID =@UserID)

			
	--- ######### CHECK Daily Schdual AND DailySchedualTrans  ##########
	
	IF @DailySchadualTransID IS NOT NUll  AND @DailySchadualID IS NOT NULL
	BEGIN
	

		SELECT		STD.ID DetailsID	,STD.DailySchedualTransID TransDetailsID,	CT.ID CustID	, CT.DescriptionEn, CT.DescriptionAr	,	Tel	,	Mobile	,	CT.MapUrl				
			FROM		SalesRouteDailySchedualTransDetails  STD
			LEFT JOIN	CustTable CT ON	STD.CustID=CT.ID 
		WHERE  STD.DailySchedualTransID=@DailySchadualTransID

		RETURN
	END

END


-- SQL_STORED_PROCEDURE API_LOG_Merch_SetVisitsAttachment

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <2021-1-6 Date, ,>
-- Description:	<Insert Image to Attachment , ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_CV_Merch_SetVisitsAttachment]	 @LanguageID		INT ,@UserID			INT			,@AttachmentFile		varbinary(max)  , @VisitsID		INT


AS
BEGIN
	DECLARE @ReturndValue		varchar(250)
	DECLARE @ErrorMassege		VARCHAR(200)
--#### Check Image ####		

	IF @AttachmentFile IS NOT NUll 
	BEGIN
	--#### INSERT Image into: Attachment ####

	INSERT INTO [dbo].[SysAttachments]
			(	MenuID			, RecordID			, CategoryID	, Description											,
				AttachmentFile	, CreatedBy			, CreatedDate	, ApplicationID)
     VALUES
           (	6763			, @VisitsID			,3				, CONCAT('CashVan','-',@VisitsID,'-',@UserID)			 ,
				@AttachmentFile , @UserID			, GetDate()		, 41000001)

		SET @ReturndValue ='Done'

		SELECT @ReturndValue

		RETURN 

	END

	ELSE
	BEGIN

		SET @ErrorMassege	= 'Their is no Image ...'

		 IF @LanguageID = 2  
			SET @ErrorMassege	= '...لا توجد صورة'
		
		RAISERROR( @ErrorMassege , 18 , 1)

		RETURN
	END

END



-- SQL_STORED_PROCEDURE API_LOG_Merch_VisitLogs

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <2021-1-6 ,Date, ,>
-- Description:	<AddVisits , ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_CV_Merch_SubmitVisitToLogs]	
							@CompanyID					INT			 , @LanguageID		INT		 , @UserID		INT				,
							@CustomerID					INT			 , @Date			DateTime , @Latitude	DECIMAL(18,6)	,
							@Longitude					DECIMAL(18,6), @Zoom			INT		 , @TransID		INT				,
							@Rate						Float		 , @ReasonOfVisitID	INT		 , @DetailsID	INT				,
							@Note		 varchar(MAX)

AS
BEGIN

	DECLARE @ReturndValue						varchar(250)	
	DECLARE @VisitLogID							INT
	DECLARE @MapURL								VARCHAR(255)
	DECLARE @ErrorMessage						VARCHAR(255)

	IF @DetailsID = 0  AND @TransID IS NOT NULL
	BEGIN
		INSERT INTO SalesRouteDaliySchedualTransDetails
					(CompanyID		,DailySchedualTransID	,CustomerID)
					VALUES
					(@CompanyID		,@TransID			    ,@CustomerID)

		SET @DetailsID= SCOPE_IDENTITY()

	END	
	IF  @CustomerID IS NOT NULL 
	BEGIN
		--#### INSERT Logs Data into: SaleMerchandisingVisitsLogs ####
		SET @MapURL = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'

		INSERT INTO SaleMerchandisingVisitsLogs
				 (	CompanyID			, CustID			  , UserID	, DailyTransDetailID			,CheckInTime		, MapUrl,
					VisitRate			,ReasonOfVisitID	  , Note	)
			 VALUES
				 (	@CompanyID          , @CustomerID         , @UserID , @TransID						,@Date				, @MapURL,
					@Rate				, @ReasonOfVisitID	  , @Note	)

		SELECT  @VisitLogID = SCOPE_IDENTITY()  

		IF  @TransID IS NOT NULL
		BEGIN
				UPDATE  SalesRouteDaliySchedualTransDetails
					SET VisitLogID  =@VisitLogID
				WHERE   ID = @DetailsID AND
						CustomerID = @CustomerID AND
						DailySchedualTransID = @TransID
		END

		SET @ReturndValue ='Done'

		SELECT @ReturndValue
		RETURN 

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Customer  is not valid'

		IF @LanguageID =2
			SET @ErrorMessage = 'العميل غير صالح'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE API_LOG_PurchaseReceive_Create

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,23-2-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_LOG_PurchaseReceive_Create]
	@CompanyID	INT , @LanguageID	INT , @UserID	INT , @PurchOrderID		INT 
AS
BEGIN

	DECLARE @EmpID								INT
	DECLARE @SYSUserID							INT
	DECLARE @PurchaseDeliveryID					INT
	DECLARE @ReturnedValue						INT
	DECLARE @ErrorMassege						VARCHAR(200)

	SET @EmpID = @UserID

	----CHECK User ID 
	SELECT @SYSUserID = UserID 
		FROM HrEmpTable
	WHERE ID = @EmpID

	INSERT INTO PurchaseDelivery
        (			CompanyID							, Code							, PurchDeliveryDate			, PurchDeliveryStatusID			,
					VendID								, InvoiceVendID					, DescriptionEn				, DescriptionAr					,
					DeliveryNo							, PurchOrderID					, PurchContractID			, ProjectID						,
					ClosePO								, NetTotalBeforeDiscount		, DiscountTotal				, NetTotalAfterDiscount			,
					NetTotalAfterReturnQty				, CurrencyID					, ExchangeRate				, MainCurrencyID				,
					MainCurrencyNetTotalAfterDiscount	, TotalStatisticalUnit			, SiteID					, StoreID						,
					DelivaryAddress						, NumberOfContainers			, BayanNumber				, GrossWeight					,
					CubicMeasurment						, BankReferenceNumber			, BLNumber					, InspectedDate					,
					TransportationOrdersPaperID			, VehicleID						, DriverID					, TransporterID					,
					TransporterVehicleID				, TransporterDriverID			, TransporterCurrencyID		, TransporterAmount				,
					TransporterExchangeRate				, TransporterMainCurrencyAmount	, TransporterNote			, LedgerVoucherID				,
					CreatedUser							, CreatedDate					, PostedUser				, PostedDate					,
					Note	)

	SELECT			CompanyID							, '****'						, GETDATE()					, 'Created'						,
					VendID								, InvoiceVendID					, DescriptionEn				, DescriptionAr					,
					NULL								, ID							, PurchContractID			, ProjectID						,
					NULL								, NetTotalBeforeDiscount		, DiscountTotal				, NetTotalAfterDiscount			,
					0									, CurrencyID					, ExchangeRate				, MainCurrencyID				,
					MainCurrencyNetTotalAfterDiscount	, 0								, SiteID					, StoreID						,
					DelivaryAddress						, NULL							, NULL						, NULL							,
					NULL								, NULL							, NULL						, NULL							,
					NULL								, NULL							, NULL						, NULL							,
					NULL								, NULL							, NULL						, NULL							,
					NULL								, NULL							, NULL						, NULL							,
					@SYSUserID							, GETDATE()						, NULL						, NULL							,
					Note
		FROM	PurchaseOrders 
	WHERE		ID = @PurchOrderID

	SET @PurchaseDeliveryID = SCOPE_IDENTITY()

	EXECUTE PurchaseDelivery_Create NULL	,@PurchaseDeliveryID	,@CompanyID		,@SysUserID		,@LanguageID

	SET @ReturnedValue = @PurchaseDeliveryID

	SELECT @ReturnedValue
	RETURN
END



-- SQL_STORED_PROCEDURE API_LOG_PurchaseReceiveTrans

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,24-2-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_LOG_PurchaseReceiveTrans]
	@CompanyID		INT , @LanguageID	INT	, @UserID	INT , @PurchOrderID		INT
AS
BEGIN

	DECLARE @PurchOrderTransID			INT						DECLARE @PurchContractTransID			INT
	DECLARE @PurchContractID			INT	
	
	DECLARE @BudgetPeriodID				INT

	DECLARE @ProductID					INT						DECLARE @InvDimensionID						INT
	DECLARE	@DescriptionEn				VARCHAR(250)			DECLARE	@DescriptionAr						VARCHAR(250)
	DECLARE @SiteID_PO					INT						DECLARE @StoreID_PO							INT
	DECLARE @LocationID_PO				INT						DECLARE @RackID_PO							INT
	DECLARE @ShelfID_PO					INT						DECLARE @BinID_PO							INT
	DECLARE @DelivaryAddress			VARCHAR(250)
	
	DECLARE	@QtyControl					BIT
	DECLARE @QtyOrdered					DECIMAL(18,6)			DECLARE @UOMID								INT
	DECLARE	@Amount						DECIMAL(18,6)
	DECLARE	@Bonus						BIT						DECLARE	@BonusAmount						DECIMAL(18,6)

	DECLARE @NetTotalBeforeDiscount		DECIMAL(18,6)			DECLARE @DiscountPercentage					DECIMAL(18,6)
	DECLARE @NetTotalAfterDiscount		DECIMAL(18,6)			DECLARE @TaxAmount							DECIMAL(18,6)
	DECLARE @NetTotalAfterTax			DECIMAL(18,6)			
	DECLARE	@DiscountPerUnit			DECIMAL(18,6)
	DECLARE	@DiscountTotal				DECIMAL(18,6)
	DECLARE @MainCurrencyAmount			DECIMAL(18,6)			DECLARE	@MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @MainCurrencyTaxAmount		DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)	
	DECLARE	@WantedDeliveryDate			DATETIME				DECLARE @DeliveryDate						DATETIME

	DECLARE	@FAGroupID					INT						DECLARE	@FAID								INT

	DECLARE @Qty						DECIMAL(18,6)			DECLARE	@OriginalQty						DECIMAL(18,6)
	DECLARE @BonusQty					DECIMAL(18,6)			DECLARE @QtyDelivered						DECIMAL(18,6)
	DECLARE	@QtyRemaining				DECIMAL(18,6)			DECLARE @ReturnQty							DECIMAL(18,6)

	DECLARE @MainUOMQty					DECIMAL(18,6)			DECLARE @MainUOMID							INT		
	DECLARE @MainUOMAmount				DECIMAL(18,6)			DECLARE @MainUOMConversion					DECIMAL(18,6)
	
	DECLARE	@CurrencyID					VARCHAR(4)				DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@ExchangeRate				DECIMAL(18,6)
	
	DECLARE	@SiteID						VARCHAR(250)			DECLARE @StoreID							INT
	DECLARE @LocationID					INT						DECLARE @RackID								INT
	DECLARE @ShelfID					INT						DECLARE @BinID								INT
	DECLARE @SalesOrderTransID			INT						DECLARE @CreatedJournal						VARCHAR(250)

	DECLARE	@BatchTempID				INT

	DECLARE @Note						VARCHAR(250)			DECLARE	@ErrorMessage						VARCHAR(500)

	CREATE TABLE #PurchaseOrderTrans
		(
			ID									INT				IDENTITY(1,1) NOT NULL	, CompanyID					INT				,	DescriptionEn					NVARCHAR(250)	,
			DescriptionAr						NVARCHAR(250)							, PurchOrderID				INT				,	PurchContractID					INT				,
			PurchContractTransID				INT										, ProductID					INT				,	PurchBudgetID					INT				,
			InvDimensionID						INT 									, OriginalQty				DECIMAL(18, 6)	,	Qty								DECIMAL(18, 6)	,
			QtyRemaining						DECIMAL(18, 6)							, UOMID						INT				,
			Amount								DECIMAL(18, 6)							, BonusQty					DECIMAL(18, 6)	,	Bonus							BIT				,
			BonusAmount							DECIMAL(18, 6)							, NetTotalBeforeDiscount	DECIMAL(18, 6)	,	DiscountPercentage				DECIMAL(18, 6)	,
			DiscountPerUnit						DECIMAL(18, 6)							, DiscountTotal				DECIMAL(18, 6)	,	NetTotalAfterDiscount			DECIMAL(18, 6)	,
			TaxAmount							DECIMAL(18, 6)							, NetTotalAfterTax			DECIMAL(18, 6)	,	CurrencyID						VARCHAR(4)		,
			ExchangeRate						DECIMAL(18, 6)							, MainCurrencyID			VARCHAR(4)		,	MainCurrencyAmount				DECIMAL(18, 6)	,
			MainCurrencyNetTotalAfterDiscount	DECIMAL(18, 6)							, MainCurrencyTaxAmount		DECIMAL(18, 6)	,	MainCurrencyNetTotalAfterTax	DECIMAL(18, 6)	,
			WantedDeliveryDate					DATETIME 								, DeliveryDate				DATETIME		,	FAGroupID						INT				,
			FAID								INT 									, MainUOMID					INT				,	MainUOMConversion				DECIMAL(18, 6)	,
			MainUOMQty							DECIMAL(18, 6)							, MainUOMAmount				DECIMAL(18, 6)	,	DelivaryAddress					NVARCHAR(250)	,
			SiteID								INT 									, StoreID					INT				,	LocationID						INT				,
			RackID								INT 									, ShelfID					INT				,	BinID							INT				,
			SalesOrderTransID					INT 									, CreatedJournal			BIT				,	Note							NVARCHAR(250)	
		)



	DECLARE PurchaseOrderTrans CURSOR FOR 
		SELECT	ID						, DescriptionEn					, DescriptionAr			, PurchOrderID						,
				PurchContractID			, PurchContractTransID			, ProductID				, BudgetPeriodID					,
				InvDimensionID			, OriginalQty					, Qty					, UOMID								,
				Amount					, BonusQty						, Bonus					, BonusAmount						,
				NetTotalBeforeDiscount	, DiscountPercentage			, DiscountPerUnit		, DiscountTotal						,
				NetTotalAfterDiscount	, TaxAmount						, NetTotalAfterTax		, CurrencyID						,
				ExchangeRate			, MainCurrencyID				, MainCurrencyAmount	, MainCurrencyNetTotalAfterDiscount	,
				MainCurrencyTaxAmount	, MainCurrencyNetTotalAfterTax	, WantedDeliveryDate	, DeliveryDate						,
				FAGroupID				, FAID							, MainUOMID				, MainUOMConversion					,
                MainUOMQty				, MainUOMAmount					, DelivaryAddress		, SiteID							,
				StoreID					, LocationID					, RackID				, ShelfID							,
				BinID					, SalesOrderTransID				, CreatedJournal		, Note
			FROM PurchaseOrderTrans
				WHERE PurchOrderID		= @PurchOrderID
					--AND SiteID		= ISNULL(@SiteID_H	, SiteID)
					--AND StoreID		= ISNULL(@StoreID_H	, StoreID)
					AND CompanyID		= @CompanyID
				ORDER BY ID
	
		
	OPEN PurchaseOrderTrans 
			 
	FETCH NEXT FROM PurchaseOrderTrans INTO		@PurchOrderTransID		, @DescriptionEn				, @DescriptionAr		, @PurchOrderID							,
												@PurchContractID		, @PurchContractTransID			, @ProductID			, @BudgetPeriodID						,
												@InvDimensionID			, @OriginalQty					, @Qty					, @UOMID								,
												@Amount					, @BonusQty						, @Bonus				, @BonusAmount							,
												@NetTotalBeforeDiscount	, @DiscountPercentage			, @DiscountPerUnit		, @DiscountTotal						,
												@NetTotalAfterDiscount	, @TaxAmount					, @NetTotalAfterTax		, @CurrencyID							,
												@ExchangeRate			, @MainCurrencyID				, @MainCurrencyAmount	, @MainCurrencyNetTotalAfterDiscount	,
												@MainCurrencyTaxAmount	, @MainCurrencyNetTotalAfterTax	, @WantedDeliveryDate	, @DeliveryDate							,
												@FAGroupID				, @FAID							, @MainUOMID			, @MainUOMConversion					,
												@MainUOMQty				, @MainUOMAmount				, @DelivaryAddress		, @SiteID								,
												@StoreID				, @LocationID					, @RackID				, @ShelfID								,
												@BinID					, @SalesOrderTransID			, @CreatedJournal		, @Note


			WHILE @@FETCH_STATUS = 0 
			BEGIN
				-- #### Calculate Remaining Qty ##### START

				SELECT	@QtyDelivered	= SUM(Qty)		,
						@ReturnQty		= SUM(ReturnQty)
					FROM PurchaseDelivery PD
						INNER JOIN PurchaseDeliveryTrans PDT ON PD.ID = PDT.PurchDeliveryID
				WHERE PDT.PurchOrderID			= @PurchOrderID
				  AND PDT.PurchOrderTransID		= @PurchOrderTransID
				  AND PD.PurchDeliveryStatusID	IN ('Delivered' , 'Invoiced' )


				SET @QtyDelivered		= ISNULL(@QtyDelivered , 0 )

				SET @ReturnQty			= ISNULL(@ReturnQty , 0 )

				SET @QtyRemaining		= @Qty - @QtyDelivered + @ReturnQty

				IF ABS(@QtyOrdered)		< 0.00001 SET @QtyOrdered = 0
				SET	@QtyOrdered			= CAST (@QtyOrdered AS NUMERIC(18,4))

				IF ABS(@QtyDelivered)	< 0.00001 SET @QtyDelivered = 0
				SET	@QtyDelivered		= CAST (@QtyDelivered AS NUMERIC(18,4))

				IF ABS(@ReturnQty)		< 0.00001 SET @ReturnQty = 0
				SET	@ReturnQty			= CAST (@ReturnQty AS NUMERIC(18,4))

				IF ABS(@QtyRemaining)	< 0.00001 SET @QtyRemaining = 0
				SET	@QtyRemaining		= CAST (@QtyRemaining AS NUMERIC(18,4))

				-- #### Calculate Remaining Qty ##### END

				IF @QtyRemaining>0
				BEGIN
					INSERT INTO #PurchaseOrderTrans
						(
							CompanyID							, DescriptionEn					,
							DescriptionAr						, PurchOrderID				,	PurchContractID					,
							PurchContractTransID				, ProductID					,	PurchBudgetID					,
							InvDimensionID						, OriginalQty				,	Qty								,
							QtyRemaining						, UOMID						,
							Amount								, BonusQty					,	Bonus							,
							BonusAmount							, NetTotalBeforeDiscount	,	DiscountPercentage				,
							DiscountPerUnit						, DiscountTotal				,	NetTotalAfterDiscount			,
							TaxAmount							, NetTotalAfterTax			,	CurrencyID						,
							ExchangeRate						, MainCurrencyID			,	MainCurrencyAmount				,
							MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount		,	MainCurrencyNetTotalAfterTax	,
							WantedDeliveryDate					, DeliveryDate				,	FAGroupID						,
							FAID								, MainUOMID					,	MainUOMConversion				,
							MainUOMQty							, MainUOMAmount				,	DelivaryAddress					,
							SiteID								, StoreID					,	LocationID						,
							RackID								, ShelfID					,	BinID							,
							SalesOrderTransID					, CreatedJournal			,	Note							
						)
					VALUES
						(	@CompanyID							, @DescriptionEn					,
							@DescriptionAr						, @PurchOrderID					, @PurchContractID					,
							@PurchContractTransID				, @ProductID					, @BudgetPeriodID					,
							@InvDimensionID						, @OriginalQty					, @Qty								,
							ISNULL(@QtyRemaining,0)				, @UOMID						, 
							@Amount								, @BonusQty						, @Bonus							,
							@BonusAmount						, @NetTotalBeforeDiscount		, @DiscountPercentage				,
							@DiscountPerUnit					, @DiscountTotal				, @NetTotalAfterDiscount			,
							@TaxAmount							, @NetTotalAfterTax				, @CurrencyID						,
							@ExchangeRate						, @MainCurrencyID				, @MainCurrencyAmount				,
							@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyTaxAmount		, @MainCurrencyNetTotalAfterTax		,
							@WantedDeliveryDate					, @DeliveryDate					, @FAGroupID						,
							@FAID								, @MainUOMID					, @MainUOMConversion				,
							@MainUOMQty							, @MainUOMAmount				, @DelivaryAddress					,
							@SiteID								, @StoreID						, @LocationID						,
							@RackID								, @ShelfID						, @BinID							,
							@SalesOrderTransID					, @CreatedJournal				, @Note							
						)
				END


			FETCH NEXT FROM PurchaseOrderTrans INTO		@PurchOrderTransID		, @DescriptionEn				, @DescriptionAr		, @PurchOrderID							,
														@PurchContractID		, @PurchContractTransID			, @ProductID			, @BudgetPeriodID						,
														@InvDimensionID			, @OriginalQty					, @Qty					, @UOMID								,
														@Amount					, @BonusQty						, @Bonus				, @BonusAmount							,
														@NetTotalBeforeDiscount	, @DiscountPercentage			, @DiscountPerUnit		, @DiscountTotal						,
														@NetTotalAfterDiscount	, @TaxAmount					, @NetTotalAfterTax		, @CurrencyID							,
														@ExchangeRate			, @MainCurrencyID				, @MainCurrencyAmount	, @MainCurrencyNetTotalAfterDiscount	,
														@MainCurrencyTaxAmount	, @MainCurrencyNetTotalAfterTax	, @WantedDeliveryDate	, @DeliveryDate							,
														@FAGroupID				, @FAID							, @MainUOMID			, @MainUOMConversion					,
														@MainUOMQty				, @MainUOMAmount				, @DelivaryAddress		, @SiteID								,
														@StoreID				, @LocationID					, @RackID				, @ShelfID								,
														@BinID					, @SalesOrderTransID			, @CreatedJournal		, @Note
		END
		CLOSE PurchaseOrderTrans 
		DEALLOCATE PurchaseOrderTrans

		SELECT	POT.ID								, POT.CompanyID					,	POT.DescriptionEn				,
				POT.DescriptionAr					, PurchOrderID					,	PurchContractID					,
				PurchContractTransID				, ProductID						,	PurchBudgetID					,
				InvDimensionID						, OriginalQty					,	Qty								,
				QtyRemaining						, POT.UOMID						,
				Amount								, BonusQty						,	Bonus							,
				BonusAmount							, NetTotalBeforeDiscount		,	DiscountPercentage				,
				DiscountPerUnit						, DiscountTotal					,	NetTotalAfterDiscount			,
				TaxAmount							, NetTotalAfterTax				,	CurrencyID						,
				ExchangeRate						, MainCurrencyID				,	MainCurrencyAmount				,
				MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount			,	MainCurrencyNetTotalAfterTax	,
				WantedDeliveryDate					, DeliveryDate					,	FAGroupID						,
				FAID								, MainUOMID						,	MainUOMConversion				,
				MainUOMQty							, MainUOMAmount					,	DelivaryAddress					,
				SiteID								, StoreID						,	LocationID						,
				RackID								, ShelfID						,	BinID							,
				SalesOrderTransID					, CreatedJournal				,	POT.Note						,
				IP.BarCode							, IP.Code						,	IUOM.DescriptionEn UOMDEn		,
				IUOM.DescriptionAr		UOMDAr			
				FROM #PurchaseOrderTrans POT
					LEFT JOIN InvProducts IP ON POT.ProductID=IP.ID
					LEFT JOIN InvUOM IUOM ON POT.UOMID=IUOM.ID
		RETURN

		DROP Table #PurchaseOrderTrans
END



-- SQL_STORED_PROCEDURE API_LOG_PurchaseReceiveTrans_Approve

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,23-2-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_LOG_PurchaseReceiveTrans_Approve]
	@CompanyID		INT , @LanguageID	INT				, @UserID				INT	, @PurchDeliveryID		INT,
	@ProductID		INT	, @Qty			Decimal(18,8)	, @LastTransFlag		BIT , @CloseFlag			BIT 
AS
BEGIN

	DECLARE @EmpID								INT
	DECLARE @SYSUserID							INT

	DECLARE @PurchOrderID						INT
	DECLARE @PurchOrderStatus					VARCHAR(100)

	DECLARE @ReturnedValue						INT
	DECLARE @ErrorMassege						VARCHAR(200)

	SET @EmpID = @UserID

	----CHECK User ID

	SELECT @SYSUserID = UserID
		FROM HrEmpTable
	WHERE ID = @EmpID

	UPDATE  PurchaseDeliveryTrans
		SET Qty = @Qty
	WHERE	PurchDeliveryID = @PurchDeliveryID AND
			ProductID		= @ProductID

	EXECUTE PurchaseDelivery_Create NULL	,@PurchDeliveryID	,@CompanyID		,@SysUserID		,@LanguageID

	IF @LastTransFLAG = 1
	BEGIN
		IF @CloseFlag = 1
		BEGIN
			UPDATE PurchaseDelivery
				SET ClosePO = @CloseFlag
			WHERE	ID = @PurchDeliveryID 
		END

		EXECUTE PurchaseDelivery_FirstApprove	NULL	,@PurchDeliveryID	,@CompanyID		,@SysUserID		,@LanguageID
		EXECUTE PurchaseDelivery_Validate		NULL	,@PurchDeliveryID	,@CompanyID		,@SysUserID		,@LanguageID
		EXECUTE PurchaseDelivery_FinalApprove	NULL	,@PurchDeliveryID	,@CompanyID		,@SysUserID		,@LanguageID

		SELECT @ReturnedValue
		RETURN
	END

	ELSE
	BEGIN
		SELECT @PurchOrderID= PurchOrderID 
			FROM PurchaseDelivery
		WHERE ID=@PurchDeliveryID

		SELECT @PurchOrderStatus = PurchOrderStatusID 
			FROM PurchaseOrders 
		WHERE  ID=@PurchOrderID


		SET @ReturnedValue = @PurchOrderStatus

		SELECT @ReturnedValue
		RETURN
	END

END



-- SQL_STORED_PROCEDURE API_LOG_ReceivePurchases_Update
CREATE PROCEDURE [dbo].[API_LOG_ReceivePurchases_Update] 
	 @CompanyID		INT			, @UserID			INT	 , @PurchaseDeliveryID	INT		, @LanguageID			INT	 	 
AS
BEGIN

	--update PurchaseDelivery 
	--set PurchDeliveryStatusID = ''
	--where ID = @PurchaseDeliveryID

	select (	

			select PD.ID , PD.Code , PD.VendID , VT.DescriptionEn Vender , PD.StoreID ,So.DescriptionEn ,
					(select PDT.ID , PDT.ProductID , P.DescriptionEn , QtyOrdered , Qty QtyReceived 
						from PurchaseDeliveryTrans	PDT
						left Join InvProducts		P	On PDT.ProductID = P.ID
						where PDT.PurchDeliveryID = PD.ID
							For json Path) Prt
				from PurchaseDelivery	PD
				left Join VendTable		VT On PD.VendID = VT.ID
				left Join InvStores		SO On PD.StoreID = SO.ID
					for json Path )


END




-- SQL_STORED_PROCEDURE API_LOG_Reservation_Update
CREATE PROCEDURE [dbo].[API_LOG_Reservation_Update] 
	 @CompanyID				INT					, @UserID					INT		, @SalesOrderID		INT		,		
	 @StoreData				NVARCHAR (MAX)		, @SalesOrderTransID		INT		, @ProductID		INT		,
	 @LanguageID			INT	
AS
BEGIN

	Declare @ID							INT
	Declare @SiteID						INT
	Declare	@StoreID					INT
	Declare	@RequesteQty				Decimal(18,6)

	DECLARE @ErrorMessage				VARCHAR(250)


	SELECT *
		INTO #StoreData
		FROM OPENJSON(@StoreData)
			WITH (
			SiteID			INT				'$.SiteID'			,
			StoreID			INT				'$.StoreID'			,
			RequesteQty		Decimal(18,6)	'$.RequesteQty'		,
			ID				INT				'$.ID'
			)


	DECLARE StoreData CURSOR FOR
		SELECT  SiteID , StoreID , RequesteQty , ID 
			FROM #StoreData

	OPEN StoreData
	FETCH NEXT FROM StoreData INTO   @SiteID , @StoreID ,  @RequesteQty , @ID

	WHILE @@FETCH_STATUS = 0
	BEGIN

				SELECT @RequesteQty as ReserveQty
		RETURN

		
		--UPDATE InvReservations
		--	SET ReserveQty = @RequesteQty
		--WHERE ID = @ID

		

		--INSERT INTO InvReservations
		--	(	CompanyID		, ReferenceID		, ReferenceTransID	,
		--		ProductID		, SiteID			, StoreID			,
		--		ReserveQty
		--)

		--VALUES
		--	(	@CompanyID		, @SalesOrderID		, @SalesOrderTransID	,
		--		@ProductID		, @SiteID			, @StoreID				,
		--		@ReserveQty
		-- )

		FETCH NEXT FROM StoreData INTO @SiteID , @StoreID ,  @RequesteQty , @ID

		
	END

	CLOSE StoreData
	DEALLOCATE StoreData

	DROP TABLE #StoreData

	


END


-- SQL_STORED_PROCEDURE API_LOG_SalesInvoice_Create
CREATE PROCEDURE [dbo].[API_LOG_SalesInvoice_Create] 
	@CompanyID		INT	, @UserID			INT		, @CustID		INT				, @Date		DATETIME ,
	@PaymentTerm	INT	, @ProductID		INT		, @Qty			Decimal(18,6)	, @LanguageID	INT
AS
BEGIN

	Declare	@SalesOrderID				INT
	Declare	@SalesOrderTeansID			INT
	Declare	@SiteID						INT
	Declare	@StoreID					INT


		--SELECT @SiteID = SiteID , @StoreID = StoreID 
		--	FROM InvPositionStores
		--WHERE UserID = '947'
	
--	INSERT INTO SalesInvoices
--            (	CompanyID							, Code						, SalesInvoiceDate				, SalesInvoiceStatusID				, SalesTypeID					,
--				AccountTypeID						, AccountCode				, AccountID						, InvoiceNo							, DescriptionEn					,
--				DescriptionAr						, CustPO					, CustLCID						, CustContactID						, CustTelephone					, 
--				CustDepartmentID					, CustPostingProfileID		, PaymentTermID					, DeliveryTermID					, DeliveryMethodID				,
--				CustInstallmentTypeID				, SalesInvoiceDueDate		, TaxGroupID					, TaxExemptionNumber				, SalesDivisionID				, 
--				SalesQuotationID					, SalesOrderID				, SalesContractID				, SalesManID						, OrgID							,
--				ProjectID							, DiscountPercentage		, ManualDiscountAmount			, ManualDiscountAllocationTypeID	, NetTotalBeforeDiscount		,
--				MaxAdditionalDiscount				, DiscountTransTotal		, PromoDiscountPercent			, PromoDiscount						, DiscountTotal					,
--				NetTotalAfterDiscount				, TotalTax					, NetTotalAfterTax				, ExtraCostAmount					, ExtraCostTaxAmount			,
--				ExtraCostAmountAfterTax				, CurrencyID				, ExchangeRateManual			, ExchangeRate						, MainCurrencyID				,
--				MainCurrencyNetTotalAfterDiscount	, MainCurrencyTotalTax		, MainCurrencyNetTotalAfterTax	, MainCurrencyExtraCostAmount		, MainCurrencyExtraCostTaxAmount,
--				MainCurrencyExtraCostAmountAfterTax	, AmountToWordEn			, AmountToWordAr				, SiteID							, StoreID						,
--				ProductCode							, MarginPercentage			, AdjustedSalesInvoiceDueDate	, ReceiptTypeID						, ReceiptMethodID				,
--				ReceiptMethodTypeID					, ReceiptAccountTypeID		, ReceiptAccountCode			, ReceiptAccountID					, ReceiptAmount					,
--				MainCurrencyReceiptAmount			, ReceiptBankNameID			, ReceiptChequeID				, ReceiptChequeNumber				, ReceiptChequeDate				,
--				CardLastFourDigits					, CashierID					, CashBookID					, CPN								, SubmissionDate				, 
--				ApprovalNumber						, SalesCommisionProposalID	, TrackingNumber				, InsuranceCustID					, InsuranceContractID			,
--				InsuranceMemberNo					, InsuranceConfirmationNo	, InsuranceInvoiceID			, CustomerPercentage				, CompanyPercentage				, 
--				TotalCompanyAmount					, TotalCustomerAmount		, MainCurrencyTotalCompanyAmount, MainCurrencyTotalCustomerAmount	, ReferenceTableName			,
--				ReferenceTableTransName				, VendID					, PurchInvoiceID				, AutomaticSalesInvoice				, DirectSalesInvoice			,
--				RetailSalesInvoice					, RetailSalesInvoiceID		, LedgerVoucherID				, CreatedUser						, CreatedDate					,
--				PostedUser							, PostedDate				, Note
--			)
--VALUES      (										,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								,									,								,
--													,							,								
--			)


--	INSERT INTO SalesInvoiceTrans
--        (	CompanyID					, SalesInvoiceID				, SalesOrderID				, SalesOrderTransID					,
--			SalesDeliveryID				, SalesDeliveryTransID			, SalesContractID			, SalesContractTransID				,
--			SalesInquiryID				, SalesInquiryTransID			, CustID					, InvoiceCustID						, 
--			SalesInvoiceTransTypeID		, ConsignmentAgreementID		, ProductID					, InvDimensionID					,
--			ProductKitID				, DescriptionEn					, DescriptionAr				, UOMID								,
--			Qty							, AvailableQty					, ReturnQty					, SecondaryUOMID					,	
--			SecondaryUOMQty				, SalesAmount					, Amount					, NetTotalBeforeDiscount			,
--			DiscountTypeID				, DiscountPercentage			, DiscountPerUnit			, AdditionalDiscount				,
--			PromotionDiscount			, PromotionDiscountPercentage	, TotalPromotion			, DiscountTotal						,
--			NetTotalAfterDiscount		, TaxAmount						, NetTotalAfterTax			, PurchaseAmount					,
--			TotalPurchaseAmount			, ReceiptAmount					, InstallmentCount			, InstallmentFeePercentage			,
--			InstallmentFeeAmount		, OriginalAmount				, CurrencyID				, ExchangeRate						, 
--			MainCurrencyID				, MainCurrencySalesAmount		, MainCurrencyAmount		, MainCurrencyNetTotalAfterDiscount	, 
--			MainCurrencyTaxAmount		, MainCurrencyNetTotalAfterTax	, MainUOMID					, MainUOMConversion					,
--			MainUOMQty					, MainUOMAvailableQty			, MainUOMAmount				, MainUOMReturnQty					,
--			AvgSales					, UnitCost						, MainCurrencyCostTotal		, MainCurrencyCostPerUnit			, 
--			MainCurrencyCostTotal_Temp	, MainCurrencyCostPerUnit_Temp	, MarginPercentage			, DelivaryAddress					, 
--			SalesDivisionID				, SalesManID					, SiteID					, StoreID							,
--			LocationID					, RackID						, ShelfID					, BinID								,
--			PromotionReferenceID		, CountingTypeID				, CreatedJournal			, RetailSalesInvoiceID				,
--			RetailSalesInvoiceTransID	, ReferenceTableName			, ReferenceTableTransName	, InsuranceProductGroupID			,
--			DiscountCustomerPercentage	, DiscountCompanyPercentage		, CustomerAmount			, CompanyAmount						,
--			CustomerDiscountAmount		, CompanyDiscountAmount			, CustProductCode			, InvoiceImportDetailsProductID		, 
--			InsuranceNote				, Note
--		)
--VALUES       
--		)								,								,							,									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 								, 							, 									, 
--										, 							

--			)




	 SELECT (SELECT top (1) 1 ID , so.Code , so.SalesInvoiceStatusID , CT.ID as CustomerID ,CT.DescriptionEn as CustomerDescription , 
							CT.Address  address,so.SalesInvoiceDate , so.NetTotalAfterTax  , so.TotalTax ,so.DiscountTotal ,
							so.NetTotalBeforeDiscount , 
					(SELECT SOT.ID ,  ProductID , p.DescriptionEn as ProductDescription	, Qty , Amount , P.SalesPrice , SOT.CurrencyID
						FROM SalesInvoiceTrans SOT
						left join InvProducts P on p.id = sot.ProductID 
					WHERE SOT.SalesOrderID = So.ID for Json Path ) Products
		FROM SalesInvoices	SO
		left Join CustTable CT On CT.ID = So.CustPO
		--where SO.SalesManID = @UserID
		--@custid
	FOR JSON PATH )

END


-- SQL_STORED_PROCEDURE API_LOG_SalesOrder_Create
CREATE PROCEDURE [dbo].[API_LOG_SalesOrder_Create] 
	 @CompanyID			INT				, @UserID			INT		,   @CustID			INT			, 
	 @DataHeader		NVARCHAR (MAX)	, @SalesOrderID		INT		,	@LanguageID		INT		

AS
BEGIN

	DECLARE	@SiteID						INT
	DECLARE	@StoreID					INT


	IF (@SalesOrderID = 0  )
	BEGIN

		--SELECT @SiteID = SiteID , @StoreID = StoreID 
		--	FROM InvPositionStores
		--WHERE UserID = @UserID
		

	INSERT INTO SalesOrders
		(	CompanyID					, Code					, DescriptionEn					, DescriptionAr						, 
			SalesOrderStatusID			, SalesOrderDate		, CustID						, InvoiceCustID						, ReserveActionTypeID			,
			CustContactID				, CustLCID				, TaxGroupID					, TaxExemptionNumber				, ReceiptMethodID				, 
			PaymentTermID				, SalesContractID		, SalesQuotationID				, CustDepartmentID					, CustPO						,
			SendForOverdueApproval		, OTPCode				, ValidUntil					, PriorityID						, SendForCreditApproval			, 
			DeliveryDate				, DiscountPercentage	, ManualDiscountAmount			, ManualDiscountAllocationTypeID	, NetTotalBeforeDiscount		,
			DiscountTotal				, NetTotalAfterDiscount	, TotalTax						, NetTotalAfterTax					, CurrencyID					,
			ExchangeRateManual			, ExchangeRate			, MainCurrencyID				, MainCurrencyNetTotalAfterDiscount	, MainCurrencyNetTotalAfterTax	,
			AmountToWordEn				, AmountToWordAr		, PrePaymentAmount				, PrePaymentSettled					, PrePaymentRemaining			,
			MarginValue					, MarginPercentage		, SiteID						, StoreID							, ProjectID						,
			OrgID						, ProductCode			, DelivaryAddress				,
			SalesDivisionID				, SalesManID			, AcceptDecimalsInSecondaryUOM	, DeliveryLocation					, StructureElement				, 
			CreditLimit					, CreditBalance			, UpdateLines					, AvailableQtyValidation			, CreatedUser					,
			CreatedDate					, PostedUser			, PostedDate					, Note								, CreatedSource
		)

	VALUES   
		(	@CompanyID					, '****'				, null							, null								,
			'Created'					, GetDAte()				, null							, 0									,	'Reserve '					,
			 null						, 0						, 0								, null								, null								,
			 0							, 0						, null							, null								, null							,
			 0							, null					, GetDAte()						, 0									, 0	 							,
			 GetDAte()					, 0						, 0								, null								, 0								,
			 0							, 0						, 0								, 0									, 'JOD'							,
			 0							, 0						, 'JOD'							, 0									, 0								,
			 null						, null					, 0								, 0									, 0								,
			 0							, 0						, @SiteID						, @StoreID							, 0								,
			 0							, null					, null							,
			 0							, 0	 					, 0								, null								, 0								,
			 0							, 0						, 0								, 0									, @UserID						,
			 GetDate()					, 0 					, GetDate()						, null								, null								
		)

		SET  @SalesOrderID = SCOPE_IDENTITY() 
		
		EXECUTE SalesOrders_Create null,@SalesOrderID,@companyID,@userID,@LanguageID


		EXECUTE API_LOG_SalesOrderTrans_Create @companyID,@userID,@SalesOrderID,@DataHeader,@LanguageID

		SELECT @SalesOrderID as  SalesOrderID
		RETURN

	END

	--ELSE
	--BEGIN 

	--	EXECUTE API_LOG_SalesOrderTrans_Create @companyID,@userID,@SalesOrderID,@DataHeader,@LanguageID

	--END

	-- SELECT (SELECT top (5) 1 ID , so.Code , so.SalesOrderStatusID , CT.ID as CustomerID ,CT.DescriptionEn as CustomerDescription , 
	--						CT.Address  address,so.SalesOrderDate , so.NetTotalAfterTax  , so.TotalTax ,so.DiscountTotal ,
	--						so.NetTotalBeforeDiscount , 
	--				(SELECT SOT.ID ,  ProductID , p.DescriptionEn as ProductDescription	, Qty , Amount , P.SalesPrice , SOT.CurrencyID
	--					FROM SalesOrderTrans SOT
	--					left join InvProducts P on p.id = sot.ProductID 
	--				WHERE SOT.SalesOrderID = So.ID for Json Path ) Products
	--	FROM SalesOrders	SO
	--	left Join CustTable CT On CT.ID = So.CustID
	--	where SO.SalesManID = @UserID
	--	@custid
	--FOR JSON PATH )
	

END


-- SQL_STORED_PROCEDURE API_LOG_SalesOrderTrans_Create
CREATE PROCEDURE [dbo].[API_LOG_SalesOrderTrans_Create] 
	 @CompanyID				INT					, @UserID			INT	, @SalesOrderID		INT		,		
	 @DataQuery				NVARCHAR (MAX)		, @LanguageID		INT
AS
BEGIN

	DECLARE @ProductID					INT						Declare @ProductDescriptionEn		varchar(250)
	DECLARE @Qty						Decimal(18,6)			Declare @ProductDescriptionAr		varchar(250)	
	Declare	@SalesOrderTeansID			INT						Declare @UOMID						INT
	Declare	@SiteID						INT						DECLARE @Amount						Decimal(18,6)
	Declare	@StoreID					INT						Declare @Code						varchar(250)
	Declare	@CustomerID					INT
	DECLARE @Stores						NVARCHAR(MAX)
	Declare	@SalesOrderTransID			INT

	SELECT *
		INTO #DataQuery
		FROM OPENJSON(@DataQuery)
			WITH (
			ProductID					INT				'$.ProductID'					,
			Qty							Decimal(18,6)	'$.RequestedQty'				,
			Stores						NVARCHAR(MAX)	'$.Stores'	AS JSON	
			)

	DECLARE DataQuery CURSOR FOR
		SELECT	ProductID	,
				Qty			,
				Stores
			FROM #DataQuery

	OPEN DataQuery
	FETCH NEXT FROM DataQuery INTO  @ProductID	, @Qty , @Stores						

	WHILE @@FETCH_STATUS = 0
	BEGIN

		
		--SELECT	 
		--		@ProductDescriptionEn	= P.DescriptionEn	,
		--		@ProductDescriptionAr	= P.DescriptionAr	, 
		--		@UOMID					= U.ID	
		--	FROM InvProducts	P
		--	left join InvUOM	U on p.UOMID = U .ID 
		--WHERE P.ID = @ProductID



		INSERT INTO SalesOrderTrans
		          (		CompanyID							, DescriptionEn						, DescriptionAr					,
						SalesOrderID						, SalesContractID					, SalesContractTransID			, TransactionTypeID					,
						ProductID							, ProductCode						, InvDimensionID				, ProductSpecificationID			,
						ProductKitID						, Qty								, CompanyAvailableQty			, AvailableQty						,
						ReserveQty							, OnDemandQty						, ReservationIndicatorID		, UOMID								,
						Amount								, UnitCost							, NetTotalBeforeDiscount		, DiscountTypeID					,
						DiscountPercentage					, DiscountPerUnit					, AdditionalDiscount			, CashDiscount						,
						DiscountTotal						, NetTotalAfterDiscount				, TaxAmount						, NetTotalAfterTax					,
						CurrencyID							, ExchangeRate						, MainCurrencyID				, MainCurrencyAmount				,
						MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount				, MainCurrencyNetTotalAfterTax	, MainUOMID							,
						MainUOMConversion					, MainUOMQty						, MainUOMAvailableQty			, MainUOMReserveQty					,
						MainUOMAmount						, SecondaryUOMQty					, SecondaryUOMID				, WantedDeliveryDate				,
						DeliveryDate						, DelivaryAddress					, CustProductCode				, SiteID							,
						StoreID								, LocationID						, RackID						, ShelfID							,
						
						BinID								, CreatedJournal					, AcceptDecimalsInSecondaryUOM	, Note
					)

		select			@CompanyID							, DescriptionEn						, DescriptionAr					,
						@SalesOrderID						, null								, null							, null								,
						@ProductID							, Code								, null							, null 								,
						null								, @Qty								, 0								, 0									,
						0									, 0									, null							, null							,
						null								, 0									, 0								, 0									,
						0									, 0									, 0								, 0									,
						0									, 0									, 0 							, 0									,
						null								, 0									, 'JOD'							, 0									,
						0									, 0									, 0								, 0									,
						0									, 0									, 0								, 0									,
						0									, 0									, 0								, GETDATE()							,
						GETDATE()							, null								, null							, 0									,
						0									, 0									, 0								, 0									,
						0									, 0	 								, 0								, null			
				from InvProducts
				where ID = @ProductID 
				--and CompanyID = @CompanyID

		set  @SalesOrderTransID = SCOPE_IDENTITY() 


		--IF	@Stores	 IS NOT NULL
		--BEGIN

			EXECUTE API_LOG_Reservation_Update		@CompanyID					, @UserID					, 
													@SalesOrderID				, @Stores					, 
													@SalesOrderTransID			, @ProductID				,
													@LanguageID				
																	
		--END

	FETCH NEXT FROM DataQuery INTO		@ProductID	, @Qty , @Stores

	END

	CLOSE DataQuery
	DEALLOCATE DataQuery

	--select @SalesOrderTransID as  SalesOrderTransID
	--return 

	--	SET  @SalesOrderTeansID = SCOPE_IDENTITY() 
	--	EXECUTE SalesOrders_Create null,@SalesOrderTeansID,@companyID,@userID,@LanguageID


	SELECT (SELECT Top(1) SO.id , so.Code , so.SalesOrderStatusID , CT.ID as CustomerID ,CT.DescriptionEn as CustomerDescription , 
					CT.Address  address,so.SalesOrderDate , so.NetTotalAfterTax  , so.TotalTax ,so.DiscountTotal ,
					so.NetTotalBeforeDiscount , 
			(select SOT.ID ,  ProductID , p.DescriptionEn as ProductDescription	, Qty , Amount , NetTotalAfterTax
				from SalesOrderTrans SOT
				left join InvProducts P on p.id = sot.ProductID 
			where SOT.SalesOrderID = So.ID for Json Path ) Products
		FROM SalesOrders	SO
		left Join CustTable CT On CT.ID = So.CustID
		where SO.ID = @SalesOrderID
	for Json Path , WITHOUT_ARRAY_WRAPPER )
	

END


-- SQL_STORED_PROCEDURE API_LOG_SalesQuotations_Create
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,2-1-2021,>
-- Description:	<CashVan Sataus Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_LOG_SalesQuotations_Add]
	@CompanyID			INT				, @LanguageID		INT			, 
	@UserID				INT				, @CustID			INT			, 
	@Date				DateTime		, @ValidDate		DateTime	,
	@PaymentTermID		INT
AS
BEGIN
	
	DECLARE @DescriptionEn				VARCHAR(250)			DECLARE @DescriptionAr				VARCHAR(250)

	DECLARE @EmpID						INT						DECLARE	@PositionID					INT
	DECLARE @SysUserID					INT

	DECLARE @CustTelephone				VARCHAR(250)			DECLARE @CustDeptID					INT

	DECLARE @SiteID						INT						DECLARE @StoreID					INT
	DECLARE @SalesDivisionID			INT						DECLARE @SalesQuotationsID			INT

	DECLARE @CurrencyID					VARCHAR(10)				DECLARE @MainCurrencyID				VARCHAR(10)

	DECLARE @ReturendValue				INT

	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SET @EmpID = @UserID

	SET @CurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	SELECT	@DescriptionEn	= DescriptionEn							,
			@DescriptionAr	= ISNULL(DescriptionAr,DescriptionEn)	,
			@CustTelephone	= Mobile
		FROM CustTable
	WHERE ID = @CustID

	SELECT	@SysUserID	=	UserID		,
			@PositionID	=	PositionID
		FROM HrEmpTable 
	WHERE ID = @EmpID

	SELECT	@SalesDivisionID	= SD.ID		,
			@SiteID				= SiteID	,
			@StoreID			= StoreID
		FROM SalesDivisions SD
			INNER JOIN SalesDivisionPositions	SDP	ON SDP.SalesDivisionID	= SD.ID
			LEFT JOIN InvPositionStores			IPS	ON IPS.PositionID		= SDP.PositionID
	WHERE SDP.PositionID = @PositionID

	INSERT INTO SalesQuotations
		(	CompanyID					, Code							, SalesQuotationDate					, SalesQuotationStatusID	,
			DescriptionEn				, DescriptionAr					, AccountID								, AccountContactID			,
			CustID						, CustContactID					, CustDeptID							, CustTelephone				,
			AllocationTypeID			, SalesTemplateID				, CopyFromSalesQuotationID				, 
			SubscriptionContractID		, ContractTypeID				,
			PackageTypeID				, PeriodTypeID					, PaymentTermID							, ReceiptMethodID			,
			CustLCID					, TaxGroupID					, ConvertTo								, SalesQuotationVersionID	,
			TargetQuotationDate			, ValidUntil					, PriorityID							, SubmissionDate			,
			DeliveryLocation			, CurrencyID					, ExchangeRate							,
			NetTotalBeforeDiscount		, DiscountTotal					, NetTotalAfterDiscount					, MaxAdditionalDiscount		,
			TotalTax					, NetTotalAfterTax				, TotalExtraCost						, NetTotal					,
			MainCurrencyID				, MainCurrencyNetTotalAfterTax	, MainCurrencyNetTotalAfterDiscount		, TotalCost					,
			SalesMargin					, PurchRFQID					, DeliveryDate							, DeliveryAddress			,
			SiteID						, StoreID						, SalesDivisionID						, SalesManID				,
			SalesCoordinatorID			, CustRFQNumber					, DeliveryPeriod						, SalesInvoiceID			,
			HideItemPrice				, HideTotalAmount				, LostReason							, ExwLocation				,
			Round						, SendForCreditApproval			, SendForApproval						, DemoFlag					,
			CreditLimit					, CreditBalance					, CompetitorID							, CompetitorDifference		,
			CompititorDeliveryPeriod	, DeliveryMethodID				, DelivaryAddress						, Attention					,
			NoteTemplateID				, CollectiveNote				, LossNote								, CostsheetID				,
			CreatedUser					, CreatedDate					, PostedUser							, PostedDate				,
			Note						)
	VALUES        
		(	@CompanyID					, '****'						, @Date									, 'Created'					,
			@DescriptionEn				, @DescriptionAr				, NULL									, NULL						,
			@CustID						, NULL							, NULL									, @CustTelephone			, 
			NULL						, NULL							, NULL									, 
			NULL						, NULL							,
			NULL						, NULL							, @PaymentTermID						, NULL						,
			NULL						, NULL							, 'None'								, NULL						,
			NULL						, @ValidDate					, NULL									, NULL						,
			NULL						, @CurrencyID					, 0										,
			0							, 0								, 0										, 0							,
			0							, 0								, 0										, 0							,
			@MainCurrencyID				, 0								, 0										, 0							,
			NULL						, NULL							, NULL									, NULL						,
			@SiteID						, @StoreID						, NULL									, NULL						,
			NULL						, NULL							, NULL									, NULL						,
			0							, 0								, NULL									, NULL						,
			0							, 0								, 0										, 0							,
			0							, 0								, NULL									, 0							,
			0							, NULL							, NULL									, NULL						,
			NULL						, NULL							, NULL									, NULL						,
			@SysUserID					, GETDATE()						, NULL									, NULL						,
			NULL						)

	SET @SalesQuotationsID = SCOPE_IDENTITY()

	EXECUTE SalesQuotations_Create	NULL, @SalesQuotationsID, @CompanyID, @SysUserID, @LanguageID

	SET @ReturendValue	= @SalesQuotationsID

	SELECT @ReturendValue ID

	RETURN

END


-- SQL_STORED_PROCEDURE API_LOG_SalesQuotationTrans_Add

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,2-1-2021,>
-- Description:	<CashVan Sataus Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_CV_SalesQuotationTrans_Add]
	@CompanyID			INT				, @LanguageID			INT				, 
	@UserID				INT				, @SalesQuotationID		INT				, 
	@ProductID			INT				, @Qty					DECIMAL(18, 6)	,
	@Amount				DECIMAL(18, 6)	, @FLAG					BIT				

AS
BEGIN

	DECLARE @DescriptionEn				VARCHAR(250)			DECLARE @DescriptionAr				VARCHAR(250)

	DECLARE @EmpID						INT						DECLARE	@PositionID					INT
	DECLARE @SysUserID					INT

	DECLARE @CustTelephone				VARCHAR(250)			DECLARE @CustDeptID					INT

	DECLARE @SiteID						INT						DECLARE @StoreID					INT
	DECLARE @SalesDivisionID			INT

	DECLARE @CurrencyID					VARCHAR(10)				DECLARE @MainCurrencyID				VARCHAR(10)
	Declare @Code						int
	Declare @Salesquotationdate			DATETIME				Declare	@SalesquotationstatusID		INT	

	Declare @Accountid					INT						Declare @AccountcontactID			INT			
	Declare @CustcontactID				INT										
	Declare @AllocationtyPeid			INT						Declare @WarrantyMonthPeriod		INT			
	Declare @PackagetypeID				INT						Declare @PeriodTypeid				INT			
	Declare @ReceiptmethodID			INT						Declare @CustLCID					INT			
	Declare @SalesquotationversionID	INT										
		

	DECLARE @CustID						INT
	DECLARE @ContractTypeID				INT
	DECLARE @PaymentTermID				INT
	DECLARE @TaxGroupID					INT
	DECLARE @ExchangeRate				INT

	DECLARE @ReturendValue				INT

	DECLARE	@ErrorMessage				VARCHAR(250)
	
	SET @EmpID = @UserID

	SELECT	@CompanyID				 = CompanyID				,	@Code				 = Code					, @SalesQuotationDate		= SalesQuotationDate	,
			@SalesQuotationStatusID	 = SalesQuotationStatusID	,	@DescriptionEn		 = DescriptionEn		, @DescriptionAr			= DescriptionAr			,
			@AccountID				 = AccountID				,	@AccountContactID	 = AccountContactID		, @CustID					= CustID				,
			@CustContactID			 = CustContactID			,	@CustDeptID			 = CustDeptID			, @CustTelephone			= CustTelephone			,
			@AllocationTypeID		 = AllocationTypeID			,	@WarrantyMonthPeriod = WarrantyMonthPeriod	, @ContractTypeID			= ContractTypeID		,
            @PackageTypeID			 = PackageTypeID			,	@PeriodTypeID		 = PeriodTypeID			, @PaymentTermID			= PaymentTermID			,
			@ReceiptMethodID		 = ReceiptMethodID			,	@CustLCID			 = CustLCID				, @TaxGroupID				= TaxGroupID			,
			@SalesQuotationVersionID = SalesQuotationVersionID	,	@CurrencyID			 = CurrencyID			, @ExchangeRate				= ExchangeRate			,
			@MainCurrencyID			 = MainCurrencyID			,	@SiteID				 = SiteID				, @StoreID					= StoreID				,
			@SalesDivisionID		 = SalesDivisionID			
		FROM   SalesQuotations
	 WHERE ID = @SalesQuotationID

	SET @CurrencyID		= DBO.Currency_GetMainCurrency(@CompanyID)
	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	SELECT	@SysUserID	=	UserID		,
			@PositionID	=	PositionID
		FROM HrEmpTable
	WHERE ID = @EmpID

	INSERT INTO SalesQuotationTrans
                        ( CompanyID						, SalesQuotationID		, SalesQuotationVersionID		,
						 SubscriptionContractID			, ProductTemplateID		, OptionNumber					,
						 ProductID						, DescriptionEn			, DescriptionAr					,
						 ContractTypeID					, PackageTypeID			, PeriodTypeID					, 
                         ProductClassificationID		, ProductGroupID		, ProductCategoryID				,
						 BrandID						, ClassID				, SizeID						,
						 ColorID						, StyleID				, StrengthID					,
						 ComponentValue					, ComponentID			, Qty							,
						 AvailableQty					, UOMID					, MainAmount					,
						 OriginalAmount					, SalesAmount			, Amount						,
						 RentAmount						, NetTotalBeforeDiscount, ProductTotalCost				,
						 DiscountPercentage				, DiscountPerUnit		, AdditionalDiscount			,
						 DiscountTotal					, NetTotalAfterDiscount	, MainNetTotalAfterDiscount		, 
                         TaxAmount						, NetTotalAfterTax		, CurrencyID					,
						 ExchangeRate					, MainCurrencyID		, MainCurrencyNetTotalAfterTax	,
						 WarrantyMonthPeriod			, ProductCost			, RFQExtraCost					,
						 ExtraCost						, TotalCost				, SalesMargin					,
						 Markup							, MainUOMID				, MainUOMConversion				,
						 MainUOMQty						, MainUOMAvailableQty	, MainUOMAmount					,
						 DeliveryDays					, DelivaryDate			, DelivaryAddress				,
						 SiteID							, StoreID				, LocationID					,
						 RackID							, ShelfID				, BinID							, 
                         MaterialSourcingTypeID			, AdditionalCost		, RFQTransID					, 
						 CostsheetTransID				, Note
						 )

     SELECT				 CompanyID						, @SalesQuotationID		, @SalesQuotationVersionID		,
						 NULL							, ProductTemplateID		, NULL							,
						 ID								, DescriptionEn			, DescriptionAr					,
						 @ContractTypeID				, @PackageTypeID		, @PeriodTypeID					, 
                         ProductClassificationID		, ProductGroupID		, ProductCategoryID				,
						 BrandID						, ClassID				, SizeID						,
						 ColorID						, StyleID				, StrengthID					,
						 ComponentValue					, ComponentID			, @Qty							,
						 0								, UOMID					, 0								,
						 0								, 0						, @Amount						,
						 0								, 0						, 0								,
						 0								, 0						, 0								,
						 0								, 0						, 0								, 
                         0								, 0						, @CurrencyID					,
						 @ExchangeRate					, @MainCurrencyID		, 0								,
						 @WarrantyMonthPeriod			, 0						, 0								,
						 NULL							, NULL					, NULL							,
						 Markup							, NULL					, NULL							,
						 NULL							, NULL					, NULL							,
						 NULL							, NULL					, NULL							,
						 @SiteID						, @StoreID				, NULL							,
						 NULL							, NULL					, NULL							, 
						 NULL							, NULL					, NULL							, 
						 NULL							, Note
		FROM            InvProducts
	 WHERE ID = @ProductID

	EXECUTE SalesQuotations_Create	NULL, @SalesQuotationID, @CompanyID, @SysUserID, @LanguageID

	IF @FLAG = 1
	BEGIN

		EXECUTE SalesQuotations_FirstApprove	NULL ,@SalesQuotationID, @CompanyID, @SysUserID, @LanguageID

	END

	SET @ReturendValue	= @SalesQuotationID

	SELECT	@ReturendValue	ID

	RETURN


END


-- SQL_STORED_PROCEDURE API_LOG_SalesReplacement_Create
create PROCEDURE [dbo].[API_LOG_GetSalesReplacement] 
	 @CompanyID		INT				, @UserID		INT				, @CustID			INT		, 
	 @StatusID		INT				, @ProductID	INT				, @ReturnReasons	INT		,
	 @LanguageID	INT	 	 
AS
BEGIN

 SELECT (SELECT top (3) 1 ID , so.Code , so.SalesReturnStatusID , CT.ID as CustomerID ,CT.DescriptionEn as CustomerDescription , 
							CT.Address  address,so.SalesReturnDate , so.NetTotalAfterTax  , so.TotalTax ,so.DiscountTotal ,
							so.NetTotalBeforeDiscount , 
					(SELECT SOT.ID ,  ProductID , p.DescriptionEn as ProductDescription	, Qty , Amount , P.SalesPrice , SOT.CurrencyID
						FROM SalesInvoiceTrans SOT
						left join InvProducts P on p.id = sot.ProductID 
					WHERE SOT.SalesOrderID = So.ID for Json Path ) Products
		FROM SalesReturns	SO
		left Join CustTable CT On CT.ID = So.CustPostingProfileID
		--where SO.SalesManID = @UserID
		--@custid
	FOR JSON PATH )

	
END


-- SQL_STORED_PROCEDURE API_LOG_SalesReturn_Create
CREATE PROCEDURE [dbo].[API_LOG_SalesReturn_Create] 
	 @CompanyID		INT				, @UserID		INT				, @CustID			INT		, 
	 @code			varchar(250)	, @Product		nvarchar(MAX)	, @ReturnReasons	INT		,
	 @StatusID		INT				, @LanguageID	INT	 	 
AS
BEGIN
	
		DECLARE @ErrorMassege				VARCHAR(200)



	IF @code <>''
	BEGIN 

			SELECT	SiT.ID	,  ProductID	, p.DescriptionEn as ProductDescription	, 
					Qty		, Amount		, P.SalesPrice							,
					SiT.CurrencyID			, custID
				FROM SalesInvoices SI
				Left Join SalesInvoiceTrans SIT on SI.ID = SIT.SalesInvoiceID
				left join InvProducts P on p.id = sIt.ProductID 
			where SI.Code = @code 

	END
	ELSE
	Begin 

		SET @ErrorMassege	= 'Error'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN

	END



	 SELECT (

			SELECT SI.Code
				FROM SalesInvoices SI
				left JOin SalesInvoiceTrans SIT on Si.ID = SIT.SalesInvoiceID
			WHERE SIT.ProductID = 8

	FOR JSON PATH )


END


-- SQL_STORED_PROCEDURE API_LOG_SendMaterial_Update
CREATE PROCEDURE [dbo].[API_LOG_SendMaterial_Update] 
	 @CompanyID				INT			, @UserID			INT		, @TransferID		INT					,
	 @LanguageID			INT	 	 
AS
BEGIN

	--Update InvTransfer
	--set TransferStatusID = 'Fetch'
	--	where ID = @TransferID 


	select (		
			select IT.ID	, Code , TransferDate , TransferStatusID , FromStoreID,
					(select P.ID , P.DescriptionEn ,  ITT.AvailableQty ,
						SentQty		, TotalQty RequiredQty
						from InvTransferTrans	ITT
						left Join	InvProducts		P	on ITT.ProductID = P.id
							where ITT.TransferID = IT.id for json Path) Product 
				from InvTransfer		IT
				left join InvStores		SO On IT.FromStoreID = SO.ID


				for json Path )

END



-- SQL_STORED_PROCEDURE API_LOG_StartRoute_Check
CREATE PROCEDURE [dbo].[API_LOG_StartRoute_Check] 
	 @CompanyID		INT			, @UserID			INT			, @Date		DAteTime	, @LanguageID			INT	 	
AS
BEGIN

	DECLARE	@RouteStartDate				Datetime				DECLARE	@RouteEndtDate				Datetime		
	DECLARE	@RouteStatusID				Varchar(250)


	SELECT @RouteStartDate = RouteStartDate , @RouteEndtDate=RouteEndDate 	, @RouteStatusID = RouteStatusID	
						FROM SalesRouteDailySchedualTrans
					WHERE SalesManID = (SELECT  ID FROM HrEmpTable WHERE UserID = '947' and DailySchedualID IN (SELECT ID  
																													FROM SalesRouteDailySchedual 
																												 WHERE  DailySchedualDate =  '2021-12-02 11:23:00.000'))


	IF(@RouteStatusID = 'Created')
	BEGIN
	
		SELECT 'Show POUP Message'
		RETURN

	END
	ELSE
	BEGIN
		

		SELECT 'Show All Visite'
		
	END

END


-- SQL_STORED_PROCEDURE API_LOG_StartRoute_Update
CREATE PROCEDURE [dbo].[API_LOG_StartRoute_Update] 
	 @CompanyID		INT			, @UserID			INT		 , @Date		DATETIME , @LanguageID			INT
AS
BEGIN

	DECLARE @salesmanID				VARCHAR(250)
	DECLARE @DailySchedualID		VARCHAR(250)

	SELECT @salesmanID = ID  
		FROM HrEmpTable 
	WHERE UserID = @UserID

	UPDATE SalesRouteDailySchedualTrans
		SET RouteStartDate	= @Date			,
			RouteStartTime	= @Date			,
			RouteStatusID	= 'Inprocess'	 
	WHERE salesmanID = @salesmanID AND DailySchedualID IN (SELECT ID  FROM SalesRouteDailySchedual WHERE CONVERT(DATE , DailySchedualDate) = CONVERT(DATE , @DATE ))


	SELECT (SELECT ID , SalesManID , DescriptionEn , convert(varchar(250),'InProcess') as RouteStatusID	, 
					GETDATE() RouteStartDate	,  GETDATE() RouteStartTime	
				FROM SalesRouteDailySchedualTrans
			WHERE salesmanID = @salesmanID
		FOR JSON PATH  , WITHOUT_ARRAY_WRAPPER )
		
END



-- SQL_STORED_PROCEDURE API_LOG_StartVisit_Update
CREATE PROCEDURE [dbo].[API_LOG_StartVisit_Update] 
	@CompanyID				INT				, @UserID			INT				, @CustID			INT				, 
	@Date					DATETIME		,  @LanguageID		INT
AS
BEGIN

	IF (@custID in ( SELECT CustId FROM SalesRouteDailySchedualTransDetails ) )
	BEGIN 

		UPDATE SalesRouteDailySchedualTransDetails
			SET CheckInTime	= @Date			
		WHERE ID = @custId
		
	END

	ELSE
	BEGIN

	--	IF (@Code in ( SELECT AuthenticationCode FROM SysAuthenticationCodes  )  )

		INSERT INTO SalesRouteDailySchedualTransDetails
           (		
				CompanyID		, DailySchedualID	, DailySchedualTransID	,
				CustID			, DescriptionEn		, DescriptionAr			, CheckInTime			,
				CheckOutTime	, VisitDuration		, MapUrl				, CreatedDate			, 
				CreatedUser		, OutOfRoute
			)
		VALUES 
			(	@CompanyID		, null				, null					,
				@custID			, null				, null					, @DATE					,	
				null			, 0					, null					, null					,
				null			, 1
			)

	END 



	 SELECT (SELECT Top(1) ID ,    CustID,
					DescriptionEn AS CustomerDescription ,convert(Time,getdate())as CheckInTime, 
					 CONVERT(BIT,1) AS OutOfRoute,  MapUrl
				FROM SalesRouteDailySchedualTransDetails
				--where CustID = @custID
		FOR JSOn  Path )


		--select AuthenticationCode from SysAuthenticationCodes where ExpiryDate < getDate() and
	
END





-- SQL_STORED_PROCEDURE API_LOG_UserInfo_Check

-- =============================================
-- Author:		<Author,Abdullah ,Name>
-- Create date: <Create Date, 14/12/2021,>
-- Description:	<Description, Cash Van,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_LOG_UserInfo_Check]
	@CompanyID			INT				, @UserID			INT		,
	@Password			VARCHAR(250)	, @LanguageID		INT		
AS
BEGIN
	DECLARE @Date						DATETIME
	DECLARE @UserStatusID				VARCHAR(20)			

	DECLARE @ErrorMessege				NVARCHAR(200)			DECLARE @UserPassword				VARCHAR(200)

	DECLARE @ReturnedMsg				VARCHAR(200)			DECLARE @UserDeviceID				INT
	DECLARE @Count						INT

	DECLARE @AdminFlag					BIT						DECLARE @AdminUser					VARCHAR(10)
	DECLARE @EmployeeStatusID			VARCHAR(50)				DECLARE @EmpID						INT
	DECLARE @DeviceAppUserSecurityCode  Varchar(250)			DECLARE	@DeviceStatusID				VARCHAR(20)
	DECLARE @MapURL						varchar(max)
	DECLARE	@RouteStartDate				Datetime				DECLARE	@RouteEndtDate				Datetime		
	DECLARE	@RouteStatus				Varchar(250)
	DECLARE	@CheckInTime				Datetime				DECLARE	@CheckOutTime				Datetime		
	DECLARE	@VisitStatus				Varchar(250)
	DECLARE @InVisit					Bit						DECLARE @NotInVisit					Bit
	DECLARE @EndVisit					Bit


	
	SET @InVisit	= 0
	SET @NotInVisit = 0
	SET @EndVisit	= 0

	SET @ReturnedMsg = ''
	SET @Date = GETDATE()

	SELECT  @UserID				= SU.ID								,
			@UserStatusID		= SU.Active							,
			@UserPassword		= TU.Password						,
			@EmployeeStatusID	= EH.EmpStatusID					,
			@EmpID				= EH.ID
		FROM SysUser SU
		INNER JOIN TrioUsers		TU ON TU.ID		= SU.ID
		INNER JOIN HrEmpTable		EH ON EH.UserID	= SU.ID
		LEFT JOIN Sys_CompanyInfo	A  ON A.ID		= SU.CompanyID
	WHERE  SU.ID = @UserID

	SELECT Top(1) @CompanyID = CompanyID	
		 From SysUserCompanies
    WHERE  UserID = @UserID

	SELECT @MapURL = MapUrl
		FROM Sys_CompanyInfo
	WHERE ID= @CompanyID

--- ######### (1) USERS  ##########
--VALIDATION(1):  CHECK IF THE User IS Exist
	IF ISNULL(@UserID,0) > 0 
	BEGIN

		IF @UserPassword <> @Password 
		BEGIN
			------ LOG IN LOGS FOR TRIAL PASSWORD
			INSERT INTO TrioUserLogs
			(	 CompanyID	, UserID		,  Status		,
				LogInTime	, TriedPassword
			)
			VALUES 
			(	@CompanyID	, @UserID		, 'LogIn'		,
				@Date		, @Password		
			)

		

			SET @ErrorMessege = 'Password is not Correct ...|'

			IF @LanguageID = 2
				SET @ErrorMessege= 'كلمة السر غير صحيحة'
			RAISERROR( @ErrorMessege, 18 , 1)
			RETURN

		END
	

-----VALIDATION(2): CHECK IF THE User IS NOT ACTIVE
		IF @UserStatusID <> 'InActive'
		BEGIN

			IF ISNULL(@EmpID,0) > 0
			BEGIN
				IF @EmployeeStatusID = 'In Active'
				BEGIN

					SET @ErrorMessege = 'Your Employee is Not Active, Please contact Your  Manager'

					IF @LanguageID = 2
					BEGIN
						SET @ErrorMessege = 'الموظف الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
					END

					RAISERROR( @ErrorMessege , 18 , 1)
					RETURN
				END
				ELSE
				BEGIN
					------ LOG IN LOGS
						INSERT INTO TrioUserLogs
						( CompanyID, UserID	,  Status	, LogInTime	  )
						VALUES
						(@CompanyID, @UserID, 'LogIn'	, @Date		  )

					--- ######### CHECK If User IS An Admin  ##########
						SET @AdminUser = CONVERT(VARCHAR(4),ISNULL(@AdminFlag,0))

					--- ######### ERROR MSG VALUE ##########
						  --ISNULL(@ReturnedMsg,'')

					--SELECT @RouteStartDate = RouteStartDate , @RouteEndtDate=RouteEndDate 		
					--	FROM SalesRouteDailySchedualTrans
					--WHERE SalesManID = (SELECT  ID FROM HrEmpTable WHERE UserID = '947' and DailySchedualID IN (SELECT ID  
					--																								FROM SalesRouteDailySchedual 
					--																							 WHERE  DailySchedualDate =  '2021-12-02 11:23:00.000'))

					--IF @RouteStartDate is null and @RouteEndtDate Is null
					--	SET @RouteStatus = 'NotStartRoute'
					--ELSE IF ( @RouteStartDate Is not Null and @RouteEndtDate Is null)
					--	SET @RouteStatus = 'StartRoute'
					--ELSE
					--	SET @RouteStatus = 'EndRoute'

					
					--SELECT @CheckInTime = DSTD.CheckInTime  , @CheckOutTime = DSTD.CheckOutTime  
					--	FROM SalesRouteDailySchedual					DS
					--	LEFT JOIN SalesRouteDailySchedualTrans			DST		ON DS.ID  = DST.DailySchedualID
					--	LEFT JOIN SalesRouteDailySchedualTransDetails	DSTD	ON DST.ID = DSTD.DailySchedualTransID 
					--WHERE SalesManID = (SELECT  ID  FROM HrEmpTable WHERE UserID = '947' and DST.DailySchedualID IN (SELECT ID  
					--																										FROM SalesRouteDailySchedual 
					--																									WHERE  DailySchedualDate =  '2021-12-02 11:23:00.000'))
					
					--IF @CheckInTime is null and @CheckOutTime Is null
					--	SET @VisitStatus = 'NotInVisit'
					--ELSE IF ( @CheckInTime Is not Null and @CheckOutTime Is null)
					--	SET @VisitStatus = 'InVisit'
					--ELSE
					--	SET @VisitStatus = 'EndVisit'



						SELECT (			
							 SELECT @CompanyID										 CompanyID							,
							 		@UserID											 UserID								,
									hr.ID											EmpID								,
									IIF(1=1,FullNameEn , FullNameAr)				FullName							,
									CONVERT(INT,6)									CustomerVisitID						,
									(select IIF( 1=1 , TP.ObjectNameEn , TP.ObjectNameAr )	as DescriptionPermissions			,
											ISNULL(TP.AllowView,0)							'SalesManPermission.AllowView'		, 
											ISNULL(TP.AllowInsert,0)						'SalesManPermission.AllowInsert'	,
											ISNULL(TP.AllowUpdate,0)						'SalesManPermission.AllowUpdate'	,
											ISNULL(TP.AllowDelete,0)						'SalesManPermission.AllowDelete'	
										from 	TrioLogisticsPermissionsGroupUsers TPU	
											 LEFT JOIN	TrioLogisticsPermissions			TP	ON TPU.GroupID	= TP.GroupID
											 LEFT JOIN	SalesRouteDailySchedualTrans		SRD	ON HR.ID		= SRD.SalesManID
											 for json path
										) SalesManePirmission ,
									--SRD.RouteStatusID								'SalesManeRoute.Status'				, 
									--SRD.RouteStartDate							'SalesManeRoute.RouteStartDate'		,
									--SRD.RouteStartTime							'SalesManeRoute.RouteStartTime'		,
									--IIF( 1=1 , CONVERT(Bit, 1) , CONVERT(Bit, 0) )'SalesManeRoute.InCustomerVisit'	,
									Image 
									FROM HrEmpTable hr
							WHERE HR.USERID = @UserID
							 for json path , without_array_wrapper )
					RETURN
				END

			END
			ELSE
			BEGIN

				SET @ErrorMessege = 'User is not Registered as a Employee,  Please Contact The Support Team'

				 IF @LanguageID = 2
					BEGIN
						SET @ErrorMessege = 'المستخدم غير مسجل كموظف ، يرجى الاتصال بفريق الدعم'
					END

				RAISERROR( @ErrorMessege , 18 , 1)
				RETURN
			END

		END
		ELSE
		BEGIN

			SET @ErrorMessege = 'Your User is Not Active, Please contact Your  Manager'

			 IF @LanguageID = 2
				BEGIN
					SET @ErrorMessege = 'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
				END

			RAISERROR( @ErrorMessege , 18 , 1)
			RETURN
		END

	END
	ELSE
	BEGIN
			INSERT INTO TrioUserLogs
			(	CompanyID	, UserID		, Status		,
				LogInTime	, IPaddress		, KillNote		
			)
			VALUES
			(	@CompanyID	, Null			, 'TrialLogIn'	,
				@Date		, NULL			, NULL		
			)

			SET @ErrorMessege = 'You are not Registered, Please Contact Your  Manager'

			 IF @LanguageID = 2
				BEGIN
					SET @ErrorMessege = 'المستخدم الخاص بك غير مسجل، يرجى مراجعة الادارة'
				END

			RAISERROR( @ErrorMessege , 18 , 1)
			RETURN

	END
END




-- SQL_STORED_PROCEDURE API_LOG_UserSignIn
-- =============================================
-- Author:		<Author,Abdullah ,Name>
-- Create date: <Create Date, 12/10/2020,>
-- Description:	<Description, Cash Van,>
-- =============================================
CREATE PROCEDURE [dbo].[API_LOG_UserSignIn]
		@UserCode	VARCHAR(250)	, @Password			VARCHAR(250)	, @LanguageID		INT		

AS
BEGIN
	DECLARE @UserID						INT						DECLARE @Date						DATETIME
	DECLARE @UserStatusID				VARCHAR(20)				DECLARE @CompanyID					INT

	DECLARE @ErrorMessege				NVARCHAR(200)			DECLARE @UserPassword				VARCHAR(200)

	DECLARE @ReturnedMsg				VARCHAR(200)			DECLARE @UserDeviceID				INT
	DECLARE @Count						INT

	DECLARE @AdminFlag					BIT						DECLARE @AdminUser					VARCHAR(10)
	DECLARE @EmployeeStatusID			VARCHAR(50)				DECLARE @EmpID						INT
	DECLARE @DeviceAppUserSecurityCode  Varchar(250)			DECLARE	@DeviceStatusID				VARCHAR(20)
	declare @MapURL						varchar(max)


	SET @ReturnedMsg = ''
	SET @Date = GETDATE()

	SELECT  @UserID				= SU.ID								,
			@UserStatusID		= SU.Active							,
			@UserPassword		= TU.Password						,
			@EmployeeStatusID	= EH.EmpStatusID					,
			@EmpID				= EH.ID
		FROM SysUser SU
		INNER JOIN TrioUsers		TU ON TU.ID		= SU.ID
		INNER JOIN HrEmpTable		EH ON EH.UserID	= SU.ID
		LEFT JOIN Sys_CompanyInfo	A  ON A.ID		= SU.CompanyID
	WHERE  SU.UserCode = @UserCode

	SELECT Top(1) @CompanyID = CompanyID	
		 From SysUserCompanies
    WHERE  UserID = @UserID

	SELECT @MapURL = MapUrl
		FROM Sys_CompanyInfo
	WHERE ID= @CompanyID

--- ######### (1) USERS  ##########
--VALIDATION(1):  CHECK IF THE User IS Exist
	IF ISNULL(@UserID,0) > 0 
	BEGIN

		IF @UserPassword <> @Password 
		BEGIN
			------ LOG IN LOGS FOR TRIAL PASSWORD
			INSERT INTO TrioUserLogs
			(	 CompanyID	, UserID		,  Status		,
				LogInTime	, TriedPassword
			)
			VALUES 
			(	@CompanyID	, @UserID		, 'LogIn'		,
				@Date		, @Password		
			)

		

			SET @ErrorMessege = 'Password is not Correct ...|'

			IF @LanguageID = 2
				SET @ErrorMessege= 'كلمة السر غير صحيحة'
			RAISERROR( @ErrorMessege, 18 , 1)
			RETURN

		END
	

-----VALIDATION(2): CHECK IF THE User IS NOT ACTIVE
		IF @UserStatusID <> 'InActive'
		BEGIN

			IF ISNULL(@EmpID,0) > 0
			BEGIN
				IF @EmployeeStatusID = 'In Active'
				BEGIN

					SET @ErrorMessege = 'Your Employee is Not Active, Please contact Your  Manager'

					IF @LanguageID = 2
					BEGIN
						SET @ErrorMessege = 'الموظف الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
					END

					RAISERROR( @ErrorMessege , 18 , 1)
					RETURN
				END
				ELSE
				BEGIN
					------ LOG IN LOGS
						INSERT INTO TrioUserLogs
						( CompanyID, UserID	,  Status	, LogInTime	  )
						VALUES
						(@CompanyID, @UserID, 'LogIn'	, @Date		  )

					--- ######### CHECK If User IS An Admin  ##########
						SET @AdminUser = CONVERT(VARCHAR(4),ISNULL(@AdminFlag,0))

					--- ######### ERROR MSG VALUE ##########
						  --ISNULL(@ReturnedMsg,'')

			SELECT (
							 SELECT @CompanyID										 CompanyID							,
							 		@UserID											 UserID								,
									hr.ID											EmpID								,
									IIF(1=1,FullNameEn , FullNameAr)				FullName							,
									CONVERT(iNT,1)									InCustomerVisit						,
									(select IIF( 1=1 , TP.ObjectNameEn , TP.ObjectNameAr )	as DescriptionPermissions			,
											ISNULL(TP.AllowView,0)							'SalesManPermission.AllowView'		, 
											ISNULL(TP.AllowInsert,0)						'SalesManPermission.AllowInsert'	,
											ISNULL(TP.AllowUpdate,0)						'SalesManPermission.AllowUpdate'	,
											ISNULL(TP.AllowDelete,0)						'SalesManPermission.AllowDelete'	
										from 	TrioLogisticsPermissionsGroupUsers TPU	
											 LEFT JOIN	TrioLogisticsPermissions			TP	ON TPU.GroupID	= TP.GroupID
											 LEFT JOIN	SalesRouteDailySchedualTrans		SRD	ON HR.ID		= SRD.SalesManID
											 for json path
										) SalesManPermission ,
									--SRD.RouteStatusID								'SalesManeRoute.Status'				, 
									--SRD.RouteStartDate							'SalesManeRoute.RouteStartDate'		,
									--SRD.RouteStartTime							'SalesManeRoute.RouteStartTime'		,
									--IIF( 1=1 , CONVERT(Bit, 1) , CONVERT(Bit, 0) )'SalesManeRoute.InCustomerVisit'	,
									Image 
									FROM HrEmpTable hr
							WHERE HR.USERID = @UserID
							 for json path , without_array_wrapper )
					RETURN
				END

			END
			ELSE
			BEGIN

				SET @ErrorMessege = 'User is not Registered as a Employee,  Please Contact The Support Team'

				 IF @LanguageID = 2
					BEGIN
						SET @ErrorMessege = 'المستخدم غير مسجل كموظف ، يرجى الاتصال بفريق الدعم'
					END

				RAISERROR( @ErrorMessege , 18 , 1)
				RETURN
			END

		END
		ELSE
		BEGIN

			SET @ErrorMessege = 'Your User is Not Active, Please contact Your  Manager'

			 IF @LanguageID = 2
				BEGIN
					SET @ErrorMessege = 'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
				END

			RAISERROR( @ErrorMessege , 18 , 1)
			RETURN
		END

	END
	ELSE
	BEGIN
			INSERT INTO TrioUserLogs
			(	CompanyID	, UserID		, Status		,
				LogInTime	, IPaddress		, KillNote		
			)
			VALUES
			(	@CompanyID	, Null			, 'TrialLogIn'	,
				@Date		, NULL			, @UserCode		
			)

			SET @ErrorMessege = 'You are not Registered, Please Contact Your  Manager'

			 IF @LanguageID = 2
				BEGIN
					SET @ErrorMessege = 'المستخدم الخاص بك غير مسجل، يرجى مراجعة الادارة'
				END

			RAISERROR( @ErrorMessege , 18 , 1)
			RETURN


	END
END



-- SQL_STORED_PROCEDURE API_P_GetMyOrderInfo
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_P_GetMyOrderInfo]		
@CompanyID INT, @UserID		INT , @LanguageID	INT , @OrderID	INT 
AS
BEGIN
	DECLARE @CountPromotions				INT
	DECLARE @LoyaltyPointsPromotionNote		VARCHAR(50)
	DECLARE @LoyaltyPoints					DECIMAL(18,0)
	DECLARE @RetailSalesInvoiceID			INT

	SELECT @RetailSalesInvoiceID = ID
		FROM RetailSalesInvoices 
	WHERE SalesInvoiceStatusID	= 'Created'
	AND CustID					= (SELECT ReferenceID
										FROM GenUsers
									WHERE ID					= @UserID
									  AND UserReferenceTypeID	= 'Customers')
	AND CreatedSource			= 'TrioPlaza'
	AND CompanyID				= @CompanyID


	------------ INSERT PROMOTIONS --------------
	EXECUTE [dbo].[RetailInvoice_InsertPromotions] 	NULL , @RetailSalesInvoiceID , @CompanyID , @UserID , @LanguageID 

	------------ CHECK THE POINTS FROM PROMOTIONS --------------
	SELECT @CountPromotions = ISNULL(COUNT(ID), 0)
		FROM RetailSalesInvoicePromotions
	WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
	
	IF @CountPromotions > 0
	BEGIN
		SELECT @LoyaltyPoints = ISNULL(SUM(TotalLoyaltyPoints) ,0)
			FROM RetailSalesInvoicePromotions 
		WHERE RetailSalesInvoiceID = @RetailSalesInvoiceID
	 
		SET @LoyaltyPointsPromotionNote = 'You Get '+ CONVERT(VARCHAR(20) , @LoyaltyPoints ) + ' Points'
		

	END

	------------ GET THE ORDER INFO --------------
	SELECT NetTotalBeforeDiscount As TotalAmount , DiscountTotal , NetTotalAfterDiscount , TotalTax , NetTotalAfterTax ,
	ISNULL(@LoyaltyPointsPromotionNote , '' ) AS LoyaltyPointsNote
	INTO #RetailSalesInvoices
	FROM RetailSalesInvoices 
	WHERE ID = @RetailSalesInvoiceID 

	SELECT * FROM #RetailSalesInvoices

	DROP TABLE #RetailSalesInvoices
END



-- SQL_STORED_PROCEDURE API_POS_CashBook_CashierCustody



-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,4-5-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_POS_CashBook_CashierCustody] 
	@CompanyID INT	, @UserID		INT	, @POSID		INT		, 
	@CashBookID	INT	, @LanguageID	INT
AS
BEGIN

	DECLARE @ErrorMassege 						VARCHAR(250)

	UPDATE	CashBooks
		SET CashBookStatusID	= 'Verified',
			ClosedBy			= @UserID	,
			CloseDateTime		= GetDate()		
	WHERE ID= @CashBookID
	  AND CompanyID = @CompanyID

	EXECUTE CashBooks_FirstApproval	NULL , @CashBookID , @CompanyID  , @UserID  , @LanguageID 

	EXECUTE CashBooks_FinalApproval	NULL , @CashBookID , @CompanyID  , @UserID  , @LanguageID 

	SELECT (
		SELECT 'Done'  Done
		FOR JSON PATH ,WITHOUT_ARRAY_WRAPPER)

END


-- SQL_STORED_PROCEDURE API_POS_CashBook_Create
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,28-4-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_POS_CashBook_Create] 
	@CompanyID		INT	, @UserID INT	, @POSID INT	, @CloseDateTime DATETIME,
	@LanguageID		INT
AS
BEGIN
	DECLARE @CashBookID						INT						
	DECLARE @CashBookStatusID				VARCHAR(50)				DECLARE @CashierID						INT
	DECLARE @SiteID							INT						DECLARE @StoreID						INT
	DECLARE @OpeningAmount					DECIMAL(18,6)			DECLARE @ClosingAmount					DECIMAL(18,6)
	DECLARE @TotalCash						DECIMAL(18,6)			DECLARE @TotalPayment					DECIMAL(18,6)
	DECLARE @VoucherDate					DATE					DECLARE @TransactionAmount				DECIMAL(18,6)
	DECLARE @TotalInvoicesCash				DECIMAL(18,6)			DECLARE @TotalInvoicesCard				DECIMAL(18,6)
	DECLARE @TotalInvoicesLoyalty			DECIMAL(18,6)			DECLARE @TotalInvoicesCoupon			DECIMAL(18,6)
	DECLARE @ErrorMassege 					VARCHAR(250)			DECLARE @Date							DateTime

	SELECT	@CashierID		= CashierID	,
			@SiteID			= SiteID	,
			@StoreID		= StoreID	
		FROM SalesDivisionPOS
	WHERE ID		= @POSID
	  AND CompanyID = @CompanyID
		
	INSERT INTO CashBooks
		(	CompanyID			, Code				, CashBookStatusID		, CashierID					,
			UserID				, POSID				, OpenDateTime			, OpenedBy					, 
			CloseDateTime		, ClosingNote		, ClosedBy				, OpeningAmount				,
			TotalCash			, TotalPayment		, ClosingAmount			, NonPostedRetailTransaction,
			SiteID				, StoreID
		)
	VALUES
		(	@CompanyID			, '****'			,'Created'				, @CashierID				,
			@UserID				, @POSID			, GETDATE()				, @UserID					,
			@CloseDateTime		, NULL				, NULL					, NULL						,
			NULL				, NULL				, NULL					, 1							,
			@SiteID				, @StoreID
		)

	SET @CashBookID = SCOPE_IDENTITY()

	EXECUTE CashBook_Create NULL , @CashBookID  , @CompanyID  , @UserID  , @LanguageID 

	UPDATE RetailSalesInvoices 
		SET CashBookID =  NULL
	WHERE CashBookID = @CashBookID
	  AND  CashierID	 = @CashierID
	  AND  SalesInvoiceStatusID <> 'Created'
	  AND CompanyID = @CompanyID
		
	UPDATE RS
		SET CashBookID	= @CashBookID
	FROM RetailSalesInvoices RS
			INNER JOIN RetailPayments RP ON RS.ID = RP.RetailSalesInvoiceID
	WHERE Rp.ReceiptMethodTypeID			= 'Cash'
	  AND CONVERT(DATE,SalesInvoiceDate)	<= CONVERT(DATE,@CloseDateTime)
	  AND RP.CashBookID						IS NULL 
	  AND RS.SalesInvoiceStatusID			IN ('Printed','Delivered','UnderDelivery')
	  AND RS.CashierID						= @CashierID
	  AND RS.CompanyID						= @CompanyID

	DECLARE RetailReturnInvoiceTrans CURSOR FOR  
	SELECT SUM(RT.NetTotalAfterTax+ RS.NetTotalAfterTax) , ReturnDate 
		FROM RetailReturnInvoiceTrans RT
			INNER JOIN RetailReturnInvoice  R	ON R.ID		= RT.RetailReturnInvoiceID	
			LEFT JOIN RetailSalesInvoices	RS	ON RS.ID	= Rt.RetailSalesInvoiceID
			--INNER JOIN RetailPayments		RP	ON RS.ID	= RP.RetailSalesInvoiceID
			WHERE R.CashBookID								= @CashBookID 
				AND R.ReturnInvoiceStatusID					= 'Returned'
				AND RS.SalesInvoiceStatusID					IN ('Printed','Delivered','UnderDelivery')
				AND RS.CompanyID							= @CompanyID
		GROUP BY ReturnDate 
		
	OPEN RetailReturnInvoiceTrans   
	FETCH NEXT FROM RetailReturnInvoiceTrans INTO @TransactionAmount , @VoucherDate 
											
	WHILE @@FETCH_STATUS = 0   
	BEGIN 

		IF ISNULL(@TransactionAmount , 0) <> 0
		BEGIN
			
			INSERT INTO CashBookTrans
				(	CompanyID					, CashierID				, CashBookID		, TransactionType		, 
					DescriptionEn				, PaymentType			, SystemAmount		, 
					ActualAmount				, DifferenceAmount		, VoucherDate
				)
			VALUES
				(	@CompanyID					, @CashierID			, @CashBookID		, 'Retail Invoice '	,
					'Retail Invoice '			, NULL					, @TransactionAmount, 
					@TransactionAmount			, 0						, @VoucherDate	
				)
		END

	FETCH NEXT FROM RetailReturnInvoiceTrans INTO @TransactionAmount , @VoucherDate 
	END   
	CLOSE RetailReturnInvoiceTrans   
	DEALLOCATE RetailReturnInvoiceTrans 
	
	UPDATE CashBooks
		SET ClosingAmount		= @ClosingAmount,
			OpeningAmount		= @OpeningAmount			
	WHERE ID		= @CashBookID
	  AND CompanyID	= @CompanyID

	--TOTAL Cash--
	SELECT	@TotalInvoicesCash		= SUM(RP.Amount)					
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
	WHERE RP.ReceiptMethodTypeID	= 'Cash'
	  AND RSI.CashBookID			=  @CashBookID
	  AND RSI.CompanyID				= @CompanyID
	 
	--TOTAL Card--
	SELECT	@TotalInvoicesCard = SUM(RP.Amount)					
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
	WHERE RP.ReceiptMethodTypeID	= 'Card'
	  AND RSI.CashBookID			=  @CashBookID
	  AND RSI.CompanyID				= @CompanyID

	--TOTAL Loyalty--
	SELECT	@TotalInvoicesLoyalty		= SUM(RP.Amount)					
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
	WHERE RP.ReceiptMethodTypeID	= 'Loyalty Card'
	  AND RSI.CashBookID			=  @CashBookID
	  AND RSI.CompanyID				= @CompanyID

	--TOTAL Coupon--
	SELECT	@TotalInvoicesCoupon		= SUM(RP.Amount)					
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
	WHERE RP.ReceiptMethodTypeID	= 'Coupon'
	  AND RSI.CashBookID			=  @CashBookID
	  AND RSI.CompanyID				= @CompanyID

	EXECUTE CashBooks_Verify NULL , @CashBookID , @CompanyID  , @UserID  , @LanguageID 

	SELECT (	SELECT	CB.ID																	, CB.Code															,
						CashBookStatusID														, CB.CashierID														,
						CB.UserID																, CB.SiteID															,
						CB.StoreID																, CB.POSID															,
						OpenDateTime															, OpeningNote														,
						OpenedBy																, CloseDateTime														,
						ClosedBy																, ISNULL(TotalCash,0.0)	TotalCash									,
						TotalPayment															, ClosingAmount														,
						OpeningAmount															, RUPOS.CashierDescriptionEn	 CashierDescription					,
						IIF(@LanguageID = 1 ,RUPOS.POSDescriptionEn	,	RUPOS.POSDescriptionAR )	POSDescription													,
						IIF(@LanguageID = 1 , HET.FullNameEn		,	HET.FullNameAr)				FullName														,
						HET.FullNameAr															, ISNULL(COUNT(RSI.ID),0)		Invoices							,
						ISNULL(SUM(RSI.NetTotalAfterTax)	,0)		NetTotalAfterTax			, ISNULL(SUM(RSI.DiscountTotal),0)	TotalDiscount					,
						ISNULL(SUM(RSI.TotalTax),0)	TotalTax									, ISNULL(SUM(RSI.NetTotalBeforeDiscount),0)	NetTotalBeforeDiscount	,
						ISNULL(@TotalInvoicesCash,0)		TotalInvoicesCash					, ISNULL(@TotalInvoicesCard,0)	TotalInvoicesCard	, 
						ISNULL(@TotalInvoicesLoyalty,0)		TotalInvoicesLoyalty				, ISNULL(@TotalInvoicesCoupon,0)		TotalInvoicesCoupon
					FROM CashBooks CB
					LEFT JOIN RetailSalesInvoices RSI  ON RSI.CashBookID = CB.ID  
					LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
					LEFT JOIN RetailUserPOS_View RUPOS ON RUPOS.PosID = CB.POSID AND RUPOS.UserID = CB.UserID
					LEFT JOIN HrEmpTable HET ON  CB.UserID = HET.UserID
					WHERE CB.ID = @CashBookID 
					  AND CB.CompanyID = @CompanyID
					GROUP BY	 CB.ID					, CB.Code							, CashBookStatusID			,
							CB.CashierID			, CB.UserID							, CB.SiteID					,
							CB.StoreID				, CB.POSID							, OpenDateTime				, 
							OpeningNote				, OpenedBy							, CloseDateTime				,
							ClosedBy				, TotalCash							, TotalPayment				, 
							ClosingAmount			, OpeningAmount						, RUPOS.POSDescriptionEn	,
							RUPOS.POSDescriptionAR	, RUPOS.CashierDescriptionEn		, HET.FullNameEn			,
							HET.FullNameAr			
				FOR JSON PATH,INCLUDE_NULL_VALUES, WiTHOUT_ARRAY_WRAPPER	)

	RETURN 

END


-- SQL_STORED_PROCEDURE API_POS_CashBook_Trans



-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,4-5-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_POS_CashBook_Trans] 
	@CompanyID	INT	, @UserID		INT	, @POSID			INT				, 
	@CashBookID	INT	, @CashierID	INT	, @CashierPassword	VARCHAR(250)	,
	@LanguageID	INT
AS
BEGIN

	DECLARE @CashierPass						VARCHAR(250)
	DECLARE @CashierUserID						INT	
	DECLARE @ErrorMassege 						VARCHAR(250)
	
	SELECT      @CashierPass =  CashierPassword ,
				@CashierUserID = UserID
	FROM            Cashiers
	WHERE        (ID = @CashierID)
	  AND CompanyID = @CompanyID

	--Check CashierPasswoed

	IF ISNULL(@CashierPass,'') <> @CashierPassword
	BEGIN
	
		SET @ErrorMassege	= 'Password is not Correct ...'

		IF @LanguageID = 2  
			SET @ErrorMassege	= '...كلمة المرور غير صحيحة'
		
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END	

	EXECUTE CashBooks_FirstApproval	NULL , @CashBookID , @CompanyID  , @UserID  , @LanguageID 

	EXECUTE CashBooks_FinalApproval	NULL , @CashBookID , @CompanyID  , @UserID  , @LanguageID 

	UPDATE	CashBooks
		SET	ClosedBy		= @CashierUserID	,
			CloseDateTime	= GetDate()		
	WHERE ID= @CashBookID
	  AND CompanyID = @CompanyID

	SELECT @CashBookID
	RETURN
		
END




-- SQL_STORED_PROCEDURE API_POS_CashBook_Verify
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,29-4-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_POS_CashBook_Verify] 
	@CompanyID		INT	, @UserID	INT , @POSID	INT , @CashBookID	 INT ,
	@LanguageID		INT
AS
BEGIN
	DECLARE	@CashBookStatusID		VARCHAR(250)
	DECLARE @ErrorMassege 			VARCHAR(250)

	UPDATE CashBooks
		SET CashBookStatusID	= 'Verified'	
	WHERE ID = @CashBookID
	  AND CompanyID = @CompanyID

	SELECT @CashBookID
	RETURN 

END





-- SQL_STORED_PROCEDURE API_POS_CashTransfer_Create
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,29-4-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_POS_CashTransfer_Create] 
	@CompanyID		INT	, @UserID		INT				, @POSID		INT				,
	@ToCashierID	INT , @Password		NVARCHAR(250)	, @CashAmount	Decimal(18,6)	,
	@LanguageID		INT
AS
BEGIN
	
	DECLARE @CashierID				INT
	DECLARE @CashTransferID			INT
	DECLARE @CashierPassword		NVARCHAR(250)
	DECLARE @ErrorMessage 			NVARCHAR(250)

	SELECT	@CashierID		= CashierID	
		FROM SalesDivisionPOS
	WHERE ID = @POSID
	  AND CompanyID = @CompanyID

	SELECT @CashierPassword =Cashiers.CashierPassword
		FROM Cashiers
	WHERE ID = @ToCashierID
	  AND CompanyID = @CompanyID

	IF ISNULL(@CashierPassword,'') <> @Password
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Password is not Correct...'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'كلمة المرور غير صحيحة ...'
		RAISERROR (@ErrorMessage,18,1)
		RETURN
	END

	IF ISNULL(@CashierID,0)=0
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Cashier not available'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'أمين الصندوق غير متوفر'
		RAISERROR (@ErrorMessage,18,1)
		RETURN
	END

			INSERT INTO CashTransfer
				(
				 CompanyID				, Code						, TransferDate			, FromCashierID		,
				 FromCashierCashBalance	, FromCashierChequeBalance	, FromCashierCashBookID	, ToCashierID		,
				 ToCashierCashBalance	, ToCashierChequeBalance	, ToCashierCashBookID	, TransferStatusID	, 
				 CashAmount				, ChequeAmount				, MainCurrencyID		, LedgerVoucherID	,
				 CreatedDate			, CreatedUser				, PostedDate			, PostedUser		,
				 Note
				)
			VALUES   
				(
				 @CompanyID				, '****'					, GETDATE()				, @CashierID		,
				 NULL					, NULL						, NULL					, @ToCashierID		,
				 NULL					, NULL						, NULL					, 'Created'			,
				 @CashAmount			, NULL						, NULL					, NULL				,
				 GETDATE()				, @UserID					, NULL					, NULL				,
				 NULL
				)

			SET @CashTransferID = SCOPE_IDENTITY()

			EXECUTE CashTransfer_Create			NULL	, @CashTransferID	, @CompanyID	, @UserID	 ,@LanguageID


			EXECUTE CashTransfer_FirstApprove	NULL	, @CashTransferID	, @CompanyID	, @UserID	 ,@LanguageID


			Update CashTransferCash 
				SET Selected = 1
			WHERE CashTransferID = @CashTransferID
			  AND CompanyID = @CompanyID

			EXECUTE CashTransfer_FinalApprove	NULL	, @CashTransferID	, @CompanyID	, @UserID	 ,@LanguageID


	SELECT @CashTransferID
	RETURN
END





-- SQL_STORED_PROCEDURE API_POS_Customer_Edit
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,6-6-2021,>
-- Description:	<CashVan Add New Customer Api,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_POS_Customer_Edit]		
		@CompanyID			INT				, @UserID			INT				,
		@CustomerName		NVARCHAR(255)	, @Code				VARCHAR(250)	,
		@Mobile				VARCHAR(255)	, @Email			VARCHAR(255)	,
		@Address			NVARCHAR(250)	, @Map				VARCHAR(255)	,
		@LanguageID			INT				
													
AS
BEGIN
	
	DECLARE @CutID								INT
	DECLARE @CustMainID							INT
	DECLARE @ReturendValue						INT	
	DECLARE	@ErrorMessage						VARCHAR(250)

	IF @Code  IS NULL
	BEGIN
	
		INSERT INTO CustTable
			(	CompanyID		, DescriptionEn		, DescriptionAr		, Code				,
				Mobile			, Email				, MapUrl			, Address			,
				CreatedUser		, CreatedDate		, AccountStatusID	)

		 VALUES
			(	@CompanyID		, @CustomerName		, @CustomerName		, '****'			,
				@Mobile			, @Email			, @Map 				, @Address			,
				@UserID			, GETDATE()			, 'Created'			)
				
		SET @CustMainID = SCOPE_IDENTITY()		

		EXECUTE CustTable_Create		NULL		, @CustMainID		, @CompanyID		, 1		, @LanguageID

		EXECUTE CustTable_FinalApprove	NULL		, @CustMainID		, @CompanyID		, 1		, @LanguageID

		SELECT	@Code	= Code , 
				@CutID	= ID
			FROM CustTable
		WHERE ID		= @CustMainID

	END
	ELSE
	BEGIN

		UPDATE CustTable
			SET DescriptionAr	= @CustomerName	,
				Mobile			= @Mobile		,
				Email			= @Email		,
				MapUrl			= @Map			,
				Address			= @Address
		WHERE Code = @Code


	END

		SELECT (	SELECT ID, Code, IIF(@LanguageID = 1 , DescriptionEn , DescriptionAr) AS Description ,Tel , Mobile , Email , Address,MapUrl 
								FROM CustTable 
					WHERE Code = @Code

					FOR JSON PATH , WITHOUT_ARRAY_WRAPPER)
			RETURN

END


-- SQL_STORED_PROCEDURE API_POS_GetCashBook
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,23-9-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_POS_GetCashBook] 
	@CompanyID		INT	, @UserID INT	, @LanguageID		INT
AS
BEGIN
	DECLARE @CashBookID						INT												
	DECLARE @TotalInvoicesCash				DECIMAL(18,6)			DECLARE @TotalInvoicesCard				DECIMAL(18,6)
	DECLARE @TotalInvoicesLoyalty			DECIMAL(18,6)			DECLARE @TotalInvoicesCoupon			DECIMAL(18,6)		
	DECLARE @ErrorMassege 					NVARCHAR(250)			
		
	SELECT TOP(1) @CashBookID = ID   
		FROM	CashBooks
	WHERE	CompanyID			= @CompanyID 
		AND CashBookStatusID	= 'Verified'
		AND UserID				= @UserID
	Order by OpenDateTime DESC

	--TOTAL Cash--
	SELECT	@TotalInvoicesCash		= SUM(RP.Amount)					
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
	WHERE RP.ReceiptMethodTypeID	= 'Cash'
	  AND RSI.CashBookID			= @CashBookID
	  AND RSI.CompanyID				= @CompanyID
	 
	--TOTAL Card--
	SELECT	@TotalInvoicesCard		= SUM(RP.Amount)					
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
	WHERE RP.ReceiptMethodTypeID	= 'Card'
	  AND RSI.CashBookID			= @CashBookID
	  AND RSI.CompanyID				= @CompanyID

	--TOTAL Loyalty--
	SELECT	@TotalInvoicesLoyalty		= SUM(RP.Amount)					
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
	WHERE RP.ReceiptMethodTypeID	= 'Loyalty Card'
	  AND RSI.CashBookID			=  @CashBookID
	  AND RSI.CompanyID				= @CompanyID

	--TOTAL Coupon--
	SELECT	@TotalInvoicesCoupon		= SUM(RP.Amount)					
		FROM RetailSalesInvoices RSI
		LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
	WHERE RP.ReceiptMethodTypeID	= 'Coupon'
	  AND RSI.CashBookID			=  @CashBookID
	  AND RSI.CompanyID				= @CompanyID

	IF ISNULL(@CashBookID,0) <> 0
	BEGIN	
		EXECUTE CashBooks_Verify NULL , @CashBookID , @CompanyID  , @UserID  , @LanguageID 
	END

	SELECT(
		SELECT	CB.ID					, CB.Code									, CashBookStatusID														,
				CB.CashierID			, CB.UserID									, CB.SiteID																,
				CB.StoreID				, CB.POSID									, OpenDateTime															, 
				OpeningNote				, OpenedBy									, CloseDateTime															,
				ClosedBy				, ISNULL(TotalCash,0.0)		TotalCash		, TotalPayment															, 
				ClosingAmount			, OpeningAmount								, RUPOS.CashierDescriptionEn	 CashierDescription						,
				IIF(@LanguageID = 1 ,RUPOS.POSDescriptionEn, RUPOS.POSDescriptionAR )	POSDescription				,
				IIF(@LanguageID = 1 , HET.FullNameEn	,	HET.FullNameAr)				FullName					,
				ISNULL(COUNT(RSI.ID),0)													Invoices					,
				ISNULL(SUM(RSI.NetTotalAfterTax)	,0)									NetTotalAfterTax			,
				ISNULL(SUM(RSI.DiscountTotal),0)										TotalDiscount				,
				ISNULL(SUM(RSI.TotalTax),0)												TotalTax					,
				ISNULL(SUM(RSI.NetTotalBeforeDiscount),0)								NetTotalBeforeDiscount		,
				ISNULL(@TotalInvoicesCash,0)											TotalInvoicesCash			,
				ISNULL(@TotalInvoicesCard,0)											TotalInvoicesCard			,
				ISNULL(@TotalInvoicesLoyalty,0)											TotalInvoicesLoyalty		,
				ISNULL(@TotalInvoicesCoupon,0)											TotalInvoicesCoupon
			FROM CashBooks CB
			LEFT JOIN RetailSalesInvoices RSI  ON RSI.CashBookID = CB.ID  
			LEFT JOIN RetailPayments RP ON RP.RetailSalesInvoiceID = RSI.ID
			LEFT JOIN RetailUserPOS_View RUPOS ON RUPOS.PosID = CB.POSID AND RUPOS.UserID = CB.UserID
			LEFT JOIN HrEmpTable HET ON  CB.UserID = HET.UserID
		 WHERE CB.ID		= @CashBookID  
		   AND CB.CompanyID	= @CompanyID
			GROUP BY	CB.ID					, CB.Code						, CashBookStatusID		 	,
						CB.CashierID			, CB.UserID						, CB.SiteID					,
						CB.StoreID				, CB.POSID						, OpenDateTime				, 
						OpeningNote				, OpenedBy						, CloseDateTime				,
						ClosedBy				, TotalCash						, TotalPayment				, 
						ClosingAmount			, OpeningAmount					, RUPOS.POSDescriptionEn	,
						RUPOS.POSDescriptionAR	, RUPOS.CashierDescriptionEn	, HET.FullNameEn			,
						HET.FullNameAr		
						FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

	RETURN 
END




-- SQL_STORED_PROCEDURE API_POS_GetCoupon

-- =============================================
-- Author:		<Author,,Ali Samih>
-- Create date: <Create Date,4/19/2021 ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_GetCoupon]	
	@CompanyID		INT	, @UserID		INT	, @BarCode	VARCHAR(250),
	@POSID			INT	, @LanguageID	INT
AS
BEGIN
	DECLARE @CouponID							INT
	DECLARE	@CouponStatus						VARCHAR(200)
	DECLARE @ChargeAmount						DECIMAL(18, 6)
	DECLARE @UsedAmount							DECIMAL(18, 6)
	DECLARE @RemainingAmount					DECIMAL(18, 6)
	DECLARE @ExchangeRate						DECIMAL(18, 6)
	DECLARE @ExpiryDate							DATETIME
	DECLARE @Date								DATETIME
	DECLARE @SiteID								INT
	DECLARE @StoreID							INt
	DECLARE	@CurrencyID							VARCHAR(4)	
	DECLARE @ErrorMassege						VARCHAR(200)

	SELECT  @CouponID				= ID			,
			@CouponStatus			= CouponStatusID		,
			@ChargeAmount			= ChargeAmount			,	             
			@UsedAmount				= UsedAmount			,	             
			@RemainingAmount		= RemainingAmount		,	
			@ExchangeRate			= ExchangeRate			,
			@ExpiryDate				= ExpiryDate			             
		FROM SalesCoupons
	WHERE Barcode	= @BarCode
	  AND CompanyID = @CompanyID

	SET @CurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

	SET @Date=GETDATE()
	IF ISNULL(@CouponID,0) =	0
	BEGIN

		SET @ErrorMassege = 'Coupon Does not  Exist'
		IF @LanguageID = 2
			SET @ErrorMassege = 'القسيمة غير موجودة' 
		
		RAISERROR(@ErrorMassege , 18 , 1 )
		RETURN
	END

--#### COUPON VALIDATION  ###### 
--1) COUPON  EXPIRY DATE
	IF CONVERT(DATE,@ExpiryDate) <= CONVERT(DATE,@Date)
	BEGIN

		SET @ErrorMassege = 'This Coupon is Expired'
		IF @LanguageID = 2
			SET @ErrorMassege = 'هذه القسيمة منتهية الصلاحية' 
		
		RAISERROR(@ErrorMassege , 18 , 1 )
		RETURN
	END

--2) COUPON STATUS
	IF @CouponStatus <> 'Sold'
	BEGIN

		SET @ErrorMassege = 'This Coupon is not Sold'
		IF @LanguageID = 2
			SET @ErrorMassege = 'هذه القسيمة غير مباعة' 
		
		RAISERROR(@ErrorMassege , 18 , 1 )
		RETURN
	END

--3) Coupon Remaining 
	IF @UsedAmount = @ChargeAmount AND @ChargeAmount > 0
	BEGIN

		SET @ErrorMassege = 'Coupon Remaining Amount is Zero'
		IF @LanguageID = 2
			SET @ErrorMassege = 'المبلغ المتبقي للقسيمة هو صفر' 
		
		RAISERROR(@ErrorMassege , 18 , 1 )
		RETURN
	END
	
	SELECT (
			SELECT	@CouponID		CouponID	, @CouponStatus		CouponStatusID	, @ChargeAmount		ChargeAmount	,
					@UsedAmount		UsedAmount	, @RemainingAmount	RemainingAmount	, @ExchangeRate		ExchangeRate	,
					@ExpiryDate		ExpiryDate	
			FOR JSON PATH, WITHOUT_ARRAY_WRAPPER,INCLUDE_NULL_VALUES)
	RETURN

END		  	
		  



-- SQL_STORED_PROCEDURE API_POS_GetInvoiceLookUps

CREATE PROCEDURE[dbo].[API_POS_GetInvoiceLookUps] 
	 @CompanyID	 INT , @UserID INT ,  @LanguageID  INT	

AS
BEGIN
	
	SELECT ID AS ID , IIF(@LanguageID=1,DescriptionEn, DescriptionAr) AS Description 	, 'OrderTypes' AS Type
		FROM RetailSalesInvoiceOrderTypes
	WHERE CompanyID = @CompanyID

	UNION

	SELECT CONVERT(VARCHAR(50),ID) ID , IIF(@LanguageID=1,DescriptionEn, DescriptionAr) Description 	, 'OrderReferences' as Type
		FROM RetailSalesInvoiceOrderReferences
	WHERE CompanyID = @CompanyID

	RETURN

END


-- SQL_STORED_PROCEDURE API_POS_GetLoyaltyCard

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,4/18/2021 ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_GetLoyaltyCard]	
	@CompanyID		INT , @UserID		INT	, @CustID	INT ,
	@POSID			INT ,@LanguageID	INT
AS
BEGIN
	DECLARE @RemainingPoints					DECIMAL(18, 6)
	DECLARE @UsedPoints							DECIMAL(18, 6)
	DECLARE @TotalPoints						DECIMAL(18, 6)
	DECLARE @LoyaltyCardID						INT 
	DECLARE @CardCode							VARCHAR(250)
	DECLARE @CardStatusID						VARCHAR(250)
	DECLARE @ExpiryDate							DATETIME
	DECLARE @Date								DATETIME
	DECLARE	@CurrencyID							VARCHAR(4)	
	DECLARE @LoyaltyPointsPerCurrency			DECIMAL(18, 6)
	DECLARE @ErrorMassege						VARCHAR(250)


	SET @CurrencyID  = DBO.Currency_GetMainCurrency(@CompanyID)

	SET @Date = GETDATE()

	
		SELECT	@LoyaltyCardID = ID				, @RemainingPoints = RemainingPoints	, @CardCode = CardCode			,
				@TotalPoints = TotalPoints		, @UsedPoints = UsedPoints			, @CardStatusID = CardStatusID	,
				@ExpiryDate =ExpiryDate
			FROM	SalesLoyaltyCards  
		WHERE	 CustID = @CustID 
		  AND CompanyID = @CompanyID
	

	SELECT @LoyaltyPointsPerCurrency = LoyaltyPointsPerCurrency 
		FROM RetailParameter
	WHERE ID = 1
	  AND CompanyID = @CompanyID

	IF @RemainingPoints = 0 AND @UsedPoints = 0
		SET @RemainingPoints = @TotalPoints
---##### Check Status ##########

	IF @CardStatusID <> 'Active' 
	BEGIN
		SET @ErrorMassege = 'The Loyalty Card is not Active '
		IF @LanguageID = 2
			SET @ErrorMassege =  'بطاقة الولاء غير نشطة'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END

-----##### Check ExpiryDate ##########
--	IF  CAST(@ExpiryDate AS DATE )  <= CAST(GETDATE() AS DATE ) 
--	BEGIN
--		SET @ErrorMassege = 'The Loyalty Card is Expired '

--		IF @LanguageID = 2
--			SET @ErrorMassege =  'بطاقة الولاء منتهية الصلاحية'

--		RAISERROR(@ErrorMassege , 18 , 1)
--		RETURN
--	END
		
---##### Points Amount ##########

	SELECT @LoyaltyPointsPerCurrency = LoyaltyPointsPerCurrency
		FROM RetailParameter
	WHERE ID = 1
	  AND CompanyID = @CompanyID

	IF ISNULL(@LoyaltyPointsPerCurrency,0) = 0 
	BEGIN
		SET @ErrorMassege = 'Please Contact Support Team to Solve the Problem of defining the Amount per Points '

		IF @LanguageID = 2
			SET @ErrorMassege =  'يرجى الاتصال بفريق الدعم لحل مشكلة تحديد المبلغ لكل نقطة'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END

	ELSE
	BEGIN

		SELECT(
			SELECT	@LoyaltyCardID	ID			, @CardCode			CardCode			, @TotalPoints				TotalPoints						,
					@UsedPoints		UsedPoints	, @RemainingPoints	RemainingPoints		, @LoyaltyPointsPerCurrency LoyaltyPointsPerCurrency
			FOR JSON PATH ,WITHOUT_ARRAY_WRAPPER)
		RETURN
	END
	

END



-- SQL_STORED_PROCEDURE API_POS_GetProducts
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,24-2-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_POS_GetProducts]
	@CompanyID	INT	, @UserID		INT , @LanguageID	INT	
AS
BEGIN

	DECLARE @CategoryID						INT
	DECLARE @ProductQuery					VARCHAR(255)
	DECLARE	@ErrorMessage					VARCHAR(500)
	DECLARE @Query							VARCHAR(MAX)

	-- InvProducts
	SELECT	InvP.ID																AS ProductID				,
			ProductTypeID														AS ProductTypeID			,
			ParentProductID														AS ParentProductID			,
			IIF(@LanguageID=1,InvP.DescriptionEn,InvP.DescriptionAr)			AS Description				,
			InvP.ImageFileName													AS Image					,
			InvP.PrintingGroupID												AS PrintingGroupID			,
			BarCode																AS ProductBarCode			,
			InvP.UOMID															AS ProductUOMID				,
			IIF( (	SELECT COUNT(IPA.ID)
						FROM  InvProductAdditions IPA
					WHERE  IPA.ProductID = InvP.ID)	> 0	,
					Convert(BIT,1),Convert(BIT,0))								AS HaveAdditions			,
			CONVERT(DECIMAL(18, 6)	, ISNULL(SUM(LTC.TaxPercentage)/100	, 0))	AS TaxCode					,
			CONVERT(DECIMAL(18, 6)	, ISNULL(InvP.SalesPrice			, 0))	AS SalesPrice				,
			CONVERT(DECIMAL(18, 6)	, ISNULL(PromotedSalesPrice			, 0))	AS PromotedSalesPrice		,
			CONVERT(BIT				, ISNULL(BatchControlAtSales		, 0))	AS BatchControlAtSales		,
			CONVERT(BIT				, ISNULL(SerialControlAtSales		, 0))	AS SerialControlAtSales
		INTO #InvProducts
			FROM InvProducts InvP
			Left Join LedgerTaxGroupCodes LTGC ON  LTGC.TaxGroupID = InvP.TaxGroupID AND LTGC.CompanyID =InvP.CompanyID
			Left Join LedgerTaxCodes LTC ON  LTC.ID = LTGC.TaxCodeID   		AND LTC.CompanyID =InvP.CompanyID
		WHERE	ProductTypeID	= 'Item'
		AND		InvP.CompanyID	= @CompanyID
			Group By	InvP.ID				, ProductTypeID			, ParentProductID		,	
						InvP.DescriptionEn	, InvP.DescriptionAr	, InvP.ImageFileName	, 
						PrintingGroupID		, BarCode				, UOMID					,
						InvP.SalesPrice		, PromotedSalesPrice	, BatchControlAtSales	,
						SerialControlAtSales, InvP.UOMDescription	

	-- RetailButtonDetails
	SELECT	RCategories.ID																			As CategoryID				,
			RCategories.CompanyID																	As CompanyID				,
			IIF(@LanguageID=1,RCategories.DescriptionEn,RCategories.DescriptionAr)					AS Description				,
			RCategories.ParentCategoryID															AS CategoryParentID			,
			Convert(BIT , IIF( ISNULL( RCategories.ParentCategoryID , 0 ) = 0 , 0 , 1 ) )			AS IsSubCategory			,
			RCategories.ProductQuery																AS ProductQuery				,
			RCategories.Seq																			AS Sequence					,
			RCategories.Positions																	AS Positions				,
			RCategories.BackColor																	As Color					,
			RCategories.Active																		As Active					,
			RCategories.CategoryImage																AS Image				
		INTO #POSCategories
			FROM  RetailCategories RCategories	
		WHERE CompanyID	= @CompanyID
		  AND Active	= 1
				
	--Create TempTable
	CREATE table #POSProducts
		(	ProductID				INT				, CategoryID			INT				, ParentProductID		VARCHAR(250)	, 
			Description				NVARCHAR(250)	, Image					NVARCHAR(250)	, PrintingGroupID		INT				,	
			ProductBarCode			NVARCHAR(250)	, ProductUOMID			INT				, HaveAdditions			BIT				,
			TaxCode					Decimal(18,6)	, SalesPrice			Decimal(18,6)	, PromotedSalesPrice	Decimal(18,6)	,
			BatchControlAtSales		Bit				, SerialControlAtSales	Bit				, ProductTypeID			VARCHAR(250)	,
			Qty						INT
		)

	DECLARE POSProducts CURSOR FOR
		SELECT  CategoryID, ISNULL(ProductQuery, ' 1 = 1')
			FROM #POSCategories
				
	OPEN POSProducts 
			 
	FETCH NEXT FROM POSProducts INTO @CategoryID , @ProductQuery
	

	WHILE @@FETCH_STATUS = 0 
	BEGIN
		Print(@ProductQuery)
		Print(@CategoryID)

		SET @Query	=	'INSERT INTO #POSProducts'																				+
						'(ProductID					, CategoryID								, ProductTypeID			,'		+
						' ParentProductID			, Description								, HaveAdditions			,'		+
						' ProductBarCode			, ProductUOMID								, TaxCode				,'		+
						' Image						, SalesPrice								, PromotedSalesPrice	,'		+
						' BatchControlAtSales		, SerialControlAtSales						, PrintingGroupID		,'		+
						' Qty						)'																										+
						' SELECT '																								+
						' ProductID					, ' + CONVERT(VARCHAR(10) , @CategoryID) + ', ProductTypeID			,'		+
						' ParentProductID			, Description								, HaveAdditions			,'		+
						' ProductBarCode			, ProductUOMID								, TaxCode				,'		+
						' Image						, SalesPrice								, PromotedSalesPrice	,'		+
						' BatchControlAtSales		, SerialControlAtSales						, PrintingGroupID		,'		+
						' 0																								 '		+
						' FROM  #InvProducts InvP'																				+
						' WHERE NOT EXISTS(SELECT 1 FROM #POSProducts Temp WHERE Temp.ProductID = InvP.ProductID)'				+
						' AND ' + @ProductQuery

		EXECUTE (@Query)


		FETCH NEXT FROM POSProducts INTO @CategoryID , @ProductQuery

	END


	CLOSE POSProducts 
	DEALLOCATE POSProducts

	SELECT	 IPA.AdditionProductID	ProductAdditionID	, POSProducts.ProductID			, InvP.ProductTypeID				, InvP.ParentProductID				,
			IIF(	@LanguageID	= 1 , InvP.DescriptionEn , InvP.DescriptionAr	)												Description						,
			 InvP.PrintingGroupID						, ProductBarCode				, ProductUOMID						, HaveAdditions						,
			 TaxCode									, IPA.SalesPrice				, InvP.PromotedSalesPrice			, InvP.BatchControlAtSales			,
			 InvP.SerialControlAtSales					, 0							Qty	, InvP.ImageFileName		Image				
		INTO #ProductAddition
		FROM #POSProducts POSProducts
		LEFT JOIN InvProductAdditions IPA ON POSProducts.ProductID = IPA.ProductID
		LEFT JOIN InvProducts InvP ON InvP.ID = IPA.AdditionProductID

	WHERE	HaveAdditions	=	1
	AND		IPA.Active	=	1


	SELECT (SELECT	(	SELECT * 
							FROM #POSCategories
						For Json Path,INCLUDE_NULL_VALUES ) Categories	,
					(	SELECT * ,	(SELECT		*
										FROM	#ProductAddition Addition
									WHERE Addition.ProductID=POSProducts.ProductID
									For Json Path,INCLUDE_NULL_VALUES		) ProductAddition
							FROM #POSProducts POSProducts
						Order By ProductID 
						 For Json Path,INCLUDE_NULL_VALUES) Products	
				For Json Path ,WITHOUT_ARRAY_WRAPPER ,INCLUDE_NULL_VALUES
			)
	RETURN 

	DROP Table #InvProducts
	DROP Table #POSProducts
	DROP Table #ProductAddition
	Drop Table #POSCategories

END



-- SQL_STORED_PROCEDURE API_POS_GetReceiptMethods
CREATE PROCEDURE [dbo].[API_POS_GetReceiptMethods] 
	 @CompanyID INT , @UserID INT , @LanguageID INT	 	
AS
BEGIN

	SELECT(SELECT ID, CompanyID, Active, MethodTypeID,IIF(@LanguageID= 1, DescriptionEn, DescriptionAr ) Description, AccountTypeID, AccountID, AccountCode, IntermediateDepositLedgerAccountID, Image, ShowInCompany, Positions, ShowInPOS, CustGroups, FeesTypeID, 
							 FeesPercentage, FeesTaxGroupID, DeductFeesFromAmount, DebitAccountTypeID, DebitAccountID, DebitAccountCode, CreditAccountTypeID, CreditAccountID, CreditAccountCode, AttachmentsAreRequired, 
							 ApprovalIsRequired, Note
		FROM CashReceiptMethods
	WHERE Active	= 1 
	  AND ShowInPOS	= 1
	  AND CompanyID = @CompanyID
	FOR JSON PATH , INCLUDE_NULL_VALUES)
	
END


-- SQL_STORED_PROCEDURE API_POS_Printer_Edit
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,24-2-2021,>
-- Description:	<Serial,,>
-- ============================================= 
CREATE PROCEDURE [dbo].[API_POS_Printer_Edit]
	@CompanyID		INT			 , @PrinterID			INT			 , @UserID			INT			 ,
	@PrinterName	VARCHAR(250) , @InvPrintingGroups	VARCHAR(250) , @IPAddress		VARCHAR(250) ,
	@Port			VARCHAR(250) , @POSID				INT			 , @DefaultPrinter	BIT			 ,
	@OpenCashDrawer BIT			 , @LanguageID			INT			
AS
BEGIN
	
	DECLARE @SalesDivisionID		INT 
	DECLARE @CashierID				INT 	
	DECLARE @Date					Datetime 
	
---------------------------------------------
	SET @Date =  GETDATE()

	SELECT @CashierID	= ID 
		FROM Cashiers
	WHERE MangaedByUser = @UserID 
	  AND CompanyID = @CompanyID

	SELECT @SalesDivisionID = ID 
		FROM  SalesDivisions
	WHERE ID IN (SELECT SalesDivisionID FROM SalesDivisionPOS WHERE ID = @POSID AND CompanyID = @CompanyID)
	  AND CompanyID = @CompanyID

	IF ISNULL(@PrinterID , 0) > 0
	BEGIN
		UPDATE   GenPrinters
			SET DescriptionEn		= @PrinterName			,
				DescriptionAr		= @PrinterName			,
				IPaddress			= @IPAddress			,
				InvPrintingGroups	= @InvPrintingGroups	,
				DefaultPrinter		= @DefaultPrinter		,
				SalesDivisions		= @SalesDivisionID		,
				CashierID			= @CashierID			,
				Port				= @Port					,
				OpenCashDrawer		= @OpenCashDrawer
		WHERE ID = @PrinterID
		  AND CompanyID = @CompanyID

		SELECT @PrinterID
		RETURN
	END
	
		
	INSERT INTO GenPrinters
	( CompanyID										, DescriptionEn		, DescriptionAr			,
	  IPaddress										, Port				, DefaultPrinter		,
	  SalesDivisions								, CreatedUser		, CreatedDate			,
	  InvPrintingGroups								, CashierID			, OpenCashDrawer
	)
	VALUES 
	( @CompanyID									, @PrinterName		, @PrinterName			,
	  @IPaddress									, @Port				, @DefaultPrinter		,
	  CONVERT(VARCHAR(20)	, @SalesDivisionID)     , @UserID			, @Date					,
	  @InvPrintingGroups							, @CashierID		, @OpenCashDrawer
	)
	
	SET @PrinterID= SCOPE_IDENTITY()

	SELECT @PrinterID
	RETURN
	
END



-- SQL_STORED_PROCEDURE API_POS_ProductBatch_Check

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,4/20/2021 ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_ProductBatch_Check]	
	@CompanyID	INT , @UserID		INT				, @POSID		INT				,
	@ProductID	INT , @BatchCode	VARCHAR(250)	, @Qty			Decimal(18,6)	,
	@LanguageID	INT

AS
BEGIN

	DECLARE @BatchID							INT 
	DECLARE @BatchProductID						INT
	DECLARE @ExpiryDate							DATETIME
	DECLARE @ErrorMassege						VARCHAR(250)
		
	--Available
	SELECT	@BatchID			= ID ,
			@BatchProductID		= ProductID ,
			@ExpiryDate			= ExpiryDate
	FROM	InvProductBatches
	WHERE BatchCode = @BatchCode
	  AND CompanyID = @CompanyID

	---##### Batch ##########

	IF ISNULL(@BatchID,0) = 0 
	BEGIN
		SET @ErrorMassege = 'Batch Code is not Registered '
		IF @LanguageID = 2
			SET @ErrorMassege =  'كود الدفعة غير مسجل'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END

---##### Check Expiry Date ##########

	IF CAST(@ExpiryDate AS DATE )  <= CAST(GETDATE() AS DATE ) 
	BEGIN
		SET @ErrorMassege = 'The batch has expired '
		IF @LanguageID = 2
			SET @ErrorMassege =  ' الدفعة منتهية الصلاحية'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END

---##### Check Product ##########
	IF  @ProductID <> @BatchProductID 
	BEGIN
		SET @ErrorMassege = 'The Batch is Not for this Porduct'

		IF @LanguageID = 2
			SET @ErrorMassege =  'الدفعة ليس لهذا المنتج'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END
	SELECT	(	SELECT	ID			, ProductID	, BatchCode	,
					ExpiryDate	, BarCode	, Note
					FROM InvProductBatches
				WHERE @BatchID	= ID
				  AND CompanyID = @CompanyID
				For Json Path , WITHOUT_ARRAY_WRAPPER
			)
		
	RETURN

END



-- SQL_STORED_PROCEDURE API_POS_ProductBatch_Create

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,4/20/2021 ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_ProductBatch_Create]	
	@CompanyID					INT				, @UserID					INT	, 
	@BatchData					NVARCHAR(MAX)	, @RetailSalesInvoiceID		INT	, 
	@RetailSalesInvoiceTransID	INT				, @LanguageID				INT	

AS
BEGIN

	DECLARE @ProductID			INT
	DECLARE @BatchCode			VARCHAR(250)
	DECLARE @Qty				DECIMAL(18,6)
	DECLARE @ExpiryDate			DateTime
	
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT *
		INTO #BatchData
		FROM OPENJSON(@BatchData)
			WITH (
			ProductID		INT				'$.ProductID'	,
			BatchCode		VARCHAR(250)	'$.BatchCode'	,
			Qty				DECIMAL(18,6)	'$.Qty'			,
			ExpiryDate		DateTime		'$.ExpiryDate'	)

	DECLARE BatchData CURSOR FOR
		SELECT ProductID	, BatchCode	, Qty	, ExpiryDate
			FROM #BatchData

	OPEN BatchData
	FETCH NEXT FROM BatchData INTO @ProductID , @BatchCode	, @Qty	, @ExpiryDate

	WHILE @@FETCH_STATUS = 0
	BEGIN

		IF @ProductID IS NULL
		BEGIN

			SET @ErrorMessage	= 'Sorry ! Product is empty please check product ID'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'عذراً ! لم يتم تحديد المنتج يرجى التأكد من معرف المنتج'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

		INSERT INTO RetailSalesInvoiceTransBatches
			(	CompanyID		, RetailSalesInvoiceID		, RetailSalesInvoiceTransID		,
				ProductID		, ExpiryDate				, BatchCode						,
				Qty				)

		VALUES        
			(	@CompanyID		, @RetailSalesInvoiceID		, @RetailSalesInvoiceTransID	,
				@ProductID		, @ExpiryDate				, @BatchCode					,
				@Qty			)

		FETCH NEXT FROM BatchData INTO @ProductID , @BatchCode	, @Qty	, @ExpiryDate

	END

	CLOSE BatchData
	DEALLOCATE BatchData

	DROP TABLE #BatchData

END


-- SQL_STORED_PROCEDURE API_POS_ProductSerial_Check

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,4/20/2021 ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_ProductSerial_Check]	
	@CompanyID	INT , @UserID		INT				, @POSID		INT	,
	@ProductID	INT , @SerialNumber	VARCHAR(250)	, @LanguageID	INT

AS
BEGIN

	DECLARE @SerailID							INT 
	DECLARE @SerialProductID					INT
	DECLARE @AvailabilityStatusID				VARCHAR(250)
	DECLARE @ErrorMassege						VARCHAR(250)
		
	--Available
	SELECT	@SerailID				= ID,
			@SerialProductID		= ProductID,
			@AvailabilityStatusID	= AvailabilityStatusID
	FROM	InvProductSerials
	WHERE SN = @SerialNumber
	  AND CompanyID = @CompanyID

	---##### Serial ##########

	IF ISNULL(@SerailID,0) = 0 
	BEGIN
		SET @ErrorMassege = 'Serial Number is not Registered '
		IF @LanguageID = 2
			SET @ErrorMassege =  'الرقم التسلسلي غير مسجل'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END

---##### Check Status ##########

	IF @AvailabilityStatusID <> 'Available' 
	BEGIN
		SET @ErrorMassege = 'Serial Number is not Available '
		IF @LanguageID = 2
			SET @ErrorMassege =  'الرقم التسلسلي غير متوفر'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END

---##### Check Product ##########
	IF  @ProductID <> @SerialProductID 
	BEGIN
		SET @ErrorMassege = 'The Serial Number is Not for this Porduct'

		IF @LanguageID = 2
			SET @ErrorMassege =  'الرقم التسلسلي ليس لهذا المنتج'

		RAISERROR(@ErrorMassege , 18 , 1)
		RETURN
	END

	SELECT 'Done' Massage
		For Json Path , WITHOUT_ARRAY_WRAPPER
	RETURN

END



-- SQL_STORED_PROCEDURE API_POS_ProductSerial_Create

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,4/20/2021 ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_ProductSerial_Create]
	@CompanyID						INT				, @UserID					INT , 
	@SerialData						NVARCHAR(MAX)	, @RetailSalesInvoiceID		INT	, 
	@RetailSalesInvoiceTransID		INT				, @LanguageID				INT

AS
BEGIN

	DECLARE @ProductID					INT 
	DECLARE @SerialNumber				VARCHAR(250)

	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT *
		INTO #SerialData
		FROM OPENJSON(@SerialData)
			WITH (
			ProductID		INT				'$.ProductID'		,
			SerialNumber	VARCHAR(250)	'$.SerialNumber'	)

	DECLARE SerialData CURSOR FOR
		SELECT ProductID , SerialNumber
			FROM #SerialData

	OPEN SerialData
	FETCH NEXT FROM SerialData INTO @ProductID , @SerialNumber

	WHILE @@FETCH_STATUS = 0
	BEGIN

		IF @ProductID IS NULL
		BEGIN

			SET @ErrorMessage	= 'Sorry ! Product is empty please check product ID'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'عذراً ! لم يتم تحديد المنتج يرجى التأكد من معرف المنتج'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

		INSERT INTO RetailSalesInvoiceTransSerials
			(	CompanyID		, RetailSalesInvoiceID		, RetailSalesInvoiceTransID		,
				ProductID		, SN						)

		VALUES
			(	@CompanyID		, @RetailSalesInvoiceID		, @RetailSalesInvoiceTransID	,
				@ProductID		, @SerialNumber				)

		FETCH NEXT FROM SerialData INTO @ProductID , @SerialNumber

	END

	CLOSE SerialData
	DEALLOCATE SerialData

	DROP TABLE #SerialData

END


-- SQL_STORED_PROCEDURE API_POS_RetailDivisionTables

-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,4/22/2021 ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_RetailDivisionTables]	
	@CompanyID		INT , @UserID		INT	, @POSID	INT	,
	@TableID		INT , @LanguageID	INT
AS
BEGIN
	DECLARE @TableStatusID						VARCHAR(250)
	DECLARE @ErrorMassege						VARCHAR(250)

	SELECT @TableStatusID =TableStatusID 
		FROM RetailDivisionTables
	WHERE @TableID =ID 
	  AND CompanyID = @CompanyID

	IF @TableStatusID = 'Booked'
	BEGIN

		UPDATE	RetailDivisionTables
			SET		TableStatusID = 'Available'
		WHERE ID = @TableID
	      AND CompanyID = @CompanyID

	END

	ELSE
	BEGIN

		UPDATE	RetailDivisionTables
			SET		TableStatusID = 'Booked'
		WHERE ID = @TableID
		  AND CompanyID = @CompanyID

	END

	SELECT	ID				, DescriptionEn	, DescriptionAr,
			TableStatusID	, NumberOfSeats	, ForFamilyFlag
		FROM	RetailDivisionTables
	WHERE	ID = @TableID 
	  AND CompanyID = @CompanyID
	RETURN

END


-- SQL_STORED_PROCEDURE API_POS_RetailInvoice_Create
CREATE PROCEDURE [dbo].[API_POS_RetailInvoice_Create]
	 @CompanyID		INT				, @UserID			INT				,
	 @DeviceCode	NVARCHAR(250)	, @DataString		NVARCHAR(MAX)	, @LanguageID		INT

AS
BEGIN

	DECLARE @CustID					INT				
	DECLARE @TableID				VARCHAR(250)	DECLARE @ReferenceCode		VARCHAR(MAX)
	DECLARE @POSCode				VARCHAR(250)	DECLARE @ServiceCharge		BIT
	DECLARE @CashOnDelivery			BIT				DECLARE @DeliveryDate		DATETIME		
	DECLARE @DeliveryTime			DATETIME		DECLARE @DeliveryAddress	VARCHAR(250)
	DECLARE @DeliveryMap			VARCHAR(250)	DECLARE @Note				VARCHAR(MAX)
	DECLARE @RetailSalesInvoicesID	INT				DECLARE @Trans				NVARCHAR(MAX)

	DECLARE @DataHeader				NVARCHAR(MAX)	DECLARE @DataTrans			NVARCHAR(MAX)
	DECLARE @Payments				NVARCHAR(MAX)

	DECLARE @TaxPercentage			DECIMAL(18,6)	DECLARE @Qty				INT
	DECLARE @IsVoid					BIT				DECLARE @ProductID			INT

	DECLARE @ErrorMessage			VARCHAR(250)

	IF @DeviceCode IN (	SELECT DeviceCode FROM SalesDivisionPOS WHERE ISNULL(Active,0) = 1  AND CompanyID = @CompanyID	)
	BEGIN
	
		SELECT *
			INTO #DataString
			FROM OPENJSON(@DataString)
				WITH (
				UserID				INT				'$.UserID'					,
				CustomerID			INT				'$.CustomerID'				, TableID			VARCHAR(250)	'$.TableID'					, 
				ReferenceCode		NVARCHAR(MAX)	'$.ReferenceCode'			, POSCode			VARCHAR(250)	'$.POSCode'					, 
				ServiceCharge		BIT				'$.ServiceCharge'			, UnderDelivery		BIT				'$.UnderDelivery'			,
				OnDeliveryDate		DATETIME		'$.OnDeliveryDate'			, OnDeliveryTime	DATETIME		'$.OnDeliveryTime'			, 
				DeliveryAddress		VARCHAR(250)	'$.DeliveryAddress'			, DeliveryMap		VARCHAR(MAX)	'$.DeliveryMap'				, 
				Note				VARCHAR(MAX)	'$.Note'					, Products			NVARCHAR(MAX)	'$.Products'	 AS JSON	,
				Payments			NVARCHAR(MAX)	'$.Payments'	 AS JSON	, IsVoid			BIT				'$.IsVoid'					, 
				CreateDateTime		VARCHAR(250)	'$.CreateDateTime'			)

		SELECT	@IsVoid			= ISNULL(IsVoid,0)			,
				@CashOnDelivery = ISNULL(UnderDelivery,0)	,
				@DataTrans		= Products					,
				@Payments		= Payments
			FROM #DataString

		SET @DataHeader = (	SELECT	CustomerID			, TableID			, ReferenceCode		,
									POSCode				, ServiceCharge		, UnderDelivery		,
									OnDeliveryDate		, OnDeliveryTime	, DeliveryAddress	,
									DeliveryMap			, Note				, CreateDateTime
								FROM #DataString
								FOR JSON PATH,INCLUDE_NULL_VALUES	)

		EXECUTE API_POS_RetailInvoiceHeader_Create	@CompanyID						, @UserID		, @DataHeader	, 
													@RetailSalesInvoicesID	OUTPUT	, @DeviceCode	, @LanguageID

		IF @RetailSalesInvoicesID IS NULL
		BEGIN

			SET @ErrorMessage	= 'Sorry ! Retail Sales Invoice is not Created'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'عذراَ ! فاتورة مبيعات التجزئة غير منشأة'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @DataTrans IS NOT NULL
		BEGIN

			EXECUTE	API_POS_RetailInvoiceTrans_Create	@CompanyID	, @UserID	, @RetailSalesInvoicesID	, 
														@DataTrans	, @IsVoid	, @LanguageID

		END

		IF ISNULL(@IsVoid,0) = 1
		BEGIN

			EXECUTE API_POS_RetailInvoice_Void	@CompanyID	, @UserID	, @RetailSalesInvoicesID	, @LanguageID

		END

		ELSE
		IF	@Payments			IS NOT NULL
		AND ISNULL(@IsVoid,0)	= 0
		BEGIN

			EXECUTE API_POS_RetailPayment	@CompanyID	, @UserID		, @RetailSalesInvoicesID	,
											@Payments	, @DeviceCode	, @LanguageID

		END

		IF ISNULL(@IsVoid,0) = 0
		BEGIN

			EXECUTE RetailSalesInvoices_Print	NULL, @RetailSalesInvoicesID	, @CompanyID  , @UserID  , @LanguageID
			
		END

		DROP TABLE #DataString

		SELECT @RetailSalesInvoicesID RetailSalesInvoicesID

		RETURN

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Sorry ! This device is not defined please defined it'

		IF @LanguageID = 2
			SET @ErrorMessage = 'عذراَ ! لم يتم تعريف هذا الجهاز يرجى تعريفه' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE API_POS_RetailInvoice_Void
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,3-5-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_POS_RetailInvoice_Void] 
	  @CompanyID	INT	, @UserID		INT , @RetailInvoiceID		INT	, @LanguageID	INT

AS
BEGIN

	DECLARE	@Code							VARCHAR(50)			DECLARE	@RetailSalesInvoiceID				INT			
	DECLARE	@SalesInvoiceStatusID			VARCHAR(50)			DECLARE	@CurrencyID							VARCHAR(4)
	DECLARE	@UserRoleID						INT					DECLARE	@ErrorMessage						VARCHAR(250)
	DECLARE	@AllowVoid						BIT	

	--SELECT @UserRoleID = UserRoleID
	--	FROM RetailUserPOS 
	--WHERE UserID = @UserID

	--SELECT @AllowVoid = ISNULL(AllowVoid,0)
	--	FROM RetailUserRoles
	--WHERE ID = @UserRoleID

	--IF @AllowVoid = 0
	--BEGIN 
	--	IF @LanguageID = 2
	--		SET @ErrorMessage = ' لا يمكنك الغاء فاتورة '
	--	ELSE 
	--		SET @ErrorMessage = 'You do not have permission to avoid invoice'
		
	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN
	--END
	--ELSE 
	--BEGIN
	--	UPDATE RetailSalesInvoices
	--		SET SalesInvoiceStatusID = 'Voided'
	--	WHERE ID = @ID
	--END 

	UPDATE RetailSalesInvoices
			SET SalesInvoiceStatusID = 'Voided'
		WHERE ID = @RetailInvoiceID
		  AND CompanyID = @CompanyID

END


-- SQL_STORED_PROCEDURE API_POS_RetailInvoiceHeader_Create
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,6-4-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_POS_RetailInvoiceHeader_Create]

	 @CompanyID				INT				, @UserID		INT				, @DataHeader	VARCHAR(MAX)	, 
	 @RetailSalesInvoicesID	INT		OUTPUT	, @DeviceCode	VARCHAR(250)	, @LanguageID	INT

AS
BEGIN

	DECLARE @CustDecription				VARCHAR(250)

	DECLARE @SalesDivisionID			INT				DECLARE @SiteID						INT	
	DECLARE @StoreID					INT				DECLARE @CashierID					INT

	DECLARE @POSSequenceCount			INT				DECLARE @POSSequenceLastCount		INT

	DECLARE @CurrencyID					VARCHAR(250)	DECLARE @MainCurrencyID				VARCHAR(250)
	
	DECLARE @SalesDivisionPOSID			INT
	DECLARE @CustID						INT				DECLARE @TableID					VARCHAR(250)	
	DECLARE @POSCode					VARCHAR(250)	DECLARE @ServiceCharge				BIT				
	DECLARE @DeliveryDate				VARCHAR(250)		DECLARE @DeliveryTime				VARCHAR(250)		
	DECLARE @DeliveryMap				VARCHAR(MAX)	DECLARE @Note						VARCHAR(MAX)
	DECLARE @ReferenceCode				VARCHAR(MAX)	DECLARE @CashOnDelivery				BIT			
	DECLARE @DeliveryAddress			VARCHAR(250)	DECLARE @CreateDateTime				VARCHAR(250)

	SELECT *
		INTO #DataHeader
		FROM OPENJSON(@DataHeader)
			WITH (
			CustomerID			INT				'$.CustomerID'			, TableID			VARCHAR(250)	'$.TableID'			, ReferenceCode			VARCHAR(MAX)	'$.ReferenceCode'		,
			POSCode				VARCHAR(250)	'$.POSCode'				, ServiceCharge		BIT				'$.ServiceCharge'	, UnderDelivery			BIT				'$.UnderDelivery'		,
			OnDeliveryDate		VARCHAR(250)		'$.OnDeliveryDate'		, OnDeliveryTime	VARCHAR(250)		'$.OnDeliveryTime'	, DeliveryAddress		VARCHAR(250)	'$.DeliveryAddress'		,
			DeliveryMap			VARCHAR(MAX)	'$.DeliveryMap'			, Note				VARCHAR(MAX)	'$.Note'			, CreateDateTime		VARCHAR(250)		'$.CreateDateTime'		)

	SELECT @TableID				= TableID				,
		   @CustID				= CustomerID			, @ServiceCharge	= ServiceCharge		,
		   @POSCode				= POSCode				, @DeliveryTime		= OnDeliveryTime	,
		   @DeliveryDate		= OnDeliveryDate		, @Note				= Note				,
		   @DeliveryMap			= DeliveryMap			, @CashOnDelivery	= UnderDelivery	,
		   @ReferenceCode		= ReferenceCode			, @DeliveryAddress	= DeliveryAddress	,
		   @CreateDateTime		= CreateDateTime
		FROM #DataHeader

	SET @MainCurrencyID  = DBO.Currency_GetMainCurrency(@CompanyID)
	SET @CurrencyID		 = @MainCurrencyID
	
	SELECT @SalesDivisionPOSID = ID 
		FROM SalesDivisionPOS 
	WHERE DeviceCode = @DeviceCode
	  AND CompanyID = @CompanyID

	SET @TableID = IIF(@TableID = '' ,NULL , @TableID )

	SELECT @RetailSalesInvoicesID = ISNULL(ID ,0)
		FROM RetailSalesInvoices
	WHERE ReferenceCode = @ReferenceCode
	  AND CompanyID = @CompanyID

	IF ISNULL(@CashOnDelivery,0) = 0
	BEGIN

		SET @DeliveryDate	=	NULL
		SET @DeliveryTime	=	NULL

	END

	IF ISNULL(@RetailSalesInvoicesID ,0) > 0 
	BEGIN

		UPDATE RetailSalesInvoices 
			SET CustID			= @CustID			,
				ServiceCharge	= @ServiceCharge	,
				CashOnDelivery	= @CashOnDelivery	,
				DeliveryDate	= convert(date,@DeliveryDate)		,
				DeliveryTime	= convert(datetime,@DeliveryTime)
		WHERE ReferenceCode	= @ReferenceCode
		  AND CompanyID = @CompanyID

	END

	ELSE
	BEGIN

		SELECT @POSSequenceCount = ISNULL(LastCounter,0)
			FROM SalesDivisionPOSSequences 
		WHERE PosID = @SalesDivisionPOSID
		  AND CompanyID = @CompanyID

		SELECT	@SalesDivisionID	= SalesDivisionID	,
				@SiteID				= SiteID			,
				@StoreID			= StoreID			,
				@CashierID			= CashierID
			FROM SalesDivisionPOS
		WHERE ID = @SalesDivisionPOSID
		  AND CompanyID = @CompanyID

		SELECT @CustDecription = DescriptionEn 
			FROM CustTable 
		WHERE ID = @CustID
		  AND CompanyID = @CompanyID

		INSERT INTO RetailSalesInvoices
			(	CompanyID				, SalesInvoiceDate			, DeliveryTime			, DeliveryDate			,
				CashOnDelivery			, SalesInvoiceStatusID		, Code					, DescriptionEn			,
				DescriptionAr			, CustID					, TaxGroupID			, SalesDivisionID		,
				OrderNumber				, TableID					, POSID					, SiteID				,
				StoreID					, SalesManID				, CashierID				, CashBookID			,
				ServiceCharge			, NetTotalBeforeDiscount	, DiscountCodeID		, DiscountTransTotal	,
				PromoDiscountPercent	, PromoDiscount				, DiscountTotal			, NetTotalAfterDiscount	, 
				TotalTax				, NetTotalAfterTax			, CurrencyID			, ExchangeRate			,
				MainCurrencyID			, PromoLoyalty				, LoyaltyCardCode		, LoyaltyPoints			,
				LoyaltyPointsValue		, PromotionApplied			, PostInvoiceID			, PostInvoiceTransID	, 
				PostedToSalesInvID		, SalesInvoiceID			, LedgerVoucherID		, ProductCode			,
				CreatedSource			, CreatedUser				, ReferenceCode			, POSCode				,
				DeliveryAddress			, DeliveryMapURL			, CreatedDate			, Note					)
		
		VALUES
			(	@CompanyID				, GETDATE()					, GETDATE()			, GETDATE()			,
				@CashOnDelivery			, 'Created'					, '****'				, @CustDecription		,
				@CustDecription			, @CustID					, NULL					, @SalesDivisionID		,
				NULL					, @TableID					, @SalesDivisionPOSID	, @SiteID				,
				@StoreID				, NULL						, @CashierID			, NULL					,
				@ServiceCharge			, 0							, 0						, 0						,
				Null					, NUll						, 0						, 0						, 
				0						, 0							, @CurrencyID			, 1						,
				@MainCurrencyID			, 0							, NULL					, NULL					,
				0						, 0							, NULL					, NULL					, 
				NULL					, NULL						, NULL					, NULL					,
				NULL					, @UserID					, @ReferenceCode		, @POSCode				,
				@DeliveryAddress		, @DeliveryMap				, GETDATE()		, @Note					)

		SET	@RetailSalesInvoicesID = SCOPE_IDENTITY()

	END

	EXECUTE RetailSalesInvoices_Create  NULL, @RetailSalesInvoicesID  , @CompanyID  , @UserID  , @LanguageID

END


-- SQL_STORED_PROCEDURE API_POS_RetailInvoiceTrans_Create
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,6-4-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_POS_RetailInvoiceTrans_Create]
	 @CompanyID		INT				, @UserID	INT	, @RetailSalesInvoicesID	INT ,  
	 @DataTrans		NVARCHAR(MAX)	, @IsVoid	BIT	, @LanguageID	INT

AS
BEGIN

	DECLARE @CurrencyID						VARCHAR(250)
	DECLARE @Count							INT
	DECLARE @RetailSalesInvoiceTransID		INT
	DECLARE @PrintingGroupID				INT
	DECLARE @PrinterID						INT
	DECLARE @MainCurrencyID					VARCHAR(250)

	DECLARE @ProductID						INT
	DECLARE @Qty							Decimal(18,6)
	DECLARE @TaxPercentage					Decimal(18,6)
	DECLARE @Note							NVARCHAR(MAX)
	DECLARE @SendToKitchen					BIT
	DECLARE @BatchControlAtSales			BIT
	DECLARE @SerialControlAtSales			BIT
	DECLARE @Serials						NVARCHAR(MAX)
	DECLARE @Batches						NVARCHAR(MAX)
	DECLARE @haveAdditions					BIT
	DECLARE @TransDetails					NVARCHAR(MAX)
	
	DECLARE @ServiceChargesProductID		INT

	DECLARE @ErrorMessage					VARCHAR(250)

	SET @MainCurrencyID  = DBO.Currency_GetMainCurrency(@CompanyID)
	SET @CurrencyID		 = @MainCurrencyID
	
	SELECT @ServiceChargesProductID	= ServiceChargesProductID
		FROM RetailParameter
	WHERE ID = 1
	  AND CompanyID = @CompanyID

	SELECT *
		INTO #DataTrans
		FROM OPENJSON(@DataTrans)
			WITH (
			ProductID					INT				'$.ProductID'					,
			Qty							Decimal(18,6)	'$.Qty'							,
			TaxCode						Decimal(18,6)	'$.TaxCode'						,
			SendToKitchen				BIT				'$.SendToKitchen'				,
			BatchControlAtSales			BIT				'$.BatchControlAtSales'			,
			SerialControlAtSales		BIT				'$.SerialControlAtSales'		,
			Serials						NVARCHAR(MAX)	'$.Serials'				AS JSON	,
			Batches						NVARCHAR(MAX)	'$.Batches'				AS JSON	,
			haveAdditions				BIT				'$.haveAdditions'				,
			ProductAddition				NVARCHAR(MAX)	'$.ProductAddition'		AS JSON	,
			Note						NVARCHAR(MAX)	'$.Note'						)

	DECLARE DataTrans CURSOR FOR
		SELECT	ProductID		, Qty					, TaxCode				, 
				SendToKitchen	, BatchControlAtSales	, SerialControlAtSales	,
				Serials			, Batches				, haveAdditions			,
				ProductAddition	, Note
			FROM #DataTrans

	OPEN DataTrans
	FETCH NEXT FROM DataTrans INTO	@ProductID		, @Qty					, @TaxPercentage		, 
									@SendToKitchen	, @BatchControlAtSales	, @SerialControlAtSales	,
									@Serials		, @Batches				, @haveAdditions		,
									@TransDetails	, @Note

	WHILE @@FETCH_STATUS = 0
	BEGIN

		IF @ProductID IS NULL
		BEGIN

			SET @ErrorMessage	= 'Sorry ! Product is empty please check product ID'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'عذراً ! لم يتم تحديد المنتج يرجى التأكد من معرف المنتج'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@RetailSalesInvoicesID,0) > 0
		BEGIN

			SELECT @Count = ISNULL(Count(ID),0)
				FROM RetailSalesInvoiceTrans
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoicesID
			  AND ProductID				= @ProductID
			  AND CompanyID = @CompanyID

			IF @Count > 0 
			BEGIN

				SELECT @RetailSalesInvoiceTransID = ID
					FROM RetailSalesInvoiceTrans
				WHERE RetailSalesInvoiceID	= @RetailSalesInvoicesID
				  AND ProductID				= @ProductID
				  AND CompanyID = @CompanyID

				IF @RetailSalesInvoiceTransID IS NULL
				BEGIN

					SET @ErrorMessage	= 'Sorry ! Retail sales invoice trans is not Created'

					IF @LanguageID = 2
						SET @ErrorMessage	= 'عذراَ ! فاتورة مبيعات التجزئة غير منشأة'

					RAISERROR( @ErrorMessage , 18 , 1)
					RETURN

				END

				UPDATE RetailSalesInvoiceTrans
					SET Qty = @Qty
				WHERE RetailSalesInvoiceID	= @RetailSalesInvoicesID
				  AND ProductID				= @ProductID
				  AND CompanyID = @CompanyID

				EXECUTE RetailSalesInvoiceTrans_Create	NULL	, @RetailSalesInvoiceTransID	, @CompanyID  , @UserID  , @LanguageID

				EXECUTE RetailSalesInvoices_Create		NULL	, @RetailSalesInvoicesID		, @CompanyID  , @UserID  , @LanguageID 

			END

			ELSE
			BEGIN

				INSERT INTO RetailSalesInvoiceTrans
					(	CompanyID					, RetailSalesInvoiceID				, PromotionID					, TransactionTypeID			,
						ServiceChargeProduct		, 
						ProductID					, DescriptionEn						, DescriptionAr					,
						Qty							, UOMID								, 
						Amount						, AdditionsTotalAmount				,
						NetTotalBeforeDiscount		, DiscountPercentage				, DiscountPerUnit				, PromotionDiscount			,
						PromotionDiscountPercentage	, TotalPromotion					, CashDiscount					, DiscountTotal				,
						NetTotalAfterDiscount		, TaxPercentage						, TaxAmount						, NetTotalAfterTax			, 
						MainCurrencyAmount			, MainCurrencyNetTotalAfterDiscount	, MainCurrencyNetTotalAfterTax	, CurrencyID				,
						ExchangeRate				, MainCurrencyID					, BatchID						, ReturnedQty				,
						ReturnQty					, PromotionReferenceID				, PromotionNote					, InsuranceProductGroupID	,
						DiscountCustomerPercentage	, DiscountCompanyPercentage			, CustomerAmount				, CompanyAmount				,
						CustomerDiscountAmount		, CompanyDiscountAmount				, InsuranceNote					, Note						, 
						SalesInvoiceID				, SalesInvoiceTransID				, PostInvoiceID					, PostInvoiceTransID		,
						SendToKitchen				)

				SELECT	CompanyID					, @RetailSalesInvoicesID			, NULL							, 'Product'					,
						0							, @ProductID						, DescriptionEn					, DescriptionAr				, 
						@Qty						, UOMID								, SalesPrice					, NULL						,
						NULL						, NULL								, NULL							, NULL						,
						NULL						, NULL								, NULL							, NULL						,
						NULL						, @TaxPercentage					, NULL							, NULL						, 
						NULL						, NULL								, NULL							, @CurrencyID				,
						1							, @MainCurrencyID					, NULL							, NULL						,
						NULL						, NULL								, NULL							, InsuranceProductGroupID	,
						NULL						, NULL								, NULL							, NULL						,
						NULL						, NULL								, NULL							, @Note						, 
						NULL						, NULL								, NULL							, NULL						,
						@SendToKitchen
					FROM InvProducts
				WHERE ID			= @ProductID
				  AND @ProductID	<> @ServiceChargesProductID
				  AND CompanyID = @CompanyID

				SET @RetailSalesInvoiceTransID = SCOPE_IDENTITY()

				IF @RetailSalesInvoiceTransID IS NULL
				BEGIN

					SET @ErrorMessage	= 'Sorry ! Retail sales invoice trans is not Created'

					IF @LanguageID = 2
						SET @ErrorMessage	= 'عذراَ ! فاتورة مبيعات التجزئة غير منشأة'

					RAISERROR( @ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE RetailSalesInvoiceTrans_Create	NULL , @RetailSalesInvoiceTransID , @CompanyID  , @UserID  , @LanguageID

				EXECUTE RetailSalesInvoices_Create		NULL, @RetailSalesInvoicesID	, @CompanyID  , @UserID  , @LanguageID

				IF  ISNULL(@SendToKitchen,0) = 1
				BEGIN

					SELECT @PrintingGroupID = PrintingGroupID
						FROM InvProducts
					WHERE ID = @ProductID
					  AND CompanyID = @CompanyID

					SELECT @PrinterID = ID
						FROM GenPrinters
					WHERE InvPrintingGroups Like Concat('%',@PrintingGroupID,'%')
					  AND CompanyID = @CompanyID

					Update RetailSalesInvoiceTrans
						SET KitchenPrinter = @PrinterID
					WHERE ID = @RetailSalesInvoiceTransID
					  AND CompanyID = @CompanyID

				END 

			END

		END

		ELSE
		IF ISNULL(@RetailSalesInvoicesID,0) = 0
		BEGIN

			SET @ErrorMessage	= 'Retail Sales Invoice is not Created'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'فاتورة مبيعات التجزئة غير منشأة'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

		IF	@Serials						IS NOT NULL
		AND ISNULL(@BatchControlAtSales,0)	= 1
		AND ISNULL(@IsVoid,0)				= 0
		BEGIN

			EXECUTE API_POS_ProductSerial_Create	@CompanyID					, @UserID					, 
													@Serials					, @RetailSalesInvoicesID	, 
													@RetailSalesInvoiceTransID	, @LanguageID

		END

		IF	@Batches						IS NOT NULL
		AND ISNULL(@SerialControlAtSales,0)	= 1
		AND ISNULL(@IsVoid,0)				= 0
		BEGIN

			EXECUTE API_POS_ProductBatch_Create		@CompanyID					, @UserID					, 
													@Batches					, @RetailSalesInvoicesID	, 
													@RetailSalesInvoiceTransID	, @LanguageID

		END

		IF	@TransDetails				IS NOT NULL
		AND ISNULL(@haveAdditions,0)	= 1
		BEGIN

			EXECUTE	API_POS_RetailInvoiceTransDetails_Create	@CompanyID					, @UserID					, @TransDetails	, 
																@RetailSalesInvoiceTransID	, @RetailSalesInvoicesID	, @LanguageID

		END

		FETCH NEXT FROM DataTrans INTO	@ProductID		, @Qty					, @TaxPercentage		, 
										@SendToKitchen	, @BatchControlAtSales	, @SerialControlAtSales	,
										@Serials		, @Batches				, @haveAdditions		,
										@TransDetails	, @Note

	END

	CLOSE DataTrans
	DEALLOCATE DataTrans

END


-- SQL_STORED_PROCEDURE API_POS_RetailInvoiceTransDetails_Create
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,9-28-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_POS_RetailInvoiceTransDetails_Create]
	 @CompanyID					INT	, @UserID					INT	, @TransDetails	NVARCHAR(MAX)	, 
	 @RetailSalesInvoiceTransID	INT	, @RetailSalesInvoicesID	INT	, @LanguageID	INT

AS
BEGIN

	DECLARE @ProductID					INT
	DECLARE @AdditionID					INT
	DECLARE @Qty						DECIMAL(18,6)
	
	DECLARE @Count						INT
	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT *
		INTO #TransDetails
		FROM OPENJSON(@TransDetails)
			WITH (
			ProductID			INT				'$.ProductID'			,
			ProductAdditionID	INT				'$.ProductAdditionID'	,
			Qty					Decimal(18,6)	'$.Qty'					)

	DECLARE TransDetails CURSOR FOR
		SELECT	ProductID	, ProductAdditionID , Qty
			FROM #TransDetails

	OPEN TransDetails
	FETCH NEXT FROM TransDetails INTO	@ProductID	, @AdditionID	, @Qty

	WHILE @@FETCH_STATUS = 0
	BEGIN

		IF @AdditionID IS NULL
		BEGIN

			SET @ErrorMessage	= 'Sorry ! Product is empty please check product ID'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'عذراً ! لم يتم تحديد المنتج يرجى التأكد من معرف المنتج'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

		IF @RetailSalesInvoiceTransID IS NOT NULL
		BEGIN

			SET @Count = 0

			SELECT @Count = ISNULL(Count(ID),0)
				FROM RetailSalesInvoiceTransDetails
			WHERE RetailSalesInvoiceID		= @RetailSalesInvoicesID
			  AND RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID
			  AND ProductID					= @AdditionID
			  AND CompanyID = @CompanyID

			IF ISNULL(@Count,0) > 0
			BEGIN

				UPDATE RetailSalesInvoiceTransDetails
					SET Qty = @Qty
				WHERE RetailSalesInvoiceID		= @RetailSalesInvoicesID
				  AND RetailSalesInvoiceTransID = @RetailSalesInvoiceTransID
				  AND ProductID					= @AdditionID
				  AND CompanyID = @CompanyID

			END

			ELSE
			BEGIN

				INSERT INTO RetailSalesInvoiceTransDetails
					(	CompanyID			, RetailSalesInvoiceID		, RetailSalesInvoiceTransID		,
						ProductID			, DescriptionEn				, DescriptionAr					, 
						Qty					, UOMID						, Amount						,
						TotalAmount			, Note						)

				SELECT  @CompanyID			, @RetailSalesInvoicesID	, @RetailSalesInvoiceTransID	,
						@AdditionID			, DescriptionEn				, DescriptionAr					,
						@Qty				, AdditionProductUOMID		, SalesPrice					,
						NULL				, ''
					FROM InvProductAdditions
				WHERE AdditionProductID = @AdditionID
				  AND ProductID			= @ProductID
				  AND CompanyID = @CompanyID

				EXECUTE RetailSalesInvoiceTrans_Create	NULL , @RetailSalesInvoiceTransID , @CompanyID  , @UserID  , @LanguageID

				EXECUTE RetailSalesInvoices_Create		NULL, @RetailSalesInvoicesID	, @CompanyID  , @UserID  , @LanguageID

			END

		END

		ELSE 
		BEGIN

			SET @ErrorMessage	= 'Retail Sales Invoice is not Created'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'فاتورة مبيعات التجزئة غير منشأة'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

		FETCH NEXT FROM TransDetails INTO	@ProductID	, @AdditionID	, @Qty

	END

	CLOSE TransDetails
	DEALLOCATE TransDetails

	DROP TABLE #TransDetails

END


-- SQL_STORED_PROCEDURE API_POS_RetailPayment
-- =============================================
-- Author:		<Ali Samih,,Name>
-- Create date: <Create Date,7-4-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_POS_RetailPayment]
	@CompanyID			INT				, @UserID		INT				, @RetailSalesInvoicesID	INT	,
	@PaymentsData		NVARCHAR(MAX)	, @DeviceCode	VARCHAR(250)	, @LanguageID				INT

AS
BEGIN

	DECLARE @SalesDivisionID			INT					DECLARE @CashierID				INT

	DECLARE @Description				VARCHAR(250)

	DECLARE @NetTotalAfterTax			Decimal(18,6)
	
	DECLARE @ReceiptTypeID				INT
	DECLARE @ReceiptAccountID			INT					DECLARE @ReceiptMethodTypeID	VARCHAR(250)
	DECLARE @ReceiptAccountTypeID		VARCHAR(250)		DECLARE @ReceiptAccountCode		VARCHAR(250)

	DECLARE @SalesDivisionPOSID			INT				
	DECLARE @Amount						Decimal(18,6)		DECLARE @ReceiptMethodID		INT	
	DECLARE @CardNumber					NVARCHAR(250)		DECLARE @CouponID				INT
	DECLARE @LoyaltyCardID				INT					DECLARE @LoyaltyPoints			Decimal(18,6)	
	DECLARE @PaymentDate				VARCHAR(250)		DECLARE @TipAmount				Decimal(18,6)

	DECLARE @TransCount					INT					DECLARE @ErrorMessage			VARCHAR(250)
	
	SELECT *
		INTO #PaymentsData
		FROM OPENJSON(@PaymentsData)
			WITH (
			Amount					Decimal(18,6)	'$.Amount'				,
			ReceiptMethodID			INT				'$.ReceiptMethodID'		,
			CardNumber				NVARCHAR(250)	'$.CardNumber'			,
			CouponID				INT				'$.CouponID'			,
			LoyaltyCardID			INT				'$.LoyaltyCardID'		,
			LoyaltyPoints			Decimal(18,6)	'$.LoyaltyPoints'		,
			PaymentDate				VARCHAR(250)	'$.PaymentDate'			,
			CashierID				INT				'$.CashierID'			,
			TipAmount				Decimal(18,6)	'$.TipAmount'			)

	DECLARE PaymentsData CURSOR FOR
		SELECT	Amount		, ReceiptMethodID	, CardNumber		,
				CouponID	, LoyaltyCardID		, LoyaltyPoints		, 
				PaymentDate	, CashierID			, TipAmount
			FROM #PaymentsData

	OPEN PaymentsData
	FETCH NEXT FROM PaymentsData INTO	@Amount		, @ReceiptMethodID	, @CardNumber		,
										@CouponID	, @LoyaltyCardID	, @LoyaltyPoints	, @PaymentDate		,
										@CashierID	, @TipAmount

	WHILE @@FETCH_STATUS = 0
	BEGIN

		IF @ReceiptMethodID IS NULL
		BEGIN

			SET @ErrorMessage	= 'Retail Sales Invoice is not Created'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'فاتورة مبيعات التجزئة غير منشأة'

			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @SalesDivisionPOSID = ID 
			FROM SalesDivisionPOS 
		WHERE DeviceCode = @DeviceCode
		  AND CompanyID = @CompanyID

		SET @Description	= CONCAT('Cash Payment From Invoice: ' , @RetailSalesInvoicesID)

		SET @CouponID		= IIF( @CouponID = 0		, NULL , @CouponID )

		SET @LoyaltyCardID	= IIF( @LoyaltyCardID = 0	, NULL , @LoyaltyCardID )

		SET @LoyaltyPoints	= IIF( @LoyaltyPoints = 0	, NULL , @LoyaltyPoints )

		SET @CardNumber		= IIF( @CardNumber = NULL , NULL , @CardNumber )

		SELECT	@SalesDivisionID	= SalesDivisionID
			FROM SalesDivisionPOS
		WHERE ID = @SalesDivisionPOSID
		  AND CompanyID = @CompanyID

		SELECT	@NetTotalAfterTax	= NetTotalAfterTax
			FROM RetailSalesInvoices
		WHERE ID = @RetailSalesInvoicesID
	      AND CompanyID = @CompanyID

		SELECT	@ReceiptAccountID		= AccountID		,
				@ReceiptMethodTypeID	= MethodTypeID	,
				@ReceiptAccountTypeID	= AccountTypeID	,
				@ReceiptAccountCode		= AccountCode	,
				@ReceiptTypeID			= 1
			FROM CashReceiptMethods
		WHERE ID = @ReceiptMethodID
		  AND CompanyID = @CompanyID

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM RetailPayments
		WHERE RetailSalesInvoiceID	= @RetailSalesInvoicesID
		  AND ReceiptMethodTypeID	= @ReceiptMethodTypeID
		  AND ReceiptMethodTypeID	<> 'Card'
		  AND CompanyID = @CompanyID

		IF ISNULL(@TransCount,0) = 0
		BEGIN

			INSERT INTO RetailPayments
				(	CompanyID			, RetailSalesInvoiceID		, SalesDivisionID		, 
					Amount				, CashReceiptAmount			, CashReturnedAmount	, 
					ReceiptMethodID		, ReceiptMethodTypeID		, ReceiptAccountTypeID	, 
					ReceiptAccountID	, ReceiptAccountCode		, ReceiptTypeID			, 
					CardNumber			, CouponID					, LoyalityCardID		, 
					LoyaltyPoints		, DescriptionEn				, DescriptionAr			, 
					PaymentDate			, CashierID					, CashBookID			, 
					PostInvoiceID		, PostInvoiceTransID		, Note					, 
					CreatedUser			, CreatedDate				)

			VALUES
				(	@CompanyID			, @RetailSalesInvoicesID	, @SalesDivisionID		, 
					@Amount				, NULL						, NULL					,
					@ReceiptMethodID	, @ReceiptMethodTypeID		, @ReceiptAccountTypeID	,
					@ReceiptAccountID	, @ReceiptAccountCode		, @ReceiptTypeID		,
					@CardNumber			, @CouponID					, @LoyaltyCardID		,
					@LoyaltyPoints		, @Description				, @Description			,
					GETDATE()			, @CashierID				, NULL					,
					NULL				, NULL						, @Description			,
					@UserID				, GETDATE()					)

		END

		ELSE
		BEGIN

			UPDATE RetailPayments
				SET Amount = @Amount
			WHERE RetailSalesInvoiceID	= @RetailSalesInvoicesID
			  AND ReceiptMethodTypeID	= @ReceiptMethodTypeID
			  AND ReceiptMethodTypeID	<> 'Card'
			  AND CompanyID = @CompanyID

		END

		FETCH NEXT FROM PaymentsData INTO	@Amount		, @ReceiptMethodID	, @CardNumber		,
											@CouponID	, @LoyaltyCardID	, @LoyaltyPoints	, @PaymentDate		,
											@CashierID	, @TipAmount

	END

	CLOSE PaymentsData
	DEALLOCATE PaymentsData

	DROP TABLE #PaymentsData

END


-- SQL_STORED_PROCEDURE API_POS_SignDeviceOut

-- =============================================
-- Author:		<Author,Ali Samih,Name>
-- Create date: <Create Date, 3/3/2020,>
-- Description:	<Description, POS,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_SignDeviceOut]		
	@CompanyID		INT				, @UserID			INT				,
	@DeviceType		VARCHAR(250)	, @LanguageID		INT				

AS
BEGIN
	
	DECLARE @Source								VARCHAR(250)
	DECLARE @CashierID							INT
	DECLARE @PosID								INT
	DECLARE @DeviceMacAddress					VARCHAR(250)
	DECLARE @PosLogDeviceType					VARCHAR(250)
	DECLARE @PosLogStatusID						VARCHAR(250)
	DECLARE @ReturnedValue						VARCHAR(250)
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT Top(1)   @CashierID = CashierID,
					@PosLogDeviceType	= DeviceType ,
					@DeviceMacAddress = DeviceMacAddress ,
					@PosLogStatusID = RetailPosLogStatusID,
					@PosID = POSID
		FROM	RetailPosLogs
	WHERE	UserID = @UserID
	AND		DeviceType=@DeviceType 
	AND CompanyID = @CompanyID
	Order By  ID Desc

	SET @Source = 'POS'
	
	IF ISNUll(@PosLogStatusID,'') = 'LogIn'
	BEGIN
		INSERT INTO RetailPosLogs
			(	CompanyID			, RetailPosLogStatusID	, CashierID		,
				PosID				, Date					, DeviceType	,
				DeviceMacAddress	, UserID
			) 
		VALUES        
			(	@CompanyID			, 'LogOut'				, @CashierID	,
				@POSID				, GETDATE()				, @DeviceType	,
				@DeviceMacAddress	, @UserID
			)

		SET @ReturnedValue='Done' 
		Return
	END

	ELSE
	BEGIN
		SET @ErrorMessage	= 'DeviceMacAddress is Empty'
				
		IF @LanguageID = 2
			SET @ErrorMessage	= 'DeviceMacAddress is Empty'

		RAISERROR( @ErrorMessage , 18 , 1)

		RETURN
	END
END


-- SQL_STORED_PROCEDURE API_POS_SignIn

-- =============================================
-- Author:		<Author,Ali Samih,Name>
-- Create date: <Create Date, 2/3/2020,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_SignIn]			
		@UserCode			VARCHAR(250)	, @Password			VARCHAR(250),
		@DeviceType			VARCHAR(250)	, @DeviceCode		VARCHAR(250),
		@LanguageID			INT				
AS
BEGIN
	DECLARE @CompanyID							INT					DECLARE @EmpID								INT
	DECLARE @Source								VARCHAR(250)		DECLARE @CountID							INT
	DECLARE @TIME								DATETIME			DECLARE @ActiveUserID						BIT
	DECLARE @ActiveEmpID						VARCHAR(100)		DECLARE @RetailPosLogStatusID				VARCHAR(50)
	DECLARE @PosLogDeviceType					VARCHAR(250)		DECLARE @PosLogDeviceMacAddress				VARCHAR(250)				
	DECLARE @UserID								INT					DECLARE @RetailUserPOSID					INT
	DECLARE @CashierID							INT					DECLARE @POSID								INT
	DECLARE @CompanyPrefix						VARCHAR(4)			DECLARE @EmpLanguageID						INT
	DECLARE @SDivisionID						INT					DECLARE @SDivisionActive					BIT
	DECLARE @RUserPOSCount						INT
	DECLARE @UserPassword						VARCHAR(250)
	DECLARE @ReturnedValue						INT
	DECLARE @ErrorMessage						VARCHAR(200)


	SET @Source='TrioPOS'

	--- ######### CHECK PASSWORD ##########

	SELECT  @UserID		= SU.ID					,
			@UserPassword =TU.Password			,
			@LanguageID = ISNULL(LanguageID,1)	,
			@ActiveUserID	= Active
		FROM SysUser SU
			INNER JOIN TrioUsers		TU ON TU.ID = SU.ID
	WHERE   SU.UserCode = @UserCode 

	SELECT Top(1) @CompanyID = CompanyID 
		FROM SysUserCompanies
	WHERE UserID = @UserID

	SELECT @CompanyPrefix = CompanyPrefix 
		FROM Sys_CompanyInfo
	WHERE ID = @CompanyID

	IF @UserID IS NOT NULL
	BEGIN 	

		IF @ActiveUserID =	1
		BEGIN
			----CHECK EmpID 
		  	SELECT @EmpID		 =  ID			,
					--@CompanyID	 = EmpCompanyID	,
					@ActiveEmpID = EmpStatusID
				FROM HrEmpTable 
			WHERE UserID		 = @UserID	

			IF ISNULL(@EmpID,0) > 0
			BEGIN
				
				IF @ActiveEmpID = 'On Duty'
				BEGIN

					INSERT INTO TrioUserLogs
							(  Status		, UserID		, ApplicationSource	,
								AppID		, LogInTime		, LogInNote			, 
								LogOutTime	, TriedPassword	
							)
						VALUES 
							( 'LogIn'		, @UserID		, @Source			, 
								NULL		, GETDATE()		, NULL				, 
								NULL		, @Password			
							)
							
						INSERT INTO RetailPosLogs
							( CompanyID			, RetailPosLogStatusID	, CashierID		,
								PosID				, Date					, DeviceType	,
								DeviceMacAddress	, UserID
							) 
						VALUES        
							( @CompanyID		, 'LogIn'				, @CashierID	,
								@POSID			, GETDATE()				, @DeviceType	,
								@DeviceCode	, @UserID
							)

						SELECT	@SDivisionID		=	ID		,
								@SDivisionActive	=	Active	
							FROM SalesDivisionPOS
						WHERE DeviceCode = @DeviceCode
						
						IF ISNULL( @SDivisionID , 0 ) =	0
						BEGIN
							SET @ErrorMessage ='The device is not defined to the sales division, please contact the administrator'

							IF @LanguageID = 2  
								SET @ErrorMessage	= 'الجهاز غير معرف لقسم المبيعات ، يرجى الاتصال بالمسؤول'

							RAISERROR( @ErrorMessage , 18 , 1)
							RETURN
						END

						ELSE IF ISNULL( @SDivisionActive , 0 ) =	0
						BEGIN
							SET @ErrorMessage ='The sales department is inactive , please contact the administrator'

							IF @LanguageID = 2  
								SET @ErrorMessage	= 'قسم المبيعات غير نشط ، يرجى الاتصال بالمسؤول'

							RAISERROR( @ErrorMessage , 18 , 1)
							RETURN
						END

						ELSE 
						BEGIN
							SELECT @RUserPOSCount =COUNT(ID)
								FROM RetailUserPOS
							WHERE	POSID	=	@SDivisionID
							AND		UserID	=	@UserID
							AND		Active	=	1

							IF @RUserPOSCount	=	0
							BEGIN
								SET @ErrorMessage ='User Don''t have permission for this Device , Please contact administrator'

								IF @LanguageID = 2  
									SET @ErrorMessage	= 'المستخدم ليس لديه إذن لهذا الجهاز ، يرجى الاتصال بالمسؤول'

								RAISERROR( @ErrorMessage , 18 , 1)
								RETURN
							END
							ELSE
							BEGIN

								SELECT	@RetailUserposID = ISNULL(RUPOS.ID,0) ,
										@CashierID		 = SDPOS.CashierID	,
										@POSID			 = RUPOS.PosID
									FROM RetailUserPOS RUPOS
										LEFT JOIN SalesDivisionPOS SDPOS on SDPOS.SalesDivisionID=RUPOS.PosID
								WHERE RUPOS.UserID = @UserID 

								IF @UserPassword <> @Password
								BEGIN
						
									INSERT INTO  TrioUserLogs
										(  Status		, UserID		, ApplicationSource	,
											AppID		, LogInTime		, LogInNote			,
											LogOutTime	, TriedPassword	
										)
									VALUES 
										( 'LogIn'		, @UserID		, @Source			, 
											NULL		, GETDATE()		, NULL				, 
											NULL		, @Password		
										) 

									SET @ErrorMessage	= 'Password is not Correct ...'

									IF @LanguageID = 2  
										SET @ErrorMessage	= '...كلمة المرور غير صحيحة'
		
									RAISERROR( @ErrorMessage , 18 , 1)
									RETURN

								END
								ELSE
								BEGIN

									SELECT (SELECT	HET.ID												, @CompanyID			CompanyID		,
													@UserCode								UserCode	, 
													HET.UserID											, SDPOS.ID				PosID			,
													@CompanyPrefix	CompanyPrefix						, RUR.AllowVoid							,
													RUR.OpenCloseFlag									, @LanguageID			LanguageID		,
													IIF( @LanguageID = 1 , fullNameEn , fullNameAr)							AS	fullName		,
													IIF( @LanguageID = 1 , SDPOS.DescriptionEn , SDPOS.DescriptionAr)		AS	SDDescription	,
													IIF( DATALENGTH( HET.Image ) > 307200 , HET.Image , null )				AS	Image			,

													(SELECT TOP( 1)  RP.CompanyID				, RP.CashCustID		, RP.MandatoryTable,RP.Kitchen,
																	 SCI.TaxNumber				, SCI.WebSite		, SCI.CurrencyID,
																	 RP.ServiceChargesProductID	,
																	 IIF(@LanguageID  = 2 , SCI.DescriptionAr , SCI.DescriptionEn)  CompanyDescription,
																	 IIF(@LanguageID  = 2 , IP.DescriptionAr, IP.DescriptionEn)		ServiceDescription,
																	 (Rp.ServiceChargesPercentage/100)								ServiceChargesPercentage,
																	 CONVERT(DECIMAL(18, 6)	, SUM(LTC.TaxPercentage/100))			TaxCode
														FROM     RetailParameter RP
														 Left Join Sys_CompanyInfo SCI on RP.CompanyID = SCI.ID
														 Left Join InvProducts IP on RP.ServiceChargesProductID = IP.ID
														 left Join LedgerTaxGroupCodes LTGC ON  LTGC.TaxGroupID = IP.TaxGroupID AND LTGC.CompanyID=1
														 left Join LedgerTaxCodes LTC ON  LTC.ID = LTGC.TaxCodeID  
														WHERE RP.CompanyID = 1
														Group by  RP.CompanyID, RP.CashCustID, RP.MandatoryTable,RP.Kitchen,SCI.DescriptionAr , SCI.DescriptionEn,
														SCI.TaxNumber,SCI.WebSite,SCI.CurrencyID,Rp.ServiceChargesPercentage  ,RP.ServiceChargesProductID,
														IP.DescriptionAr , IP.DescriptionEn
														FOR JSON PATH
													) ParameterDetails
										FROM HrEmpTable HET 
										LEFT JOIN  RetailUserPOS RUPOS ON RUPOS.UserID =HET.UserID
										LEFT JOIN SalesDivisionPOS SDPOS ON RUPOS.PosID =SDPOS.ID
										LEFT JOIN RetailUserRoles RUR ON RUPOS.UserRoleID =RUR.ID
									WHERE	HET.ID = @EmpID
									AND SDPOS.ID	=@SDivisionID
										--AND HET.CompanyID = @CompanyID
									
										for json path , WITHOUT_ARRAY_WRAPPER ) 
								

								END
								
							END
					END
				END
				ELSE
			
				BEGIN

					SET @ErrorMessage	= 'Employee is not Active,  Please Contact The Support Team'

					IF @LanguageID = 2
						SET @ErrorMessage	= 'الموظف غير مفعل  . الرجاء التواصل مع فريق الدعم'

					RAISERROR( @ErrorMessage , 18 , 1)

					RETURN
				END
			END

			ELSE
			BEGIN

				SET @ErrorMessage	= 'User is not Registered as a Employee,  Please Contact The Support Team'

				IF @LanguageID = 2
					SET @ErrorMessage	= 'المستخدم غير مسجل كموظف . الرجاء التواصل مع فريق الدعم'

				RAISERROR( @ErrorMessage , 18 , 1)

				RETURN

			END
		END

		ELSE
		BEGIN

			SET @ErrorMessage	= 'User is not Active,  Please Contact The Support Team'

			IF @LanguageID = 2
				SET @ErrorMessage	= 'المستخدم غير مفعل  . الرجاء التواصل مع فريق الدعم'

			RAISERROR( @ErrorMessage , 18 , 1)

			RETURN
		END
		
	END
	
	
	ELSE
	BEGIN

		SET @ErrorMessage	= 'User is not Registered ,  Please Contact The Support Team'

		IF @LanguageID = 2
			SET @ErrorMessage	= 'المستخدم غير مسجل  . الرجاء التواصل مع فريق الدعم'

		RAISERROR( @ErrorMessage , 18 , 1)

		RETURN
	END


END



-- SQL_STORED_PROCEDURE API_POS_SignOut

-- =============================================
-- Author:		<Author,Ali Samih,Name>
-- Create date: <Create Date, 3/3/2020,>
-- Description:	<Description, POS,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_SignOut]		
	@CompanyID		INT				, @UserID			INT				,
	@PosID			INT				, @DeviceType		VARCHAR(250)	,
	@DeviceCode		VARCHAR(250)	, @LanguageID		INT				
AS
BEGIN
	
	DECLARE @Source								VARCHAR(250)
	DECLARE @CashierID							INT
	DECLARE @ReturnedValue						VARCHAR(250)

	SELECT	 SDPOS.CashierID	
		FROM RetailUserPOS RUPOS
			LEFT JOIN SalesDivisionPOS SDPOS on SDPOS.SalesDivisionID=RUPOS.PosID
	WHERE  RUPOS.PosID=@PosID
	AND RUPOS.UserID =@UserID
	AND RUPOS.CompanyID = @CompanyID

	SET @Source = 'POS'
	
	INSERT INTO RetailPosLogs
		(	CompanyID			, RetailPosLogStatusID	, CashierID		,
			PosID				, Date					, DeviceType	,
			DeviceMacAddress	, UserID
		) 
	VALUES        
		(	@CompanyID			, 'LogOut'				, @CashierID	,
			@POSID				, GETDATE()				, @DeviceType	,
			@DeviceCode	, @UserID
		)

	SET @ReturnedValue='Done' 
	Return

END


-- SQL_STORED_PROCEDURE API_POS_UserInfo_Check

-- =============================================
-- Author:		<Author,Ali Samih,Name>
-- Create date: <Create Date, 3/3/2020,>
-- Description:	<Description, POS,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_POS_UserInfo_Check]		
	@UserID			INT			, @Password			VARCHAR(250)	,
	@DeviceType		VARCHAR(250), @DeviceMacAddress VARCHAR(250)	,
	@LanguageID		INT				
AS
BEGIN
	
	DECLARE @EmpID								INT						DECLARE @CompanyID							INT						
	DECLARE @RetailPosLogStatusID				VARCHAR(50)				DECLARE @PosLogDeviceType					VARCHAR(250)
	DECLARE @PosLogDeviceMacAddress				VARCHAR(250)			DECLARE @CashierID							INT						
	DECLARE @POSID								INT						DECLARE @CompanyPrefix						VARCHAR(4)
	DECLARE @UserCode							VARCHAR(250)
	DECLARE @Source								VARCHAR(255)
	DECLARE @SYSUserID							INT
	DECLARE @EmpLanguageID						INT
	DECLARE @UserPassword						varchar(250)
	DECLARE @ErrorMassege						VARCHAR(250)
	DECLARE @ReturnedValue						INT
	
	SET @Source = 'POS'
	
	--- ######### CHECK PASSWORD ##########

	SET @EmpID = @UserID

	----CHECK User ID 
	SELECT @SYSUserID = UserID 
		FROM HrEmpTable
	WHERE ID = @EmpID

	SELECT Top(1) @CompanyID = CompanyID 
		FROM SysUserCompanies
	WHERE UserID=@SYSUserID
	
	SELECT	@UserCode = UserCode				,
			@LanguageID =  ISNULL(LanguageID,1)	
		FROM SysUser
	WHERE ID = @SYSUserID

	SELECT @CompanyPrefix = CompanyPrefix 
		FROM Sys_CompanyInfo
	WHERE ID = @CompanyID

	----CHECK User Password
	SELECT @UserPassword	= Password
		FROM  TrioUsers
	WHERE UserCode	 = @UserCode

	IF @UserPassword <> @Password
	BEGIN

		INSERT INTO TrioUserLogs
			(	Status		, UserID		, ApplicationSource	,
				AppID		, LogInTime		, LogInNote			,
				LogOutTime	, TriedPassword	)
		VALUES
			(	'LogIn'		, @UserID		, @Source			,
				NULL		, GETDATE()		, NULL				,
				NULL		, NULL			)

		SET @ErrorMassege	= 'Password is not Correct ...'

		IF @LanguageID = 2  
			SET @ErrorMassege	= '...كلمة المرور غير صحيحة'
		
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN

	END
	ELSE IF @Password = @UserPassword
	BEGIN

		SELECT	@CashierID		 = SDPOS.CashierID	,
				@POSID			 = RUPOS.PosID
			FROM RetailUserPOS RUPOS
				LEFT JOIN SalesDivisionPOS SDPOS on SDPOS.SalesDivisionID=RUPOS.PosID
		WHERE RUPOS.UserID = @SYSUserID 

		SELECT TOP(1)	@RetailPosLogStatusID = RetailPosLogStatusID		
			FROM  RetailPosLogs
		WHERE	UserID = @SYSUserID
			AND	@DeviceType = DeviceType	
			AND	POSID  = @POSID	
		Order By  ID Desc

		IF ISNULL(@RetailPosLogStatusID,'') = 'LogOut' 
		BEGIN
			SET @ErrorMassege	= 'LogOut 50'

			IF @LanguageID = 2  
				SET @ErrorMassege	= '50 تسجيل الخروج'

			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
								
		END

		ELSE
		BEGIN 

			SELECT TOP(1)	@RetailPosLogStatusID = RetailPosLogStatusID		
				FROM  RetailPosLogs
			WHERE	UserID = @SYSUserID
				AND	@DeviceType <> DeviceType	
				AND	POSID  = @POSID	
			Order By  ID Desc

			IF ISNULL(@RetailPosLogStatusID,'') = 'LogIn' 
			BEGIN
				SET @ErrorMassege	= 'LogOut 50'

				IF @LanguageID = 2  
					SET @ErrorMassege	= '50 تسجيل الخروج'

				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
								
			END
		END	

		SELECT	HET.ID																			,
				@CompanyID														CompanyID		,
				IIF( @LanguageID = 1 , fullNameEn , fullNameAr)					fullName		,
				HET.UserID														UserID			,
				RUPOS.PosID														PosID			, 
				IIF( @LanguageID = 1, SDPOS.DescriptionEn, SDPOS.DescriptionAr)	SDDescription	,
				@CompanyPrefix													CompanyPrefix	,
				RUR.AllowVoid													AllowVoid		,
				RUR.OpenCloseFlag												OpenCloseFlag	,
				@LanguageID LanguageID															,
				IIF(DATALENGTH(HET.Image)>307200 ,HET.Image,null)				Image
			FROM HrEmpTable HET 
			LEFT JOIN  RetailUserPOS RUPOS ON RUPOS.UserID =HET.UserID
			LEFT JOIN SalesDivisionPOS SDPOS ON RUPOS.PosID =SDPOS.ID
			LEFT JOIN RetailUserRoles RUR ON RUPOS.UserRoleID =RUR.ID
		WHERE	HET.ID = @EmpID 
			AND HET.CompanyID = @CompanyID
			AND RUPOS.DefaultRecord =1
		RETURN

	END

END


-- SQL_STORED_PROCEDURE API_RemoveFromCart

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_RemoveFromCart]	 @CompanyID INT, @LanguageID  INT, @UserID INT, @OrderID  INT, @ProductID INT, @Qty  INT
AS
BEGIN
	DECLARE @CustID				INT
	DECLARE @SalesOrderID		INT
	DECLARE @ProductQty			INT


	------- FETCH THE INVOICE FOR THIS USER
	SELECT @SalesOrderID = ID
		FROM SalesOrders 
	WHERE SalesOrderStatusID	= 'Created'
	AND CustID					= (	SELECT ReferenceID
										FROM GenUsers
									WHERE ID					= @UserID
									  AND UserReferenceTypeID	= 'Customers')
	AND CreatedSource			= 'TrioPlaza'
	AND CompanyID				= @CompanyID 

	------- FETCH QTY FOR THE SELECTED PRODUCT
	SELECT @ProductQty		= Qty
		FROM  SalesOrderTrans
	WHERE SalesOrderID	 = @SalesOrderID
	AND ProductID		 = @ProductID

	IF ISNULL(@Qty,0)=0 
	BEGIN
		SET @Qty = 1
	END

	IF @ProductQty >1 
	BEGIN

		UPDATE SalesOrderTrans
			SET Qty =  Qty - @Qty 
		WHERE SalesOrderID = @SalesOrderID
		AND ProductID = @ProductID

		EXECUTE [dbo].[SalesOrders_Create] NULL , @SalesOrderID , @CompanyID , @UserID, @LanguageID
	END

	IF @ProductQty = 1
	BEGIN
		DELETE FROM SalesOrderTrans 
		WHERE SalesOrderID	= @SalesOrderID
		AND ProductID		= @ProductID

		EXECUTE [dbo].[SalesOrders_Create] NULL , @SalesOrderID , @CompanyID , @UserID, @LanguageID
	END
END



-- SQL_STORED_PROCEDURE API_Request

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_Request]	@UserID	INT, @ServiceID	INT , @Date DATETIME
AS
BEGIN
	DECLARE @Count								INT
	DECLARE @GetDate							DATETIME


	SET @Date = GETDATE()

	INSERT INTO ZaRequests
	( UserID, ServiceID, RequestedDate,  CreatedDate)

	VALUES
	( @UserID, @ServiceID, @Date,  @GetDate)




END



-- SQL_STORED_PROCEDURE API_ResetPassword


--CompanyID, LanguageID, UserID, UserName, Mobile, Email
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ResetPassword]
		@CompanyID		INT				, @LanguageID		INT				, 	
		@UserID			INT				, @NewPassword	VARCHAR(250)					
AS
BEGIN
	
	UPDATE GenUsers
		SET	 Password = @NewPassword
	WHERE ID					= @UserID
	  AND UserReferenceTypeID	= 'Customers'
	

	SELECT 'Updated Successfully '
	RETURN 
		
END



-- SQL_STORED_PROCEDURE API_ResetPasswordSendSMSCode

--CompanyID, LanguageID, UserID, UserName, Mobile, Email
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ResetPasswordSendSMSCode]
		@CompanyID		INT , @LanguageID	INT, @Mobile		VARCHAR(250)	, @CountryCode	VARCHAR(250)
AS
BEGIN
	DECLARE @UserID						INT
	DECLARE @ErrorMessage				VARCHAR(100)
	DECLARE @SentSMSDate				DATETIME
	DECLARE @SentSMSCode				VARCHAR(100)
	DECLARE @APIURL						VARCHAR(MAX)
	DECLARE @APIURL1					VARCHAR(MAX)
	DECLARE @APIURL2					VARCHAR(MAX)
	DECLARE @SMSCode					VARCHAR(MAX)
	DECLARE @ReturResponse				varchar(max)
	DECLARE @UserName					varchar(500)	

	IF ISNULL(@Mobile , '') = '' 
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'يرجى ادخال رقم الموبايل الخاص بك  ' 
		ELSE
			SET @ErrorMessage = 'Please Enter Your Mobile ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	
	SELECT @UserID		= ID		,
		   @UserName	= UserName
		FROM  GenUsers
	WHERE Mobile = @Mobile
	
	IF 	ISNULL(@UserID,0) > 0
	BEGIN
		SELECT  @SentSMSDate	= SentSMSDate	,
				@SentSMSCode	= SentSMSCode
			FROM  GenUsers
		WHERE ID					= @UserID 
		  AND UserReferenceTypeID	= 'Customers'

		SET @SMSCode	 = (SELECT SUBSTRING( CONVERT(varchar(255), NEWID()), 0, 5))
		SET @SentSMSCode = @SMSCode
		SET @SentSMSDate = (SELECT GETDATE())

		SELECT @UserID AS UserID , @SentSMSCode AS SMSCode ,
			 'Your recent request to reset your Siniora password, Use your Code :' AS SMSBody
		INTO #SMSUserCode
		
		
		EXECUTE SysOtpLogs_CreateAutomatic
		 @CompanyID		, 'Created'		, 'SysAPI'		, 
		 128			, 'Customer'	, @UserName		, 
		 @UserID		, @SentSMSDate	, @Mobile		, 
		 @SentSMSCode	, Null			, Null
		
		SELECT * FROM  #SMSUserCode

		DROP TABLE #SMSUserCode 
		
	END
	ELSE 
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'انت غير مسجل ، يرجى المحاولة مرة اخرى او قم بالتسجيل  ' 
		ELSE
			SET @ErrorMessage = 'You Are Not Registered, Try Again or Signup  ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE API_ResetPasswordSubmitSMSCode


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ResetPasswordSubmitSMSCode]
		@CompanyID		INT				, @LanguageID		INT	, @Code				VARCHAR(250) , @UserID INT
AS
BEGIN
	DECLARE @ErrorMessage				VARCHAR(100)
	DECLARE @SentSMSDate				DATETIME
	DECLARE @SentSMSCode				VARCHAR(100)

	IF ISNULL(@UserID ,0) = 0
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'حدث خلل عند الوصول لبياناتك ، يرجى المحاولة مرة اخرى  ' 
		ELSE
			SET @ErrorMessage = 'There is an Error while Connecting to your data, Please Try Again' 
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	IF ISNULL(@Code ,'') = ''
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'يرجى ادخال الكود المرسل  ' 
			
		ELSE
			SET @ErrorMessage = 'Please Enter The Code ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	ELSE 
	BEGIN
		SELECT  @SentSMSDate	= SentSMSDate	,
				@SentSMSCode	= SentSMSCode
			FROM  GenUsers
		WHERE ID					= @UserID 
		  AND UserReferenceTypeID	= 'Customers'

		IF ISNULL(@SentSMSCode , '') ='' 
		BEGIN 
			IF @LanguageID = 2
				SET @ErrorMessage = 'حدث خطأ بالكود الذي تم ارساله ، يرجى ارسال كود اخر  ' 	
			ELSE
				SET @ErrorMessage = 'There is an Error Of Code that Sent to you , Please send anouther Code  ' 
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
		END 
		ELSE
		IF @SentSMSCode = @Code
		BEGIN 
			SELECT 1
			Return
		END
		IF @SentSMSCode <> @Code
		BEGIN 
			IF @LanguageID = 2
				SET @ErrorMessage = 'الكود المدخل خاطىء  ' 	
			ELSE
				SET @ErrorMessage = 'The Code You Entered is Wrong ' 
		END  
	END	
END



-- SQL_STORED_PROCEDURE API_SaveServiceLocation

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_SaveServiceLocation]  @UserID INT,  @Description varchar(250) ,
												 @Latitude DECIMAL(18,6) ,
												 @Longitude DECIMAL(18,6), @zoom DECIMAL(18,6) ,
												 @ServiceID INT ,@UserServiceID	INT
AS
BEGIN
	DECLARE @MapUrl								varchar(MAX)
	DECLARE @UserLocationID						INT	



	IF ISNULL(@Latitude,0)<> 0 AND ISNULL(@Longitude,0)<> 0
	BEGIN

	
	
		SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'


		INSERT INTO ZaUserServiceLocations
		(  CompanyID		, UserID,															
		 ServiceID	, Description	,MapUrl	,UserServiceID	 )

		VALUES	
		(1				, @UserID			, 
		@ServiceID	, @Description	,@MapUrl ,@UserServiceID													 )
		 
		

	END
END



-- SQL_STORED_PROCEDURE API_SaveUserLocation

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_SaveUserLocation]	@CompanyID			INT				, @LocationID			INT				, @UserID		INT				, 
												@Description		varchar(250)	, @MapUrlDescription	varchar(MAX)	, @Latitude		DECIMAL(18,6)	,
												@Longitude			DECIMAL(18,6)	, @zoom					DECIMAL(18,6)	,
												@DefaultLocation	BIT				, @DeliveryAddressID	INT
AS
BEGIN
	DECLARE @MapUrl								varchar(MAX)
	DECLARE @Return								varchar(MAX)
	DECLARE @UserLocationID						INT	
	DECLARE @MinimumInvoice						DECIMAL(18,6)	
	DECLARE @DeliveryFee						DECIMAL(18,6)	
	DECLARE @Duration							varchar(250)
	DECLARE @DeliveryAddressDescription			varchar(250)
	
	
	IF ISNULL(@Latitude,0)<>0 AND ISNULL(@Longitude,0)<>0 AND ISNULL(@zoom,0)<>0 
	BEGIN
		SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	END
	
	IF ISNULL(@DeliveryAddressID,0) = 0 
	BEGIN
		SET @DeliveryAddressID = (SELECT Top (1) ID FROM RetailSalesDeliveryAddresses)
	END  

	IF ISNULL(@LocationID,0)=0
	BEGIN 
		INSERT INTO CustLocations
		(CompanyID			, CustID																						,
		 DescriptionEn		, DescriptionAr		, MapUrl			, DefaultLocation										,
		 MapUrlDescription	, DeliveryAddressID																				)
		VALUES	
		(@CompanyID			, (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')	, 
		 @Description		, @Description		, @MapUrl			,Convert(BIT,@DefaultLocation)							,
		 @MapUrlDescription	, @DeliveryAddressID																			)
		 
		SET @UserLocationID = SCOPE_IDENTITY()
		
		SELECT @MinimumInvoice				= MinimumInvoiceAmountForFreeDelivery , 
			   @DeliveryFee					= DeliveryFeesAmount				, 
			   @Duration					= DeliveryDuration					,
			   @DeliveryAddressDescription	= DescriptionEn
			FROM RetailSalesDeliveryAddresses
		WHERE ID = @DeliveryAddressID

		IF ISNULL(CONVERT(BIT,@DefaultLocation),0) = 1
		BEGIN
			UPDATE CustLocations
				SET DefaultLocation		= 0		
			WHERE CustID = (SELECT ID FROM CustTable WHERE CustUserID = @UserID )
			AND ID <> @UserLocationID  
		END 

		SET @Return = 'LocationID:'+Convert(VARCHAR(20),ISNULL(@UserLocationID,0))+ ';' +'DeliveryAddressID:' +Convert(VARCHAR(20),ISNULL(@DeliveryAddressID,0))
					+ ';' + 'MinimumInvoiceAmountForFreeDelivery:' + Convert(VARCHAR(20),ISNULL(@MinimumInvoice,0))
					+';' + 'DeliveryFeesAmount:' +Convert(VARCHAR(20), ISNULL(@DeliveryFee,0))
					+ ';'+ 'Duration:' + ISNULL(@Duration,'') + ';' + 'DeliveryAddress:' + ISNULL(@DeliveryAddressDescription,'') 
		SELECT @Return
		RETURN
	END

	ELSE IF ISNULL(@LocationID,0) > 0
	BEGIN
		IF ISNULL(@Description,'') <> ''
		BEGIN
			UPDATE CustLocations
				SET DescriptionEn		= @Description			,
					DescriptionAr		= @Description			
			WHERE CustID = (SELECT ID FROM CustTable WHERE CustUserID = @UserID )
			AND ID = @LocationID 
		END
		IF ISNULL(@MapUrl,'') <> ''
		BEGIN
			UPDATE CustLocations
				SET MapUrl				= @MapUrl				
			WHERE CustID = (SELECT ID FROM CustTable WHERE CustUserID = @UserID )
			AND ID = @LocationID 
		END
		IF ISNULL(CONVERT(BIT,@DefaultLocation),0) = 1
		BEGIN
			UPDATE CustLocations
				SET DefaultLocation		= 0		
			WHERE CustID = (SELECT ID FROM CustTable WHERE CustUserID = @UserID )

			UPDATE CustLocations
				SET DefaultLocation		= 1		
			WHERE CustID = (SELECT ID FROM CustTable WHERE CustUserID = @UserID )
			AND ID = @LocationID 
		END
		ELSE IF ISNULL(CONVERT(BIT,@DefaultLocation),0) =0
		BEGIN
			UPDATE CustLocations
				SET DefaultLocation		= 0		
			WHERE CustID = (SELECT ID FROM CustTable WHERE CustUserID = @UserID )
			AND ID = @LocationID 
		END
		IF ISNULL(@MapUrlDescription,'') <> ''
		BEGIN
			UPDATE CustLocations
				SET MapUrlDescription	= @MapUrlDescription	
			WHERE CustID = (SELECT ID FROM CustTable WHERE CustUserID = @UserID )
			AND ID = @LocationID 
		END
		IF ISNULL(@DeliveryAddressID,0) <> 0
		BEGIN
			UPDATE CustLocations
				SET	DeliveryAddressID	= @DeliveryAddressID
			WHERE CustID = (SELECT ID FROM CustTable WHERE CustUserID = @UserID )
			AND ID = @LocationID 
		END
	END
END



-- SQL_STORED_PROCEDURE API_SetDefaultLocation

-- =============================================
-- Author:		<MARWA,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_SetDefaultLocation]	@CompanyID			INT, @UserID				INT, @LanguageID			INT, 
													@LocationID		INT, @DefaultLocation		BIT
AS
BEGIN
	DECLARE @Count								INT
	DECLARE @CustID								INT
	
	SELECT @CustID = ID 
		FROM CustTable
	WHERE ID = (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')
	
	IF ISNULL(CONVERT(BIT,@DefaultLocation),0) = 1
	BEGIN
		UPDATE CustLocations
			SET DefaultLocation		= 0		
		WHERE CustID = @CustID

		UPDATE CustLocations
			SET DefaultLocation		= 1		
		WHERE CustID = @CustID
		AND ID = @LocationID 
	END
	ELSE IF ISNULL(CONVERT(BIT,@DefaultLocation),0) =0
	BEGIN
		UPDATE CustLocations
			SET DefaultLocation		= 0		
		WHERE CustID = @CustID
		AND ID = @LocationID 
	END
END



-- SQL_STORED_PROCEDURE API_SetMerchandisingNotificationsSeen
-- =============================================
-- Author:		<MARWA,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_SetMerchandisingNotificationsSeen] 
	@CompanyID INT , @UserID INT 
AS
BEGIN
	
	
		UPDATE SalesMerchandisingTrans
			SET SalesMerchandisingTransStatusID = 'Seen'	
		WHERE CustID IN (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')
		AND SalesMerchandisingTransStatusID = 'New'
	
END



-- SQL_STORED_PROCEDURE API_SetNotificationsSeen


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_SetNotificationsSeen]	 @CompanyID INT, @LanguageID	INT, @UserID INT , @NotificationID INT
AS
BEGIN
	DECLARE @LastNottificationDate		DATETIME 

	SELECT @LastNottificationDate = CONVERT(DATE,CreatedDate) 
		FROM ManagAnnouncementUsers
	WHERE ID = @NotificationID 


	IF ISNULL(@UserID,0) > 0 
	BEGIN 
		UPDATE ManagAnnouncementUsers
			SET AnnouncementStatusID = 'Seen'
		WHERE CONVERT(DATE,CreatedDate) < @LastNottificationDate
		AND CustUserID = @UserID
	END

END



-- SQL_STORED_PROCEDURE API_SignUpSendSMSCode

--CompanyID, LanguageID, UserID, UserName, Mobile, Email
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_SignUpSendSMSCode]
		@CompanyID		INT , @LanguageID	INT, @Mobile		VARCHAR(250)	, @CountryCode	VARCHAR(250)
AS
BEGIN
	DECLARE @UserID						INT
	DECLARE @ErrorMessage				VARCHAR(100)
	DECLARE @SentSMSDate				DATETIME
	DECLARE @SentSMSCode				VARCHAR(100)
	DECLARE @APIURL						VARCHAR(MAX)
	DECLARE @SMSCode					VARCHAR(MAX)
	DECLARE @ReturResponse				varchar(max)

	
	IF ISNULL(@Mobile , '') = '' 
	BEGIN
		IF @LanguageID = 2
			SET @ErrorMessage = 'يرجى ادخال رقم الموبايل الخاص بك  ' 
		ELSE
			SET @ErrorMessage = 'Please Enter Your Mobile ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	ELSE 
	BEGIN
		SET @SMSCode	 = (SELECT SUBSTRING( CONVERT(varchar(255), NEWID()), 0, 5))
		SET @SentSMSCode = @SMSCode
		SET @SentSMSDate = (SELECT GETDATE())

		SELECT  @SentSMSCode AS SMSCode ,
			 'Your recent request to create an account at Siniora, Use your Code :' AS SMSBody
		INTO #SMSUserCode

		EXECUTE SysOtpLogs_CreateAutomatic
		 @CompanyID		, 'Created'		, 'SysAPI'		, 
		 85				, 'Customer'	, ''			, 
		 Null			, @SentSMSDate	, @Mobile		, 
		 @SentSMSCode	, Null			,Null			,
		 Null			, Null

		SELECT * FROM  #SMSUserCode

		DROP TABLE #SMSUserCode 
	END	
END



-- SQL_STORED_PROCEDURE API_SubmitMerchandising
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_SubmitMerchandising] 
	@CompanyID INT , @UserID INT , @LanguageID	INT,  @MerchandisingNotificationID	INT , @Comment	NVARCHAR(MAX) , @Image varbinary(MAX)
AS
BEGIN
	DECLARE @SalesMerchandisingTransID		INT 
	
	
	SELECT @SalesMerchandisingTransID = ID	
		FROM SalesMerchandisingTrans
	WHERE SalesMerchandisingID = @MerchandisingNotificationID
	AND CustID IN (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')
		
	INSERT INTO SysAttachments
	( MenuID		, RecordID						, CategoryID	, Description			, FileName	, FilePath	, 
	 AttachmentFile	, UrlLink						, CreatedBy		, CreatedDate			, SupportID	, Password	, 
	 ApplicationID	, DeletedFlag					, DeletedDate													)
	 VALUES
	 ( 26606		, @SalesMerchandisingTransID	, 3				, 'Image'				, NULL		, NULL		, 
	 @Image			, null							, @UserID		, (SELECT GETDATE())	, NULL		, NULL		, 
	 1147000001		, 0								, NULL															)

	UPDATE SalesMerchandisingTrans
		SET Comment							= @Comment ,
			SalesMerchandisingTransStatusID = 'InProcess'	
	WHERE ID = @SalesMerchandisingTransID

END



-- SQL_STORED_PROCEDURE Api_SubmitReport
CREATE Procedure Api_SubmitReport

	 @CompanyID				INT					,@LanguageID		INT			         ,@Name		            nvarchar(250)	,
	 @DateOfBirth			date				,@Weight			decimal(18, 3)		 ,@Height	            decimal(18, 3)	,
	 @Gender				bit					,@DrugsName		    nvarchar(250)	     ,@SusManufAndBatchNo   nvarchar(250)   ,
	 @SusStartDate			date				,@SusDoseRoute		decimal(18, 3)       ,@SusPurposeOfUse      nvarchar(250)   ,
	 @ConManufAndBatchNo    nvarchar(250)		,@ConStartDate		date                 ,@ConEndDate           date            ,
	 @ConDoseRoute          decimal(18, 3)		,@ConPurposeOfUse	nvarchar(250)        ,@Adverse1             nvarchar(MAX)   ,
	 @Adverse2              nvarchar(MAX)       ,@DateEventStarted  date                 ,@DateEventEnd         date            ,
	 @ActionTaken           int					,@OutcomeOfADR      int					 ,@SeriousnessOfADR		int				,
	 @ReporterName			nvarchar(250)		,@ReporterAddress   nvarchar(250)		 ,@ReporterDate			date			,
	 @ReporterEmail         nvarchar(250)		,@ReporterPhone     nvarchar(250)		 ,@ReporterSignature	nvarchar(250)

	 AS


BEGIN
	

	INSERT INTO CustAdrReport
	(CompanyID				,LanguageID			,Name				,DateOfBirth			,Weight					,Height		
	,Gender					,DrugsName			,SusManufAndBatchNo	,SusStartDate			,SusDoseRoute			,SusPurposeOfUse		
	,ConManufAndBatchNo		,ConStartDate		,ConEndDate			,ConDoseRoute			,ConPurposeOfUse		,Adverse1				
	,Adverse2				,DateEventStarted	,DateEventEnd		,ActionTaken			,OutcomeOfADR			,SeriousnessOfADR		
	,ReporterName			,ReporterAddress	,ReporterDate		,ReporterEmail		    ,ReporterPhone		    ,ReporterSignature)
     VALUES
	 (@CompanyID			, @LanguageID		,@Name				,@DateOfBirth			,@Weight				,@Height		
	 ,@Gender				,@DrugsName			,@SusManufAndBatchNo,@SusStartDate			,@SusDoseRoute			,@SusPurposeOfUse
	 ,@ConManufAndBatchNo	,@ConStartDate		,@ConEndDate		,@ConDoseRoute			,@ConPurposeOfUse		,@Adverse1
	 ,@Adverse2				,@DateEventStarted	,@DateEventEnd		,@ActionTaken			,@OutcomeOfADR			,@SeriousnessOfADR	
	 ,@ReporterName			,@ReporterAddress	,@ReporterDate		,@ReporterEmail			,@ReporterPhone			,@ReporterSignature )




END


-- SQL_STORED_PROCEDURE Api_Subscription
create Procedure [dbo].[Api_Subscription]

		@CompanyID				INT					    ,@LanguageID			INT				,@ID			INT				
	   ,@StartDate		       datetime					,@UserID				INT

AS	
BEGIN
			INSERT INTO dbo.GymSubscription
			(CompanyID        ,SubscriptionTypeID         ,StartDate		,CustID  )
					
			VALUES

			(@CompanyID		  ,@ID						 ,@StartDate		,@UserID )


END


-- SQL_STORED_PROCEDURE API_ToggleFavorite

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_ToggleFavorite]	  @CompanyID INT, @LanguageID	INT, @UserID INT,  @ProductID INT
AS
BEGIN
	DECLARE @Count					INT 
	DECLARE @DescriptionEn			VARCHAR(50)
	DECLARE @DescriptionAr			VARCHAR(50)
	DECLARE @Date					DATETIME

	SELECT @DescriptionEn	 = DescriptionEn , 
		   @DescriptionAr	 = DescriptionAr
		FROM InvProducts
	WHERE ID = @ProductID

	SET @Date = GETDATE()

	IF ISNULL(@UserID,0) > 0 
	BEGIN
		SELECT @Count = COUNT(ID) 
			FROM InvUserProducts
		WHERE  CustUserID	= @UserID
		AND ProductID		= @ProductID
		AND Type			= 'Favorite'
		AND CompanyID		= @CompanyID

		----- REMOVE FROM FAVOURIT 
		IF @Count > 0
		BEGIN
			DELETE FROM InvUserProducts
				WHERE CustUserID	= @UserID
				AND ProductID		= @ProductID
				AND Type			= 'Favorite'
				AND CompanyID		= @CompanyID
		END 	
		----- ADD TO FAVOURIT
		IF @COUNT = 0
		BEGIN 
			INSERT INTO InvUserProducts 
			( CompanyID		, DescriptionEn		, DescriptionAr		, Type			, CustUserID	, ProductID		, CreatedDate	)
			VALUES 
			( @CompanyID	, @DescriptionEn	, @DescriptionAr	, 'Favorite'	, @UserID		 , @ProductID	, @Date			)
		END
	END
END



-- SQL_STORED_PROCEDURE API_TraklinkNew
CREATE PROCEDURE [dbo].[API_TraklinkNew]
	@CustName					NVARCHAR(250)	,
	@Telephone					VARCHAR(250)	, @Mobile			VARCHAR(50)		,
	@SimSN						VARCHAR(250)	, @SimNumber		VARCHAR(250)	,
	@SimPrice					DECIMAL(18,6)	, @MachineNumber	VARCHAR(250)	,
	@RegistrationNumber			VARCHAR(250)	,
	@WizardSalesQuotationID		INT				, @SimPackageID		VARCHAR(250)	,
	@SimInstallStatusID			VARCHAR(250)	, @CustZainID		INT

AS
BEGIN

	DECLARE @SubscriptionContractWizardID	INT					DECLARE @CompanyID						INT
	DECLARE @UserID							INT					DECLARE @LanguageID						INT
	DECLARE @AccountTypeID					VARCHAR(250)		DECLARE @CustGroupID					INT
	DECLARE @LeadSourceID					INT					DECLARE @TaxGroupID						INT
	DECLARE @PaymentTermID					INT					DECLARE @CustID							INT
	DECLARE @SalesQuotationID				INT					DECLARE @ContractTypeID					INT
	DECLARE @TransDate						DATETIME			DECLARE @PeriodTypeID					VARCHAR(250)
	DECLARE @PlanTypeID						INT
	DECLARE @SalesDivisionID				INT					DECLARE @SalesManID						INT
	DECLARE @SimCardOwnerID					VARCHAR(250)		DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @SimProviderID					VARCHAR(250)		DECLARE @SimStatusID					VARCHAR(250)
	DECLARE @ActivationDate					DATETIME			DECLARE @PackageTypeID					VARCHAR(250)
	DECLARE @CreatedDate					DATETIME			DECLARE @CRMAccountID					INT

	DECLARE @DescriptionEn					NVARCHAR(250)		DECLARE @DescriptionAr					NVARCHAR(250)

	DECLARE @AccountManagerID				INT

	DECLARE @CustPostingProfileID			INT					DECLARE @LegalName						VARCHAR(250)

	DECLARE @CountryDialingCodes			VARCHAR(50)			DECLARE @ContractWizardTransID			INT

	DECLARE @TransCount						INT					DECLARE @ErrorMessage					VARCHAR(250)

	SET @CompanyID			= 1
	SET @UserID				= 1
	SET @LanguageID			= 1
	SET @AccountTypeID		= 'Customer'
	SET @CustGroupID		= 8
	SET @PaymentTermID		= 2
	SET @LeadSourceID		= 10
	SET @CustID				= 1
	SET @PlanTypeID			= 2
	SET @SimCardOwnerID		= 'CustSim'
	SET @SimProviderID		= 'Zain'
	SET @SimStatusID		= 'Activated'
	SET @ActivationDate		= GETDATE()
	SET @CreatedDate		= GETDATE()
	SET @TaxGroupID			= 2

	IF @Mobile		NOT IN (	SELECT Mobile
									FROM CRMAccounts )
	AND @CustName	NOT LIKE '%' + (	SELECT DescriptionEn
											FROM CRMAccounts )	+ '%'
	AND @CustName	NOT LIKE '%' + (	SELECT DescriptionEn
											FROM CustTable )	+ '%'
	BEGIN

		INSERT INTO CRMAccounts
			(	CompanyID			, AccountTypeID				, DescriptionEn			, DescriptionAr				,
				ParentID			, PartnerID					, CustID				, CustGroupID				,
				TaxGroupID			, PaymentTermID				, IndustryID			, CountryID					,
				CityID				, SuburbID					, RegistrationNumber	, RegistrationCityOfIssue	,
				AccountManagerID	, LeadSourceID				, CompetitorID			, Telephone					,
				Mobile				, Fax						, WebSite				, Address					,
				Location			, LastActivityStatusID		, CreatedUser			, CreatedDate				,
				Region				, Note						)

		VALUES
			(	@CompanyID			, @AccountTypeID			, @CustName				, @CustName					,
				NULL				, NULL						, NULL					, @CustGroupID				,
				@TaxGroupID			, @PaymentTermID			, NULL					, NULL						,
				NULL				, NULL						, @RegistrationNumber	, NULL						,
				@AccountManagerID	, @LeadSourceID				, NULL					, NULL						,
				@Mobile				, NULL						, NULL					, NULL						,
				NULL				, NULL						, @UserID				, @CreatedDate				, 
				NULL 				, NULL						)

		SET @CRMAccountID = SCOPE_IDENTITY()

		EXECUTE CRMAccounts_Create NULL , @CRMAccountID , @CompanyID , @UserID , @LanguageID

		BEGIN

			SET @TransDate = GETDATE()

			SELECT @SalesQuotationID = SalesQuotationID
				FROM SubscriptionWizardSalesQuotations
			WHERE ID = @WizardSalesQuotationID

			SELECT	@CurrencyID			= CurrencyID		,
					@DescriptionEn		= DescriptionEn		, @DescriptionAr	= DescriptionAr		,
					@SalesDivisionID	= SalesDivisionID	, @SalesManID		= SalesManID		,
					@PeriodTypeID		= PeriodTypeID		, @PackageTypeID	= PackageTypeID		,
					@ContractTypeID		= ContractTypeID
				FROM SalesQuotations
			WHERE ID = @SalesQuotationID

			INSERT INTO SubscriptionContractWizard
				(	CompanyID			, Code						, TransDate				, TransStatusID				, 
					CustID				, WizardSalesQuotationID	, SalesQuotationID		, 
					DescriptionEn		, DescriptionAr				, ContractTypeID		, PackageTypeID				, 
					PeriodTypeID		, PlanTypeID				, PlanTypeValue			, DemoFlag					, 
					ValidDemoDate		, SalesDivisionID			, SalesManID			, CurrencyID				, 
					SimCardOwnerID		, SimProviderID				, SimStatusID			, SimInstallStatusID		, 
					ActivationDate		, SimPackageID				, SimPeriodTypeID		, 
					CreatedUser			, CreatedDate				, PostedUser			, PostedDate				, Note	)

			VALUES
				(	@CompanyID			, '****'					, @TransDate			, 'Created'					,
					@CustID				, @WizardSalesQuotationID	, @SalesQuotationID		, 
					@DescriptionEn		, @DescriptionAr			, @ContractTypeID		, @PackageTypeID			,	
					@PeriodTypeID		, @PlanTypeID				, NULL					, 0							,
					NULL				, @SalesDivisionID			, @SalesManID			, @CurrencyID				,
					@SimCardOwnerID		, @SimProviderID			, @SimStatusID			, @SimInstallStatusID		,
					@ActivationDate		, @SimPackageID				, NULL					, 
					@UserID				, @CreatedDate				, NULL					, NULL						, NULL	)

			SET @SubscriptionContractWizardID = SCOPE_IDENTITY()

			EXECUTE SubscriptionContractWizard_Create NULL , @SubscriptionContractWizardID , @CompanyID , @UserID , @LanguageID

			SELECT @CountryDialingCodes = CountryDialingCodes
				FROM Sys_CompanyInfo
			WHERE ID = @CompanyID

			SET @CountryDialingCodes = ISNULL(@CountryDialingCodes , '')

			INSERT INTO SubscriptionContractWizardSimCard
				(	CompanyID			, ContractWizardID				, ContractWizardTransID		,
					DuplicateFlag		, AllowDuplicate				,
					CustID				, AccountID						, SimCardOwnerID			,
					SimProviderID		, SimStatusID					, SimSN						,
					SimNumber			,
					ActivationDate		, TerminationDate				, SimInstallStatusID		,
					SimPrice			, SimPackageID					, SimPeriodTypeID			,
					MachineNumber		, CustName						, Telephone					, Mobile	)

			VALUES
				(	@CompanyID			, @SubscriptionContractWizardID	, NULL						,
					0					, 0								,
					NULL				, NULL							, @SimCardOwnerID			,
					@SimProviderID		, @SimStatusID					, @SimSN					,
					@CountryDialingCodes + SUBSTRING(@SimNumber, LEN(@SimNumber) - 8 , IIF(LEN(@SimNumber) > 9 , 9 , LEN(@SimNumber)))	, -- هنا دمج الرقم مع 00962
					@ActivationDate		, NULL							, @SimInstallStatusID		,
					@SimPrice			, @SimPackageID					, NULL						,
					@MachineNumber		, @CustName						, @Telephone				, @Mobile	)

			DECLARE SubscriptionContractWizardSimCard CURSOR FOR 
				SELECT CustName , ISNULL(Telephone , '') , ISNULL(Mobile , '')
					FROM SubscriptionContractWizardSimCard
						WHERE ContractWizardID = @SubscriptionContractWizardID
							GROUP BY CustName , Telephone , Mobile
		
			OPEN SubscriptionContractWizardSimCard
			FETCH NEXT FROM SubscriptionContractWizardSimCard INTO @CustName, @Telephone , @Mobile

			WHILE @@FETCH_STATUS = 0 
			BEGIN
		
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM SubscriptionContractWizardSimCard A
				WHERE ContractWizardID = @SubscriptionContractWizardID
				  AND EXISTS ( SELECT 1 FROM SubscriptionContractWizardSimCard B 
								WHERE A.SimNumber			= B.SimNumber 
								  AND A.SimProviderID		= B.SimProviderID 
								  AND A.ID					<> B.ID
								  AND A.ContractWizardID	= @SubscriptionContractWizardID)
	
				IF ISNULL(@TransCount, 0) > 1
				BEGIN

					SET @ErrorMessage	= 'There is Duplicate Sim Number'
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@CustName , '') = ''
					SET @CustName = NULL

				IF ISNULL(@Mobile , '') = ''
					SET @Mobile = NULL

				IF ISNULL(@Telephone , '') = ''
					SET @Telephone = NULL

				SET @DescriptionEn	= @CustName
				SET @DescriptionAr	= @CustName
				SET @CustID			= NULL
				SET @CRMAccountID	= NULL

				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM CustTable
				WHERE ( @CustName			IS NOT NULL
						AND DescriptionEn	LIKE '%' + @CustName	+ '%')
				  OR ( @CustName			IS NOT NULL
						AND DescriptionAr	LIKE '%' + @CustName	+ '%')
				  OR ( @Telephone					IS NOT NULL
						AND Tel				LIKE '%' + @Telephone	+ '%')
				  OR ( @Mobile				IS NOT NULL
						AND Mobile			LIKE '%' + @Mobile		+ '%')

				IF ISNULL(@TransCount , 0) = 1
				BEGIN

					SELECT	@CustID = ID
						FROM CustTable
					WHERE ( @CustName			IS NOT NULL
							AND DescriptionEn	LIKE '%' + @CustName	+ '%')
					  OR ( @CustName			IS NOT NULL
							AND DescriptionAr	LIKE '%' + @CustName	+ '%')
					  OR ( @Telephone					IS NOT NULL
							AND Tel				LIKE '%' + @Telephone	+ '%')
					  OR ( @Mobile				IS NOT NULL
							AND Mobile			LIKE '%' + @Mobile		+ '%')

					IF @CustID IS NOT NULL
					BEGIN
						SELECT	@DescriptionEn			= DescriptionEn				, 
								@DescriptionAr			= DescriptionAr				, 
								@TaxGroupID				= TaxGroupID				, 
								@CustPostingProfileID	= CustPostingProfileID		,
								@LegalName				= LegalName	
							FROM CustTable
						WHERE ID = @CustID
					END
				END
				ELSE
				BEGIN
					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM CRMAccounts
					WHERE ( @CustName			IS NOT NULL
							AND DescriptionEn	LIKE '%' + @CustName	+ '%')
					  OR ( @CustName			IS NOT NULL
							AND DescriptionAr	LIKE '%' + @CustName	+ '%')
					  OR ( @Telephone					IS NOT NULL
							AND Telephone		LIKE '%' + @Telephone	+ '%')
					  OR ( @Mobile				IS NOT NULL
							AND Mobile			LIKE '%' + @Mobile		+ '%')
			
					IF ISNULL(@TransCount , 0) = 1
					BEGIN
						SELECT	@CRMAccountID = ID
							FROM CRMAccounts
						WHERE ( @CustName			IS NOT NULL
								AND DescriptionEn	LIKE '%' + @CustName	+ '%')
						  OR ( @CustName			IS NOT NULL
								AND DescriptionAr	LIKE '%' + @CustName	+ '%')
						  OR ( @Telephone					IS NOT NULL
								AND Telephone		LIKE '%' + @Telephone	+ '%')
						  OR ( @Mobile				IS NOT NULL
								AND Mobile			LIKE '%' + @Mobile		+ '%')

						IF @CRMAccountID IS NOT NULL
						BEGIN
							SELECT	@DescriptionEn		= DescriptionEn		, 
									@DescriptionAr		= DescriptionAr
								FROM CRMAccounts
							WHERE ID = @CRMAccountID
						END
					END
				END

				INSERT INTO SubscriptionContractWizardTrans
					(	CompanyID		, ContractWizardID					, SalesQuotationID	, SubscriptionContractID	, NewContractFlag	,
						ContractDate	, ContractStatusID					, CustID			, AccountID					, 
						InvoiceCustID	, DescriptionEn						, DescriptionAr		, LegalName					,
						ContractTypeID	, PackageTypeID						, PeriodTypeID		, PlanTypeID				, PlanTypeValue		, 
						Qty				, AmountPerUnit						, TotalAmount		, CurrencyID				, 
						StartDate		, EndDate							, SalesDivisionID	, SalesManID				, 
						TaxGroupID		, CustPostingProfileID				, 
						CreatedUser		, CreatedDate						, PostedUser		, PostedDate				, Note				)
				VALUES
					(	@CompanyID		, @SubscriptionContractWizardID		, @SalesQuotationID	, NULL						, 0					,
						@TransDate		, 'Created'							, @CustID			, @CRMAccountID				,
						@CustID			, @DescriptionEn					, @DescriptionAr	, @LegalName				,
						@ContractTypeID	, @PackageTypeID					, @PeriodTypeID		, @PlanTypeID				, NULL				, 
						0				, 0									, 0					, @CurrencyID				,
						GETDATE()		, GETDATE()							, @SalesDivisionID	, @SalesManID				,
						@TaxGroupID		, @CustPostingProfileID				,
						@UserID			, GETDATE()							, NULL				, NULL						, NULL				)

				SET @ContractWizardTransID = SCOPE_IDENTITY()

				UPDATE SubscriptionContractWizardSimCard
					SET ContractWizardTransID	= @ContractWizardTransID	,
						CustID					= @CustID					,
						AccountID				= @CRMAccountID
				WHERE ContractWizardID		= @SubscriptionContractWizardID
				  AND CustName				= @CustName
				  AND ISNULL(Telephone,'')	= ISNULL(@Telephone ,ISNULL(Telephone,''))
				  AND ISNULL(Mobile,'')		= ISNULL(@Mobile ,ISNULL(Mobile,''))
		
				FETCH NEXT FROM SubscriptionContractWizardSimCard INTO @CustName, @Telephone , @Mobile
			END
			CLOSE SubscriptionContractWizardSimCard 
			DEALLOCATE SubscriptionContractWizardSimCard

		END

	END

	--ELSE
	--BEGIN

	--	SELECT @CustID = ID
	--		FROM CustTable
	--	WHERE ID = @CustID_T

	--	IF @CustID IS NULL
	--	BEGIN

	--		SELECT @CustID = ID
	--			FROM CRMAccounts
	--		WHERE ID = @CustID_T

	--	END

	--	IF @CustID IS NOT NULL
	--	BEGIN

	--		SET @TransDate = GETDATE()

	--		SELECT @SalesQuotationID = SalesQuotationID
	--			FROM SubscriptionWizardSalesQuotations
	--		WHERE ID = @WizardSalesQuotationID

	--		SELECT	@CurrencyID			= CurrencyID		,
	--				@DescriptionEn		= DescriptionEn		, @DescriptionAr	= DescriptionAr		,
	--				@SalesDivisionID	= SalesDivisionID	, @SalesManID		= SalesManID		,
	--				@PeriodTypeID		= PeriodTypeID		, @PackageTypeID	= PackageTypeID		,
	--				@ContractTypeID		= ContractTypeID
	--			FROM SalesQuotations
	--		WHERE ID = @SalesQuotationID

	--		INSERT INTO SubscriptionContractWizard
	--			(	CompanyID			, Code						, TransDate				, TransStatusID				, 
	--				CustID				, WizardSalesQuotationID	, SalesQuotationID		, 
	--				DescriptionEn		, DescriptionAr				, ContractTypeID		, PackageTypeID				, 
	--				PeriodTypeID		, PlanTypeID				, PlanTypeValue			, DemoFlag					, 
	--				ValidDemoDate		, SalesDivisionID			, SalesManID			, CurrencyID				, 
	--				SimCardOwnerID		, SimProviderID				, SimStatusID			, SimInstallStatusID		, 
	--				ActivationDate		, SimPackageID				, SimPeriodTypeID		, 
	--				CreatedUser			, CreatedDate				, PostedUser			, PostedDate				, Note	)

	--		VALUES
	--			(	@CompanyID			, '****'					, @TransDate			, 'Created'					,
	--				@CustID				, @WizardSalesQuotationID	, @SalesQuotationID		, 
	--				@DescriptionEn		, @DescriptionAr			, @ContractTypeID		, @PackageTypeID			,	
	--				@PeriodTypeID		, @PlanTypeID				, NULL					, 0							,
	--				NULL				, @SalesDivisionID			, @SalesManID			, @CurrencyID				,
	--				@SimCardOwnerID		, @SimProviderID			, @SimStatusID			, @SimInstallStatusID		,
	--				@ActivationDate		, @SimPackageID				, NULL					, 
	--				@UserID				, @CreatedDate				, NULL					, NULL						, NULL	)

	--		SET @SubscriptionContractWizardID = SCOPE_IDENTITY()

	--		EXECUTE SubscriptionContractWizard_Create NULL , @SubscriptionContractWizardID , @CompanyID , @UserID , @LanguageID
			
	--		EXECUTE SubscriptionContractWizardSimCardExcel_Create NULL , @SubscriptionContractWizardID , @CompanyID , @UserID , @LanguageID

	--	END

	--END

	RETURN 1

END


-- SQL_STORED_PROCEDURE API_Trio_CheckDomain



-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_Trio_CheckDomain] 
	 @LanguageID  INT		, @DomainName			VARCHAR(500) , @SourceApp	VARCHAR(500)
AS
BEGIN
	DECLARE @ServerID				INT
	DECLARE @ServerWebLink			VARCHAR(200)
	DECLARE @TrioPOSURL				varchar(255)
	DECLARE @TrioTracerURL			varchar(255)
	DECLARE @TrioLogisticsURL		varchar(255)
	DECLARE @TrioGymURL				varchar(255)
	DECLARE @TrioPlazaURL			varchar(255)
	DECLARE @ErrorMassege			VARCHAR(200)
	
	
-------------- CHECK IF THE DOMAIN IS EXIST -------------
	SELECT @ServerID			= ID								, 
		   @ServerWebLink		= ISNULL(ServerWebLink		,'')	,
		   @TrioPOSURL			= ISNULL(TrioPOSURL			,'')	,
		   @TrioLogisticsURL	= ISNULL(TrioLogisticsURL   ,'')	,
		   @TrioTracerURL		= ISNULL(TrioTracerURL		,'')	,
		   @TrioGymURL			= NULL ,
		   @TrioPlazaURL		= ISNULL(TrioPlazaURL		,'')	
		FROM PortalAccountSubscriptions 
	WHERE DomainName = @DomainName 

------ VALIDATTION(1) : CHECK IF THE DOMAIN IS EXIST 
	IF ISNULL(@ServerID ,0) = 0 
	BEGIN
		SET @ErrorMassege	= 'Your domain is not correct or not exist'

		IF @LanguageID = 2
			SET @ErrorMassege	=  'اسم ال' + 'Domain' + 'الخاص بك غير صحيح او غير موجود'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

------ VALIDATTION(2) : CHECK IF THE DOMAIN IS HAVE PERMISSION TO APP 
	IF @SourceApp = 'TrioPOS'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioPOSURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is invalid, Please contact Trio team.'

			IF @LanguageID = 2
					SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioPOSURL AS ProxyUrl  
			INTO #TrioPOSURL

			SELECT * FROM  #TrioPOSURL

			DROP TABLE #TrioPOSURL 
		END
	END
	ELSE IF @SourceApp = 'TrioLogistics'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioLogisticsURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is invalid, Please contact Trio team.'

			IF @LanguageID = 2
					SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioLogisticsURL AS ProxyUrl   
			INTO #TrioLogistics

			SELECT * FROM  #TrioLogistics

			DROP TABLE #TrioLogistics 
		END
	END
	ELSE IF @SourceApp = 'TrioTracer'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioTracerURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is invalid, Please contact Trio team.'

			IF @LanguageID = 2
				SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioTracerURL AS ProxyUrl  
			INTO #TrioTracer

			SELECT * FROM  #TrioTracer

			DROP TABLE #TrioTracer 
		END
	END
	ELSE IF @SourceApp = 'TrioGym'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioGymURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is invalid, Please contact Trio team.'

			IF @LanguageID = 2
				SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioGymURL AS ProxyUrl 
			INTO #TrioGym

			SELECT * FROM  #TrioGym

			DROP TABLE #TrioGym
		END
	END
	ELSE IF @SourceApp = 'TrioPlaza'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioPlazaURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is invalid, Please contact Trio team.'

			IF @LanguageID = 2
				SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioPlazaURL AS ProxyUrl  
			INTO #TrioPlaza

			SELECT * FROM  #TrioPlaza

			DROP TABLE #TrioPlaza
		END
	END
END



-- SQL_STORED_PROCEDURE API_Trio_CheckProxyUrl



-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_Trio_CheckProxyUrl] 
	 @LanguageID  INT		, @ProxyURL			VARCHAR(500) , @SourceApp	VARCHAR(500)
AS
BEGIN
	DECLARE @ServerID				INT
	DECLARE @ServerWebLink			VARCHAR(200)
	DECLARE @TrioPOSURL				varchar(255)
	DECLARE @TrioTracerURL			varchar(255)
	DECLARE @TrioLogisticsURL		varchar(255)
	DECLARE @TrioGymURL				varchar(255)
	DECLARE @TrioPlazaURL			varchar(255)
	DECLARE @ErrorMassege			VARCHAR(200)
	DECLARE @DomainName				VARCHAR(200)
		
	
-------------- CHECK IF THE DOMAIN IS EXIST -------------
	IF @SourceApp = 'TrioPOS'
	BEGIN
		SELECT  @ServerID			= ID								, 
				@ServerWebLink		= ISNULL(ServerWebLink		,'')	,
				@DomainName			= ISNULL(DomainName			,'')	, 
				@TrioPOSURL			= ISNULL(TrioPOSURL			,'')
			FROM PortalAccountSubscriptions 
		WHERE TrioPOSURL	 = @ProxyURL
	END
	ELSE IF @SourceApp = 'TrioLogistics'
	BEGIN
		SELECT  @ServerID			= ID								, 
				@ServerWebLink		= ISNULL(ServerWebLink		,'')	,
				@DomainName			= ISNULL(DomainName			,'')	, 
				@TrioLogisticsURL	= ISNULL(TrioLogisticsURL	,'')
			FROM PortalAccountSubscriptions 
		WHERE TrioLogisticsURL	 = @ProxyURL
	END
	ELSE IF @SourceApp = 'TrioTracer'
	BEGIN
		SELECT  @ServerID			= ID								, 
				@ServerWebLink		= ISNULL(ServerWebLink		,'')	,
				@DomainName			= ISNULL(DomainName			,'')	, 
				@TrioTracerURL		= ISNULL(TrioTracerURL		,'')
			FROM PortalAccountSubscriptions 
		WHERE TrioTracerURL	 = @ProxyURL
	END
	--ELSE IF @SourceApp = 'TrioGym'
	--BEGIN
	--	SELECT  @ServerID			= ID								, 
	--			@ServerWebLink		= ISNULL(ServerWebLink		,'')	,
	--			@DomainName			= ISNULL(DomainName			,'')	, 
	--			@TrioGymURL			= ISNULL(@TrioGymURL		,'')
	--		FROM AccountSubscriptions 
	--	WHERE TrioGymURL		 = @ProxyURL
	--END
	ELSE IF @SourceApp = 'TrioPlaza'
	BEGIN
		SELECT  @ServerID			= ID								, 
				@ServerWebLink		= ISNULL(ServerWebLink		,'')	,
				@DomainName			= ISNULL(DomainName			,'')	, 
				@TrioPlazaURL		= ISNULL(@TrioPlazaURL		,'')
			FROM PortalAccountSubscriptions 
		WHERE TrioPlazaURL		 = @ProxyURL
	END
	
------ VALIDATTION(1) : CHECK IF THE DOMAIN IS EXIST 
	IF ISNULL( @ServerID , 0 ) = 0 
	BEGIN
		SET @ErrorMassege	= 'Your URL is not correct or not exist'

		IF @LanguageID = 2
			SET @ErrorMassege	=  'الرابط الخاص بك غير موجود'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

------ VALIDATTION(2) : CHECK IF THE PROXY IS EXIST 
	IF ISNULL(@ProxyURL,'') = ''
	BEGIN
		SET @ErrorMassege	= 'Your proxy Url is not defined'

		IF @LanguageID = 2
			SET @ErrorMassege	=  'الرجاء تعريف الرابط الخاص بك'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
------ VALIDATTION(2) : CHECK IF THE DOMAIN IS HAVE PERMISSION TO APP 
	IF @SourceApp = 'TrioPOS'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioPOSURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is not active, Please contact Trio team.'

			IF @LanguageID = 2
					SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioPOSURL AS ProxyUrl  
			INTO #TrioPOSURL

			SELECT * FROM  #TrioPOSURL

			DROP TABLE #TrioPOSURL 
		END
	END
	ELSE IF @SourceApp = 'TrioLogistics'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioLogisticsURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is not active, Please contact Trio team.'

			IF @LanguageID = 2
					SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
				SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioPOSURL AS ProxyUrl 
			INTO #TrioLogistics

			SELECT * FROM  #TrioLogistics

			DROP TABLE #TrioLogistics 
		END
	END
	ELSE IF @SourceApp = 'TrioTracer'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioTracerURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is not active, Please contact Trio team.'

			IF @LanguageID = 2
				SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioPOSURL AS ProxyUrl 
			INTO #TrioTracer

			SELECT * FROM  #TrioTracer

			DROP TABLE #TrioTracer 
		END
	END
	ELSE IF @SourceApp = 'TrioGym'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioGymURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is not active, Please contact Trio team.'

			IF @LanguageID = 2
				SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioPOSURL AS ProxyUrl 
			INTO #TrioGym

			SELECT * FROM  #TrioGym

			DROP TABLE #TrioGym
		END
	END
	ELSE IF @SourceApp = 'TrioPlaza'
	BEGIN
		IF ISNULL(@ServerID ,0) > 0 AND ISNULL(@TrioPlazaURL ,'') = ''
		BEGIN
			SET @ErrorMassege	= 'The application is not active, Please contact Trio team.'

			IF @LanguageID = 2
				SET @ErrorMassege	=  'التطبيق غير فعال ، الرجاء التواصل مع فريق تريو'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		-----FINAL STEP :
		ELSE 
		BEGIN
			SELECT @ServerID AS ID , @DomainName AS DomainName , @TrioPOSURL AS ProxyUrl 
			INTO #TrioPlaza

			SELECT * FROM  #TrioPlaza

			DROP TABLE #TrioPlaza
		END
	END
END



-- SQL_STORED_PROCEDURE API_TTS_Account_Edit
CREATE PROCEDURE [dbo].[API_TTS_CRMAccount_Edit]
	 @CompanyID				INT				, @UserID			INT				, @AccountID		INT				, 
	 @AccountType			VARCHAR(250)	, @Description		VARCHAR(250)	, @Industry			INT				,
	 @AccountManager		INT				, @LeadSource		INT				, @Mobile			VARCHAR(250)	,
	 @Location				VARCHAR(250)	, @Address			VARCHAR(250)	, @LanguageID		INT
	
AS
BEGIN

	IF @AccountID = 0
	BEGIN

		INSERT INTO CRMAccounts
		     (	CompanyID			, AccountTypeID			, DescriptionEn			, DescriptionAr				,
				ParentID			, PartnerID				, CustID				, CustGroupID				,
				TaxGroupID			, PaymentTermID			, IndustryID			, CountryID					,
				CityID				, SuburbID				, RegistrationNumber	, RegistrationCityOfIssue	,
		        AccountManagerID	, LeadSourceID			, CompetitorID			, Telephone					,
				Mobile				, Fax					, WebSite				, Address					,
				Location			, LastActivityStatusID	, CreatedUser			, CreatedDate				,
				Note				, Region				)
		VALUES
			(	@CompanyID			, @AccountType			, @Description			, @Description				,
				NULL				, NULL					, NULL					, NULL						,
				NULL				, NULL					, @Industry				, NULL						,
				NULL				, NULL					, NULL					, NULL						,
				@AccountManager		, @LeadSource			, NULL					, NULL						,
				@Mobile				, NULL					, NULL 					, @Address					,
				@Location			, 'Created'				, @UserID				, GETDATE()					,
				NULL				, NULL					)

		SET @AccountID = SCOPE_IDENTITY()
		
	END
	ELSE
	BEGIN

		UPDATE CRMAccounts
			SET	AccountTypeID		= @AccountType		,
				DescriptionEn		= @Description		,
				DescriptionAr		= @Description		,
				IndustryID			= @Industry			,
				AccountManagerID	= @AccountManager	,
				LeadSourceID		= @LeadSource		,
				Mobile				= @Mobile			,
				Location			= @Location			,
				Address				= @Address			
		WHERE ID = @AccountID

	END

	EXECUTE CRMAccounts_Create NULL , @AccountID, @CompanyID , @UserID , @LanguageID

	SELECT (SELECT	CA.ID		AccountID	, CA.ParentID			, CA.CustID					, CA.IndustryID			,
					CA.AccountTypeID		, CA.CountryID			, CA.CityID				 	, CA.LeadSourceID		,
					CA.AccountManagerID		, CA.Telephone			, CA.Mobile					, CA.Fax				,
					CA.WebSite																							,
					IIF(@LanguageID=1,CAT.DescriptionEn , CA.DescriptionAr	) AccountTypeDescription					,
					IIF(@LanguageID=1,CA.DescriptionEn  , CA.DescriptionAr	) Description								,
					IIF(@LanguageID=1,CT.DescriptionEn  , CT.DescriptionAr	) Customer									,
					IIF(@LanguageID=1,CI.DescriptionEn	, CI.DescriptionAr	) IndustryDescription						,
					IIF(@LanguageID=1,CLS.DescriptionEn , CLS.DescriptionAr	) LeadSourceDescription						,
					IIF(@LanguageID=1,GN.DescriptionEn  , GN.DescriptionAr	) CountyDescription							,
					IIF(@LanguageID=1,GC.DescriptionEn  , GC.DescriptionAr	) CityDescription 							,
					IIF(@LanguageID=1,HET.FullNameEn    , HET.FullNameAr	) AccountManagerDescription 				,
					(SELECT Count(ID) FROM CRMActivities WHERE AccountID=CA.ID) ActivityCount							,
					CA.Address				, Location				, CA.Note											,

					--CONTACTS
					(SELECT 	contact.ID	ContactID	, contact.AccountID		, contact.PrimaryContact	,
								contact.RoleID			, 
								contact.Telephone		, contact.Mobile		, contact.Email				, ContactReferenceTypeID	,
								IIF(@LanguageID=1		, contact.DescriptionEn	, contact.DescriptionAr )		ContactDescription		,
								IIF(@LanguageID=1		, CRA.DescriptionEn		, CRA.DescriptionAr		)		AccountDescription		,
								IIF(@LanguageID=1		, CR.DescriptionEn		, CR.DescriptionAr		)		RoleDescription			,
								IIF(@LanguageID=1		, CTT.DescriptionEn		, CTT.DescriptionAr		)		ReferenceTypeDescription
					FROM CRMAccountContacts			contact
					LEFT JOIN	GenContactRoles				CR		ON contact.RoleID					= CR.ID
					LEFT JOIN	GenContactReferenceTypes	CTT		ON contact.ContactReferenceTypeID	= CTT.ID
					left join	CRMAccounts					CRA		ON contact.AccountID				= CRA.ID
					WHERE contact.AccountID = CA.ID 
					For Json PATH
					)	Contact ,

					--ACTIVITIES
				(	SELECT Activities.ID	ActivityID	, Activities.CompanyID		, Activities.ActivityTypeID				,
					IIF(@LanguageID=1,ActivityTypes.DescriptionEn,ActivityTypes.DescriptionAr) ActivityTypeDescription		,
					ActivityStatusID			, Activities.CustID					, Activities.AccountID					,
					IIF(@LanguageID=1	, CT.DescriptionEn,CT.DescriptionAr)		 Customer								,
					IIF(@LanguageID=1	, CA.DescriptionEn,CA.DescriptionAr)	AccountDescription							,
					IIF(@LanguageID=1	, CART.DescriptionEn,CART.DescriptionAr)	 ResultTypeDescription					,
					IIF(@LanguageID=1	, CAA.DescriptionEn,CAA.DescriptionAr)	ActionTypeDescription						,
					IIF(@LanguageID=1 , CRAC.DescriptionEn,CRAC.DescriptionAr)	ContactDescription		, 		
					ContactID			, ActivityReferenceID	, OldActivityID		, ActivityDate							,
					ResultTypeID		, PriorityID			, AssignedFrom		, AssignedTo							,
					Activities.Note		, ActionTypeID			, ActionNote		, ActionDate							,
					ActionTime			, LastUpdateDate		, WorkedHours		, ActivityRate							,
					Activities.MapUrl			,
					Convert(BIT,IIF(ActivityStatusID='Completed' ,0,1))	IsVisible											,
					Convert(BIT,IIF(ActivityStatusID='Created' ,1,0))	IsStart												,
					(	SELECT IIF (@LanguageID=1,HET.FUllNameEn + '	, ',HET.FUllNameAr +' , ')  
							FROM HrEmpTable HET  
								WHERE DBO.Gen_MultiCheckBox_Compare(Activities.AssignedTo, Convert(Varchar(10),HET.ID )) = 1
									FOR XML PATH('')) AssignedDescription 
					FROM CRMActivities				Activities
					LEFT JOIN	CRMActivityResultTypes		CART			ON Activities.ResultTypeID			= CART.ID
					LEFT JOIN	CRMActivityReferences		CAR				ON Activities.ActivityReferenceID	= CAR.ID
					LEFT JOIN	CRMActivityActionTypes		CAA				ON Activities.ActionTypeID			= CAA.ID
					LEFT JOIN	CRMActivityTypes			ActivityTypes	ON Activities.ActivityTypeID		= ActivityTypes.ID
					LEFT JOIN CRMAccountContacts			CRAC			ON Activities.ContactID				= CRAC.ID
					WHERE Activities.AccountID = CA.ID
				
					For Json PATH
					)	Activity
		FROM		CRMAccounts					CA
		LEFT JOIN	CRMAccountTypes				CAT				ON CA.AccountTypeID					= CAT.ID
		LEFT JOIN	CRMIndustries				CI				ON CA.IndustryID					= CI.ID
		LEFT JOIN	HrEmpTable					HR				ON CA.AccountManagerID				= HR.ID
		LEFT JOIN	CRMLeadSources				CL				ON CA.LeadSourceID					= Cl.ID
		LEFT JOIN   GenCountries				GN				ON CA.CountryID						= GN.ID
		LEFT JOIN	GenCities					GC				ON CA.CityID						= GC.ID
		LEFT JOIN	CustTable					CT				ON CA.CustID						= CT.ID
		LEFT JOIN	CRMLeadSources				CLS				ON CA.LeadSourceID					= ClS.ID
		LEFT JOIN	HrEmpTable					HET				ON CA.AccountManagerID				= HET.ID
	WHERE CA.ID		= @AccountID
	For Json PATH , WITHOUT_ARRAY_WRAPPER )
	RETURN

END


-- SQL_STORED_PROCEDURE API_TTS_AccountContact_Delete
CREATE PROCEDURE [dbo].[API_TTS_CRMAccountContact_Delete]
	 @CompanyID				INT	, @UserID			INT	, @ContactID		INT	, @LanguageID		INT
	
AS
BEGIN
	
	DECLARE @ErrorMessage		VARCHAR(250)
	DECLARE @COUNT				INT
	
	SELECT @COUNT = count(ID)
		FROM CRMAccountContacts
	WHERE ID = @ContactID

	IF ( @COUNT > 0 )
	BEGIN

		DELETE FROM CRMAccountContacts
			WHERE ID = @ContactID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'contact ID Does not Exist'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'جهة الاتصال غير موجودة ' 
				
			RAISERROR(@ErrorMessage, 18 , 1)
			RETURN

	END

	Select 'Done' , @ContactID
	RETURN

End


-- SQL_STORED_PROCEDURE API_TTS_AccountContact_Edit
CREATE PROCEDURE [dbo].[API_TTS_CRMAccountContact_Edit]
	 @CompanyID			INT				, @UserID			INT				, @ContactID		INT				,
	 @AccountID			VARCHAR(250)	, @Mobile			VARCHAR(250)	, @Email			VARCHAR(250)	,
	 @ContactName		VARCHAR(250)	, @languageID		VARCHAR(250)

AS
BEGIN

	Declare  @ErrorMessage Varchar(250)

	IF EXISTS (SELECT * FROM CRMAccountContacts WHERE ( Mobile = @Mobile or Email = @Email)  AND ID <> @ContactID)
	BEGIN
		 SET @ErrorMessage = ' Mobile Number Or Email already Exists' 

		IF @LanguageID = 2
			SET @ErrorMessage = ' رقم الهاتف او لايميل موجود مسبقا' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	ELSE
	BEGIN

		IF (@ContactID = 0		)
		BEGIN



		INSERT INTO CRMAccountContacts
		    (	CompanyID				, AccountID			, DescriptionEn		, 
				DescriptionAr			, PrimaryContact	, RoleID			,
				ContactReferenceTypeID	, Telephone			, Mobile			,
				Email					, Note
			)
		VALUES
			(	@CompanyID				, @AccountID		, @ContactName		,
				@ContactName			, NULL				, NULL				,
				NULL					, NULL				, @Mobile			,
				@Email					, NULL
			)

		SET @ContactID	= SCOPE_IDENTITY()

		END
		ELSE
		BEGIN

			UPDATE	CRMAccountContacts
				SET	Mobile			= @Mobile		,
					Email			= @Email		,
					DescriptionEn	= @ContactName	,
					DescriptionAr	= @ContactName	
				WHERE ID  = @ContactID

		END

	END

	SELECT  CAC.ID		ContactID	, AccountID			, IIF(@LanguageID=1		, CAC.DescriptionEn	,  CAC.DescriptionAr) ContactDescription		,
			PrimaryContact			, RoleID			, IIF(@LanguageID=1		, CR.DescriptionEn	, CR.DescriptionAr	) RoleDescription			,
			CAC.Telephone			, CAC.Mobile		, Email					, ContactReferenceTypeID											,
		IIF(@LanguageID=1			, CT.DescriptionEn	,  CT.DescriptionAr) ReferenceTypeDescription												,
		IIF(@LanguageID=1			, CA.DescriptionEn	, CA.DescriptionAr) AccountDescription 
		FROM CRMAccountContacts CAC
			left Join GenContactRoles			CR on CAC.RoleID					= CR.ID 
			left join GenContactReferenceTypes	CT on CAC.ContactReferenceTypeID	= CT.ID
			left join CRMAccounts				CA on CAC.AccountID					= CA.ID
	WHERE CAC.ID = @ContactID

END


-- SQL_STORED_PROCEDURE API_TTS_ActivateBranch
CREATE PROCEDURE [dbo].[API_TTS_ActivateBranch]
	 @CompanyID				INT				, @LanguageID	INT				, @UserID	 INT			, @BranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID			= AU.ID				, 
		   @UserStatusID	= AU.Active			,
		   @AccountStatusID	= AU.Active			,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @UserID

--- ############### CHECK  Account VALIDATION  #############
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
--	IF @AccountStatusID <> 'Active' 
--	BEGIN
--		IF @LanguageID = 1
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END
-------- VALIDATION(2):  CHECK IF ACCOUNT Expired ------
--	IF CONVERT(DATE,@ExpiryDate) < @DATE
--	BEGIN
--		IF @LanguageID = 1
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END
------ VALIDATION(3): CHECK THE ALLOWED NUMBER OF USERS
--	SET @CountOfUsers = 0 

--	SELECT @CountOfUsers = COUNT(ID)
--		FROM SysUser 
--	WHERE CompanyID = @AccountID
--	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
--	BEGIN
--			IF @LanguageID = 1
--		BEGIN
--			SET @ErrorMassege = 'Number of User Is Full, Please Contact The support system'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'عدد المستخدمين قد اكتمل، يرجى الاتصال بفريق الدعم'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END

---#####  DEACTIVATE BRANCHE ######


	UPDATE Sys_CompanyBranches
		SET Active = (ISNULL(Active,0) ^ 1)
	WHERE Id=@BranchID and CompanyID = @CompanyID

	SELECT IIF(Active= 1,'Active' , 'InActive') AS Active  ,ISNULL(Active,0) IsActive
		FROM Sys_CompanyBranches
		where Id=@BranchID
	RETURN

---#####  DEACTIVATE USRER BRANCHE ######
	


END



-- SQL_STORED_PROCEDURE API_TTS_ActivateUser

-- ============================================
CREATE PROCEDURE [dbo].[API_TTS_ActivateUser]
	 @CompanyID				INT				, @LanguageID	INT				, @UserID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
-----##### Fetch Account Data from Admin User ###### 
--	SELECT @UserID		= AU.UserCode		, 
--		   @UserStatusID	= AU.Active			,
--		   @AccountStatusID	= AU.Active			,
--		   @AccountID		= A.ID
--	FROM SysUser AU
--	LEFT JOIN Sys_CompanyBranches A ON A.ID = AU.CompanyID
--	WHERE  AU.ID = @UserID

--- ######### (2) Account  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	--IF @AccountStatusID = 'InActive'
	--BEGIN
	--	SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
	--	RAISERROR( @ErrorMassege , 18 , 1)
	--	RETURN
	--END
	------ CHECK EXPIRY DATE 
	--IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	--BEGIN
	--	SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
	--	RAISERROR( @ErrorMassege , 18 , 1)
	--	RETURN
	--END
	----CHECKTHE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	--SELECT @CountOfUsers = COUNT(ID)
	--FROM SysUser 
	--WHERE CompanyID = @CompanyID
	--AND Active = 'Active'

	--IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	--BEGIN
	--	SET @ErrorMassege	= 'Number of User Is Full, Please Contact The support system'
	--	RAISERROR( @ErrorMassege , 18 , 1)
	--	RETURN
	--END

---#####  ACTIVATE BRANCHE ######
	UPDATE SysUser
		SET Active = (ISNULL(Active,0) ^ 1)
	WHERE CompanyID = @CompanyID
	AND ID = @UserID

	SELECT IIF(Active= 1,'Active' , 'InActive') AS Active  , ISNULL(Active,0) IsActive
		FROM SysUser
	WHERE ID = @UserID
	RETURN

END


-- SQL_STORED_PROCEDURE API_TTS_ActivateUserBranch
CREATE PROCEDURE [dbo].[API_TTS_ActivateUserBranch]
	 @CompanyID		INT	, @UserID		 INT	, 
	 @BranchID		INT , @LanguageID	INT	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
--##### Fetch Account Data from Admin User ###### 
	SELECT @UserID			= SU.ID				, 
		   @UserStatusID	= SU.Active			,
		   @AccountStatusID	= SU.Active			,
		   @AccountID		= A.ID
	FROM SysUser SU
	LEFT JOIN Sys_CompanyInfo A ON A.ID = SU.CompanyID
	WHERE  SU.ID = @UserID


--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	--IF @AccountStatusID <> 'Active' 
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	--IF CONVERT(DATE,@ExpiryDate) < @DATE
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--END

	UPDATE Sys_UserCompanyBranches
		SET Active = (ISNULL(Active,0) ^ 1)
	WHERE UserID			= @UserID	
		AND CompanyID		= @CompanyID 
		AND CompanyBranchID = @BranchID 
	
	SELECT  IIf(Active=1,'Active','InActive') as Active , Active IsActive
		FROM Sys_UserCompanyBranches
	WHERE UserID = @UserID  AND CompanyBranchID =	@BranchID 
	Return

	
END



-- SQL_STORED_PROCEDURE API_TTS_Activity_Edit
CREATE PROCEDURE [dbo].[API_TTS_CRMActivity_Edit]
	 @CompanyID			INT				, @UserID			INT				, @ActivityID			INT				,
	 @ActivityTypeID	INT				, @ActivityDate		DATETIME		, @AccountID			INT				, 
	 @PriorityID		VARCHAR(250)	, @ContactID		INT				, @Note					VARCHAR(250)	, 
	 @LanguageID		INT
	
AS
BEGIN
	
	Declare @AssignedFrom		int

	select @AssignedFrom = ID
		FROM HrEmpTable
	where UserID = @UserID



	IF (@ActivityID = 0		)
	BEGIN
	
		INSERT INTO CRMActivities
                   (	CompanyID			, ActivityTypeID		, ActivityStatusID		, CustID		,
						AccountID			, OpportunityID			, CampaignID			, ContactID		, 
						ActivityReferenceID	, OldActivityID			, ActivityDate			, ResultTypeID	, 
						PriorityID			, AssignedFrom			, AssignedTo			, Note			, 
						ActionTypeID		, ActionNote			, ActionDate			, ActionTime	, 
						LastUpdateDate		, WorkedHours			, ActivityRate			, MapUrl		, 
						CreatedUser			, CreatedDate	
					)
		VALUES     
					(	@CompanyID			, @ActivityTypeID		, 'Created'				, NULL			,
						@AccountID			, NULL					, NULL					, @ContactID	,
						NULL				, NULL					, @ActivityDate			, NULL			,
						@PriorityID			, @AssignedFrom			, NULL 					, @Note			,
						NULL				, NULL					, NULL					, NULL			,
						NULL				, NULL					, NULL					, NULL			,
						NULL				, NULL					
					)

		SET @ActivityID	= SCOPE_IDENTITY()
		
	END
	ELSE
	BEGIN

		UPDATE	CRMActivities
			SET		ActivityTypeID	= @ActivityTypeID	,
					ActivityDate	= @ActivityDate		,
					AccountID		= @AccountID		,
					PriorityID		= @PriorityID		,
					ContactID		= @ContactID		,
					Note			= @Note			
			WHERE ID  = @ActivityID

		
	END

		SELECT	(SELECT  CA.ID			ActivityID	, CA.CompanyID				, CA.ActivityTypeID				,
						IIF(@LanguageID=1,CAT.DescriptionEn,CAT.DescriptionAr) ActivityTypeDescription			,
						ActivityStatusID		, CA.CustID							, CA.AccountID				,
						IIF(@LanguageID=1 , CT.DescriptionEn	,CT.DescriptionAr	) Customer					,
						IIF(@LanguageID=1 , CAC.DescriptionEn	,CAC.DescriptionAr	) AccountDescription		,
						IIF(@LanguageID=1 , CART.DescriptionEn	,CART.DescriptionAr	) ResultTypeDescription		,
						IIF(@LanguageID=1 , CAA.DescriptionEn	,CAA.DescriptionAr	) ActionTypeDescription		,
						IIF(@LanguageID=1 , CRAC.DescriptionEn	,CRAC.DescriptionAr	) ContactDescription		,
						ContactID		, ActivityReferenceID	, OldActivityID		, ActivityDate				,
						ResultTypeID	, PriorityID			, AssignedFrom		, AssignedTo				,
						CA.Note			, ActionTypeID			, ActionNote		, ActionDate				,
						ActionTime		, LastUpdateDate		, WorkedHours		, ActivityRate				,
						CA.MapUrl																				,
						Convert(BIT,IIF(ActivityStatusID='Completed' ,0,1))	IsVisible							, 	
						Convert(BIT,IIF(ActivityStatusID='Created'	,1,0))	IsStart								, 	

						(	SELECT IIF (@LanguageID=1,HET.FUllNameEn + '	, ',HET.FUllNameAr +' , ')  
								FROM HrEmpTable HET  
							WHERE DBO.Gen_MultiCheckBox_Compare(CA.AssignedTo, Convert(Varchar(10),HET.ID )) = 1
								FOR XML PATH('')) AssignedDescription 
							FROM            CRMActivities		CA 
							LEFT JOIN CRMActivityTypes			CAT		ON CA.ActivityTypeID		= CAT.ID
							LEFT JOIN  CRMAccounts				CAC		ON CA.AccountID				= CAC.ID
							LEFT JOIN CustTable					CT		ON cA.CustID				= CT.ID
							LEFT JOIN CRMActivityResultTypes	CART	ON CA.ResultTypeID			= CART.ID
							LEFT JOIN CRMActivityReferences		CAR		ON CA.ActivityReferenceID	= CAR.ID
							LEFT JOIN CRMActivityActionTypes	CAA		ON CA.ActionTypeID			= CAA.ID
							LEFT JOIN CRMAccountContacts		CRAC	ON CA.ContactID				= CRAC.ID
					WHERE	CA.ID		= @ActivityID
					FOR JSON AUTO , WITHOUT_ARRAY_WRAPPER

			)

END


-- SQL_STORED_PROCEDURE API_TTS_Activity_End
CREATE PROCEDURE [dbo].[API_TTS_CRMActivity_End]
	@CompanyID			INT				, @UserID				INT				, @ActvivtyID	INT				,		
	@ResultType			INT				, @ActionType			INT				, @AssignedTo	Varchar(250)	,
	@ActionDate			DateTime		, @ActionTime			DateTime		, @Note			Varchar(250)	,
	@LanguageID			INT
	
AS
BEGIN

	UPDATE     CRMActivities
		SET	ResultTypeID	= @ResultType	,
			ActionTypeID	= @ActionType	,
			ActionDate		= @ActionDate	,
			ActionTime		= @ActionTime	,
			AssignedTo		= @AssignedTo	,
			ActionNote		= @Note	
	WHERE ID = @ActvivtyID

	EXECUTE CRMActivities_FinalApprove NULL , @ActvivtyID , @CompanyID , @UserID , @LanguageID 

	SELECT	(	

			SELECT  CA.ID			ActivityID	, CA.CompanyID					, CA.ActivityTypeID		,
					IIF(@LanguageID=1,CAT.DescriptionEn,CAT.DescriptionAr) ActivityTypeDescription		,
					ActivityStatusID		, CA.CustID							, CA.AccountID			,
					IIF(@LanguageID=1 , CT.DescriptionEn,CT.DescriptionAr)		Customer				,
					IIF(@LanguageID=1 , CAC.DescriptionEn,CAC.DescriptionAr)	AccountDescription		, 
					IIF(@LanguageID=1 , CART.DescriptionEn,CART.DescriptionAr)	ResultTypeDescription	, 
					IIF(@LanguageID=1 , CAA.DescriptionEn,CAA.DescriptionAr)	ActionTypeDescription	, 
					IIF(@LanguageID=1 , CRAC.DescriptionEn,CRAC.DescriptionAr)	ContactDescription		, 		
					ContactID		, ActivityReferenceID	, OldActivityID		, ActivityDate			,
					ResultTypeID	, PriorityID			, AssignedFrom		, AssignedTo			,
					CA.Note			, ActionTypeID			, ActionNote		, ActionDate			, 
					ActionTime		, LastUpdateDate		, WorkedHours		, ActivityRate			,
					CA.MapUrl		,
					Convert(BIT,IIF(ActivityStatusID='Completed' ,0,1))	IsVisible	, 	
					Convert(BIT,IIF(ActivityStatusID='Created'	,1,0))	IsStart		, 	

					(	SELECT IIF (@LanguageID=1,HET.FUllNameEn + '	, ',HET.FUllNameAr +' , ')  
							FROM HrEmpTable HET  
						WHERE DBO.Gen_MultiCheckBox_Compare(CA.AssignedTo, Convert(Varchar(10),HET.ID )) = 1
							FOR XML PATH('')) AssignedDescription 
				FROM            CRMActivities		CA 
				LEFT JOIN CRMActivityTypes			CAT		ON CA.ActivityTypeID		= CAT.ID
				LEFT JOIN  CRMAccounts				CAC		ON CA.AccountID				= CAC.ID
				LEFT JOIN CustTable					CT		ON cA.CustID				= CT.ID
				LEFT JOIN CRMActivityResultTypes	CART	ON CA.ResultTypeID			= CART.ID
				LEFT JOIN CRMActivityReferences		CAR		ON CA.ActivityReferenceID	= CAR.ID
				LEFT JOIN CRMActivityActionTypes	CAA		ON CA.ActionTypeID			= CAA.ID
				LEFT JOIN CRMAccountContacts		CRAC	ON CA.ContactID				= CRAC.ID
		WHERE	CA.ID		= @ActvivtyID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
		)



END


-- SQL_STORED_PROCEDURE API_TTS_Activity_Start
CREATE PROCEDURE [dbo].[API_TTS_CRMActivity_Start]
	 @CompanyID			INT		, @ActivityID		INT		, @UserID		INT		,
	 @LanguageID		INT
	
AS
BEGIN
	
	Execute CRMActivities_FirstApprove Null , @ActivityID , @CompanyID , @UserID , @LanguageID


		SELECT	(	

					SELECT  CA.ID			ActivityID	, CA.CompanyID					, CA.ActivityTypeID		,
							IIF(@LanguageID=1,CAT.DescriptionEn,CAT.DescriptionAr) ActivityTypeDescription		,
							ActivityStatusID		, CA.CustID							, CA.AccountID			,
							IIF(@LanguageID=1 , CT.DescriptionEn,CT.DescriptionAr)		 Customer				,
							IIF(@LanguageID=1 , CAC.DescriptionEn,CAC.DescriptionAr)	AccountDescription		,
							IIF(@LanguageID=1 , CART.DescriptionEn,CART.DescriptionAr)	ResultTypeDescription	,
							IIF(@LanguageID=1 , CAA.DescriptionEn,CAA.DescriptionAr)	ActionTypeDescription	,
							IIF(@LanguageID=1 , CRAC.DescriptionEn,CRAC.DescriptionAr)	ContactDescription		,
							ContactID		, ActivityReferenceID	, OldActivityID		, ActivityDate			,
							ResultTypeID	, PriorityID			, AssignedFrom		, AssignedTo			,
							CA.Note			, ActionTypeID			, ActionNote		, ActionDate			,
							ActionTime		, LastUpdateDate		, WorkedHours		, ActivityRate			,
							CA.MapUrl		,
							Convert(BIT,IIF(ActivityStatusID='Completed' ,0,1))	IsVisible	, 	
							Convert(BIT,IIF(ActivityStatusID='Created'	,1,0))	IsStart		, 	

							(	SELECT IIF (@LanguageID=1,HET.FUllNameEn + '	, ',HET.FUllNameAr +' , ')  
									FROM HrEmpTable HET  
								WHERE DBO.Gen_MultiCheckBox_Compare(CA.AssignedTo, Convert(Varchar(10),HET.ID )) = 1
									FOR XML PATH('')) AssignedDescription 
						FROM            CRMActivities		CA 
						LEFT JOIN CRMActivityTypes			CAT		ON CA.ActivityTypeID		= CAT.ID
						LEFT JOIN  CRMAccounts				CAC		ON CA.AccountID				= CAC.ID
						LEFT JOIN CustTable					CT		ON cA.CustID				= CT.ID
						LEFT JOIN CRMActivityResultTypes	CART	ON CA.ResultTypeID			= CART.ID
						LEFT JOIN CRMActivityReferences		CAR		ON CA.ActivityReferenceID	= CAR.ID
						LEFT JOIN CRMActivityActionTypes	CAA		ON CA.ActionTypeID			= CAA.ID
						LEFT JOIN CRMAccountContacts		CRAC	ON CA.ContactID				= CRAC.ID
				WHERE	CA.ID		= @ActivityID
				FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
				)

END


-- SQL_STORED_PROCEDURE API_TTS_AddBranch
CREATE PROCEDURE [dbo].[API_TTS_AddBranch]
	 @CompanyID				INT				, @LanguageID	INT				, @UserID		INT				, @BrancheName		VARCHAR(50)	, 
	 @Latitude				DECIMAL(18,6)	, @Longitude	DECIMAL(18,6)	, @zoom			 DECIMAL(18,6)	, @Barcode			varchar(255), 
	 @Tel					varchar(30)		, @Mobile		varchar(40)		, @TimeZone		 varchar(50)	, @MainBranch		BIT			,
	 @CountryID				varchar(5)		, @CityID		INT				, @CalendarID	 INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewBranchID				INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'

---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID		= SU.ID				, 
		   @UserStatusID	= SU.Active			,
		   @AccountStatusID	= SU.Active			,
		   @AccountID		= A.ID
	FROM SysUser SU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = SU.CompanyID
	WHERE  SU.ID = @UserID

--- ######### CHECK IF USER VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
--	IF @AccountStatusID <> 'Active' 
--	BEGIN
--		IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE 
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END
-------- VALIDATION(2):  CHECK IF ACCOUNT Expired ------
--	IF CONVERT(DATE,@ExpiryDate) < @DATE
--	BEGIN
--		IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE 
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END


------ ADD BRANCHE
	INSERT INTO Sys_CompanyBranches
			(	CompanyID				, DescriptionEn			, DescriptionAr			, Active				,
				Telephone				, MainBranch			, Mobile				, CountryID				, 
				CityID					, Address				, MapUrl				, Barcode				,
				TimeZone			
			)
	 VALUES
			(	@CompanyID				, @BrancheName			, @BrancheName			, 0						,
				ISNULL(@Tel,'')			, ISNULL(@MainBranch,0)	, ISNULL(@Mobile , '')	, ISNULL(@CountryID,'')	,
				ISNULL(@CityID,0)		, NULL					, @MapUrl				, ISNULL(@Barcode ,'')	,
				ISNULL(@TimeZone , '') 
			)

	SET @NewBranchID = SCOPE_IDENTITY ()
	
	--UPDATE Sys_CompanyBranches
	--	SET Barcode = @NewBranchID
	--WHERE ID = @NewBranchID

----- IF THE BRANCH IS A MAIN BRANCH
	--IF ISNULL(@MainBranch,0) > 0 
	--BEGIN 
	--	INSERT INTO Sys_UserCompanyBranches
	--	(CompanyID		, CompanyBranchID	, UserID				)
	--	SELECT 
	--	@CompanyID		, @NewBranchID		, @UserID 
	--	FROM SysUser
	--	WHERE CompanyID = @CompanyID
	--	AND Active = 'Active'
	--END
---------------------------------------------------------------------

	SELECT @NewBranchID
	RETURN
END



-- SQL_STORED_PROCEDURE API_TTS_AddCalendar
CREATE PROCEDURE API_TTS_AddCalendar
	 @CompanyID		INT			, @LanguageID	INT			, @AdminUserID		INT	, @CalendarDescription		VARCHAR(200)	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= SU.Active		,
		   @AccountStatusID	= SU.Active		,
		   @AccountID		= A.ID
	FROM SysUser SU
	     LEFT JOIN Sys_CompanyInfo A ON A.ID = SU.CompanyID
	WHERE  SU.ID = @AdminUserID


--- ######### Account Validation  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	
--- ######## Edit The Calendr Info ########### 
	
	INSERT INTO HrTmsCalendars
	( CompanyID	, DescriptionEn			, DescriptionAr	)
	VALUES 
	( 1			, @CalendarDescription	, @CalendarDescription)

END

  



-- SQL_STORED_PROCEDURE API_TTS_AddCalendarTrans
CREATE PROCEDURE API_TTS_AddCalendarTrans 
	 @CompanyID		INT			, @LanguageID	INT			, @AdminUserID		INT	, @CalendarID		INT , @CalendarTransTypeID	INT,
	 @StartTime		DATETIME	, @EndTime		DATETIME	, @Saturday			BIT	, @Sunday			BIT	, @Monday				BIT, 
	 @Tuesday		BIT			, @Wednesday	BIT			, @Thursday			BIT	, @Friday			BIT 
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @AdminUserID


--- ######### Account Validation  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
--- ######## Edit The Calendr Info ########### 
	
	INSERT INTO HrTmsCalendarPeriodDetails
	(CompanyID		, CalendarID		, CalendarDetailTypeID	, StartTime		, EndTime	, Saturday		, 
	Sunday			, Monday			, Tuesday				, Wednesday		, Thursday	, Friday		)
	VALUES 
	( @CompanyID	, @CalendarID		, @CalendarTransTypeID	, @StartTime	, @EndTime	, @Saturday		, 
	  @Sunday		, @Monday			, @Tuesday				, @Wednesday	, @Thursday	, @Friday		)

END

  



-- SQL_STORED_PROCEDURE API_TTS_AddCalendarTransType
CREATE PROCEDURE API_TTS_AddCalendarTransType 
	 @CompanyID		INT			, @LanguageID	INT			, @AdminUserID		INT	, @CalendarTransTypeID	INT ,
	 @ToDate		DATETIME	, @FromDate		DATETIME	, @BreakFlag		BIT	, @TypeDescription		VARCHAR(200)	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @AdminUserID


--- ######### Account Validation  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	
--- ######## Edit The Calendr Info ########### 
	
	--INSERT INTO AccountUserCalendarTransTypes
	--( CompanyID	, DescriptionEn		, DescriptionAr		, FromDate		, ToDate		, BreakFlag		, AccountID)
	--VALUES 
	--( 1			, @TypeDescription	, @TypeDescription	, @FromDate		, @ToDate		, @BreakFlag	, @AccountID)

END



-- SQL_STORED_PROCEDURE API_TTS_AddCustomer
CREATE PROCEDURE API_TTS_AddCustomer
	 @CompanyID				INT				, @LanguageID	INT				, @UserID		 INT			,
	 @CustomerName			nvarchar(250)	, @Mobile		varchar(50)		, @Tel			 varchar(50)	, 
	 @Email					varchar(250)	, @Latitude		DECIMAL(18,6)	, @Longitude	 DECIMAL(18,6)	, @zoom			 DECIMAL(18,6)	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)
	DECLARE @AllowAddCustomer			BIT
	DECLARE @ErrorMessage				VARCHAR(MAX)
	DECLARE @CustomerCount				INT

	SET @Date = GETDATE()
	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'


---FETCH User Data
	SELECT @AccountID			= CompanyID 
		FROM SysUser 
	WHERE ID = @UserID


--- IF Customer Already Exist 
	SELECT @CustomerCount=  COUNT(ID) 
		FROM CustTable
	WHERE CompanyID = @AccountID
		AND Mobile	= @Mobile
		AND Email	= @Email

---INSERT NEW CUSTOMER
	IF ISNULL(@AllowAddCustomer , 0 ) = 1
	BEGIN
		INSERT INTO CustTable 
		( CompanyID, DescriptionEn	, DescriptionAr	, AccountStatusID, Tel	, Mobile	, Email		, MapUrl	, CreatedDate)
		VALUES 
		(@CompanyID , @CustomerName	, @CustomerName	, 'Active'		 , @Tel , @Mobile	, @Email	, @MapUrl	, @UserID) 
	END
	ELSE 
	BEGIN 
		SET @ErrorMessage = 'You Can not Add Customer '
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE API_TTS_AddTastTimeSheet
CREATE PROCEDURE [dbo].[API_TTS_AddTastTimeSheet]
	 @CompanyID			INT				, @LanguageID		INT				, @UserID		 INT			, 
	 @ProjectID			INT				, @FromDate			DATETIME		, @ToDate		 DATETIME		, 
	 @WorkedHours		DECIMAL(18,6)	, @WorkedMinutes	DECIMAL(18,6)	, @Note			 varchar(200)	, 
	 @TaskID			INT				, @TotalHours		DECIMAL(18,6)
AS
BEGIN
	DECLARE @NewTaskID	 INT
	DECLARE @CreatedDate DATETIME

	SET @CreatedDate = GETDATE()

------ ADD TIMESHEET

	INSERT INTO ProjectTaskDetails
	(CompanyID				, ProjectID					, ProjectTaskID		, FromDate		, ToDate		, 
	 WorkedHours			, WorkedMinutes				, Note				, CreatedUser	, CreatedDate	)
	 VALUES
	(@CompanyID				, @ProjectID				, @TaskID			, @FromDate		, @ToDate		, 
	 ISNULL(@WorkedHours,0)	, ISNULL(@WorkedMinutes,0)	,ISNULL(@Note,0)	, @UserID		, @CreatedDate	)


	UPDATE ProjectTasks
	SET 
	ActualHours					=	ISNULL(@TotalHours,0.0)   		 
	WHERE ID = @TaskID


	SET @NewTaskID = SCOPE_IDENTITY ()

	SELECT @NewTaskID
	RETURN
END



-- SQL_STORED_PROCEDURE API_TTS_AddUser
CREATE PROCEDURE [dbo].[API_TTS_AddUser]
	 @CompanyID					INT			, @LanguageID		INT			, @UserID					INT		, @UserName					VARCHAR(200) , 
	 @Mobile					VARCHAR(50) , @Email			VARCHAR(50)	, @UserBranchValidation		BIT		, @WorkAtHome				BIT			 , 
	 @HomeMapUrl				VARCHAR(50) , @SOSAllowed		BIT			, @AllowOffline				BIT		, @AutoCheckEveryMinutes	INT			 ,
	 @Password					VARCHAR(50)	, @CalendarID		INT			, @AdminFlag				BIT		, @AllowCustomerVisits		BIT			 ,
	 @AllowAddCustomers			BIT			, @TimeZone			VARCHAR(50)
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID			= SU.ID				, 
		   @UserStatusID	= SU.Active			,
		   @AccountStatusID	= SU.Active			,
		   @AccountID		= A.ID
		FROM SysUser SU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = SU.CompanyID
	WHERE  SU.ID = @UserID

--- ######### (1) USERS  ##########
	---- CHECK IF THE User IS Exist
	SET @UserCount = 0 

	SELECT @UserCount =  COUNT(ID)
		FROM SysUser 
	WHERE Mobile = @Mobile
	or Email = @Email

	IF ISNULL(@UserCount,0) > 0
	BEGIN
		SET @ErrorMassege	= 'User is already Exist'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END 
	

--- ######### (2) Account  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	--IF @AccountStatusID = 'InActive'
	--BEGIN
	--	SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
	--	RAISERROR( @ErrorMassege , 18 , 1)
	--	RETURN
	--END
	---- CHECK EXPIRY DATE 
	--IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	--BEGIN
	--	SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
	--	RAISERROR( @ErrorMassege , 18 , 1)
	--	RETURN
	--END
	----CHECKTHE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM SysUser 
	WHERE CompanyID = @CompanyID
	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
		SET @ErrorMassege	= 'Number of User Is Full, Please Contact The support system'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

	SET @NewUserID = (SELECT ISNULL(MAX(ID),0) + 1 FROM SysUser)

	INSERT INTO SysUser
		(	ID		   , CompanyID		, UserName		, Active	, Email		, Mobile	)
	 VALUES
		(	@NewUserID , @CompanyID		, @UserName		, 1			, @Email	, @Mobile	)



    INSERT INTO HrEmpTable
		(	CompanyID				, FirstNameEn		, FamilyNameEn				, EmpStatusID			,
			WorkCountryEmail		, WorkCountryMobile	, AutoCheckEveryMinutes		, UserBranchValidation	,
			WorkAtHome				, HomeMapUrl		, CalendarID				, SOSAllowed			,
			AllowOffline	)
	 VALUES
		(	@CompanyID				, @UserName			, @UserName					, 'Active'				,
			@Email					, @Mobile			, @AutoCheckEveryMinutes	, @UserBranchValidation	,
			@WorkAtHome				, @HomeMapUrl		, @CalendarID				, @SOSAllowed			,
			@AllowOffline	)

	SET @NewUserID = SCOPE_IDENTITY ()

	SELECT @NewUserID
	RETURN

END



-- SQL_STORED_PROCEDURE API_TTS_AddUserBranches
CREATE PROCEDURE API_TTS_AddUserBranches
	 @CompanyID				INT, @LanguageID	INT, @AdminUserID		 INT, @UserID			INT, @BranchID			INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= SU.ID				, 
		   @UserStatusID	= SU.Active			,
		   @AccountStatusID	= SU.Active			,
		   @AccountID		= A.ID
		FROM SysUser SU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = SU.CompanyID
	WHERE  SU.ID = @AdminUserID


--- ######### (1) Account  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	----CHECKTHE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM SysUser 
	WHERE CompanyID = @AccountID
	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
		SET @ErrorMassege	= 'Number of User Is Full, Please Contact The support system'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

	SET @CountUserBranch = 0 

	SELECT @CountUserBranch = COUNT(ID) 
		FROM Sys_UserCompanyBranches
	WHERE UserID = @UserID 
	AND CompanyBranchID = @BranchID
	
	IF ISNULL(@CountUserBranch,0)  > 0
	BEGIN
		SET @ErrorMassege	= 'The Selected Branch Is already added to this User'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	ELSE 
	BEGIN 
		INSERT INTO Sys_UserCompanyBranches
		( CompanyID			,CompanyBranchID	,UserID	 )
		 VALUES
		( @CompanyID		,@BranchID			,@UserID )
	END

END



-- SQL_STORED_PROCEDURE API_TTS_BulkLogs
CREATE PROCEDURE API_TTS_BulkLogs
		@CompanyID		INT				, @LanguageID			INT				, @TransType	VARCHAR(250)	,
		@UserID			INT				, @DeviceMacAddress		VARCHAR(250)	, @UserTime		DATETIME		,
		@Latitude		DECIMAL(18,6)	, @Longitude			DECIMAL(18,6)	, @zoom			DECIMAL(18,6)	, @Barcode varchar(255)		
AS
BEGIN
	DECLARE @AccountID					INT
	DECLARE @BranchID					INT
	DECLARE @DATE						DATETIME
	DECLARE @IssueNote					VARCHAR(200)
	DECLARE @MapUrl						varchar(MAX)
	DECLARE @AccountMapUrl				varchar(MAX)
	DECLARE @DistanceVariance			DECIMAL(18,6)

	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	
	---- ######### FETCH DATA FROM User #########
	SELECT @AccountID = CompanyID 	
		FROM SysUser
	WHERE ID = @UserID

	---- ######### CHECK THE BRANCH TAHT CHECKED IN BY USER #########
	SELECT @BranchID = CompanyBranchID 
		FROM Sys_UserCompanyBranches
	WHERE UserID = @UserID


	SET @IssueNote = 'Offline Log'

	INSERT INTO HrTmsDailyLogs  
	(CompanyID			, CompanyBranchID	, EmpID		, ValidateCheck		, LogDateTime	, ServerLogDateTime		, MapUrl	, Barcode	, OfflineFlag	)
	VALUES
	(@AccountID			, @BranchID			, @UserID	, @TransType		, @UserTime		, NULL					, @MapUrl	, @Barcode	, 1				)	
END



-- SQL_STORED_PROCEDURE API_TTS_Calendar_Edit
CREATE PROCEDURE [dbo].[API_TTS_Calendar_Edit] 
	 @CompanyID				INT, @UserID		 INT, @CalendarID			INT , @CalendarDescription	VARCHAR(200)	, @LanguageID	INT	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @CalendarCount				INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

--- ######## Edit The Calendr Info ########### 

	SELECT @CalendarCount = COUNT(ID)
		FROM HrTmsCalendars
	WHERE ID = @CalendarID

	IF (@CalendarCount  = 0		)
	BEGIN

		INSERT INTO HrTmsCalendars
				( CompanyID		, DescriptionEn			, DescriptionAr			, CalendarVersionID	)
		VALUES
				( @CompanyID	, @CalendarDescription	, @CalendarDescription	, null				)

		SET @CalendarID	= SCOPE_IDENTITY()

	END
	ELSE
	BEGIN

		UPDATE	HrTmsCalendars
			SET	DescriptionEn = @CalendarDescription	, 
				DescriptionAr = @CalendarDescription
		WHERE ID  = @CalendarID

	END

	EXECUTE HrTmsCalendars_Create NULL, @CalendarID , @CompanyID , @UserID , @LanguageID

	SELECT @CalendarID
	RETURN

	

END



-- SQL_STORED_PROCEDURE API_TTS_CalendarPeriods_Edit
CREATE PROCEDURE [dbo].[API_TTS_CalendarPeriods_Edit]
	 @CompanyID			INT			, @UserID		INT			, @CalendarPeriodID	INT	, @CalendarID	INT		,
	 @CalendarTypeID	INT			, @Saturday		BIT			, @Sunday			BIT	, @Monday		BIT		,
	 @Tuesday			BIT			, @Wednesday	BIT			, @Thursday			BIT	, @Friday		BIT		,
	 @Priority			INT			, @LanguageID	INT	
AS
BEGIN
	DECLARE @PeriodDescriptionEn		NVARCHAR(250)
	DECLARE @PeriodDescriptionAr		NVARCHAR(250)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @StartTime					DATETIME
	DECLARE @EndTime					DATETIME
	DECLARE @Duration					Decimal(16,8)

	DECLARE @CalendarPeriodCount		INT


--- ######## Edit The Calendr Info ########### 

	SELECT @CalendarPeriodCount	= COUNT(ID)
		FROM HrTmsCalendarPeriods
	WHERE ID = @CalendarPeriodID
	
	SELECT	@PeriodDescriptionEn = DescriptionEn,
			@PeriodDescriptionAr = DescriptionAr,
			@StartTime = StartTime,
			@Duration = Duration,
			@EndTime = EndTime
		FROM	HrTmsCalendarTypes
	WHERE ID = @CalendarTypeID

	IF (@CalendarPeriodCount	  = 0		)
	BEGIN

		INSERT INTO HrTmsCalendarPeriods
        (	CompanyID				, CalendarID			, Priority		, CalendarTypeID		,
			DescriptionEn			, DescriptionAr			, StartTime		, Duration				,
			EndTime					, PreOvertimeDuration	, Saturday		, Sunday				,
			Monday					, Tuesday				, Wednesday		, Thursday				,
			Friday												
		)

		VALUES
		(	@CompanyID				, @CalendarID			, @Priority		, @CalendarTypeID		,
			@PeriodDescriptionEn	, @PeriodDescriptionAr	, @StartTime	, @Duration				,
			@EndTime				, NULL					, @Saturday		, @Sunday				,
			@Monday					, @Tuesday				, @Wednesday	, @Thursday				,
			@Friday											
		)

		SET @CalendarPeriodID = SCOPE_IDENTITY()

	END
	ELSE
	BEGIN

		UPDATE HrTmsCalendarPeriods
			SET 
				DescriptionEn	= @PeriodDescriptionEn	,
				DescriptionAr	= @PeriodDescriptionAr	,
				StartTime		= @StartTime			,
				Duration		= @Duration				,
				EndTime			= @EndTime				,
				Saturday		= @Saturday				, 
				Sunday			= @Sunday				,
				Monday			= @Monday				,
				Tuesday			= @Tuesday				,
				Wednesday		= @Wednesday			,
				Thursday		= @Thursday				, 
				Friday			= @Friday				,
				Priority		= @Priority
			WHERE ID = @CalendarPeriodID
	
	END

	EXECUTE HrTmsCalendarPeriods_Create NULL , @CalendarPeriodID , @CompanyID , @UserID , @LanguageID

	SELECT @CalendarPeriodID 
	RETURN

END



-- SQL_STORED_PROCEDURE API_TTS_Calendars_Delete
CREATE PROCEDURE [dbo].[API_TTS_Calendars_Delete]
	 @CompanyID				INT	, @UserID			INT	, @CalendarID		INT	, @LanguageID		INT
	
AS
BEGIN
	
	DECLARE @ErrorMessage		VARCHAR(250)
	DECLARE @COUNT				INT
	
	SELECT @COUNT = count(ID)
		FROM HrTmsCalendars 
	WHERE ID = @CalendarID

	IF ( @COUNT > 0 )
	BEGIN

		DELETE FROM	HrTmsCalendarVersions
			WHERE CalendarID = @CalendarID

		DELETE FROM	HrTmsCalendarPeriods
			WHERE CalendarID = @CalendarID

		DELETE FROM HrTmsCalendars
			WHERE ID = @CalendarID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Calendar ID Does not Exist'
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' التقويم غير موجود' 
				
			RAISERROR(@ErrorMessage, 18 , 1)
			RETURN

	END

	Select 'Done' 
	RETURN

End


-- SQL_STORED_PROCEDURE API_TTS_CalendarType_Edit
CREATE PROCEDURE [dbo].[API_TTS_CalendarType_Edit] 
	 @CompanyID			INT			 , @UserID			INT			, @CalendarTypeID		INT			,
	 @Description		Varchar(200) , @FromDate		DATETIME	, @ToDate				DATETIME	,
	 @StartTime			DATETIME	 , @EndTime			DATETIME	, @BreakFlag			BIT			,
	 @LanguageID		INT	

AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CalendarTypeCount			INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()




		SELECT @CalendarTypeCount	= COUNT(ID)
			FROM HrTmsCalendarTypes
		WHERE ID = @CalendarTypeID
		
		IF (@CalendarTypeCount	  = 0		)
		BEGIN 

			INSERT INTO HrTmsCalendarTypes
                (	CompanyID	, DescriptionEn	, DescriptionAr		, FromDate	, 
					ToDate		, BreakFlag		, StartTime			, Duration	, 
					EndTime														)
			VALUES
				(	@CompanyID	, @Description 	, @Description		, @FromDate ,
					@ToDate		, @BreakFlag	, @StartTime		, NULL		,
					@EndTime													)

			SET @CalendarTypeID	= SCOPE_IDENTITY()

			

		END 
		ELSE
		BEGIN 

			UPDATE HrTmsCalendarTypes
				SET BreakFlag		= @BreakFlag		,
					DescriptionEn	= @Description		,
					DescriptionAr	= @Description		,
					ToDate			= @ToDate			,
					FromDate		= @FromDate			,
					StartTime		= @StartTime		,
					EndTime			= @EndTime			
			WHERE ID = @CalendarTypeID

		END


		SELECT	@CalendarTypeID 
		RETURN

		EXECUTE HrTmsCalendarTypes_Create NULL , @CalendarTypeID , @companyID , @UserID , @LanguageID

		
END



-- SQL_STORED_PROCEDURE API_TTS_CalendarTypes_Delete
CREATE PROCEDURE [dbo].[API_TTS_CalendarTypes_Delete]
	 @CompanyID				INT	, @UserID			INT	, @CalendarTypeID		INT	, @LanguageID		INT
	
AS
BEGIN
	
	DECLARE @ErrorMessage		VARCHAR(250)
	DECLARE @COUNT				INT
	
	SELECT @COUNT = count(ID)
		FROM HrTmsCalendarTypes 
	WHERE ID = @CalendarTypeID

	IF  @COUNT > 0 
	BEGIN

		DELETE FROM HrTmsCalendarTypeVersions
			WHERE CalendarTypeID = @CalendarTypeID

		DELETE FROM HrTmsCalendarTypes
			WHERE ID = @CalendarTypeID

		Select 'Done' 
		RETURN
	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Calendar Types ID Does not Exist'
			
			IF @LanguageID = 2
				SET @ErrorMessage = '  نوع التقويم غير موجود' 
				
			RAISERROR(@ErrorMessage, 18 , 1)
			RETURN

	END

	

End


-- SQL_STORED_PROCEDURE API_TTS_ChangePassword
CREATE PROCEDURE API_TTS_ChangePassword
		@CompanyID		INT				, @LanguageID		INT				, 	
		@UserID			INT				, @OldPassword		VARCHAR(250)	,
		@NewPassword	VARCHAR(250)					
AS
BEGIN
		DECLARE @OldUserPassword	VARCHAR(250)


		SELECT @OldUserPassword = TempPassword
			FROM  SysUser
		WHERE ID = @UserID

			IF @OldUserPassword IS NULL
			BEGIN 

				SELECT @OldUserPassword = Password
					FROM  TrioUsers
				WHERE ID = @UserID

			END
		
		IF 	@OldUserPassword = @OldPassword
		BEGIN

			UPDATE SysUser
				SET	 TempPassword = @NewPassword
			WHERE ID = @UserID

			UPDATE TrioUsers
				SET	 Password = @NewPassword
			WHERE ID = @UserID

			SELECT 'Updated Successfully '
			RETURN 

		END
		ELSE 
		BEGIN
			SELECT 'The Old Password is Wrong. '
			RETURN 
		END
		
END



-- SQL_STORED_PROCEDURE API_TTS_CheckIn
CREATE PROCEDURE [dbo].[API_TTS_CheckIn]
	 @CompanyID				INT				, @UserID			INT				, @UserTime				DATETIME		,  
	 @Barcode				VARCHAR(255)	, @DeviceType		VARCHAR(250)	, @AppUserSecurityCode	VARCHAR(250)	, 
	 @MapUrl				VARCHAR(MAX)	, @Address			VARCHAR(250)	, @LanguageID			INT	
AS
BEGIN
	DECLARE @AccountID				INT					DECLARE @BranchID					INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage			VARCHAR(MAX)		DECLARE @ReturnValue				VARCHAR(MAX)			
	DECLARE @AccountMapUrl			varchar(MAX)		DECLARE @DistanceVariance			DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus				VARCHAR(200)		DECLARE @AccountStatus				VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime				DATETIME			DECLARE @UserBranchValidation		BIT						DECLARE @CalendarID					INT											
	DECLARE @IssuedNote				varchar(MAX)		DECLARE @OverTimeMinutes			DECIMAL(18,2)			DECLARE @IssuedNote1				varchar(MAX)		
	DECLARE @IssuedNote2			varchar(MAX)		DECLARE @LeaveMinutes				DECIMAL(18,2)			DECLARE @IssuedNote3				varchar(MAX)
	DECLARE @IssuedNoteAr			varchar(MAX)		DECLARE @IssuedNote1Ar				varchar(MAX)		
	DECLARE @IssuedNote2Ar			varchar(MAX)		DECLARE @IssuedNote3Ar				varchar(MAX)
	DECLARE @LateMinutes			DECIMAL(18,2)		DECLARE @EarlyMinutes				DECIMAL(18,2)
	DECLARE @IssuedFlag				BIT					DECLARE @UserHomeMapUrl				VARCHAR(MAX)			DECLARE @WorkAtHome					BIT
	DECLARE @UserHomeLatitude		DECIMAL(18,6)		DECLARE @UserHomeLongitude			DECIMAL(18,6)			DECLARE @UserHomezoom				DECIMAL(18,6)		
	DECLARE @AtHome					BIT					DECLARE @UserBranchMapUrl			varchar(MAX)			DECLARE @BranchMapUrl				VARCHAR(MAX)
	DECLARE @UserBranchLatitude		DECIMAL(18,6)		DECLARE @UserBranchLongitude		DECIMAL(18,6)			DECLARE @UserBranchzoom				DECIMAL(18,6)	
	DECLARE @BranchLatitude			DECIMAL(18,6)		DECLARE @BranchLongitude			DECIMAL(18,6)			DECLARE @NotUserBranchDescriptionEn	VARCHAR(200)		
	DECLARE @Branchzoom				DECIMAL(18,6)		DECLARE @AccountLatitude			DECIMAL(18,6)			DECLARE @AccountLongitude			DECIMAL(18,6)
	DECLARE @Accountzoom			DECIMAL(18,6)		DECLARE @AllowedDistanceVariance	DECIMAL(18,6)			DECLARE @CountUserBranch			INT					
	DECLARE @UserBranchID			INT					DECLARE @CountNotUserBranch			INT						DECLARE @NotUserBranchID			INT
	DECLARE @ErrorMassege			VARCHAR(200)		DECLARE @ReturnedErrorMassege		VARCHAR(200)			DECLARE @NotUserBranchDescriptionAr	VARCHAR(200)
	DECLARE @DateName				VARCHAR(200)
	DECLARE @CalendarTransTypeID	INT					DECLARE @FromDate					DATETIME				DECLARE @ToDate						DATETIME
	DECLARE @StartTime				DATETIME			DECLARE @EndTime					DATETIME				DECLARE @CalendarTransID			INT
	DECLARE @Friday					BIT					DECLARE @Saturday					BIT						DECLARE @Sunday						BIT	
	DECLARE @Monday					BIT					DECLARE @Tuesday					BIT						DECLARE @Wednesday					BIT	
	DECLARE @Thursday				BIT					DECLARE @BreakFlag					BIT						
	DECLARE @UserStartTime			DATETIME			DECLARE @UserEndTime				DATETIME
	DECLARE @CountUserDevice		INT					DECLARE @UserDeviceID				INT						DECLARE @CountOnHoldUserDevice		INT
	DECLARE @EnforceBracode			BIT					DECLARE @UserBranchBarcode			varchar(255)			DECLARE @AccountBranchBarcode		varchar(255)
	DECLARE @CountBarcodeDigit		INT					DECLARE @FinalBarcode				varchar(255)
	DECLARE @EmpID					int					DECLARE @DeviceID					INT						DECLARE @HrTmsDailyLogsID			INT	
	DECLARE @status					varchar(50)			DECLARE @LogDateTime				DATETIME
	DECLARE @SOSAllowed				BIT					DECLARE @AllowOffline				BIT						DECLARE @UserBranchValidationHR		BIT						
	DECLARE @WorkAtHomeHR			BIT					DECLARE @HomeMapUrl					VARCHAR(200)			DECLARE @EnforceBracodeHR			BIT			
	DECLARE @TimeZone				VARCHAR(200)		DECLARE @AutoCheckEveryMinutes		INT			
	
	SET @DATE		 = (SELECT GETDATE())
	SET @DateName	 = (SELECT DATENAME(W,(SELECT GETDATE())) )

	SELECT @EmpID=ID
	FROM HrEmpTable
	WHERE UserID=@UserID

	SELECT @DeviceID = ID , @status = StatusID
		FROM TrioUserDevices
	WHERE UserID					= @UserID	
			AND DeviceType			= @DeviceType
			AND AppUserSecurityCode = @AppUserSecurityCode

	SELECT	@SOSAllowed				= ISNULL(SOSAllowed				, '') , @AllowOffline			= ISNULL(AllowOffline			, '')	,
			@UserBranchValidationHR = ISNULL(UserBranchValidation	, '') , @WorkAtHomeHR			= ISNULL(WorkAtHome				, '')	,
			@HomeMapUrl				= ISNULL(HomeMapUrl				, '') , @EnforceBracodeHR		= ISNULL(EnforceBracode			, '')	,
			@TimeZone				= ISNULL(TimeZone				, '') , @AutoCheckEveryMinutes	= ISNULL(AutoCheckEveryMinutes  , '')
		FROM HrEmpTable
	WHERE UserID	= @UserID

	--SELECT TOP (1) @LogDateTime = LogDateTime
	--	FROM  HrTmsDailyLogs 
	--WHERE LogDateTime = CONVERT(DATE,GETDATE()) 
	--		AND LogType = 'CheckIn'
	--ORDER BY LogDateTime ASC
			
---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= U.Active									, 
			@AccountID					= H.EmpCompanyID							,
			@CalendarID					= H.CalendarID								,
			@UserBranchValidation		= ISNULL(H.UserBranchValidation		, 0)	,
			@AllowedDistanceVariance	= ISNULL(P.AllowedDistanceVariance	, 0)	, 
			@UserHomeMapUrl				= H.HomeMapUrl								,
			@WorkAtHome					= ISNULL(H.WorkAtHome				, 0 )	,
			@EnforceBracode				= ISNULL(P.EnforceBracode			, 0 )	
		FROM   HrEmpTable H
			LEFT JOIN TrioTracerParameter P ON P.CompanyID = @CompanyID
			LEFT JOIN SysUser U ON U.ID = H.UserID
	WHERE H.UserID = @UserID

------######## BRACODE SUBSTRING: DELETE THE LAST CHARACTER ONLY ######## من الكرستال ريبورت
	IF ISNULL(@Barcode , '' ) <> ''
	BEGIN
		SET @CountBarcodeDigit	= (SELECT LEN (@Barcode))

		IF @CountBarcodeDigit > 1
		BEGIN
			SET @FinalBarcode		= (SELECT SUBSTRING(@Barcode, 1	, (@CountBarcodeDigit - 1))) 
			--SET @Barcode = @FinalBarcode
		END
	END

----- (2) IF The Device is blocked 
	SET @CountOnHoldUserDevice = 0 

	SELECT @UserDeviceID = ID 
		FROM TrioUserDevices
	WHERE AppUserSecurityCode		= @AppUserSecurityCode
	--AND TrioUserDevices.ApplicationName	= 'TrioTracer'
	AND ApplicationName ='TrioTracer'
	AND UserID			= @UserID

	IF ISNULL(@UserDeviceID,0) > 0 
	BEGIN
		SELECT @CountOnHoldUserDevice = COUNT(ID)
			FROM TrioUserDevices
		WHERE ID		= @UserDeviceID
		AND StatusID	IN ( 'OnHold' , 'Blocked' , 'Deleted' )

		IF ISNULL(@CountOnHoldUserDevice,0) > 0
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage	= '10: ' + 'Sorry! This Device is not Confirmed , Please contact Administration Team' 
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage	= '10: ' + 'عذراً! هذا الجهاز غير مفعل ، يرجى التواصل مع فريق الادارة' 
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END

	IF @status <> 'Confirmed'
	BEGIN
		SET @ErrorMessage	= 'Please Wait for Your Account Manager to Confirm your device, Thanks'
			
		IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = 'يرجى انتظار مدير حسابك لتأكيد جهازك ، شكرًا'
			END
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
	--ELSE IF ISNULL(@UserDeviceID,0) = 0   --- Code 20 : that mean at front end will call api : CheckDeviceValidaty
	--BEGIN
	--	--INSERT INTO AccountUserDevices
	--	--	( CompanyID		, UserID		, StatusID	, DeviceType	, DeviceMacAddress , DeviceID)
	--	--VALUES
	--	--	( @CompanyID	, @UserID		, 'OnHold'	, @DeviceType	, @AppUserSecurityCode , @DeviceID)
		 
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMessage	= '20: ' + 'Please Wait the Administartion Team to Confirm your device, Thanks' 
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMessage	= '20: ' +'يرجى التواصل مع الادارة لاعتماد جهازك' 
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--END
--- ######### CHECK IF USER VALIDATION  ##########
	------VALIDATION(1): CHECK IF USER ACTIVE ------ 
	--IF @UserStatus <> 'Active' 
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMessage = '40: ' +'Your User is Not Active, Please contact Your  Manager'
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMessage = '40: ' +'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--END

	------ VALIDATION(2): CHECK IF ACCOUNT ACTIVE ------ 
	--IF @AccountStatus <> 'Active' 
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMessage = '50: ' +'Your Manager Account is Not Active, Please contact The Administration Team'
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMessage = '50: ' +'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--END
	-------- VALIDATION(3):  CHECK IF ACCOUNT Expired ------
	--IF CONVERT(DATE,@ExpiryDate) < CONVERT(DATE,@DATE)
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMessage =  '60: ' +'Your Manager Account is Expired, Please contact The Administration Team'
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMessage =  '60: ' +'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--END

	------ VALIDATION(4): CHECK IF BRANCH USER VALIDATION ------
	IF ISNULL(@UserBranchValidation , 0 ) = 1
	BEGIN
		SET @CountUserBranch = 0 
		
		SELECT @CountUserBranch = COUNT(ID)
			FROM Sys_UserCompanyBranches
		WHERE UserID = @UserID

		IF ISNULL(@CountUserBranch,0) = 0 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = '80: ' +'You Can not Check-In, While your user is not assigned to any Branch, Please contact your Manager'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = '80: ' +'لا يمكنك تسجيل الدخول  بينما المستخدم الخاص بك غير معرف على اي فرع ، يرجى التواصل مع الادارة '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END
	------ VALIDATION(5): CHECK IF ENFORCE BARCODE IS ONE WHILE BARCODE IS NULL------
	IF ISNULL(@EnforceBracode , 0 ) = 1 AND ISNULL(@Barcode, '') = '' 
	BEGIN

		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage =  '90: ' +'You should Sign In Again '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage =  '90: ' +'يرجى تسجيل الدخول مرة اخرى '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END
	------ VALIDATION(6): CHECK IF ENFORCE BARCODE IS ON WHILE BARCODE IS NULL------
	IF ISNULL(@EnforceBracode , 0 ) = 1
	BEGIN
		SELECT @AccountBranchBarcode = Barcode 
			FROM Sys_CompanyBranches 
		WHERE CompanyID = @CompanyID

		IF ISNULL(@AccountBranchBarcode, '') = '' 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage =  'Please contact your Manager to define your branch Barcode beacause you must check-in by Barcode'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = ' يرجى التواصل مع الادارة لتعريف الباركود للافرع الخاصة بك ، بحيث وجب الدخول عن طريق الباركود فقط '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END
	----- ######### USER CALENDAR #########
	IF ISNULL(@CalendarID , 0 )  > 0 
	--BEGIN
		--DECLARE AccountUserCalendarTrans CURSOR FOR
			--SELECT  CT.ID , CalendarTransTypeID , StartTime , EndTime  , FromDate, ToDate , Friday , Saturday , Sunday , Monday , Tuesday , Wednesday , Thursday , BreakFlag
			--	FROM AccountUserCalendarTrans CT
			--	LEFT JOIN AccountUserCalendars C ON C.ID = CT.CalendarID
			--	LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
			--WHERE	C.AccountID	= @AccountID
			--	AND C.ID		= @CalendarID
			--	AND (FromDate	IS NOT NULL OR ToDate IS NOT NULL) 
			--	AND CONVERT(DATE, @DATE) BETWEEN CONVERT(DATE,FromDate ) AND  CONVERT(DATE,ToDate)
			--	AND ISNULL(CTT.BreakFlag , 0 ) = 0 
		
		--OPEN AccountUserCalendarTrans
			
		--FETCH NEXT FROM AccountUserCalendarTrans INTO	@CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime		, @FromDate		, @ToDate	 , 
		--												@Friday				, @Saturday					, @Sunday		, @Monday		, @Tuesday		, @Wednesday , 
		--												@Thursday			, @BreakFlag
		--WHILE @@FETCH_STATUS = 0
		--BEGIN
		--	 IF ISNULL(@Friday,0) = 0 AND @DateName = 'Friday'
		--	 BEGIN 
		--		SET @UserEndTime = @EndTime
		--	 END
		--	 IF ISNULL(@Saturday,0) = 0 AND @DateName = 'Saturday'
		--	 BEGIN 
		--		SET @UserEndTime = @EndTime
		--	 END
		--	 IF ISNULL(@Sunday,0) = 0 AND @DateName = 'Sunday'
		--	 BEGIN 
		--		SET @UserEndTime = @EndTime
		--	 END
		--	 IF ISNULL(@Monday,0) = 0 AND @DateName = 'Monday'
		--	 BEGIN 
		--		SET @UserEndTime = @EndTime
		--	 END
		--	 IF ISNULL(@Tuesday,0) = 0 AND @DateName = 'Tuesday'
		--	 BEGIN 
		--		SET @UserEndTime = @EndTime
		--	 END
		--	 IF ISNULL(@Wednesday,0) = 0 AND @DateName = 'Wednesday'
		--	 BEGIN 
		--		SET @UserEndTime = @EndTime
		--	 END
		--	 IF ISNULL(@Thursday,0) = 0 AND @DateName = 'Thursday'
		--	 BEGIN 
		--		SET @UserEndTime = @EndTime
		--	 END
			 	
		--FETCH NEXT FROM AccountUserCalendarTrans INTO	 @CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime	, @FromDate		, @ToDate	 , 
		--												 @Friday			, @Saturday					, @Sunday		, @Monday	, @Tuesday		, @Wednesday , 
		--												 @Thursday			, @BreakFlag 
		--END
		--CLOSE AccountUserCalendarTrans
		--DEALLOCATE AccountUserCalendarTrans
	--END
	--ELSE 
	--BEGIN
	--	SET @ErrorMessage = 'You Are Not Assigned to Any Calendar which is valid for today , Please contact Your Account Manager'
	--	RAISERROR(@ErrorMessage , 18 , 2)
	--	RETURN
	--END

---- IF THERE IS NO DATE DEFINED AT TYPE (Example: Work ) 
	--IF @UserEndTime IS NULL AND @CalendarID IS NOT NULL
	--BEGIN 
	--	SET @UserEndTime = (SELECT EndTime
	--							FROM AccountUserCalendarTrans CT
	--							LEFT JOIN AccountUserCalendars C ON C.ID = CT.CalendarID
	--							LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
	--						WHERE	C.AccountID	= @AccountID
	--							AND C.ID		= @CalendarID
	--							AND (FromDate	IS NULL AND ToDate IS NULL) 
	--							AND ISNULL(CTT.BreakFlag , 0 ) = 0 )
	--END


---- ######### USER LOCATION VALIDATION  #########
	---1) CHECK BRANCH THAT ASSIGNED To USER
	SET @CountUserBranch		= 0 

	SELECT @CountUserBranch		= COUNT(ID) 
		FROM Sys_UserCompanyBranches
	WHERE UserID = @UserID

	IF ISNULL(@CountUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranchUsers CURSOR FOR
			SELECT  B.ID ,  MapUrl 
				FROM Sys_CompanyBranches B
				LEFT JOIN Sys_UserCompanyBranches BU ON  BU.CompanyBranchID = B.ID
			WHERE B.CompanyID = @CompanyID
			AND BU.UserID	  = @UserID
		
		OPEN AccountBranchUsers
			
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID , @UserBranchMapUrl
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @UserBranchLatitude = ( SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"latitude":', @UserBranchMapUrl) + LEN('"latitude":'), 
							CHARINDEX(',"longitude":', @UserBranchMapUrl) 
							- CHARINDEX('"latitude":', @UserBranchMapUrl) - LEN('"latitude":')))

			SET @UserBranchLongitude = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"longitude":', @UserBranchMapUrl) + LEN('"longitude":'), 
							CHARINDEX(',"zoom":', @UserBranchMapUrl) 
							- CHARINDEX('"longitude":', @UserBranchMapUrl) - LEN('"longitude":')) )

			SET @UserBranchzoom = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"zoom":', @UserBranchMapUrl) + LEN('"zoom":'), 
							CHARINDEX('}', @UserBranchMapUrl) 
							- CHARINDEX('"zoom":',@UserBranchMapUrl) - LEN('"zoom":')))
			
			SET @DistanceVariance = 0
			--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserBranchLatitude, @Latitude, @UserBranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = @UserBranchID
			END
		
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID, @UserBranchMapUrl 
		 
		END
		CLOSE AccountBranchUsers
		DEALLOCATE AccountBranchUsers
	END

	---2) CHECK USER HOME MAP URL 
	IF @WorkAtHome = 1 
	BEGIN
		IF ISNULL(@UserHomeMapUrl , '' ) <> ''
		BEGIN
			SET @UserHomeLatitude = ( SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"latitude":', @UserHomeMapUrl) + LEN('"latitude":'), 
									CHARINDEX(',"longitude":', @UserHomeMapUrl) 
									- CHARINDEX('"latitude":', @UserHomeMapUrl) - LEN('"latitude":')))

			SET @UserHomeLongitude = (SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"longitude":', @UserHomeMapUrl) + LEN('"longitude":'), 
									CHARINDEX(',"zoom":', @UserHomeMapUrl) 
									- CHARINDEX('"longitude":', @UserHomeMapUrl) - LEN('"longitude":')) )

			SET @UserHomezoom		= (SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"zoom":', @UserHomeMapUrl) + LEN('"zoom":'), 
									CHARINDEX('}', @UserHomeMapUrl) 
									- CHARINDEX('"zoom":',@UserHomeMapUrl) - LEN('"zoom":')))

			SET @DistanceVariance = 0
			--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserHomeLatitude, @Latitude, @UserHomeLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = 0
				SET @AtHome = 1 
			END
		END
	END
	---3) CHECK BRANCH THAT NOT ASSIGNED To USER
	SET @CountNotUserBranch		= 0 

	SELECT  @CountNotUserBranch		= COUNT(B.ID) 
		FROM Sys_CompanyBranches B
		LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
	WHERE B.CompanyID = @AccountID
	AND BU.ID IS NULL

	IF ISNULL(@CountNotUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranches CURSOR FOR
			SELECT  B.ID ,  MapUrl , B.DescriptionEn , B.DescriptionAr
				FROM Sys_CompanyBranches B
				LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
			WHERE B.CompanyID = @AccountID
			AND BU.ID IS NULL
		
		OPEN AccountBranches
			
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF ISNULL(@BranchMapUrl , '' ) <> '' 
			BEGIN
				SET @BranchLatitude = ( SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"latitude":', @BranchMapUrl) + LEN('"latitude":'), 
									CHARINDEX(',"longitude":', @BranchMapUrl) 
									- CHARINDEX('"latitude":', @BranchMapUrl) - LEN('"latitude":')))

				SET @BranchLongitude = (SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"longitude":', @BranchMapUrl) + LEN('"longitude":'), 
									CHARINDEX(',"zoom":', @BranchMapUrl) 
									- CHARINDEX('"longitude":', @BranchMapUrl) - LEN('"longitude":')) )

				SET @Branchzoom		= (SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"zoom":', @BranchMapUrl) + LEN('"zoom":'), 
									CHARINDEX('}', @BranchMapUrl) 
									- CHARINDEX('"zoom":',@BranchMapUrl) - LEN('"zoom":')))
				
				SET @DistanceVariance = 0
				--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@BranchLatitude, @Latitude, @BranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID	 = @NotUserBranchID
					
					SET @IssuedNote1	 = 'User Signed In From Branch '+ @NotUserBranchDescriptionEn +' that Not Assigned to him'
					SET @IssuedNote1Ar	 = 'تم تسجيل دخول المستخدم من فرع '+ @NotUserBranchDescriptionAr +'غير المصرح له '
				END
			END
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID, @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
		 
		END
		CLOSE AccountBranches
		DEALLOCATE AccountBranches
	END

	---4) CHECK BRANCH VALIDATION CONTROL FOR USER
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
		AND ISNULL(@UserBranchValidation	, 0		)	= 1
	BEGIN 
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege	= 'لا يمكنك تسجيل الدخول خارج افرع الشركة الخاصة بك'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN		
		END
		ELSE IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege	= 'You Can not Check-In outside Of Your Branches'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN	
		END
	END

	---5) If There is no control at Branch Validation 
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
	BEGIN 
		SET @IssuedNote3Ar = 'تم تسجيل الدخول من خارج افرع الشركة'	
		SET @IssuedNote3 = 'Checked-In Outside of Your Company Branch Locations'
		
	END

	
	----6) CHECK IF Enforce Barcode Is On for User's Account
	IF ISNULL(@EnforceBracode , 0 ) = 1 AND ( ISNULL(@Barcode,'') <> '' OR @Barcode = 'null') AND ISNULL(@BranchID, 0)> 0
	BEGIN
		SELECT @UserBranchBarcode = Barcode 
			FROM Sys_CompanyBranches 
		WHERE ID = @BranchID

		IF ISNULL(@Barcode,0) <> ISNULL(@UserBranchBarcode,0) 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = 'The Barcode is wrong'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = 'رقم الباركود المدخل خاطىء '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END


---- ######### CHECK ISSUES #########
---(1) IF USER CHECKED IN BEFORE START TIME 
	IF CONVERT(TIME,@UserTime) > CONVERT(TIME,@StartTime)
	BEGIN
		SET @LateMinutes = DATEDIFF(MINUTE,@UserTime , @StartTime)

		--SET @IssuedNote2 = 'Late Minutes =' + CONVERT(VARCHAR(200),@LateMinutes) + ' Minutes  '
	END
---(2) IF USER CHECKED IN AFTER START TIME 
	IF CONVERT(TIME,@UserTime) < CONVERT(TIME,@StartTime)
	BEGIN
	SET @EarlyMinutes = DATEDIFF(HOUR,@UserTime , @StartTime)

	--	--SET @IssuedNote2 = 'Early Minutes =' + CONVERT(VARCHAR(200),@EarlyMinutes) + ' Minutes  '
	END

---- ######### INSERT AT User Logs #########
	SET @TransTime = DATEDIFF (Minute , @DATE , @UserTime)
	
	IF ISNULL(@IssuedNote1 , '' ) <> ''
	BEGIN 
		SET @IssuedNote	  = '- ' + @IssuedNote1
		SET @IssuedNoteAr = '- ' + @IssuedNote1Ar
		SET @IssuedFlag = 1
	END
	IF ISNULL(@IssuedNote2 , '' ) <> ''
	BEGIN 
		SET @IssuedNote		= ISNULL(@IssuedNote , '')	 + '- '+ @IssuedNote2 
		SET @IssuedNoteAr	= ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote2Ar 
		SET @IssuedFlag = 1
	END
	IF ISNULL(@IssuedNote3 , '' ) <> ''
	BEGIN 
		SET @IssuedNote	  = ISNULL(@IssuedNote , '') + '- '+ @IssuedNote3
		SET @IssuedNoteAr = ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote3Ar
		SET @IssuedFlag = 1
	END

	INSERT INTO HrTmsDailyLogs
		(	CompanyID			, EmpID					, LogType			, LogDateTime		,
			DeviceID			, ServerLogDateTime		, MapUrl			, ValidateCheck		,
			ValidateNote		, ValidateNoteAr		, Barcode			, LogStatusID		,
			Address
		)
	VALUES 
		(	@CompanyID			, @EmpID				, 'CheckIn'			, ISNULL(@UserTime,GETDATE())		, 
			@DeviceID			, @DATE					, @MapUrl			, @IssuedFlag						, 
			@IssuedNote			, @IssuedNoteAr			, @Barcode			, 'Synced'							,
			@Address
		)

	 SET @HrTmsDailyLogsID = SCOPE_IDENTITY() 
	 
	 --IF @LogDateTime = ''
	 --BEGIN

		SELECT @LogDateTime = LogDateTime 
			FROM HrTmsDailyLogs 
		WHERE ID = @HrTmsDailyLogsID

	 --END

	SELECT	TOP (1) ID								, CompanyID						, CompanyBranchID				, EmpID						,
					LogStatusID						, LogType						, @LogDateTime as LogDateTime	, ServerLogDateTime			,
					MapUrl							, Barcode						, DeviceID						, TMSEmpCode				,
					ImportID						, TmsEmployeeID					, Address						, @AutoCheckEveryMinutes AS AutoCheckEveryMinutes	,
					@SOSAllowed AS SOSAllowed		, @AllowOffline	AS AllowOffline	, @UserBranchValidationHR AS UserBranchValidation  		, 
					@WorkAtHomeHR AS WorkAtHome 	, @HomeMapUrl	AS HomeMapUrl	, @EnforceBracode AS EnforceBracodeHR	, @TimeZone AS	TimeZone					,
					Convert(Bit, IIF(LogType = 'CheckIn' ,	1	,	0	)) IsActive 
			FROM  HrTmsDailyLogs 
	WHERE ID = @HrTmsDailyLogsID
	ORDER BY ID DESC
	RETURN

END



-- SQL_STORED_PROCEDURE API_TTS_CheckOut
CREATE PROCEDURE [dbo].[API_TTS_CheckOut]
	 @CompanyID				INT				, @UserID				INT				, @UserTime				DATETIME		 ,  
	 @Barcode				VARCHAR(255)	, @DeviceType		VARCHAR(250)		, @AppUserSecurityCode	VARCHAR(250)	, 
	 @MapUrl				VARCHAR(MAX)	, @Address			VARCHAR(250)		,@LanguageID			INT	
AS
BEGIN
	DECLARE @AccountID					INT					DECLARE @BranchID					INT					DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage				VARCHAR(MAX)		DECLARE @ReturnValue				VARCHAR(MAX)		
	DECLARE @AccountMapUrl				varchar(MAX)		DECLARE @DistanceVariance			DECIMAL(18,6)		DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus					VARCHAR(200)		DECLARE @AccountStatus				VARCHAR(200)		DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime					DATETIME			DECLARE @UserBranchValidation		BIT					DECLARE @CalendarID					INT											
	DECLARE @IssuedNote					varchar(MAX)		DECLARE @OverTimeMinutes			DECIMAL(18,2)		DECLARE @IssuedNote1				varchar(MAX)		
	DECLARE @IssuedNote2				varchar(MAX)		DECLARE @LeaveMinutes				DECIMAL(18,2)		DECLARE @IssuedNote3				varchar(MAX)
	DECLARE @LateMinutes				DECIMAL(18,2)		DECLARE @EarlyMinutes				DECIMAL(18,2)
	DECLARE @IssuedNoteAr				varchar(MAX)		DECLARE @IssuedNote1Ar				varchar(MAX)		
	DECLARE @IssuedNote2Ar				varchar(MAX)		DECLARE @IssuedNote3Ar				varchar(MAX)
	DECLARE @IssuedFlag					BIT					DECLARE @UserHomeMapUrl				VARCHAR(MAX)		DECLARE @WorkAtHome					BIT
	DECLARE @UserHomeLatitude			DECIMAL(18,6)		DECLARE @UserHomeLongitude			DECIMAL(18,6)		DECLARE @UserHomezoom				DECIMAL(18,6)		
	DECLARE @AtHome						BIT					DECLARE @UserBranchMapUrl			varchar(MAX)		DECLARE @BranchMapUrl				VARCHAR(MAX)
	DECLARE @UserBranchLatitude			DECIMAL(18,6)		DECLARE @UserBranchLongitude		DECIMAL(18,6)		DECLARE @UserBranchzoom				DECIMAL(18,6)	
	DECLARE @BranchLatitude				DECIMAL(18,6)		DECLARE @BranchLongitude			DECIMAL(18,6)		DECLARE @NotUserBranchDescriptionEn	VARCHAR(200)		
	DECLARE @Branchzoom					DECIMAL(18,6)		DECLARE @AccountLatitude			DECIMAL(18,6)		DECLARE @AccountLongitude			DECIMAL(18,6)
	DECLARE @Accountzoom				DECIMAL(18,6)		DECLARE @AllowedDistanceVariance	DECIMAL(18,6)		DECLARE @CountUserBranch			INT					
	DECLARE @UserBranchID				INT					DECLARE @CountNotUserBranch			INT					DECLARE @NotUserBranchID			INT
	DECLARE @ErrorMassege				VARCHAR(200)		DECLARE @ReturnedErrorMassege		VARCHAR(200)		DECLARE @NotUserBranchDescriptionAr	VARCHAR(200)
	DECLARE @DateName					VARCHAR(200)															
	DECLARE @CalendarTransTypeID		INT					DECLARE @FromDate					DATETIME			DECLARE @ToDate						DATETIME
	DECLARE @StartTime					DATETIME			DECLARE @EndTime					DATETIME			DECLARE @CalendarTransID			INT
	DECLARE @Friday						BIT					DECLARE @Saturday					BIT					DECLARE @Sunday						BIT	
	DECLARE @Monday						BIT					DECLARE @Tuesday					BIT					DECLARE @Wednesday					BIT	
	DECLARE @Thursday					BIT					DECLARE @BreakFlag					BIT					
	DECLARE @UserStartTime				DATETIME			DECLARE @UserEndTime				DATETIME
	DECLARE @AllowCustomerVisit			BIT					DECLARE @AllowAddCustomer			BIT					DECLARE @CountCheckInLog			INT															
	DECLARE @LastVisit					INT					DECLARE @LastVisitCheckOutTime		DATETIME			DECLARE @CountUserDevice			INT
	DECLARE @UserDeviceID				INT					DECLARE @CountOnHoldUserDevice		INT
	DECLARE @EnforceBracode				BIT					DECLARE @UserBranchBarcode			varchar(255)		DECLARE @AccountBranchBarcode		varchar(255)
	DECLARE @CountBarcodeDigit			INT					DECLARE @FinalBarcode				varchar(255)
	DECLARE @EmpID						INT					DECLARE @DeviceID					INT					DECLARE @HrTmsDailyLogsID			INT
	DECLARE @status						varchar(50)			DECLARE @LogDateTime				DATETIME
	DECLARE @SOSAllowed					BIT					DECLARE @AllowOffline				BIT					DECLARE @UserBranchValidationHR		BIT						
	DECLARE @WorkAtHomeHR				BIT					DECLARE @HomeMapUrl					VARCHAR(200)		DECLARE @EnforceBracodeHR			BIT			
	DECLARE @TimeZone					VARCHAR(200)		DECLARE @AutoCheckEveryMinutes		INT	

	SET @DATE		= (SELECT GETDATE())
	SET @DateName	= (SELECT DATENAME(W,(SELECT GETDATE())) )
	

	SELECT @EmpID=ID
		FROM HrEmpTable
	WHERE UserID=@UserID

	SELECT @DeviceID = ID
		FROM TrioUserDevices
	WHERE UserID					= @UserID	
			AND DeviceType			= @DeviceType
			AND AppUserSecurityCode = @AppUserSecurityCode


---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.Active										, 
			@AccountID					= A.ID												,
			--@CalendarID					= AU.CalendarID										,
			--@UserBranchValidation		= ISNULL(AU.UserBranchValidation		, 0		)	,
			@AllowedDistanceVariance	= ISNULL(A.AllowedDistanceVariance		, 0		)	, 
			--@UserHomeMapUrl				= AU.HomeMapUrl										,
			--@WorkAtHome					= ISNULL(AU.WorkAtHome					, 0		)	, 
			--@AllowCustomerVisit			= ISNULL(AU.AllowCustomerVisits			, 0		)	,
			--@AllowAddCustomer			= ISNULL(AU.AllowAddCustomers			, 0		)	,
			@EnforceBracode				= ISNULL(EnforceBracode				, 0 )	
		FROM   SysUser AU
			LEFT JOIN TrioTracerParameter A ON A.ID = AU.CompanyID
	WHERE AU.ID = @UserID

	SELECT	@SOSAllowed				= ISNULL(SOSAllowed				, '') , @AllowOffline			= ISNULL(AllowOffline			, '')	,
			@UserBranchValidationHR = ISNULL(UserBranchValidation	, '') , @WorkAtHomeHR			= ISNULL(WorkAtHome				, '')	,
			@HomeMapUrl				= ISNULL(HomeMapUrl				, '') , @EnforceBracodeHR		= ISNULL(EnforceBracode			, '')	,
			@TimeZone				= ISNULL(TimeZone				, '') , @AutoCheckEveryMinutes	= ISNULL(AutoCheckEveryMinutes  , '')
		FROM HrEmpTable
	WHERE UserID	= @UserID
	
	SELECT TOP (1) @LogDateTime = LogDateTime
		FROM  HrTmsDailyLogs 
	WHERE LogDateTime = CONVERT(DATE,GETDATE()) 
			AND LogType = 'CheckOut'
	ORDER BY LogDateTime ASC

------######## BRACODE SUBSTRING: DELETE THE LAST CHARACTER ONLY ########
	IF ISNULL(@Barcode , '' ) <> ''
	BEGIN
		SET @CountBarcodeDigit	= (SELECT LEN (@Barcode))

		IF @CountBarcodeDigit > 1
		BEGIN
			SET @FinalBarcode		= (SELECT SUBSTRING(@Barcode, 1	, (@CountBarcodeDigit - 1))) 
			--SET @Barcode = @FinalBarcode
		END
	END

----- (2) IF The Device is blocked 
	SET @CountOnHoldUserDevice = 0 

	SELECT @UserDeviceID = ID 
		FROM TrioUserDevices
	WHERE AppUserSecurityCode	= @AppUserSecurityCode
	AND ApplicationName			= 'TrioTracer'
	AND UserID					= @UserID

	IF ISNULL(@UserDeviceID,0) > 0 
	BEGIN
		SELECT @CountOnHoldUserDevice = COUNT(ID)
			FROM TrioUserDevices
		WHERE ID		= @UserDeviceID
		AND StatusID	IN ( 'OnHold' , 'Blocked' , 'Deleted' )

		IF ISNULL(@CountOnHoldUserDevice,0) > 0
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage	= '10: ' + 'Sorry! This Device is not Confirmed , Please contact Administration Team' 
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage	= '10: ' + 'عذراً! هذا الجهاز غير مفعل ، يرجى التواصل مع فريق الادارة' 
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END

	IF @status <> 'Confirmed'
	BEGIN
		SET @ReturnedMsg	= 'Please Wait for Your Account Manager to Confirm your device, Thanks'
			IF @LanguageID = 2
				BEGIN
					SET @ReturnedMsg = 'يرجى انتظار مدير حسابك لتأكيد جهازك ، شكرًا'
				END
	ENd

	--ELSE IF ISNULL(@UserDeviceID,0) = 0   --- Code 20 : that mean at front end will call api : CheckDeviceValidaty
	--BEGIN
	--	--INSERT INTO AccountUserDevices
	--	--	( CompanyID		, UserID		, StatusID	, DeviceType	, DeviceMacAddress , DeviceID)
	--	--VALUES
	--	--	( @CompanyID	, @UserID		, 'OnHold'	, @DeviceType	, @AppUserSecurityCode , @DeviceID)
		 
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMessage	= '20: ' + 'Please Wait the Administartion Team to Confirm your device, Thanks' 
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMessage	= '20: ' +'يرجى التواصل مع الادارة لاعتماد جهازك' 
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--END

---- ########## Customer Visits Check Out #######
	SELECT @LastVisit		= MAX(ID) 
		FROM CRMActivities	
	WHERE  CreatedUser		=  @UserID
	
	IF ISNULL(@LastVisit, 0 ) > 0 
	BEGIN
		SELECT @LastVisitCheckOutTime = ActionTime 	
			FROM CRMActivities
		WHERE  ID				=  @LastVisit
	
		IF ISNULL(@LastVisitCheckOutTime ,'') = '' 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = '30: ' +'You Can not check out of the Work while you are not checked out from Customer'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = '30: ' +'لا يمكنك تسجيل الخروج من الدوام بينما لم يتم تسجيل الخروج من زيارة العميل'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END


----- ######### USER CALENDAR #########
	IF ISNULL(@CalendarID , 0 )  > 0 
	BEGIN
		--DECLARE AccountUserCalendarTrans CURSOR FOR
		--	SELECT  CT.ID , CalendarTransTypeID , StartTime , EndTime  , FromDate, ToDate , Friday , Saturday , Sunday , Monday , Tuesday , Wednesday , Thursday , BreakFlag
		--		FROM CRMActivities CT
		--		LEFT JOIN HrTmsCalendars C ON C.ID = CT.CalendarID
		--		LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
		--	WHERE	C.AccountID	= @AccountID
		--		AND C.ID		= @CalendarID
		--		AND (FromDate	IS NOT NULL OR ToDate IS NOT NULL) 
		--		AND CONVERT(DATE, @DATE) BETWEEN CONVERT(DATE,FromDate ) AND  CONVERT(DATE,ToDate)
		--		AND ISNULL(CTT.BreakFlag , 0 ) = 0 
		
		--OPEN AccountUserCalendarTrans
			
		FETCH NEXT FROM AccountUserCalendarTrans INTO	@CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime		, @FromDate		, @ToDate	 , 
														@Friday				, @Saturday					, @Sunday		, @Monday		, @Tuesday		, @Wednesday , 
														@Thursday			, @BreakFlag
		WHILE @@FETCH_STATUS = 0
		BEGIN
			 IF ISNULL(@Friday,0) = 0 AND @DateName = 'Friday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Saturday,0) = 0 AND @DateName = 'Saturday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Sunday,0) = 0 AND @DateName = 'Sunday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Monday,0) = 0 AND @DateName = 'Monday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Tuesday,0) = 0 AND @DateName = 'Tuesday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Wednesday,0) = 0 AND @DateName = 'Wednesday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Thursday,0) = 0 AND @DateName = 'Thursday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 	
		FETCH NEXT FROM AccountUserCalendarTrans INTO	 @CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime	, @FromDate		, @ToDate	 , 
														 @Friday			, @Saturday					, @Sunday		, @Monday	, @Tuesday		, @Wednesday , 
														 @Thursday			, @BreakFlag 
		END
		CLOSE AccountUserCalendarTrans
		DEALLOCATE AccountUserCalendarTrans
	END
	--ELSE 
	--BEGIN
	--	SET @ErrorMessage = 'You Are Not Assigned to Any Calendar which is valid for today , Please contact Your Account Manager'
	--	RAISERROR(@ErrorMessage , 18 , 2)
	--	RETURN
	--END

---- IF THERE IS NO DATE DEFINED AT TYPE (Example: Work ) 
	--IF @UserEndTime IS NULL AND @CalendarID IS NOT NULL  
	--BEGIN 
	--	SET @UserEndTime = (SELECT ToDate
	--							FROM HrTmsCalendarPeriods CT
	--							LEFT JOIN HrTmsCalendars C ON C.ID = CT.CalendarID
	--							LEFT JOIN HrTmsCalendarDetailTypes CTT ON CT.CalendarID = CTT.ID AND C.CompanyID = CTT.CompanyID
	--						WHERE	C.CompanyID	= @AccountID
	--							AND C.ID		= @CalendarID
	--							AND (FromDate	IS NULL AND ToDate IS NULL) 
	--							--AND CCT.ID = 'Break'
	--							)
	--END

--- ######### CHECK IF USER VALIDATION  ##########
	------VALIDATION(1): CHECK IF USER ACTIVE ------ 
	--IF @UserStatus <> 'Active' 
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMessage = '40: ' +'Your User is Not Active, Please contact Your  Manager'
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMessage = '40: ' +'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
	--		RAISERROR(@ErrorMessage , 18 , 2)
	--		RETURN
	--	END
	--END
	------ VALIDATION(2): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatus <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage = '50: ' +'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage = '50: ' +'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END
	------ VALIDATION(3):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < CONVERT(DATE,@DATE) 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage =  '60: ' +'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage =  '60: ' +'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

	------ VALIDATION(4): CHECK IF BRANCH USER VALIDATION ------
	IF ISNULL(@UserBranchValidation , 0 ) = 1
	BEGIN
		SET @CountUserBranch = 0 
		
		SELECT @CountUserBranch = COUNT(ID)
			FROM Sys_UserCompanyBranches
		WHERE UserID = @UserID

		IF ISNULL(@CountUserBranch,0) = 0
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage =  '80: ' +'You Can not Check-Out, While your user is not assigned to any Branch, Please contact your Manager'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =  '80: ' +'لا يمكنك تسجيل الخروج  بينما المستخدم الخاص بك غير معرف على اي فرع ، يرجى التواصل مع الادارة '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END
------ VALIDATION(5): CHECK IF ENFORCE BARCODE IS ON WHILE BARCODE IS NULL------
	IF ISNULL(@EnforceBracode , 0 ) = 1 AND ISNULL(@Barcode, '') = '' 
	BEGIN

		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage =  '90: ' +'You should Sign In Again '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage =  '90: ' +'يرجى تسجيل الدخول مرة اخرى '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(6): CHECK IF ENFORCE BARCODE IS ONE WHILE BARCODE IS NULL------
	IF ISNULL(@EnforceBracode , 0 ) = 1
	BEGIN

		SELECT @AccountBranchBarcode = Barcode 
			FROM Sys_CompanyBranches 
		WHERE CompanyID = @AccountID

		IF ISNULL(@AccountBranchBarcode, '') = '' 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage =  '100: ' +'Please contact your Manager to define your branch Barcode beacause you must check-Out by Barcode'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =  '100: ' +' يرجى التواصل مع الادارة لتعريف الباركود للافرع الخاصة بك ، بحيث وجب الخروج عن طريق الباركود فقط '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END

---- ######### USER LOCATION VALIDATION  #########
	---1) CHECK BRANCH THAT ASSIGNED To USER
	SET @CountUserBranch		= 0 

	SELECT @CountUserBranch		= COUNT(ID) 
		FROM Sys_UserCompanyBranches
	WHERE UserID = @UserID

	IF ISNULL(@CountUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranchUsers CURSOR FOR
			SELECT  B.ID ,  MapUrl 
				FROM Sys_CompanyBranches B
				LEFT JOIN Sys_UserCompanyBranches BU ON  BU.CompanyBranchID = B.ID
			WHERE B.CompanyID = @AccountID
			AND BU.UserID	  = @UserID
		
		OPEN AccountBranchUsers
			
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID , @UserBranchMapUrl 
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @UserBranchLatitude = ( SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"latitude":', @UserBranchMapUrl) + LEN('"latitude":'), 
							CHARINDEX(',"longitude":', @UserBranchMapUrl) 
							- CHARINDEX('"latitude":', @UserBranchMapUrl) - LEN('"latitude":')))

			SET @UserBranchLongitude = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"longitude":', @UserBranchMapUrl) + LEN('"longitude":'), 
							CHARINDEX(',"zoom":', @UserBranchMapUrl) 
							- CHARINDEX('"longitude":', @UserBranchMapUrl) - LEN('"longitude":')) )

			SET @UserBranchzoom = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"zoom":', @UserBranchMapUrl) + LEN('"zoom":'), 
							CHARINDEX('}', @UserBranchMapUrl) 
							- CHARINDEX('"zoom":',@UserBranchMapUrl) - LEN('"zoom":')))
			
			SET @DistanceVariance = 0
			--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserBranchLatitude, @Latitude, @UserBranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = @UserBranchID
			END
		
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID, @UserBranchMapUrl 
		 
		END
		CLOSE AccountBranchUsers
		DEALLOCATE AccountBranchUsers
	END

	---2) CHECK USER HOME MAP URL 
	IF @WorkAtHome = 1 
	BEGIN
		IF ISNULL(@UserHomeMapUrl , '' ) <> '' 
		BEGIN
			SET @UserHomeLatitude = ( SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"latitude":', @UserHomeMapUrl) + LEN('"latitude":'), 
									CHARINDEX(',"longitude":', @UserHomeMapUrl) 
									- CHARINDEX('"latitude":', @UserHomeMapUrl) - LEN('"latitude":')))

			SET @UserHomeLongitude = (SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"longitude":', @UserHomeMapUrl) + LEN('"longitude":'), 
									CHARINDEX(',"zoom":', @UserHomeMapUrl) 
									- CHARINDEX('"longitude":', @UserHomeMapUrl) - LEN('"longitude":')) )

			SET @UserHomezoom = (SELECT SUBSTRING(@UserHomeMapUrl, 
								CHARINDEX('"zoom":', @UserHomeMapUrl) + LEN('"zoom":'), 
								CHARINDEX('}', @UserHomeMapUrl) 
								- CHARINDEX('"zoom":',@UserHomeMapUrl) - LEN('"zoom":')))

			SET @DistanceVariance = 0
			--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserHomeLatitude, @Latitude, @UserHomeLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = 0
				SET @AtHome = 1 
			END
		END
	END
	---3) CHECK BRANCH THAT NOT ASSIGNED To USER
	SET @CountNotUserBranch		= 0 

	SELECT  @CountNotUserBranch		= COUNT(B.ID) 
		FROM Sys_CompanyBranches B
		LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
	WHERE B.CompanyID = @AccountID
	AND BU.ID IS NULL

	IF ISNULL(@CountNotUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranches CURSOR FOR
			SELECT  B.ID ,  MapUrl , B.DescriptionEn , B.DescriptionAr 
				FROM Sys_CompanyBranches B
				LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
			WHERE B.CompanyID = @AccountID
			AND BU.ID IS NULL
		
		OPEN AccountBranches
			
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF ISNULL(@BranchMapUrl , '' ) <> '' 
			BEGIN
				SET @BranchLatitude = ( SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"latitude":', @BranchMapUrl) + LEN('"latitude":'), 
								CHARINDEX(',"longitude":', @BranchMapUrl) 
								- CHARINDEX('"latitude":', @BranchMapUrl) - LEN('"latitude":')))

				SET @BranchLongitude = (SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"longitude":', @BranchMapUrl) + LEN('"longitude":'), 
								CHARINDEX(',"zoom":', @BranchMapUrl) 
								- CHARINDEX('"longitude":', @BranchMapUrl) - LEN('"longitude":')) )

				SET @Branchzoom = (SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"zoom":', @BranchMapUrl) + LEN('"zoom":'), 
								CHARINDEX('}', @BranchMapUrl) 
								- CHARINDEX('"zoom":',@BranchMapUrl) - LEN('"zoom":')))
				
				SET @DistanceVariance = 0
				--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@BranchLatitude, @Latitude, @BranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID	 = @NotUserBranchID

					SET @IssuedNote1	 = 'User Signed Out From Branch '+ @NotUserBranchDescriptionEn +' that Not Assigned to him'
					SET @IssuedNote1Ar	 = 'تم تسجيل الخروج المستخدم من فرع '+ @NotUserBranchDescriptionAr +'غير مصرح له '
				END
			END
		FETCH NEXT FROM AccountBranches INTO  @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
		 
		END
		CLOSE AccountBranches
		DEALLOCATE AccountBranches
	END

	---4) CHECK BRANCH VALIDATION CONTROL FOR USER
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
		AND ISNULL(@UserBranchValidation	, 0		)	= 1
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage =  '80: ' +'You can not check out outside of your branches'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage =  '80: ' +'لا يمكنك تسجيل الخروج خارج الفروع المعنية بك'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

	---5) If There is no control at Branch Validation 
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
	BEGIN 
		SET @IssuedNote3Ar = 'تم تسجيل الدخول من خارج افرع الشركة'	
		SET @IssuedNote3 = 'Checked-In Outside of Your Company Branch Locations'
	END
	----6) CHECK IF Enforce Barcode Is On for User's Account
	IF ISNULL(@EnforceBracode , 0 ) = 1 AND ( ISNULL(@Barcode,'') <> '' OR @Barcode = 'null') AND ISNULL(@BranchID, 0)> 0
	BEGIN
		SELECT @UserBranchBarcode = Barcode 
			FROM Sys_CompanyBranches 
		WHERE ID = @BranchID

		IF ISNULL(@Barcode,0) <> ISNULL(@UserBranchBarcode,0) 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = 'The Barcode is wrong'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = 'رقم الباركود المدخل خاطىء '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END
---- ######### CHECK ISSUES #########
---(1) IF USER CHECKED Out BEFORE START TIME 
	IF CONVERT(TIME,@UserTime)  > CONVERT(TIME, @UserEndTime )
	BEGIN
		SET @OverTimeMinutes = DATEDIFF(MINUTE,@UserTime , @UserEndTime)

		--IF @LanguageID = 1
		--BEGIN
		--	SET @IssuedNote2 = 'OverTime Minutes =' + CONVERT(VARCHAR(200),@OverTimeMinutes) + ' Minutes  '
		--END
		--ELSE IF @LanguageID = 2
		--BEGIN
		--	SET @IssuedNote2 = 'دقيقة  ' + CONVERT(VARCHAR(200),@OverTimeMinutes) + '=' + 'دقائق الوقت الاضافي '
		--END
	END
---(2) IF USER CHECKED Out AFTER START TIME 
	IF CONVERT(TIME,@UserTime)  < CONVERT(TIME, @UserEndTime )
	BEGIN
		SET @LeaveMinutes = DATEDIFF(MINUTE , @UserEndTime , @UserTime)

		--IF @LanguageID = 1
		--BEGIN
		--	SET @IssuedNote2 = 'Leave Minutes =' + CONVERT(VARCHAR(200), @LeaveMinutes )+ ' Minutes   '
		--END
		--ELSE IF @LanguageID = 2
		--BEGIN
		--	--SET @IssuedNote2 = 'دقيقة  ' + CONVERT(VARCHAR(200),@OverTimeMinutes) + '=' + 'دقائق المغادرة '
		--END
	END

---- ######### INSERT AT User Logs #########
	SET @TransTime = DATEDIFF (Minute , @DATE , @UserTime)

	IF ISNULL(@IssuedNote1 , '' ) <> ''
	BEGIN 
		SET @IssuedNote	  = '- ' + @IssuedNote1
		SET @IssuedNoteAr = '- ' + @IssuedNote1Ar
		SET @IssuedFlag = 1
	END
	IF ISNULL(@IssuedNote2 , '' ) <> ''
	BEGIN 
		SET @IssuedNote		= ISNULL(@IssuedNote , '')	 + '- '+ @IssuedNote2 
		SET @IssuedNoteAr	= ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote2Ar 
		SET @IssuedFlag = 1
	END
	IF ISNULL(@IssuedNote3 , '' ) <> ''
	BEGIN 
		SET @IssuedNote	  = ISNULL(@IssuedNote , '') + '- '+ @IssuedNote3
		SET @IssuedNoteAr = ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote3Ar
		SET @IssuedFlag = 1
	END

	INSERT INTO HrTmsDailyLogs
		(	CompanyID			, CompanyBranchID	, EmpID					, LogType			, 
			LogDateTime			, DeviceID			, ServerLogDateTime		, MapUrl			,
			ValidateCheck		, Note				, ValidateNote			, Barcode			,
			LogStatusID			, Address
		)
	VALUES	
		(	@CompanyID					, @BranchID			, @EmpID				, 'CheckOut'	, 
			ISNULL(@UserTime,GETDATE())	, @DeviceID			, @DATE					, @MapUrl		, 
			@IssuedFlag					, @IssuedNote		, @IssuedNoteAr			, @Barcode		,
			'Synced'					, @Address
		)

	 SET @HrTmsDailyLogsID = SCOPE_IDENTITY()

	 --IF @LogDateTime = ''
	 --BEGIN

		SELECT @LogDateTime = LogDateTime 
			FROM HrTmsDailyLogs 
		WHERE ID = @HrTmsDailyLogsID

	 --END
	 
	SELECT	TOP (1) ID								, CompanyID						, CompanyBranchID				, EmpID						,  
					LogStatusID						, LogType						, @LogDateTime as LogDateTime	, ServerLogDateTime			,
					MapUrl							, Barcode						, DeviceID						, TMSEmpCode				,
					ImportID						, TmsEmployeeID					, Address						, @AutoCheckEveryMinutes AS AutoCheckEveryMinutes	,
					@SOSAllowed AS SOSAllowed		, @AllowOffline	AS AllowOffline	, @UserBranchValidationHR AS UserBranchValidation  		, 
					@WorkAtHomeHR AS WorkAtHome 	, @HomeMapUrl	AS HomeMapUrl	, @EnforceBracode AS EnforceBracodeHR	, @TimeZone AS	TimeZone					,
					Convert(Bit, IIF(LogType = 'CheckIn' ,	1	,	0	)) IsActive 
			FROM  HrTmsDailyLogs 
	WHERE ID = @HrTmsDailyLogsID
	ORDER BY ID DESC
	RETURN

END


-- SQL_STORED_PROCEDURE API_TTS_CheckOut_Backup
CREATE PROCEDURE API_TTS_CheckOut_Backup
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @UserTime datetime, @Latitude DECIMAL(18,6) ,@Longitude DECIMAL(18,6), @zoom DECIMAL(18,6), @Barcode varchar(255)
AS
BEGIN
	DECLARE @AccountID				INT						DECLARE @BranchID					INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage			VARCHAR(MAX)			DECLARE @ReturnValue				VARCHAR(MAX)			DECLARE @UserMapUrl					varchar(MAX)
	DECLARE @AccountMapUrl			varchar(MAX)			DECLARE @DistanceVariance			DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus				VARCHAR(200)			DECLARE @AccountStatus				VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime				DATETIME				DECLARE @UserBranchValidation		BIT						DECLARE @CalendarID					INT											
	DECLARE @IssuedNote				varchar(MAX)			DECLARE @OverTimeMinutes			DATETIME				DECLARE @IssuedNote1				varchar(MAX)		
	DECLARE @IssuedNote2			varchar(MAX)			DECLARE @LeaveMinutes				DATETIME				DECLARE @IssuedNote3				varchar(MAX)
	DECLARE @IssuedFlag				BIT						DECLARE @UserHomeMapUrl				VARCHAR(MAX)			DECLARE @WorkAtHome					BIT
	DECLARE @UserHomeLatitude		DECIMAL(18,6)			DECLARE @UserHomeLongitude			DECIMAL(18,6)			DECLARE @UserHomezoom				DECIMAL(18,6)		
	DECLARE @AtHome					BIT						DECLARE @UserBranchMapUrl			varchar(MAX)			DECLARE @BranchMapUrl				VARCHAR(MAX)
	DECLARE @UserBranchLatitude		DECIMAL(18,6)			DECLARE @UserBranchLongitude		DECIMAL(18,6)			DECLARE @UserBranchzoom				DECIMAL(18,6)	
	DECLARE @BranchLatitude			DECIMAL(18,6)			DECLARE @BranchLongitude			DECIMAL(18,6)			DECLARE @NotUserBranchDescription	VARCHAR(200)		
	DECLARE @Branchzoom				DECIMAL(18,6)			DECLARE @AccountLatitude			DECIMAL(18,6)			DECLARE @AccountLongitude			DECIMAL(18,6)
	DECLARE @Accountzoom			DECIMAL(18,6)			DECLARE @AllowedDistanceVariance	DECIMAL(18,6)			DECLARE @CountUserBranch			INT					
	DECLARE @UserBranchID			INT						DECLARE @CountNotUserBranch			INT						DECLARE @NotUserBranchID			INT
	DECLARE @ErrorMassege			VARCHAR(200)
	DECLARE @DateName				VARCHAR(200)
	DECLARE @CalendarTransTypeID	INT						DECLARE @FromDate					DATETIME				DECLARE @ToDate						DATETIME
	DECLARE @StartTime				DATETIME				DECLARE @EndTime					DATETIME				DECLARE @CalendarTransID			INT
	DECLARE @Friday					BIT						DECLARE @Saturday					BIT						DECLARE @Sunday						BIT	
	DECLARE @Monday					BIT						DECLARE @Tuesday					BIT						DECLARE @Wednesday					BIT	
	DECLARE @Thursday				BIT						DECLARE @BreakFlag					BIT						
	DECLARE @UserStartTime			DATETIME				DECLARE @UserEndTime				DATETIME				DECLARE @EmpID						INT	
	DECLARE @DateDiff				INT														
																

	SET @UserMapUrl	= '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE		= CONVERT(DATE,GETDATE())
	SET @DateName	= (SELECT DATENAME(W,(SELECT GETDATE())) )
	
---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.Active								, 
			@AccountID					= A.ID										,
			@CalendarID					= A.CalendarID								,
			@UserBranchValidation		= ISNULL(A.UserBranchValidation , 0 )		,
			@AllowedDistanceVariance	= ISNULL(TT.AllowedDistanceVariance,0)		, 
			@UserHomeMapUrl				= A.HomeMapUrl								,
			@WorkAtHome					= ISNULL(A.WorkAtHome , 0) 
		FROM   SysUser AU
			LEFT JOIN HrEmpTable A ON A.ID = AU.CompanyID
			LEFT JOIN TrioTracerParameter TT ON TT.CompanyID = AU.CompanyID
	WHERE AU.ID = @UserID

----- ######### USER CALENDAR #########
	IF ISNULL(@CalendarID , 0 )  > 0 
	BEGIN
	--	DECLARE AccountUserCalendarTrans CURSOR FOR
	--		SELECT  CT.ID , CalendarDetailTypeID , StartTime , EndTime  , FromDate, ToDate , Friday , Saturday , Sunday , Monday , Tuesday , Wednesday , Thursday , BreakFlag
	--			FROM HrTmsCalendarPeriodDetails CT
	--			LEFT JOIN HrTmsCalendars C ON C.ID = CT.CalendarID
	--			LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarDetailTypeID = CTT.ID AND C.CompanyID = CTT.CompanyID
	--		WHERE	C.CompanyID	= @AccountID
	--			AND C.ID		= @CalendarID
	--			AND (FromDate	IS NOT NULL OR ToDate IS NOT NULL) 
	--			AND CONVERT(DATE, @DATE) BETWEEN CONVERT(DATE,FromDate ) AND  CONVERT(DATE,ToDate)
	--			AND ISNULL(CTT.BreakFlag , 0 ) = 0 
		
		OPEN AccountUserCalendarTrans
			
		FETCH NEXT FROM AccountUserCalendarTrans INTO	@CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime		, @FromDate		, @ToDate	 , 
														@Friday				, @Saturday					, @Sunday		, @Monday		, @Tuesday		, @Wednesday , 
														@Thursday			, @BreakFlag
		WHILE @@FETCH_STATUS = 0
		BEGIN
			 IF ISNULL(@Friday,0) = 0 AND @DateName = 'Friday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Saturday,0) = 0 AND @DateName = 'Saturday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Sunday,0) = 0 AND @DateName = 'Sunday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Monday,0) = 0 AND @DateName = 'Monday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Tuesday,0) = 0 AND @DateName = 'Tuesday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Wednesday,0) = 0 AND @DateName = 'Wednesday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 IF ISNULL(@Thursday,0) = 0 AND @DateName = 'Thursday'
			 BEGIN 
				SET @UserEndTime = @EndTime
			 END
			 	
		FETCH NEXT FROM AccountUserCalendarTrans INTO	 @CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime	, @FromDate		, @ToDate	 , 
														 @Friday			, @Saturday					, @Sunday		, @Monday	, @Tuesday		, @Wednesday , 
														 @Thursday			, @BreakFlag 
		END
		CLOSE AccountUserCalendarTrans
		DEALLOCATE AccountUserCalendarTrans
	END
	ELSE 
	BEGIN
		SET @ErrorMessage = 'You Are Not Assigned to Any Calendar which is valid for today , Please contact Your Account Manager'
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END

---- IF THERE IS NO DATE DEFINED AT TYPE (Example: Work ) 
	IF @UserEndTime IS NULL 
	--BEGIN 
	--	SET @UserEndTime = (SELECT EndTime
	--							FROM HrTmsCalendarPeriodDetails CT
	--							LEFT JOIN HrTmsCalendars C ON C.ID = CT.CalendarID
	--							LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.CompanyID = CTT.CompanyID
	--						WHERE	C.CompanyID	= @AccountID
	--							AND C.ID		= @CalendarID
	--							AND (FromDate	IS NULL AND ToDate IS NULL) 
	--							AND ISNULL(CTT.BreakFlag , 0 ) = 0 )
	--END

--- ######### CHECK IF USER VALIDATION  ##########
	------VALIDATION(1): CHECK IF USER ACTIVE ------ 
	IF @UserStatus <> 'Active' 
	BEGIN
		SET @ErrorMessage = 'You Are Not Active, Please contact Your Account Manager'
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
	------ VALIDATION(2): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatus <> 'Active' 
	BEGIN
		SET @ErrorMessage = 'Your Account is Not Active, Please contact Your Account Manager'
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
	------ VALIDATION(3):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		SET @ErrorMessage = 'Your Account is Expired, Please contact The Administration Team'
		RAISERROR(@ErrorMessage , 18 , 2)
		RETURN
	END
	------ VALIDATION(4): CHECK IF BRANCH USER VALIDATION ------
	IF ISNULL(@UserBranchValidation , 0 ) = 1
	BEGIN
		SET @CountUserBranch = 0 
		
		SELECT @CountUserBranch = COUNT(ID)
			FROM Sys_UserCompanyBranches
		WHERE UserID = @UserID

		IF ISNULL(@CountUserBranch,0) = 0 
		BEGIN
			SET @ErrorMessage = 'You Can not Check-Out when User Branch Validation is On, While you are not assigned to any Branch, Please contact Account Manager'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

---- ######### USER LOCATION VALIDATION  #########
	---1) CHECK BRANCH THAT ASSIGNED To USER
	SET @CountUserBranch		= 0 

	SELECT @CountUserBranch		= COUNT(ID) 
		FROM Sys_UserCompanyBranches
	WHERE UserID = @UserID

	IF ISNULL(@CountUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranchUsers CURSOR FOR
			SELECT  B.ID ,  MapUrl 
				FROM Sys_CompanyBranches B
				LEFT JOIN Sys_UserCompanyBranches BU ON  BU.CompanyBranchID = B.ID
			WHERE B.CompanyID = @AccountID
			AND BU.UserID	  = @UserID
		
		OPEN AccountBranchUsers
			
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID , @UserBranchMapUrl 
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @UserBranchLatitude = ( SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"latitude":', @UserBranchMapUrl) + LEN('"latitude":'), 
							CHARINDEX(',"longitude":', @UserBranchMapUrl) 
							- CHARINDEX('"latitude":', @UserBranchMapUrl) - LEN('"latitude":')))

			SET @UserBranchLongitude = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"longitude":', @UserBranchMapUrl) + LEN('"longitude":'), 
							CHARINDEX(',"zoom":', @UserBranchMapUrl) 
							- CHARINDEX('"longitude":', @UserBranchMapUrl) - LEN('"longitude":')) )

			SET @UserBranchzoom = (SELECT SUBSTRING(@UserBranchMapUrl, 
							CHARINDEX('"zoom":', @UserBranchMapUrl) + LEN('"zoom":'), 
							CHARINDEX('}', @UserBranchMapUrl) 
							- CHARINDEX('"zoom":',@UserBranchMapUrl) - LEN('"zoom":')))
			
			SET @DistanceVariance = 0
			--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserBranchLatitude, @Latitude, @UserBranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = @UserBranchID
			END
		
		FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID, @UserBranchMapUrl 
		 
		END
		CLOSE AccountBranchUsers
		DEALLOCATE AccountBranchUsers
	END

	---2) CHECK USER HOME MAP URL 
	IF @WorkAtHome = 1 
	BEGIN
		IF ISNULL(@UserHomeMapUrl , '' ) = ''
		BEGIN
			SET @ErrorMessage = 'Admin Should define your home location Since Work at home Feature is Allowed to you. Please contact The Administration Team  '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE 
		BEGIN
			SET @UserHomeLatitude = ( SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"latitude":', @UserHomeMapUrl) + LEN('"latitude":'), 
									CHARINDEX(',"longitude":', @UserHomeMapUrl) 
									- CHARINDEX('"latitude":', @UserHomeMapUrl) - LEN('"latitude":')))

			SET @UserHomeLongitude = (SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"longitude":', @UserHomeMapUrl) + LEN('"longitude":'), 
									CHARINDEX(',"zoom":', @UserHomeMapUrl) 
									- CHARINDEX('"longitude":', @UserHomeMapUrl) - LEN('"longitude":')) )

			SET @UserHomezoom = (SELECT SUBSTRING(@UserHomeMapUrl, 
								CHARINDEX('"zoom":', @UserHomeMapUrl) + LEN('"zoom":'), 
								CHARINDEX('}', @UserHomeMapUrl) 
								- CHARINDEX('"zoom":',@UserHomeMapUrl) - LEN('"zoom":')))

			SET @DistanceVariance = 0
			--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserHomeLatitude, @Latitude, @UserHomeLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				SET @BranchID = 0
				SET @AtHome = 1 
			END
		END
	END
	---3) CHECK BRANCH THAT NOT ASSIGNED To USER
	SET @CountNotUserBranch		= 0 

	SELECT  @CountNotUserBranch		= COUNT(B.ID) 
		FROM Sys_CompanyBranches B
		LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
	WHERE B.CompanyID = @AccountID
	AND BU.ID IS NULL

	IF ISNULL(@CountNotUserBranch , 0)  > 0 
	BEGIN
		DECLARE AccountBranches CURSOR FOR
			SELECT  B.ID ,  MapUrl , B.DescriptionEn
				FROM Sys_CompanyBranches B
				LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
			WHERE B.CompanyID = @AccountID
			AND BU.ID IS NULL
		
		OPEN AccountBranches
			
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescription
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF ISNULL(@BranchMapUrl , '' ) <> '' 
			BEGIN
				SET @BranchLatitude = ( SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"latitude":', @BranchMapUrl) + LEN('"latitude":'), 
								CHARINDEX(',"longitude":', @BranchMapUrl) 
								- CHARINDEX('"latitude":', @BranchMapUrl) - LEN('"latitude":')))

				SET @BranchLongitude = (SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"longitude":', @BranchMapUrl) + LEN('"longitude":'), 
								CHARINDEX(',"zoom":', @BranchMapUrl) 
								- CHARINDEX('"longitude":', @BranchMapUrl) - LEN('"longitude":')) )

				SET @Branchzoom = (SELECT SUBSTRING(@BranchMapUrl, 
								CHARINDEX('"zoom":', @BranchMapUrl) + LEN('"zoom":'), 
								CHARINDEX('}', @BranchMapUrl) 
								- CHARINDEX('"zoom":',@BranchMapUrl) - LEN('"zoom":')))
				
				SET @DistanceVariance = 0
				--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@BranchLatitude, @Latitude, @BranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID	 = @NotUserBranchID
					SET @IssuedNote1	 = 'User Signed From Branch '+ @NotUserBranchDescription +' that Not Assigned to him'
				END
			END
		FETCH NEXT FROM AccountBranches INTO @NotUserBranchID, @BranchMapUrl , @NotUserBranchDescription
		 
		END
		CLOSE AccountBranches
		DEALLOCATE AccountBranches
	END

	---4) CHECK BRANCH VALIDATION CONTROL FOR USER
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
		AND ISNULL(@UserBranchValidation	, 0		)	= 1
	BEGIN 
		SET @ErrorMassege	= 'You Can not Check-Out out Of Your Account Branches'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

	---5) If There is no control at Branch Validation 
	IF	ISNULL(@BranchID					, 0		)	= 0 
		AND ISNULL(@AtHome					, 0		)	= 0
	BEGIN 
		SET @IssuedNote3 = 'You Checked-Out outside of Your Account Branch locations'
	END

	--INSERT INTO TEST
	--(BranchID,  Note) 
	--VALUES 
	--(11112, CONVERT(VARCHAR(20), @UserEndTime))

---- ######### CHECK ISSUES #########
---(1) IF USER CHECKED Out BEFORE START TIME 
	IF CONVERT(TIME,@UserTime)  > CONVERT(TIME, @UserEndTime )
	BEGIN
		SET @OverTimeMinutes = DATEDIFF(MINUTE,@UserTime , @UserEndTime)

		SET @IssuedNote2 = 'OverTime Minutes =' + CONVERT(VARCHAR(200),@OverTimeMinutes) 
	END
---(2) IF USER CHECKED Out AFTER START TIME 
	IF CONVERT(TIME,@UserTime)  < CONVERT(TIME, @UserEndTime )
	BEGIN
		SET @LeaveMinutes = DATEDIFF(MINUTE,@UserTime , @UserEndTime)

		SET @IssuedNote2 = 'Leave Minutes =' + CONVERT(VARCHAR(200),CONVERT(TIME,@LeaveMinutes) )
	END

---- ######### INSERT AT User Logs #########
	SET @TransTime = DATEDIFF (Minute , @DATE , @UserTime)
	SET @IssuedNote = ISNULL(@IssuedNote1,'') + '' + ISNULL(@IssuedNote2,'') + '' + ISNULL(@IssuedNote3,'')

	IF ISNULL(@IssuedNote1 , '' ) <> ''
	OR ISNULL(@IssuedNote2 , '' ) <> ''
	OR ISNULL(@IssuedNote3 , '' ) <> ''
	BEGIN 
		SET @IssuedFlag = 1
	END

	SELECT @EmpID = ID
	FROM HrEmpTable
	WHERE UserID = @UserID


	SET @TransTime = DATEDIFF(hour,@UserTime ,  GETDATE())


	INSERT INTO HrTmsDailyLogs
	( CompanyID			, CompanyBranchID	, EmpID				, LogType			, LogDateTime		, 
	  ServerLogDateTime	, MapUrl			, ValidateCheck		, ValidateNote			)
	VALUES 
	(@CompanyID			, @BranchID			, @EmpID			, 'CheckOut'		, @UserTime			, 
	 @DATE				, @UserMapUrl		, @IssuedFlag		, @IssuedNote			)

END



-- SQL_STORED_PROCEDURE API_TTS_CheckUserData
CREATE PROCEDURE API_TTS_CheckUserData
	 @CompanyID INT, @LanguageID INT,  @UserID INT , @DeviceMacAddress VARCHAR(250)
AS
BEGIN
	DECLARE @AllowGPS					BIT
	
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ReturnValue				VARCHAR(100)
	DECLARE @AccountAllowOffline		BIT
	DECLARE @UserAllowOffline			BIT
	DECLARE @AccountID					INT
	DECLARE @BranchID					INT
	DECLARE @DATE						DATETIME
	DECLARE @ExpiryDate					DATETIME
	DECLARE @ReturnedMsg				VARCHAR(200)
	DECLARE @UserStatus					VARCHAR(200)
	DECLARE @AccountStatus				VARCHAR(200)
	DECLARE @DeviceUserStatus			VARCHAR(200)
	
	SET @DATE = GETDATE() 

	SELECT  @UserStatus				= AU.Active	 , 
			@DeviceUserStatus		= AUD.StatusID	 ,
			@UserAllowOffline		= A.AllowOffline 
		FROM   SysUser AU
			LEFT JOIN HrEmpTable A ON A.ID = AU.CompanyID
			LEFT JOIN TrioUserDevices AUD ON AUD.UserID = AU.ID
	WHERE AU.ID = @UserID
	AND AUD.DeviceMacAddress = DeviceMacAddress

--- ######### CHECK IF USER ACTIVE ##########
	IF @UserStatus <> 'Active' 
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg = 'Your User is Not Active, Please contact Your  Manager'
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg = 'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
		END
	END
	
---- ######### CHECK IF ACCOUNT ACTIVE  #########
	IF @AccountStatus <> 'Active' 
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg = 'Your Manager Account is Not Active, Please contact The Administration Team'
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
		END
	END

---- ######### CHECK IF ACCOUNT Expired  #########
	IF CONVERT(DATE,@ExpiryDate) < CONVERT(DATE,@DATE)
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg = 'Your Manager Account is Expired, Please contact The Administration Team'
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
		END
	END

---- ######### CHECK IF USER DEVICE IS CONFIRMED  #########
	IF @DeviceUserStatus <> 'Confirmed' 
	BEGIN 
		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg = 'This Device is not Confirmed, Please contact Your Manager'
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg = 'جهاز المستخدم الخاص بك غير مفعل، يرجى التواصل مع الادارة'
		END
	END


--- ######### ERROR MSG VALUE ##########
	--SET @ErrorMassege = 'ErrorMassege:'+ @ReturnedMsg

	--SET  @ReturnValue = @ErrorMassege

	SELECT @ReturnedMsg
	RETURN
	
END



-- SQL_STORED_PROCEDURE API_TTS_CheckUserDeviceValidity
CREATE PROCEDURE API_TTS_CheckUserDeviceValidity 
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @DeviceID VARCHAR(250), @DeviceType  VARCHAR(250), @DeviceMacAddress VARCHAR(250)
AS
BEGIN
	DECLARE @AccountID					INT
	DECLARE @BranchID					INT
	DECLARE @DATE						DATETIME
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ReturnedMsg				VARCHAR(200)
	DECLARE @MapUrl						varchar(MAX)
	DECLARE @AccountMapUrl				varchar(MAX)
	DECLARE @UserDeviceID				INT
	DECLARE @Count						INT
	DECLARE @NewDeviceID				INT
	DECLARE @UserDeviceStatus			varchar(250)
	

---- ######### FETCH DATA FROM User >#########
	SELECT @AccountID			= AU.CompanyID								
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE AU.ID = @UserID


---- ######### CHECK IF DEVICE IS CONFIERMED OR ONHOLD #########
	SELECT @UserDeviceID = ID 
		FROM TrioUserDevices
	WHERE DeviceMacAddress	= @DeviceMacAddress
	AND DeviceID			= @DeviceID
	AND UserID				= @UserID
	 
	IF ISNULL(@UserDeviceID,0) > 0 
	BEGIN
		SELECT @Count = COUNT(ID)
			FROM TrioUserDevices
		WHERE ID		= @UserDeviceID
		AND StatusID	IN( 'OnHold' , 'Deleted' , 'Blocked')

		IF ISNULL(@Count,0) > 0
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ReturnedMsg	= 'Sorry! This Device is not Confirmed , Please contact Administration Team' 
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ReturnedMsg	= 'عذراً! هذا الجهاز غير مفعل ، يرجى التواصل مع فريق الادارة' 
			END

			SELECT @ReturnedMsg
			RETURN 
		END
	END

	IF ISNULL(@UserDeviceID,0) = 0  
	BEGIN

		INSERT INTO TrioUserDevices
			( CompanyID		, UserID		, StatusID	, DeviceType	, DeviceMacAddress , DeviceID)
		VALUES
			( @CompanyID	, @UserID		, 'OnHold'	, @DeviceType	, @DeviceMacAddress , @DeviceID)

		IF @LanguageID = 1
		BEGIN
			SET @ReturnedMsg	= 'Please Wait the Administartion Team to Confirm your device, Thanks' 
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ReturnedMsg	= 'يرجى التواصل مع الادارة لاعتماد جهازك' 
		END

		SELECT @ReturnedMsg
		RETURN 
		
	END
END



-- SQL_STORED_PROCEDURE API_TTS_CheckUserInfo
CREATE PROCEDURE [dbo].[API_TTS_CheckUserInfo]
		@UserID					INT					, @Password				VARCHAR(100)		,
		@DeviceType				VARCHAR(250)		, @AppUserSecurityCode	Varchar(250)		, 
		@ApplicationName		Varchar(250)		, @LanguageID			INT	

AS
BEGIN
	DECLARE @Date						DATETIME
	DECLARE @UserStatusID				VARCHAR(20)				DECLARE @CompanyID					INT

	DECLARE @ErrorMessege				NVARCHAR(200)			DECLARE @UserPassword				VARCHAR(200)

	DECLARE @ReturnedMsg				VARCHAR(200)			DECLARE @UserDeviceID				INT
	DECLARE @Count						INT

	DECLARE @AdminFlag					BIT						DECLARE @AdminUser					VARCHAR(10)
	DECLARE @EmployeeStatusID			VARCHAR(50)				DECLARE @EmpID						INT
	DECLARE @DeviceAppUserSecurityCode  Varchar(250)			DECLARE	@DeviceStatusID				VARCHAR(20)
	DECLARE	@MapURL						VARCHAR(MAX)

	SET @ReturnedMsg = ''
	SET @Date = GETDATE()

	SELECT  @UserID				= SU.ID								,
			@UserStatusID		= SU.Active							,
			@UserPassword		= TU.Password						,
			@AdminFlag			= ISNULL(SU.FullAdminFlag	, 0 )	,
			@EmployeeStatusID	= EH.EmpStatusID					,
			@EmpID				= EH.ID
		FROM SysUser SU
		INNER JOIN TrioUsers		TU ON TU.ID = SU.ID
		INNER JOIN HrEmpTable		EH ON EH.UserID = SU.ID
		LEFT JOIN Sys_CompanyInfo	 A ON A.ID = SU.CompanyID
	WHERE  SU.ID = @UserID

	SELECT Top(1) @CompanyID = CompanyID
		 From SysUserCompanies
    WHERE  UserID = @UserID

	select @MapURL = MapUrl
		from Sys_CompanyInfo
	where ID= @CompanyID

--- ######### (1) USERS  ##########
--VALIDATION(1):  CHECK IF THE User IS Exist
	IF ISNULL(@UserID,0) > 0 
	BEGIN

		IF @UserPassword <> @Password 
		BEGIN
			------ LOG IN LOGS FOR TRIAL PASSWORD
			INSERT INTO TrioUserLogs
			(	 CompanyID	, UserID		,  Status		,
				LogInTime	, IPaddress		, TriedPassword
			)
			VALUES 
			(	@CompanyID	, @UserID		, 'LogIn'		,
				@Date		, @UserDeviceID , @Password		
			)

			COMMIT

			SET @ErrorMessege = 'Password is not Correct ...|'

			IF @LanguageID = 2
				SET @ErrorMessege= 'كلمة السر غير صحيحة'
			RAISERROR( @ErrorMessege, 18 , 1)
			RETURN

		END
		ELSE
		BEGIN

			SELECT @UserDeviceID = ID , @DeviceAppUserSecurityCode = AppUserSecurityCode	,
						@DeviceStatusID = StatusID
				FROM TrioUserDevices
			WHERE ISNULL(DeviceType , '')		= @DeviceType
				AND ISNULL(@ApplicationName,'')	= @ApplicationName
				AND UserID						= @UserID

			IF ISNULL(@UserDeviceID,0) > 0 
			BEGIN

				SELECT @Count = COUNT(ID)
					FROM TrioUserDevices
				WHERE ID		= @UserDeviceID
				  AND StatusID	= 'OnHold'
			END
		END

-------VALIDATION(2): CHECK IF THE User IS NOT ACTIVE
		IF @UserStatusID = 'InActive'
		BEGIN

			SET @ErrorMessege = 'Your User is Not Active, Please contact Your  Manager'

			 IF @LanguageID = 2
				BEGIN
					SET @ErrorMessege = 'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
				END

			RAISERROR( @ErrorMessege , 18 , 1)
			RETURN
		END

		IF ISNULL(@EmpID,0) > 0
		BEGIN
			IF @EmployeeStatusID = 'In Active'
			BEGIN

				SET @ErrorMessege = 'Your Employee is Not Active, Please contact Your  Manager'

				 IF @LanguageID = 2
					BEGIN
						SET @ErrorMessege = 'الموظف الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
					END
					RAISERROR( @ErrorMessege , 18 , 1)
					RETURN
			END

		IF ISNULL(@UserDeviceID,0)<> 0 
		BEGIN

			IF (@AppUserSecurityCode <> @DeviceAppUserSecurityCode)
			BEGIN
				UPDATE  TrioUserDevices
				SET AppUserSecurityCode = @AppUserSecurityCode
				WHERE ID = @UserDeviceID
			END
		
		
		IF @DeviceStatusID = 'OnHold'
		BEGIN
			SET @ReturnedMsg	= 'Please Wait for Your Account Manager to Confirm your device, Thanks'
				IF @LanguageID = 2
					BEGIN
						SET @ReturnedMsg = 'يرجى انتظار مدير حسابك لتأكيد جهازك ، شكرًا'
					END
		END
	END

		ELSE
		BEGIN
			INSERT INTO TrioUserDevices
				(	CompanyID		, UserID				, StatusID	,
					DeviceType		, AppUserSecurityCode	, ApplicationName , 
					CreatedDate		
				)
			VALUES
				(	@CompanyID		, @UserID					, 'OnHold'		,
					@DeviceType		, @AppUserSecurityCode		, @ApplicationName , 
					GETDATE()		
				)
 
			SET @ReturnedMsg	= 'Please Wait for Your Account Manager to Confirm your device, Thanks'

			IF @LanguageID = 2
				BEGIN
					SET @ReturnedMsg = 'يرجى انتظار مدير حسابك لتأكيد جهازك ، شكرًا'
		END

			
		END

------ LOG IN LOGS
	INSERT INTO TrioUserLogs
	( CompanyID, UserID	,  Status	, LogInTime	, IPaddress )
	VALUES
	(@CompanyID, @UserID, 'LogIn'	, @Date		, @UserDeviceID  )

--- ######### CHECK If User IS An Admin  ##########
		SET @AdminUser = CONVERT(VARCHAR(4),ISNULL(@AdminFlag,0))

	--- ######### ERROR MSG VALUE ##########	
		  --ISNULL(@ReturnedMsg,'')

	SELECT (SELECT	 @CompanyID					CompanyID		, @UserID									UserID 					,
			IIF(@LanguageID = 2 ,				FullNameAr		, FullNameEn)								FullName				,
			ISNULL(TTGroup.SOSAllowed,0)		SOSAllowed		, ISNULL(TTGroup.AllowOffline,0)			AllowOffline			,
			ISNULL(TTGroup.EnforceBracode,0)	EnforceBarcode	, ISNULL(TTGroup.AdminFlag,0)				AdminFlag				,
			ISNULL(TTGroup.SalesFlag,0)			SalesFlag		, ISNULL(TTGroup.ProjectFlag,0)				ProjectFlag				,
			ISNULL(HR.WorkAtHome,0)				WorkAtHome		, ISNULL(HR.UserBranchValidation,0)			UserBranchValidation	,
			WorkCountryEmail					Email			, WorkCountryPhone							Phone					,
			WorkingHours										, @ReturnedMsg								ReturnedMsg				,
			ISNULL(@MapURL,'{"latitude":31.99886776123016,"longitude":35.881085145823164,"zoom":19}') MapUrl						,
			HR.Image 
		FROM HrEmpTable	HR	
		LEFT Join TrioTracerGroups TTGroup ON TTGroup.ID =HR.TriotracerGroupID
	WHERE UserID= @UserID
	FOR JSON Path, WITHOUT_ARRAY_WRAPPER)
	RETURN

	END
	ELSE
	BEGIN

		SET @ErrorMessege = 'User is not Registered as a Employee,  Please Contact The Support Team'

		 IF @LanguageID = 2
			BEGIN
				SET @ErrorMessege = 'المستخدم غير مسجل كموظف ، يرجى الاتصال بفريق الدعم'
			END

		RAISERROR( @ErrorMessege , 18 , 1)
		RETURN

	END
	END
	ELSE
	BEGIN
			INSERT INTO TrioUserLogs
			(	CompanyID	, UserID		, Status		,
				LogInTime	, IPaddress		, KillNote		
			)
			VALUES
			(	@CompanyID	, @UserID		, 'TrialLogIn'	,
				@Date		, NULL			, NULL		
			)

			SET @ErrorMessege = 'You are not Registered, Please Contact Your  Manager'

			 IF @LanguageID = 2
				BEGIN
					SET @ErrorMessege = 'المستخدم الخاص بك غير مسجل، يرجى مراجعة الادارة'
				END

			RAISERROR( @ErrorMessege , 18 , 1)
			RETURN

		END
END


-- SQL_STORED_PROCEDURE API_TTS_CompleteTask
CREATE PROCEDURE [dbo].[API_TTS_CompleteTask]
	 @CompanyID	 INT , @UserID INT , @TaskID  INT  , @LanguageID  INT			

AS
BEGIN

EXECUTE ProjectTasks_Complete NULL , @TaskID , @CompanyID , @UserID , @LanguageID

END


-- SQL_STORED_PROCEDURE API_TTS_ConfirmSubscription


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_TTS_ConfirmSubscription] 
	@NumberOfUsers	INT			 , @PeriodTypeID INT		,@Name			VARCHAR(250) , @Email		 VARCHAR(250)   , @Mobile					VARCHAR(250)

AS
BEGIN
	DECLARE @DATE						DATETIME
	DECLARE @FromDate					DATETIME
	DECLARE @ToDate						DATETIME
	DECLARE @AccountID					INT
	DECLARE @PeriodValue				INT
	DECLARE @DiscountPercentage			DECIMAL(18,6)

	SET @DATE = GETDATE()

	---- STEP(1): CREATE ACCOUNT 
	INSERT INTO Accounts
		(CompanyID				, DescriptionEn		, DescriptionAr	, LegalName		, StatusID					, CurrencyID			,  
		 IndustryID				, Tel				, Mobile		, Fax			, WebSite					, Logo					, 
		 Email					, CountryID			, CityID		, Address		, UserID					, NumberOfUsers			, 
		 AutoCheckEveryMinutes	, ActivationDate	, ExpiryDate	, ActivatedBy	, AllowedDistanceVariance	, CreatedDate			, 
		 AllowBranchBracode		, AllowGPS			, TimeZone		, Show24Hours	, AllowOffline				,RegistrationNumber		)	
	VALUES
		(1						, @Name				, @Name			, @Name			, 'InActive'				, 'JOD'					,  
		 NULL					, NULL				, @Mobile		, NULL			, NULL						, NULL					, 
		 @Email					, NULL				, NULL			, NULL			, NULL						, @NumberOfUsers		, 
		 0						, NULL				, NULL			, NULL			, 1							, @DATE					, 
		 0						, 1					, NULL			, 1				, 0							, NULL					)

	SET @AccountID = SCOPE_IDENTITY ()


	---- STEP(2): CREATE SUBSCRIPTION FOR THIS ACCOUNT
	SELECT @PeriodValue			= PeriodValue		, 
		   @DiscountPercentage	= DiscountPercentage
		FROM SubscriptionPeriodTypes
	WHERE ID = @PeriodTypeID

	SET @ToDate = DATEADD(MONTH, @PeriodValue , @Date) 
	
	INSERT INTO AccountSubscriptions
		(CompanyID					, AccountID				, AccountSubscriptionStatus		, NumberOfUsers				, FromDate				, 
		 ToDate						, SubscriptionPeriodID	, TotalAmount					, DiscountPercentage		, DiscountAmount		, 
		 TotalAmountAfterDiscount	)
	VALUES
		( 1							, @AccountID			, 'Created'						, @NumberOfUsers			, null					, 
		 null						, @PeriodTypeID			, 0								, @DiscountPercentage		, 0						, 
		 0							 )

END



-- SQL_STORED_PROCEDURE API_TTS_DeactivateBranch
CREATE PROCEDURE [dbo].[API_TTS_DeactivateBranch] 
	 @CompanyID				INT				, @LanguageID	INT				, @AdminUserID	 INT			, @BranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @AdminUserID

--- ############### CHECK  Account VALIDATION  #############
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
---- VALIDATION(3): CHECK THE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM SysUser 
	WHERE CompanyID = @AccountID
	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
			IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Number of User Is Full, Please Contact The support system'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'عدد المستخدمين قد اكتمل، يرجى الاتصال بفريق الدعم'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END


---#####  DEACTIVATE BRANCHE ######
	UPDATE Sys_CompanyBranches
		SET Active = 'InActive'
	WHERE CompanyID = @AccountID 
	AND ID = @BranchID

---#####  DEACTIVATE USRER BRANCHE ######
	--DELETE FROM Sys_UserCompanyBranches
	--WHERE CompanyID = @AccountID 
	--AND CompanyBranchID = @BranchID

END



-- SQL_STORED_PROCEDURE API_TTS_DeactivateUser
CREATE PROCEDURE API_TTS_DeactivateUser 
	 @CompanyID				INT				, @LanguageID	INT				, @AdminUserID	 INT			, @UserID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID		= AU.ID				, 
		   @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @AdminUserID

--- ######### (2) Account  ##########
	---- CHECK IF THE ACCOUNT IS NOT ACTIVE
	IF @AccountStatusID = 'InActive'
	BEGIN
		SET @ErrorMassege	= 'Your Account is not Active, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	---- CHECK EXPIRY DATE 
	IF CONVERT(DATE, @ExpiryDate) = CONVERT(DATE, @Date) AND @ExpiryDate IS NOT NULL
	BEGIN
		SET @ErrorMassege	= 'Your Account is Expired, Please Contact The Support Team'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END
	----CHECKTHE ALLOWED NUMBER OF USERS
	SET @CountOfUsers = 0 

	SELECT @CountOfUsers = COUNT(ID)
		FROM SysUser 
	WHERE CompanyID = @AccountID
	AND Active = 'Active'

	IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	BEGIN
		SET @ErrorMassege	= 'Number of User Is Full, Please Contact The support system'
		RAISERROR( @ErrorMassege , 18 , 1)
		RETURN
	END

---#####  ACTIVATE BRANCHE ######
	UPDATE SysUser
		SET Active = 'InActive'
	WHERE CompanyID = @AccountID 
	AND ID = @UserID

END



-- SQL_STORED_PROCEDURE API_TTS_DeactivateUserBranch
CREATE PROCEDURE API_TTS_DeactivateUserBranch 
	 @CompanyID				INT				, @LanguageID	INT				, @UserID	 INT			, @UserBranchID		INT
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID			= AU.ID				, 
		   @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @UserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END

---#####  DELETE Users BRANCHE ######
	DELETE FROM Sys_UserCompanyBranches
	WHERE ID = @UserBranchID
	AND UserID = @UserID
END



-- SQL_STORED_PROCEDURE API_TTS_DeleteBranch
CREATE PROCEDURE [dbo].[API_TTS_DeleteBranch] 
	 @CompanyID		INT	, @UserID		INT			,
	 @BranchID		INT , @LanguageID	INT				
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID		= AU.ID				, 
		   @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @UserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
--	IF @AccountStatusID <> 'Active' 
--	BEGIN
--		IF @LanguageID = 1
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END
-------- VALIDATION(2):  CHECK IF ACCOUNT Expired ------
--	IF CONVERT(DATE,@ExpiryDate) < @DATE
--	BEGIN
--		IF @LanguageID = 1
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END
	


	---#####  DELETE Users BRANCHE ######
	DELETE FROM Sys_UserCompanyBranches
	WHERE CompanyID = @CompanyID 
	AND CompanyBranchID = @BranchID

---#####  DELETE BRANCHE ######
	DELETE FROM Sys_CompanyBranches
	WHERE CompanyID = @CompanyID
	AND ID = @BranchID

	SELECT 'Done' AS Done
	Return
--

END



-- SQL_STORED_PROCEDURE API_TTS_DeleteCalendarTrans
CREATE PROCEDURE API_TTS_DeleteCalendarTrans
	 @CompanyID						INT			  , @LanguageID		INT			, @AdminUserID		INT		, @CalendarTransID		INT

AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT

	SET @Date = GETDATE()


---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @AdminUserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
	
--- ######## DELETE The SELECTED Calendr Trans ########### 
	DELETE FROM HrTmsCalendarPeriodDetails
		WHERE ID = @CalendarTransID

END



-- SQL_STORED_PROCEDURE API_TTS_DeleteCalendarTransType

CREATE PROCEDURE [dbo].[API_TTS_DeleteCalendarTransType] 
	 @CompanyID			INT		 , @UserID		INT		, @CalendarTypeID		INT , @LanguageID		INT

AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CountUserBranch			INT


	
--- ######## DELETE The SELECTED Calendr Trans TYPE ########### 
	DELETE FROM HrTmsCalendarTypes
		WHERE ID = @CalendarTypeID

--- ######## DELETE ALL Calendr Trans THAT USER THIS CALENDAR TYPE Versions  ########### 
	DELETE FROM HrTmsCalendarTypeVersions
		WHERE CalendarTypeID = @CalendarTypeID
		
END



-- SQL_STORED_PROCEDURE API_TTS_DeleteUserBranch
CREATE PROCEDURE [dbo].[API_TTS_DeleteUserBranch] 
	 @CompanyID		INT	, @UserID		INT			,
	 @BranchID		INT , @LanguageID	INT	
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @MapUrl						VARCHAR(MAX)

	SET @Date = GETDATE()
	
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserID			= AU.ID				, 
		   @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @UserID

--- ######### CHECK IF Account VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
--	IF @AccountStatusID <> 'Active' 
--	BEGIN
--		IF @LanguageID = 1
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END
-------- VALIDATION(2):  CHECK IF ACCOUNT Expired ------
--	IF CONVERT(DATE,@ExpiryDate) < @DATE
--	BEGIN
--		IF @LanguageID = 1
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END

---#####  DELETE Users BRANCHE ######
	DELETE FROM Sys_UserCompanyBranches
	WHERE CompanyBranchID	= @BranchID
	 AND  UserID			= @UserID

	SELECT 'Done' AS Done
	Return

END



-- SQL_STORED_PROCEDURE API_TTS_Device_Confirm
CREATE PROCEDURE [dbo].[API_TTS_ConfirmDevice]
	@CompanyID				INT		, @UserID		INT			,	
	@DeviceID				INT		, @LanguageID	INT		
AS
BEGIN

	UPDATE TrioUserDevices
		SET StatusID = 'Confirmed'
	WHERE ID = @DeviceID	

	SELECT StatusID
		from TrioUserDevices
	where ID = @DeviceID
	
END



-- SQL_STORED_PROCEDURE API_TTS_Device_Delete
CREATE PROCEDURE [dbo].[API_TTS_DeleteDevice] 
	 @CompanyID				INT	,		@UserID	INT		, 
	 @DeviceID				INT	,		@LanguageID INT	
AS
BEGIN
	--UPDATE AccountUserDevices
	--	SET StatusID = 'Deleted'
	--WHERE ID = @UserDeviceID

	DELETE FROM TrioUserDevices
	WHERE ID = @DeviceID

	SELECT 'Done' as Done
	RETURN
END



-- SQL_STORED_PROCEDURE API_TTS_EditBranch
CREATE PROCEDURE [dbo].[API_TTS_EditBranch] 
	 @CompanyID				INT				, @UserID			INT					, @BranchID			INT				, 
	 @Description			VARCHAR(200)	, @Tel				varchar(50)			, @CountryID		varchar(5)		, 
	 @Address				nvarchar(200)	, @CityDescription	VARCHAR(100)		, @TimeZone			varchar(50)		, 
	 @Barcode				varchar(100)	, @MapUrl			VARCHAR(250)		, --@Image			VARBINARY(MAX)	,
	 @LanguageID			INT			
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @CityID						INT
	DECLARE @CountUserBranch			INT
	--DECLARE @MapUrl						VARCHAR(MAX)
	DECLARE @NewBranchID				INT
	DECLARE @CountryDiscriptionEn		varchar(30)
	DECLARE @CountryDiscriptionAr		varchar(30)
	DECLARE @CityDiscriptionEn			varchar(30)
	DECLARE @CityDiscriptionAr			varchar(30)

	SET @Date = GETDATE()
	--SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.Active		,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @UserID

	SELECT	@CityID = ID						, 
			@CityDiscriptionEn = DescriptionEn	, 
			@CityDiscriptionAr = DescriptionAr
		FROM GenCities 
	WHERE CountryID		= @CountryID 
		

	SELECT	@CountryID = ID							,
			@CountryDiscriptionEn = DescriptionEn	, 
			@CountryDiscriptionAr = DescriptionAr
		FROM GenCountries
	WHERE ID like @CountryID + '%' 



--- ######### CHECK IF USER VALIDATION  ##########
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
--	IF @AccountStatusID <> 'Active' 
--	BEGIN
--		IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE 
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END
-------- VALIDATION(2):  CHECK IF ACCOUNT Expired ------
--	IF CONVERT(DATE,@ExpiryDate) < @DATE
--	BEGIN
--		IF @LanguageID = 2
--		BEGIN
--			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--		ELSE 
--		BEGIN
--			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
--			RAISERROR(@ErrorMassege , 18 , 2)
--			RETURN
--		END
--	END

	IF (@BranchID <> 0)
	BEGIN

--- ######## Edit The Branch Info ########### 
		UPDATE Sys_CompanyBranches
			SET DescriptionEn		 = ISNULL(@Description		 , '')	,
				DescriptionAr		 = ISNULL(@Description		 , '')	,
				Telephone			 = ISNULL(@Tel				 , '')	,
				CountryID			 = ISNULL(@CountryID		 , '')	,
				CityID				 = ISNULL(@CityID			 , '')	,
				TimeZone			 = ISNULL(@TimeZone			 , '')	,
				Barcode				 = ISNULL(@Barcode			 , '')	,
				Address				 = ISNULL(@Address			 , '')	,
				MapUrl				 = ISNULL(@MapUrl			 ,	0)	
				--Image				 = @Image			 
		WHERE ID = @BranchID

		SELECT  SCB.ID As BranchID				, IIF(SCB.Active= 1,'Active' , 'InActive') AS Active							,
				ISNULL(SCB.active,0) IsActive	, IIF(@LanguageID= 1, SCB.DescriptionEn	, SCB.DescriptionAr) AS Description		,
				Telephone						, MapUrl			, SCB.Barcode		, SCB.Address		, SCB.CountryID		,
				IIF(@LanguageID = 1,@CountryDiscriptionEn , @CountryDiscriptionEn ) CountryDescrption		, SCB.MainBranch	,
				SCB.Note	, SCB.CityID ,IIF(@LanguageID =1, @CityDiscriptionEn, @CityDiscriptionAr) AS City	--, Image
			FROM Sys_CompanyBranches SCB
			LEFT JOIn GenCities	GC		ON  SCB.CityID		=  GC.id
			LEFT JOIN GenCountries GCO	ON	SCB.CountryID	= GCO.ID
		WHERE   SCB.ID = @BranchID
		ORDER BY SCB.ID
		RETURN
	END
	ELSE
	BEGIN

		INSERT INTO Sys_CompanyBranches
			(
				CompanyID					, DescriptionEn		, DescriptionAr			, Active					, 
				Telephone					, MainBranch		, Mobile				, CountryID					, 
				CityID						, Address			, MapUrl				, Barcode					, 
				TimeZone					--, Image 
			)
		 VALUES
			(
				@CompanyID					, @Description		, @Description			, 0							,
				ISNULL(@Tel		 , '')		, ''				, ISNULL(@Tel , '')		, ISNULL(@CountryID	,'')	,
				ISNULL(@CityID	 , 0 )		, @Address			, @MapUrl				, ISNULL(@Barcode	,'')	,
				ISNULL(@TimeZone , '')		--, @Image			
			)

		SET @NewBranchID = SCOPE_IDENTITY ()

		SELECT  SCB.ID As BranchID				, IIF(SCB.Active= 1,'Active' , 'InActive') AS Active							,
				ISNULL(SCB.active,0) IsActive	, IIF(@LanguageID= 1, SCB.DescriptionEn	, SCB.DescriptionAr) AS Description		,
				Telephone						, MapUrl			, SCB.Barcode		, SCB.Address		, SCB.CountryID		,
				IIF(@LanguageID = 1,@CountryDiscriptionEn , @CountryDiscriptionEn ) CountryDescrption		, SCB.MainBranch	,
				SCB.Note	, SCB.CityID ,IIF(@LanguageID =1, @CityDiscriptionEn, @CityDiscriptionAr) AS City	--, Image
			FROM Sys_CompanyBranches SCB
			LEFT JOIn GenCities	GC		ON  SCB.CityID		=  GC.id
			LEFT JOIN GenCountries GCO	ON	SCB.CountryID	= GCO.ID
		WHERE   SCB.ID = @NewBranchID
		ORDER BY SCB.ID
		RETURN

	END

	----- ##### IF THE BRANCH IS A MAIN BRANCH #######
	--IF ISNULL(@MainBranch,0) > 0 
	--BEGIN 
	--	INSERT INTO Sys_UserCompanyBranches
	--	(CompanyID	, CompanyBranchID	, UserID  )
	--	SELECT 
	--	@CompanyID  , @BranchID			, ID
	--		FROM SysUser
	--	WHERE CompanyID = @CompanyID
	--	--AND Active = 'Active'
	--	AND ID NOT IN (SELECT UserID FROM Sys_UserCompanyBranches WHERE CompanyBranchID = @BranchID )
	--END

END



-- SQL_STORED_PROCEDURE API_TTS_EditTask
CREATE PROCEDURE [dbo].[API_TTS_EditTask]
	 @CompanyID					INT				, @LanguageID		INT				, @UserID		INT			,
	 @StartDate					DATETIME		, @EndDate			DATETIME		, @TaskID		INT			,	
	 @PercentageOfCompletion	DECIMAL(18,6)	
	 
AS
BEGIN

------ EDIT TIMESHEET

	UPDATE ProjectTasks
	SET 
	ActualStart					=	@StartDate			  	   ,
	ActualFinish				=	@EndDate				   , 
	PercentageOfCompletion		=	@PercentageOfCompletion    		 
	WHERE ID = @TaskID
	 

	SELECT @TaskID
	RETURN
END


-- SQL_STORED_PROCEDURE API_TTS_GetAccountContacts
CREATE PROCEDURE [dbo].[API_TTS_GetUserCRMAccountContacts]
	 @CompanyID	 INT , @UserID INT ,  @LanguageID  INT	
AS
BEGIN


	SELECT  CAC.ID		ContactID	, AccountID			, IIF(@LanguageID=1		, CAC.DescriptionEn	,  CAC.DescriptionAr) ContactDescription		,
			PrimaryContact			, RoleID			, IIF(@LanguageID=1		, CR.DescriptionEn	, CR.DescriptionAr)	  RoleDescription			,
			CAC.Telephone			, CAC.Mobile		, Email				, ContactReferenceTypeID	,
			IIF(@LanguageID=1		,CT.DescriptionEn	,  CT.DescriptionAr) ReferenceTypeDescription		,
			IIF(@LanguageID=1		, CA.DescriptionEn	, CA.DescriptionAr) AccountDescription 
		FROM CRMAccountContacts CAC
			left Join GenContactRoles			CR on CAC.RoleID					= CR.ID 
			left join GenContactReferenceTypes	CT on CAC.ContactReferenceTypeID	= CT.ID
			left join CRMAccounts				CA on CAC.AccountID					= CA.ID
	--WHERE  CA.CreatedUser IN ( SELECT UserID FROM SalesDivision_GetManagerTeamUsers(@UserID)) OR CA.CreatedUser = @UserID


END


-- SQL_STORED_PROCEDURE API_TTS_GetAccounts
CREATE PROCEDURE [dbo].[API_TTS_GetAccounts]
	 @CompanyID			INT				, @UserID		INT				, @AccountType		VARCHAR(250)	,
	 @leadSource		VARCHAR(250)	, @Industry		VARCHAR(250)	, @LanguageID		INT
	
AS
BEGIN


	SELECT (SELECT	CA.ID		AccountID	, CA.ParentID			, CA.CustID					, CA.IndustryID			,
					CA.AccountTypeID		, CA.CountryID			, CA.CityID				 	, CA.LeadSourceID		,
					CA.AccountManagerID		, CA.Telephone			, CA.Mobile					, CA.Fax				, 
					CA.WebSite				,
					IIF(@LanguageID=1,CAT.DescriptionEn , CA.DescriptionAr	) AccountTypeDescription					,
					IIF(@LanguageID=1,CA.DescriptionEn  , CA.DescriptionAr	) Description								,
					IIF(@LanguageID=1,CT.DescriptionEn  , CT.DescriptionAr	) Customer									,
					IIF(@LanguageID=1,CI.DescriptionEn	, CI.DescriptionAr	) IndustryDescription						,
					IIF(@LanguageID=1,CLS.DescriptionEn , CLS.DescriptionAr	) LeadSourceDescription						,
					IIF(@LanguageID=1,GN.DescriptionEn  , GN.DescriptionAr	) CountyDescription							,
					IIF(@LanguageID=1,GC.DescriptionEn  , GC.DescriptionAr	) CityDescription 							,
					IIF(@LanguageID=1,HET.FullNameEn    , HET.FullNameAr	) AccountManagerDescription 				,
					(SELECT Count(ID) FROM CRMActivities WHERE AccountID=CA.ID) ActivityCount							,
					CA.Address				, Location				, CA.Note											,

					--CONTACTS
					(SELECT 	contact.ID	ContactID	, contact.AccountID		, contact.PrimaryContact	,
								contact.RoleID			, 
								contact.Telephone		, contact.Mobile		, contact.Email				, ContactReferenceTypeID	,
								IIF(@LanguageID=1		, contact.DescriptionEn	, contact.DescriptionAr )		ContactDescription		,
								IIF(@LanguageID=1		, CRA.DescriptionEn		, CRA.DescriptionAr		)		AccountDescription		,
								IIF(@LanguageID=1		, CR.DescriptionEn		, CR.DescriptionAr		)		RoleDescription			,
								IIF(@LanguageID=1		, CTT.DescriptionEn		, CTT.DescriptionAr		)		ReferenceTypeDescription	
					FROM CRMAccountContacts			contact
					LEFT JOIN	GenContactRoles				CR		ON contact.RoleID					= CR.ID
					LEFT JOIN	GenContactReferenceTypes	CTT		ON contact.ContactReferenceTypeID	= CTT.ID
					left join	CRMAccounts					CRA		ON contact.AccountID				= CRA.ID
					WHERE contact.AccountID = CA.ID 
					For Json PATH
					)	Contact ,

					--ACTIVITIES
				(	SELECT Activities.ID	ActivityID	, Activities.CompanyID		, Activities.ActivityTypeID				,
					IIF(@LanguageID=1,ActivityTypes.DescriptionEn,ActivityTypes.DescriptionAr) ActivityTypeDescription		,
					ActivityStatusID			, Activities.CustID					, Activities.AccountID					,
					IIF(@LanguageID=1	, CT.DescriptionEn,CT.DescriptionAr)		 Customer								,
					IIF(@LanguageID=1	, CA.DescriptionEn,CA.DescriptionAr)	AccountDescription							, 		
					IIF(@LanguageID=1	, CART.DescriptionEn,CART.DescriptionAr)	 ResultTypeDescription					, 
					IIF(@LanguageID=1	, CAA.DescriptionEn,CAA.DescriptionAr)	ActionTypeDescription						, 
					IIF(@LanguageID=1 , CRAC.DescriptionEn,CRAC.DescriptionAr)	ContactDescription		, 		
					ContactID			, ActivityReferenceID	, OldActivityID		, ActivityDate							,
					ResultTypeID		, PriorityID			, AssignedFrom ,	IIF(@LanguageID = 1 , hr.FullNameEn, hr.FullNameAr)	AssignedFromDescription	,
					AssignedTo			,
					Activities.Note		, ActionTypeID			, ActionNote		, ActionDate							, 
					ActionTime			, LastUpdateDate		, WorkedHours		, ActivityRate							,
					Activities.MapUrl			, ActivityTypes.Color				,
					Convert(BIT,IIF(ActivityStatusID='Completed' ,0,1))	IsVisible											, 	
					Convert(BIT,IIF(ActivityStatusID='Created' ,1,0))	IsStart												, 		
					(	SELECT IIF (@LanguageID=1,HET.FUllNameEn + '	, ',HET.FUllNameAr +' , ')  
							FROM HrEmpTable HET  
								WHERE DBO.Gen_MultiCheckBox_Compare(Activities.AssignedTo, Convert(Varchar(10),HET.ID )) = 1
									FOR XML PATH('')) AssignedDescription 
					FROM CRMActivities				Activities
					LEFT JOIN	CRMActivityResultTypes		CART			ON Activities.ResultTypeID			= CART.ID
					LEFT JOIN	CRMActivityReferences		CAR				ON Activities.ActivityReferenceID	= CAR.ID
					LEFT JOIN	CRMActivityActionTypes		CAA				ON Activities.ActionTypeID			= CAA.ID
					LEFT JOIN	CRMActivityTypes			ActivityTypes	ON Activities.ActivityTypeID		= ActivityTypes.ID	
					LEFT JOIN CRMAccountContacts			CRAC			ON Activities.ContactID				= CRAC.ID
					left Join HrEmpTable					HR				on HR.ID							= Activities.AssignedFrom 
					WHERE Activities.AccountID = CA.ID
				
					For Json PATH
					)	Activity
		FROM		CRMAccounts					CA
		LEFT JOIN	CRMAccountTypes				CAT				ON CA.AccountTypeID					= CAT.ID
		LEFT JOIN	CRMIndustries				CI				ON CA.IndustryID					= CI.ID
		LEFT JOIN	HrEmpTable					HR				ON CA.AccountManagerID				= HR.ID
		LEFT JOIN	CRMLeadSources				CL				ON CA.LeadSourceID					= Cl.ID
		LEFT JOIN   GenCountries				GN				ON CA.CountryID						= GN.ID
		LEFT JOIN	GenCities					GC				ON CA.CityID						= GC.ID
		LEFT JOIN	CustTable					CT				ON CA.CustID						= CT.ID
		LEFT JOIN	CRMLeadSources				CLS				ON CA.LeadSourceID					= ClS.ID
		LEFT JOIN	HrEmpTable					HET				ON CA.AccountManagerID				= HET.ID			
	WHERE CA.CreatedUser			IN ( SELECT UserID  FROM SalesDivision_GetManagerTeamUsers(@UserID)) OR CA.CreatedUser = @UserID
	For Json PATH )

		


END


-- SQL_STORED_PROCEDURE API_TTS_GetAccountsFilter

CREATE PROCEDURE[dbo].[API_TTS_GetAcountesFilter] 
	 @CompanyID	 INT , @UserID INT ,  @LanguageID  INT	

AS
BEGIN
	
	DECLARE @Flag		bit
	set @Flag = 0 

	
		SELECT  ID , IIF(@LanguageID = 1,DescriptionEn , DescriptionAr) as Description  ,'AccountType' as Type  ,
				CONVERT(Bit,IIF( ID IN (SELECT AccountTypeID 
											FROM CRMAccounts CA
												WHERE AccountTypeID  IN (SELECT UserID
																			FROM SalesDivision_GetManagerTeamUsers(@UserID)) OR CA.CreatedUser = @UserID), 1,0)) IsVisible , @Flag as IsActive
			FROM CRMAccountTypes CAT
	
		Union

		SELECT   CONVERT(VARCHAR(10),ID) as ID , IIF(@LanguageID = 1,DescriptionEn , DescriptionAr) as Description  ,'LeadSource' as Type ,
					CONVERT(Bit,IIF( ID IN (SELECT LeadSourceID
												FROM CRMAccounts CA
													WHERE LeadSourceID IN  (SELECT UserID 
																				FROM SalesDivision_GetManagerTeamUsers(@UserID)) OR CA.CreatedUser = @UserID), 1,0)) IsVisible , @Flag as IsActive
			FROM CRMLeadSources CLS
		
		Union

		SELECT CONVERT(VARCHAR(10),ID) as ID , IIF(@LanguageID = 1,DescriptionEn , DescriptionAr) as Description  ,'Industry' as Type , 
					CONVERT(Bit,IIF( ID IN (SELECT IndustryID 
												FROM CRMAccounts CA
													WHERE IndustryID  IN  (SELECT UserID 
																				FROM SalesDivision_GetManagerTeamUsers(@UserID)) OR CA.CreatedUser = @UserID), 1,0)) IsVisible  , @Flag as IsActive
			FROM CRMIndustries CI


END



-- SQL_STORED_PROCEDURE API_TTS_GetAccountsLookUps

CREATE PROCEDURE[dbo].[API_TTS_GetAccountslookup] 
	 @CompanyID	 INT , @UserID INT ,  @LanguageID  INT	

AS
BEGIN

	SELECT convert(varchar(50),ID) ID , IIF(1=1,fullnameEn, fullnameAr) Description , 'Account Manager' as Type
	INTO #TempAccountslookup
		FROM HrEmpTable
	WHERE UserID IS NOT NULL AND EmpStatusID = 'On Duty'
	
	SELECT *
		FROM #TempAccountslookup
	RETURN

	DROP TABLE #TempAccountslookup

END


-- SQL_STORED_PROCEDURE API_TTS_GetActivities
CREATE PROCEDURE [dbo].[API_TTS_GetActivities]
	 @CompanyID			INT				, @UserID			INT				, @Status			Varchar(250)	,
	 @ActivityType		VARCHAR(250)	, @Customer			VARCHAR(250)	, @FromDate			Date			,
	 @ToDate			Date			, @Time				Time			, @LanguageID		INT			

AS
BEGIN

	----------------### Status ####-------------
	SELECT  ID AS StatusID , DescriptionEn , DescriptionAr INTO #Status
		FROM CRMActivityStatus
	WHERE ISNULL(@Status	 , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Status , CONVERT(VARCHAR(50) , ID))	= 1

	IF ISNULL(@Status, '') = ''
		SET @Status = NULL

	----------------### ActionType ####-------------
	SELECT  ID AS ActivityTypeID , DescriptionEn , DescriptionAr INTO #ActivityType
		FROM CRMActivityTypes
	WHERE ISNULL(@ActivityType , '')												<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@ActivityType, CONVERT(VARCHAR(50) , ID))	= 1

	IF ISNULL(@ActivityType, '') = ''
		SET @ActivityType	= NULL

	SELECT  CA.ID																ActivityID					,
			CA.CompanyID														CompanyID					,
			CA.ActivityTypeID													ActivityTypeID				,
			IIF(@LanguageID = 1, CAT.DescriptionEn,	CAT.DescriptionAr)			ActivityTypeDescription		,
			ActivityStatusID													ActivityStatusID			,
			CA.CustID															CustID						,
			CA.AccountID														AccountID					,
			IIF(@LanguageID = 1 , CT.DescriptionEn	, CT.DescriptionAr	)		Customer					,
			IIF(@LanguageID = 1 , CAC.DescriptionEn	, CAC.DescriptionAr	)		AccountDescription			, 		
			IIF(@LanguageID = 1 , CART.DescriptionEn, CART.DescriptionAr)		ResultTypeDescription		, 
			IIF(@LanguageID = 1 , CAA.DescriptionEn	, CAA.DescriptionAr	)		ActionTypeDescription		, 
			IIF(@LanguageID = 1 , CRAC.DescriptionEn, CRAC.DescriptionAr)		ContactDescription			, 		
			ContactID															ContactID					,
			ActivityReferenceID													ActivityReferenceID			,
			OldActivityID														OldActivityID				,
			ActivityDate														ActivityDate				,
			ResultTypeID														ResultTypeID				, 
			PriorityID															PriorityID					, 
			AssignedFrom														AssignedFrom				,
			IIF(@LanguageID = 1 , hr.FullNameEn, hr.FullNameAr)					AssignedFromDescription		,
			CA.AssignedTo														AssignedTo					,
			CA.Note																Note						, 
			ActionTypeID														ActionTypeID				, 
			ActionNote															ActionNote					, 
			ActionDate															ActionDate					, 
			ActionTime															ActionTime					, 
			LastUpdateDate														LastUpdateDate				, 
			WorkedHours															WorkedHours					, 
			ActivityRate														ActivityRate				,
			CA.MapUrl															MapUrl						,
			CAT.Color															Color						,
			Convert(BIT,IIF(ActivityStatusID = 'Completed' ,0,1))				IsVisible					, 	
			Convert(BIT,IIF(ActivityStatusID = 'Created' ,1,0))					IsStart						,
			(SELECT IIF (@LanguageID = 1,HET.FUllNameEn + ',',HET.FUllNameAr + ',')  
				FROM HrEmpTable HET  
				WHERE DBO.Gen_MultiCheckBox_Compare(CA.AssignedTo, Convert(Varchar(10),HET.ID )) = 1
					FOR XML PATH('')) AssignedDescription 
		FROM CRMActivities CA 
			LEFT JOIN CRMActivityTypes			CAT		ON CA.ActivityTypeID		= CAT.ID
			LEFT JOIN CRMAccounts				CAC		ON CA.AccountID				= CAC.ID
			LEFT JOIN CustTable					CT		ON cA.CustID				= CT.ID
			LEFT JOIN CRMActivityResultTypes	CART	ON CA.ResultTypeID			= CART.ID
			LEFT JOIN CRMActivityReferences		CAR		ON CA.ActivityReferenceID	= CAR.ID
			LEFT JOIN CRMActivityActionTypes	CAA		ON CA.ActionTypeID			= CAA.ID
			LEFT JOIN CRMAccountContacts		CRAC	ON CA.ContactID				= CRAC.ID
			left Join HrEmpTable				HR		on HR.ID					= CA.AssignedFrom 
	WHERE CA.CreatedUser	= @UserID
										OR	CA.CreatedUser		IN ( SELECT UserID FROM SalesDivision_GetManagerTeamUsers( @UserID)) 
										OR (CA.AssignedFrom		IN (SELECT HrEmpTable.ID FROM HrEmpTable WHERE HrEmpTable.UserID =  @UserID))
										OR @UserID				IN   (SELECT HrEmpTable.UserID FROM HrEmpTable WHERE HrEmpTable.ID IN (SELECT * FROM ConvertFromStringToIntArray (CA.AssignedTo)   ) )
	  AND (@Status						IS NULL
			OR CA.ActivityStatusID		IN (SELECT StatusID						FROM #Status		))
	  AND (@ActivityType				IS NULL
			OR CA.ActivityTypeID		IN (SELECT ActivityTypeID				FROM #ActivityType	))
	  --AND CONVERT(DATE , CA.ActionDate)	>=  ISNULL(@FromDate	, GETDATE())
	  --AND CONVERT(DATE , CA.ActionDate)	<=	ISNULL(@ToDate		, Dateadd(DAY, -30, GETDATE()))
	  --AND CONVERT(TIME , CA.ActionDate)	=	ISNULL(@Time		, CONVERT(TIME	, GETDATE()))

	  

END


-- SQL_STORED_PROCEDURE API_TTS_GetActivitiesFilter

CREATE PROCEDURE[dbo].[API_TTS_GetActivitiesFilter] 
	 @CompanyID	 INT , @UserID INT ,  @LanguageID  INT	

AS
BEGIN

	DECLARE @Flag		bit
	set @Flag = 0 


	SELECT CONVERT(VARCHAR(10),ID) as ID , IIF(@LanguageID = 1,DescriptionEn , DescriptionAr) as Description,'ActivityType' as Type, @Flag as IsActive,
			CONVERT(Bit,IIF( ID IN (SELECT ActivityTypeID 
									FROM CRMActivities CA
								WHERE	CA.CreatedUser	= @UserID 
								OR		CA.CreatedUser	IN ( SELECT UserID FROM SalesDivision_GetManagerTeamUsers( @UserID)) 
								OR		(CA.AssignedFrom		IN (SELECT HrEmpTable.ID FROM HrEmpTable WHERE HrEmpTable.UserID =  @UserID))
								OR		@UserID				IN   (SELECT HrEmpTable.UserID FROM HrEmpTable WHERE HrEmpTable.ID IN (SELECT * FROM ConvertFromStringToIntArray (CA.AssignedTo) ) )), 1,0)) IsVisible
		FROM CRMActivityTypes
	Union
	SELECT   ID , IIF(@LanguageID = 1,DescriptionEn , DescriptionAr) as Description,'Status' as Type , @Flag as IsActive,
				CONVERT(Bit,IIF( ID IN (SELECT ActivityStatusID 
											FROM CRMActivities CA
										WHERE	CA.CreatedUser	= @UserID 
										OR		CA.CreatedUser	IN ( SELECT UserID FROM SalesDivision_GetManagerTeamUsers( @UserID)) 
										OR		(CA.AssignedFrom		IN (SELECT HrEmpTable.ID FROM HrEmpTable WHERE HrEmpTable.UserID =  @UserID))
										OR		@UserID				IN   (SELECT HrEmpTable.UserID FROM HrEmpTable WHERE HrEmpTable.ID IN (SELECT * FROM ConvertFromStringToIntArray (CA.AssignedTo) ) )), 1,0)) IsVisible
		FROM CRMActivityStatus
	
END






-- SQL_STORED_PROCEDURE API_TTS_GetActivitiesLookUps

CREATE PROCEDURE[dbo].[API_TTS_GetActivitieslookup] 
	 @CompanyID	 INT , @UserID INT ,  @LanguageID  INT	

AS
BEGIN
	
	Select convert(varchar(50),ID) ID , IIF(@LanguageID=1,DescriptionEn, DescriptionAr) Description 	, 'ResultTypes' as Type
	INTO #TempActivitieslookup
		FROM CRMActivityResultTypes

	Insert INTO #TempActivitieslookup
	Select convert(varchar(50),ID) ID , IIF(@LanguageID=1,DescriptionEn, DescriptionAr) Description , 'ActionTypes' as Type
		FROM CRMActivityActionTypes

	Insert INTO #TempActivitieslookup
	Select convert(varchar(50),ID) ID , IIF(@LanguageID=1,DescriptionEn, DescriptionAr) Description , 'Account' as Type
			FROM CRMAccounts

	Insert INTO #TempActivitieslookup
	Select ID , IIF(@LanguageID=1,DescriptionEn, DescriptionAr) Description , 'Priority' as Type
		FROM CRMPriorities

	Insert INTO #TempActivitieslookup
	Select convert(varchar(50),ID) ID , IIF(@LanguageID=1, FullNameEn , FullNameAr) Description , 'Employee' as Type
		FROM HrEmpTable
	WHERE UserID IS NOT NULL AND EmpStatusID = 'On Duty'

	
	SELECT *
		FROM #TempActivitieslookup
	RETURN

	DROP TABLE #TempActivitieslookup

END


-- SQL_STORED_PROCEDURE API_TTS_GetCustomerDataCheckIn
CREATE PROCEDURE API_TTS_GetCustomerDataCheckIn 
	 @CompanyID		INT				, @LanguageID			INT				, @UserID		INT				,  
	 @Latitude		DECIMAL(18,6)	, @Longitude			DECIMAL(18,6)	, @zoom			DECIMAL(18,6)	
AS
BEGIN
	DECLARE @AccountID					INT						DECLARE @BranchID							INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage				VARCHAR(MAX)			DECLARE @ReturnValue						VARCHAR(MAX)			DECLARE @UserMapUrl					varchar(MAX)
	DECLARE @AccountMapUrl				varchar(MAX)			DECLARE @DistanceVariance					DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus					VARCHAR(200)			DECLARE @AccountStatus						VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime					DATETIME				DECLARE @UserBranchValidation				BIT						DECLARE @CalendarID					INT			
	DECLARE @LastVisitID				INT						DECLARE @Duration							DECIMAL(18,6)			DECLARE @CheckInTime				DATETIME
	DECLARE @CustomerLatitude			DECIMAL(18,6)			DECLARE @CustomerLongitude					DECIMAL(18,6)			DECLARE @Customerzoom				DECIMAL(18,6)
	DECLARE @CustomerMapURL				varchar(MAX)			DECLARE @AllowedDistanceVariance			DECIMAL(18,6)
	DECLARE @CustomerID					INT
	DECLARE @SelectedCustomerID			INT						DECLARE @SelectedCustomerDescription		INT
	DECLARE @ReasonOfVisitID			INT
	DECLARE @Note						varchar(MAX)
	
	SET @UserMapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE		= CONVERT(DATE,GETDATE())

	---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.Active									, 
			@AccountID					= A.ID										,
			@CalendarID					= A.CalendarID								,
			@UserBranchValidation		= ISNULL(A.UserBranchValidation , 0 )		,
			@AllowedDistanceVariance	= ISNULL(TT.AllowedDistanceVariance,0)		
		FROM   SysUser AU
			LEFT JOIN HrEmpTable A ON A.ID = AU.CompanyID
			LEFT JOIN TrioTracerParameter TT ON TT.ID = AU.CompanyID
	WHERE AU.ID = @UserID

	SELECT	C.ID							CustID				,
			C.MapUrl						MapURL				,  
			TT.AllowedDistanceVariance		DistanceVariance	,
			@UserID							UserID 
		INTO #UserCustomer
	FROM CustTable C
	LEFT JOIN TrioTracerParameter TT ON TT.ID = C.CompanyID

	WHERE 1 = 2

	DELETE FROM #UserCustomer

	
	BEGIN
		DECLARE AccountCustomers CURSOR FOR
			SELECT  ID , MapUrl
				FROM CustTable
			WHERE	CompanyID	= @AccountID
				
		OPEN AccountCustomers
			
		FETCH NEXT FROM AccountCustomers INTO	@CustomerID , @CustomerMapURL
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @CustomerLatitude = ( SELECT SUBSTRING(@CustomerMapURL, 
							CHARINDEX('"latitude":', @CustomerMapURL) + LEN('"latitude":'), 
							CHARINDEX(',"longitude":', @CustomerMapURL) 
							- CHARINDEX('"latitude":', @CustomerMapURL) - LEN('"latitude":')))

			SET @CustomerLongitude = (SELECT SUBSTRING(@CustomerMapURL, 
							CHARINDEX('"longitude":', @CustomerMapURL) + LEN('"longitude":'), 
							CHARINDEX(',"zoom":', @CustomerMapURL) 
							- CHARINDEX('"longitude":', @CustomerMapURL) - LEN('"longitude":')) )

			SET @Customerzoom = (SELECT SUBSTRING(@CustomerMapURL, 
							CHARINDEX('"zoom":', @CustomerMapURL) + LEN('"zoom":'), 
							CHARINDEX('}', @CustomerMapURL) 
							- CHARINDEX('"zoom":',@CustomerMapURL) - LEN('"zoom":')))
			
			SET @DistanceVariance = 0
			--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@CustomerLatitude, @Latitude, @CustomerLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

			IF @DistanceVariance < @AllowedDistanceVariance 
			BEGIN
				INSERT INTO #UserCustomer
				(CustID			, MapURL			, DistanceVariance  , UserID)
				VALUES 
				(@CustomerID	, @CustomerMapURL	, @DistanceVariance , @UserID )
			END

		FETCH NEXT FROM AccountCustomers INTO  @CustomerID , @CustomerMapURL
		END
		CLOSE AccountCustomers
		DEALLOCATE AccountCustomers
	END

	SET @SelectedCustomerID = (SELECT TOP 1 CustID  FROM #UserCustomer 
		ORDER BY ISNULL(DistanceVariance , 0) ASC )
	
	SELECT	C.ID							CustID				,
			C.MapUrl						MapURL				,  
			TT.AllowedDistanceVariance		DistanceVariance		
		INTO #ReturnedUserCustomer
	FROM CustTable C
	LEFT JOIN Sys_CompanyInfo A ON A.ID = C.CompanyID
	LEFT JOIN TrioTracerParameter TT ON TT.ID = C.CompanyID
	WHERE 1 = 2

	DELETE FROM #UserCustomer
	WHERE UserID = @UserID
	
	SELECT ID As CustomerID, DescriptionEn AS CustomerName , CONVERT(DATE,(SELECT GETDATE())) AS DATE , CONVERT(Time,(SELECT GETDATE())) AS Time ,
		MapUrl , @ReasonOfVisitID AS ReasonOfVisitID , @Note As Note ,
		IIF (ID = ISNULL(@SelectedCustomerID,0) , 1 , 0 ) As NearestCustomerFlag
		from  CustTable 
	WHERE CompanyID = @AccountID


END



-- SQL_STORED_PROCEDURE API_TTS_GetDailylogs
CREATE PROCEDURE [dbo].[API_TTS_GetDailylogs]
	 @CompanyID					INT				, @LanguageID		INT				, @UserID		INT			,
	 @FromDate					DATETIME		, @ToDate			DATETIME		
	 
AS
BEGIN


	DECLARE @EMP			INT
	declare @hour			int

	SELECT @EMP = ID
		FROM HrEmpTable
	WHERE UserID = @UserID
	
	SELECT	EmpID											, 
			CONVERT(VARCHAR(10), logDateTime, 105) as datee	,
			Min(logDateTime) Checkin						,
			Max(logdateTime) Checkout						,
			DATEDIFF(HOUR,  Min(logDateTime) , Max(logdateTime)   )
		FROM HrTmsDailyLogs
		WHERE EmpID = 16
	GROUP BY EmpID , CONVERT(VARCHAR(10), logDateTime, 105)
--	HAVING CONVERT(VARCHAR(10), @Date , 105) = CONVERT(VARCHAR(10), Min(logDateTime), 105)
	
		SELECT 'DONE'
		RETURN







END


-- SQL_STORED_PROCEDURE API_TTS_GetDailylogsDetails
CREATE PROCEDURE [dbo].[API_TTS_GetDailylogsDetails]
	 @CompanyID					INT				, @UserID			INT			,
	 @Date						DATE		, @LanguageID		INT	
	 
AS
BEGIN

	DECLARE @EMP			INT

	SELECT @EMP = ID
		FROM HrEmpTable
	WHERE UserID = @UserID
	--SELECT @EMP
	--RETURN
	SELECT	EmpID , 
			CONVERT(VARCHAR(10), Min(logDateTime), 105) as datee,
			Min(logDateTime) Checkin ,
			Max(logdateTime) Checkout ,
			DATEDIFF(HOUR,  Min(logDateTime) , Max(logdateTime)   ) AS hour 
		FROM HrTmsDailyLogs
		WHERE EmpID = @EMP
	GROUP BY EmpID 
	HAVING CONVERT(VARCHAR(10), @Date , 105) = CONVERT(VARCHAR(10), Min(logDateTime), 105)
	
		SELECT 'DONE'
		RETURN


END

### SQL_STORED_PROCEDURE dbo.API_TTS_GetEmployeeCalendar 
-- =============================================
-- Author:		<ABDULAH ,,Name>
-- Create date: <Create Date,24-2-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_TTS_GetEmployeeCalendar ]
	 @CompanyID			INT			, @UserID			INT		, @IsOccasions		BIT		,
	 @users				Varchar(250), @LanguageID		INT	 
AS
BEGIN 


	----------------------------------------------------------------------------------

SELECT( 	select(	SELECT  CA.ID																ActivityID					,
					CA.CompanyID														CompanyID					,
					CA.ActivityTypeID													ActivityTypeID				,
					IIF(@LanguageID = 1, CAT.DescriptionEn,	CAT.DescriptionAr)			ActivityTypeDescription		,
					ActivityStatusID													ActivityStatusID			,
					CA.CustID															CustID						,
					CA.AccountID														AccountID					,
					IIF(@LanguageID = 1 , CT.DescriptionEn	, CT.DescriptionAr	)		Customer					,
					IIF(@LanguageID = 1 , CAC.DescriptionEn	, CAC.DescriptionAr	)		AccountDescription			,
					IIF(@LanguageID = 1 , CART.DescriptionEn, CART.DescriptionAr)		ResultTypeDescription		,
					IIF(@LanguageID = 1 , CAA.DescriptionEn	, CAA.DescriptionAr	)		ActionTypeDescription		,
					IIF(@LanguageID = 1 , CRAC.DescriptionEn, CRAC.DescriptionAr)		ContactDescription			,
					ContactID															ContactID					,
					ActivityReferenceID													ActivityReferenceID			,
					OldActivityID														OldActivityID				,
					ActivityDate														ActivityDate				,
					ResultTypeID														ResultTypeID				,
					PriorityID															PriorityID					,
					AssignedFrom														AssignedFrom				,
					IIF(@LanguageID = 1 , hr.FullNameEn, hr.FullNameAr)					AssignedFromDescription		,
					AssignedTo															AssignedTo					,
					CA.Note																Note						,
					ActionTypeID														ActionTypeID				,
					ActionNote															ActionNote					,
					ActionDate															ActionDate					,
					ActionTime															ActionTime					,
					LastUpdateDate														LastUpdateDate				,
					WorkedHours															WorkedHours					,
					ActivityRate														ActivityRate				,
					CA.MapUrl															MapUrl						,
					CAT.Color															Color						,
					Convert(BIT,IIF(ActivityStatusID = 'Completed' ,0,1))				IsVisible					,
					Convert(BIT,IIF(ActivityStatusID = 'Created' ,1,0))					IsStart						,
					(SELECT IIF (@LanguageID = 1,HET.FUllNameEn + ',',HET.FUllNameAr + ',')  
						FROM HrEmpTable HET  
							WHERE DBO.Gen_MultiCheckBox_Compare(CA.AssignedTo, Convert(Varchar(10),HET.ID )) = 1
							FOR XML PATH(''))											AssignedDescription 
					FROM CRMActivities CA 
						LEFT JOIN CRMActivityTypes			CAT		ON CA.ActivityTypeID		= CAT.ID
						LEFT JOIN CRMAccounts				CAC		ON CA.AccountID				= CAC.ID
						LEFT JOIN CustTable					CT		ON cA.CustID				= CT.ID
						LEFT JOIN CRMActivityResultTypes	CART	ON CA.ResultTypeID			= CART.ID
						LEFT JOIN CRMActivityReferences		CAR		ON CA.ActivityReferenceID	= CAR.ID
						LEFT JOIN CRMActivityActionTypes	CAA		ON CA.ActionTypeID			= CAA.ID
						LEFT JOIN CRMAccountContacts		CRAC	ON CA.ContactID				= CRAC.ID
						LEFT JOIN HrEmpTable				HR		on HR.ID					= CA.AssignedFrom 
	WHERE	CA.CreatedUser	= @UserID
	OR		CA.CreatedUser	IN ( SELECT UserID FROM SalesDivision_GetManagerTeamUsers( @UserID)) 
	OR (CA.AssignedFrom		IN (SELECT HrEmpTable.ID FROM HrEmpTable WHERE HrEmpTable.UserID =  @UserID))
	OR @UserID							IN   (SELECT HrEmpTable.UserID FROM HrEmpTable WHERE HrEmpTable.ID IN (SELECT * FROM ConvertFromStringToIntArray (CA.AssignedTo)   ) )
	FOR JSON PATH  ) Activities	,
	(	SELECT  ID			, CompanyID	, DescriptionAr	, DescriptionEn	, 
					FromDate	, ToDate	, Calendars
				FROM  HrTimeEidHolidays 
			WHERE @IsOccasions = 1
			FOR JSON PATH ) Holidays
			FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
	)
	
END







-- SQL_STORED_PROCEDURE API_TTS_GetEmployeeCalenderLookUps

CREATE PROCEDURE[dbo].[API_TTS_GetEmployesCalender_LookUps] 
	@CompanyID			INT				, @UserID				INT				, @LanguageID			INT

AS
BEGIN



	SELECT distinct		U.ID As UserID													,
						IIF(@LanguageID = 1,US.FullNameEn, US.FullNameAr )	FullName	,
						Convert(Bit	,IIF( @userID = U.ID , 1,	0	)	)	IsChecked	,
						U.Mobile						, U.Email		
		FROM SysUser U 
		LEFT JOIN HrEmpTable US ON US.UserID = U.ID 
		LEFT JOIN Sys_UserCompanyBranches SUB on U.ID = SUB.UserID 
	WHERE U.active = 1 and US.CompanyID IN ( SELECT Top(1) ISNULL(CompanyID,1) 
												From SysUserCompanies
											WHERE UserID = @UserID			) 

 

END


-- SQL_STORED_PROCEDURE API_TTS_GetLastUserAttendanceLog
CREATE PROCEDURE [dbo].[API_TTS_GetLastUserAttendanceLog]
	@CompanyID			INT		, @UserID				INT		, @LanguageID		INT					 
	 		
AS
BEGIN

	DECLARE @LogUserID					INT					DECLARE @DailyLogsID					INT
	DECLARE @LogType					VARCHAR(20)			DECLARE @DailyLogsCompanyID				INT
	DECLARE @EmpID						INT					DECLARE @DailyLogsEMPID					INT
	DECLARE @SOSAllowed					BIT					DECLARE @DailyLogsLogStatusID			VARCHAR(200)
	DECLARE @AllowOffline				BIT					DECLARE @DailyLogsLogType				VARCHAR(200)
	DECLARE @UserBranchValidation		BIT					DECLARE @DailyLogsLogDateTime			DATETIME
	DECLARE @WorkAtHome					BIT					DECLARE @DailyLogsServerLogDateTime		DATETIME
	DECLARE @HomeMapUrl					VARCHAR(200)		DECLARE @DailyLogsBarcode				VARCHAR(200)
	DECLARE @EnforceBracode				BIT					DECLARE @DailyLogsMapUrl				VARCHAR(MAX)
	DECLARE @TimeZone					VARCHAR(200)		DECLARE @DailyLogsDeviceID				INT
	DECLARE @AutoCheckEveryMinutes		INT					DECLARE @DailyLogsTMSEmpCode			VARCHAR(200)
	DECLARE @IsActive					BIT					DECLARE @DailyLogsTmsEmployeeID			INT
	DECLARE @DailyLogsCompanyBranchID	INT					DECLARE @DailyLogsImportID				INT
	DECLARE	@DailyLogsAddress			NVARCHAR(200)

	
	SELECT @EmpID =ID
		FROM HrEmpTable
	WHERE USERID= @UserID

	SELECT top(1) @LogUserID = ID , @LogType = LogType	
		FROM HrTmsDailyLogs  
	WHERE EmpID	=	@EmpID	
		AND Convert(Date,LogDateTime)= Convert(Date,GetDate())
	ORDER BY ID DESC

	SELECT	@SOSAllowed				= ISNULL(TTGroup.SOSAllowed		, 0 ) , @AllowOffline			= ISNULL(TTGroup.AllowOffline			,	0 )	,
			@UserBranchValidation	= ISNULL(HR.UserBranchValidation, 0 ) , @WorkAtHome				= ISNULL(HR.WorkAtHome						,	0 )	,
			@HomeMapUrl				= ISNULL(HomeMapUrl				, '') , @EnforceBracode			= ISNULL(TTGroup.EnforceBracode			,	'')	,
			@TimeZone				= ISNULL(HR.TimeZone			, '') , @AutoCheckEveryMinutes	= ISNULL(TTGroup.AutoCheckEveryMinutes  ,	'')
		FROM HrEmpTable HR
		LEFT Join TrioTracerGroups TTGroup ON TTGroup.ID =HR.TriotracerGroupID
	WHERE UserID	= @UserID


	IF(@LogType = 'CheckIn')
	BEGIN

		PRINT('CHECK iN')
		SELECT	TOP (1) ID				, CompanyID			, CompanyBranchID		, EmpID						,
						LogStatusID		, LogType			, LogDateTime			, ServerLogDateTime			,
						MapUrl			, Barcode			, DeviceID				, TMSEmpCode				,
						ImportID		, TmsEmployeeID		, Address				, @AutoCheckEveryMinutes	,
						@SOSAllowed		, @AllowOffline		, @UserBranchValidation	, @WorkAtHome				,
						@HomeMapUrl		, @EnforceBracode	, @TimeZone											,
						Convert(Bit, IIF(LogType = 'CheckIn' ,	1	,	0	)) IsActive 
			FROM  HrTmsDailyLogs 	
		WHERE   ID		<= @LogUserID
		AND		LogType	= 'CheckIn'
		AND		Convert(Date,LogDateTime)= Convert(Date,GetDate())
		
	END
	ELSE
	BEGIN
		PRINT('CHECK OUT')
		SELECT	TOP (1) @DailyLogsID			  = ISNULL(ID				, '')	, @DailyLogsCompanyID		  = ISNULL(CompanyID		 , '')	, 
						@DailyLogsCompanyBranchID = ISNULL(CompanyBranchID	, '')	, @DailyLogsEMPID			  = ISNULL(EmpID			 , '')	,
						@DailyLogsLogStatusID	  = ISNULL(LogStatusID		, '')	, @DailyLogsLogType			  = ISNULL(LogType			 , '')	,
						@DailyLogsLogDateTime	  = ISNULL(LogDateTime		, '')	, @DailyLogsServerLogDateTime = ISNULL(ServerLogDateTime , '')	,
						@DailyLogsMapUrl		  = ISNULL(MapUrl			, '')	, @DailyLogsBarcode			  = ISNULL(Barcode			 , '')	,
						@DailyLogsDeviceID		  = ISNULL(DeviceID			, '')	, @DailyLogsTMSEmpCode		  = ISNULL(TMSEmpCode		 , '')	,
						@DailyLogsImportID		  = ISNULL(ImportID			, '')	, @DailyLogsTmsEmployeeID	  = ISNULL(TmsEmployeeID	 , '')	, 
						@DailyLogsAddress		  = ISNULL(Address			, '')																	,
						@IsActive=Convert(Bit, IIF(LogType = 'CheckIn' ,1,0	))  
			FROM HrTmsDailyLogs 
		WHERE   ID > @LogUserID 
		
	END

	If(@LogUserID > @DailyLogsID and @DailyLogsLogType = 'CheckOut'  )
	BEGIN

		SELECT	@DailyLogsID				AS DailyLogsID			, @DailyLogsCompanyID			AS	CompanyID			,
				@DailyLogsCompanyBranchID	AS CompanyBranchID		, @DailyLogsEMPID				AS	EMPID				,
				@DailyLogsLogStatusID		AS LogStatusID			, @DailyLogsLogType				AS	LogType				,
				@DailyLogsLogDateTime		AS LogDateTime			, @DailyLogsServerLogDateTime	AS ServerLogDateTime	,
				@DailyLogsMapUrl			AS MapUrl				, @DailyLogsBarcode				AS Barcode				,
				@DailyLogsDeviceID			AS DeviceID				, @DailyLogsTMSEmpCode			AS TMSEmpCode			,
				@DailyLogsImportID			AS ImportID				, @DailyLogsTmsEmployeeID		AS TmsEmployeeID		,
				@DailyLogsAddress			AS Address				, @SOSAllowed					AS SOSAllowed			,
				@AllowOffline				AS AllowOffline			, @UserBranchValidation			AS UserBranchValidation	, 
				@WorkAtHome					AS WorkAtHome			, @HomeMapUrl					AS HomeMapUrl			,
				@EnforceBracode				AS EnforceBracode		, @TimeZone						AS TimeZone				, 
				@IsActive					AS IsActive				
		RETURN
	END

END


-- SQL_STORED_PROCEDURE API_TTS_GetUserAttendLogs
CREATE PROCEDURE [dbo].[API_TTS_GetUserAttendLogs]
	 @CompanyID			INT			,	@UserID				INT				,
	 @Date				DATE		,	@LanguageID			INT	
AS
BEGIN

	SELECT	 HDL.ID LogsID	, EmpID		, MapUrl	, HT.Id EmployeeID	,
			 IIF( @LanguageID = 1 , HT.FullNameEn , HT.FullNameAr) FullName , 
			 HDL.LogType	, HDL.LogDateTime		,HDL.Address	,HT.Image , 
			 Convert( Bit , IIF(LogType = 'CheckIn' , 1 , 0 ) ) IsCheckIn
		FROM HrTmsDailyLogs HDL left Join HrEmpTable HT on HDL.EmpID = HT.ID 
	WHERE  CONVERT(Date,LogDateTime) = @Date
	REturn

END




-- SQL_STORED_PROCEDURE API_TTS_GetUserCalendarLogs
CREATE PROCEDURE [dbo].[API_TTS_GetUserCalendarLogs]
	 @CompanyID		INT				,	@UserID			INT				, 
	 @FromDate		DATE			,	@ToDate			DATE			,
	 @LanguageID	INT				
AS
BEGIN

	DECLARE @StartDate				DATE				DECLARE @EndDate				DATE
	DECLARE @StartDate_Temp			DATE				DECLARE @Date					Date
	DECLARE @IsToDay				Bit					DECLARE @IsActive				Bit
	DECLARE @CheckIN				VARCHAR(50)			DECLARE @CheckOut				VARCHAR(50)
	DECLARE @CheckInDate			DateTIME			DECLARE @CheckOutDate			DateTIME
	DECLARE @Total					vARCHAR(10)			DECLARE @EmpID					INT
	DECLARE @DailyLogsID			INT

	SELECT @EmpID = ID
		FROM HrEmpTable
	WHERE UserID = @UserID

	SELECT @StartDate = @FromDate , @EndDate = @ToDate ;

	SELECT CONVERT(DATE, NULL) Date
		INTO #Dates

	DELETE FROM #Dates

	SET @StartDate_Temp = @StartDate

	WHILE @EndDate >= @StartDate_Temp AND @StartDate_Temp <= COnVERT(DATE,GETDATE())
	BEGIN

		INSERT INTO #Dates (Date)
		SELECT @StartDate_Temp

		SET @StartDate_Temp = DATEADD(DAY , 1 , @StartDate_Temp)

	END
	
	--SELECT * FROM #Dates
	
	--DROP TABLE #Dates-------------------------------------------------------------------

	CREATE TABLE #MyLogs 
		(
			EmpId		INT			,
			DateTimes	Date		,
			CheckIn		datetime	,
			CheckOut	datetime	,
			totalHour	VARCHAR(50)	,
			IsActive	BIT			,
			IsToday		BIT			
		)

	DECLARE Temp CURSOR FOR 
		SELECT Date 
			FROM #Dates

	OPEN Temp 
	FETCH NEXT FROM Temp INTO @Date  

	WHILE @@FETCH_STATUS = 0  
	BEGIN  

		SET @Total		= 0			SET @DailyLogsID = 0
		SET @IsToDay	= 0			SET @CheckInDate = NULL
		SET @IsActive	= 1			SET  @CheckOutDate = NULL
		SET @CheckIN	=NULL
		SET @CheckOut	=NULL
		

	
---  Get CheckIn Infromation -------------------------------------------------------------------------		
		SELECT  Top(1) @CheckIN=LogType , @DailyLogsID=ID , @CheckInDate=LogDateTime
			FROM HrTmsDailyLogs
		WHERE Convert(Date,LogDateTime) = @Date
			AND LogType					= 'CheckIn'
			AND  EmpID					= @empID

		IF( @CheckIN IS NULL )
		BEGIN

			SET @IsActive = 0

		END

		ELSE
---  Get CheckOut Infromation -------------------------------------------------------------------------
		SELECT  Top(1)   @CheckOut =LogType , @DailyLogsID = ID , @CheckOutDate = LogDateTime
			FROM HrTmsDailyLogs
		WHERE Convert(Date,LogDateTime)	= @Date
		--	AND LogType					= 'CheckOut'
			AND  EmpID					= @empID
		Order By id DESC

		IF ( @CheckOut = 'CheckIn')
		BEGIN

			SELECT   Top(1) @CheckOut=LogType , @DailyLogsID=ID , @CheckOutDate=LogDateTime
				FROM HrTmsDailyLogs
			WHERE	LogType					  = 'CheckOut'
				AND EmpID					  = @EmpID
				AND Convert(Date,LogDateTime) > @Date
				AND ID > @DailyLogsID
			ORDER BY LogDateTime 

			IF( @CheckOut IS NULL )
			BEGIN

				SET @IsToDay = 1
				SET @CheckOutDate = NULL
			END


			
		IF Convert(Date,@Date) = Convert(Date, GETDATE())
			SET	@IsToDay = 1
			
		END

		IF(@IsActive = 0)
			SET @IsToDay = 0

		--IF (  @CheckIN IS NULL OR @CheckOut IS NULL)
		--BEGIN
		--	SELECT 'No Check In No Check out'
		--	Return
		--END
		--ELSE		
		--BEGIN
		SET	@Total	= CONCAT(DATEDIFF(Hour,@CheckInDate, @CheckOutDate) ,':', DATEDIFF(minute,@CheckInDate, @CheckOutDate)%60)
		
		
		--END
		--IF  COALESCE(CONVERT(VARCHAR(255), @DateTimes), 'N/A') = 'N/A'
		--SET	@IsActive	= 0
		

		INSERT INTO #MyLogs 
			(
				EmpId			, DateTimes		, CheckIn		,
				CheckOut		, totalHour		, IsActive		,
				IsToday 
			)
		VALUES
			(
				@EmpID			, @Date			, @CheckInDate	,
				@CheckOutDate	, @Total		, @IsActive		,
				@IsToDay
			)	

		FETCH NEXT FROM Temp INTO @Date
	END 

	CLOSE Temp 
	DEALLOCATE Temp

	SELECT *
		FROM #MyLogs
	ORDER BY DateTimes DESC
	RETURN 

	DROP TABLE #Dates
	DROP TABLE #MyLogs

END


-- SQL_STORED_PROCEDURE API_TTS_GetUserCalendarLogsDetails
CREATE PROCEDURE [dbo].[API_TTS_GetUserCalendarLogsDetails]
	 @CompanyID			INT			,	@UserID				INT				,
	 @StartDate			DATETIME	,	@EndDate			DATETIME		,	
	 @CheckDay			BIT			,	@LanguageID			INT				
AS
BEGIN
	

	DECLARE @EmpID		INT

	SELECT @EmpID = ID
		FROM HrEmpTable
	WHERE UserID = @UserID
	
	IF(ISNULL(@CheckDay,0) = 0)
	BEGIN

		IF( @EndDate IS NULL OR @EndDate	 = '')
		BEGIN

			SELECT  H.ID		, H.CompanyID		, CompanyBranchID				,
					EmpID		, LogStatusID		, LogType						,
					LogDateTime	, ServerLogDateTime	, MapUrl						, 
					Barcode		, DeviceID			, T.DeviceType					,
					Address
				FROM HrTmsDailyLogs H left Join TrioUserDevices T ON T.ID = H.DeviceID
			WHERE LogDateTime >= @StartDate 
				AND  EmpID =  @EmpID
			Order By LogDateTime DESC

			RETURN
		
		END
		ELSE 
		BEGIN 

			SELECT  H.ID		, H.CompanyID		, CompanyBranchID				,
					EmpID		, LogStatusID		, LogType						,
					LogDateTime	, ServerLogDateTime	, MapUrl						,
					Barcode		, DeviceID			, T.DeviceType					,
					Address
				FROM HrTmsDailyLogs H left Join TrioUserDevices T ON T.ID = H.DeviceID
			WHERE LogDateTime >= @StartDate 
				AND LogDateTime <= @EndDate 
				AND  EmpID =  @EmpID
			Order By LogDateTime DESC

			RETURN

		END 

	END
	ELSE
	BEGIN

		SELECT  H.ID		, H.CompanyID		, CompanyBranchID				,
				EmpID		, LogStatusID		, LogType						,
				LogDateTime	, ServerLogDateTime	, MapUrl						,
				Barcode		, DeviceID			, T.DeviceType					,
				Address
			FROM HrTmsDailyLogs H left Join TrioUserDevices T ON T.ID = H.DeviceID
		WHERE Convert(Date,LogDateTime) = Convert(Date,@StartDate )
			AND  EmpID =  @EmpID
		Order By LogDateTime DESC

		RETURN

	END

END


-- SQL_STORED_PROCEDURE API_TTS_GetUserTasks

CREATE PROCEDURE[dbo].[API_TTS_GetUserTasks] 
	@CompanyID			INT				, @UserID				INT				,
	@Status				VARCHAR(250)	, @Project				VARCHAR(250)	,
	@StartFromDate		DATETIME		, @StartToDate			DATETIME		,
	@DueFromDate		DATETIME		, @DueToDate			DATETIME		,
	@LanguageID			INT

AS
BEGIN

----------------### Status ####-------------
	SELECT  ID AS StatusID , DescriptionEn , DescriptionAr INTO #Status
		FROM ProjectTaskStatus
	WHERE ISNULL(@Status	 , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Status	 , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Status	, '') = ''
	BEGIN

		SET @Status				= NULL
	END

-----------------### Project ####-------------
	SELECT  ID AS ProjectID , DescriptionEn , DescriptionAr INTO #Project
		FROM ProjectTasks
	WHERE ISNULL(@Project	 , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Project	 , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Project	, '') = ''
	BEGIN

		SET @Project			= NULL
	END

	SELECT PT.ID TaskID ,PT.ProjectID,
			IIF(@LanguageID = 1 , p.DescriptionEn	, p.DescriptionAr) AS ProjectDescription	,
			IIF(@LanguageID = 1 , PT.DescriptionEn	, PT.DescriptionAr) AS  Description			,
	        PT.TaskStatusID				, PT.TaskPriorityID ,
			PT.EstimatedStart			, PT.EstimatedFinish	, PT.ActualStart , PT.ActualFinish ,
			PT.PercentageOfCompletion	,PT.EstimatedHours		, PT.ActualHours ,
			Convert(Bit,IIF( PT.TaskStatusID = 'Assigned'	, 0	, 1	)) IsActive
		FROM ProjectTasks PT
			INNER JOIN ProjectTable P ON PT.ProjectID = P.ID
	WHERE pt.TaskStatusID <> 'Closed'
	AND AssignedToResourceID = (SELECT ID FROM HrEmpTable WHERE UserID =@UserID)
	AND	(  @Status				IS NULL
	OR		 PT.TaskStatusID		IN (SELECT #Status.StatusID				FROM #Status		))
	AND ( @Project				IS NULL
	OR 		PT.ProjectID			IN (SELECT #Project.ProjectID			FROM #Project		))
	--AND CONVERT(DATE , PT.EstimatedStart)	>=  CONVERT(DATE , @StartFromDate					 )
	--AND CONVERT(DATE , PT.EstimatedStart)	<=	CONVERT(DATE , @StartToDate						 )
	--And	CONVERT(DATE , PT.EstimatedFinish)	>=  CONVERT(DATE , @DueFromDate						)
	--AND CONVERT(DATE , PT.EstimatedFinish)	<=	CONVERT(DATE , @DueToDate						)
	RETURN

END


-- SQL_STORED_PROCEDURE API_TTS_Notification_Create
CREATE PROCEDURE [dbo].[API_TTS_Notification_Create]
	 @CompanyID				INT			, @LanguageID	INT				, @UserID		INT					, 
	 @Subject				VARCHAR(200), @Details		VARCHAR(MAX)	, @AssignedUsers	VARCHAR(200)	
AS
BEGIN

	DECLARE @NotifiationID				INT
	
------ CREATE NOTTIFICATION
	INSERT INTO ManagAnnouncements
	(	CompanyID		, StatusID			, DescriptionEn				,
		DescriptionAr	, AssignedToUsers	, AssignedToBranches		,
		Note			, CreatedUser		, CreatedDate 
	)
	VALUES
	(	@CompanyID		, 'Created'			, @Subject					, 
		@Subject		, @AssignedUsers	, NULL						,
		@Details		, @UserID			, GETDATE() 
	)

	SET @NotifiationID = SCOPE_IDENTITY () 

	EXECUTE ManagAnnouncement_FirstApprove NULL , @NotifiationID , @CompanyID , @UserID , @LanguageID

	EXECUTE ManagAnnouncement_FinalApprove NULL , @NotifiationID , @CompanyID , @UserID , @LanguageID


	SELECT( SELECT	MA.ID AS NotificationID	, StatusID AS Status					,
					IIF(@LanguageID	= 1	, DescriptionEn	, DescriptionAr )	Subject	, 
					MA.Note AS Details		, MA.EnforceConfirmation				,
					MA.GraceDays,MA.WebLink , MA.CreatedDate						,
					CreatedUser				,
					(	SELECT Count(ID) 
							FROM ManagAnnouncementUsers 
						WHERE  Ma.ID = AnnouncementID 
						AND AnnouncementStatusID='Seen'
					) NumberOfSeen  
		FROM ManagAnnouncements MA
	WHERE MA.ID=@NotifiationID
		 FOR JSON Path, WITHOUT_ARRAY_WRAPPER)

END



-- SQL_STORED_PROCEDURE API_TTS_ProjectTask_Complete
CREATE PROCEDURE [dbo].[API_TTS_ProjectTask_Complete]
	 @CompanyID	 INT , @UserID INT , @TaskID  INT  , @LanguageID  INT			

AS
BEGIN

	EXECUTE ProjectTasks_Complete NULL , @TaskID , @CompanyID , @UserID , @LanguageID

	SELECT PT.ID TaskID ,PT.ProjectID,
			IIF(@LanguageID = 1 , p.DescriptionEn	, p.DescriptionAr) AS ProjectDescription	,
			IIF(@LanguageID = 1 , PT.DescriptionEn	, PT.DescriptionAr) AS  Description			,
	        PT.TaskStatusID				, PT.TaskPriorityID ,
			PT.EstimatedStart			, PT.EstimatedFinish	, PT.ActualStart , PT.ActualFinish ,
			PT.PercentageOfCompletion	,PT.EstimatedHours		, PT.ActualHours ,
			Convert(Bit,IIF( PT.TaskStatusID = 'Assigned'	, 0	, 1	)) IsActive
		FROM ProjectTasks PT
			INNER JOIN ProjectTable P ON PT.ProjectID = P.ID
	WHERE PT.ID = @TaskID
	Return

END


-- SQL_STORED_PROCEDURE API_TTS_ProjectTask_Start
CREATE PROCEDURE [dbo].[API_TTS_StartTask]
	 @CompanyID	 INT , @UserID INT , @TaskID  INT  , @LanguageID  INT			

AS
BEGIN

	EXECUTE ProjectTasks_Start NULL , @TaskID , @CompanyID , @UserID , @LanguageID

	SELECT PT.ID TaskID ,PT.ProjectID,
			IIF(@LanguageID = 1 , p.DescriptionEn	, p.DescriptionAr) AS ProjectDescription	,
			IIF(@LanguageID = 1 , PT.DescriptionEn	, PT.DescriptionAr) AS  Description			,
	        PT.TaskStatusID				, PT.TaskPriorityID ,
			PT.EstimatedStart			, PT.EstimatedFinish	, PT.ActualStart , PT.ActualFinish ,
			PT.PercentageOfCompletion	,PT.EstimatedHours		, PT.ActualHours ,
			Convert(Bit,IIF( PT.TaskStatusID = 'Assigned'	, 0	, 1	)) IsActive
		FROM ProjectTasks PT
			INNER JOIN ProjectTable P ON PT.ProjectID = P.ID
	WHERE PT.ID = @TaskID
	Return

END


-- SQL_STORED_PROCEDURE API_TTS_SeenNottification
CREATE PROCEDURE API_TTS_SeenNottification	 
	@CompanyID INT, @LanguageID	INT, @UserID INT , @NotificationID INT
AS
BEGIN
	
	UPDATE ManagAnnouncementUsers 
		SET AnnouncementStatusID	= 'Seen'
		WHERE ID					= @NotificationID
		AND UserID					= @UserID
END



-- SQL_STORED_PROCEDURE API_TTS_TaskChecklist_Update

CREATE PROCEDURE[dbo].[API_TTS_TaskChecklist_Update] 
	@CompanyID				INT			, @UserID				INT				,
	@TaskCheckListID		INT 		, @LanguageID			INT

AS
BEGIN


	UPDATE ProjectTaskCheckLists
		SET Completed		= IIF( Completed = 1 , 0 , 1)			,
			CompletionDate	= IIF( Completed = 1 , NULL , GETdATE())
	WHERE ID = @TaskCheckListID

	SELECT	ID	CheckListID			, ProjectTaskID		, IIF(@LanguageID= 1 ,DescriptionEn, DescriptionAr) AS  Description	,
			CompletionPercentage	, Completed			, CompletionDate														,
			CreatedDate				, Note
		FROM	ProjectTaskCheckLists
	WHERE	ID = @TaskCheckListID
	Return

END


-- SQL_STORED_PROCEDURE API_TTS_TaskTimeSheet_Delete
CREATE PROCEDURE [dbo].[API_TTS_TaskTimeSheet_Delete] 
	 @CompanyID				INT		,	@UserID			INT			,
	 @TaskTimeSheetID		INT		,	@LanguageID		INT
AS
BEGIN

	DELETE FROM ProjectTaskDetails
	WHERE ID = @TaskTimeSheetID

	SELECT 'Done' as Done
	RETURN

END


-- SQL_STORED_PROCEDURE API_TTS_TaskTimeSheet_Edit
CREATE PROCEDURE [dbo].[API_TTS_TaskTimeSheet_Edit]
	 @CompanyID			INT				, @TaskTimeSheetID		INT				, @UserID				INT				, 
	 @FromDate			DATETIME		, @ToDate				DATETIME		, @Note					nvarchar(250)	, 
	 @WorkedHours		DECIMAL(18,6)	, @TaskID				INT				, @LanguageID			INT				
AS
BEGIN

	DECLARE @Count			INT
	DECLARE @ProjectID		INT
	DECLARE @ParentID		INT
	DECLARE	@WorkedMinutes	DECIMAL(18,6)

	SET @WorkedMinutes =  (@WorkedHours * 60 )

	SET @Count = 0

	SELECT @Count =  COUNT(ID)
		FROM ProjectTaskDetails 
	WHERE ID = @TaskTimeSheetID

	IF ISNULL(@Count,0) > 0
	BEGIN

		------ EDIT TIMESHEET --------------

		UPDATE ProjectTaskDetails
		SET
		FromDate		=	@FromDate			  	   ,
		ToDate			=	@ToDate					   ,
		WorkedHours		=	ISNULL(@WorkedHours,0.0)   ,
		WorkedMinutes	=	ISNULL(@WorkedMinutes,0.0) ,
		Note			=	ISNULL(@Note,'')
		WHERE ID = @TaskTimeSheetID

		------ EDIT PROJECTTASKS ------------

		--UPDATE ProjectTasks
		--SET
		--ActualHours		=	ISNULL(@TotalHours,0.0)
		--WHERE ID = @TaskID

		SELECT  ID		TimeSheetID , ProjectTaskID	, ProjectID		, FromDate	,
				ToDate	, WorkedHours	, WorkedMinutes	, Note
			FROM ProjectTaskDetails 
		WHERE ID = @TaskTimeSheetID
		Return
	END

	ELSE
	BEGIN

		--SET @NewUserID = (SELECT ISNULL(MAX(ID),0) + 1 FROM ProjectTasks)

		--INSERT INTO ProjectTasks
		--    (
		--		ID							, CompanyID					, Seq						, ProjectID					,
		--		ProjectBOQID				, TaskTypeID				, DescriptionEn				, DescriptionAr				,
		--		ParentTaskID				, PlanID					, TaskStatusID				, PhaseTypeID				,
		--		AssignedToResourceID		, AssignedToAssetID			, AssignedToSubcontractID	, TaskPriorityID			,
		--		DependentTaskID				, EstimatedStart			, EstimatedFinish			, EstimatedDays				,
		--		EstimatedHours				, MilestoneTask				, Deliverable				, DeliverableNote			,
		--		ActualStart					, ActualFinish				, ActualDays				, ActualHours				,
		--		PercentageOfCompletion		, WorkingHoursJournalID		, DeliverableID				, TaskDescription			,
		--		AcceptResourceConflict		, ConflictNote				, LevelNumber				, ManagerNote				,
		--		ProjectTicketID				, CreatedUser				, CreatedDate				, Note
		--	)
		--VALUES
		--	(
		--		@NewUserID					, @CompanyID				, 0							, 0							,
		--		0							, NULL						, NULL						, NULL						,
		--		0							, 0							, 0							, 0							,
		--		0							, 0							, 0							, NULL						,
		--		0							, NULL						, NULL						, 0							,
		--		0							, 0							, 0							, NULL						,
		--		NULL						, NULL						, 0							, ISNULL(@TotalHours,0.0)	,
		--		0							, 0							, 0							, NULL						,
		--		0							, NULL						, NULL						, NULL						,
		--		0							,							, GETDATE()					, NULL
		--	)

		SELECT @ProjectID	= ProjectID
			FROM ProjectTasks
		WHERE ID = @TaskID

		INSERT INTO ProjectTaskDetails
			(
				CompanyID					, ProjectID					, ProjectTaskID				,
				FromDate					, ToDate					, WorkedHours				, WorkedMinutes			,
				Note						, CreatedUser				, CreatedDate
			)
		VALUES
			(
				@CompanyID					, @ProjectID				, @TaskID					,
				@FromDate					, @ToDate					, @WorkedHours				, @WorkedMinutes		,
				@Note						, @UserID					, GETDATE()
			)

		SET @TaskTimeSheetID = SCOPE_IDENTITY()

		SELECT  ID		TimeSheetID	, ProjectTaskID	, ProjectID		, FromDate	,
			ToDate	, WorkedHours	, WorkedMinutes	, Note
		FROM ProjectTaskDetails 
	WHERE ID = @TaskTimeSheetID
	Return
	END

	

END


-- SQL_STORED_PROCEDURE API_TTS_UpdateUserInfo
CREATE PROCEDURE [dbo].[API_TTS_UpdateUserInfo]
	 @CompanyID INT			, @LanguageID INT			, @UserID	INT, @UserName	VARCHAR(250), @Mobile	VARCHAR(50),
	 @Email NVARCHAR(100)	, @Image	varbinary(MAX)
AS
BEGIN
	DECLARE @AccountID					INT
	DECLARE @BranchID					INT
	DECLARE @DATE						DATETIME
	DECLARE @ErrorMassege				VARCHAR(200)
	
---- ######### FETCH DATA FROM User #########
	SELECT @AccountID = CompanyID 	
		FROM SysUser
	WHERE ID = @UserID

---- ######### UPDATE User Info #########
	IF @LanguageID = 1 
	BEGIN 
		UPDATE SysUser
			SET UserName		= @UserName		,
			    Email			= @Email		,
			    Mobile			= @Mobile		, 
				UserImage		= CONVERT(VARBINARY(MAX), @Image) 
		WHERE ID = @UserID
	END

	IF @LanguageID = 2 
	BEGIN 
		UPDATE SysUser
			SET UserName		= @UserName		,
			    Email			= @Email		,
			    Mobile			= @Mobile		,
				UserImage		= CONVERT(VARBINARY(MAX), @Image) 
		WHERE ID = @UserID
	END

END



-- SQL_STORED_PROCEDURE API_TTS_User_Edit
CREATE PROCEDURE [dbo].[API_TTS_User_Edit] 
	 @CompanyID					INT				, @AdminUserID			INT				, @UserID					INT			, 
	 @UserName					VARCHAR(200)	, @UserCode				VARCHAR(200)	, @Mobile					VARCHAR(50)	,
	 @Email						VARCHAR(50)		, @UserBranchValidation	BIT				, @WorkAtHome				BIT			,
	 @HomeMapUrl				VARCHAR(50)		, @SOSAllowed			BIT				, @AllowOffline				BIT			,
	 @AutoCheckEveryMinutes		INT				, @Password				VARCHAR(50)		, @AdminFlag				BIT			,
	 @TimeZone					VARCHAR(50)		, @LanguageID			INT			
AS
BEGIN

	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT
	DECLARE @EmployeeID					INT
	DECLARE @MapURL						VARCHAR(MAx)

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @AdminUserID			= AU.ID				, 
		   @UserStatusID		= AU.CompanyID		,
		   --@AccountStatusID	= A.StatusID	,
		   @AccountID			= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @AdminUserID


	select @MapURL = MapUrl
		from Sys_CompanyInfo
	where ID= @CompanyID

--- ############### CHECK  Account VALIDATION  #############
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	--IF @AccountStatusID <> 'Active' 
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	--IF CONVERT(DATE,@ExpiryDate) < @DATE
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--END
---- VALIDATION(3): CHECK THE ALLOWED NUMBER OF USERS
	--SET @CountOfUsers = 0 

	--SELECT @CountOfUsers = COUNT(ID)
	--	FROM SysUser 
	--WHERE CompanyID = @AccountID
	--IF ISNULL(@CountOfUsers,0) = @NumberOfUsers
	--BEGIN
	--	IF @LanguageID = 1
	--	BEGIN
	--		SET @ErrorMassege = 'Number of User Is Full, Please Contact The support system'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--	ELSE IF @LanguageID = 2
	--	BEGIN
	--		SET @ErrorMassege = 'عدد المستخدمين قد اكتمل، يرجى الاتصال بفريق الدعم'
	--		RAISERROR(@ErrorMassege , 18 , 2)
	--		RETURN
	--	END
	--END

	SET @UserCount = 0

	SELECT @UserCount =  COUNT(ID)
		FROM SysUser 
	WHERE ID = @UserID

	IF ISNULL(@UserCount,0) > 0
	BEGIN

--- ############ Edit The User Info ############## 
		UPDATE SysUser
			SET UserName				= @UserName					,
				Mobile					= @Mobile					,
				Email					= @Email					
				--FullAdminFlag			= @AdminFlag				
				--TempPassword			= @Password
		WHERE ID = @UserID

		UPDATE HrEmpTable
			SET FullNameEn				= @UserName					,
				FullNameAr				= @UserName					,
				WorkCountryMobile		= @Mobile					,
				WorkCountryEmail		= @Email					,
				UserBranchValidation	= @UserBranchValidation		,
				WorkAtHome				= @WorkAtHome				,
				HomeMapUrl				= @HomeMapUrl				,
				SOSAllowed				= @SOSAllowed				,
				AllowOffline			= @AllowOffline				,
				AutoCheckEveryMinutes	= @AutoCheckEveryMinutes	,
				--CalendarID			= @CalendarID
				TimeZone				= @TimeZone
		WHERE UserID = @UserID

		UPDATE TrioUsers
			SET UserName				= @UserName					,
				Mobile					= @Mobile					,
				Email					= @Email					
				--Password				= @Password
		WHERE ID = @UserID

		SELECT	@UserID		AS UserID		, @UserName		AS UserName							,
				@Mobile		AS Mobile		, @Email		AS Email							,
				@WorkAtHome	AS WorkAtHome	, @HomeMapUrl	AS HomeMapUrl						,
				@SOSAllowed	AS SOSAllowed	, @AllowOffline	AS	AllowOffline					, 
				@TimeZone	AS TimeZone		, @AutoCheckEveryMinutes AS AutoCheckEveryMinutes
		RETURN

	END
	ELSE
	BEGIN

		SET @NewUserID = (SELECT ISNULL(MAX(ID),0) + 1 FROM SysUser)

		INSERT INTO SysUser
            (
				ID					, CompanyID			, UserCode				, UserName				, 
				Active				, UserType			, UserGroupID			, TempPassword			,
				FullInquiriesFlag	, SettingAdminFlag	, FullAdminFlag			, DeveloperFlag			,
				LanguageID			, Email				, Mobile				, Address				, 
				ShowCloseMessage	, DoubleClick		, UserImage				, SelfRegistered		,
				CreatedSource		, LocalIPaddress	, GlobalIPaddress		, MachineName			,
				MobileSN			, StartDate			, EndDate				, StartTime				, 
				EndTime				, MobileAccess		, AllowChangeSetting	, FontSize				,
				GridFontSize		, SecondAuthByEmail	, SentEmailDate			, SentEmailCode			, 
				UserTimeZone		, EmailSignature	, Note					, CreatedDate			,
				CreatedUser
			)
		VALUES
			(	@NewUserID			, @CompanyID		, @UserCode				, @UserName				,
				0					, NULL				, 0						, @Password				, 
				0					, 0					, 0						, 0						, 
				1					, @Email			, @Mobile				, NULL					,
				NULL				, NULL				, 0						, 0						,
				NULL				, NULL				, NULL					, NULL					, 
				NULL				, NULL				, NULL					, NULL					, 
				NULL				, 0					, 0						, 0						,
				0					, 0					, NULL					, NULL					,
				NULL				, NULL				, NULL					, GetDate()				,
				@AdminUserID 	
			)

			SET @NewUserID = SCOPE_IDENTITY ()

		INSERT INTO HrEmpTable
			(
				CompanyID				, Code						, NationalID					,
				EmpStatusID				, FullNameEn				, FullNameAr					, EmpCompanyID				,
				OrgID					, PositionID				, EmpGroupID					, TrioLogisticsTypeID		,
				ProjectID				, CurrencyID				, UserID						, FirstNameEn				,
				SecondNameEn			, ThirdNameEn				, FamilyNameEn					, FirstNameAr				,
				SecondNameAr			, ThirdNameAr				, FamilyNameAr					, PayrollSuspended			,
				UnderLayoffProcessing	, CalendarID				, AutoFillTimeSheet				, TimesheetManagerID		,
				TMSCode					, AllowWebCheckin			, RankID						, GradeID					,
				GradeUpdated			, ContractNo				, ContractDate					, ContractTypeID			,
				ContractDurationID		, ContractDuration			, ContractStartDate				, ContractEndDate			,
				ContractValidUntil		, StartWorkDateExpected		, StartWorkDate					, ProbationDurationID		,
				PermanentDate			, BasicSalary				, TotalPackage					, WorkingHours				,
				HourlyRate				, CostPerHour				, BussTripGroupID				, LeaveTypeID				,
				OverTimeTypeID			, LayoffTypeID				, VacationGroupID				, InsuranceClassID			,
				InsurancePercentage		, TicketsNumber				, TicketRouteDestinationID		, TicketClassID				,
				TicketsEveryYears		, TicketsAllowEncash		, TicketsFixedPaidAmount		, TicketsPaidPercentage		,
				EOSDaysDuration			, EOSAmountDuration			, EOSLastDateCalculation		, EOSExcludedDuration		,
				EOSPaid					, EOSLastPaidDate			, LastUpdate					, LastCalculatedSalary		,
				LayoffDate				, NationalityID				, DateOfBirth					, CountryOfBirth			,
				ReligionID				, GenderID					, BloodTypeID					, MaritalStatusID			,
				SponsorID				, HomeCountryID				, HomeCountryAddress			, HomeCountryPhone			,
				HomeCountryMobile		, HomeCountryEmail			, WorkCountryID					, WorkCityID				,
				WorkCountryAddress		, WorkCountryPhone			, WorkCountryMobile				, WorkCountryEmail			,
				SocialSecurityNumber	, SocialSecurityJoinDate	, SocialSecurityCanceledDate	, SocialSecurityNote		,
				EntryNo					, EntryDate					, EntryPortPassID				, ExitDate					,
				SalaryPaymentMethodID	, SalaryTransferFeesAmount	, IqamaProfessionID				, TicketsBalanceNumber		,
				TicketsBalanceAmount	, LayoffID					, FinalClearanceID				, NonSmoker					,
				ApplicantID				, InterviewID				, Image							, AutoCheckEveryMinutes		,
				SOSAllowed				, AllowOffline				, UserBranchValidation			, WorkAtHome				,
				HomeMapUrl				, EnforceBracode			, TimeZone						, CreatedUser				,
				CreatedDate				, PostedUser				, PostedDate					, Note
			)
		VALUES
			(
				@CompanyID				, '****'					, Null							,
				'In Active'				, @UserName					, @UserName						, 0							,
				0						, 0							, 0								, 0							,
				0						, NULL						, @NewUserID					, NULL						,
				NULL					, NULL						, NULL							, NULL						,
				NULL					, NULL						, NULL							, 0							,
				0						, 0							, 0 							, 0							,
				NULL					, 0							, 0								, 0							,
				0						, NULL						, NULL							, 0							,
				0						, 0							, NULL							, NULL						,
				NULL					, NULL						, NULL							, 0							,
				NULL					, 0							, 0								, 0							,
				0						, 0							, 0								, 0							,
				0						, 0							, 0								, 0							,
				0						, 0							, 0								, 0							,
				0						, 0							, 0								, 0							,
				0						, 0							, NULL							, 0							,
				0						, NULL						, NULL							, NULL						,
				NULL					, NULL						, NULL							, NULL						,
				0						, 0							, 0								, 0							,
				0						, NULL						, NULL							, NULL						,
				NULL					, NULL						, NULL							, 0							,
				NULL					, NULL						, NULL							, NULL						,
				NULL					, NULL						, NULL							, NULL						,
				NULL					, NULL						, 0								, NULL						,
				0						, 0							, 0								, 0							,
				0						, 0							, 0								, 0							,
				0						, 0							, 0								, @AutoCheckEveryMinutes	,
				@SOSAllowed				, @AllowOffline				, @UserBranchValidation			, @WorkAtHome				,
				@HomeMapUrl				, 0							, @TimeZone						, @AdminUserID				,
				GetDate()				, 0							, NULL							, NULL
			)

		SET @EmployeeID = SCOPE_IDENTITY ()

		EXECUTE HrEmpTable_Create null,@EmployeeID,@CompanyID,@AdminUserID,@LanguageID

		INSERT INTO TrioUsers
            (	ID					, CompanyID			, TrioActive			, UserCode			,
				UserName			, Password			, EncryptedPassword		, PasswordHint		,
				ActiveDirUser		, Email				, Mobile				, Address			,
				SentEmailDate		, SentEmailCode
			)
		VALUES
			(	@NewUserID			, @CompanyID		, 0						, NULL				,
				@UserName			, @Password			, NULL					, NULL				,
				NULL				, @Email			, @Mobile				, NULL				,
				NULL				, NULL
			)

		
		SELECT	@NewUserID		AS UserID		, @CompanyID	AS CompanyID		, 
				@UserName		AS UserNname	,'Active'		AS StatusID			,
				@Email			AS Email		, @Mobile		AS Mobile			,
				@WorkAtHome		AS WorkAtHome 	, @HomeMapUrl	AS HomeMapUrl		, 
				@SOSAllowed		AS SOSAllowed	, @AllowOffline	AS 	AllowOffline	,
				@AutoCheckEveryMinutes	AS AutoCheckEveryMinutes	,
				@UserBranchValidation	AS UserBranchValidation , 
				ISNULL(@MapURL,'{"latitude":31.99886776123016,"longitude":35.881085145823164,"zoom":19}') MapUrl
				
		RETURN

	END

END



-- SQL_STORED_PROCEDURE API_TTS_UserAttendance_Check
CREATE PROCEDURE [dbo].[API_TTS_UserAttendance_Check]
	 @CompanyID				INT				, @UserID			INT				, @UserTime				DATETIME		,
	 @Barcode				VARCHAR(255)	, @DeviceType		VARCHAR(250)	, @AppUserSecurityCode	VARCHAR(250)	,
	 @MapUrl				VARCHAR(MAX)	, @Address			VARCHAR(250)	, @LanguageID			INT	
AS
BEGIN
	DECLARE @AccountID				INT					DECLARE @BranchID					INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage			VARCHAR(MAX)		DECLARE @ReturnValue				VARCHAR(MAX)			
	DECLARE @AccountMapUrl			varchar(MAX)		DECLARE @DistanceVariance			DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus				VARCHAR(200)		DECLARE @AccountStatus				VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime				DATETIME			DECLARE @UserBranchValidation		BIT						DECLARE @CalendarID					INT											
	DECLARE @IssuedNote				varchar(MAX)		DECLARE @OverTimeMinutes			DECIMAL(18,2)			DECLARE @IssuedNote1				varchar(MAX)		
	DECLARE @IssuedNote2			varchar(MAX)		DECLARE @LeaveMinutes				DECIMAL(18,2)			DECLARE @IssuedNote3				varchar(MAX)
	DECLARE @IssuedNoteAr			varchar(MAX)		DECLARE @IssuedNote1Ar				varchar(MAX)
	DECLARE @IssuedNote2Ar			varchar(MAX)		DECLARE @IssuedNote3Ar				varchar(MAX)
	DECLARE @LateMinutes			DECIMAL(18,2)		DECLARE @EarlyMinutes				DECIMAL(18,2)
	DECLARE @IssuedFlag				BIT					DECLARE @UserHomeMapUrl				VARCHAR(MAX)			DECLARE @WorkAtHome					BIT
	DECLARE @UserHomeLatitude		DECIMAL(18,6)		DECLARE @UserHomeLongitude			DECIMAL(18,6)			DECLARE @UserHomezoom				DECIMAL(18,6)
	DECLARE @AtHome					BIT					DECLARE @UserBranchMapUrl			varchar(MAX)			DECLARE @BranchMapUrl				VARCHAR(MAX)
	DECLARE @UserBranchLatitude		DECIMAL(18,6)		DECLARE @UserBranchLongitude		DECIMAL(18,6)			DECLARE @UserBranchzoom				DECIMAL(18,6)
	DECLARE @BranchLatitude			DECIMAL(18,6)		DECLARE @BranchLongitude			DECIMAL(18,6)			DECLARE @NotUserBranchDescriptionEn	VARCHAR(200)
	DECLARE @Branchzoom				DECIMAL(18,6)		DECLARE @AccountLatitude			DECIMAL(18,6)			DECLARE @AccountLongitude			DECIMAL(18,6)
	DECLARE @Accountzoom			DECIMAL(18,6)		DECLARE @AllowedDistanceVariance	DECIMAL(18,6)			DECLARE @CountUserBranch			INT
	DECLARE @UserBranchID			INT					DECLARE @CountNotUserBranch			INT						DECLARE @NotUserBranchID			INT
	DECLARE @ErrorMassege			VARCHAR(200)		DECLARE @ReturnedErrorMassege		VARCHAR(200)			DECLARE @NotUserBranchDescriptionAr	VARCHAR(200)
	DECLARE @DateName				VARCHAR(200)		DECLARE @LastVisit					INT						DECLARE @LastVisitCheckOutTime		DATETIME
	DECLARE @CalendarTransTypeID	INT					DECLARE @FromDate					DATETIME				DECLARE @ToDate						DATETIME
	DECLARE @StartTime				DATETIME			DECLARE @EndTime					DATETIME				DECLARE @CalendarTransID			INT
	DECLARE @Friday					BIT					DECLARE @Saturday					BIT						DECLARE @Sunday						BIT
	DECLARE @Monday					BIT					DECLARE @Tuesday					BIT						DECLARE @Wednesday					BIT
	DECLARE @Thursday				BIT					DECLARE @BreakFlag					BIT	
	DECLARE @UserStartTime			DATETIME			DECLARE @UserEndTime				DATETIME
	DECLARE @CountUserDevice		INT					DECLARE @UserDeviceID				INT						DECLARE @CountOnHoldUserDevice		INT
	DECLARE @EnforceBracode			BIT					DECLARE @UserBranchBarcode			varchar(255)			DECLARE @AccountBranchBarcode		varchar(255)
	DECLARE @CountBarcodeDigit		INT					DECLARE @FinalBarcode				varchar(255)
	DECLARE @EmpID					int					DECLARE @DeviceID					INT						DECLARE @HrTmsDailyLogsID			INT	
	DECLARE @status					varchar(50)			DECLARE @LogDateTime				DATETIME
	DECLARE @SOSAllowed				BIT					DECLARE @AllowOffline				BIT						DECLARE @UserBranchValidationHR		BIT			
	DECLARE @WorkAtHomeHR			BIT					DECLARE @HomeMapUrl					VARCHAR(200)			DECLARE @EnforceBracodeHR			BIT
	DECLARE @TimeZone				VARCHAR(200)		DECLARE @AutoCheckEveryMinutes		INT						DECLARE @LogType					VARCHAR(100)
	
	SET @DATE		 = (SELECT GETDATE())
	SET @DateName	 = (SELECT DATENAME(W,(SELECT GETDATE())) )

	SELECT @EmpID=ID
	FROM HrEmpTable
	WHERE UserID=@UserID

	SELECT @DeviceID = ID , @status = StatusID
		FROM TrioUserDevices
	WHERE UserID					= @UserID	
			AND DeviceType			= @DeviceType
			AND AppUserSecurityCode = @AppUserSecurityCode

	SELECT	@SOSAllowed				= ISNULL(TG.SOSAllowed				, '') , @AllowOffline			= ISNULL(TG.AllowOffline			, '')	,
			@UserBranchValidationHR = ISNULL(HR.UserBranchValidation	, '') , @WorkAtHomeHR			= ISNULL(HR.WorkAtHome				, '')	,
			@HomeMapUrl				= ISNULL(hr.HomeMapUrl				, '') , @EnforceBracodeHR		= ISNULL(TG.EnforceBracode			, '')	,
			@TimeZone				= ISNULL(TG.TimeZone				, '') , @AutoCheckEveryMinutes	= ISNULL(TG.AutoCheckEveryMinutes  , '')
		FROM HrEmpTable HR
		left join TriotracerGroups TG on TG.ID = HR.TriotracerGroupID 
	WHERE UserID	= @UserID

	SELECT  Top(1) @LogType = LogType
		FROM HrTmsDailyLogs
	WHERE EmpID	=	@EmpID
	ORDER BY ID DESC

	IF(	@LogType = 'CheckOut')
	BEGIN
	-------######## Check In   #######----------
	---- ######### FETCH DATA FROM User #########
		SELECT  @UserStatus					= U.Active									,
				@AccountID					= H.EmpCompanyID							,
				@CalendarID					= H.CalendarID								,
				@UserBranchValidation		= ISNULL(H.UserBranchValidation		, 0)	,
				@AllowedDistanceVariance	= ISNULL(P.AllowedDistanceVariance	, 0)	,
				@UserHomeMapUrl				= H.HomeMapUrl								,
				@WorkAtHome					= ISNULL(H.WorkAtHome				, 0 )	,
				@EnforceBracode				= ISNULL(P.EnforceBracode			, 0 )	
			FROM   HrEmpTable H
				LEFT JOIN TrioTracerParameter P ON P.CompanyID = @CompanyID
				LEFT JOIN SysUser U ON U.ID = H.UserID
		WHERE H.UserID = @UserID

	------######## BRACODE SUBSTRING: DELETE THE LAST CHARACTER ONLY ######## ?? ???????? ??????
		IF ISNULL(@Barcode , '' ) <> ''
		BEGIN
			SET @CountBarcodeDigit	= (SELECT LEN (@Barcode))

			IF @CountBarcodeDigit > 1
			BEGIN
				SET @FinalBarcode		= (SELECT SUBSTRING(@Barcode, 1	, (@CountBarcodeDigit - 1))) 
				--SET @Barcode = @FinalBarcode
			END
		END

	----- (2) IF The Device is blocked 
		SET @CountOnHoldUserDevice = 0 

		SELECT @UserDeviceID = ID 
			FROM TrioUserDevices
		WHERE AppUserSecurityCode		= @AppUserSecurityCode
		--AND TrioUserDevices.ApplicationName	= 'TrioTracer'
		AND ApplicationName ='TrioTracer'
		AND UserID			= @UserID

		IF ISNULL(@UserDeviceID,0) > 0 
		BEGIN
			SELECT @CountOnHoldUserDevice = COUNT(ID)
				FROM TrioUserDevices
			WHERE ID		= @UserDeviceID
			AND StatusID	IN ( 'OnHold' , 'Blocked' , 'Deleted' )

			IF ISNULL(@CountOnHoldUserDevice,0) > 0
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage	= '10: ' + 'Sorry! This Device is not Confirmed , Please contact Administration Team' 
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage	= '10: ' + '?????! ??? ?????? ??? ???? ? ???? ??????? ?? ???? ???????' 
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END

		IF @status <> 'Confirmed'
		BEGIN
			SET @ErrorMessage	= 'Please Wait for Your Account Manager to Confirm your device, Thanks'
				
			IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage = '???? ?????? ???? ????? ?????? ????? ? ?????'
				END
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		--ELSE IF ISNULL(@UserDeviceID,0) = 0   --- Code 20 : that mean at front end will call api : CheckDeviceValidaty
		--BEGIN
		--	--INSERT INTO AccountUserDevices
		--	--	( CompanyID		, UserID		, StatusID	, DeviceType	, DeviceMacAddress , DeviceID)
		--	--VALUES
		--	--	( @CompanyID	, @UserID		, 'OnHold'	, @DeviceType	, @AppUserSecurityCode , @DeviceID)
			 
		--	IF @LanguageID = 1
		--	BEGIN
		--		SET @ErrorMessage	= '20: ' + 'Please Wait the Administartion Team to Confirm your device, Thanks' 
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--	ELSE IF @LanguageID = 2
		--	BEGIN
		--		SET @ErrorMessage	= '20: ' +'???? ??????? ?? ??????? ??????? ?????' 
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--END
	--- ######### CHECK IF USER VALIDATION  ##########
		------VALIDATION(1): CHECK IF USER ACTIVE ------ 
		--IF @UserStatus <> 'Active' 
		--BEGIN
		--	IF @LanguageID = 1
		--	BEGIN
		--		SET @ErrorMessage = '40: ' +'Your User is Not Active, Please contact Your  Manager'
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--	ELSE IF @LanguageID = 2
		--	BEGIN
		--		SET @ErrorMessage = '40: ' +'???????? ????? ?? ??? ????? ?????? ??????? ?? ???????'
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--END

		------ VALIDATION(2): CHECK IF ACCOUNT ACTIVE ------ 
		--IF @AccountStatus <> 'Active' 
		--BEGIN
		--	IF @LanguageID = 1
		--	BEGIN
		--		SET @ErrorMessage = '50: ' +'Your Manager Account is Not Active, Please contact The Administration Team'
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--	ELSE IF @LanguageID = 2
		--	BEGIN
		--		SET @ErrorMessage = '50: ' +'?????? ??????? ??????? ???????? ??? ???? ? ???? ??????? ????? ???????'
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--END
		-------- VALIDATION(3):  CHECK IF ACCOUNT Expired ------
		--IF CONVERT(DATE,@ExpiryDate) < CONVERT(DATE,@DATE)
		--BEGIN
		--	IF @LanguageID = 1
		--	BEGIN
		--		SET @ErrorMessage =  '60: ' +'Your Manager Account is Expired, Please contact The Administration Team'
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--	ELSE IF @LanguageID = 2
		--	BEGIN
		--		SET @ErrorMessage =  '60: ' +'?????? ??????? ??????? ????????  ????? ???????? ? ???? ??????? ????? ???????'
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--END

		------ VALIDATION(4): CHECK IF BRANCH USER VALIDATION ------
		IF ISNULL(@UserBranchValidation , 0 ) = 1
		BEGIN
			SET @CountUserBranch = 0 
			
			SELECT @CountUserBranch = COUNT(ID)
				FROM Sys_UserCompanyBranches
			WHERE UserID = @UserID

			IF ISNULL(@CountUserBranch,0) = 0 
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage = '80: ' +'You Can not Check-In, While your user is not assigned to any Branch, Please contact your Manager'
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage = '80: ' +'?? ????? ????? ??????  ????? ???????? ????? ?? ??? ???? ??? ?? ??? ? ???? ??????? ?? ??????? '
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END
		------ VALIDATION(5): CHECK IF ENFORCE BARCODE IS ONE WHILE BARCODE IS NULL------
		IF ISNULL(@EnforceBracode , 0 ) = 1 AND ISNULL(@Barcode, '') = '' 
		BEGIN

			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage =  '90: ' +'You should Sign In Again '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =  '90: ' +'???? ????? ?????? ??? ???? '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
		------ VALIDATION(6): CHECK IF ENFORCE BARCODE IS ON WHILE BARCODE IS NULL------
		IF ISNULL(@EnforceBracode , 0 ) = 1
		BEGIN
			SELECT @AccountBranchBarcode = Barcode 
				FROM Sys_CompanyBranches 
			WHERE CompanyID = @CompanyID

			IF ISNULL(@AccountBranchBarcode, '') = '' 
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage =  'Please contact your Manager to define your branch Barcode beacause you must check-in by Barcode'
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage = ' ???? ??????? ?? ??????? ?????? ???????? ?????? ?????? ?? ? ???? ??? ?????? ?? ???? ???????? ??? '
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END
		----- ######### USER CALENDAR #########
		IF ISNULL(@CalendarID , 0 )  > 0 
		--BEGIN
			--DECLARE AccountUserCalendarTrans CURSOR FOR
				--SELECT  CT.ID , CalendarTransTypeID , StartTime , EndTime  , FromDate, ToDate , Friday , Saturday , Sunday , Monday , Tuesday , Wednesday , Thursday , BreakFlag
				--	FROM AccountUserCalendarTrans CT
				--	LEFT JOIN AccountUserCalendars C ON C.ID = CT.CalendarID
				--	LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
				--WHERE	C.AccountID	= @AccountID
				--	AND C.ID		= @CalendarID
				--	AND (FromDate	IS NOT NULL OR ToDate IS NOT NULL) 
				--	AND CONVERT(DATE, @DATE) BETWEEN CONVERT(DATE,FromDate ) AND  CONVERT(DATE,ToDate)
				--	AND ISNULL(CTT.BreakFlag , 0 ) = 0 
			
			--OPEN AccountUserCalendarTrans
				
			--FETCH NEXT FROM AccountUserCalendarTrans INTO	@CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime		, @FromDate		, @ToDate	 , 
			--												@Friday				, @Saturday					, @Sunday		, @Monday		, @Tuesday		, @Wednesday , 
			--												@Thursday			, @BreakFlag
			--WHILE @@FETCH_STATUS = 0
			--BEGIN
			--	 IF ISNULL(@Friday,0) = 0 AND @DateName = 'Friday'
			--	 BEGIN 
			--		SET @UserEndTime = @EndTime
			--	 END
			--	 IF ISNULL(@Saturday,0) = 0 AND @DateName = 'Saturday'
			--	 BEGIN 
			--		SET @UserEndTime = @EndTime
			--	 END
			--	 IF ISNULL(@Sunday,0) = 0 AND @DateName = 'Sunday'
			--	 BEGIN 
			--		SET @UserEndTime = @EndTime
			--	 END
			--	 IF ISNULL(@Monday,0) = 0 AND @DateName = 'Monday'
			--	 BEGIN 
			--		SET @UserEndTime = @EndTime
			--	 END
			--	 IF ISNULL(@Tuesday,0) = 0 AND @DateName = 'Tuesday'
			--	 BEGIN 
			--		SET @UserEndTime = @EndTime
			--	 END
			--	 IF ISNULL(@Wednesday,0) = 0 AND @DateName = 'Wednesday'
			--	 BEGIN 
			--		SET @UserEndTime = @EndTime
			--	 END
			--	 IF ISNULL(@Thursday,0) = 0 AND @DateName = 'Thursday'
			--	 BEGIN 
			--		SET @UserEndTime = @EndTime
			--	 END
				 	
			--FETCH NEXT FROM AccountUserCalendarTrans INTO	 @CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime	, @FromDate		, @ToDate	 , 
			--												 @Friday			, @Saturday					, @Sunday		, @Monday	, @Tuesday		, @Wednesday , 
			--												 @Thursday			, @BreakFlag 
			--END
			--CLOSE AccountUserCalendarTrans
			--DEALLOCATE AccountUserCalendarTrans
		--END
		--ELSE 
		--BEGIN
		--	SET @ErrorMessage = 'You Are Not Assigned to Any Calendar which is valid for today , Please contact Your Account Manager'
		--	RAISERROR(@ErrorMessage , 18 , 2)
		--	RETURN
		--END
		
	---- IF THERE IS NO DATE DEFINED AT TYPE (Example: Work ) 
		--IF @UserEndTime IS NULL AND @CalendarID IS NOT NULL
		--BEGIN 
		--	SET @UserEndTime = (SELECT EndTime
		--							FROM AccountUserCalendarTrans CT
		--							LEFT JOIN AccountUserCalendars C ON C.ID = CT.CalendarID
		--							LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
		--						WHERE	C.AccountID	= @AccountID
		--							AND C.ID		= @CalendarID
		--							AND (FromDate	IS NULL AND ToDate IS NULL) 
		--							AND ISNULL(CTT.BreakFlag , 0 ) = 0 )
		--END


	---- ######### USER LOCATION VALIDATION  #########
	---1) CHECK BRANCH THAT ASSIGNED To USER
		SET @CountUserBranch		= 0 

		SELECT @CountUserBranch		= COUNT(ID) 
			FROM Sys_UserCompanyBranches
		WHERE UserID = @UserID

		IF ISNULL(@CountUserBranch , 0)  > 0 
		BEGIN
			DECLARE AccountBranchUsers CURSOR FOR
				SELECT  B.ID ,  MapUrl 
					FROM Sys_CompanyBranches B
					LEFT JOIN Sys_UserCompanyBranches BU ON  BU.CompanyBranchID = B.ID
				WHERE B.CompanyID = @CompanyID
				AND BU.UserID	  = @UserID
			
			OPEN AccountBranchUsers
				
			FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID , @UserBranchMapUrl
				
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @UserBranchLatitude = ( SELECT SUBSTRING(@UserBranchMapUrl, 
								CHARINDEX('"latitude":', @UserBranchMapUrl) + LEN('"latitude":'), 
								CHARINDEX(',"longitude":', @UserBranchMapUrl) 
								- CHARINDEX('"latitude":', @UserBranchMapUrl) - LEN('"latitude":')))

				SET @UserBranchLongitude = (SELECT SUBSTRING(@UserBranchMapUrl, 
								CHARINDEX('"longitude":', @UserBranchMapUrl) + LEN('"longitude":'), 
								CHARINDEX(',"zoom":', @UserBranchMapUrl) 
								- CHARINDEX('"longitude":', @UserBranchMapUrl) - LEN('"longitude":')) )

				SET @UserBranchzoom = (SELECT SUBSTRING(@UserBranchMapUrl, 
								CHARINDEX('"zoom":', @UserBranchMapUrl) + LEN('"zoom":'), 
								CHARINDEX('}', @UserBranchMapUrl) 
								- CHARINDEX('"zoom":',@UserBranchMapUrl) - LEN('"zoom":')))
				
				SET @DistanceVariance = 0
				--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserBranchLatitude, @Latitude, @UserBranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID = @UserBranchID
				END
			
			FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID, @UserBranchMapUrl 
			 
			END
			CLOSE AccountBranchUsers
			DEALLOCATE AccountBranchUsers
		END

		---2) CHECK USER HOME MAP URL 
		IF @WorkAtHome = 1 
		BEGIN
			IF ISNULL(@UserHomeMapUrl , '' ) <> ''
			BEGIN
				SET @UserHomeLatitude = ( SELECT SUBSTRING(@UserHomeMapUrl, 
										CHARINDEX('"latitude":', @UserHomeMapUrl) + LEN('"latitude":'), 
										CHARINDEX(',"longitude":', @UserHomeMapUrl) 
										- CHARINDEX('"latitude":', @UserHomeMapUrl) - LEN('"latitude":')))

				SET @UserHomeLongitude = (SELECT SUBSTRING(@UserHomeMapUrl, 
										CHARINDEX('"longitude":', @UserHomeMapUrl) + LEN('"longitude":'), 
										CHARINDEX(',"zoom":', @UserHomeMapUrl) 
										- CHARINDEX('"longitude":', @UserHomeMapUrl) - LEN('"longitude":')) )

				SET @UserHomezoom		= (SELECT SUBSTRING(@UserHomeMapUrl, 
										CHARINDEX('"zoom":', @UserHomeMapUrl) + LEN('"zoom":'), 
										CHARINDEX('}', @UserHomeMapUrl) 
										- CHARINDEX('"zoom":',@UserHomeMapUrl) - LEN('"zoom":')))

				SET @DistanceVariance = 0
				--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserHomeLatitude, @Latitude, @UserHomeLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID = 0
					SET @AtHome = 1 
				END
			END
		END
		---3) CHECK BRANCH THAT NOT ASSIGNED To USER
		SET @CountNotUserBranch		= 0 

		SELECT  @CountNotUserBranch		= COUNT(B.ID) 
			FROM Sys_CompanyBranches B
			LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
		WHERE B.CompanyID = @AccountID
		AND BU.ID IS NULL

		IF ISNULL(@CountNotUserBranch , 0)  > 0 
		BEGIN
			DECLARE AccountBranches CURSOR FOR
				SELECT  B.ID ,  MapUrl , B.DescriptionEn , B.DescriptionAr
					FROM Sys_CompanyBranches B
					LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
				WHERE B.CompanyID = @AccountID
				AND BU.ID IS NULL
			
			OPEN AccountBranches
				
			FETCH NEXT FROM AccountBranches INTO @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
				
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF ISNULL(@BranchMapUrl , '' ) <> '' 
				BEGIN
					SET @BranchLatitude = ( SELECT SUBSTRING(@BranchMapUrl, 
										CHARINDEX('"latitude":', @BranchMapUrl) + LEN('"latitude":'), 
										CHARINDEX(',"longitude":', @BranchMapUrl) 
										- CHARINDEX('"latitude":', @BranchMapUrl) - LEN('"latitude":')))

					SET @BranchLongitude = (SELECT SUBSTRING(@BranchMapUrl, 
										CHARINDEX('"longitude":', @BranchMapUrl) + LEN('"longitude":'), 
										CHARINDEX(',"zoom":', @BranchMapUrl) 
										- CHARINDEX('"longitude":', @BranchMapUrl) - LEN('"longitude":')) )

					SET @Branchzoom		= (SELECT SUBSTRING(@BranchMapUrl, 
										CHARINDEX('"zoom":', @BranchMapUrl) + LEN('"zoom":'), 
										CHARINDEX('}', @BranchMapUrl) 
										- CHARINDEX('"zoom":',@BranchMapUrl) - LEN('"zoom":')))
					
					SET @DistanceVariance = 0
					--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@BranchLatitude, @Latitude, @BranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

					IF @DistanceVariance < @AllowedDistanceVariance 
					BEGIN
						SET @BranchID	 = @NotUserBranchID
						
						SET @IssuedNote1	 = 'User Signed In From Branch '+ @NotUserBranchDescriptionEn +' that Not Assigned to him'
						SET @IssuedNote1Ar	 = '?? ????? ???? ???????? ?? ??? '+ @NotUserBranchDescriptionAr +'??? ?????? ?? '
					END
				END
			FETCH NEXT FROM AccountBranches INTO @NotUserBranchID, @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
			 
			END
			CLOSE AccountBranches
			DEALLOCATE AccountBranches
		END

		---4) CHECK BRANCH VALIDATION CONTROL FOR USER
		IF	ISNULL(@BranchID					, 0		)	= 0 
			AND ISNULL(@AtHome					, 0		)	= 0
			AND ISNULL(@UserBranchValidation	, 0		)	= 1
		BEGIN 
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMassege	= '?? ????? ????? ?????? ???? ???? ?????? ?????? ??'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN		
			END
			ELSE IF @LanguageID = 1
			BEGIN
				SET @ErrorMassege	= 'You Can not Check-In outside Of Your Branches'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN	
			END
		END

		---5) If There is no control at Branch Validation 
		IF	ISNULL(@BranchID					, 0		)	= 0 
			AND ISNULL(@AtHome					, 0		)	= 0
		BEGIN
			SET @IssuedNote3Ar = '?? ????? ?????? ?? ???? ???? ??????'	
			SET @IssuedNote3 = 'Checked-In Outside of Your Company Branch Locations'
			
		END

		----6) CHECK IF Enforce Barcode Is On for User's Account
		IF ISNULL(@EnforceBracode , 0 ) = 1 AND ( ISNULL(@Barcode,'') <> '' OR @Barcode = 'null') AND ISNULL(@BranchID, 0)> 0
		BEGIN
			SELECT @UserBranchBarcode = Barcode 
				FROM Sys_CompanyBranches 
			WHERE ID = @BranchID

			IF ISNULL(@Barcode,0) <> ISNULL(@UserBranchBarcode,0) 
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage = 'The Barcode is wrong'
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage = '??? ???????? ?????? ???? '
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END

	---- ######### CHECK ISSUES #########
	---(1) IF USER CHECKED IN BEFORE START TIME 
		IF CONVERT(TIME,@UserTime) > CONVERT(TIME,@StartTime)
		BEGIN
			SET @LateMinutes = DATEDIFF(MINUTE,@UserTime , @StartTime)

			--SET @IssuedNote2 = 'Late Minutes =' + CONVERT(VARCHAR(200),@LateMinutes) + ' Minutes  '
		END
	---(2) IF USER CHECKED IN AFTER START TIME 
		IF CONVERT(TIME,@UserTime) < CONVERT(TIME,@StartTime)
		BEGIN
		SET @EarlyMinutes = DATEDIFF(HOUR,@UserTime , @StartTime)

		--	--SET @IssuedNote2 = 'Early Minutes =' + CONVERT(VARCHAR(200),@EarlyMinutes) + ' Minutes  '
		END

	---- ######### INSERT AT User Logs #########
		SET @TransTime = DATEDIFF (Minute , @DATE , @UserTime)
		
		IF ISNULL(@IssuedNote1 , '' ) <> ''
		BEGIN 
			SET @IssuedNote	  = '- ' + @IssuedNote1
			SET @IssuedNoteAr = '- ' + @IssuedNote1Ar
			SET @IssuedFlag = 1
		END
		IF ISNULL(@IssuedNote2 , '' ) <> ''
		BEGIN 
			SET @IssuedNote		= ISNULL(@IssuedNote , '')	 + '- '+ @IssuedNote2 
			SET @IssuedNoteAr	= ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote2Ar 
			SET @IssuedFlag = 1
		END
		IF ISNULL(@IssuedNote3 , '' ) <> ''
		BEGIN 
			SET @IssuedNote	  = ISNULL(@IssuedNote , '') + '- '+ @IssuedNote3
			SET @IssuedNoteAr = ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote3Ar
			SET @IssuedFlag = 1
		END

		INSERT INTO HrTmsDailyLogs
			(	CompanyID			, EmpID					, LogType			, LogDateTime		,
				DeviceID			, ServerLogDateTime		, MapUrl			, ValidateCheck		,
				ValidateNote		, ValidateNoteAr		, Barcode			, LogStatusID		,
				Address
			)
		VALUES 
			(	@CompanyID			, @EmpID				, 'CheckIn'			, ISNULL(@UserTime,GETDATE())		, 
				@DeviceID			, @DATE					, @MapUrl			, @IssuedFlag						, 
				@IssuedNote			, @IssuedNoteAr			, @Barcode			, 'Approved'							,
				@Address
			)

		 SET @HrTmsDailyLogsID = SCOPE_IDENTITY() 
		 
		 --IF @LogDateTime = ''
		 --BEGIN

			SELECT @LogDateTime = LogDateTime 
				FROM HrTmsDailyLogs 
			WHERE ID = @HrTmsDailyLogsID

		 --END

		SELECT	TOP (1) ID								, CompanyID						, CompanyBranchID				, EmpID						,
						LogStatusID						, LogType						, @LogDateTime as LogDateTime	, ServerLogDateTime			,
						MapUrl							, Barcode						, DeviceID						, TMSEmpCode				,
						ImportID						, TmsEmployeeID					, Address						, @AutoCheckEveryMinutes AS AutoCheckEveryMinutes	,
						@SOSAllowed AS SOSAllowed		, @AllowOffline	AS AllowOffline	, @UserBranchValidationHR AS UserBranchValidation  		, 
						@WorkAtHomeHR AS WorkAtHome 	, @HomeMapUrl	AS HomeMapUrl	, @EnforceBracode AS EnforceBracodeHR	, @TimeZone AS	TimeZone					,
						Convert(Bit, IIF(LogType = 'CheckIn' ,	1	,	0	)) IsActive 
				FROM  HrTmsDailyLogs 
		WHERE ID = @HrTmsDailyLogsID

		RETURN

	END
	ELSE
	BEGIN
		-------######## Check Out   ####----------
		---- ######### FETCH DATA FROM User #########
		SELECT  @UserStatus					= AU.Active										, 
				@AccountID					= A.ID												,
				--@CalendarID					= AU.CalendarID										,
				--@UserBranchValidation		= ISNULL(AU.UserBranchValidation		, 0		)	,
				@AllowedDistanceVariance	= ISNULL(A.AllowedDistanceVariance		, 0		)	, 
				--@UserHomeMapUrl				= AU.HomeMapUrl										,
				--@WorkAtHome					= ISNULL(AU.WorkAtHome					, 0		)	, 
				--@AllowCustomerVisit			= ISNULL(AU.AllowCustomerVisits			, 0		)	,
				--@AllowAddCustomer			= ISNULL(AU.AllowAddCustomers			, 0		)	,
				@EnforceBracode				= ISNULL(EnforceBracode				, 0 )	
			FROM   SysUser AU
				LEFT JOIN TrioTracerParameter A ON A.ID = AU.CompanyID
		WHERE AU.ID = @UserID

		SELECT	@SOSAllowed				= ISNULL(TG.SOSAllowed				, '') , @AllowOffline			= ISNULL(TG.AllowOffline			, '')	,
				@UserBranchValidationHR = ISNULL(Hr.UserBranchValidation	, '') , @WorkAtHomeHR			= ISNULL(Hr.WorkAtHome				, '')	,
				@HomeMapUrl				= ISNULL(hr.HomeMapUrl				, '') , @EnforceBracodeHR		= ISNULL(TG.EnforceBracode			, '')	,
				@TimeZone				= ISNULL(TG.TimeZone				, '') , @AutoCheckEveryMinutes	= ISNULL(TG.AutoCheckEveryMinutes  , '')
			FROM HrEmpTable HR
			left join TriotracerGroups TG on TG.ID = HR.TriotracerGroupID 
		WHERE UserID	= @UserID
		
		SELECT TOP (1) @LogDateTime = LogDateTime
			FROM  HrTmsDailyLogs 
		WHERE LogDateTime = CONVERT(DATE,GETDATE()) 
				AND LogType = 'CheckOut'
		ORDER BY LogDateTime ASC

	------######## BRACODE SUBSTRING: DELETE THE LAST CHARACTER ONLY ########
		IF ISNULL(@Barcode , '' ) <> ''
		BEGIN
			SET @CountBarcodeDigit	= (SELECT LEN (@Barcode))

			IF @CountBarcodeDigit > 1
			BEGIN
				SET @FinalBarcode		= (SELECT SUBSTRING(@Barcode, 1	, (@CountBarcodeDigit - 1))) 
				--SET @Barcode = @FinalBarcode
			END
		END

	----- (2) IF The Device is blocked 
		SET @CountOnHoldUserDevice = 0 

		SELECT @UserDeviceID = ID 
			FROM TrioUserDevices
		WHERE AppUserSecurityCode	= @AppUserSecurityCode
		AND ApplicationName			= 'TrioTracer'
		AND UserID					= @UserID

		IF ISNULL(@UserDeviceID,0) > 0 
		BEGIN
			SELECT @CountOnHoldUserDevice = COUNT(ID)
				FROM TrioUserDevices
			WHERE ID		= @UserDeviceID
			AND StatusID	IN ( 'OnHold' , 'Blocked' , 'Deleted' )

			IF ISNULL(@CountOnHoldUserDevice,0) > 0
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage	= '10: ' + 'Sorry! This Device is not Confirmed , Please contact Administration Team' 
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage	= '10: ' + '?????! ??? ?????? ??? ???? ? ???? ??????? ?? ???? ???????' 
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END

		IF @status <> 'Confirmed'
		BEGIN
			SET @ReturnedMsg	= 'Please Wait for Your Account Manager to Confirm your device, Thanks'
				IF @LanguageID = 2
					BEGIN
						SET @ReturnedMsg = '???? ?????? ???? ????? ?????? ????? ? ?????'
					END
		END

		--ELSE IF ISNULL(@UserDeviceID,0) = 0   --- Code 20 : that mean at front end will call api : CheckDeviceValidaty
		--BEGIN
		--	--INSERT INTO AccountUserDevices
		--	--	( CompanyID		, UserID		, StatusID	, DeviceType	, DeviceMacAddress , DeviceID)
		--	--VALUES
		--	--	( @CompanyID	, @UserID		, 'OnHold'	, @DeviceType	, @AppUserSecurityCode , @DeviceID)
			 
		--	IF @LanguageID = 1
		--	BEGIN
		--		SET @ErrorMessage	= '20: ' + 'Please Wait the Administartion Team to Confirm your device, Thanks' 
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--	ELSE IF @LanguageID = 2
		--	BEGIN
		--		SET @ErrorMessage	= '20: ' +'???? ??????? ?? ??????? ??????? ?????' 
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--END

	---- ########## Customer Visits Check Out #######
		SELECT @LastVisit		= MAX(ID) 
			FROM CRMActivities	
		WHERE  CreatedUser		=  @UserID
		AND Convert(Date ,ActivityDate ) = Convert(Date ,GETDATE() )  --ADD BY ALI Samih  
		AND CRMActivities.ActivityStatusID IN('Created','InProcess') --ADD BY ALI Samih  
		
		IF ISNULL(@LastVisit, 0 ) > 0 
		BEGIN
			SELECT @LastVisitCheckOutTime = ActionTime 	
				FROM CRMActivities
			WHERE  ID				=  @LastVisit
		
			IF ISNULL(@LastVisitCheckOutTime ,'') = '' 
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage = '30: ' +'You Can not check out of the Work while you are not checked out from Customer'
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage = '30: ' +'?? ????? ????? ?????? ?? ?????? ????? ?? ??? ????? ?????? ?? ????? ??????'
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END


	----- ######### USER CALENDAR #########
		IF ISNULL(@CalendarID , 0 )  > 0 
		BEGIN
			--DECLARE AccountUserCalendarTrans CURSOR FOR
			--	SELECT  CT.ID , CalendarTransTypeID , StartTime , EndTime  , FromDate, ToDate , Friday , Saturday , Sunday , Monday , Tuesday , Wednesday , Thursday , BreakFlag
			--		FROM CRMActivities CT
			--		LEFT JOIN HrTmsCalendars C ON C.ID = CT.CalendarID
			--		LEFT JOIN AccountUserCalendarTransTypes CTT ON CT.CalendarTransTypeID = CTT.ID AND C.AccountID = CTT.AccountID
			--	WHERE	C.AccountID	= @AccountID
			--		AND C.ID		= @CalendarID
			--		AND (FromDate	IS NOT NULL OR ToDate IS NOT NULL) 
			--		AND CONVERT(DATE, @DATE) BETWEEN CONVERT(DATE,FromDate ) AND  CONVERT(DATE,ToDate)
			--		AND ISNULL(CTT.BreakFlag , 0 ) = 0 
			
			--OPEN AccountUserCalendarTrans
				
			FETCH NEXT FROM AccountUserCalendarTrans INTO	@CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime		, @FromDate		, @ToDate	 , 
															@Friday				, @Saturday					, @Sunday		, @Monday		, @Tuesday		, @Wednesday , 
															@Thursday			, @BreakFlag
			WHILE @@FETCH_STATUS = 0
			BEGIN
				 IF ISNULL(@Friday,0) = 0 AND @DateName = 'Friday'
				 BEGIN 
					SET @UserEndTime = @EndTime
				 END
				 IF ISNULL(@Saturday,0) = 0 AND @DateName = 'Saturday'
				 BEGIN 
					SET @UserEndTime = @EndTime
				 END
				 IF ISNULL(@Sunday,0) = 0 AND @DateName = 'Sunday'
				 BEGIN 
					SET @UserEndTime = @EndTime
				 END
				 IF ISNULL(@Monday,0) = 0 AND @DateName = 'Monday'
				 BEGIN 
					SET @UserEndTime = @EndTime
				 END
				 IF ISNULL(@Tuesday,0) = 0 AND @DateName = 'Tuesday'
				 BEGIN 
					SET @UserEndTime = @EndTime
				 END
				 IF ISNULL(@Wednesday,0) = 0 AND @DateName = 'Wednesday'
				 BEGIN 
					SET @UserEndTime = @EndTime
				 END
				 IF ISNULL(@Thursday,0) = 0 AND @DateName = 'Thursday'
				 BEGIN 
					SET @UserEndTime = @EndTime
				 END
				 	
			FETCH NEXT FROM AccountUserCalendarTrans INTO	 @CalendarTransID	, @CalendarTransTypeID		, @StartTime	, @EndTime	, @FromDate		, @ToDate	 , 
															 @Friday			, @Saturday					, @Sunday		, @Monday	, @Tuesday		, @Wednesday , 
															 @Thursday			, @BreakFlag 
			END
			CLOSE AccountUserCalendarTrans
			DEALLOCATE AccountUserCalendarTrans
		END
		--ELSE 
		--BEGIN
		--	SET @ErrorMessage = 'You Are Not Assigned to Any Calendar which is valid for today , Please contact Your Account Manager'
		--	RAISERROR(@ErrorMessage , 18 , 2)
		--	RETURN
		--END

	---- IF THERE IS NO DATE DEFINED AT TYPE (Example: Work ) 
		--IF @UserEndTime IS NULL AND @CalendarID IS NOT NULL  
		--BEGIN 
		--	SET @UserEndTime = (SELECT ToDate
		--							FROM HrTmsCalendarPeriods CT
		--							LEFT JOIN HrTmsCalendars C ON C.ID = CT.CalendarID
		--							LEFT JOIN HrTmsCalendarDetailTypes CTT ON CT.CalendarID = CTT.ID AND C.CompanyID = CTT.CompanyID
		--						WHERE	C.CompanyID	= @AccountID
		--							AND C.ID		= @CalendarID
		--							AND (FromDate	IS NULL AND ToDate IS NULL) 
		--							--AND CCT.ID = 'Break'
		--							)
		--END

	--- ######### CHECK IF USER VALIDATION  ##########
		------VALIDATION(1): CHECK IF USER ACTIVE ------ 
		--IF @UserStatus <> 'Active' 
		--BEGIN
		--	IF @LanguageID = 1
		--	BEGIN
		--		SET @ErrorMessage = '40: ' +'Your User is Not Active, Please contact Your  Manager'
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--	ELSE IF @LanguageID = 2
		--	BEGIN
		--		SET @ErrorMessage = '40: ' +'???????? ????? ?? ??? ????? ?????? ??????? ?? ???????'
		--		RAISERROR(@ErrorMessage , 18 , 2)
		--		RETURN
		--	END
		--END
		------ VALIDATION(2): CHECK IF ACCOUNT ACTIVE ------ 
		IF @AccountStatus <> 'Active' 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = '50: ' +'Your Manager Account is Not Active, Please contact The Administration Team'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = '50: ' +'?????? ??????? ??????? ???????? ??? ???? ? ???? ??????? ????? ???????'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
		------ VALIDATION(3):  CHECK IF ACCOUNT Expired ------
		IF CONVERT(DATE,@ExpiryDate) < CONVERT(DATE,@DATE) 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage =  '60: ' +'Your Manager Account is Expired, Please contact The Administration Team'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =  '60: ' +'?????? ??????? ??????? ????????  ????? ???????? ? ???? ??????? ????? ???????'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END

	------ VALIDATION(4): CHECK IF BRANCH USER VALIDATION ------
		IF ISNULL(@UserBranchValidation , 0 ) = 1
		BEGIN
			SET @CountUserBranch = 0 
			
			SELECT @CountUserBranch = COUNT(ID)
				FROM Sys_UserCompanyBranches
			WHERE UserID = @UserID

			IF ISNULL(@CountUserBranch,0) = 0
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage =  '80: ' +'You Can not Check-Out, While your user is not assigned to any Branch, Please contact your Manager'
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage =  '80: ' +'?? ????? ????? ??????  ????? ???????? ????? ?? ??? ???? ??? ?? ??? ? ???? ??????? ?? ??????? '
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END
	------ VALIDATION(5): CHECK IF ENFORCE BARCODE IS ON WHILE BARCODE IS NULL------
		IF ISNULL(@EnforceBracode , 0 ) = 1 AND ISNULL(@Barcode, '') = '' 
		BEGIN

			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage =  '90: ' +'You should Sign In Again '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =  '90: ' +'???? ????? ?????? ??? ???? '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	------ VALIDATION(6): CHECK IF ENFORCE BARCODE IS ONE WHILE BARCODE IS NULL------
		IF ISNULL(@EnforceBracode , 0 ) = 1
		BEGIN

			SELECT @AccountBranchBarcode = Barcode 
				FROM Sys_CompanyBranches 
			WHERE CompanyID = @AccountID

			IF ISNULL(@AccountBranchBarcode, '') = '' 
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage =  '100: ' +'Please contact your Manager to define your branch Barcode beacause you must check-Out by Barcode'
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage =  '100: ' +' ???? ??????? ?? ??????? ?????? ???????? ?????? ?????? ?? ? ???? ??? ?????? ?? ???? ???????? ??? '
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END

---- ######### USER LOCATION VALIDATION  #########
	---1) CHECK BRANCH THAT ASSIGNED To USER
		SET @CountUserBranch		= 0 

		SELECT @CountUserBranch		= COUNT(ID) 
			FROM Sys_UserCompanyBranches
		WHERE UserID = @UserID

		IF ISNULL(@CountUserBranch , 0)  > 0 
		BEGIN
			DECLARE AccountBranchUsers CURSOR FOR
				SELECT  B.ID ,  MapUrl 
					FROM Sys_CompanyBranches B
					LEFT JOIN Sys_UserCompanyBranches BU ON  BU.CompanyBranchID = B.ID
				WHERE B.CompanyID = @AccountID
				AND BU.UserID	  = @UserID
			
			OPEN AccountBranchUsers
				
			FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID , @UserBranchMapUrl 
				
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				SET @UserBranchLatitude = ( SELECT SUBSTRING(@UserBranchMapUrl, 
								CHARINDEX('"latitude":', @UserBranchMapUrl) + LEN('"latitude":'), 
								CHARINDEX(',"longitude":', @UserBranchMapUrl) 
								- CHARINDEX('"latitude":', @UserBranchMapUrl) - LEN('"latitude":')))

				SET @UserBranchLongitude = (SELECT SUBSTRING(@UserBranchMapUrl, 
								CHARINDEX('"longitude":', @UserBranchMapUrl) + LEN('"longitude":'), 
								CHARINDEX(',"zoom":', @UserBranchMapUrl) 
								- CHARINDEX('"longitude":', @UserBranchMapUrl) - LEN('"longitude":')) )

				SET @UserBranchzoom = (SELECT SUBSTRING(@UserBranchMapUrl, 
								CHARINDEX('"zoom":', @UserBranchMapUrl) + LEN('"zoom":'), 
								CHARINDEX('}', @UserBranchMapUrl) 
								- CHARINDEX('"zoom":',@UserBranchMapUrl) - LEN('"zoom":')))
				
				SET @DistanceVariance = 0
				--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserBranchLatitude, @Latitude, @UserBranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) *1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID = @UserBranchID
				END
			
			FETCH NEXT FROM AccountBranchUsers INTO @UserBranchID, @UserBranchMapUrl 
			 
			END
			CLOSE AccountBranchUsers
			DEALLOCATE AccountBranchUsers
		END

		---2) CHECK USER HOME MAP URL 
		IF @WorkAtHome = 1 
		BEGIN
			IF ISNULL(@UserHomeMapUrl , '' ) <> '' 
			BEGIN
				SET @UserHomeLatitude = ( SELECT SUBSTRING(@UserHomeMapUrl, 
										CHARINDEX('"latitude":', @UserHomeMapUrl) + LEN('"latitude":'), 
										CHARINDEX(',"longitude":', @UserHomeMapUrl) 
										- CHARINDEX('"latitude":', @UserHomeMapUrl) - LEN('"latitude":')))

				SET @UserHomeLongitude = (SELECT SUBSTRING(@UserHomeMapUrl, 
										CHARINDEX('"longitude":', @UserHomeMapUrl) + LEN('"longitude":'), 
										CHARINDEX(',"zoom":', @UserHomeMapUrl) 
										- CHARINDEX('"longitude":', @UserHomeMapUrl) - LEN('"longitude":')) )

				SET @UserHomezoom = (SELECT SUBSTRING(@UserHomeMapUrl, 
									CHARINDEX('"zoom":', @UserHomeMapUrl) + LEN('"zoom":'), 
									CHARINDEX('}', @UserHomeMapUrl) 
									- CHARINDEX('"zoom":',@UserHomeMapUrl) - LEN('"zoom":')))

				SET @DistanceVariance = 0
				--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@UserHomeLatitude, @Latitude, @UserHomeLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

				IF @DistanceVariance < @AllowedDistanceVariance 
				BEGIN
					SET @BranchID = 0
					SET @AtHome = 1 
				END
			END
		END
		---3) CHECK BRANCH THAT NOT ASSIGNED To USER
		SET @CountNotUserBranch		= 0 

		SELECT  @CountNotUserBranch		= COUNT(B.ID) 
			FROM Sys_CompanyBranches B
			LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
		WHERE B.CompanyID = @AccountID
		AND BU.ID IS NULL

		IF ISNULL(@CountNotUserBranch , 0)  > 0 
		BEGIN
			DECLARE AccountBranches CURSOR FOR
				SELECT  B.ID ,  MapUrl , B.DescriptionEn , B.DescriptionAr 
					FROM Sys_CompanyBranches B
					LEFT JOIN (SELECT ID, CompanyBranchID FROM Sys_UserCompanyBranches WHERE UserID = @UserID)BU ON BU.CompanyBranchID = B.ID
				WHERE B.CompanyID = @AccountID
				AND BU.ID IS NULL
			
			OPEN AccountBranches
				
			FETCH NEXT FROM AccountBranches INTO @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
				
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF ISNULL(@BranchMapUrl , '' ) <> '' 
				BEGIN
					SET @BranchLatitude = ( SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"latitude":', @BranchMapUrl) + LEN('"latitude":'), 
									CHARINDEX(',"longitude":', @BranchMapUrl) 
									- CHARINDEX('"latitude":', @BranchMapUrl) - LEN('"latitude":')))

					SET @BranchLongitude = (SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"longitude":', @BranchMapUrl) + LEN('"longitude":'), 
									CHARINDEX(',"zoom":', @BranchMapUrl) 
									- CHARINDEX('"longitude":', @BranchMapUrl) - LEN('"longitude":')) )

					SET @Branchzoom = (SELECT SUBSTRING(@BranchMapUrl, 
									CHARINDEX('"zoom":', @BranchMapUrl) + LEN('"zoom":'), 
									CHARINDEX('}', @BranchMapUrl) 
									- CHARINDEX('"zoom":',@BranchMapUrl) - LEN('"zoom":')))
					
					SET @DistanceVariance = 0
					--SET @DistanceVariance = (SELECT CAST(IsNull( (SELECT dbo.CalcDistanceKM(@BranchLatitude, @Latitude, @BranchLongitude, @Longitude)) , 0) as DECIMAL(18,6)) * 1000)

					IF @DistanceVariance < @AllowedDistanceVariance 
					BEGIN
						SET @BranchID	 = @NotUserBranchID

						SET @IssuedNote1	 = 'User Signed Out From Branch '+ @NotUserBranchDescriptionEn +' that Not Assigned to him'
						SET @IssuedNote1Ar	 = '?? ????? ?????? ???????? ?? ??? '+ @NotUserBranchDescriptionAr +'??? ???? ?? '
					END
				END
			FETCH NEXT FROM AccountBranches INTO  @NotUserBranchID , @BranchMapUrl , @NotUserBranchDescriptionEn , @NotUserBranchDescriptionAr
			 
			END
			CLOSE AccountBranches
			DEALLOCATE AccountBranches
		END

		---4) CHECK BRANCH VALIDATION CONTROL FOR USER
		IF	ISNULL(@BranchID					, 0		)	= 0 
			AND ISNULL(@AtHome					, 0		)	= 0
			AND ISNULL(@UserBranchValidation	, 0		)	= 1
		BEGIN 
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage =  '80: ' +'You can not check out outside of your branches'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage =  '80: ' +'?? ????? ????? ?????? ???? ?????? ??????? ??'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END

		---5) If There is no control at Branch Validation 
		IF	ISNULL(@BranchID					, 0		)	= 0 
			AND ISNULL(@AtHome					, 0		)	= 0
		BEGIN 
			SET @IssuedNote3Ar = '?? ????? ?????? ?? ???? ???? ??????'	
			SET @IssuedNote3 = 'Checked-In Outside of Your Company Branch Locations'
		END
		----6) CHECK IF Enforce Barcode Is On for User's Account
		IF ISNULL(@EnforceBracode , 0 ) = 1 AND ( ISNULL(@Barcode,'') <> '' OR @Barcode = 'null') AND ISNULL(@BranchID, 0)> 0
		BEGIN
			SELECT @UserBranchBarcode = Barcode 
				FROM Sys_CompanyBranches 
			WHERE ID = @BranchID

			IF ISNULL(@Barcode,0) <> ISNULL(@UserBranchBarcode,0) 
			BEGIN
				IF @LanguageID = 1
				BEGIN
					SET @ErrorMessage = 'The Barcode is wrong'
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
				ELSE IF @LanguageID = 2
				BEGIN
					SET @ErrorMessage = '??? ???????? ?????? ????? '
					RAISERROR(@ErrorMessage , 18 , 2)
					RETURN
				END
			END
		END
	---- ######### CHECK ISSUES #########
	---(1) IF USER CHECKED Out BEFORE START TIME 
		IF CONVERT(TIME,@UserTime)  > CONVERT(TIME, @UserEndTime )
		BEGIN
			SET @OverTimeMinutes = DATEDIFF(MINUTE,@UserTime , @UserEndTime)

			--IF @LanguageID = 1
			--BEGIN
			--	SET @IssuedNote2 = 'OverTime Minutes =' + CONVERT(VARCHAR(200),@OverTimeMinutes) + ' Minutes  '
			--END
			--ELSE IF @LanguageID = 2
			--BEGIN
			--	SET @IssuedNote2 = '?????  ' + CONVERT(VARCHAR(200),@OverTimeMinutes) + '=' + '????? ????? ??????? '
			--END
		END
	---(2) IF USER CHECKED Out AFTER START TIME 
		IF CONVERT(TIME,@UserTime)  < CONVERT(TIME, @UserEndTime )
		BEGIN
			SET @LeaveMinutes = DATEDIFF(MINUTE , @UserEndTime , @UserTime)

			--IF @LanguageID = 1
			--BEGIN
			--	SET @IssuedNote2 = 'Leave Minutes =' + CONVERT(VARCHAR(200), @LeaveMinutes )+ ' Minutes   '
			--END
			--ELSE IF @LanguageID = 2
			--BEGIN
			--	--SET @IssuedNote2 = '?????  ' + CONVERT(VARCHAR(200),@OverTimeMinutes) + '=' + '????? ???????? '
			--END
		END

	---- ######### INSERT AT User Logs #########
		SET @TransTime = DATEDIFF (Minute , @DATE , @UserTime)

		IF ISNULL(@IssuedNote1 , '' ) <> ''
		BEGIN 
			SET @IssuedNote	  = '- ' + @IssuedNote1
			SET @IssuedNoteAr = '- ' + @IssuedNote1Ar
			SET @IssuedFlag = 1
		END
		IF ISNULL(@IssuedNote2 , '' ) <> ''
		BEGIN 
			SET @IssuedNote		= ISNULL(@IssuedNote , '')	 + '- '+ @IssuedNote2 
			SET @IssuedNoteAr	= ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote2Ar 
			SET @IssuedFlag = 1
		END
		IF ISNULL(@IssuedNote3 , '' ) <> ''
		BEGIN 
			SET @IssuedNote	  = ISNULL(@IssuedNote , '') + '- '+ @IssuedNote3
			SET @IssuedNoteAr = ISNULL(@IssuedNoteAr , '') + '- '+ @IssuedNote3Ar
			SET @IssuedFlag = 1
		END

		INSERT INTO HrTmsDailyLogs
			(	CompanyID			, CompanyBranchID	, EmpID					, LogType			, 
				LogDateTime			, DeviceID			, ServerLogDateTime		, MapUrl			,
				ValidateCheck		, Note				, ValidateNote			, Barcode			,
				LogStatusID			, Address
			)
		VALUES	
			(	@CompanyID					, @BranchID			, @EmpID				, 'CheckOut'	, 
				ISNULL(@UserTime,GETDATE())	, @DeviceID			, @DATE					, @MapUrl		, 
				@IssuedFlag					, @IssuedNote		, @IssuedNoteAr			, @Barcode		,
				'Approved'					, @Address
			)

		 SET @HrTmsDailyLogsID = SCOPE_IDENTITY()

		 --IF @LogDateTime = ''
		 --BEGIN

			SELECT @LogDateTime = LogDateTime 
				FROM HrTmsDailyLogs 
			WHERE ID = @HrTmsDailyLogsID

		 --END
		 
		SELECT	TOP (1) ID								, CompanyID						, CompanyBranchID				, EmpID						,  
						LogStatusID						, LogType						, @LogDateTime as LogDateTime	, ServerLogDateTime			,
						MapUrl							, Barcode						, DeviceID						, TMSEmpCode				,
						ImportID						, TmsEmployeeID					, Address						, @AutoCheckEveryMinutes AS AutoCheckEveryMinutes	,
						@SOSAllowed AS SOSAllowed		, @AllowOffline	AS AllowOffline	, @UserBranchValidationHR AS UserBranchValidation  		, 
						@WorkAtHomeHR AS WorkAtHome 	, @HomeMapUrl	AS HomeMapUrl	, @EnforceBracode AS EnforceBracodeHR	, @TimeZone AS	TimeZone					,
						Convert(Bit, IIF(LogType = 'CheckIn' ,	1	,	0	)) IsActive 
				FROM  HrTmsDailyLogs 
		WHERE ID = @HrTmsDailyLogsID
		ORDER BY ID DESC
		RETURN

	END
END




-- SQL_STORED_PROCEDURE API_TTS_UserCustomerVisitCheckIn
CREATE PROCEDURE [dbo].[API_TTS_UserCustomerVisitCheckIn] 
	 @CompanyID		INT				, @LanguageID			INT					, @UserID			INT				, @UserTime			datetime,  
	 @CustomerID	INT				, @ReasonOfVisitID 		INT					, @Note				VARCHAR(MAX)	, @ManualUserTime	datetime,
	 @DeviceID		VARCHAR(250)	, @DeviceType			VARCHAR(250)		, @DeviceMacAddress VARCHAR(250)	, @Latitude			DECIMAL(18,6),
	 @Longitude		DECIMAL(18,6)	, @zoom					DECIMAL(18,6)		
AS
BEGIN
	DECLARE @AccountID				INT						DECLARE @BranchID					INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage			VARCHAR(MAX)			DECLARE @ReturnValue				VARCHAR(MAX)			DECLARE @MapUrl						varchar(MAX)
	DECLARE @AccountMapUrl			varchar(MAX)			DECLARE @DistanceVariance			DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus				VARCHAR(200)			DECLARE @AccountStatus				VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime				DATETIME				DECLARE @UserBranchValidation		BIT						DECLARE @CalendarID					INT			
	DECLARE @CountUserDevice		INT
	DECLARE @LastVisit				INT						DECLARE @LastVisitCheckOutTime		DATETIME
	DECLARE @CustomerMapUrl			varchar(MAX)

	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE = CONVERT(DATE,GETDATE())

	---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.Active									, 
			@AccountID					= A.ID										
			--@CalendarID					= AU.CalendarID						
		FROM   SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
			LEFT JOIN TrioTracerParameter TT ON TT.ID = AU.CompanyID
	WHERE AU.ID = @UserID

-- ############## USER Device ################
---- (1) CHECK IF DEVICE IS EXIST
	SELECT @CountUserDevice = COUNT(ID)
		FROM TrioUserDevices 
	WHERE UserID = @UserID 
	AND StatusID = 'Confirmed'

	IF ISNULL(@CountUserDevice,0) = 0 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage = 'You can not check In since This Device is not Confirmed Yet. '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage = 'لا يمكنك تسجيل الدخول بينما جهازك غير معتمد من قبل الادارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

------- ########## Customer Visits Check Out #######
	SELECT @LastVisit			= MAX(ID) 
		FROM CRMActivities
	WHERE  CreatedUser				=  @UserID
	
	IF ISNULL(@LastVisit, 0 ) > 0 
	BEGIN
		SELECT @LastVisitCheckOutTime = ActionTime 	
			FROM CRMActivities
		WHERE  ID				=  @LastVisit
	
		IF ISNULL(@LastVisitCheckOutTime ,'') = '' 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = '30: ' +'You Can not Visit another Customer while you are not checked out from your last visit.'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = '30: ' +'.لا يمكنك تسجيل زيارة جديدة بينما لم يتم تسجبل الخروج من الزيارة السابقة '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END

---------------------------------------------------
	SELECT @CustomerMapUrl =MapUrl 
		FROM CustTable
	WHERE ID = @CustomerID

	INSERT INTO CRMActivities
		(	CompanyID			, AccountID			, CreatedUser	, ActivityDate	, CustID		, 
			ActionTypeID		, ActionNote		, CreatedDate	, MapUrl				)
	VALUES 
		(	@CompanyID			, @AccountID		, @UserID		, @UserTime		, @CustomerID	 ,  
			@ReasonOfVisitID	, @Note				, @DATE			, @MapUrl				 )
END



-- SQL_STORED_PROCEDURE API_TTS_UserCustomerVisitCheckOut
CREATE PROCEDURE [dbo].[API_TTS_UserCustomerVisitCheckOut] 
	 @CompanyID			INT				, @LanguageID		INT					, @UserID				INT				, @UserTime			datetime		,
	 @ManualUserTime	datetime		, @CustomerID		VARCHAR(MAX)		, @ActionOfVisitID		INT				, @Note				VARCHAR(MAX)	, 
	 @Rate				DECIMAL(18,6)	, @DeviceID			VARCHAR(250)		, @DeviceType			VARCHAR(250)	, @DeviceMacAddress	VARCHAR(250)	,
	 @Latitude			DECIMAL(18,6)	, @Longitude		DECIMAL(18,6)		, @zoom					DECIMAL(18,6)		
AS
BEGIN
	DECLARE @AccountID			INT				DECLARE @DATE				DATETIME			
	DECLARE @ErrorMessage		VARCHAR(MAX)	DECLARE @CheckInTime		DATETIME	
	DECLARE @LastVisitID		INT				DECLARE @MapUrl				varchar(MAX)
	DECLARE @UserStatus			VARCHAR(200)	DECLARE @Duration			DECIMAL(18,6)			
	DECLARE @CustomerMapUrl		varchar(MAX)	DECLARE @CountUserDevice	INT
	
	

	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE = CONVERT(DATE,GETDATE())

	---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus		= AU.Active									, 
			@AccountID		= A.ID
		FROM   SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE AU.ID = @UserID

-- ############## USER Device ################
---- (1) CHECK IF DEVICE IS EXIST
	SELECT @CountUserDevice = COUNT(ID)
		FROM TrioUserDevices 
	WHERE UserID		 = @UserID 
	AND StatusID		 = 'Confirmed'
	AND DeviceMacAddress = @DeviceMacAddress

	IF ISNULL(@CountUserDevice,0) = 0 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage = 'You can not check In since This Device is not Confirmed Yet. '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage = 'لا يمكنك تسجيل الدخول بينما جهازك غير معتمد من قبل الادارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

	SELECT @LastVisitID = MAX(ID) 
		FROM CRMActivities
	WHERE CreatedUser = @UserID
	
	SELECT @CheckInTime = ActivityDate 
		FROM CRMActivities
	WHERE ID = @LastVisitID
	
	SET @Duration = DATEDIFF(HOUR , @CheckInTime , @UserTime)
	
	SELECT @CustomerMapUrl	 =	MapUrl 
		FROM CustTable
	WHERE ID = @CustomerID

	

	UPDATE  CRMActivities
		SET ActionTime		= @UserTime						, 
			CreatedDate		= @DATE							, 
			ActionTypeID	= ISNULL(@ActionOfVisitID,0)	,
			Note			= @Note							,				
			CreatedUser		= @UserID						,
			ActivityRate	= @Rate							,
			MapUrl			= @MapUrl						,
			WorkedHours		= @Duration
	WHERE ID = @LastVisitID

	SELECT @LastVisitID
	RETURN
END


-- SQL_STORED_PROCEDURE API_TTS_UserDevice_Block

CREATE PROCEDURE [dbo].[API_TTS_BlockUserDevice] 
	 @CompanyID				INT		, @UserID		INT		, 
	 @DeviceID				INT		, @LanguageID	INT		
AS
BEGIN

	UPDATE TrioUserDevices
		SET StatusID = 'Blocked'
	WHERE ID = @DeviceID

	SELECT StatusID 
		FROM TrioUserDevices
	WHERE ID = @DeviceID


END



-- SQL_STORED_PROCEDURE API_TTS_UserLogOut
CREATE PROCEDURE API_TTS_UserLogOut
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @BranchID  INT , @DeviceID INT
AS
BEGIN
	DECLARE @AccountID					INT
	DECLARE @DATE						DATETIME
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @MapUrl						varchar(MAX)
	DECLARE @AccountMapUrl				varchar(MAX)
	DECLARE @DistanceVariance			DECIMAL(18,6)


---- ######### FETCH DATA FROM User #########
	SELECT @AccountID = CompanyID 	
		FROM SysUser
	WHERE ID = @UserID


	SET @DATE = GETDATE()

	INSERT INTO TrioUserLogs
	( CompanyID ,  UserID  ,   Status	, LogOutTime	, IPaddress )
	VALUES 
	(@CompanyID ,  @UserID , 'LogOut'	, @Date			, @DeviceID  )

END


### SQL_STORED_PROCEDURE dbo.API_TTS_UserProfile_Edit 
-- =============================================
-- Author:		<ABDULAH ,,Name>
-- Create date: <Create Date,8-12-2021,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[API_TTS_UserProfile_Edit ]
	 @CompanyID			INT				, @UserID		INT				, @Image	VARCHAR(Max)	,
	 @UserName			VARCHAR(250)	, @Email		VARCHAR(250)	, @Mobile	VARCHAR(250)	,
	 @LanguageID		INT	 

AS
BEGIN
	DECLARE  @MapURL				VARCHAR(250)

	SELECT @MapURL = MapUrl
		FROM Sys_CompanyInfo
	WHERE ID= @CompanyID

	UPDATE HrEmpTable
		SET FullNameEn				= @UserName							,
			FullNameAr				= @UserName							,
			WorkCountryMobile		= @Mobile							,
			WorkCountryEmail		= @Email
	WHERE UserID = @UserID


	select (SELECT	 @CompanyID					CompanyID		, @UserID									UserID 					,
			IIF(@LanguageID = 2 ,				FullNameAr		, FullNameEn)								FullName				,
			ISNULL(TTGroup.SOSAllowed,0)		SOSAllowed		, ISNULL(TTGroup.AllowOffline,0)			AllowOffline			,
			ISNULL(TTGroup.EnforceBracode,0)	EnforceBarcode	, ISNULL(TTGroup.AdminFlag,0)				AdminFlag				,
			ISNULL(TTGroup.SalesFlag,0)			SalesFlag		, ISNULL(TTGroup.ProjectFlag,0)				ProjectFlag				,
			ISNULL(HR.WorkAtHome,0)				WorkAtHome		, ISNULL(HR.UserBranchValidation,0)			UserBranchValidation	,
			WorkCountryEmail					Email			, WorkCountryPhone							Phone					,
			WorkingHours										, ''										ReturnedMsg				,
			ISNULL(@MapURL,'{"latitude":31.99886776123016,"longitude":35.881085145823164,"zoom":19}') MapUrl						,
			HR.Image 
		FROM HrEmpTable	HR	
		LEFT Join TrioTracerGroups TTGroup ON TTGroup.ID =HR.TriotracerGroupID
	WHERE UserID= @UserID
	FOR JSON Path, WITHOUT_ARRAY_WRAPPER)

END


-- SQL_STORED_PROCEDURE API_TTS_UserSignIn
CREATE PROCEDURE [dbo].[API_TTS_UserSignIn]
		@UserCode				NVARCHAR(50)				, @Password			VARCHAR(100)		,
		@DeviceType				VARCHAR(250)				, @LanguageID		INT					,
		@AppUserSecurityCode	Varchar(250)				, @ApplicationName	Varchar(250)

AS
BEGIN
	DECLARE @UserID						INT						DECLARE @Date						DATETIME
	DECLARE @UserStatusID				VARCHAR(20)				DECLARE @CompanyID					INT

	DECLARE @ErrorMessege				NVARCHAR(200)			DECLARE @UserPassword				VARCHAR(200)

	DECLARE @ReturnedMsg				VARCHAR(200)			DECLARE @UserDeviceID				INT
	DECLARE @Count						INT

	DECLARE @AdminFlag					BIT						DECLARE @AdminUser					VARCHAR(10)
	DECLARE @EmployeeStatusID			VARCHAR(50)				DECLARE @EmpID						INT
	DECLARE @DeviceAppUserSecurityCode  Varchar(250)			DECLARE	@DeviceStatusID				VARCHAR(20)
	declare @MapURL						varchar(max)


	SET @ReturnedMsg = ''
	SET @Date = GETDATE()

	SELECT  @UserID				= SU.ID								,
			@UserStatusID		= SU.Active							,
			@UserPassword		= TU.Password						,
			@EmployeeStatusID	= EH.EmpStatusID					,
			@EmpID				= EH.ID
		FROM SysUser SU
		INNER JOIN TrioUsers		TU ON TU.ID = SU.ID
		INNER JOIN HrEmpTable		EH ON EH.UserID = SU.ID
		LEFT JOIN Sys_CompanyInfo	 A ON A.ID = SU.CompanyID
	WHERE  SU.UserCode = @UserCode

	SELECT Top(1)	@CompanyID = CompanyID	
		 From SysUserCompanies
    WHERE  UserID = @UserID

	select @MapURL = MapUrl
		from Sys_CompanyInfo
	where ID= @CompanyID

--- ######### (1) USERS  ##########
--VALIDATION(1):  CHECK IF THE User IS Exist
	IF ISNULL(@UserID,0) > 0 
	BEGIN

		IF @UserPassword <> @Password 
		BEGIN
			------ LOG IN LOGS FOR TRIAL PASSWORD
			INSERT INTO TrioUserLogs
			(	 CompanyID	, UserID		,  Status		,
				LogInTime	, ApplicationSource		, TriedPassword
			)
			VALUES 
			(	@CompanyID	, @UserID		, 'LogIn'		,
				@Date		, 'TrioTracer' , @Password		
			)

			

			SET @ErrorMessege = 'Password is not Correct ...'

			IF @LanguageID = 2
				SET @ErrorMessege= '...كلمة السر غير صحيحة'
			RAISERROR( @ErrorMessege, 18 , 1)
			RETURN

		END
		ELSE
		BEGIN

			SELECT @UserDeviceID = ID , @DeviceAppUserSecurityCode = AppUserSecurityCode	,
						@DeviceStatusID = StatusID
				FROM TrioUserDevices
			WHERE ISNULL(DeviceType , '')		= @DeviceType
				AND ISNULL(@ApplicationName,'')	= @ApplicationName
				AND UserID						= @UserID

			IF ISNULL(@UserDeviceID,0) > 0 
			BEGIN

				SELECT @Count = COUNT(ID)
					FROM TrioUserDevices
				WHERE ID		= @UserDeviceID
				  AND StatusID	= 'OnHold'
			END
		END

-------VALIDATION(2): CHECK IF THE User IS NOT ACTIVE
		IF @UserStatusID = 'InActive'
		BEGIN

			SET @ErrorMessege = 'Your User is Not Active, Please contact Your  Manager'

			 IF @LanguageID = 2
				BEGIN
					SET @ErrorMessege = 'المستخدم الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
				END

			RAISERROR( @ErrorMessege , 18 , 1)
			RETURN
		END

		IF ISNULL(@EmpID,0) > 0
		BEGIN
			IF @EmployeeStatusID = 'In Active'
			BEGIN

				SET @ErrorMessege = 'Your Employee is Not Active, Please contact Your  Manager'

				 IF @LanguageID = 2
					BEGIN
						SET @ErrorMessege = 'الموظف الخاص بك غير مفعل، الرجاء التواصل مع الادارة'
					END
					RAISERROR( @ErrorMessege , 18 , 1)
					RETURN
			END

		IF ISNULL(@UserDeviceID,0)<> 0 
		BEGIN

			IF (@AppUserSecurityCode <> @DeviceAppUserSecurityCode)
			BEGIN
				UPDATE  TrioUserDevices
				SET AppUserSecurityCode = @AppUserSecurityCode
				WHERE ID = @UserDeviceID
			END
		
		
		IF @DeviceStatusID = 'OnHold'
		BEGIN
			SET @ReturnedMsg	= 'Please Wait for Your Account Manager to Confirm your device, Thanks'
				IF @LanguageID = 2
					BEGIN
						SET @ReturnedMsg = 'يرجى انتظار مدير حسابك لتأكيد جهازك ، شكرًا'
					END
		END
	END

		ELSE
		BEGIN
			INSERT INTO TrioUserDevices
				(	CompanyID		, UserID				, StatusID	,
					DeviceType		, AppUserSecurityCode	, ApplicationName , 
					CreatedDate		
				)
			VALUES
				(	@CompanyID		, @UserID					, 'OnHold'		,
					@DeviceType		, @AppUserSecurityCode		, @ApplicationName , 
					GETDATE()		
				)
 
			SET @ReturnedMsg	= 'Please Wait for Your Account Manager to Confirm your device, Thanks'

			IF @LanguageID = 2
				BEGIN
					SET @ReturnedMsg = 'يرجى انتظار مدير حسابك لتأكيد جهازك ، شكرًا'
		END

			
		END

------ LOG IN LOGS
	INSERT INTO TrioUserLogs
	( CompanyID, UserID	,  Status	, LogInTime	, IPaddress )
	VALUES
	(@CompanyID, @UserID, 'LogIn'	, @Date		, @UserDeviceID  )

--- ######### CHECK If User IS An Admin  ##########
		SET @AdminUser = CONVERT(VARCHAR(4),ISNULL(@AdminFlag,0))

	--- ######### ERROR MSG VALUE ##########
		  --ISNULL(@ReturnedMsg,'')

	select (SELECT	 @CompanyID					CompanyID		, @UserID									UserID 					,
			IIF(@LanguageID = 2 ,				FullNameAr		, FullNameEn)								FullName				,
			ISNULL(TTGroup.SOSAllowed,0)		SOSAllowed		, ISNULL(TTGroup.AllowOffline,0)			AllowOffline			,
			ISNULL(TTGroup.EnforceBracode,0)	EnforceBarcode	, ISNULL(TTGroup.AdminFlag,0)				AdminFlag				,
			ISNULL(TTGroup.SalesFlag,0)			SalesFlag		, ISNULL(TTGroup.ProjectFlag,0)				ProjectFlag				,
			ISNULL(HR.WorkAtHome,0)				WorkAtHome		, ISNULL(HR.UserBranchValidation,0)			UserBranchValidation	,
			WorkCountryEmail					Email			, WorkCountryPhone							Phone					,
			WorkingHours										, @ReturnedMsg								ReturnedMsg				,
			ISNULL(@MapURL,'{"latitude":31.99886776123016,"longitude":35.881085145823164,"zoom":19}') MapUrl						,
			HR.Image 
		FROM HrEmpTable	HR	
		LEFT Join TrioTracerGroups TTGroup ON TTGroup.ID =HR.TriotracerGroupID
	WHERE UserID= @UserID
	FOR JSON Path, WITHOUT_ARRAY_WRAPPER)
	RETURN

	END
	ELSE
	BEGIN

		SET @ErrorMessege = 'User is not Registered as a Employee,  Please Contact The Support Team'

		 IF @LanguageID = 2
			BEGIN
				SET @ErrorMessege = 'المستخدم غير مسجل كموظف ، يرجى الاتصال بفريق الدعم'
			END

		RAISERROR( @ErrorMessege , 18 , 1)
		RETURN

	END
	END
	ELSE
	BEGIN
			INSERT INTO TrioUserLogs
			(	CompanyID	, UserID		, Status		,
				LogInTime	, IPaddress		, KillNote		
			)
			VALUES
			(	@CompanyID	, Null			, 'TrialLogIn'	,
				@Date		, NULL			, @UserCode		
			)

			SET @ErrorMessege = 'You are not Registered, Please Contact Your  Manager'

			 IF @LanguageID = 2
				BEGIN
					SET @ErrorMessege = 'المستخدم الخاص بك غير مسجل، يرجى مراجعة الادارة'
				END

			RAISERROR( @ErrorMessege , 18 , 1)
			RETURN

		END
END



-- SQL_STORED_PROCEDURE API_TTS_UserSOS
CREATE PROCEDURE API_TTS_UserSOS 
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @BranchID	INT, @DeviceID	INT 
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.Active			,
		   @AccountID		= A.ID
		FROM SysUser AU
			LEFT JOIN Sys_CompanyInfo A ON A.ID = AU.CompanyID
	WHERE  AU.ID = @UserID


--- ############### CHECK  Account VALIDATION  #############
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
---- ######### INSERT AT User Logs #########
	SET @DATE = GETDATE()

	INSERT INTO SysUserSOS
		(	CompanyID	, UserID	, Date )
	VALUES 
		(	@CompanyID	, @UserID	, @DATE )

END



-- SQL_STORED_PROCEDURE API_UpdateUserInfo


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_UpdateUserInfo] 
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @UserName	VARCHAR(250), @Mobile	VARCHAR(50), @Email NVARCHAR(100)
	 , @Image	varbinary(MAX)
AS
BEGIN
	DECLARE @AccountID					INT
	DECLARE @BranchID					INT
	DECLARE @DATE						DATETIME
	DECLARE @ErrorMassege				VARCHAR(200)
	
---- ######### FETCH DATA FROM User #########
	SELECT @AccountID = AccountID 	
		FROM AccountUsers
	WHERE ID = @UserID

---- ######### UPDATE User Info #########
	IF @LanguageID = 1 
	BEGIN 
		UPDATE AccountUsers
			SET DescriptionEn	= @UserName		,
			    Email			= @Email		,
			    Mobile			= @Mobile		, 
				UserImage		= @Image
		WHERE ID = @UserID
	END

	IF @LanguageID = 2 
	BEGIN 
		UPDATE AccountUsers
			SET DescriptionAr	= @UserName,
			    Email			= @Email,
			    Mobile			= @Mobile ,
				UserImage		= @Image
		WHERE ID = @UserID
	END

END



-- SQL_STORED_PROCEDURE API_UpdateUserLanguage
--CompanyID, LanguageID, UserID, UserName, Mobile, Email
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================

CREATE PROCEDURE  [dbo].[API_UpdateUserLanguage]
	@CompanyID	INT				,  	@UserID		INT	, 	@LanguageID		INT		
AS
BEGIN

	UPDATE GenUsers
		SET	 LanguageID	= @LanguageID
	WHERE ID					= @UserID
	  AND UserReferenceTypeID	= 'Customers'
END



-- SQL_STORED_PROCEDURE API_UpdateUserSetting
--CompanyID, LanguageID, UserID, UserName, Mobile, Email
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_UpdateUserSetting]
		@CompanyID	INT				, @LanguageID	INT				, 	
		@UserID		INT				, @UserName		VARCHAR(250)	,
		@Mobile		VARCHAR(50)		, @Email		VARCHAR(50)	
AS
BEGIN
	DECLARE @CustID								INT 
	DECLARE @CustomerGroup						INT


	--#### Fetch The Customer ID from UserID ####--
	SELECT  @CustID			=  ID ,
			@CustomerGroup	=  CustGroupID			
		FROM CustTable 
	WHERE ID = (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')


	-- UPDATE Users at Customer User AND Customer Table 
	IF ISNULL(@UserName,'') <> '' 
	BEGIN 
		UPDATE GenUsers
			SET	 UserName		= @UserName		
		WHERE ID = @UserID

		UPDATE CustTable
			SET	 DescriptionEn	= @UserName	, 
				 DescriptionAr	= @UserName	
		WHERE ID = (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')
	END
	IF ISNULL(@Email,'') <> '' 
	BEGIN 
		UPDATE GenUsers
			SET	  Email			= @Email		
		WHERE ID = @UserID

		UPDATE CustTable
			SET	 Email			= @Email	
		WHERE ID = (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')
	END
	IF ISNULL(@Mobile,'') <> '' 
	BEGIN 
		UPDATE GenUsers
			SET	 Mobile			= @Mobile 
		WHERE ID = @UserID

		UPDATE CustTable
			SET	 Mobile			= @Mobile 
		WHERE ID = (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')
	END

	IF @LanguageID = 1 
	BEGIN
		SELECT 'Updated Successfully '
		RETURN 
	END
	IF @LanguageID = 2 
	BEGIN
		SELECT 'تم التحديث بنجاح '
		RETURN 
	END
	
END



-- SQL_STORED_PROCEDURE API_UserCustomerVisitCheckIn


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_UserCustomerVisitCheckIn] 
	 @CompanyID		INT				, @LanguageID			INT					, @UserID			INT				, @UserTime			datetime,  
	 @CustomerID	INT				, @ReasonOfVisitID 		INT					, @Note				VARCHAR(MAX)	, @ManualUserTime	datetime,
	 @DeviceID		VARCHAR(250)	, @DeviceType			VARCHAR(250)		, @DeviceMacAddress VARCHAR(250)	, @Latitude			DECIMAL(18,6),
	 @Longitude		DECIMAL(18,6)	, @zoom					DECIMAL(18,6)		
AS
BEGIN
	DECLARE @AccountID				INT						DECLARE @BranchID					INT						DECLARE @DATE						DATETIME			
	DECLARE @ErrorMessage			VARCHAR(MAX)			DECLARE @ReturnValue				VARCHAR(MAX)			DECLARE @MapUrl						varchar(MAX)
	DECLARE @AccountMapUrl			varchar(MAX)			DECLARE @DistanceVariance			DECIMAL(18,6)			DECLARE @ExpiryDate					DATETIME			
	DECLARE @UserStatus				VARCHAR(200)			DECLARE @AccountStatus				VARCHAR(200)			DECLARE @ReturnedMsg				VARCHAR(MAX)
	DECLARE @TransTime				DATETIME				DECLARE @UserBranchValidation		BIT						DECLARE @CalendarID					INT			
	DECLARE @CountUserDevice		INT
	DECLARE @LastVisit				INT						DECLARE @LastVisitCheckOutTime		DATETIME
	DECLARE @CustomerMapUrl			varchar(MAX)

	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE = CONVERT(DATE,GETDATE())

	---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.StatusID								, 
			@AccountStatus				= A.StatusID								,	 
			@ExpiryDate					= A.ExpiryDate								,
			@AccountID					= A.ID										,
			@CalendarID					= AU.CalendarID								,
			@UserBranchValidation		= ISNULL(AU.UserBranchValidation , 0 )		
		FROM   AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE AU.ID = @UserID

-- ############## USER Device ################
---- (1) CHECK IF DEVICE IS EXIST
	SELECT @CountUserDevice = COUNT(ID)
		FROM AccountUserDevices 
	WHERE UserID = @UserID 
	AND StatusID = 'Confirmed'

	IF ISNULL(@CountUserDevice,0) = 0 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage = 'You can not check In since This Device is not Confirmed Yet. '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage = 'لا يمكنك تسجيل الدخول بينما جهازك غير معتمد من قبل الادارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

------- ########## Customer Visits Check Out #######
	SELECT @LastVisit			= MAX(ID) 
		FROM AccountUserCustomerVisitLogs
	WHERE  UserID				=  @UserID
	
	IF ISNULL(@LastVisit, 0 ) > 0 
	BEGIN
		SELECT @LastVisitCheckOutTime = CheckOutTime 	
			FROM AccountUserCustomerVisitLogs
		WHERE  ID				=  @LastVisit
	
		IF ISNULL(@LastVisitCheckOutTime ,'') = '' 
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMessage = '30: ' +'You Can not Visit another Customer while you are not checked out from your last visit.'
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
			ELSE IF @LanguageID = 2
			BEGIN
				SET @ErrorMessage = '30: ' +'.لا يمكنك تسجيل زيارة جديدة بينما لم يتم تسجبل الخروج من الزيارة السابقة '
				RAISERROR(@ErrorMessage , 18 , 2)
				RETURN
			END
		END
	END

---------------------------------------------------
	SELECT @CustomerMapUrl =MapUrl 
		FROM AccountCustomers
	WHERE ID = @CustomerID

	INSERT INTO AccountUserCustomerVisitLogs
	( CompanyID			, AccountID			, UserID			, CheckInTime			, AccountCustID , 
	CheckInMapUrl		, ReasonOfVisitID   , CheckInNote		, ManualCheckInTime						)
	VALUES 
	( @CompanyID		, @AccountID		, @UserID			, @UserTime				, @CustomerID	,  
	@MapUrl				, @ReasonOfVisitID  , @Note				, @ManualUserTime						)
END



-- SQL_STORED_PROCEDURE API_UserCustomerVisitCheckOut


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- ============================================= 
CREATE PROCEDURE[dbo].[API_UserCustomerVisitCheckOut] 
	 @CompanyID			INT				, @LanguageID		INT					, @UserID				INT				, @UserTime			datetime		,
	 @ManualUserTime	datetime		, @CustomerID		VARCHAR(MAX)		, @ActionOfVisitID		INT				, @Note				VARCHAR(MAX)	, 
	 @Rate				DECIMAL(18,6)	, @DeviceID			VARCHAR(250)		, @DeviceType			VARCHAR(250)	, @DeviceMacAddress	VARCHAR(250)	,
	 @Latitude			DECIMAL(18,6)	, @Longitude		DECIMAL(18,6)		, @zoom					DECIMAL(18,6)		
AS
BEGIN
	DECLARE @AccountID				INT						DECLARE @BranchID					INT						DECLARE @DATE				DATETIME			
	DECLARE @ErrorMessage			VARCHAR(MAX)			DECLARE @ReturnValue				VARCHAR(MAX)			DECLARE @MapUrl				varchar(MAX)
	DECLARE @AccountMapUrl			varchar(MAX)			DECLARE @DistanceVariance			DECIMAL(18,6)			DECLARE @ExpiryDate			DATETIME			
	DECLARE @UserStatus				VARCHAR(200)			DECLARE @AccountStatus				VARCHAR(200)			DECLARE @ReturnedMsg		VARCHAR(MAX)
	DECLARE @TransTime				DATETIME				DECLARE @UserBranchValidation		BIT						DECLARE @CalendarID			INT			
	DECLARE @LastVisitID			INT						DECLARE @Duration					DECIMAL(18,6)
	DECLARE @CheckInTime			DATETIME				DECLARE @CountUserDevice			INT
	DECLARE @CustomerMapUrl			varchar(MAX)

	SET @MapUrl = '{"latitude":'+CONVERT(VARCHAR ,@Latitude)+',"longitude":'+CONVERT(VARCHAR,@Longitude)+',"zoom":'+CONVERT(VARCHAR,@zoom)+'}'
	SET @DATE = CONVERT(DATE,GETDATE())

	---- ######### FETCH DATA FROM User #########
	SELECT  @UserStatus					= AU.StatusID								, 
			@AccountStatus				= A.StatusID								,	 
			@ExpiryDate					= A.ExpiryDate								,
			@AccountID					= A.ID										,
			@CalendarID					= AU.CalendarID								,
			@UserBranchValidation		= ISNULL(AU.UserBranchValidation , 0 )		
		FROM   AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE AU.ID = @UserID

-- ############## USER Device ################
---- (1) CHECK IF DEVICE IS EXIST
	SELECT @CountUserDevice = COUNT(ID)
		FROM AccountUserDevices 
	WHERE UserID = @UserID 
	AND StatusID = 'Confirmed'

	IF ISNULL(@CountUserDevice,0) = 0 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMessage = 'You can not check In since This Device is not Confirmed Yet. '
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMessage = 'لا يمكنك تسجيل الدخول بينما جهازك غير معتمد من قبل الادارة'
			RAISERROR(@ErrorMessage , 18 , 2)
			RETURN
		END
	END

	SELECT @LastVisitID = MAX(ID) 
		FROM AccountUserCustomerVisitLogs
	WHERE UserID = @UserID
	
	SELECT @CheckInTime = ManualCheckInTime 
		FROM AccountUserCustomerVisitLogs
	WHERE ID = @LastVisitID
	
	SET @Duration = DATEDIFF(MINUTE , @CheckInTime , @ManualUserTime)
	
	SELECT @CustomerMapUrl =MapUrl 
		FROM AccountCustomers
	WHERE ID = @CustomerID

	UPDATE  AccountUserCustomerVisitLogs
		SET CheckOutTime		= @UserTime						, 
			ManualCheckOutTime	= @ManualUserTime				, 
			ActionOfVisitID		= ISNULL(@ActionOfVisitID,0)	,
			CheckOutNote		= @Note							,
			VisitDuration		= @Duration						,
			VisitRate			= @Rate							,
			CustomerMapUrl		= @CustomerMapUrl				,
			CheckInMapUrl		= @MapUrl
	WHERE ID = @LastVisitID


END



-- SQL_STORED_PROCEDURE API_UserLogOut


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_UserLogOut] 
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @BranchID  INT , @DeviceID INT
AS
BEGIN
	DECLARE @AccountID					INT
	DECLARE @DATE						DATETIME
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @MapUrl						varchar(MAX)
	DECLARE @AccountMapUrl				varchar(MAX)
	DECLARE @DistanceVariance			DECIMAL(18,6)


---- ######### FETCH DATA FROM User #########
	SELECT @AccountID = AccountID 	
		FROM AccountUsers
	WHERE ID = @UserID


	SET @DATE = GETDATE()

	INSERT INTO AccountUserLogInLogs
	( CompanyID, AccountID, UserID, BranchID, StatusID, Date, UserDeviceID )
	VALUES 
	(@CompanyID, @AccountID, @UserID, @BranchID, 'LogOut', @Date, @DeviceID  )

END



-- SQL_STORED_PROCEDURE API_UserService

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_UserService]	@UserID	INT, @ServiceID	INT, @Title	VARCHAR(50), @Description	VARCHAR(500) ,  @PricePerUnit	DECIMAL(18, 6)	, 
@CurrencyID	VARCHAR(50), @Saturday	BIT, @Sunday	BIT, @Monday	BIT, @Tuesday	BIT, @Wednesday	BIT, @Thursday	BIT, @Friday	BIT
AS
BEGIN
	DECLARE @Count								INT
	DECLARE @Date								datetime


	SET @Date = GETDATE()

	INSERT INTO ZaUserServices
	(UserID, ServiceID, Title, Description,  PricePerUnit, CurrencyID, CreatedDate, Saturday, Sunday, Monday, Tuesday, Wednesday, Thursday, Friday)
	VALUES
	(@UserID, @ServiceID, @Title, @Description,  @PricePerUnit, @CurrencyID, @Date, @Saturday, @Sunday, @Monday, @Tuesday, @Wednesday, @Thursday, @Friday)




END



-- SQL_STORED_PROCEDURE API_UserSignIn

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_UserSignIn]	
	@CompanyID		INT, @LanguageID		INT, @UserCode VARCHAR(255),  @Password varchar(100)
AS
BEGIN
	DECLARE @Source								VARCHAR(255)	
	DECLARE @UserID									INT		
	DECLARE @ErrorMassege						VARCHAR(200)
	DECLARE @ApplicationID						INT
	DECLARE @ApplicationSource					VARCHAR(250)
	DECLARE @CountID							INT
	DECLARE @TIME								DATETIME
	DECLARE @CustID								INT
	DECLARE @ActiveCustID						INT
	DECLARE @ActiveUserID						INT
	DECLARE @CustomerNameEn						VARCHAR(250)
	DECLARE @CustomerNameAr						VARCHAR(250)
	DECLARE @CustomerCompanyID					INT
	DECLARE @CustomerLanguageID					INT
	DECLARE @UserPassword						varchar(100)
	DECLARE @UserName							varchar(100)
	DECLARE @ReturnedValue						varchar(100)

	Set @UserID		= 0
	SET @Source = 'TrioPlaza'
	
	----CHECK IF THE User Exist 
	SELECT @UserID		= ID	,
		   @UserName	= UserName
		FROM GenUsers
	WHERE Email	= @UserCode	
	OR Mobile = @UserCode

	IF ISNULL(@UserID, 0) > 0
	BEGIN 	
		
		---- CHECK IF THE CUSTOMER IS EXIST AND IF IS ACTIVE
		SELECT @CustID				=  ID	,
			   @CustomerCompanyID	= CompanyID	
			FROM CustTable 
		WHERE ID = (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')

		SELECT @CustomerLanguageID = LanguageID 
			FROM GenUsers
		WHERE ID = @UserID 
		  AND UserReferenceTypeID = 'Customers'
	
		IF ISNULL(@CustID, 0)  = 0
		BEGIN
			IF @LanguageID = 1 
			BEGIN
				SET @ErrorMassege	= 'User is not Registered as a Customer,  Please Contact The Support Team'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMassege	= 'المستخدم غير مسجل كعميل . الرجاء التواصل مع فريق الدعم'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
		END	
		
		SELECT @ActiveCustID = ID			
			FROM CustTable 
		WHERE ID = (SELECT ReferenceID FROM GenUsers WHERE ID = @UserID AND UserReferenceTypeID = 'Customers')
		AND AccountStatusID <> 'InActive'
	
		IF ISNULL(@ActiveCustID, 0)  = 0
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMassege	= 'Customer is not Active, Please Contact The Support Team'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMassege	= 'العميل غير نشط. الرجاء التواصل مع فريق الدعم'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
		END

		SELECT @ActiveUserID = ID			
			FROM GenUsers 
		WHERE ID = @UserID
		  AND UserReferenceTypeID = 'Customers'
		  AND ISNULL(Active,0) = 1
	
		IF ISNULL(@ActiveUserID, 0)  = 0
		BEGIN
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMassege	= 'User is not Active, Please Contact The Support Team'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMassege	= 'المستخدم غير نشط . الرجاء التواصل مع فريق الدعم '
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
		END
		--- ######### CHECK PASSWORD ##########
		SELECT @UserPassword = Password 
			FROM GenUsers
		WHERE ID					= @UserID	
		  AND UserReferenceTypeID	= 'Customers'

		SELECT @TIME = CONVERT(VARCHAR(8),GETDATE(),108)

		IF @UserPassword <> @Password 
		BEGIN
			INSERT INTO GenUserLogs
			(  Status	, GenUserID	, ApplicationSource		, AppID			, LogInTime		, LogInNote, LogOutTime, TriedPassword)
			VALUES 
			( 'LogIn'	, @UserID			, 'TrioPlaza'			, NULL			, @TIME			, NULL		, NULL		, @Password			) 
			
			IF @LanguageID = 1
			BEGIN
				SET @ErrorMassege	= 'Password is not Correct ...'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
			IF @LanguageID = 2
			BEGIN
				SET @ErrorMassege	= '...كلمة المرور غير صحيحة'
				RAISERROR( @ErrorMassege , 18 , 1)
				RETURN
			END
		END
		
		ELSE 
			BEGIN
			INSERT INTO GenUserLogs
			(  Status	, GenUserID		, ApplicationSource		, AppID			, LogInTime		, LogInNote, LogOutTime, TriedPassword)
			VALUES 
			( 'LogIn'	, @UserID				, 'TrioPlaza'			, NULL			, @TIME			, NULL		, NULL		, NULL			)

		END
		
		SET @ReturnedValue = 'UserID:' + convert(varchar, @UserID)+ ';' +'UserName:' + convert(varchar, @UserName) + ';'+ 'UserCompanyID:' + convert(varchar, @CustomerCompanyID) 
							+ ';' + 'UserLanguageID:'+ convert(varchar, ISNULL(@CustomerLanguageID,'')) 
		SELECT @ReturnedValue 
		RETURN
	END
	IF ISNULL(@UserID, 0) =  0
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege	= 'User is not registered...'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
		IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege	= 'المستخدم غير مسجل من قبل. يرجى تسجيل الدخول'
			RAISERROR( @ErrorMassege , 18 , 1)
			RETURN
		END
	END	
END


-- SQL_STORED_PROCEDURE API_UserSignOut

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_UserSignOut]	
	 @CompanyID		INT, @UserID	INT
AS
BEGIN
	DECLARE @TIME				DATETIME



	SELECT @TIME = CONVERT(VARCHAR(8),GETDATE(),108)

	INSERT INTO GenUserLogs
		(  Status	, GenUserID		, ApplicationSource		, AppID			, LogInTime		, LogInNote, LogOutTime, TriedPassword)
		VALUES 
		( 'LogOut'	, @UserID		, 'TrioPlaza'			, NULL			, @TIME			, NULL		, NULL		, NULL			) 

	 
END



-- SQL_STORED_PROCEDURE API_UserSignUp

-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_UserSignUp]	
	 @CompanyID						INT		
	,@UserName						varchar(255) 
    ,@Email							varchar(255)
	,@Mobile						varchar(30)		 
	,@Password						varchar(30)		 
	,@LanguageID					INT
    ,@DateOfBirth					DATETIME
	,@Gender						varchar(10)	
AS
BEGIN
	DECLARE @UserID					INT					DECLARE @UserGroupID		INT		
	DECLARE @UserType			VARCHAR(250)		
	DECLARE @CustGroupID		INT					DECLARE @VendGroupID		INT		
	DECLARE @CustMainID			INT					DECLARE @VendMainID			INT	
	DECLARE @ApplicationID		INT
	DECLARE @Source				VARCHAR(255)
	DECLARE @ErrorMessage		VARCHAR(250)
	DECLARE @CountID			INT

	SET @CustGroupID = 8
	SET @CountID = 0
	SET @Source = 'TrioPlaza'

	---##### CHECK IF THE USER IS ALREADY EXIST ######
	SELECT @CountID = COUNT(ID)
		FROM  GenUsers
	WHERE Email		= @Email	
	OR	  Mobile	= @Mobile

	IF @CountID > 0
	BEGIN 
		IF @LanguageID = 1
		BEGIN	
			SET @ErrorMessage	= 'You Already Registered'
			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN
		END
		IF @LanguageID = 2
		BEGIN	
			SET @ErrorMessage	= 'انت مسجل من قبل كمستخدم'
			RAISERROR( @ErrorMessage , 18 , 1)
			RETURN
		END

	END

	-------GENDER 
	IF @Gender = 'Female'
	BEGIN
		SET @Gender = 10
	END
	ELSE 
	BEGIN
		SET @Gender = 9
	END
	-- ####### INSERT CUSTOMER FOR THE USER ########
	IF @Source = 'TrioPlaza'
	BEGIN

	INSERT INTO CustTable			
		(	CompanyID				, Code						, CustGroupID					, AccountStatusID			,
			DescriptionEn			, CustUserID				, CustPostingProfileID			, PaymentTermID				, 								
			ReceiptMethodID			, IgnoreCreditLimit			, AllowInvoicesTransactions		, AllowReceiptsTransactions	, 				
			AllowOverdue			, Tel						, Email							, 
			TaxGroupID				, CreatedDate				, CreatedUser					)
	SELECT		
			@CompanyID				, '****'					, @CustGroupID					, 'Created'					,
			@UserName				, NULL						, CustPostingProfileID			, PaymentTermID				,
			ReceiptMethodID			, IgnoreCreditLimit			, AllowInvoicesTransactions		, AllowReceiptsTransactions	,										
			AllowOverdue			, @Mobile					, @Email						,				
			TaxGroupID				, GETDATE()					, 1
		FROM CustGroups 
	WHERE ID = @CustGroupID

		SET @CustMainID = SCOPE_IDENTITY()

		EXECUTE CustTable_Create		NULL	, @CustMainID	, @CompanyID	, 1		, @LanguageID
		EXECUTE CustTable_FinalApprove	NULL	, @CustMainID	, @CompanyID	, 1		, @LanguageID

		-- ##### CREATE LOYALITY CARD - IF NOT EXIST  ####
		EXEC CustTable_LoyaltyCards NULL, @CustMainID, @CompanyID ,@UserID ,@LanguageID

	End
	-- ####### INSERT THE USER ########
	INSERT INTO GenUsers
      ( CompanyID	, Active	, UserName	, NationalityID, DateOfBirth	, GenderID, Email, Mobile, Password, CreatedDate, CreatedSource, Note	, ReferenceID	)

	VALUES 
	  ( @CompanyID	, 1			, @UserName	, NULL			, @DateOfBirth	, @Gender, @Email, @Mobile, @Password, GETDATE(), 'TrioPlaza'	, NULL	, @CustMainID)				
							
	SET @UserID = SCOPE_IDENTITY () 

	

	---###### RETURN THE UserID INTO API ######
	IF ISNULL(@UserID, 0) > 0
	BEGIN

		SELECT CONVERT(VARCHAR , @UserID)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE API_UserSOS


-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[API_UserSOS] 
	 @CompanyID INT, @LanguageID INT,  @UserID	INT, @BranchID	INT, @DeviceID	INT 
AS
BEGIN
	DECLARE @UserStatusID				VARCHAR(20)
	DECLARE @AccountStatusID			VARCHAR(20)
	DECLARE @ErrorMassege				VARCHAR(200)
	DECLARE @ExpiryDate					DATETIME
	DECLARE @Date						DATETIME
	DECLARE @NumberOfUsers				INT
	DECLARE @CountOfUsers				INT
	DECLARE @UserCount					INT
	DECLARE @AccountID					INT
	DECLARE @NewUserID					INT

	SET @Date = GETDATE()

---##### Fetch Account Data from Admin User ###### 
	SELECT @UserStatusID	= AU.StatusID		,
		   @AccountStatusID	= A.StatusID		,
		   @ExpiryDate		= ExpiryDate		,
		   @NumberOfUsers	= A.NumberOfUsers	,
		   @AccountID		= A.ID
		FROM AccountUsers AU
			LEFT JOIN Accounts A ON A.ID = AU.AccountID
	WHERE  AU.ID = @UserID


--- ############### CHECK  Account VALIDATION  #############
------ VALIDATION(1): CHECK IF ACCOUNT ACTIVE ------ 
	IF @AccountStatusID <> 'Active' 
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Not Active, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة غير فعال ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
------ VALIDATION(2):  CHECK IF ACCOUNT Expired ------
	IF CONVERT(DATE,@ExpiryDate) < @DATE
	BEGIN
		IF @LanguageID = 1
		BEGIN
			SET @ErrorMassege = 'Your Manager Account is Expired, Please contact The Administration Team'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
		ELSE IF @LanguageID = 2
		BEGIN
			SET @ErrorMassege = 'الحساب الرئيسي المرتبط بالادارة  منتهي الصلاحية ، يرجى الاتصال بفريق الإدارة'
			RAISERROR(@ErrorMassege , 18 , 2)
			RETURN
		END
	END
---- ######### INSERT AT User Logs #########
	SET @DATE = GETDATE()

	INSERT INTO AccountUserSOS
	( CompanyID, AccountID, BranchID, UserID, Date )
	VALUES 
	(@CompanyID , @AccountID, @BranchID , @UserID , @DATE )

END


### SQL_STORED_PROCEDURE dbo.API_VisitedProducts 

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[API_VisitedProducts ]	@CompanyID INT, @LanguageID	INT, @UserID INT,  @ProductID INT
AS
BEGIN
	DECLARE @DescriptionEn						VARCHAR(50)
	DECLARE @DescriptionAr						VARCHAR(50)
	DECLARE @Date								DATETIME
	DECLARE @CountVisitedProduct				INT
	DECLARE @NumberOfVisited					INT

	SELECT @DescriptionEn	 = DescriptionEn , 
		   @DescriptionAr	 = DescriptionAr
		FROM InvProducts
	WHERE ID = @ProductID

	SET @Date					= GETDATE()
	SET @CountVisitedProduct	= 0

	IF @UserID > 0 
	BEGIN
		SELECT @CountVisitedProduct = COUNT(ID)
			FROM InvUserProducts 
		WHERE ProductID = @ProductID 
		AND CustUserID  = @UserID
		AND CompanyID	= @CompanyID
		AND Type		= 'Visit'

		IF @CountVisitedProduct = 0 
		BEGIN
			INSERT INTO InvUserProducts 
			( CompanyID		, DescriptionEn		, DescriptionAr		, Type		, CustUserID	, ProductID		, NumberOfVisited  , CreatedDate	)
			VALUES 
			( @CompanyID	, @DescriptionEn	, @DescriptionAr	,'Visit'	, @UserID		 , @ProductID	, 1					, @Date			)
		END
		ELSE IF @CountVisitedProduct > 0 
		BEGIN
			SELECT @NumberOfVisited = NumberOfVisited
				FROM InvUserProducts 
			WHERE ProductID = @ProductID 
			AND CustUserID  = @UserID
			AND Type		= 'Visit'
			AND CompanyID	= @CompanyID

			UPDATE InvUserProducts
				SET NumberOfVisited = ISNULL(@NumberOfVisited,0) + 1 
			WHERE ProductID = @ProductID
			AND CustUserID	= @UserID
			AND CompanyID	= @CompanyID
			AND Type		= 'Visit'
		END
	END

END



-- SQL_STORED_PROCEDURE DashboardProfitAndLoss_Create

-- ============================================= 
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[DashboardProfitAndLoss_Create] 
	@MenuID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DELETE FROM LedgerYearlyProfitAndLossTemp
	--Revenu
	SELECT MONTH(AJ.VoucherDate) MonthID, FORMAT(AJ.VoucherDate, 'MMMM') as Month, (SUM(AJT.MainCurrencyCredit) - SUM(AJT.MainCurrencyDebit)) as Revenue
	INTO #Revenue
	FROM AccountJournalTrans AJT
	INNER JOIN AccountJournals AJ ON AJ.ID = AJT.AccountJournalID
	WHERE   AJT.LedgerComplexCode LIKE '3-%'
	AND	AJ.JournalStatusID = 'Posted'
	AND	ISNULL(AJT.Closing,0) = 0
	AND         ISNULL(AJT.Opening,0) = 0
	AND YEAR (AJ.VoucherDate ) =  YEAR (GETDATE() ) 
	group by  FORMAT(AJ.VoucherDate, 'MMMM'), MONTH(AJ.VoucherDate)

	--Exp
	SELECT MONTH(AJ.VoucherDate) MonthID, FORMAT(AJ.VoucherDate, 'MMMM') as Month, ABS(SUM(AJT.MainCurrencyDebit) - SUM(AJT.MainCurrencyCredit)) as Expense
	INTO #Expense
	FROM AccountJournalTrans AJT
	INNER JOIN AccountJournals AJ ON AJ.ID = AJT.AccountJournalID
	WHERE   AJT.LedgerComplexCode LIKE '4-%'
	AND	AJ.JournalStatusID = 'Posted'
	AND	ISNULL(AJT.Closing,0) = 0
	AND         ISNULL(AJT.Opening,0) = 0
	AND YEAR (AJ.VoucherDate ) =  YEAR (GETDATE() ) 
	group by  FORMAT(AJ.VoucherDate, 'MMMM'), MONTH(AJ.VoucherDate)

	INSERT INTO LedgerYearlyProfitAndLossTemp (MonthID, Month, Revenue, Expense, PL)
	SELECT	R.MonthID, R.Month , R.Revenue, E.Expense, ROUND((R.Revenue- E.Expense), 2) as PL
	FROM #Revenue R
	INNER JOIN #Expense E ON R.Month = E.Month
	ORDER BY MonthID


	DROP TABLE #Revenue
	DROP TABLE #Expense

END




-- SQL_STORED_PROCEDURE DashboardProfitAndLossPreviuosYear_Create

-- ============================================= 
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[DashboardProfitAndLossPreviuosYear_Create] 
	@MenuID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DELETE FROM DashboardProfitAndLossPreviuosYear
	--Revenu
	SELECT MONTH(AJ.VoucherDate) MonthID, FORMAT(AJ.VoucherDate, 'MMMM') as Month, (SUM(AJT.MainCurrencyCredit) - SUM(AJT.MainCurrencyDebit)) as Revenue
	INTO #RevenuePreviuosYaer
	FROM AccountJournalTrans AJT
	INNER JOIN AccountJournals AJ ON AJ.ID = AJT.AccountJournalID
	WHERE   AJT.LedgerComplexCode LIKE '3-%'
	AND	AJ.JournalStatusID = 'Posted'
	AND	ISNULL(AJT.Closing,0) = 0
	AND         ISNULL(AJT.Opening,0) = 0
	AND YEAR (AJ.VoucherDate ) =  (YEAR (GETDATE() ) - 1)
	group by  FORMAT(AJ.VoucherDate, 'MMMM'), MONTH(AJ.VoucherDate)

	--Exp
	SELECT MONTH(AJ.VoucherDate) MonthID, FORMAT(AJ.VoucherDate, 'MMMM') as Month, ABS(SUM(AJT.MainCurrencyDebit) - SUM(AJT.MainCurrencyCredit)) as Expense
	INTO #ExpensePreviuosYaer
	FROM AccountJournalTrans AJT
	INNER JOIN AccountJournals AJ ON AJ.ID = AJT.AccountJournalID
	WHERE   AJT.LedgerComplexCode LIKE '4-%'
	AND	AJ.JournalStatusID = 'Posted'
	AND	ISNULL(AJT.Closing,0) = 0
	AND         ISNULL(AJT.Opening,0) = 0
	AND YEAR (AJ.VoucherDate ) =  (YEAR (GETDATE() ) - 1) 
	group by  FORMAT(AJ.VoucherDate, 'MMMM'), MONTH(AJ.VoucherDate)

	INSERT INTO DashboardProfitAndLossPreviuosYear (MonthID, Month, Revenue, Expense, PL)
	SELECT	R.MonthID, R.Month , R.Revenue, E.Expense, ROUND((R.Revenue- E.Expense), 2) as PL
	FROM #RevenuePreviuosYaer R
	INNER JOIN #ExpensePreviuosYaer E ON R.Month = E.Month
	ORDER BY MonthID


	DROP TABLE #RevenuePreviuosYaer
	DROP TABLE #ExpensePreviuosYaer

END




-- SQL_STORED_PROCEDURE SysAPI_Publish
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysAPI_Publish] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @APIName			NVARCHAR(255)
	DECLARE @Count				INT
	DECLARE @AppID				INT
	DECLARE @ApplicationID		INT
	DECLARE @ErrorMessage		VARCHAR(250) 
	DECLARE @Active				BIT

	SELECT  @APIName	= APIName	,
			@Active		= Active	,
			@AppID		= AppID
		FROM SysAPIs
	WHERE ID = @ID

	SELECT @Count = COUNT(ID)
		FROM TrioERP.DBO.TrioAPIs
	WHERE ApiName	= @APIName
	   OR AppID		= @AppID

	IF @Count = 0 
	BEGIN 
		
		SELECT @ApplicationID = ID 
			FROM TrioERP.DBO.TrioApplications  
		WHERE DBName = DB_NAME()

		INSERT INTO TrioERP.DBO.TrioAPIs
			(ApiName	, AppID,	      ApplicationID		, CompanyID	)
		VALUES
			(@APIName	, @ApplicationID, @ApplicationID	, @CompanyID)

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Sorry! This API Alraedy Puplished'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'عذراُ! تم نشره'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
		
	END

	UPDATE SysAPIs
		SET Active = 1
	WHERE ID = @ID
		
END


-- SQL_STORED_PROCEDURE SysOtpLogs_CreateAutomatic
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE  [dbo].[SysOtpLogs_CreateAutomatic]
	 @CompanyID					INT				, @LogStatusID				VARCHAR(50)		, @ReferenceTableName		VARCHAR(50)		,
	 @ReferenceRecordID			INT				, @ReferenceUserType		VARCHAR(50)		, @ReferenceUserName		VARCHAR(200)	,
	 @ReferenceUserID			INT				, @LogDate					DATETIME		, @ReferenceUserMobile		VARCHAR(50)		,
	 @SentSMSCode				VARCHAR(100)	, @ReferenceUserEmail		VARCHAR(100)	, @SentEmailCode			VARCHAR(100)	,
	 @ReferenceCreatedUserID	INT				, @ReferenceCreatedUserName	VARCHAR(50)
AS
BEGIN

	INSERT INTO SysOtpLogs
		(  CompanyID			, LogStatusID		, ReferenceTableName		, ReferenceRecordID			, ReferenceUserType		,
		   ReferenceUserName	, ReferenceUserID	, LogDate					, ReferenceUserMobile		, SentSMSCode			,
		   ReferenceUserEmail	, SentEmailCode		, ReferenceCreatedUserName	, ReferenceCreatedUserID	)
	VALUES
		(  @CompanyID			, @LogStatusID		, @ReferenceTableName		, @ReferenceRecordID		, @ReferenceUserType	,
		   @ReferenceUserName	, @ReferenceUserID	, @LogDate					, @ReferenceUserMobile		, @SentSMSCode			,
		   @ReferenceUserEmail	, @SentEmailCode	, @ReferenceCreatedUserName	, @ReferenceCreatedUserID	)

END



-- SQL_STORED_PROCEDURE SysParseJSON_Test
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysParseJSON_Test]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE	@ReturnedWebResult		VARCHAR(max)
	DECLARE	@Value1					VARCHAR(50)

	SELECT	@ReturnedWebResult	= ReturnedWebResult				
		FROM SysActionLogs		
	WHERE MenuID = @MenuID and RecordID = @ID  and ActionID = 63

   -- Select specific data from the SysParseJSON
	Select @Value1 = 'The user''s country is: ' + StringValue From SysParseJSON (@ReturnedWebResult) where Name = 'city'--country_name'

	update DevTestScreen set DescriptionEn = @Value1 
	where ID = @ID
END



-- SQL_STORED_PROCEDURE SysParseJSON_TestNationalID
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysParseJSON_TestNationalID]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE	@ReturnedWebResult		VARCHAR(max)
	DECLARE	@Value1					VARCHAR(50)
	DECLARE	@Value2 				VARCHAR(50)
	DECLARE	@Value3 				int

	SELECT	@ReturnedWebResult	= ReturnedWebResult				
		FROM SysActionLogs		
	WHERE MenuID = @MenuID and RecordID = @ID  and ActionID = 68

   -- Select specific data from the SysParseJSON
	Select @Value1 =  StringValue From SysParseJSON (@ReturnedWebResult) where Name = 'FullNameEn'--country_name'
	Select @Value2 =  StringValue From SysParseJSON (@ReturnedWebResult) where Name = 'FullNameAr'--country_name'
	Select @Value3 =  StringValue From SysParseJSON (@ReturnedWebResult) where Name = 'PositionID'--country_name'

	update DevTestScreen 
		set DescriptionEn = @Value1,DescriptionAr = @Value2, PositionID = @Value3
	where ID = @ID
END



-- SQL_STORED_PROCEDURE SysSequenceMissing_Create
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE[dbo].[SysSequenceMissing_Create]
	@SequenceID			INT					, @SequenceMask				VARCHAR(250) OUTPUT	,
	@ActionType			VARCHAR(50)			,
	@ReferenceTableName	VARCHAR(100)		, @ReferenceTableRecordID	INT					,
	@CompanyID			INT					, @Date						DATE				, 
	@ErrorMessage		VARCHAR(250) OUTPUT
AS
BEGIN
	
	DECLARE @PreviousSequenceID		INT				DECLARE @SequenceMissingID			INT

	DECLARE @PreviousDate			DATE
	
	DECLARE	@ErrorMessage_Log		VARCHAR(250)

	SET @ErrorMessage = 'OK'

	IF @Date IS NULL
	BEGIN
		SET @ErrorMessage = 'Transaction Date should be fill'
	END

	IF ISNULL(@CompanyID , 0) = 0 
	BEGIN
		SET @ErrorMessage = @ErrorMessage + ' - Company ID Is Null'
	END

	IF @ActionType = 'Received' AND @SequenceMask IS NOT NULL
	BEGIN

		SELECT	@PreviousSequenceID	= SequenceID	,
				@PreviousDate		= Date
			FROM SysSequenceLogs
		WHERE CurrentMask = @SequenceMask

		IF @PreviousSequenceID <> @SequenceID
		BEGIN
			SET @ErrorMessage = @ErrorMessage + ' - Sequence ID Not equal Previous Sequence ID'
		END

		INSERT INTO SysSequenceMissing
			(CompanyID	, SequenceID	, MissingMask	, PreviousDate	, Date	, ReferenceTableName	, ReferenceTableRecordID)
		VALUES 
			(@CompanyID	, @SequenceID	, @SequenceMask	, @PreviousDate	, @Date	, @ReferenceTableName	, @ReferenceTableRecordID)

		SET @SequenceMask = NULL

	END

	ELSE IF @ActionType = 'Issued'
	BEGIN
		
		SET @SequenceMask = NULL

		SELECT	TOP 1 
				@SequenceMask		= MissingMask	,
				@SequenceMissingID	= ID
			FROM SysSequenceMissing
		WHERE SequenceID = @SequenceID
				
		ORDER BY MissingMask

		DELETE FROM SysSequenceMissing
			WHERE ID = @SequenceMissingID

	END

	SET @ErrorMessage_Log = @ErrorMessage
	
	IF @ErrorMessage_Log = 'OK'
		SET @ErrorMessage_Log = NULL

END


-- SQL_STORED_PROCEDURE SysSequences_GenerateSequence_NEW
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE PROCEDURE[dbo].[SysSequences_GenerateSequence_NEW]
	@SequenceID			INT					, @Date						DATE				,
	@Empty1				INT					, @Empty2					INT					,
	@Empty3				INT					, @Empty4					INT					,
	@Empty5				INT					, @Empty6					INT					,
	@Empty7				INT					, @Empty8					INT					,
	@ReferenceTableName	VARCHAR(250)		, @ReferenceTableRecordID	INT					,
	@SequenceMask		VARCHAR(250) OUTPUT	, @NewNextSequence			BIT					,
	@CompanyID			INT					, @ErrorMessage				VARCHAR(250) OUTPUT
AS 
BEGIN
	
	DECLARE	@DateControl		BIT				DECLARE	@LastDate			DATE				
	
	DECLARE @Prefix				VARCHAR(50)		DECLARE @NumberLength		INT
	
	DECLARE @CompanyFlag		BIT				DECLARE @CompanySeparator	VARCHAR(50)
	DECLARE @CompanyPrefix		VARCHAR(250)

	DECLARE @YearFlag			BIT				DECLARE @YearSeparator		VARCHAR(50)
	DECLARE @MonthFlag			BIT				DECLARE @MonthSeparator		VARCHAR(50)
	
	DECLARE @NextSequence		INT				DECLARE @SequenceNo			VARCHAR(50)
	DECLARE	@NextsSeqType		VARCHAR(50)		
	
	DECLARE	@Year				INT				DECLARE @Month				INT
	DECLARE	@Year_V				VARCHAR(4)		DECLARE @Month_V			VARCHAR(2)

	DECLARE	@PreviousSequence	INT				
	DECLARE	@PreviousMask		VARCHAR(50)		DECLARE	@CurrentMask		VARCHAR(50)
	DECLARE @TransCount			INT

	DECLARE	@Note				VARCHAR(250)	DECLARE	@ErrorMessage_Log	VARCHAR(250)

	SET @Date = CONVERT(DATE , @Date)

	IF @Date IS NOT NULL
	BEGIN

		SET @Month = MONTH(@Date)
		
		IF @Month > 0 AND @Month < 10
			SET @Month_V = '0' + CONVERT(VARCHAR(1) , @Month)
		ELSE
			SET @Month_V = CONVERT(VARCHAR(2) , @Month)

		SET @Year	= YEAR(@Date)
		SET @Year_V	= CONVERT(VARCHAR(4) , @Year)
		
		SET @ErrorMessage = 'OK'

		SELECT	@NextsSeqType	= NextsSeqType				,
				@CompanyFlag	= ISNULL(CompanyFlag , 0)	,
				@DateControl	= ISNULL(DateControl , 0)
			FROM SysSequences
		WHERE ID = @SequenceID
		
		IF @CompanyFlag = 0
			SET @CompanyID = 1

		SELECT @CompanyPrefix = CompanyPrefix
			FROM Sys_CompanyInfo
		WHERE ID = ISNULL(@CompanyID , 1)

		SET @TransCount = 0

		SELECT @TransCount = ID
			FROM LedgerPeriodYears
		WHERE @Date		>= CONVERT(DATE , StartPeriodDate	)
		  AND @Date		<= CONVERT(DATE , EndPeriodDate		)
		  AND CompanyID	= @CompanyID

		IF ISNULL(@TransCount , 0) = 0
		BEGIN

			SET @ErrorMessage = 'Fiscal Year is not defind - Year : ' + CONVERT(VARCHAR , @Year)

		END

		ELSE IF @NextsSeqType IS NULL
		BEGIN

			SET @ErrorMessage = 'Next Sequences Type Error'

		END

		ELSE IF @NextsSeqType = 'Monthly'
		BEGIN

			SELECT	@Prefix				= ISNULL(Prefix	, '')		,
					@NumberLength		= NumberLength				,
					@NextSequence		= ISNULL(NextSequence , 1)	,
					@CompanyFlag		= CompanyFlag				,
					@CompanySeparator	= CompanySeparator			,
					@YearFlag			= YearFlag					,
					@YearSeparator		= YearSeparator				,
					@MonthFlag			= MonthFlag					,
					@MonthSeparator		= MonthSeparator			,
					@PreviousMask		= LastMask					,
					@LastDate			= LastDate
				FROM SysSequencesMonth
			WHERE SequenceID	= @SequenceID
			  AND Year			= @Year
			  AND Month			= @Month
			  AND CompanyID		= @CompanyID

		END
		ELSE IF @NextsSeqType = 'Yearly'
		BEGIN

			SELECT	@Prefix				= ISNULL(Prefix	, '')		,
					@NumberLength		= NumberLength				,
					@NextSequence		= ISNULL(NextSequence , 1)	,
					@CompanyFlag		= CompanyFlag				,
					@CompanySeparator	= CompanySeparator			,
					@YearFlag			= YearFlag					,
					@YearSeparator		= YearSeparator				,
					@MonthFlag			= MonthFlag					,
					@MonthSeparator		= MonthSeparator			,
					@PreviousMask		= LastMask					,
					@LastDate			= LastDate
				FROM SysSequencesYear
			WHERE SequenceID	= @SequenceID
			  AND Year			= @Year
			  AND CompanyID		= @CompanyID

		END
		ELSE IF @NextsSeqType = 'Continues'
		BEGIN

			SELECT	@Prefix				= ISNULL(Prefix	, '')		,
					@NumberLength		= NumberLength				, 
					@NextSequence		= ISNULL(NextSequence , 1)	, 
					@CompanyFlag		= CompanyFlag				,
					@CompanySeparator	= CompanySeparator			,
					@YearFlag			= YearFlag					,
					@YearSeparator		= YearSeparator				,
					@MonthFlag			= MonthFlag					,
					@MonthSeparator		= MonthSeparator			,
					@PreviousMask		= LastMask					,
					@LastDate			= LastDate
				FROM SysSequences
			WHERE ID = @SequenceID

			IF @CompanyFlag = 1
			BEGIN

				SELECT	@NextSequence	= ISNULL(NextSequence , 1)	,
						@LastDate		= LastDate
					FROM SysSequenceCompanies
				WHERE SequenceID	= @SequenceID
				  AND CompanyID		= @CompanyID

			END

		END

		IF @ErrorMessage = 'OK' AND ISNULL(@NextSequence , 0) = 0
		BEGIN

			SET @ErrorMessage = ' Next Sequences Equal 0 or IS NULL '

		END

		ELSE IF @ErrorMessage = 'OK' AND LEN(@NextSequence) > @NumberLength
		BEGIN

			SET @ErrorMessage = CONVERT(VARCHAR(20) , LEN(@NextSequence))					+
								' : Next Sequence Is Grater Than Number Length, In Seq ID: '+
								CONVERT(VARCHAR(20) , LEN(@SequenceID)) 
		END
		
		ELSE IF @ErrorMessage = 'OK' AND  @DateControl = 1 AND ISNULL(@LastDate , @Date) > @Date
		BEGIN

			SET @ErrorMessage = 'Last date is greater than transaction date, In Seq ID: '	+
								CONVERT(VARCHAR(20) , LEN(@SequenceID)) 
		END
		
		ELSE IF @ErrorMessage = 'OK'
		BEGIN

			SET @SequenceNo			=  RIGHT('000000000'+ CONVERT(VARCHAR(20), @NextSequence),@NumberLength)
			SET @PreviousSequence	= @NextSequence
			SET @NextSequence		= @NextSequence + 1

			SET @SequenceMask = ISNULL(@Prefix , '')
			
			IF ISNULL(@CompanyFlag , 0) = 1
				SET @SequenceMask	= @SequenceMask + @CompanyPrefix + ISNULL(@CompanySeparator , '-')
			
			IF(ISNULL(@MonthFlag , 0) = 1)
				SET @SequenceMask	= @SequenceMask + @Month_V + ISNULL(@MonthSeparator , '')
				
			IF(ISNULL(@YearFlag  , 0) = 1)
				SET @SequenceMask	= @SequenceMask + @Year_V  + ISNULL(@YearSeparator , '')
			
			SET @SequenceMask	= @SequenceMask + @SequenceNo

		END
				
		--IF(@ErrorMessage = 'OK' AND @NewNextSequence = 1)
		BEGIN

			UPDATE SysSequences
				SET	NextSequence				= @NextSequence				,--ISNULL(NextSequence , 0) + 1 ,
					LastMask					= @SequenceMask				,
					LastDate					= @Date						,
					LastReferenceTableName		= @ReferenceTableName		,
					LastReferenceTableRecordID	= @ReferenceTableRecordID	,
					LastNote					= @Note
			WHERE ID = @SequenceID
			
			IF @CompanyFlag = 1
			BEGIN

				UPDATE SysSequenceCompanies
					SET NextSequence				= @NextSequence				,--ISNULL(NextSequence , 0) + 1 ,
						LastMask					= @SequenceMask				,
						LastDate					= @Date						,
						LastReferenceTableName		= @ReferenceTableName		,
						LastReferenceTableRecordID	= @ReferenceTableRecordID	,
						LastNote					= @Note
				WHERE SequenceID	= @SequenceID
				  AND CompanyID		= @CompanyID

			END

			UPDATE SysSequencesYear
				SET	NextSequence				= @NextSequence				,--ISNULL(NextSequence , 0) + 1 ,
					LastMask					= @SequenceMask				,
					LastDate					= @Date						,
					LastReferenceTableName		= @ReferenceTableName		,
					LastReferenceTableRecordID	= @ReferenceTableRecordID	,
					LastNote					= @Note
			WHERE SequenceID	= @SequenceID
			  AND YEAR			= @Year
			  AND CompanyID		= @CompanyID

			UPDATE SysSequencesMonth
				SET	NextSequence				= @NextSequence				,--ISNULL(NextSequence , 0) + 1 ,
					LastMask					= @SequenceMask				,
					LastDate					= @Date						,
					LastReferenceTableName		= @ReferenceTableName		,
					LastReferenceTableRecordID	= @ReferenceTableRecordID	,
					LastNote					= @Note
			WHERE SequenceID	= @SequenceID
			  AND YEAR			= @Year
			  AND MONTH			= @Month
			  AND CompanyID		= @CompanyID
		END

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Transaction Date should be fill'

	END

	IF ISNULL(@CompanyID , 0)  = 0 
	BEGIN

		SET @ErrorMessage = @ErrorMessage + ' - Company ID Is Null'

	END
	
	IF @ErrorMessage = 'OK' AND (@SequenceMask IS NULL OR @SequenceMask = '')
		SET @ErrorMessage = @ErrorMessage + ' - ' + ISNULL(@SequenceMask , 'N') + ' - Sequence Generated Is NULL'
	
	SET @ErrorMessage_Log = @ErrorMessage
	
	IF @ErrorMessage_Log = 'OK'
		SET @ErrorMessage_Log = NULL

	INSERT INTO SysSequenceLogs
           (SequenceID	, CompanyID	, PreviousSequence	, CurrentSequence	, NextSequence	, PreviousMask	, CurrentMask	, ErrorMessage		, CompanyFlag	, Date)
     VALUES
           (@SequenceID	, @CompanyID, @NewNextSequence	, @PreviousSequence , @NextSequence	, @PreviousMask	, @SequenceMask , @ErrorMessage_Log , @CompanyFlag	, @Date)

END


-- SQL_STORED_PROCEDURE SysUser_Activate
-- =============================================
-- Author:		<MARWA,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysUser_Activate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@ApplicationID			INT
	DECLARE	@ErrorMessage			VARCHAR(250)
	DECLARE	@UserCode				VARCHAR(255)
	DECLARE	@UserName				NVARCHAR(255)
	DECLARE	@Mobile					VARCHAR(255)
	DECLARE	@Address				NVARCHAR(255)
	DECLARE	@Email					VARCHAR(255)
	DECLARE	@TempPassword			NVARCHAR(255)
	DECLARE	@TrioBaseDB				VARCHAR(50)
	
	-- ### (STEP 1:) FETCH USER DATA 
	SELECT @UserCode		 = UserCode			 , 
		   @UserName		 = UserName			 , 
		   @Mobile			 = Mobile			 , 
		   @Address			 = Address			 , 
		   @Email			 = Email			 , 
		   @TempPassword	 = TempPassword	
		FROM SysUser
	WHERE ID = @ID

	-- ### (STEP 5:) CHECK SOME VALIDATIONS
	-- ### ### (1) BE SURE THAT TEMP PASSWORD IS NOT NULL
	IF ISNULL(@TempPassword , '') <> ''
	BEGIN
		
		SET @ErrorMessage = 'Temp Password should be entered'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الرجاء ادخال كلمة المرور المؤقتة الخاصة بالمستخدم'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	-- ### (STEP 2:) FETCH VERSION 4 DB NAME FROM APP PARAMETER 
	SELECT @TrioBaseDB = TrioBaseDB 
		FROM Sys_AppParameters 
	WHERE ID = 1

	-- ### (STEP 3:) INSERT THE USER AT TRIO USERS 
	INSERT INTO TrioUsers
		(ID	, CompanyID	, UserCode	, UserName	, Password		, Email	, Mobile, Address	)
	VALUES
		(@ID	, @CompanyID, @UserCode	, @UserName	, @TempPassword	, @Email, @Mobile, @Address	)

	-- ### (STEP 4:) INSERT THE USER AT Company Users
	INSERT INTO SysUserCompanies
		(CompanyID	, UserID)
	VALUES
		(@CompanyID	, @ID	)

END


-- SQL_STORED_PROCEDURE SysUser_ResetPass
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,25-12-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[SysUser_ResetPass]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Pass			VARCHAR(50)   
	DECLARE @ErrorMessage   VARCHAR(50)

	SELECT @Pass = TempPassword 		
		FROM SysUser
	WHERE ID = @ID

	IF (@ID  NOT IN (SELECT ID FROM TrioERP.dbo.TrioUsers ))
	BEGIN
		
		SET @ErrorMessage = 'User should be activated'

		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب تفعيل المستخدم'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE TrioERP.dbo.TrioUsers
		SET Password = @Pass
	WHERE ID = @ID

END

