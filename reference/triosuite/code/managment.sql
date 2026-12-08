-- SQL_STORED_PROCEDURE ManagAnnouncement_FinalApprove
-- =============================================
-- Author:		<Ahmed,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagAnnouncement_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @SubjectTypeID				INT							DECLARE	@StatusID					VARCHAR(50)
	DECLARE	@DescriptionEn				NVARCHAR(1500)
																	
	DECLARE	@AssignedToUsers			VARCHAR(255)				DECLARE	@AssignedToOrgs				VARCHAR(255)
	DECLARE	@AssignedJobRoles			VARCHAR(255)				DECLARE	@AssignedToUserGroups		VARCHAR(255)
	DECLARE @UserID_Assign				INT							DECLARE @UserGroupsID_Assign		INT
	DECLARE @GroupID_Assign				INT							DECLARE @OrganizationsID_Assign		INT
	DECLARE @HrJobRolsID_Assign			INT							DECLARE @Note						VARCHAR(MAX)
	

	DECLARE @ErrorMessage				VARCHAR(255)

	SELECT  @SubjectTypeID			= SubjectTypeID				, @StatusID				= StatusID					,
			@AssignedToUsers		= AssignedToUsers			, @AssignedJobRoles		= AssignedJobRoles			,
			@AssignedToUserGroups	= AssignedToUserGroups		, @AssignedToOrgs		= AssignedToOrgs			,
			@Note					= Note
		FROM ManagAnnouncements
	WHERE ID = @ID

	IF @StatusID = 'InProcess'
	BEGIN
		
		--## INSERT USERS ####
		SELECT @ID ID , ID UserID INTO #SysUser
			FROM SysUser
		WHERE @AssignedToUsers LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
			OR @AssignedToUsers LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
			OR @AssignedToUsers LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
			OR @AssignedToUsers LIKE			CONVERT(VARCHAR(10) , ID)
			
		IF ISNULL(@AssignedToUsers , '') = ''
			SET @AssignedToUsers = NULL

		SELECT  @ID ID , ID OrgID INTO #HrOrganizations
			FROM HrOrganizations
		WHERE @AssignedToOrgs  LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
			OR @AssignedToOrgs LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
			OR @AssignedToOrgs LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
			OR @AssignedToOrgs LIKE			CONVERT(VARCHAR(10) , ID)

		IF ISNULL(@AssignedToOrgs , '') = ''
			SET @AssignedToOrgs = NULL

		SELECT @ID ID , ID JobRoleID INTO #HrJobRoles
			FROM HrJobRoles
		WHERE @AssignedJobRoles  LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
			OR @AssignedJobRoles LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
			OR @AssignedJobRoles LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
			OR @AssignedJobRoles LIKE			CONVERT(VARCHAR(10) , ID)

		IF ISNULL(@AssignedJobRoles , '') = ''
			SET @AssignedJobRoles = NULL

		SELECT @ID ID , ID UserGroupsID INTO #SysUserGroups
			FROM SysUserGroups
		WHERE @AssignedToUserGroups  LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
			OR @AssignedToUserGroups LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
			OR @AssignedToUserGroups LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
			OR @AssignedToUserGroups LIKE			CONVERT(VARCHAR(10) , ID)
		
		IF ISNULL(@AssignedToUserGroups , '') = ''
			SET @AssignedToUserGroups = NULL

		INSERT INTO ManagAnnouncementUsers
			(	CompanyID	, AnnouncementID	, UserID			, AnnouncementStatusID	, 
				CreatedDate	, SeenDate			, ConfirmationDate	, Note
			)
		SELECT @CompanyID	, @ID				, SU.ID				, 'Created'				, 
				GETDATE()	, NULL				, NULL				, @Note
			FROM HrempTable ET
				INNER JOIN SysUser SU ON SU.ID = ET.UserID
		WHERE (@AssignedToUsers		IS NULL 
				OR SU.ID			IN (SELECT #SysUser.UserID	FROM #SysUser	WHERE ID = @ID	))
		  AND EXISTS (SELECT Pos.ID FROM HrOrgPositions Pos
							WHERE Pos.JobRoleID		= ISNULL(@AssignedJobRoles , Pos.JobRoleID)
							  AND Pos.ID			= ET.PositionID)
		  AND (@AssignedJobRoles		IS NULL
				OR EXISTS (SELECT OP.ID FROM HrOrgPositions OP
								WHERE OP.ID = ET.PositionID
									AND EXISTS(SELECT #HrJobRoles.JobRoleID 
												FROM #HrJobRoles	
												WHERE #HrJobRoles.ID		= @ID
												  AND #HrJobRoles.JobRoleID	= OP.JobRoleID)))
		  AND (@AssignedToUserGroups	IS NULL 
				OR SU.UserGroupID		IN (SELECT #SysUserGroups.UserGroupsID	FROM #SysUserGroups	WHERE ID = @ID	))

		  AND (@AssignedToOrgs			IS NULL 
				OR ET.OrgID				IN (SELECT #HrOrganizations.OrgID	FROM #HrOrganizations	WHERE ID = @ID	))

	 -- AND (@AssignedToOrgs			IS NULL 
		--OR FAT.FAStatusID			IN (SELECT #FAstatus.FAStatusID					FROM #FAstatus			WHERE ID = @ID	))
	 -- AND (@Sites				IS NULL
		--OR FAT.SiteID				IN (SELECT #Sites.SiteID						FROM #Sites				WHERE ID = @ID	))
	 -- AND ( @Stores				IS NULL
		--OR FAT.StoreID				IN (SELECT #Stores.StoreID						FROM #Stores			WHERE ID = @ID	))

		--IF @AssignedToUsers IS NOT NULL 
		--BEGIN 
				
			

			--DECLARE SysUser CURSOR FOR
			--	SELECT	UserID	
			--		FROM #SysUser
			--			WHERE ID = @ID
		
			--OPEN SysUser
			--FETCH NEXT FROM SysUser INTO @UserID_Assign
			--WHILE @@FETCH_STATUS = 0
			--BEGIN

				--INSERT INTO ManagAnnouncementUsers
				--	(	CompanyID	, AnnouncementID	, UserID			, AnnouncementStatusID	, 
				--		CreatedDate	, SeenDate			, ConfirmationDate
				--	)
				--SELECT @CompanyID	, @ID				, @UserID_Assign	, 'Created'				, 
				--		GETDATE()	, NULL				, NULL
				--	FROM ManagAnnouncements
			--	WHERE ID = @ID 

			--	FETCH NEXT FROM SysUser INTO @UserID_Assign
			--END
			--CLOSE SysUser
			--DEALLOCATE SysUser

			--DROP TABLE #SysUser
	
		

		--### INSERT Organizations ####

		--ELSE IF @AssignedToOrgs IS NOT NULL 
		--BEGIN
		
			
			
		--	DECLARE HrOrganizations CURSOR FOR
		--		SELECT	UserId	, OrganizationsID	
		--			FROM #HrEmpTable
		--				WHERE ID = @ID
		
		--	OPEN HrEmpTable
		--	FETCH NEXT FROM HrEmpTable INTO @UserID_Assign , @OrganizationsID_Assign
		--	WHILE @@FETCH_STATUS = 0
		--	BEGIN
				
		--		INSERT INTO ManagAnnouncementUsers
		--			(	CompanyID	, AnnouncementID	, UserID			, AnnouncementStatusID	, 
		--				CreatedDate	, SeenDate			, ConfirmationDate
		--			)
		--		SELECT @CompanyID	, @ID				, @UserID_Assign	, 'Created'		, 
		--				GETDATE()	, NULL				, NULL
		--			FROM ManagAnnouncements
		--		WHERE ID = @ID 

		--		FETCH NEXT FROM HrEmpTable INTO  @OrganizationsID_Assign
		--	END
		--	CLOSE HrEmpTable
		--	DEALLOCATE HrEmpTable

		--	DROP TABLE #HrEmpTable
		
		--END
		--##### INSERT JOB ROles ####

		--ELSE IF @AssignedJobRoles IS NOT NULL 
		--BEGIN 
				
			

		--	DECLARE HrJobRoles CURSOR FOR
		--		SELECT	HrJobRolsID	
		--			FROM #HrJobRoles
		--				WHERE ID = @ID
		
		--	OPEN HrJobRoles
		--	FETCH NEXT FROM HrJobRoles INTO @HrJobRolsID_Assign
		--	WHILE @@FETCH_STATUS = 0
		--	BEGIN

		--		INSERT INTO ManagAnnouncementUsers
		--			(	CompanyID	, AnnouncementID	, UserID				, AnnouncementStatusID	, 
		--				CreatedDate	, SeenDate			, ConfirmationDate
		--			)
		--		SELECT @CompanyID	, @ID				, @HrJobRolsID_Assign	, 'Created'				, 
		--				GETDATE()	, NULL				, NULL
		--			FROM ManagAnnouncements
		--		WHERE ID = @ID 

		--		FETCH NEXT FROM HrJobRoles INTO @HrJobRolsID_Assign
		--	END
		--	CLOSE HrJobRoles
		--	DEALLOCATE HrJobRoles

		--	DROP TABLE #HrJobRoles
	
		--END

		--### INSERT User Groups ###

		--ELSE IF @AssignedToUserGroups IS NOT NULL 
		--BEGIN 
				
			

		--	DECLARE SysUserGroups CURSOR FOR
		--		SELECT	UserGroupsID	
		--			FROM #SysUserGroups
		--				WHERE ID = @ID
		
		--	OPEN SysUserGroups
		--	FETCH NEXT FROM SysUserGroups INTO @UserGroupsID_Assign
		--	WHILE @@FETCH_STATUS = 0
		--	BEGIN

		--		INSERT INTO ManagAnnouncementUsers
		--			(	CompanyID	, AnnouncementID	, UserID				, AnnouncementStatusID	, 
		--				CreatedDate	, SeenDate			, ConfirmationDate
		--			)
		--		SELECT @CompanyID	, @ID				, @UserGroupsID_Assign	, 'Created'				, 
		--				GETDATE()	, NULL				, NULL
		--			FROM ManagAnnouncements
		--		WHERE ID = @ID 

		--		FETCH NEXT FROM SysUserGroups INTO @UserGroupsID_Assign
		--	END
		--	CLOSE SysUserGroups
		--	DEALLOCATE SysUserGroups

		--	DROP TABLE #SysUserGroups
	
		--END

		DROP TABLE #SysUser
		DROP TABLE #HrOrganizations
		DROP TABLE #HrJobRoles
		DROP TABLE #SysUserGroups

		UPDATE ManagAnnouncements
			SET StatusID = 'Approved'	
		WHERE ID = @ID
	END
	ELSE
	BEGIN
		SET @ErrorMessage = 'The status should be InProcess'
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE ManagAnnouncement_FirstApprove
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagAnnouncement_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @SubjectTypeID				INT							DECLARE	@StatusID					VARCHAR(50)
	DECLARE	@DescriptionEn				NVARCHAR(1500)				DECLARE	@WebLink					VARCHAR(255)
	DECLARE	@Note						VARCHAR(MAX)				DECLARE	@AssignedToUserGroups		VARCHAR(255)
	DECLARE	@AssignedToUsers			VARCHAR(255)				DECLARE	@AssignedToOrgs				VARCHAR(255)
	DECLARE	@AssignedJobRoles			VARCHAR(255)				DECLARE @EnforceConfirmation		BIT
	DECLARE @GraceDays					INT

	SELECT  @SubjectTypeID			= SubjectTypeID				,			
			@DescriptionEn			= DescriptionEn				,
			@StatusID				= StatusID					,
			@AssignedToUsers		= AssignedToUsers			,
			@AssignedJobRoles		= AssignedJobRoles			,
			@AssignedToUserGroups	= AssignedToUserGroups		,
			@AssignedToOrgs			= AssignedToOrgs
		FROM ManagAnnouncements
	WHERE ID = @ID

	IF @StatusID = 'Created'
	BEGIN
		UPDATE ManagAnnouncements
			SET StatusID = 'InProcess'	
		WHERE ID = @ID
	END
END


-- SQL_STORED_PROCEDURE ManagAnnouncements_Confirm
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagAnnouncements_Confirm] 
	@MenuID INT  , @ID INT ,@CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @SubjectTypeID				INT							DECLARE	@StatusID					VARCHAR(50)
	DECLARE	@DescriptionEn				NVARCHAR(1500)				DECLARE	@WebLink					VARCHAR(255)
	DECLARE	@Note						VARCHAR(MAX)				DECLARE	@AssignedToUserGroups		VARCHAR(255)
	DECLARE	@AssignedToUsers			VARCHAR(255)				DECLARE	@AssignedToOrgs				VARCHAR(255)
	DECLARE	@AssignedJobRoles			VARCHAR(255)				DECLARE @EnforceConfirmation		BIT
	DECLARE @GraceDays					INT							DECLARE	@CreatedUser				INT
	DECLARE @CreatedDate				DATETIME			

	DECLARE @AnnouncementID				INT							DECLARE	@AnnouncementStatusID		VARCHAR(50)
	DECLARE	@ConfirmationDate			DATETIME					DECLARE @SeenDate					DATETIME
	DECLARE @ErrorMessage				VARCHAR(250)				DECLARE @TransID					INT
	DECLARE @Date						DATETIME

	SELECT  @AnnouncementID			= AnnouncementID			,
			@SeenDate				= SeenDate					,
			@AnnouncementStatusID	= AnnouncementStatusID		
		FROM ManagAnnouncementUsers
	WHERE UserID = @UserID	
	
	SET @Date = (SELECT GETDATE())
	IF @AnnouncementStatusID = 'Seen'
	BEGIN
		UPDATE ManagAnnouncementUsers
			SET AnnouncementStatusID	= 'Confirmed'	,
				ConfirmationDate		=  @Date
		WHERE ID = @ID
	END
END


-- SQL_STORED_PROCEDURE ManagAnnouncements_ConfirmAll
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagAnnouncements_ConfirmAll] 
	@MenuID INT  , @ID INT ,@CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @SubjectTypeID				INT							DECLARE	@StatusID					VARCHAR(50)
	DECLARE	@DescriptionEn				NVARCHAR(1500)				DECLARE	@WebLink					VARCHAR(255)
	DECLARE	@Note						VARCHAR(MAX)				DECLARE	@AssignedToUserGroups		VARCHAR(255)
	DECLARE	@AssignedToUsers			VARCHAR(255)				DECLARE	@AssignedToOrgs				VARCHAR(255)
	DECLARE	@AssignedJobRoles			VARCHAR(255)				DECLARE @EnforceConfirmation		BIT
	DECLARE @GraceDays					INT							DECLARE	@CreatedUser				INT
	DECLARE @CreatedDate				DATETIME			

	DECLARE @AnnouncementID				INT							DECLARE	@AnnouncementStatusID		VARCHAR(50)
	DECLARE	@ConfirmationDate			DATETIME					DECLARE @SeenDate					DATETIME
	DECLARE @ErrorMessage				VARCHAR(250)

	SELECT  @AnnouncementID			= AnnouncementID			,
			@SeenDate				= SeenDate					,
			@AnnouncementStatusID	= AnnouncementStatusID		
		FROM ManagAnnouncementUsers
	WHERE ID = @ID	

	-- Update all Announcements for specific user and only for the Seen records
	Update ManagAnnouncementUsers
		Set AnnouncementStatusID = 'Confirmed'
			Where UserID = @UserID and AnnouncementStatusID = 'Seen'

	--DECLARE ManagAnnouncementUsers CURSOR FOR
	--	SELECT ID 
	--		FROM ManagAnnouncementUsers
	--			WHERE AnnouncementStatusID = 'Seen'
				

	--OPEN ManagAnnouncementUsers
	--FETCH NEXT FROM ManagAnnouncementUsers INTO @ID
					
	--WHILE @@FETCH_STATUS = 0
	--BEGIN
	--	IF @AnnouncementStatusID = 'Seen'
	--	BEGIN
	--		UPDATE ManagAnnouncementUsers
	--			SET AnnouncementStatusID = 'Confirmed'	
	--		WHERE ID = @ID
	--	END
	--FETCH NEXT FROM ManagAnnouncementUsers  INTO @ID
	--END
	
	--CLOSE ManagAnnouncementUsers
	--DEALLOCATE ManagAnnouncementUsers
END


-- SQL_STORED_PROCEDURE ManagAnnouncementUsers_Open
-- =============================================
-- Author:		<Marwa,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagAnnouncementUsers_Open] 
	@MenuID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @SubjectTypeID				INT							DECLARE	@StatusID					VARCHAR(50)
	DECLARE	@DescriptionEn				NVARCHAR(1500)				DECLARE	@WebLink					VARCHAR(255)
	DECLARE	@Note						VARCHAR(MAX)				DECLARE	@AssignedToUserGroups		VARCHAR(255)
	DECLARE	@AssignedToUsers			VARCHAR(255)				DECLARE	@AssignedToOrgs				VARCHAR(255)
	DECLARE	@AssignedJobRoles			VARCHAR(255)				DECLARE @EnforceConfirmation		BIT
	DECLARE @GraceDays					INT							DECLARE	@CreatedUser				INT
	DECLARE @CreatedDate				DATETIME			

	DECLARE @AnnouncementID				INT							DECLARE	@AnnouncementStatusID		VARCHAR(50)
	DECLARE	@ConfirmationDate			DATETIME					DECLARE @SeenDate					DATETIME
	DECLARE @ErrorMessage				VARCHAR(250)


		SELECT  @AnnouncementID			= AnnouncementID		,
				@SeenDate				= SeenDate				,
				@AnnouncementStatusID	= AnnouncementStatusID	
			FROM ManagAnnouncementUsers
		WHERE UserID	 = @UserID
						
		IF @AnnouncementStatusID = 'Created'
		BEGIN
			UPDATE ManagAnnouncementUsers
				SET SeenDate			 = GETDATE() ,
					AnnouncementStatusID = 'Seen'	
			WHERE UserID	 = @UserID
		END
	END



-- SQL_STORED_PROCEDURE ManagEmployees_Open

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagEmployees_Open] 
	@MenuID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@CompanyID_Trans			INT	
	DECLARE @CompanyName				VARCHAR(250)			DECLARE @CompanyNameEn				VARCHAR(250)
	DECLARE @CompanyNameAr				VARCHAR(250)

	DECLARE @PeriodYearID				INT						DECLARE	@UpToDate					DATE
	DECLARE	@FromDate					DATE

	DECLARE	@Customers_Count			INT						DECLARE	@Employees_Count			INT
	DECLARE @EmployeeSalaries			DECIMAL(18,6)			DECLARE @EmployeeSalaries_Temp		DECIMAL(18,6)
	DECLARE @LastSalaryDate				DATE

	DECLARE	@TransCount					INT						DECLARE @ErrorMessage				VARCHAR(250)

	-- ### ### START Calculate ### ###
	DELETE FROM ManagEmployees

	DECLARE	Sys_CompanyInfo CURSOR FOR
		SELECT	ID , DescriptionEn , DescriptionAr
			FROM Sys_CompanyInfo

	OPEN Sys_CompanyInfo

	FETCH NEXT FROM Sys_CompanyInfo INTO @CompanyID_Trans , @CompanyNameEn , @CompanyNameAr
	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		SET @UpToDate	= GETDATE()

		SELECT @PeriodYearID = ID
			FROM LedgerPeriodYears 
		WHERE CONVERT(VARCHAR(4) , @UpToDate ) BETWEEN StartPeriodDate AND EndPeriodDate

		SET @FromDate =  DATEADD(yy, DATEDIFF(yy, 0, @UpToDate), 0)

		IF @LanguageID = 1
			SET @CompanyName = @CompanyNameEn
		ELSE IF @LanguageID = 2
			SET @CompanyName = @CompanyNameAr

		-- ### ### Employees ### ### START
		SET @Employees_Count		= 0

		SELECT @Employees_Count = COUNT(ID)
			FROM HrEmpTable
		WHERE CompanyID		= @CompanyID_Trans
		  AND EmpStatusID	= 'On Duty'

		SET @Employees_Count		= ISNULL(@Employees_Count ,0)
		-- ### ### Employees ### ### END

		-- ### ### Employee Salaries ### ### START
		
		SET @EmployeeSalaries = 0

		SELECT @EmployeeSalaries = SUM(ISNULL(NetPay , 0 ))
			FROM HrPayrollEmp
		WHERE PayrollStatusID				= 'Posted'
			AND FinalClearanceID			IS NULL
			AND CONVERT(DATE ,FromDate	)	>= CONVERT( DATE , @FromDate)
			AND CONVERT(DATE ,ToDate	)	<= CONVERT( DATE , @UpToDate)
			AND CompanyID					= @CompanyID_Trans

		SET @EmployeeSalaries		= ISNULL(@EmployeeSalaries , 0)
		-- ### ### Employee Salaries ### ### END

		-- ### ### Last Salary Date ### ### START
		SET @LastSalaryDate = NULL

		SELECT Top 1 @LastSalaryDate = MAX(ToDate)
			FROM HrPayrollEmp
		WHERE PayrollStatusID			= 'Posted'
		  AND FinalClearanceID			IS NULL
		  AND CONVERT(DATE ,FromDate)	>= CONVERT( DATE , @FromDate)
		  AND CONVERT(DATE ,ToDate	)	<= CONVERT( DATE , @UpToDate)
		  AND CompanyID					= @CompanyID_Trans
		-- ### ### Last Salary Date ### ### END

		INSERT INTO ManagEmployees
			(	CompanyID			, CompanyName		, 
				LedgerPeriodYearID	, UpToDate			, 
				EmployeesCount		, EmployeeSalaries	, LastSalaryDate
			)
		VALUES
			(	@CompanyID_Trans	, @CompanyName		, 
				@PeriodYearID		, GETDATE()			, 
				@Employees_Count	, @EmployeeSalaries	, @LastSalaryDate
			)

		FETCH NEXT FROM Sys_CompanyInfo INTO @CompanyID_Trans , @CompanyNameEn , @CompanyNameAr
	END
	CLOSE Sys_CompanyInfo 
	DEALLOCATE Sys_CompanyInfo

END




-- SQL_STORED_PROCEDURE ManagMeeting_EndMeeting

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManagMeeting _EndMeeting]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
--DECLAR
	DECLARE @DescriptionEn					VARCHAR(250)						DECLARE	@MeetingDate					DATE					
	DECLARE @MeetingStatusID				VARCHAR(50)							
	DECLARE	@DescriptionAr					VARCHAR(250)										
	DECLARE @StartTime						DATETIME							DECLARE @EndTime						DATETIME
----------------------------------------------------
	DECLARE @ErrorMessage					VARCHAR(255)				DECLARE @GetDate					DATE
	DECLARE @Time							DATETIME
	
	SELECT  @DescriptionEn		= DescriptionEn	,											
			@MeetingStatusID	= MeetingStatusID ,			
			@DescriptionAr		= DescriptionAr,			
			@StartTime			= StartTime	,
			@MeetingDate		= MeetingDate ,							
			@EndTime			= EndTime	
		FROM ManagMeetings
	WHERE ID = @ID

	IF @MeetingStatusID = 'Started'
	BEGIN
							----------------------------------------- Update the Status ---------------------------------------------------
		UPDATE ManagMeetings
			SET MeetingStatusID = 'Ended'
		WHERE ID = @ID
		---------------------Insert At Meeting Logs That This User End The Meeting and when! ----------------------
	SET @GetDate = Convert(DATE, getdate())
	SET @Time	 = Convert(TIME, getdate())

	EXECUTE [ManagMeetingLogs _CreateAutomatic] @CompanyID , 'Ended' ,  @UserID , @GetDate , @Time , @ID
	
	END
							---------------------VALIDATION(1) : Check If The User End The Meeting Befor Start It ---------------------------
	ELSE 
	IF @MeetingStatusID = 'Created'
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! You Does Not Start The Meeting ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! لم تبدأ الاجتماع  ' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
		---------------------VALIDATION(2) : Check If The User Start The Meeting Befor End It ---------------------------
	ELSE 
	IF @MeetingStatusID = 'Ended'
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! The Meeting Is Ended ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! الاجتماع انتهى  ' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
END






-- SQL_STORED_PROCEDURE ManagMeeting_JoinMeeting

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManagMeeting _JoinMeeting] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
--------------------------------DECLAR ManagMeetings----------------------------------------
	DECLARE @DescriptionEn					VARCHAR(250)						DECLARE	@MeetingDate					DATE					
	DECLARE @MeetingStatusID				VARCHAR(50)							DECLARE	@DescriptionAr					VARCHAR(250)						
	DECLARE @StartTime						DATETIME							DECLARE @EndTime						DATETIME
	DECLARE @AssignedToTypeID				VARCHAR(50)							DECLARE @ErrorMessage					VARCHAR(255)				
	DECLARE @GetDate						DATE								DECLARE @Time							DATETIME														
	DECLARE @AssignedTo						VARCHAR(MAX)						DECLARE @Note							VARCHAR(MAX)
	
--------------------------------SELECT ManagMeetings -------------------------------------

	SELECT  @DescriptionEn			= DescriptionEn	,											
			@MeetingStatusID		= MeetingStatusID ,			
			@DescriptionAr			= DescriptionAr,			
			@StartTime				= StartTime	,
			@MeetingDate			= MeetingDate ,							
			@EndTime				= EndTime	,
			@AssignedToTypeID		= AssignedToTypeID,
			@AssignedTo				= AssignedTo
		FROM ManagMeetings
	WHERE ID = @ID 

	----------------------------Insert At Meeting Logs That This User Join The Meeting and When !------------------------------
	IF @MeetingStatusID = 'Started'
	BEGIN
	SET @GetDate = Convert(DATE, getdate())
	SET @Time	 = Convert(TIME, getdate())

	EXECUTE [ManagMeetingLogs _CreateAutomatic] @CompanyID , 'Joined' ,  @UserID , @GetDate , @Time , @ID
	END


				
	----------------------------VALIDATION (1) : Check If The Meeting Already End User Can't Join Again ------------------------------
	IF @MeetingStatusID = 'Ended'
	BEGIN
	IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! The Meeting  Is Ended ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! لقد انتهى الاجتماع  ' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE ManagMeeting_StartMeeting

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManagMeeting_StartMeeting]  
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @DescriptionEn					VARCHAR(250)			DECLARE	@MeetingDate					DATETIME					
	DECLARE @MeetingStatusID				VARCHAR(50)				DECLARE	@DescriptionAr					NVARCHAR(250)						
	DECLARE @StartTime						DATETIME				DECLARE @EndTime						DATETIME
	DECLARE @AssignedToTypeID				VARCHAR(50)								
	DECLARE @GetDate						DATE					DECLARE @Time							DATETIME														
	DECLARE @AssignedTo						VARCHAR(250)			DECLARE @Note							NVARCHAR(500)
	
	DECLARE @ErrorMessage					NVARCHAR(255)

--------------------------------SELECT ManagMeetings -------------------------------------

	SELECT  @DescriptionEn			= DescriptionEn	,											
			@MeetingStatusID		= MeetingStatusID ,			
			@DescriptionAr			= DescriptionAr,			
			@StartTime				= StartTime	,
			@MeetingDate			= MeetingDate ,							
			@EndTime				= EndTime	,
			@AssignedToTypeID		= AssignedToTypeID,
			@AssignedTo				= AssignedTo
		FROM ManagMeetings
	WHERE ID = @ID

---------------------------- Feth The Employees  (Insert At ManagMeetingEmployees)------------------------------
	--IF @MeetingStatusID = 'Created'
	--BEGIN 
		
		-- فقط في حالة اذا كانت AssignedTo Editor
		--IF @AssignedToTypeID = 'org'
		--BEGIN
		--	INSERT 
		--	SELECT * FROM HrEmpTable
		--		WHERE ORGID = @AssignedTo

		--END
		--ELSE IF @AssignedToTypeID = 'AllEmp'
		--BEGIN
		--	INSERT 
		--	SELECT * FROM HrEmpTable
		--		WHERE ID = @AssignedTo

		--END

		--SELECT @ID AS MeetingID , ID AS AssignedID , DescriptionEn ,  DescriptionAr , AssignedToTypeID INTO #AssignedTo
		--	FROM GenAssignedTo_All
		--WHERE @AssignedTo LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
		--   OR @AssignedTo LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
		--   OR @AssignedTo LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
		--   OR @AssignedTo LIKE			CONVERT(VARCHAR(10) , ID)

		--IF ISNULL(@AssignedTo , '') = ''
		--BEGIN
		--	SET @AssignedTo				= NULL
		
		--END
	
		--INSERT INTO ManagMeetingEmployees
		--	(	CompanyID	, EmployeeID	, CheckIn	, MeetingDate	, MeetingID
		--	) 	SELECT @CompanyID	, CONVERT(INt,@AssignedTo) 	, NULL		, MeetingDate	, @ID
		--	FROM ManagMeetings	M
		--	INNER JOIN GenAssignedTo_All AST ON AST.ID	= M.AssignedTo
		--WHERE M.ID = @ID
		--  AND(@AssignedTo		IS NULL
		--	OR AST.ID			IN (SELECT #AssignedTo.EmpID	FROM #AssignedTo WHERE MeetingID = @ID	))

	----## INSERT  The Employees who will attend the Meeting who were   chosen from  (Assigned to) field
	------INTO ManagMeetingEmployees 
	
	----INSERT INTO ManagMeetingEmployees
	----		(CompanyID	, EmployeeID		,  MeetingDate		, MeetingID	)
	
		

	--END

	--------------------------------- Insert At Meeting  Logs That This User Start The Meeting and When ! -----------------------------------
	SET @GetDate = Convert(DATE, getdate())
	SET @Time	 = Convert(TIME, getdate())

	EXECUTE ManagMeetingLogs_CreateAutomatic  @CompanyID , 'Started'  , @UserID , @GetDate , @Time , @ID
	

			----------------------------Check IF The PopUp Already Open User Can't Start Again, Should click Join BTN----------------------------
	IF @MeetingStatusID = 'Started'
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Sorry ! The Meeting Is Already Started , Join the meeting by choosing the join button  ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'عذراً ! لقد تم بدء الاجتماع بالفعل انضم للاجتماع باختيارك زر الانضمام  ' 
		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN
	END 
	ELSE
	BEGIN
		UPDATE ManagMeetings
			SET MeetingStatusID = 'Started'
		WHERE ID = @ID
	END
	
END






-- SQL_STORED_PROCEDURE ManagMeetingLogs_CreateAutomatic

-- =============================================
-- Author:		<Samah,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ManagMeetingLogs _CreateAutomatic] 
	@CompanyID INT , @StatusID VARCHAR(20) , @UserID INT , @Date DATE , @Time DATETIME , @MeetingID INT 
AS
BEGIN
	DECLARE @EmployeeID								INT						


								--------------------INSERT at Meeting Logs ----------------------
	

		INSERT INTO ManagMeetingLogs
		( CompanyID		, StatusID		,Date	, Time		, EmployeeID		, MeetingID )
		SELECT  
		@CompanyID		, @StatusID		,@Date	, @Time		, ID				 , @MeetingID
			FROM HrEmpTable
		WHERE UserID = @UserID
	
	
END






-- SQL_STORED_PROCEDURE ManagOverview_Open

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagOverview_Open] 
	@MenuID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@CompanyID_Trans			INT	
	DECLARE @CompanyName				VARCHAR(250)			DECLARE @CompanyNameEn				VARCHAR(250)
	DECLARE @CompanyNameAr				VARCHAR(250)

	DECLARE @PeriodYearID				INT						DECLARE	@UpToDate					DATE
	DECLARE	@FromDate					DATE

	DECLARE	@Customers_Count			INT						DECLARE	@Vendors_Count				INT
	DECLARE @CashBalance				DECIMAL(18,6)			DECLARE @CashBalance_Temp			DECIMAL(18,6)
	DECLARE @BankBalance				DECIMAL(18,6)			DECLARE @BankBalance_Temp			DECIMAL(18,6)

	DECLARE @Sales						DECIMAL(18,6)			DECLARE @Purchasing					DECIMAL(18,6)

	DECLARE @AccountTypeID				VARCHAR(50)				DECLARE @AccountID					INT
	DECLARE @AccountCode				VARCHAR(50)

	DECLARE	@TransCount					INT						DECLARE @ErrorMessage				VARCHAR(250)

	-- ### ### START Calculate ### ###
	DELETE FROM ManagOverview

	DECLARE	Sys_CompanyInfo CURSOR FOR
		SELECT	ID , DescriptionEn , DescriptionAr
			FROM Sys_CompanyInfo

	OPEN Sys_CompanyInfo

	FETCH NEXT FROM Sys_CompanyInfo INTO @CompanyID_Trans , @CompanyNameEn , @CompanyNameAr
	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		SET @UpToDate	= GETDATE()

		SELECT @PeriodYearID = ID
			FROM LedgerPeriodYears 
		WHERE CONVERT(VARCHAR(4) , @UpToDate ) BETWEEN StartPeriodDate AND EndPeriodDate

		SET @FromDate =  DATEADD(yy, DATEDIFF(yy, 0, @UpToDate), 0)

		IF @LanguageID = 1
			SET @CompanyName = @CompanyNameEn
		ELSE IF @LanguageID = 2
			SET @CompanyName = @CompanyNameAr

		-- ### ### Customers ### ### START
		SET @Customers_Count	= 0
	
		SELECT @Customers_Count = COUNT(ID) 
			FROM CustTable
		WHERE CompanyID			= @CompanyID_Trans
		  AND AccountStatusID	= 'Active'

		SET @Customers_Count	= ISNULL(@Customers_Count ,0)
		-- ### ### Customers ### ### END

		-- ### ### Vendors ### ### START
		SET @Vendors_Count		= 0

		SELECT @Vendors_Count = COUNT(ID) 
			FROM VendTable
		WHERE CompanyID			= @CompanyID_Trans
		  AND AccountStatusID	= 'Active'

		SET @Vendors_Count		= ISNULL(@Vendors_Count ,0)
		-- ### ### Vendors ### ### END

		-- ### ### Cash ### ### START
		SET @CashBalance		= 0
		SET @CashBalance_Temp	= 0

		SELECT 'Ledger' AccountTypeID , ID AccountID , Code AccountCode INTO #Cash
			FROM LedgerTable 
		WHERE LedgerCategoryID = 4

		DECLARE Cash CURSOR FOR  
			SELECT AccountTypeID , AccountID , AccountCode
				FROM #Cash
				
		OPEN Cash

		FETCH NEXT FROM Cash INTO @AccountTypeID , @AccountID , @AccountCode
			
		WHILE @@FETCH_STATUS = 0   
		BEGIN
	
			SET @CashBalance_Temp = dbo.Account_GetBalance ( @CompanyID_Trans , @AccountTypeID , @AccountCode , @AccountID , 
															@FromDate , @UpToDate , NULL , NULL )
				
			SET @CashBalance = @CashBalance + ISNULL(@CashBalance_Temp ,0)

			FETCH NEXT FROM Cash INTO @AccountTypeID , @AccountID , @AccountCode
		END

		CLOSE Cash
		DEALLOCATE Cash

		DROP TABLE #Cash
		-- ### ### Cash ### ### END

		-- ### ### Bank ### ### START
		SET @BankBalance		= 0

		SELECT @BankBalance = ISNULL((SUM(MainCurrencyDebit) - SUM(MainCurrencyCredit)) , 0) 
			FROM AccountJournals_Trans
		WHERE AccountTypeID					= 'Bank'
		  AND CONVERT(DATE , VoucherDate)	>= CONVERT( DATE , ISNULL(@FromDate ,VoucherDate))
		  AND CONVERT(DATE , VoucherDate)	<= CONVERT( DATE , @UpToDate )
		  AND JournalStatusID				= 'Posted'
		  AND TransCompanyID				= @CompanyID_Trans

		-- ### ### Bank ### ### END

		-- ### ### Sales ### ### START
		SET @Sales	= 0

		SELECT @Sales = SUM(ISNULL(Debit , 0)) 
			FROM AccountJournals_Trans
		WHERE AccountTypeID		= 'Customer' 
		  AND Debit				> 0
		  AND JournalStatusID	= 'Posted'
		  AND CONVERT(DATE , VoucherDate)	>= CONVERT( DATE , @FromDate )
		  AND CONVERT(DATE , VoucherDate)	<= CONVERT( DATE , @UpToDate )
		  AND TransCompanyID				= @CompanyID_Trans

		SET @Sales	= ISNULL(@Sales ,0)
		-- ### ### SALES ### ### END

		-- ### ### Purchase ### ### START
		SET @Purchasing	= 0

		SELECT @Purchasing = SUM(ISNULL(Credit , 0)) 
			FROM AccountJournals_Trans
		WHERE AccountTypeID		= 'Vendor' 
		  AND Credit			> 0
		  AND JournalStatusID	= 'Posted'
		  AND CONVERT(DATE , VoucherDate)	>= CONVERT( DATE , @FromDate )
		  AND CONVERT(DATE , VoucherDate)	<= CONVERT( DATE , @UpToDate )
		  AND TransCompanyID				= @CompanyID_Trans

		SET @Purchasing	= ISNULL(@Purchasing ,0)
		-- ### ### Purchase ### ### END

		INSERT INTO ManagOverview
			(	CompanyID			, CompanyName	, 
				LedgerPeriodYearID	, UpToDate		, 
				CashOnHand			, CashInBanks	, 
				Customers			, Sales			, 
				Vendors				, Purchasing	, StockAmount
			)
		VALUES
			(	@CompanyID_Trans	, @CompanyName	, 
				@PeriodYearID		, GETDATE()		, 
				@CashBalance		, @BankBalance	, 
				@Customers_Count	, @Sales		, 
				@Vendors_Count		, @Purchasing	, 0
			)

		FETCH NEXT FROM Sys_CompanyInfo INTO @CompanyID_Trans , @CompanyNameEn , @CompanyNameAr
	END
	CLOSE Sys_CompanyInfo 
	DEALLOCATE Sys_CompanyInfo

END




-- SQL_STORED_PROCEDURE ManagPosts_Create

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagPosts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
-- #### ### ## # Declarations # ## ### #### --
	
		DECLARE @DescriptionEn		VARCHAR(255)
		DECLARE @DescriptionAr		VARCHAR(255)
		DECLARE	@PostStatusID		VARCHAR(50)						
		DECLARE @PostDescription	VARCHAR(MAX) 
		DECLARE	@ErrorMessage		VARCHAR(255)
		DECLARE	@PostDate			DATE

-- #### ### ## # Select Statement # ## ### #### --
	
		SELECT	
			@DescriptionEn		=					DescriptionEn,
			@DescriptionAr		=					DescriptionAr ,
			@PostStatusID		=					PostStatusID,
			@PostDescription	=					PostDescription	,			
			@PostDate			=					PostDate
			FROM MANAGPOSTS			
		WHERE ID = @ID


	
				

	
END






-- SQL_STORED_PROCEDURE ManagPosts_FinalApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagPosts_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
-- #### ### ## # Declarations # ## ### #### --
	
		DECLARE @DescriptionEn		VARCHAR(255)
		DECLARE @DescriptionAr		VARCHAR(255)
		DECLARE	@PostStatusID		VARCHAR(50)						
		DECLARE @PostDescription	VARCHAR(MAX) 
		DECLARE	@ErrorMessage		VARCHAR(255)
		DECLARE	@PostDate			DATE

-- #### ### ## # Select Statement # ## ### #### --
	
		SELECT	
			@DescriptionEn		=					DescriptionEn,
			@DescriptionAr		=					DescriptionAr ,
			@PostStatusID		=					PostStatusID,
			@PostDescription	=					PostDescription	,			
			@PostDate			=					PostDate
			FROM MANAGPOSTS			
		WHERE ID = @ID

	IF @PostStatusID = 'Submitted'
	BEGIN
		Update MANAGPOSTS
			SET PostStatusID  = 'Published'
		where ID = @ID
	END
	
				

	
END






-- SQL_STORED_PROCEDURE ManagPosts_FirstApprove

-- =============================================
-- Author:		<Samah,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ManagPosts_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
-- #### ### ## # Declarations # ## ### #### --
	
		DECLARE @DescriptionEn		VARCHAR(255)
		DECLARE @DescriptionAr		VARCHAR(255)
		DECLARE	@PostStatusID		VARCHAR(50)						
		DECLARE @PostDescription	VARCHAR(MAX) 
		DECLARE	@ErrorMessage		VARCHAR(255)
		DECLARE	@PostDate			DATE

-- #### ### ## # Select Statement # ## ### #### --
	
		SELECT	
			@DescriptionEn		=					DescriptionEn,
			@DescriptionAr		=					DescriptionAr ,
			@PostStatusID		=					PostStatusID,
			@PostDescription	=					PostDescription	,			
			@PostDate			=					PostDate
			FROM MANAGPOSTS			
		WHERE ID = @ID

	IF @PostStatusID = 'Created'
	BEGIN
		Update MANAGPOSTS
			SET PostStatusID  = 'Submitted'
		where ID = @ID
	END
	
				

	
END





