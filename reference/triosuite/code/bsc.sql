-- SQL_STORED_PROCEDURE ScoreCardMembers_Create
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardMembers_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @ScoreCardID			INT
	DECLARE @MemberTypeID			VARCHAR(50)				DECLARE @MemberID			INT
	DECLARE @DescriptionEn			VARCHAR(250)			DECLARE @DescriptionAr		NVARCHAR(255)
	DECLARE @BenefitPercentage		DECIMAL(18,6)

	DECLARE @ScoreStatusID			VARCHAR(50)	

	DECLARE @TransCount				INT						DECLARE @ErrorMessage		VARCHAR(200)

	SELECT	@ScoreCardID		= ScoreCardID		,
			@MemberTypeID		= MemberTypeID		, 
			@MemberID			= MemberID			,
			@DescriptionEn		= DescriptionEn		,
			@DescriptionAr		= DescriptionAr		,
			@BenefitPercentage	= BenefitPercentage
		FROM ScoreCardMembers
	WHERE ID = @ID 

	SELECT	@ScoreStatusID = ScoreStatusID
		FROM ScoreCards 
	WHERE ID = @ScoreCardID
		
	IF @ScoreStatusID = 'Created'
	BEGIN

		IF @MemberTypeID = 'Position'
		BEGIN

			--INSERT INTO ScoreCardBeneficiaries
   --             (	CompanyID		, ScoreCardID		, ScoreCardMemberID		, 
			--		MemberTypeID	, MemberID			,
			--		DescriptionEn	, DescriptionAr		, BenefitPercentage		)

			--VALUES
			--	(	@CompanyID		, @ScoreCardID		, @ID					,
			--		'Position'		, @MemberID			, 
			--		@DescriptionEn	, @DescriptionAr	, @BenefitPercentage	)
			
			SELECT	@ScoreStatusID = ScoreStatusID
				FROM ScoreCards 
			WHERE ID = @ScoreCardID

		END

		--IF @MemberTypeID = 'Branch'
		--BEGIN

		--	INSERT INTO ScoreCardMemberDetails 
		--		(  CompanyID	, ScoreCardMemberID	, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--	SELECT @CompanyID	, @ID				, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--		FROM  HrEmpTable					H
		--		LEFT JOIN SysUser					U	ON U.ID				= H.UserID
		--		LEFT JOIN Sys_UserCompanyBranches	UB	ON UB.UserID		= U.ID
		--		LEFT JOIN ScoreCardMembers			SCM	ON SCM.ScoreCardID	= @ID
		--	WHERE UB.ID = @MemberID

		--END

		--ELSE IF @MemberTypeID = 'Organization'
		--BEGIN

		--	INSERT INTO ScoreCardMemberDetails 
		--		(  CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--	SELECT @CompanyID	, @ID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--		FROM  HrEmpTable H
		--		LEFT JOIN HrOrganizations O ON O.ID = H.OrgID
		--	WHERE O.ID = @MemberID

		--END

		--ELSE IF @MemberTypeID = 'Position'
		--BEGIN

		--	INSERT INTO ScoreCardMemberDetails 
		--		(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--	SELECT  @CompanyID	, @ID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--		FROM  HrEmpTable H
		--		LEFT JOIN HrOrgPositions OP ON OP.ID = H.PositionID
		--	WHERE OP.ID = @MemberID

		--END

		--ELSE IF @MemberTypeID = 'JobRole'
		--BEGIN

		--	INSERT INTO ScoreCardMemberDetails 
		--		(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--	SELECT	@CompanyID	, @ID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--		FROM  HrEmpTable H
		--		LEFT JOIN HrOrgPositions OP ON OP.ID = H.PositionID
		--		LEFT JOIN HrJobRoles	 JR ON JR.ID = OP.JobRoleID
		--	WHERE OP.ID = @MemberID

		--END 

		--ELSE IF @MemberTypeID = 'SalesDivision'
		--BEGIN

		--	INSERT INTO ScoreCardMemberDetails 
		--		(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--	SELECT	@CompanyID	, @ID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--		FROM  HrEmpTable H
		--		LEFT JOIN SalesDivisionPositions	SD ON SD.PositionID = H.PositionID
		--	WHERE SD.ID = @MemberID

		--END 

		--ELSE IF @MemberTypeID = 'Employee'
		--BEGIN

		--	INSERT INTO ScoreCardMemberDetails 
		--		(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--	SELECT	@CompanyID	, @ID	, ID	, FullNameEn	, FullNameAr	, NULL
		--		FROM  HrEmpTable 
		--	WHERE ID = @MemberID

		--END 

	END

	--ELSE
	--BEGIN

	--	SET @ErrorMessage = 'Score status should be Created'

	--	IF @LanguageID = 2
	--	SET @ErrorMessage = 'الحالة لا بد ان تكون منشأة'

	--	RAISERROR(@ErrorMessage , 18 , 1)
	--	RETURN

	--END

END


-- SQL_STORED_PROCEDURE ScoreCards_Activate
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCards_Activate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @ScoreStatusID			VARCHAR(50)				DECLARE @ScoreCardMemberID		INT
	DECLARE @MemberTypeID			VARCHAR(50)				DECLARE @MemberID				INT
	DECLARE @ForEachMember			BIT						DECLARE @ScoreActionCategoryID	INT
	DECLARE @DecliningSlices		BIT

	DECLARE @ScoreDimensionID		INT

	DECLARE @BenefitPercentage		DECIMAL(18,6)			DECLARE @AllocatedPercentage	DECIMAL(18,6)
	DECLARE @Weight					DECIMAL(18,6)

	DECLARE @BenefitPercentage_T	DECIMAL(18,6)			DECLARE @AllocatedPercentage_T	DECIMAL(18,6)

	DECLARE @TransCount				INT						DECLARE @ErrorMessage			VARCHAR(200)

	SELECT	@ScoreStatusID			= ScoreStatusID			,
			@ForEachMember			= ForEachMember			,
			@ScoreActionCategoryID	= ScoreActionCategoryID	,
			@DecliningSlices		= DecliningSlices
		FROM ScoreCards
	WHERE ID = @ID 
	
	IF @ScoreStatusID = 'Fetched'
	BEGIN
	
		DELETE FROM ScoreCardBeneficiaries
			WHERE ScoreCardID			= @ID
			  AND (	BenefitPercentage	IS NULL
				 OR BenefitPercentage	= 0 )
			  AND ( AllocatedPercentage	IS NULL 
				 OR AllocatedPercentage = 0 )

		----- (STEP 2 ) : CHECK SOME VALIDATIONS 
		BEGIN 

			----- VALIDATION (1) : IF THERE IS NO MEMBER AT THE SCORE CARD 
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM ScoreCardMembers
			WHERE ScoreCardID = @ID

			IF ISNULL(@TransCount,0) = 0
			BEGIN 

				SET @ErrorMessage = 'Members for this score card are not defined'

				IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم تعريف اي اعضاء'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			----- VALIDATION (2) : IF THERE IS NO MEMBER AT THE SCORE CARD 
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM ScoreCardDimensions
			WHERE ScoreCardID = @ID

			IF ISNULL(@TransCount,0) = 0
			BEGIN 

				SET @ErrorMessage = 'Dimensions for this score card are not defined'

				IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم تعريف اي ابعاد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			----- VALIDATION (3) : IF THERE IS NO GOALS AT THE SCORE CARD 
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM ScoreCardGoals
			WHERE ScoreCardID = @ID

			IF ISNULL(@TransCount,0) = 0
			BEGIN 

				SET @ErrorMessage = 'Goals for this score card are not defined'

				IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم تعريف الاهداف لهذه البطاقة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			----- VALIDATION (4) : IF THERE IS NO GOALS AT THE SCORE CARD
			SELECT @AllocatedPercentage = SUM(AllocatedPercentage)
				FROM ScoreCardMembers
			WHERE ScoreCardID = @ID

			IF ISNULL(@AllocatedPercentage,0) <> 100
			BEGIN 

				SET @ErrorMessage = 'Allocated Percentage Members for this score card does not equal 100 percentage'

				IF @LanguageID = 2
				SET @ErrorMessage = 'النسبة المئوية للأعضاء المخصصة لبطاقة النتيجة لا يساوي 100 بالمائة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			----- VALIDATION (5) : IF THERE IS NO GOALS AT THE SCORE CARD
			SELECT @Weight = SUM(Weight)
				FROM ScoreCardDimensions
			WHERE ScoreCardID = @ID

			IF ISNULL(@Weight,0) <> 100
			BEGIN 

				SET @ErrorMessage = 'Weight Dimensions for this score card does not equal 100 percentage in Dimensions screen'

				IF @LanguageID = 2
				SET @ErrorMessage = 'أبعاد الوزن لهذه البطاقة لا يساوي 100 نسبة مئوية في شاشة الابعاد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			----- VALIDATION (6) : IF THERE IS NO GOALS AT THE SCORE CARD
			SELECT @Weight = SUM(Weight)
				FROM ScoreCardGoals
			WHERE ScoreCardID = @ID

			IF ISNULL(@Weight,0) <> 100
			BEGIN 

				SET @ErrorMessage = 'Weight Dimensions for this score card does not equal 100 percentage in Goals screen'

				IF @LanguageID = 2
				SET @ErrorMessage = 'أبعاد الوزن لهذه البطاقة لا يساوي 100 نسبة مئوية في شاشة الاهداف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			----- VALIDATION (7) : IF THERE IS NO ACTIONS AT THE SCORE CARD 
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM ScoreCardActions
			WHERE ScoreCardID = @ID

			IF ISNULL(@TransCount,0) = 0
			BEGIN 

				SET @ErrorMessage = 'Actions for this score card are not defined'

				IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم تعريف النتائج المحققة لهذه البطاقة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			----- VALIDATION (8) : IF THERE IS BENEFIT PERCENTAGE LESS THAN 100 PERCENTAGE
			SELECT @BenefitPercentage = SUM(BenefitPercentage)
				FROM ScoreCardBeneficiaries
			WHERE ScoreCardID = @ID
			
			IF ISNULL(@BenefitPercentage,0) <> 100
			BEGIN 

				SET @ErrorMessage = 'Benefit Percentage for this score card does not equal 100 percentage'

				IF @LanguageID = 2
				SET @ErrorMessage = 'نسبة الفوائد لهذه البطاقة لا يساوي 100 نسبة مئوية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			----- VALIDATION (9) : IF THERE IS BENEFIT PERCENTAGE LESS THAN 100 PERCENTAGE
			IF	@ScoreActionCategoryID	IS NOT NULL
			AND (	@DecliningSlices	IS NULL
				OR  @DecliningSlices	= 0 )
			BEGIN

				SET @ErrorMessage = 'Score action category has been defined and the performance measure type is not specified as the regressed segments, please check'
									+ 'Score action category and declining slices'

				IF @LanguageID = 2
				SET @ErrorMessage = 'تم تحديد فئة إجراء النتيجة ولم يتم تحديد نوع قياس الاداء على انها شرائح المتراجعة ، يرجى التحقق من فئة '
									+ 'إجراء الدرجة والشرائح المتراجعة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF	@ScoreActionCategoryID	IS NULL
			AND @DecliningSlices		= 1
			BEGIN

				SET @ErrorMessage = 'Declining slices is checked and Score action category is not defined please check '
									+ 'Score action category and declining slices'

				IF @LanguageID = 2
				SET @ErrorMessage = 'تم تحديد فئة إجراء النتيجة ولم يتم تحديد من الشرائح المتراجعة ، يرجى التحقق من فئة '
									+ 'إجراء الدرجة والشرائح المتراجعة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			DECLARE ScoreCardMembers CURSOR FOR
				SELECT ID , MemberID , MemberTypeID , BenefitPercentage , AllocatedPercentage
					FROM ScoreCardMembers
						WHERE ScoreCardID	= @ID

			OPEN ScoreCardMembers
			FETCH NEXT FROM ScoreCardMembers INTO	@ScoreCardMemberID , @MemberID				, @MemberTypeID	, 
													@BenefitPercentage , @AllocatedPercentage

			WHILE @@FETCH_STATUS = 0
			BEGIN

				----- VALIDATION (10) : IF THERE IS BENEFIT PERCENTAGE LESS THAN 100 PERCENTAGE
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM ScoreCardMembers
				WHERE ScoreCardID	= @ID
				  AND MemberID		= @MemberID	
				  AND MemberTypeID	= @MemberTypeID

				IF ISNULL(@TransCount ,0) > 1
				BEGIN

					SET @ErrorMessage = 'There are members defined more than one in members screen'

					IF @LanguageID = 2
					SET @ErrorMessage = 'يوجد أعضاء تم تعريفهم أكثر من مرة في شاشة الأعضاء'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @BenefitPercentage_T	= 0
				SET @AllocatedPercentage_T	= 0

				SELECT @BenefitPercentage_T		= SUM(BenefitPercentage)	,
					   @AllocatedPercentage_T	= SUM(AllocatedPercentage)
					FROM ScoreCardBeneficiaries
				WHERE ScoreCardID		= @ID
				  AND ScoreCardMemberID = @ScoreCardMemberID

				IF @BenefitPercentage_T <> @BenefitPercentage
				BEGIN

					SET @ErrorMessage = 'Benefit percentage on beneficiaries screen does not equal benefit percentage on '
										+ 'member beneficiaries screen'

					IF @LanguageID = 2
					SET @ErrorMessage = 'نسبة الفائدة على شاشة المستفيدين لا تساوي نسبة الفائدة '
										+ 'على شاشة الأعضاء المستفيدين'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @AllocatedPercentage_T <> @AllocatedPercentage
				BEGIN

					SET @ErrorMessage = 'Allocated percentage on beneficiaries screen does not equal allocated percentage on '
										+ 'member beneficiaries screen'

					IF @LanguageID = 2
					SET @ErrorMessage = 'النسبة المخصصة على شاشة المستفيدين لا تساوي النسبة المخصصة '
										+ 'على شاشة الأعضاء المستفيدين'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				FETCH NEXT FROM ScoreCardMembers INTO	@ScoreCardMemberID , @MemberID				, @MemberTypeID	, 
														@BenefitPercentage , @AllocatedPercentage

			END

			CLOSE ScoreCardMembers
			DEALLOCATE ScoreCardMembers

			DECLARE ScoreCardDimensions CURSOR FOR
				SELECT ScoreDimensionID
					FROM ScoreCardDimensions
						WHERE ScoreCardID	= @ID

			OPEN ScoreCardDimensions
			FETCH NEXT FROM ScoreCardDimensions INTO @ScoreDimensionID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				----- VALIDATION (11) : IF THERE IS BENEFIT PERCENTAGE LESS THAN 100 PERCENTAGE
				SET @TransCount = 0

				SELECT @TransCount = COUNT(ID)
					FROM ScoreCardDimensions
				WHERE ScoreCardID		= @ID
				  AND ScoreDimensionID	= @ScoreDimensionID

				IF ISNULL(@TransCount ,0) > 1
				BEGIN

					SET @ErrorMessage = 'There are dimensions defined more than one in Dimensions screen'

					IF @LanguageID = 2
					SET @ErrorMessage = 'يوجد أبعاد تم تعريفهم أكثر من مرة في شاشة الابعاد'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			
				FETCH NEXT FROM ScoreCardDimensions INTO @ScoreDimensionID

			END

			CLOSE ScoreCardDimensions
			DEALLOCATE ScoreCardDimensions

		END

		IF	@ScoreActionCategoryID	IS NOT NULL
		AND @DecliningSlices		= 1 
		BEGIN

			UPDATE ScoreCardActions
				SET ScoreActionCategoryID = @ScoreActionCategoryID
			WHERE ScoreCardID = @ID

		END

		----- (STEP 4 ) : ACTIVATE THE SCORE CARD 	
		UPDATE ScoreCards
			SET ScoreStatusID = 'Active'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Score status should be Fetched'

		IF @LanguageID = 2
		SET @ErrorMessage = 'الحالة لا بد ان تكون جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END

------- (STEP 2 ) : FETCH THE EMPLOYEE MEMBER 
--DECLARE ScoreCardMembers CURSOR FOR  
--SELECT	ID , MemberTypeID , MemberID
--	FROM ScoreCardMembers  
--		WHERE ScoreCardID = @ID

--OPEN ScoreCardMembers
--FETCH NEXT FROM ScoreCardMembers INTO @ScoreCardMemberID	, @MemberTypeID	, @MemberID		

--WHILE @@FETCH_STATUS = 0
--BEGIN 

--	IF @MemberTypeID = 'Branch'
--	BEGIN

--		INSERT INTO ScoreCardMemberDetails 
--			(  CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes)

--		SELECT @CompanyID	, @ScoreCardMemberID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
--			FROM  HrEmpTable					H
--			LEFT JOIN SysUser					U	ON U.ID				= H.UserID
--			LEFT JOIN Sys_UserCompanyBranches	UB	ON UB.UserID		= U.ID
--			LEFT JOIN ScoreCardMembers			SCM	ON SCM.ScoreCardID	= @ID
--		WHERE UB.ID = @MemberTypeID

--	END

--	ELSE IF @MemberTypeID = 'Organization'
--	BEGIN

--		INSERT INTO ScoreCardMemberDetails 
--			(  CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

--		SELECT @CompanyID	, @ScoreCardMemberID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
--			FROM  HrEmpTable H
--			LEFT JOIN HrOrganizations O ON O.ID = H.OrgID
--		WHERE O.ID = @MemberTypeID

--	END

--	ELSE IF @MemberTypeID = 'Position'
--	BEGIN

--		INSERT INTO ScoreCardMemberDetails 
--			(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

--		SELECT  @CompanyID	, @ScoreCardMemberID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
--			FROM  HrEmpTable H
--			LEFT JOIN HrOrgPositions OP ON OP.ID = H.PositionID
--		WHERE OP.ID = @MemberTypeID

--	END

--	ELSE IF @MemberTypeID = 'JobRole'
--	BEGIN

--		INSERT INTO ScoreCardMemberDetails 
--			(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

--		SELECT	@CompanyID	, @ScoreCardMemberID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
--			FROM  HrEmpTable H
--			LEFT JOIN HrOrgPositions OP ON OP.ID = H.PositionID
--			LEFT JOIN HrJobRoles	 JR ON JR.ID = OP.JobRoleID
--		WHERE OP.ID = @MemberTypeID

--	END 

--	ELSE IF @MemberTypeID = 'SalesDivision'
--	BEGIN

--		INSERT INTO ScoreCardMemberDetails 
--			(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

--		SELECT	@CompanyID	, @ScoreCardMemberID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
--			FROM  HrEmpTable H
--			LEFT JOIN SalesDivisionPositions	SD ON SD.PositionID = H.PositionID
--		WHERE SD.ID = @MemberTypeID

--	END 

--	ELSE IF @MemberTypeID = 'Employee'
--	BEGIN

--		INSERT INTO ScoreCardMemberDetails 
--			(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

--		SELECT	@CompanyID	, @ScoreCardMemberID	, ID	, FullNameEn	, FullNameAr	, NULL
--			FROM  HrEmpTable 
--		WHERE ID = @MemberID

--	END 

--	FETCH NEXT FROM ScoreCardMembers INTO @ScoreCardMemberID , @MemberTypeID , @MemberID	

--END  

--CLOSE ScoreCardMembers   
--DEALLOCATE ScoreCardMembers



-- SQL_STORED_PROCEDURE ScoreCards_Clear
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCards_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @ScoreStatusID		VARCHAR(50)				DECLARE @ScoreCardMemberID		INT
	DECLARE @MemberTypeID		VARCHAR(50)				DECLARE @MemberID				INT

	DECLARE @TransCount			INT						DECLARE @ErrorMessage		VARCHAR(200)

	SELECT	@ScoreStatusID	= ScoreStatusID			
		FROM ScoreCards 
	WHERE ID = @ID 

	IF @ScoreStatusID IN ( 'Created' , 'Fetched' )
	BEGIN

		DELETE FROM ScoreCardBeneficiaries
			WHERE ScoreCardID = @ID

		--DELETE FROM ScoreCardGoalMemberDetails
		--	WHERE ScoreCardID		IN ( SELECT ScoreCardID FROM ScoreCardGoals			WHERE ScoreCardID = @ID )
		--	   OR ScoreCardGoalID	IN ( SELECT ID			FROM ScoreCardGoals			WHERE ScoreCardID = @ID )
		--	   OR MemberID			IN ( SELECT ID			FROM ScoreCardGoalMembers	WHERE ScoreCardID = @ID )

		--DELETE FROM ScoreCardGoalMembers
		--	WHERE ScoreCardID		IN ( SELECT ScoreCardID FROM ScoreCardGoals WHERE ScoreCardID = @ID )
		--	   OR ScoreCardGoalID	IN ( SELECT ID			FROM ScoreCardGoals WHERE ScoreCardID = @ID )

		--DELETE FROM ScoreCardGoals
		--	WHERE ScoreCardID = @ID

		--DELETE FROM ScoreCardActions
		--	WHERE ScoreCardID = @ID

		UPDATE ScoreCards
			SET ScoreStatusID = 'Created'
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE ScoreCards_Fetch
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCards_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @ScoreStatusID			VARCHAR(50)			DECLARE @ScoreCardMemberID		INT
	DECLARE @MemberTypeID			VARCHAR(50)			DECLARE @MemberID				INT

	DECLARE @ScoreCardGoalID		INT					DECLARE @ScoreDimensionID		INT
	DECLARE @ScoreCardGoalMemberID	INT

	DECLARE @AllocatedPercentage	DECIMAL(18,6)		DECLARE @Weight					DECIMAL(18,6)
	DECLARE @BenefitPercentage		DECIMAL(18,6)

	DECLARE @TransCount				INT					DECLARE @ErrorMessage			VARCHAR(200)

	SELECT	@ScoreStatusID	= ScoreStatusID			
		FROM ScoreCards 
	WHERE ID = @ID 

	IF @ScoreStatusID = 'Created'
	BEGIN

		----- (STEP 1 ) : CHECK SOME VALIDATIONS 
		BEGIN 

			----- VALIDATION (1) : IF THERE IS NO MEMBER AT THE SCORE CARD 
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM ScoreCardMembers
			WHERE ScoreCardID = @ID

			IF ISNULL(@TransCount,0) = 0
			BEGIN 

				SET @ErrorMessage = 'Members for this score card are not defined'

				IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم تعريف اي اعضاء'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			----- VALIDATION (2) : IF THERE IS NO MEMBER AT THE SCORE CARD 
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM ScoreCardDimensions
			WHERE ScoreCardID = @ID

			IF ISNULL(@TransCount,0) = 0
			BEGIN 

				SET @ErrorMessage = 'Dimensions for this score card are not defined'

				IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم تعريف اي ابعاد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @AllocatedPercentage = SUM(AllocatedPercentage)
				FROM ScoreCardMembers
			WHERE ScoreCardID = @ID

			IF ISNULL(@AllocatedPercentage,0) < 100
			BEGIN 
			
				SET @ErrorMessage = 'Allocated Percentage Members for this score card less than 100 percentage'

				IF @LanguageID = 2
				SET @ErrorMessage = 'النسبة المئوية للأعضاء المخصصة لبطاقة النتيجة هذه أقل من 100 بالمائة'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @Weight = SUM(Weight)
				FROM ScoreCardDimensions
			WHERE ScoreCardID = @ID

			IF ISNULL(@Weight,0) < 100
			BEGIN 

				SET @ErrorMessage = 'Weight Dimensions for this score card less than 100 percentage in Dimensions screen'

				IF @LanguageID = 2
				SET @ErrorMessage = 'أبعاد الوزن لهذه البطاقة أقل من 100 نسبة مئوية في شاشة الابعاد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @Weight = SUM(Weight)
				FROM ScoreCardGoals
			WHERE ScoreCardID = @ID

			IF ISNULL(@Weight,0) < 100
			BEGIN 

				SET @ErrorMessage = 'Weight Dimensions for this score card less than 100 percentage in Goals screen'

				IF @LanguageID = 2
				SET @ErrorMessage = 'أبعاد الوزن لهذه البطاقة أقل من 100 نسبة مئوية في شاشة الاهداف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		DECLARE ScoreCardMembers CURSOR FOR
			SELECT ID , MemberTypeID , MemberID , ISNULL(BenefitPercentage,0) , ISNULL(AllocatedPercentage,0)
				FROM ScoreCardMembers
					WHERE ScoreCardID = @ID

		OPEN ScoreCardMembers
		FETCH NEXT FROM ScoreCardMembers INTO @ScoreCardMemberID , @MemberTypeID , @MemberID , @BenefitPercentage , @AllocatedPercentage

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @MemberTypeID = 'Organization'
			BEGIN

				INSERT INTO ScoreCardBeneficiaries
					(	CompanyID			, ScoreCardID	, ScoreCardMemberID		,
						MemberTypeID		, MemberID		, AllocatedPercentage	,
						DescriptionEn		, DescriptionAr	, BenefitPercentage		,
						MemberTypeID_Temp	, MemberID_Temp	)

				SELECT	@CompanyID		, @ID			, @ScoreCardMemberID	,
						'Position'		, ID			, 0						,
						DescriptionEn	, DescriptionAr	, 0						,
						@MemberTypeID	, @MemberID
					FROM HrOrgPositions
				WHERE OrgID = @MemberID

			END

			ELSE IF @MemberTypeID = 'Position'
			BEGIN

				INSERT INTO ScoreCardBeneficiaries
					(	CompanyID			, ScoreCardID	, ScoreCardMemberID		, 
						MemberTypeID		, MemberID		, AllocatedPercentage	,
						DescriptionEn		, DescriptionAr	, BenefitPercentage		,
						MemberTypeID_Temp	, MemberID_Temp	)

				SELECT	@CompanyID		, @ID			, @ScoreCardMemberID	,
						'Position'		, ID			, @AllocatedPercentage	,
						DescriptionEn	, DescriptionAr	, @BenefitPercentage	,
						@MemberTypeID	, @MemberID
					FROM HrOrgPositions
				WHERE ID = @MemberID

			END

			ELSE IF @MemberTypeID = 'JobRole'
			BEGIN
			
				INSERT INTO ScoreCardBeneficiaries
					(	CompanyID			, ScoreCardID	, ScoreCardMemberID		, 
						MemberTypeID		, MemberID		, AllocatedPercentage	,
						DescriptionEn		, DescriptionAr	, BenefitPercentage		,
						MemberTypeID_Temp	, MemberID_Temp	)
						
				SELECT	@CompanyID			, @ID			, @ScoreCardMemberID	,
						'Position'			, ID			, 0						,
						DescriptionEn		, DescriptionAr	, 0						,
						@MemberTypeID		, @MemberID
					FROM HrOrgPositions
				WHERE JobRoleID = @MemberID

			END 

			ELSE IF @MemberTypeID = 'SalesDivision'
			BEGIN
			
				INSERT INTO ScoreCardBeneficiaries
					(	CompanyID			, ScoreCardID	, ScoreCardMemberID		,
						MemberTypeID		, MemberID		, AllocatedPercentage	,
						DescriptionEn		, DescriptionAr	, BenefitPercentage		,
						MemberTypeID_Temp	, MemberID_Temp	)
						
				SELECT	@CompanyID			, @ID			, @ScoreCardMemberID	,
						'Position'			, PositionID	, 0						,
						NULL				, NULL			, 0						,
						@MemberTypeID		, @MemberID
					FROM SalesDivisionPositions
				WHERE SalesDivisionID = @MemberID

			END

			ELSE IF @MemberTypeID = 'Employee'
			BEGIN

				INSERT INTO ScoreCardBeneficiaries
					(	CompanyID			, ScoreCardID	, ScoreCardMemberID		,
						MemberTypeID		, MemberID		, AllocatedPercentage	,
						DescriptionEn		, DescriptionAr	, BenefitPercentage		,
						MemberTypeID_Temp	, MemberID_Temp	)
						
				VALUES
					(	@CompanyID			, @ID			, @ScoreCardMemberID	,
						'Employee'			, @MemberID		, 0						,
						NULL				, NULL			, 0						,
						@MemberTypeID		, @MemberID		)

			END

			FETCH NEXT FROM ScoreCardMembers INTO @ScoreCardMemberID , @MemberTypeID , @MemberID , @BenefitPercentage , @AllocatedPercentage

		END

		CLOSE ScoreCardMembers
		DEALLOCATE ScoreCardMembers

		----- (STEP 4 ) : UPDATE THE SCORE CARD FETCHED

		UPDATE ScoreCards
			SET ScoreStatusID = 'Fetched'
		WHERE ID = @ID

	END

END

		------- (STEP 2 ) : FETCH SCORE CARD GOALS
		--BEGIN

		--	INSERT INTO ScoreCardGoals
		--		(	CompanyID	, ScoreCardID	, ScoreDimensionID	, 
		--			Weight		, CreatedDate	, CreatedUser		)

		--	SELECT	@CompanyID	, @ID			, ScoreDimensionID	,
		--			Weight		, GETDATE()		, @UserID
		--		FROM ScoreCardDimensions
		--	WHERE ScoreCardID = @ID

		--END

		------- (STEP 3 ) : FETCH SCORE CARD BENEFICIARIES
		--BEGIN

		--	INSERT INTO ScoreCardBeneficiaries
		--		(	CompanyID		, ScoreCardID		, ScoreCardMemberID		, 
		--			MemberTypeID	, MemberID			,
		--			DescriptionEn	, DescriptionAr		, BenefitPercentage		)

		--	SELECT	@CompanyID		, @ID				, ID					,
		--			MemberTypeID	, MemberID			,
		--			DescriptionEn	, DescriptionAr		, BenefitPercentage
		--		FROM ScoreCardMembers
		--	WHERE ScoreCardID	= @ID
		--	  AND MemberTypeID	= 'Position'

		--END

		------- (STEP 3 ) : FETCH SCORE CARD GOAL MEMBERS
		--BEGIN

		--	DECLARE ScoreCardGoals CURSOR FOR
		--		SELECT ID
		--			FROM ScoreCardGoals
		--				WHERE ScoreCardID = @ID

		--	OPEN ScoreCardGoals
		--	FETCH NEXT FROM ScoreCardGoals INTO @ScoreCardGoalID

		--	WHILE @@FETCH_STATUS = 0
		--	BEGIN

		--		INSERT INTO ScoreCardGoalMembers
		--			(	CompanyID			, ScoreCardID	, ScoreCardGoalID	, 
		--				ScoreCardMemberID	, MemberTypeID	, MemberID			, 
		--				Weight				)

		--		SELECT	@CompanyID			, @ID			, @ScoreCardGoalID	,
		--				SCM.ID				, MemberTypeID	, MemberID			,
		--				SCG.Weight
		--			FROM ScoreCardMembers SCM
		--				INNER JOIN ScoreCardGoals SCG ON SCG.ID = @ScoreCardGoalID
		--		WHERE SCM.ScoreCardID = @ID

		--		FETCH NEXT FROM ScoreCardGoals INTO @ScoreCardGoalID

		--	END

		--	CLOSE ScoreCardGoals
		--	DEALLOCATE ScoreCardGoals

		--END

		--------- (STEP 3 ) : FETCH SCORE CARD GOAL MEMBER DETAILS
		--BEGIN

		--	DECLARE ScoreCardGoalMembers CURSOR FOR
		--		SELECT ID	, ScoreCardGoalID	, MemberTypeID	, MemberID 
		--			FROM ScoreCardGoalMembers
		--				WHERE ScoreCardID = @ID

		--	OPEN ScoreCardGoalMembers
		--	FETCH NEXT FROM ScoreCardGoalMembers INTO @ScoreCardGoalMemberID	, @ScoreCardGoalID	, @MemberTypeID	, @MemberID

		--	WHILE @@FETCH_STATUS = 0
		--	BEGIN
	
		--		IF @MemberTypeID = 'Branch'
		--		BEGIN

		--			--INSERT INTO ScoreCardMemberDetails 
		--			--	(  CompanyID	, ScoreCardMemberID	, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--			--SELECT @CompanyID	, @ID				, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--			--	FROM  HrEmpTable					H
		--			--	LEFT JOIN SysUser					U	ON U.ID				= H.UserID
		--			--	LEFT JOIN Sys_UserCompanyBranches	UB	ON UB.UserID		= U.ID
		--			--	LEFT JOIN ScoreCardMembers			SCM	ON SCM.ScoreCardID	= @ID
		--			--WHERE UB.ID = @MemberID

		--			INSERT INTO ScoreCardGoalMemberDetails
		--				(	CompanyID				, ScoreCardID		, ScoreCardGoalID	,
		--					MemberID				, EmpID				,
		--					DescriptionEn			, DescriptionAr		)

		--			SELECT	@CompanyID				, @ID				, @ScoreCardGoalID	,
		--					@ScoreCardGoalMemberID	, H.ID				,
		--					H.FullNameEn			, H.FullNameAr
		--				FROM  HrEmpTable					H
		--				LEFT JOIN SysUser					U	ON U.ID				= H.UserID
		--				LEFT JOIN Sys_UserCompanyBranches	UB	ON UB.UserID		= U.ID
		--				LEFT JOIN ScoreCardMembers			SCM	ON SCM.ScoreCardID	= @ID
		--			WHERE UB.ID = @MemberID

		--			--	FROM ScoreCardMemberDetails MD
		--			--		INNER JOIN ScoreCardMembers M	ON M.ID = MD.ScoreCardMemberID
		--			--WHERE MD.ScoreCardID = @ID

		--		END

		--		ELSE IF @MemberTypeID = 'Organization'
		--		BEGIN

		--			--INSERT INTO ScoreCardMemberDetails 
		--			--	(  CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--			--SELECT @CompanyID	, @ID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--			--	FROM  HrEmpTable H
		--			--	LEFT JOIN HrOrganizations O ON O.ID = H.OrgID
		--			--WHERE O.ID = @MemberID

		--			INSERT INTO ScoreCardGoalMemberDetails
		--				(	CompanyID				, ScoreCardID		, ScoreCardGoalID	,
		--					MemberID				, EmpID				,
		--					DescriptionEn			, DescriptionAr		)

		--			SELECT	@CompanyID				, @ID				, @ScoreCardGoalID	,
		--					@ScoreCardGoalMemberID	, H.ID				,
		--					H.FullNameEn			, H.FullNameAr
		--				FROM  HrEmpTable			H
		--				LEFT JOIN HrOrganizations	O ON O.ID = H.OrgID
		--			WHERE O.ID = @MemberID

		--		END

		--		ELSE IF @MemberTypeID = 'Position'
		--		BEGIN

		--			--INSERT INTO ScoreCardMemberDetails 
		--			--	(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--			--SELECT  @CompanyID	, @ID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--			--	FROM  HrEmpTable H
		--			--	LEFT JOIN HrOrgPositions OP ON OP.ID = H.PositionID
		--			--WHERE OP.ID = @MemberID
					
		--			INSERT INTO ScoreCardGoalMemberDetails
		--				(	CompanyID				, ScoreCardID		, ScoreCardGoalID	,
		--					MemberID				, EmpID				,
		--					DescriptionEn			, DescriptionAr		)

		--			SELECT	@CompanyID				, @ID				, @ScoreCardGoalID	,
		--					@ScoreCardGoalMemberID	, H.ID				,
		--					H.FullNameEn			, H.FullNameAr
		--				FROM  HrEmpTable			H
		--				LEFT JOIN HrOrgPositions	OP ON OP.ID = H.PositionID
		--			WHERE OP.ID = @MemberID

		--		END

		--		ELSE IF @MemberTypeID = 'JobRole'
		--		BEGIN

		--			--INSERT INTO ScoreCardMemberDetails 
		--			--	(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--			--SELECT	@CompanyID	, @ID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--			--	FROM  HrEmpTable H
		--			--	LEFT JOIN HrOrgPositions OP ON OP.ID = H.PositionID
		--			--	LEFT JOIN HrJobRoles	 JR ON JR.ID = OP.JobRoleID
		--			--WHERE OP.ID = @MemberID
					
		--			INSERT INTO ScoreCardGoalMemberDetails
		--				(	CompanyID				, ScoreCardID		, ScoreCardGoalID	,
		--					MemberID				, EmpID				,
		--					DescriptionEn			, DescriptionAr		)

		--			SELECT	@CompanyID				, @ID				, @ScoreCardGoalID	,
		--					@ScoreCardGoalMemberID	, H.ID				,
		--					H.FullNameEn			, H.FullNameAr
		--				FROM  HrEmpTable			H
		--				LEFT JOIN HrOrgPositions	OP ON OP.ID = H.PositionID
		--				LEFT JOIN HrJobRoles		JR ON JR.ID = OP.JobRoleID
		--			WHERE OP.ID = @MemberID

		--		END 

		--		ELSE IF @MemberTypeID = 'SalesDivision'
		--		BEGIN

		--			--INSERT INTO ScoreCardMemberDetails 
		--			--	(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--			--SELECT	@CompanyID	, @ID	, H.ID	, H.FullNameEn	, H.FullNameAr	, NULL
		--			--	FROM  HrEmpTable H
		--			--	LEFT JOIN SalesDivisionPositions	SD ON SD.PositionID = H.PositionID
		--			--WHERE SD.ID = @MemberID
					
		--			INSERT INTO ScoreCardGoalMemberDetails
		--				(	CompanyID				, ScoreCardID		, ScoreCardGoalID	,
		--					MemberID				, EmpID				,
		--					DescriptionEn			, DescriptionAr		)

		--			SELECT	@CompanyID				, @ID				, @ScoreCardGoalID	,
		--					@ScoreCardGoalMemberID	, H.ID				,
		--					H.FullNameEn			, H.FullNameAr
		--				FROM  HrEmpTable					H
		--				LEFT JOIN SalesDivisionPositions	SD ON SD.PositionID = H.PositionID
		--			WHERE SD.ID = @MemberID

		--		END

		--		ELSE IF @MemberTypeID = 'Employee'
		--		BEGIN

		--			--INSERT INTO ScoreCardMemberDetails 
		--			--	(	CompanyID	, ScoreCardMemberID		, EmpID	, DescriptionEn	, DescriptionAr	, Notes	)

		--			--SELECT	@CompanyID	, @ID	, ID	, FullNameEn	, FullNameAr	, NULL
		--			--	FROM  HrEmpTable 
		--			--WHERE ID = @MemberID
					
		--			INSERT INTO ScoreCardGoalMemberDetails
		--				(	CompanyID				, ScoreCardID		, ScoreCardGoalID	,
		--					MemberID				, EmpID				,
		--					DescriptionEn			, DescriptionAr		)

		--			SELECT	@CompanyID				, @ID				, @ScoreCardGoalID	,
		--					@ScoreCardGoalMemberID	, ID				,
		--					FullNameEn				, FullNameAr
		--				FROM  HrEmpTable
		--			WHERE ID = @MemberID

		--		END 

		--		--INSERT INTO ScoreCardGoalMemberDetails
		--		--	(	CompanyID				, ScoreCardID		, ScoreCardGoalID	,
		--		--		MemberID				, EmpID				,
		--		--		DescriptionEn			, DescriptionAr		)

		--		--SELECT	@CompanyID				, @ID				, @ScoreCardGoalID	,
		--		--		@ScoreCardGoalMemberID	, EmpID				,
		--		--		MD.DescriptionEn		, MD.DescriptionAr
		--		--	FROM ScoreCardMemberDetails MD
		--		--		INNER JOIN ScoreCardMembers M	ON M.ID = MD.ScoreCardMemberID
		--		--WHERE MD.ScoreCardID = @ID

		--		FETCH NEXT FROM ScoreCardGoalMembers INTO @ScoreCardGoalMemberID	, @ScoreCardGoalID	, @MemberTypeID	, @MemberID

		--	END

		--	CLOSE ScoreCardGoalMembers
		--	DEALLOCATE ScoreCardGoalMembers

		--END



-- SQL_STORED_PROCEDURE ScoreCardSimulations_CalculateActionAmount
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_CalculateActionAmount]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @SimulationStatusID						VARCHAR(50)				DECLARE @ScoreCardMemberID					INT
	DECLARE @MemberTypeID							VARCHAR(50)				DECLARE @MemberID							INT

	DECLARE @SimulationTransID						INT						DECLARE @ScoreCardID						INT
	DECLARE @DecliningSlices						BIT						DECLARE @ScoreValue							DECIMAL(18,6)
	DECLARE @ActualValue							DECIMAL(18,6)			DECLARE @TargetValue						DECIMAL(18,6)

	DECLARE @ScoreActionCategoryID					INT						DECLARE @FixedAmount						DECIMAL(18,6)
	DECLARE @PercentageFromValue					DECIMAL(18,6)			DECLARE @ActionOnDifference					BIT
	DECLARE @ForEachEmployee						BIT						DECLARE @ForEachMember						BIT
	DECLARE @ActionAmount							DECIMAL(18,6)

	DECLARE @Counter								INT 
	DECLARE @Seq									INT						DECLARE @ToValue							DECIMAL(18,6)

	DECLARE @SimulationTransMemberID				INT						DECLARE @SimulationTransMemberPositionID	INT
	DECLARE @SimulationTransMemberPositionDetailsID	INT

	DECLARE @EmpID									INT						DECLARE @PositionID							INT

	DECLARE @SimulationTransEmployeeID				INT

	DECLARE @BenefitPercentage						DECIMAL(18,6)

	DECLARE @MainCurrencyID							VARCHAR(4)

	DECLARE @SimulationTransBeneficiaryID			INT						DECLARE @BenefitTypeID						VARCHAR(50)
	DECLARE @CommissionAmount						DECIMAL(18,6)			DECLARE @CommissionAmount_T					DECIMAL(18,6)
	DECLARE @SimulationTransBeneficiaryEmployeeID	INT

	DECLARE @TransCount								INT						DECLARE @ErrorMessage						VARCHAR(200)

	SELECT	@SimulationStatusID	= SimulationStatusID
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Fetched'
	BEGIN
	
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
		DECLARE ScoreCardSimulationTrans CURSOR FOR
			SELECT	SCST.ID					, SCST.ScoreCardID			, ISNULL(ForEachEmployee,0)	, 
					ISNULL(ForEachMember,0) , ISNULL(DecliningSlices,0) , SC.ScoreActionCategoryID	,
					SCST.ScoreValue			, SCST.ActualValue			, SCST.TargetValue
				FROM ScoreCardSimulationTrans	SCST
					INNER JOIN ScoreCards		SC		ON SC.ID = SCST.ScoreCardID
					WHERE SCST.SimulationID = @ID

		OPEN ScoreCardSimulationTrans
		FETCH NEXT FROM ScoreCardSimulationTrans INTO	@SimulationTransID	, @ScoreCardID		, @ForEachEmployee			, 
														@ForEachMember		, @DecliningSlices	, @ScoreActionCategoryID	,
														@ScoreValue			, @ActualValue		, @TargetValue

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF	@ForEachMember		= 1
			AND @ForEachEmployee	= 0
			BEGIN

				DECLARE SimulationTransMembers CURSOR FOR
					SELECT ID , ScoreValue , ActualValue , TargetValue
						FROM ScoreCardSimulationTransMembers
							WHERE SimulationTransID		= @SimulationTransID
							  AND ISNULL(ScoreValue,0)	> 0

				OPEN SimulationTransMembers
				FETCH NEXT FROM SimulationTransMembers INTO @SimulationTransMemberID , @ScoreValue , @ActualValue , @TargetValue

				WHILE @@FETCH_STATUS = 0
				BEGIN

					IF @DecliningSlices = 0
					BEGIN

						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
								@FixedAmount			= ISNULL(FixedAmount,0)			, 
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
											IIF(@PercentageFromValue	> 0	, @PercentageFromValue / 100 * @ActualValue	,
											IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

						UPDATE ScoreCardSimulationTransMembers
							SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
								ActionAmount			= ISNULL(@ActionAmount,0)
						WHERE ID = @SimulationTransMemberID

					END

					ELSE IF @DecliningSlices = 1
					BEGIN

						SELECT @Seq = Seq
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @Counter = 1

						WHILE ( @Counter <= @Seq )
						BEGIN

							SET @FixedAmount			= 0
							SET @PercentageFromValue	= 0
							SET @ActionOnDifference		= 0

							SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			, 
									@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
									@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
									@ToValue				= ToValue
								FROM ScoreCardActions
							WHERE ScoreCardID	= @ScoreCardID
							  AND Seq			= @Counter

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
												IIF(@PercentageFromValue	> 0	, @PercentageFromValue / 100 * @ActualValue	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

							UPDATE ScoreCardSimulationTransMembers
								SET ScoreActionCategoryID	= @ScoreActionCategoryID					,
									ActionAmount			= ISNULL(@ActionAmount,0) + ActionAmount
							WHERE ID = @SimulationTransMemberID

							UPDATE ScoreCardSimulationTrans
								SET ScoreActionCategoryID = @ScoreActionCategoryID
							WHERE ID = @SimulationTransID

							SET @ActualValue = @ActualValue - @ToValue

							SET @Counter  = @Counter  + 1

						END

					END

					FETCH NEXT FROM SimulationTransMembers INTO @SimulationTransMemberID , @ScoreValue , @ActualValue , @TargetValue

				END

				CLOSE SimulationTransMembers
				DEALLOCATE SimulationTransMembers

				SET @ActionAmount = 0

				SELECT @ActionAmount = SUM(ISNULL(ActionAmount,0))
					FROM ScoreCardSimulationTransMembers
				WHERE SimulationTransID		= @SimulationTransID
				  AND ISNULL(ScoreValue,0)	> 0

				UPDATE ScoreCardSimulationTrans
					SET ActionAmount = ISNULL(@ActionAmount,0)
				WHERE ID = @SimulationTransID

			END

			ELSE IF	 @ForEachEmployee	= 1
				 AND @ForEachMember		= 0
			BEGIN

				DECLARE SimulationTransEmployees CURSOR FOR
					SELECT ID , ScoreValue , ActualValue , TargetValue
						FROM ScoreCardSimulationTransEmployees
							WHERE SimulationTransID		= @SimulationTransID
							  AND ISNULL(ScoreValue,0)	> 0

				OPEN SimulationTransEmployees
				FETCH NEXT FROM SimulationTransEmployees INTO @SimulationTransEmployeeID , @ScoreValue , @ActualValue , @TargetValue

				WHILE @@FETCH_STATUS = 0
				BEGIN

					IF @DecliningSlices = 0
					BEGIN

						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
								@FixedAmount			= ISNULL(FixedAmount,0)			, 
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
											IIF(@PercentageFromValue	> 0	, @PercentageFromValue / 100 * @ActualValue	,
											IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

						UPDATE ScoreCardSimulationTransEmployees
							SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
								ActionAmount			= @ActionAmount
						WHERE ID = @SimulationTransEmployeeID

					END

					ELSE IF @DecliningSlices = 1
					BEGIN

						SELECT @Seq = Seq
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @Counter = 1

						WHILE ( @Counter <= @Seq )
						BEGIN

							SET @FixedAmount			= 0
							SET @PercentageFromValue	= 0
							SET @ActionOnDifference		= 0

							SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			, 
									@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
									@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
									@ToValue				= ToValue
								FROM ScoreCardActions
							WHERE ScoreCardID	= @ScoreCardID
							  AND Seq			= @Counter

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
												IIF(@PercentageFromValue	> 0	, @PercentageFromValue / 100 * @ActualValue	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

							UPDATE ScoreCardSimulationTransEmployees
								SET ScoreActionCategoryID	= @ScoreActionCategoryID					,
									ActionAmount			= ISNULL(@ActionAmount,0) + ActionAmount
							WHERE ID = @SimulationTransEmployeeID
							
							UPDATE ScoreCardSimulationTrans
								SET ScoreActionCategoryID = @ScoreActionCategoryID
							WHERE ID = @SimulationTransID

							SET @ActualValue = @ActualValue - @ToValue

							SET @Counter  = @Counter  + 1

						END

					END

					FETCH NEXT FROM SimulationTransEmployees INTO @SimulationTransEmployeeID , @ScoreValue , @ActualValue , @TargetValue

				END

				CLOSE SimulationTransEmployees
				DEALLOCATE SimulationTransEmployees

				SET @ActionAmount = 0

				SELECT @ActionAmount = SUM(ISNULL(ActionAmount,0))
					FROM ScoreCardSimulationTransEmployees
				WHERE SimulationTransID		= @SimulationTransID
				  AND ISNULL(ScoreValue,0)	> 0

				UPDATE ScoreCardSimulationTrans
					SET ActionAmount = ISNULL(@ActionAmount,0)
				WHERE ID = @SimulationTransID

			END

			ELSE IF	 @ForEachMember		= 0
				 AND @ForEachEmployee	= 0
			BEGIN

				IF @DecliningSlices = 0
				BEGIN

					SET @FixedAmount			= 0
					SET @PercentageFromValue	= 0
					SET @ActionOnDifference		= 0

					SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
							@FixedAmount			= ISNULL(FixedAmount,0)			, 
							@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
							@ActionOnDifference		= ISNULL(ActionOnDifference,0)
						FROM ScoreCardActions
					WHERE ScoreCardID	= @ScoreCardID
					  AND FromValue		<= @ScoreValue
					  AND ToValue		>= @ScoreValue

					SET @ActionAmount = 0

					SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
										IIF(@PercentageFromValue	> 0	, @PercentageFromValue / 100 * @ActualValue	,
										IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue			, 0	) ) )

					UPDATE ScoreCardSimulationTrans
						SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
							ActionAmount			= ISNULL(@ActionAmount,0)
					WHERE ID = @SimulationTransID

				END

				ELSE IF @DecliningSlices = 1
				BEGIN

					SELECT @Seq = Seq
						FROM ScoreCardActions
					WHERE ScoreCardID	= @ScoreCardID
					  AND FromValue		<= @ScoreValue
					  AND ToValue		>= @ScoreValue

					SET @ActionAmount = 0

					SET @Counter = 1

					WHILE ( @Counter <= @Seq )
					BEGIN

						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			, 
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
								@ToValue				= ToValue
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND Seq			= @Counter

						SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
											IIF(@PercentageFromValue	> 0	, @PercentageFromValue / 100 * @ActualValue	,
											IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

						UPDATE ScoreCardSimulationTrans
							SET ScoreActionCategoryID	= @ScoreActionCategoryID					,
								ActionAmount			= ISNULL(@ActionAmount,0) + ActionAmount
						WHERE ID = @SimulationTransID

						SET @ActualValue = @ActualValue - @ToValue

						SET @Counter = @Counter  + 1

					END

				END

			END

			ELSE
			BEGIN

				SET @ErrorMessage = 'There is score cards does not specify as for each member or employee or for all employees, Please specify'

				IF @LanguageID = 2
				SET @ErrorMessage = 'هناك بطاقات تسجيل لا تحدد كما هو الحال بالنسبة لكل عضو أو موظف أو لجميع الموظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM ScoreCardSimulationTrans INTO	@SimulationTransID	, @ScoreCardID		, @ForEachEmployee			, 
															@ForEachMember		, @DecliningSlices	, @ScoreActionCategoryID	,
															@ScoreValue			, @ActualValue		, @TargetValue

		END

		CLOSE ScoreCardSimulationTrans
		DEALLOCATE ScoreCardSimulationTrans

		DECLARE ScoreCardSimulationTrans_CommissionAmount CURSOR FOR
			SELECT	SCST.ID			, ScoreCardID				, SCST.ScoreActionCategoryID	, 
					ActionAmount	, ISNULL(ForEachEmployee,0)	, ISNULL(ForEachMember,0)
				FROM ScoreCardSimulationTrans	SCST
					INNER JOIN ScoreCards		SC		ON SC.ID = SCST.ScoreCardID
					WHERE SCST.SimulationID = @ID

		OPEN ScoreCardSimulationTrans_CommissionAmount
		FETCH NEXT FROM ScoreCardSimulationTrans_CommissionAmount INTO	@SimulationTransID	, @ScoreCardID		, @ScoreActionCategoryID , 
																		@ActionAmount		, @ForEachEmployee	, @ForEachMember

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @ActionAmount = DBO.Currency_GetRoundedValue(@ActionAmount, @MainCurrencyID, -1)

			UPDATE ScoreCardSimulationTransBeneficiaries
				SET CommissionAmount = @ActionAmount * BenefitPercentage / 100
			WHERE SimulationTransID = @SimulationTransID

			DECLARE SimulationTransBeneficiaries CURSOR FOR
				SELECT	ID	, BenefitTypeID	, ISNULL(CommissionAmount,0)
					FROM ScoreCardSimulationTransBeneficiaries
						WHERE SimulationTransID = @SimulationTransID
						  AND CommissionAmount	> 0

			OPEN SimulationTransBeneficiaries
			FETCH NEXT FROM SimulationTransBeneficiaries INTO	@SimulationTransBeneficiaryID	, @BenefitTypeID	, @CommissionAmount

			WHILE @@FETCH_STATUS = 0
			BEGIN

				IF @BenefitTypeID = 'Evenly'
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID

					IF ISNULL(@TransCount,0) = 0
						SET @TransCount = 1

					SET @CommissionAmount = @CommissionAmount / @TransCount

					SET @CommissionAmount = DBO.Currency_GetRoundedValue(@CommissionAmount, @MainCurrencyID, -1)

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET CommissionAmount = @CommissionAmount
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID
					
				END

				ELSE IF @BenefitTypeID = 'ActualTarget'
				BEGIN

					SET @ActualValue = 0

					SELECT @ActualValue = SUM(ActualValue)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID

					SET @CommissionAmount_T = @CommissionAmount / @ActualValue

					SET @ActualValue = 0

					DECLARE SimulationTransBeneficiaryEmployees CURSOR FOR
						SELECT ID , ActualValue
							FROM ScoreCardSimulationTransBeneficiaryEmployees
								WHERE SimulationTransBeneficiaryID	= @SimulationTransBeneficiaryID
								  AND ActualValue					> 0

					OPEN SimulationTransBeneficiaryEmployees
					FETCH NEXT FROM SimulationTransBeneficiaryEmployees INTO @SimulationTransBeneficiaryEmployeeID , @ActualValue

					WHILE @@FETCH_STATUS = 0
					BEGIN

						SET @CommissionAmount = @CommissionAmount_T * @ActualValue

						SET @CommissionAmount = DBO.Currency_GetRoundedValue(@CommissionAmount, @MainCurrencyID, -1)

						UPDATE ScoreCardSimulationTransBeneficiaryEmployees
							SET CommissionAmount = @CommissionAmount
						WHERE ID = @SimulationTransBeneficiaryEmployeeID

						FETCH NEXT FROM SimulationTransBeneficiaryEmployees INTO @SimulationTransBeneficiaryEmployeeID , @ActualValue

					END

					CLOSE SimulationTransBeneficiaryEmployees
					DEALLOCATE SimulationTransBeneficiaryEmployees

				END

				FETCH NEXT FROM SimulationTransBeneficiaries INTO	@SimulationTransBeneficiaryID	, @BenefitTypeID	, @CommissionAmount

			END

			CLOSE SimulationTransBeneficiaries
			DEALLOCATE SimulationTransBeneficiaries

			IF	@ForEachEmployee	= 0
			AND @ForEachMember		= 1
			BEGIN

				DECLARE SimulationTransMembers_CommissionAmount CURSOR FOR
					SELECT MemberTypeID , MemberID , ScoreActionCategoryID
						FROM ScoreCardSimulationTransMembers
							WHERE SimulationTransID		= @SimulationTransID
							  AND ScoreValue			> 0
							  AND ScoreActionCategoryID IS NOT NULL

				OPEN SimulationTransMembers_CommissionAmount
				FETCH NEXT FROM SimulationTransMembers_CommissionAmount INTO @MemberTypeID , @MemberID , @ScoreActionCategoryID

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @CommissionAmount = 0

					SELECT @CommissionAmount = SUM(CommissionAmount)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE MemberTypeID_Temp = @MemberTypeID
					  AND MemberID_Temp		= @MemberID
					  AND SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET CommissionAmount = ISNULL(@CommissionAmount,0) + ISNULL(CommissionAmount,0)
					WHERE ID = @SimulationTransID

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ScoreActionCategoryID = @ScoreActionCategoryID
					WHERE MemberTypeID_Temp = @MemberTypeID
					  AND MemberID_Temp		= @MemberID
					  AND SimulationTransID = @SimulationTransID

					FETCH NEXT FROM SimulationTransMembers_CommissionAmount INTO @MemberTypeID , @MemberID , @ScoreActionCategoryID

				END

				CLOSE SimulationTransMembers_CommissionAmount
				DEALLOCATE SimulationTransMembers_CommissionAmount

			END

			ELSE IF	 @ForEachEmployee	= 1
				 AND @ForEachMember		= 0
			BEGIN
			
				DECLARE SimulationTransEmployees_CommissionAmount CURSOR FOR
					SELECT EmpID , ScoreActionCategoryID , PositionID
						FROM ScoreCardSimulationTransEmployees
							WHERE SimulationTransID		= @SimulationTransID
							  AND ScoreValue			> 0
							  AND ScoreActionCategoryID IS NOT NULL

				OPEN SimulationTransEmployees_CommissionAmount
				FETCH NEXT FROM SimulationTransEmployees_CommissionAmount INTO @EmpID , @ScoreActionCategoryID , @PositionID

				WHILE @@FETCH_STATUS = 0
				BEGIN
				
					SET @CommissionAmount = 0

					SELECT @CommissionAmount = SUM(CommissionAmount)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE EmpID				= @EmpID
					  AND SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET CommissionAmount = ISNULL(@CommissionAmount,0) + ISNULL(CommissionAmount,0)
					WHERE ID = @SimulationTransID

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ScoreActionCategoryID = @ScoreActionCategoryID
					WHERE MemberID			= @PositionID
					  AND SimulationTransID = @SimulationTransID

					FETCH NEXT FROM SimulationTransEmployees_CommissionAmount INTO @EmpID , @ScoreActionCategoryID , @PositionID

				END

				CLOSE SimulationTransEmployees_CommissionAmount
				DEALLOCATE SimulationTransEmployees_CommissionAmount

			END

			ELSE IF	 @ForEachEmployee	= 0
				 AND @ForEachMember		= 0
			BEGIN

				SET @CommissionAmount = 0

				SELECT @CommissionAmount = SUM(CommissionAmount)
					FROM ScoreCardSimulationTransBeneficiaryEmployees
				WHERE SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTrans
					SET CommissionAmount = ISNULL(@CommissionAmount,0)
				WHERE ID = @SimulationTransID

				UPDATE ScoreCardSimulationTransBeneficiaryEmployees
					SET ScoreActionCategoryID = @ScoreActionCategoryID
				WHERE SimulationTransID = @SimulationTransID

			END

			FETCH NEXT FROM ScoreCardSimulationTrans_CommissionAmount INTO	@SimulationTransID	, @ScoreCardID		, @ScoreActionCategoryID , 
																			@ActionAmount		, @ForEachEmployee	, @ForEachMember

		END

		CLOSE ScoreCardSimulationTrans_CommissionAmount
		DEALLOCATE ScoreCardSimulationTrans_CommissionAmount
		
		UPDATE ScoreCardSimulations
			SET SimulationStatusID = 'Calculated'
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE ScoreCardSimulations_CalculateActionAmount_BACKUP
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_CalculateActionAmount_BACKUP]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @SimulationStatusID						VARCHAR(50)				DECLARE @ScoreCardMemberID					INT
	DECLARE @MemberTypeID							VARCHAR(50)				DECLARE @MemberID							INT

	DECLARE @SimulationTransID						INT						DECLARE @ScoreCardID						INT
	DECLARE @DecliningSlices						BIT						DECLARE @ScoreValue							DECIMAL(18,6)
	DECLARE @ActualValue							DECIMAL(18,6)			DECLARE @TargetValue						DECIMAL(18,6)

	DECLARE @ScoreActionCategoryID					INT						DECLARE @FixedAmount						DECIMAL(18,6)
	DECLARE @PercentageFromValue					DECIMAL(18,6)			DECLARE @ActionOnDifference					BIT
	DECLARE @ForEachEmployee						BIT						DECLARE @ForEachMember						BIT
	DECLARE @ActionAmount							DECIMAL(18,6)

	DECLARE @Counter								INT 
	DECLARE @Seq									INT						DECLARE @ToValue							DECIMAL(18,6)

	DECLARE @SimulationTransMemberID				INT						DECLARE @SimulationTransMemberPositionID	INT
	DECLARE @SimulationTransMemberPositionDetailsID	INT

	DECLARE @EmpID									INT						DECLARE @PositionID							INT

	DECLARE @SimulationTransEmployeeID				INT

	DECLARE @BenefitPercentage						DECIMAL(18,6)

	DECLARE @MainCurrencyID							VARCHAR(4)

	DECLARE @SimulationTransBeneficiaryID			INT						DECLARE @BenefitTypeID						VARCHAR(50)
	DECLARE @CommissionAmount						DECIMAL(18,6)			DECLARE @CommissionAmount_T					DECIMAL(18,6)
	DECLARE @SimulationTransBeneficiaryEmployeeID	INT

	DECLARE @TransCount								INT						DECLARE @ErrorMessage						VARCHAR(200)

	SELECT	@SimulationStatusID	= SimulationStatusID
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Calculated'
	BEGIN
	
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
		DECLARE ScoreCardSimulationTrans CURSOR FOR
			SELECT	SCST.ID					, SCST.ScoreCardID			, ISNULL(ForEachEmployee,0)	, 
					ISNULL(ForEachMember,0) , ISNULL(DecliningSlices,0) , SC.ScoreActionCategoryID	,
					SCST.ScoreValue			, SCST.ActualValue			, SCST.TargetValue
				FROM ScoreCardSimulationTrans	SCST
					INNER JOIN ScoreCards		SC		ON SC.ID = SCST.ScoreCardID
					WHERE SCST.SimulationID = @ID

		OPEN ScoreCardSimulationTrans
		FETCH NEXT FROM ScoreCardSimulationTrans INTO	@SimulationTransID	, @ScoreCardID		, @ForEachEmployee			, 
														@ForEachMember		, @DecliningSlices	, @ScoreActionCategoryID	,
														@ScoreValue			, @ActualValue		, @TargetValue

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF	@ForEachMember		= 1
			AND @ForEachEmployee	= 0
			BEGIN

				DECLARE SimulationTransMembers CURSOR FOR
					SELECT ID , ScoreValue , ActualValue , TargetValue
						FROM ScoreCardSimulationTransMembers
							WHERE SimulationTransID		= @SimulationTransID
							  AND ISNULL(ScoreValue,0)	> 0

				OPEN SimulationTransMembers
				FETCH NEXT FROM SimulationTransMembers INTO @SimulationTransMemberID , @ScoreValue , @ActualValue , @TargetValue

				WHILE @@FETCH_STATUS = 0
				BEGIN

					IF @DecliningSlices = 0
					BEGIN

						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
								@FixedAmount			= ISNULL(FixedAmount,0)			, 
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
											IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
											IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

						UPDATE ScoreCardSimulationTransMembers
							SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
								ActionAmount			= ISNULL(@ActionAmount,0)
						WHERE ID = @SimulationTransMemberID

					END

					ELSE IF @DecliningSlices = 1
					BEGIN

						SELECT @Seq = Seq
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @Counter = 1

						WHILE ( @Counter <= @Seq )
						BEGIN

							SET @FixedAmount			= 0
							SET @PercentageFromValue	= 0
							SET @ActionOnDifference		= 0

							SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			, 
									@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
									@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
									@ToValue				= ToValue
								FROM ScoreCardActions
							WHERE ScoreCardID	= @ScoreCardID
							  AND Seq			= @Counter

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
												IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

							UPDATE ScoreCardSimulationTransMembers
								SET ScoreActionCategoryID	= @ScoreActionCategoryID					,
									ActionAmount			= ISNULL(@ActionAmount,0) + ActionAmount
							WHERE ID = @SimulationTransMemberID

							UPDATE ScoreCardSimulationTrans
								SET ScoreActionCategoryID = @ScoreActionCategoryID
							WHERE ID = @SimulationTransID

							SET @ActualValue = @ActualValue - @ToValue

							SET @Counter  = @Counter  + 1

						END

					END

					FETCH NEXT FROM SimulationTransMembers INTO @SimulationTransMemberID , @ScoreValue , @ActualValue , @TargetValue

				END

				CLOSE SimulationTransMembers
				DEALLOCATE SimulationTransMembers

				SET @ActionAmount = 0

				SELECT @ActionAmount = SUM(ISNULL(ActionAmount,0))
					FROM ScoreCardSimulationTransMembers
				WHERE SimulationTransID		= @SimulationTransID
				  AND ISNULL(ScoreValue,0)	> 0

				UPDATE ScoreCardSimulationTrans
					SET ActionAmount = ISNULL(@ActionAmount,0)
				WHERE ID = @SimulationTransID

			END

			ELSE IF	 @ForEachEmployee	= 1
				 AND @ForEachMember		= 0
			BEGIN

				DECLARE SimulationTransEmployees CURSOR FOR
					SELECT ID , ScoreValue , ActualValue , TargetValue
						FROM ScoreCardSimulationTransEmployees
							WHERE SimulationTransID		= @SimulationTransID
							  AND ISNULL(ScoreValue,0)	> 0

				OPEN SimulationTransEmployees
				FETCH NEXT FROM SimulationTransEmployees INTO @SimulationTransEmployeeID , @ScoreValue , @ActualValue , @TargetValue

				WHILE @@FETCH_STATUS = 0
				BEGIN

					IF @DecliningSlices = 0
					BEGIN

						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
								@FixedAmount			= ISNULL(FixedAmount,0)			, 
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
											IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
											IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

						UPDATE ScoreCardSimulationTransEmployees
							SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
								ActionAmount			= @ActionAmount
						WHERE ID = @SimulationTransEmployeeID

					END

					ELSE IF @DecliningSlices = 1
					BEGIN

						SELECT @Seq = Seq
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @Counter = 1

						WHILE ( @Counter <= @Seq )
						BEGIN

							SET @FixedAmount			= 0
							SET @PercentageFromValue	= 0
							SET @ActionOnDifference		= 0

							SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			, 
									@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
									@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
									@ToValue				= ToValue
								FROM ScoreCardActions
							WHERE ScoreCardID	= @ScoreCardID
							  AND Seq			= @Counter

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
												IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

							UPDATE ScoreCardSimulationTransEmployees
								SET ScoreActionCategoryID	= @ScoreActionCategoryID					,
									ActionAmount			= ISNULL(@ActionAmount,0) + ActionAmount
							WHERE ID = @SimulationTransEmployeeID
							
							UPDATE ScoreCardSimulationTrans
								SET ScoreActionCategoryID = @ScoreActionCategoryID
							WHERE ID = @SimulationTransID

							SET @ActualValue = @ActualValue - @ToValue

							SET @Counter  = @Counter  + 1

						END

					END

					FETCH NEXT FROM SimulationTransEmployees INTO @SimulationTransEmployeeID , @ScoreValue , @ActualValue , @TargetValue

				END

				CLOSE SimulationTransEmployees
				DEALLOCATE SimulationTransEmployees

				SET @ActionAmount = 0

				SELECT @ActionAmount = SUM(ISNULL(ActionAmount,0))
					FROM ScoreCardSimulationTransEmployees
				WHERE SimulationTransID		= @SimulationTransID
				  AND ISNULL(ScoreValue,0)	> 0

				UPDATE ScoreCardSimulationTrans
					SET ActionAmount = ISNULL(@ActionAmount,0)
				WHERE ID = @SimulationTransID

			END

			ELSE IF	 @ForEachMember		= 0
				 AND @ForEachEmployee	= 0
			BEGIN

				IF @DecliningSlices = 0
				BEGIN

					SET @FixedAmount			= 0
					SET @PercentageFromValue	= 0
					SET @ActionOnDifference		= 0

					SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
							@FixedAmount			= ISNULL(FixedAmount,0)			, 
							@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
							@ActionOnDifference		= ISNULL(ActionOnDifference,0)
						FROM ScoreCardActions
					WHERE ScoreCardID	= @ScoreCardID
					  AND FromValue		<= @ScoreValue
					  AND ToValue		>= @ScoreValue

					SET @ActionAmount = 0

					SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
										IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
										IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue			, 0	) ) )

					UPDATE ScoreCardSimulationTrans
						SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
							ActionAmount			= ISNULL(@ActionAmount,0)
					WHERE ID = @SimulationTransID

				END

				ELSE IF @DecliningSlices = 1
				BEGIN

					SELECT @Seq = Seq
						FROM ScoreCardActions
					WHERE ScoreCardID	= @ScoreCardID
					  AND FromValue		<= @ScoreValue
					  AND ToValue		>= @ScoreValue

					SET @ActionAmount = 0

					SET @Counter = 1

					WHILE ( @Counter <= @Seq )
					BEGIN

						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			, 
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
								@ToValue				= ToValue
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND Seq			= @Counter

						SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
											IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
											IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

						UPDATE ScoreCardSimulationTrans
							SET ScoreActionCategoryID	= @ScoreActionCategoryID					,
								ActionAmount			= ISNULL(@ActionAmount,0) + ActionAmount
						WHERE ID = @SimulationTransID

						SET @ActualValue = @ActualValue - @ToValue

						SET @Counter = @Counter  + 1

					END

				END

			END

			ELSE
			BEGIN

				SET @ErrorMessage = 'There is score cards does not specify as for each member or employee or for all employees, Please specify'

				IF @LanguageID = 2
				SET @ErrorMessage = 'هناك بطاقات تسجيل لا تحدد كما هو الحال بالنسبة لكل عضو أو موظف أو لجميع الموظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM ScoreCardSimulationTrans INTO	@SimulationTransID	, @ScoreCardID		, @ForEachEmployee			, 
															@ForEachMember		, @DecliningSlices	, @ScoreActionCategoryID	,
															@ScoreValue			, @ActualValue		, @TargetValue

		END

		CLOSE ScoreCardSimulationTrans
		DEALLOCATE ScoreCardSimulationTrans

		DECLARE ScoreCardSimulationTrans_CommissionAmount CURSOR FOR
			SELECT	SCST.ID			, ScoreCardID				, SCST.ScoreActionCategoryID	, 
					ActionAmount	, ISNULL(ForEachEmployee,0)	, ISNULL(ForEachMember,0)
				FROM ScoreCardSimulationTrans	SCST
					INNER JOIN ScoreCards		SC		ON SC.ID = SCST.ScoreCardID
					WHERE SCST.SimulationID = @ID

		OPEN ScoreCardSimulationTrans_CommissionAmount
		FETCH NEXT FROM ScoreCardSimulationTrans_CommissionAmount INTO	@SimulationTransID	, @ScoreCardID		, @ScoreActionCategoryID , 
																		@ActionAmount		, @ForEachEmployee	, @ForEachMember

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @ActionAmount = DBO.Currency_GetRoundedValue(@ActionAmount, @MainCurrencyID, -1)

			UPDATE ScoreCardSimulationTransBeneficiaries
				SET CommissionAmount = @ActionAmount * BenefitPercentage / 100
			WHERE SimulationTransID = @SimulationTransID

			DECLARE SimulationTransBeneficiaries CURSOR FOR
				SELECT	ID	, BenefitTypeID	, ISNULL(CommissionAmount,0)
					FROM ScoreCardSimulationTransBeneficiaries
						WHERE SimulationTransID = @SimulationTransID
						  AND CommissionAmount	> 0

			OPEN SimulationTransBeneficiaries
			FETCH NEXT FROM SimulationTransBeneficiaries INTO	@SimulationTransBeneficiaryID	, @BenefitTypeID	, @CommissionAmount

			WHILE @@FETCH_STATUS = 0
			BEGIN

				IF @BenefitTypeID = 'Evenly'
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID

					IF ISNULL(@TransCount,0) = 0
						SET @TransCount = 1

					SET @CommissionAmount = @CommissionAmount / @TransCount

					SET @CommissionAmount = DBO.Currency_GetRoundedValue(@CommissionAmount, @MainCurrencyID, -1)

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET CommissionAmount = @CommissionAmount
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID
					
				END

				ELSE IF @BenefitTypeID = 'ActualTarget'
				BEGIN

					SET @ActualValue = 0

					SELECT @ActualValue = SUM(ActualValue)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID

					SET @CommissionAmount_T = @CommissionAmount / @ActualValue

					SET @ActualValue = 0

					DECLARE SimulationTransBeneficiaryEmployees CURSOR FOR
						SELECT ID , ActualValue
							FROM ScoreCardSimulationTransBeneficiaryEmployees
								WHERE SimulationTransBeneficiaryID	= @SimulationTransBeneficiaryID
								  AND ActualValue					> 0

					OPEN SimulationTransBeneficiaryEmployees
					FETCH NEXT FROM SimulationTransBeneficiaryEmployees INTO @SimulationTransBeneficiaryEmployeeID , @ActualValue

					WHILE @@FETCH_STATUS = 0
					BEGIN

						SET @CommissionAmount = @CommissionAmount_T * @ActualValue

						SET @CommissionAmount = DBO.Currency_GetRoundedValue(@CommissionAmount, @MainCurrencyID, -1)

						UPDATE ScoreCardSimulationTransBeneficiaryEmployees
							SET CommissionAmount = @CommissionAmount
						WHERE ID = @SimulationTransBeneficiaryEmployeeID

						FETCH NEXT FROM SimulationTransBeneficiaryEmployees INTO @SimulationTransBeneficiaryEmployeeID , @ActualValue

					END

					CLOSE SimulationTransBeneficiaryEmployees
					DEALLOCATE SimulationTransBeneficiaryEmployees

				END

				FETCH NEXT FROM SimulationTransBeneficiaries INTO	@SimulationTransBeneficiaryID	, @BenefitTypeID	, @CommissionAmount

			END

			CLOSE SimulationTransBeneficiaries
			DEALLOCATE SimulationTransBeneficiaries

			IF	@ForEachEmployee	= 0
			AND @ForEachMember		= 1
			BEGIN

				DECLARE SimulationTransMembers_CommissionAmount CURSOR FOR
					SELECT MemberTypeID , MemberID , ScoreActionCategoryID
						FROM ScoreCardSimulationTransMembers
							WHERE SimulationTransID		= @SimulationTransID
							  AND ScoreValue			> 0
							  AND ScoreActionCategoryID IS NOT NULL

				OPEN SimulationTransMembers_CommissionAmount
				FETCH NEXT FROM SimulationTransMembers_CommissionAmount INTO @MemberTypeID , @MemberID , @ScoreActionCategoryID

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @CommissionAmount = 0

					SELECT @CommissionAmount = SUM(CommissionAmount)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE MemberTypeID_Temp = @MemberTypeID
					  AND MemberID_Temp		= @MemberID
					  AND SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET CommissionAmount = ISNULL(@CommissionAmount,0) + ISNULL(CommissionAmount,0)
					WHERE ID = @SimulationTransID

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ScoreActionCategoryID = @ScoreActionCategoryID
					WHERE MemberTypeID_Temp = @MemberTypeID
					  AND MemberID_Temp		= @MemberID
					  AND SimulationTransID = @SimulationTransID

					FETCH NEXT FROM SimulationTransMembers_CommissionAmount INTO @MemberTypeID , @MemberID , @ScoreActionCategoryID

				END

				CLOSE SimulationTransMembers_CommissionAmount
				DEALLOCATE SimulationTransMembers_CommissionAmount

			END

			ELSE IF	 @ForEachEmployee	= 1
				 AND @ForEachMember		= 0
			BEGIN
			
				DECLARE SimulationTransEmployees_CommissionAmount CURSOR FOR
					SELECT EmpID , ScoreActionCategoryID , PositionID
						FROM ScoreCardSimulationTransEmployees
							WHERE SimulationTransID		= @SimulationTransID
							  AND ScoreValue			> 0
							  AND ScoreActionCategoryID IS NOT NULL

				OPEN SimulationTransEmployees_CommissionAmount
				FETCH NEXT FROM SimulationTransEmployees_CommissionAmount INTO @EmpID , @ScoreActionCategoryID , @PositionID

				WHILE @@FETCH_STATUS = 0
				BEGIN
				
					SET @CommissionAmount = 0

					SELECT @CommissionAmount = SUM(CommissionAmount)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE EmpID				= @EmpID
					  AND SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET CommissionAmount = ISNULL(@CommissionAmount,0) + ISNULL(CommissionAmount,0)
					WHERE ID = @SimulationTransID

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ScoreActionCategoryID = @ScoreActionCategoryID
					WHERE MemberID			= @PositionID
					  AND SimulationTransID = @SimulationTransID

					FETCH NEXT FROM SimulationTransEmployees_CommissionAmount INTO @EmpID , @ScoreActionCategoryID , @PositionID

				END

				CLOSE SimulationTransEmployees_CommissionAmount
				DEALLOCATE SimulationTransEmployees_CommissionAmount

			END

			ELSE IF	 @ForEachEmployee	= 0
				 AND @ForEachMember		= 0
			BEGIN

				SET @CommissionAmount = 0

				SELECT @CommissionAmount = SUM(CommissionAmount)
					FROM ScoreCardSimulationTransBeneficiaryEmployees
				WHERE SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTrans
					SET CommissionAmount = ISNULL(@CommissionAmount,0)
				WHERE ID = @SimulationTransID

				UPDATE ScoreCardSimulationTransBeneficiaryEmployees
					SET ScoreActionCategoryID = @ScoreActionCategoryID
				WHERE SimulationTransID = @SimulationTransID

			END

			FETCH NEXT FROM ScoreCardSimulationTrans_CommissionAmount INTO	@SimulationTransID	, @ScoreCardID		, @ScoreActionCategoryID , 
																			@ActionAmount		, @ForEachEmployee	, @ForEachMember

		END

		CLOSE ScoreCardSimulationTrans_CommissionAmount
		DEALLOCATE ScoreCardSimulationTrans_CommissionAmount

	END

END


-- SQL_STORED_PROCEDURE ScoreCardSimulations_CalculateActionAmount_NEW

-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_CalculateActionAmount_NEW]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @SimulationStatusID						VARCHAR(50)				DECLARE @ScoreCardMemberID					INT
	DECLARE @MemberTypeID							VARCHAR(50)				DECLARE @MemberID							INT

	DECLARE @SimulationTransID						INT						DECLARE @ScoreCardID						INT
	DECLARE @DecliningSlices						BIT						DECLARE @ScoreValue							DECIMAL(18,6)
	DECLARE @ActualValue							DECIMAL(18,6)			DECLARE @TargetValue						DECIMAL(18,6)

	DECLARE @ScoreActionCategoryID					INT						DECLARE @FixedAmount						DECIMAL(18,6)
	DECLARE @PercentageFromValue					DECIMAL(18,6)			DECLARE @ActionOnDifference					BIT
	DECLARE @ForEachEmployee						BIT						DECLARE @ForEachMember						BIT
	DECLARE @ActionAmount							DECIMAL(18,6)			DECLARE @ActionAmount_T						DECIMAL(18,6)

	DECLARE @Counter								INT						DECLARE @Seq								INT
	DECLARE @ToValue								DECIMAL(18,6)			DECLARE @FromValue							DECIMAL(18,6)

	DECLARE @SimulationTransMemberID				INT						DECLARE @SimulationTransMemberPositionID	INT
	DECLARE @SimulationTransMemberPositionDetailsID	INT

	DECLARE @EmpID									INT						DECLARE @PositionID							INT

	DECLARE @SimulationTransEmployeeID				INT

	DECLARE @BenefitPercentage						DECIMAL(18,6)

	DECLARE @MainCurrencyID							VARCHAR(4)

	DECLARE @SimulationTransBeneficiaryID			INT						DECLARE @BenefitTypeID						VARCHAR(50)
	DECLARE @CommissionAmount						DECIMAL(18,6)			DECLARE @CommissionAmount_T					DECIMAL(18,6)
	DECLARE @SimulationTransBeneficiaryEmployeeID	INT

	DECLARE @TransCount								INT						DECLARE @ErrorMessage						VARCHAR(200)

	SELECT	@SimulationStatusID	= SimulationStatusID
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Fetched'
	BEGIN
	
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
	
		DECLARE ScoreCardSimulationTrans_D CURSOR FOR
			SELECT	SCST.ID						, SCST.ScoreCardID				, ISNULL(ForEachEmployee,0)		, 
					ISNULL(ForEachMember,0)		, ISNULL(DecliningSlices,0)		, SC.ScoreActionCategoryID		,
					ISNULL(SCST.ScoreValue, 0)	, ISNULL(SCST.ActualValue, 0)	, ISNULL(SCST.TargetValue, 0)
				FROM ScoreCardSimulationTrans	SCST
					INNER JOIN ScoreCards		SC		ON SC.ID = SCST.ScoreCardID
					WHERE SCST.SimulationID = @ID

		OPEN ScoreCardSimulationTrans_D
		FETCH NEXT FROM ScoreCardSimulationTrans_D INTO	@SimulationTransID	, @ScoreCardID		, @ForEachEmployee			, 
														@ForEachMember		, @DecliningSlices	, @ScoreActionCategoryID	,
														@ScoreValue			, @ActualValue		, @TargetValue

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF	@ForEachMember		= 1
			AND @ForEachEmployee	= 0
			BEGIN

				DECLARE SimulationTransMembers CURSOR FOR
					SELECT ID , ScoreValue , ActualValue , TargetValue
						FROM ScoreCardSimulationTransMembers
							WHERE SimulationTransID		= @SimulationTransID
							  AND ISNULL(ScoreValue,0)	> 0

				OPEN SimulationTransMembers
				FETCH NEXT FROM SimulationTransMembers INTO @SimulationTransMemberID , @ScoreValue , @ActualValue , @TargetValue

				WHILE @@FETCH_STATUS = 0
				BEGIN

					IF @DecliningSlices = 0
					BEGIN

						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
								@FixedAmount			= ISNULL(FixedAmount,0)			, 
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
											IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
											IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

						UPDATE ScoreCardSimulationTransMembers
							SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
								ActionAmount			= ISNULL(@ActionAmount,0)
						WHERE ID = @SimulationTransMemberID

					END

					ELSE IF @DecliningSlices = 1
					BEGIN

						SELECT @Seq = Seq
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @Counter = 1

						WHILE ( @Counter <= @Seq )
						BEGIN

							SET @FixedAmount			= 0
							SET @PercentageFromValue	= 0
							SET @ActionOnDifference		= 0

							SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			, 
									@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
									@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
									@ToValue				= ToValue
								FROM ScoreCardActions
							WHERE ScoreCardID	= @ScoreCardID
							  AND Seq			= @Counter

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
												IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

							UPDATE ScoreCardSimulationTransMembers
								SET ScoreActionCategoryID	= @ScoreActionCategoryID					,
									ActionAmount			= ISNULL(@ActionAmount,0) + ActionAmount
							WHERE ID = @SimulationTransMemberID

							UPDATE ScoreCardSimulationTrans
								SET ScoreActionCategoryID = @ScoreActionCategoryID
							WHERE ID = @SimulationTransID

							SET @ActualValue = @ActualValue - @ToValue

							SET @Counter  = @Counter  + 1

						END

					END

					FETCH NEXT FROM SimulationTransMembers INTO @SimulationTransMemberID , @ScoreValue , @ActualValue , @TargetValue

				END

				CLOSE SimulationTransMembers
				DEALLOCATE SimulationTransMembers

				SET @ActionAmount = 0

				SELECT @ActionAmount = SUM(ISNULL(ActionAmount,0))
					FROM ScoreCardSimulationTransMembers
				WHERE SimulationTransID		= @SimulationTransID
				  AND ISNULL(ScoreValue,0)	> 0

				UPDATE ScoreCardSimulationTrans
					SET ActionAmount = ISNULL(@ActionAmount,0)
				WHERE ID = @SimulationTransID

			END

			ELSE IF	 @ForEachEmployee	= 1
				 AND @ForEachMember		= 0
			BEGIN

				DECLARE SimulationTransEmployees CURSOR FOR
					SELECT ID , ScoreValue , ActualValue , TargetValue
						FROM ScoreCardSimulationTransEmployees
							WHERE SimulationTransID		= @SimulationTransID
							  AND ISNULL(ScoreValue,0)	> 0

				OPEN SimulationTransEmployees
				FETCH NEXT FROM SimulationTransEmployees INTO @SimulationTransEmployeeID , @ScoreValue , @ActualValue , @TargetValue

				WHILE @@FETCH_STATUS = 0
				BEGIN

					IF @DecliningSlices = 0
					BEGIN

						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
								@FixedAmount			= ISNULL(FixedAmount,0)			, 
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
											IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
											IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

						UPDATE ScoreCardSimulationTransEmployees
							SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
								ActionAmount			= @ActionAmount
						WHERE ID = @SimulationTransEmployeeID

					END

					ELSE IF @DecliningSlices = 1
					BEGIN

						SELECT @Seq = Seq
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND FromValue		<= @ScoreValue
						  AND ToValue		>= @ScoreValue

						SET @ActionAmount = 0

						SET @Counter = 1

						WHILE ( @Counter <= @Seq )
						BEGIN

							SET @FixedAmount			= 0
							SET @PercentageFromValue	= 0
							SET @ActionOnDifference		= 0

							SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			, 
									@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
									@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
									@ToValue				= ToValue
								FROM ScoreCardActions
							WHERE ScoreCardID	= @ScoreCardID
							  AND Seq			= @Counter

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
												IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0		) ) )

							UPDATE ScoreCardSimulationTransEmployees
								SET ScoreActionCategoryID	= @ScoreActionCategoryID					,
									ActionAmount			= ISNULL(@ActionAmount,0) + ActionAmount
							WHERE ID = @SimulationTransEmployeeID
							
							UPDATE ScoreCardSimulationTrans
								SET ScoreActionCategoryID = @ScoreActionCategoryID
							WHERE ID = @SimulationTransID

							SET @ActualValue = @ActualValue - @ToValue

							SET @Counter  = @Counter  + 1

						END

					END

					FETCH NEXT FROM SimulationTransEmployees INTO @SimulationTransEmployeeID , @ScoreValue , @ActualValue , @TargetValue

				END

				CLOSE SimulationTransEmployees
				DEALLOCATE SimulationTransEmployees

				SET @ActionAmount = 0

				SELECT @ActionAmount = SUM(ISNULL(ActionAmount,0))
					FROM ScoreCardSimulationTransEmployees
				WHERE SimulationTransID		= @SimulationTransID
				  AND ISNULL(ScoreValue,0)	> 0

				UPDATE ScoreCardSimulationTrans
					SET ActionAmount = ISNULL(@ActionAmount,0)
				WHERE ID = @SimulationTransID

			END

			ELSE IF	 @ForEachMember		= 0
				 AND @ForEachEmployee	= 0
			BEGIN

				IF @DecliningSlices = 0
				BEGIN

					SET @FixedAmount			= 0
					SET @PercentageFromValue	= 0
					SET @ActionOnDifference		= 0

					SELECT	@ScoreActionCategoryID	= ScoreActionCategoryID			, 
							@FixedAmount			= ISNULL(FixedAmount,0)			, 
							@PercentageFromValue	= ISNULL(PercentageFromValue,0)	, 
							@ActionOnDifference		= ISNULL(ActionOnDifference,0)
						FROM ScoreCardActions
					WHERE ScoreCardID	= @ScoreCardID
					  AND FromValue		<= @ScoreValue
					  AND ToValue		>= @ScoreValue

					SET @ActionAmount = 0

					SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount							, 
										IIF(@PercentageFromValue	> 0	, @PercentageFromValue * @ActualValue	,
										IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue			, 0	) ) )

					UPDATE ScoreCardSimulationTrans
						SET ScoreActionCategoryID	= @ScoreActionCategoryID	,
							ActionAmount			= ISNULL(@ActionAmount,0)
					WHERE ID = @SimulationTransID

				END

				ELSE IF @DecliningSlices = 1
				BEGIN
					
					SET @Seq = 0

					SELECT @Seq = Seq
						FROM ScoreCardActions
					WHERE ScoreCardID	= @ScoreCardID
					  AND FromValue		<= @ScoreValue
					  AND ToValue		>= @ScoreValue

					SET @Counter = 1

					WHILE (@Counter <= @Seq)
					BEGIN

						SET @ActionAmount = 0
						SET @FixedAmount			= 0
						SET @PercentageFromValue	= 0
						SET @ActionOnDifference		= 0

						SELECT	@FixedAmount			= ISNULL(FixedAmount,0)			,
								@PercentageFromValue	= ISNULL(PercentageFromValue,0)	,
								@ActionOnDifference		= ISNULL(ActionOnDifference,0)	,
								@ToValue				= ISNULL(ToValue,0)				,
								@FromValue				= ISNULL(FromValue,0)
							FROM ScoreCardActions
						WHERE ScoreCardID	= @ScoreCardID
						  AND Seq			= @Counter
						
						IF @Counter = 1
						BEGIN

							SET @ActionAmount_T = 0

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount															,
												IIF(@PercentageFromValue	> 0	, (@PercentageFromValue * @ToValue * @TargetValue / 100.00 / 100.00)	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0										) ) )

						END

						ELSE IF @Counter BETWEEN 1 AND ( @Seq - 1 )
						BEGIN

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount													,
												IIF(@PercentageFromValue	> 0	, 
													( @PercentageFromValue / 100.00 * (@ToValue/ 100.00 - @FromValue/ 100.00) * @TargetValue )	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0								) ) )

						END

						ELSE 
						IF @Counter = @Seq
						BEGIN

							SET @ActionAmount = IIF(@FixedAmount			> 0	, @FixedAmount																		,
												IIF(@PercentageFromValue	> 0	, 
													( @PercentageFromValue / 100.00 * ( @ActualValue / @TargetValue - @FromValue / 100.00) * @TargetValue	)	,
												IIF(@ActionOnDifference		= 1	, @ActualValue - @TargetValue , 0													) ) )

						END

						SET @ActionAmount_T = ISNULL(@ActionAmount,0) + ISNULL(@ActionAmount_T,0)

						SET @Counter = @Counter  + 1

					END

					UPDATE ScoreCardSimulationTrans
						SET ScoreActionCategoryID = @ScoreActionCategoryID	,
							ActionAmount = ISNULL(@ActionAmount_T,0)
					WHERE ID = @SimulationTransID
				
				END

			END

			ELSE
			BEGIN

				SET @ErrorMessage = 'There is score cards does not specify as for each member or employee or for all employees, Please specify'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك بطاقات تسجيل لا تحدد كما هو الحال بالنسبة لكل عضو أو موظف أو لجميع الموظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM ScoreCardSimulationTrans_D INTO	@SimulationTransID	, @ScoreCardID		, @ForEachEmployee			, 
															@ForEachMember		, @DecliningSlices	, @ScoreActionCategoryID	,
															@ScoreValue			, @ActualValue		, @TargetValue

		END

		CLOSE ScoreCardSimulationTrans_D
		DEALLOCATE ScoreCardSimulationTrans_D

		DECLARE ScoreCardSimulationTrans_CommissionAmount CURSOR FOR
			SELECT	SCST.ID			, ScoreCardID				, SCST.ScoreActionCategoryID	, 
					ActionAmount	, ISNULL(ForEachEmployee,0)	, ISNULL(ForEachMember,0)
				FROM ScoreCardSimulationTrans	SCST
					INNER JOIN ScoreCards		SC		ON SC.ID = SCST.ScoreCardID
					WHERE SCST.SimulationID = @ID

		OPEN ScoreCardSimulationTrans_CommissionAmount
		FETCH NEXT FROM ScoreCardSimulationTrans_CommissionAmount INTO	@SimulationTransID	, @ScoreCardID		, @ScoreActionCategoryID , 
																		@ActionAmount		, @ForEachEmployee	, @ForEachMember

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @ActionAmount = DBO.Currency_GetRoundedValue(@ActionAmount, @MainCurrencyID, -1)

			UPDATE ScoreCardSimulationTransBeneficiaries
				SET CommissionAmount = @ActionAmount * BenefitPercentage / 100
			WHERE SimulationTransID = @SimulationTransID

			DECLARE SimulationTransBeneficiaries CURSOR FOR
				SELECT	ID	, BenefitTypeID	, ISNULL(CommissionAmount,0)
					FROM ScoreCardSimulationTransBeneficiaries
						WHERE SimulationTransID = @SimulationTransID
						  AND CommissionAmount	> 0

			OPEN SimulationTransBeneficiaries
			FETCH NEXT FROM SimulationTransBeneficiaries INTO	@SimulationTransBeneficiaryID	, @BenefitTypeID	, @CommissionAmount

			WHILE @@FETCH_STATUS = 0
			BEGIN

				IF @BenefitTypeID = 'Evenly'
				BEGIN

					SET @TransCount = 0

					SELECT @TransCount = COUNT(ID)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID

					IF ISNULL(@TransCount,0) = 0
						SET @TransCount = 1

					SET @CommissionAmount = @CommissionAmount / @TransCount

					SET @CommissionAmount = DBO.Currency_GetRoundedValue(@CommissionAmount, @MainCurrencyID, -1)

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET CommissionAmount = @CommissionAmount
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID
					
				END

				ELSE IF @BenefitTypeID = 'ActualTarget'
				BEGIN

					SET @ActualValue = 0

					SELECT @ActualValue = SUM(ActualValue)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE SimulationTransBeneficiaryID = @SimulationTransBeneficiaryID

					SET @CommissionAmount_T = @CommissionAmount / @ActualValue

					SET @ActualValue = 0

					DECLARE SimulationTransBeneficiaryEmployees CURSOR FOR
						SELECT ID , ActualValue
							FROM ScoreCardSimulationTransBeneficiaryEmployees
								WHERE SimulationTransBeneficiaryID	= @SimulationTransBeneficiaryID
								  AND ActualValue					> 0

					OPEN SimulationTransBeneficiaryEmployees
					FETCH NEXT FROM SimulationTransBeneficiaryEmployees INTO @SimulationTransBeneficiaryEmployeeID , @ActualValue

					WHILE @@FETCH_STATUS = 0
					BEGIN

						SET @CommissionAmount = @CommissionAmount_T * @ActualValue

						SET @CommissionAmount = DBO.Currency_GetRoundedValue(@CommissionAmount, @MainCurrencyID, -1)

						UPDATE ScoreCardSimulationTransBeneficiaryEmployees
							SET CommissionAmount = @CommissionAmount
						WHERE ID = @SimulationTransBeneficiaryEmployeeID

						FETCH NEXT FROM SimulationTransBeneficiaryEmployees INTO @SimulationTransBeneficiaryEmployeeID , @ActualValue

					END

					CLOSE SimulationTransBeneficiaryEmployees
					DEALLOCATE SimulationTransBeneficiaryEmployees

				END

				FETCH NEXT FROM SimulationTransBeneficiaries INTO	@SimulationTransBeneficiaryID	, @BenefitTypeID	, @CommissionAmount

			END

			CLOSE SimulationTransBeneficiaries
			DEALLOCATE SimulationTransBeneficiaries

			IF	@ForEachEmployee	= 0
			AND @ForEachMember		= 1
			BEGIN

				DECLARE SimulationTransMembers_CommissionAmount CURSOR FOR
					SELECT MemberTypeID , MemberID , ScoreActionCategoryID
						FROM ScoreCardSimulationTransMembers
							WHERE SimulationTransID		= @SimulationTransID
							  AND ScoreValue			> 0
							  AND ScoreActionCategoryID IS NOT NULL

				OPEN SimulationTransMembers_CommissionAmount
				FETCH NEXT FROM SimulationTransMembers_CommissionAmount INTO @MemberTypeID , @MemberID , @ScoreActionCategoryID

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @CommissionAmount = 0

					SELECT @CommissionAmount = SUM(CommissionAmount)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE MemberTypeID_Temp = @MemberTypeID
					  AND MemberID_Temp		= @MemberID
					  AND SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET CommissionAmount = ISNULL(@CommissionAmount,0) + ISNULL(CommissionAmount,0)
					WHERE ID = @SimulationTransID

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ScoreActionCategoryID = @ScoreActionCategoryID
					WHERE MemberTypeID_Temp = @MemberTypeID
					  AND MemberID_Temp		= @MemberID
					  AND SimulationTransID = @SimulationTransID

					FETCH NEXT FROM SimulationTransMembers_CommissionAmount INTO @MemberTypeID , @MemberID , @ScoreActionCategoryID

				END

				CLOSE SimulationTransMembers_CommissionAmount
				DEALLOCATE SimulationTransMembers_CommissionAmount

			END

			ELSE IF	 @ForEachEmployee	= 1
				 AND @ForEachMember		= 0
			BEGIN
			
				DECLARE SimulationTransEmployees_CommissionAmount CURSOR FOR
					SELECT EmpID , ScoreActionCategoryID , PositionID
						FROM ScoreCardSimulationTransEmployees
							WHERE SimulationTransID		= @SimulationTransID
							  AND ScoreValue			> 0
							  AND ScoreActionCategoryID IS NOT NULL

				OPEN SimulationTransEmployees_CommissionAmount
				FETCH NEXT FROM SimulationTransEmployees_CommissionAmount INTO @EmpID , @ScoreActionCategoryID , @PositionID

				WHILE @@FETCH_STATUS = 0
				BEGIN
				
					SET @CommissionAmount = 0

					SELECT @CommissionAmount = SUM(CommissionAmount)
						FROM ScoreCardSimulationTransBeneficiaryEmployees
					WHERE EmpID				= @EmpID
					  AND SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET CommissionAmount = ISNULL(@CommissionAmount,0) + ISNULL(CommissionAmount,0)
					WHERE ID = @SimulationTransID

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ScoreActionCategoryID = @ScoreActionCategoryID
					WHERE MemberID			= @PositionID
					  AND SimulationTransID = @SimulationTransID

					FETCH NEXT FROM SimulationTransEmployees_CommissionAmount INTO @EmpID , @ScoreActionCategoryID , @PositionID

				END

				CLOSE SimulationTransEmployees_CommissionAmount
				DEALLOCATE SimulationTransEmployees_CommissionAmount

			END

			ELSE IF	 @ForEachEmployee	= 0
				 AND @ForEachMember		= 0
			BEGIN

				SET @CommissionAmount = 0

				SELECT @CommissionAmount = SUM(CommissionAmount)
					FROM ScoreCardSimulationTransBeneficiaryEmployees
				WHERE SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTrans
					SET CommissionAmount = ISNULL(@CommissionAmount,0)
				WHERE ID = @SimulationTransID

				UPDATE ScoreCardSimulationTransBeneficiaryEmployees
					SET ScoreActionCategoryID = @ScoreActionCategoryID
				WHERE SimulationTransID = @SimulationTransID

			END

			FETCH NEXT FROM ScoreCardSimulationTrans_CommissionAmount INTO	@SimulationTransID	, @ScoreCardID		, @ScoreActionCategoryID , 
																			@ActionAmount		, @ForEachEmployee	, @ForEachMember

		END

		CLOSE ScoreCardSimulationTrans_CommissionAmount
		DEALLOCATE ScoreCardSimulationTrans_CommissionAmount
		
		UPDATE ScoreCardSimulations
			SET SimulationStatusID = 'Calculated'
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE ScoreCardSimulations_CalculateScoreValue
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_CalculateScoreValue]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SimulationStatusID						VARCHAR(50)				DECLARE @SimulationDate						DATE
	
	DECLARE @ScoreCardID							INT						DECLARE @SimulationTransID					INT
	DECLARE @LastSimulatedDate						DATE
	DECLARE @SimulationTransEmployeeID				INT						DECLARE @SimulationTransEmployeeGoalID		INT
	DECLARE @SimulationTransMemberID				INT						DECLARE @SimulationTransMemberGoalID		INT
	DECLARE @SimulationTransGoalID					INT

	DECLARE @MemberID								INT						DECLARE @ScoreCardGoalID						INT

	DECLARE @TransMemberDetailsEmpID				INT
	DECLARE @PositionDetailsGoalID					INT						DECLARE @TargetValue						DECIMAL(18,6)
	DECLARE @Weight									DECIMAL(18,6)			DECLARE @MeasurementMethodID				INT

	DECLARE @ForEachEmployee						BIT						DECLARE @ForEachMember						BIT

	DECLARE @EmpID									INT
	DECLARE @ActualValueQuery						NVARCHAR(MAX)			DECLARE @ActualValueQuery_Len				INT

	DECLARE @ScoreValue								DECIMAL(18,6)			DECLARE @ActualValue						DECIMAL(18,6)

	DECLARE @TransCount								INT						DECLARE	@ErrorMessage						VARCHAR(255)

	SELECT	@SimulationStatusID	= SimulationStatusID			,
			@SimulationDate		= CONVERT(DATE,SimulationDate)
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Fetched'
	BEGIN

		DECLARE ScoreCardSimulationTrans CURSOR FOR
			SELECT SCST.ID , ScoreCardID  , ISNULL(ForEachEmployee,0) , ISNULL(ForEachMember,0) , CONVERT(DATE,LastSimulatedDate)
				FROM ScoreCardSimulationTrans SCST
				INNER JOIN ScoreCards SC ON SC.ID = SCST.ScoreCardID
					WHERE SimulationID = @ID

		OPEN ScoreCardSimulationTrans
		FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID , @ForEachEmployee , @ForEachMember , @LastSimulatedDate

		WHILE @@FETCH_STATUS = 0
		BEGIN

			DECLARE SimulationTransEmployees CURSOR FOR
				SELECT	STE.ID	, STE.MemberID				,
						STEG.ID , STEG.MeasurementMethodID	, STEG.EmpID
					FROM ScoreCardSimulationTransEmployees					STE
						INNER JOIN ScoreCardSimulationTransEmployeeGoals	STEG	ON STE.ID = STEG.SimulationTransEmployeeID
						WHERE STE.SimulationTransID = @SimulationTransID

			OPEN SimulationTransEmployees
			FETCH NEXT FROM SimulationTransEmployees INTO	@SimulationTransEmployeeID		, @MemberID				,
															@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, @EmpID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				--DECLARE SimulationTransEmployeeGoals CURSOR FOR
				--	SELECT ID , MeasurementMethodID , EmpID
				--		FROM ScoreCardSimulationTransEmployeeGoals
				--			WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

				--OPEN SimulationTransEmployeeGoals
				--FETCH NEXT FROM SimulationTransEmployeeGoals INTO	@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, 
				--													@EmpID

				--WHILE @@FETCH_STATUS = 0
				--BEGIN

					SELECT	@ActualValueQuery = ActualValueQuery
						FROM ScoreMeasurementMethods
					WHERE ID = @MeasurementMethodID

					IF @ActualValueQuery IS NULL
					BEGIN

						SET @ErrorMessage = 'There is actual value query from score measurement methods is null'

						IF @LanguageID = 2
						SET @ErrorMessage = 'هناك استعلام عن القيمة الفعلية من طرق قياس النتيجة فارغ'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SELECT	@ActualValueQuery		= ActualValueQuery		,--+ CONVERT(VARCHAR,@EmpID)		,
							@ActualValueQuery_Len	= LEN(ActualValueQuery) --+ LEN(CONVERT(VARCHAR,@EmpID))
						FROM ScoreMeasurementMethods
					WHERE ID = @MeasurementMethodID

					SET @ActualValueQuery = TRIM(@ActualValueQuery);

					SET @ActualValueQuery = SUBSTRING( @ActualValueQuery , 7 , @ActualValueQuery_Len )

					SET @ActualValueQuery = 'SELECT @ActualValue ' + ' = ' + @ActualValueQuery

					SET @ActualValue = 0

					EXECUTE sp_executesql	@ActualValueQuery						,
											N'@ActualValue DECIMAL(18,6) OUTPUT , @EmpID INT '	,
											@ActualValue OUTPUT	, @EmpID 

					UPDATE ScoreCardSimulationTransEmployeeGoals
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE ID = @SimulationTransEmployeeGoalID

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE EmpID				= @EmpID
					  AND SimulationTransID = @SimulationTransID

					IF @ForEachEmployee = 1
					BEGIN

						UPDATE ScoreCardSimulationTransEmployeeGoals
							SET ScoreValue = ActualValue * Weight / TargetValue
						WHERE ID = @SimulationTransEmployeeGoalID

						SET @ScoreValue = 0

						SELECT @ScoreValue = SUM(ScoreValue)
							FROM ScoreCardSimulationTransEmployeeGoals
						WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

						UPDATE ScoreCardSimulationTransEmployees
							SET ScoreValue = ISNULL(@ScoreValue,0)
						WHERE ID = @SimulationTransEmployeeID

					END

				--	FETCH NEXT FROM SimulationTransEmployeeGoals INTO	@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, 
				--														@EmpID

				--END

				--CLOSE SimulationTransEmployeeGoals
				--DEALLOCATE SimulationTransEmployeeGoals

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployeeGoals
				WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

				UPDATE ScoreCardSimulationTransEmployees
					SET ActualValue = @ActualValue
				WHERE ID = @SimulationTransEmployeeID
				
				FETCH NEXT FROM SimulationTransEmployees INTO	@SimulationTransEmployeeID		, @MemberID				,
																@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, @EmpID

				
			END

			CLOSE SimulationTransEmployees
			DEALLOCATE SimulationTransEmployees
			
			DECLARE ScoreCardSimulationTransMembers CURSOR FOR
				SELECT	STM.ID	, STM.MemberID			,
						STMG.ID , STMG.ScoreCardGoalID
					FROM ScoreCardSimulationTransMembers				STM
						INNER JOIN ScoreCardSimulationTransMemberGoals	STMG	ON STM.ID = STMG.SimulationTransMemberID
						WHERE STM.SimulationTransID = @SimulationTransID

			OPEN ScoreCardSimulationTransMembers
			FETCH NEXT FROM ScoreCardSimulationTransMembers INTO	@SimulationTransMemberID		, @MemberID			,
																	@SimulationTransMemberGoalID	, @ScoreCardGoalID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployees
				WHERE MemberID			= @MemberID
				  AND SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTransMembers
					SET ActualValue = ISNULL(@ActualValue,0)
				WHERE ID = @SimulationTransMemberID

				--DECLARE SimulationTransMemberGoals CURSOR FOR
				--	SELECT ID , ScoreCardGoalID
				--		FROM ScoreCardSimulationTransMemberGoals
				--			WHERE SimulationTransMemberID = @SimulationTransMemberID

				--OPEN SimulationTransMemberGoals
				--FETCH NEXT FROM SimulationTransMemberGoals INTO @SimulationTransMemberGoalID , @ScoreCardGoalID

				--WHILE @@FETCH_STATUS = 0
				--BEGIN

					SET @ActualValue = 0

					SELECT @ActualValue = SUM(ActualValue)
						FROM ScoreCardSimulationTransEmployeeGoals
					WHERE SimulationTransID	= @SimulationTransID
					  AND MemberID			= @MemberID
					  AND ScoreCardGoalID	= @ScoreCardGoalID

					UPDATE ScoreCardSimulationTransMemberGoals
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE ID = @SimulationTransMemberGoalID
					
					IF @ForEachMember = 1
					BEGIN

						UPDATE ScoreCardSimulationTransMemberGoals
							SET ScoreValue = ActualValue * Weight / TargetValue
						WHERE ID = @SimulationTransMemberGoalID
						
						SET @ScoreValue = 0

						SELECT @ScoreValue = SUM(ScoreValue)
							FROM ScoreCardSimulationTransMemberGoals
						WHERE SimulationTransMemberID = @SimulationTransMemberID

						UPDATE ScoreCardSimulationTransMembers
							SET ScoreValue = ISNULL(@ScoreValue,0)
						WHERE ID = @SimulationTransMemberID

					END

				--	FETCH NEXT FROM SimulationTransMemberGoals INTO @SimulationTransMemberGoalID , @ScoreCardGoalID

				--END

				--CLOSE SimulationTransMemberGoals
				--DEALLOCATE SimulationTransMemberGoals

				FETCH NEXT FROM ScoreCardSimulationTransMembers INTO	@SimulationTransMemberID		, @MemberID			,
																		@SimulationTransMemberGoalID	, @ScoreCardGoalID

			END

			CLOSE ScoreCardSimulationTransMembers
			DEALLOCATE ScoreCardSimulationTransMembers

			DECLARE SimulationTransGoals CURSOR FOR
				SELECT ID , ScoreCardGoalID
					FROM ScoreCardSimulationTransGoals
						WHERE SimulationTransID = @SimulationTransID

			OPEN SimulationTransGoals
			FETCH NEXT FROM SimulationTransGoals INTO @SimulationTransGoalID , @ScoreCardGoalID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployeeGoals
				WHERE ScoreCardGoalID = @ScoreCardGoalID
				  AND SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTransGoals
					SET ActualValue = ISNULL( @ActualValue , 0)
				WHERE ID = @SimulationTransGoalID
				
				IF	@ForEachEmployee	= 0
				AND @ForEachMember		= 0
				BEGIN

					UPDATE ScoreCardSimulationTransGoals
						SET ScoreValue = ActualValue * Weight / TargetValue
					WHERE ID = @SimulationTransGoalID
					
					SET @ScoreValue = 0

					SELECT @ScoreValue = SUM(ScoreValue)
						FROM ScoreCardSimulationTransGoals
					WHERE SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET ScoreValue = ISNULL(@ScoreValue,0)
					WHERE ID = @SimulationTransID

				END

				FETCH NEXT FROM SimulationTransGoals INTO @SimulationTransGoalID , @ScoreCardGoalID

			END

			CLOSE SimulationTransGoals
			DEALLOCATE SimulationTransGoals

			SET @ActualValue = 0

			SELECT @ActualValue = SUM(ActualValue)
				FROM ScoreCardSimulationTransEmployeeGoals
			WHERE SimulationTransID = @SimulationTransID

			UPDATE ScoreCardSimulationTrans
				SET ActualValue = ISNULL( @ActualValue , 0)
			WHERE ID = @SimulationTransID

			FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID , @ForEachEmployee , @ForEachMember , @LastSimulatedDate

		END

		CLOSE ScoreCardSimulationTrans
		DEALLOCATE ScoreCardSimulationTrans

		EXECUTE ScoreCardSimulations_CalculateActionAmount	NULL , @ID , @CompanyID , @UserID , @LanguageID
		
	END

END


-- SQL_STORED_PROCEDURE ScoreCardSimulations_CalculateScoreValue_BACKUP
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_CalculateScoreValue_BACKUP]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SimulationStatusID						VARCHAR(50)
	
	DECLARE @ScoreCardID							INT						DECLARE @SimulationTransID					INT
	DECLARE @SimulationTransMemberPositionID		INT
	DECLARE @SimulationTransMemberPositionDetailsID	INT

	DECLARE @SimulationTransEmployeeGoalID			INT
	DECLARE @SimulationTransEmployeeID				INT
	DECLARE @SimulationTransMemberID				INT
	DECLARE @SimulationTransMemberGoalID			INT
	DECLARE @SimulationTransGoalID					INT

	DECLARE @MemberID								INT

	DECLARE @ScoreCardGoalID						INT

	DECLARE @TransMemberDetailsEmpID				INT
	DECLARE @PositionDetailsGoalID					INT						DECLARE @TargetValue						DECIMAL(18,6)
	DECLARE @Weight									DECIMAL(18,6)			DECLARE @MeasurementMethodID				INT

	DECLARE @ForEachEmployee						BIT						DECLARE @ForEachMember						BIT

	DECLARE @EmpID									INT
	DECLARE @ActualValueQuery						NVARCHAR(MAX)			DECLARE @ActualValueQuery_Len				INT

	DECLARE @ScoreValue								DECIMAL(18,6)			DECLARE @ActualValue						DECIMAL(18,6)

	DECLARE @TransCount								INT						DECLARE	@ErrorMessage						VARCHAR(255)

	SELECT	@SimulationStatusID	= SimulationStatusID
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Fetched'
	BEGIN

		DECLARE ScoreCardSimulationTrans CURSOR FOR
			SELECT SCST.ID , ScoreCardID  , ISNULL(ForEachEmployee,0) , ISNULL(ForEachMember,0)
				FROM ScoreCardSimulationTrans SCST
				INNER JOIN ScoreCards SC ON SC.ID = SCST.ScoreCardID
					WHERE SimulationID = @ID

		OPEN ScoreCardSimulationTrans
		FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID , @ForEachEmployee , @ForEachMember

		WHILE @@FETCH_STATUS = 0
		BEGIN

			DECLARE SimulationTransEmployees CURSOR FOR
				SELECT ID , MemberID
					FROM ScoreCardSimulationTransEmployees
						WHERE SimulationTransID = @SimulationTransID

			OPEN SimulationTransEmployees
			FETCH NEXT FROM SimulationTransEmployees INTO @SimulationTransEmployeeID , @MemberID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				DECLARE SimulationTransEmployeeGoals CURSOR FOR
					SELECT ID , MeasurementMethodID , EmpID
						FROM ScoreCardSimulationTransEmployeeGoals
							WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

				OPEN SimulationTransEmployeeGoals
				FETCH NEXT FROM SimulationTransEmployeeGoals INTO	@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, 
																	@EmpID

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SELECT	@ActualValueQuery = ActualValueQuery
						FROM ScoreMeasurementMethods
					WHERE ID = @MeasurementMethodID

					IF @ActualValueQuery IS NULL
					BEGIN

						SET @ErrorMessage = 'There is actual value query from score measurement methods is null'

						IF @LanguageID = 2
						SET @ErrorMessage = 'هناك استعلام عن القيمة الفعلية من طرق قياس النتيجة فارغ'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SELECT	@ActualValueQuery		= ActualValueQuery		+ CONVERT(VARCHAR,@EmpID)		,
							@ActualValueQuery_Len	= LEN(ActualValueQuery) + LEN(CONVERT(VARCHAR,@EmpID))
						FROM ScoreMeasurementMethods
					WHERE ID = @MeasurementMethodID

					SET @ActualValueQuery = TRIM(@ActualValueQuery);

					SET @ActualValueQuery = SUBSTRING( @ActualValueQuery , 7 , @ActualValueQuery_Len )

					SET @ActualValueQuery = 'SELECT @ActualValue ' + ' = ' + @ActualValueQuery

					SET @ActualValue = 0

					EXECUTE sp_executesql	@ActualValueQuery						,
											N'@ActualValue DECIMAL(18,6) OUTPUT'	,
											@ActualValue OUTPUT

					UPDATE ScoreCardSimulationTransEmployeeGoals
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE ID = @SimulationTransEmployeeGoalID
					
					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE EmpID				= @EmpID
					  AND SimulationTransID = @SimulationTransID

					IF @ForEachEmployee = 1
					BEGIN

						UPDATE ScoreCardSimulationTransEmployeeGoals
							SET ScoreValue = ActualValue * Weight / TargetValue
						WHERE ID = @SimulationTransEmployeeGoalID

						SET @ScoreValue = 0

						SELECT @ScoreValue = SUM(ScoreValue)
							FROM ScoreCardSimulationTransEmployeeGoals
						WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

						UPDATE ScoreCardSimulationTransEmployees
							SET ScoreValue = ISNULL(@ScoreValue,0)
						WHERE ID = @SimulationTransEmployeeID

					END

					FETCH NEXT FROM SimulationTransEmployeeGoals INTO	@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, 
																		@EmpID

				END

				CLOSE SimulationTransEmployeeGoals
				DEALLOCATE SimulationTransEmployeeGoals

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployeeGoals
				WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

				UPDATE ScoreCardSimulationTransEmployees
					SET ActualValue = @ActualValue
				WHERE ID = @SimulationTransEmployeeID
				
				FETCH NEXT FROM SimulationTransEmployees INTO @SimulationTransEmployeeID , @MemberID
				
			END

			CLOSE SimulationTransEmployees
			DEALLOCATE SimulationTransEmployees
			
			DECLARE ScoreCardSimulationTransMembers CURSOR FOR
				SELECT ID , MemberID
					FROM ScoreCardSimulationTransMembers
						WHERE SimulationTransID = @SimulationTransID

			OPEN ScoreCardSimulationTransMembers
			FETCH NEXT FROM ScoreCardSimulationTransMembers INTO @SimulationTransMemberID , @MemberID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployees
				WHERE MemberID			= @MemberID
				  AND SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTransMembers
					SET ActualValue = ISNULL(@ActualValue,0)
				WHERE ID = @SimulationTransMemberID

				DECLARE SimulationTransMemberGoals CURSOR FOR
					SELECT ID , ScoreCardGoalID
						FROM ScoreCardSimulationTransMemberGoals
							WHERE SimulationTransMemberID = @SimulationTransMemberID

				OPEN SimulationTransMemberGoals
				FETCH NEXT FROM SimulationTransMemberGoals INTO @SimulationTransMemberGoalID , @ScoreCardGoalID

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @ActualValue = 0

					SELECT @ActualValue = SUM(ActualValue)
						FROM ScoreCardSimulationTransEmployeeGoals
					WHERE SimulationTransID	= @SimulationTransID
					  AND MemberID			= @MemberID
					  AND ScoreCardGoalID	= @ScoreCardGoalID

					UPDATE ScoreCardSimulationTransMemberGoals
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE ID = @SimulationTransMemberGoalID
					
					IF @ForEachMember = 1
					BEGIN

						UPDATE ScoreCardSimulationTransMemberGoals
							SET ScoreValue = ActualValue * Weight / TargetValue
						WHERE ID = @SimulationTransMemberGoalID
						
						SET @ScoreValue = 0

						SELECT @ScoreValue = SUM(ScoreValue)
							FROM ScoreCardSimulationTransMemberGoals
						WHERE SimulationTransMemberID = @SimulationTransMemberID

						UPDATE ScoreCardSimulationTransMembers
							SET ScoreValue = ISNULL(@ScoreValue,0)
						WHERE ID = @SimulationTransMemberID

					END

					FETCH NEXT FROM SimulationTransMemberGoals INTO @SimulationTransMemberGoalID , @ScoreCardGoalID

				END

				CLOSE SimulationTransMemberGoals
				DEALLOCATE SimulationTransMemberGoals

				FETCH NEXT FROM ScoreCardSimulationTransMembers INTO @SimulationTransMemberID , @MemberID

			END

			CLOSE ScoreCardSimulationTransMembers
			DEALLOCATE ScoreCardSimulationTransMembers

			DECLARE SimulationTransGoals CURSOR FOR
				SELECT ID , ScoreCardGoalID
					FROM ScoreCardSimulationTransGoals
						WHERE SimulationTransID = @SimulationTransID

			OPEN SimulationTransGoals
			FETCH NEXT FROM SimulationTransGoals INTO @SimulationTransGoalID , @ScoreCardGoalID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployeeGoals
				WHERE ScoreCardGoalID = @ScoreCardGoalID
				  AND SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTransGoals
					SET ActualValue = ISNULL( @ActualValue , 0)
				WHERE ID = @SimulationTransGoalID
				
				IF	@ForEachEmployee	= 0
				AND @ForEachMember		= 0
				BEGIN

					UPDATE ScoreCardSimulationTransGoals
						SET ScoreValue = ActualValue * Weight / TargetValue
					WHERE ID = @SimulationTransGoalID
					
					SET @ScoreValue = 0

					SELECT @ScoreValue = SUM(ScoreValue)
						FROM ScoreCardSimulationTransGoals
					WHERE SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET ScoreValue = ISNULL(@ScoreValue,0)
					WHERE ID = @SimulationTransID

				END

				FETCH NEXT FROM SimulationTransGoals INTO @SimulationTransGoalID , @ScoreCardGoalID

			END

			CLOSE SimulationTransGoals
			DEALLOCATE SimulationTransGoals

			SET @ActualValue = 0

			SELECT @ActualValue = SUM(ActualValue)
				FROM ScoreCardSimulationTransEmployeeGoals
			WHERE SimulationTransID = @SimulationTransID

			UPDATE ScoreCardSimulationTrans
				SET ActualValue = ISNULL( @ActualValue , 0)
			WHERE ID = @SimulationTransID

			FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID , @ForEachEmployee , @ForEachMember

		END

		CLOSE ScoreCardSimulationTrans
		DEALLOCATE ScoreCardSimulationTrans

		UPDATE ScoreCardSimulations
			SET SimulationStatusID = 'Calculated'
		WHERE ID = @ID

		EXECUTE ScoreCardSimulations_CalculateActionAmount	NULL , @ID , @CompanyID , @UserID , @LanguageID

	END

END

--SELECT	@ActualValueQuery		= ActualValueQuery		+ CONVERT(VARCHAR,@EmpID)		,
--		@ActualValueQuery_Len	= LEN(ActualValueQuery) + LEN(CONVERT(VARCHAR,@EmpID))
--	FROM ScoreMeasurementMethods
--WHERE ID = @MeasurementMethodID

--SET @ActualValueQuery = TRIM(@ActualValueQuery);

--SET @ActualValueQuery = SUBSTRING( @ActualValueQuery , 7 , @ActualValueQuery_Len )

--SET @ActualValueQuery = 'SELECT @ActualValue ' + ' = ' + @ActualValueQuery

--SET @ActualValue = 0

--EXECUTE sp_executesql	@ActualValueQuery						,
--						N'@ActualValue DECIMAL(18,6) OUTPUT'	,
--						@ActualValue OUTPUT

--DECLARE ScoreCardSimulationTrans CURSOR FOR
--	SELECT SCST.ID , ScoreCardID , ISNULL(ForEachEmployee,0) , ISNULL(ForEachMember,0)
--		FROM ScoreCardSimulationTrans SCST 
--			INNER JOIN ScoreCards SC ON SC.ID = SCST.ScoreCardID
--			WHERE SimulationID = @ID

--OPEN ScoreCardSimulationTrans
--FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID , @ForEachEmployee , @ForEachMember

--WHILE @@FETCH_STATUS = 0
--BEGIN

--	DECLARE SimulationTransMemberPositionDetailsGoals CURSOR FOR
--		SELECT	ID		, EmpID					, IIF(TargetValue = 0 , 1 , TargetValue )	, 
--				Weight	, MeasurementMethodID	, SimulationTransMemberDetailsEmpID
--			FROM ScoreCardSimulationTransMemberPositionDetailsGoals
--				WHERE ScoreCardID	= @ScoreCardID
--					--AND TargetValue	> 0
						
--	OPEN SimulationTransMemberPositionDetailsGoals
--	FETCH NEXT FROM SimulationTransMemberPositionDetailsGoals INTO	@PositionDetailsGoalID	, @EmpID					, 
--																	@TargetValue			, @Weight					, 
--																	@MeasurementMethodID	, @TransMemberDetailsEmpID

--	WHILE @@FETCH_STATUS = 0
--	BEGIN

--		SELECT @ActualValueQuery = ActualValueQuery
--			FROM ScoreMeasurementMethods
--		WHERE ID = @MeasurementMethodID
				
--		IF @ActualValueQuery IS NULL
--		BEGIN

--			SET @ErrorMessage = 'There is actual value query from score measurement methods is null'

--			IF @LanguageID = 2
--			SET @ErrorMessage = 'هناك استعلام عن القيمة الفعلية من طرق قياس النتيجة فارغ'

--			RAISERROR(@ErrorMessage , 18 , 1)
--			RETURN

--		END

--		SELECT	@ActualValueQuery		= ActualValueQuery		+ CONVERT(VARCHAR,@EmpID)		,
--				@ActualValueQuery_Len	= LEN(ActualValueQuery) + LEN(CONVERT(VARCHAR,@EmpID))
--			FROM ScoreMeasurementMethods
--		WHERE ID = @MeasurementMethodID

--		SET @ActualValueQuery = TRIM(@ActualValueQuery);

--		SET @ActualValueQuery = SUBSTRING( @ActualValueQuery , 7 , @ActualValueQuery_Len )

--		SET @ActualValueQuery = 'SELECT @ActualValue ' + ' = ' + @ActualValueQuery

--		SET @ActualValue = 0

--		EXECUTE sp_executesql	@ActualValueQuery						,
--								N'@ActualValue DECIMAL(18,6) OUTPUT'	,
--								@ActualValue OUTPUT

--		UPDATE ScoreCardSimulationTransMemberPositionDetailsGoals
--			SET ActualValue	= ISNULL(@ActualValue,0)
--		WHERE ID = @PositionDetailsGoalID

--		IF	@ForEachEmployee	= 0
--		AND @ForEachMember		= 0
--		BEGIN

--			SET @ScoreValue = 0

--			SET @ScoreValue = @ActualValue * @Weight / @TargetValue

--			UPDATE ScoreCardSimulationTransMemberPositionDetailsGoals
--				SET ScoreValue = ISNULL(@ScoreValue,0)
--			WHERE ID = @PositionDetailsGoalID

--			UPDATE ScoreCardSimulationTransMemberPositionDetails
--				SET ScoreValue = ISNULL(ScoreValue,0) + ISNULL(@ScoreValue,0)
--			WHERE ID = @TransMemberDetailsEmpID

--		END

--		--SET @TransCount = 0

--		--SELECT @TransCount = COUNT(ID)
--		--	FROM ScoreCardSimulationTransMemberPositionDetailsGoals
--		--WHERE ScoreCardID			=	@ScoreCardID
--		--  AND MeasurementMethodID	<>	@MeasurementMethodID
--		--  AND ID					<>	@PositionDetailsGoalID

--		--IF ISNULL(@TransCount ,0) = 0
--		--BEGIN

--			UPDATE ScoreCardSimulationTransMemberPositionDetails
--				SET ActualValue	= ISNULL(ActualValue,0) + ISNULL(@ActualValue,0)	,
--					TargetValue	= ISNULL(TargetValue,0)	+ ISNULL(@TargetValue,0)
--			WHERE ID = @TransMemberDetailsEmpID

--		--END

--		--ELSE
--		--BEGIN

--		--	UPDATE ScoreCardSimulationTransMemberPositionDetails
--		--		SET ActualValue = 0	,
--		--			TargetValue	= 0
--		--	WHERE ID = @TransMemberDetailsEmpID

--		--END

--		FETCH NEXT FROM SimulationTransMemberPositionDetailsGoals INTO	@PositionDetailsGoalID	, @EmpID					, 
--																		@TargetValue			, @Weight					, 
--																		@MeasurementMethodID	, @TransMemberDetailsEmpID

--	END

--	CLOSE SimulationTransMemberPositionDetailsGoals
--	DEALLOCATE SimulationTransMemberPositionDetailsGoals

--	DECLARE SimulationTransMembers CURSOR FOR
--		SELECT ID
--			FROM ScoreCardSimulationTransMembers
--				WHERE SimulationTransID = @SimulationTransID

--	OPEN SimulationTransMembers
--	FETCH NEXT FROM SimulationTransMembers INTO @SimulationTransMemberID

--	WHILE @@FETCH_STATUS = 0
--	BEGIN

--		DECLARE SimulationTransMemberPositions CURSOR FOR
--			SELECT ID
--				FROM ScoreCardSimulationTransMemberPositions
--					WHERE SimulationTransMemberID = @SimulationTransMemberID

--		OPEN SimulationTransMemberPositions
--		FETCH NEXT FROM SimulationTransMemberPositions INTO @SimulationTransMemberPositionID

--		WHILE @@FETCH_STATUS = 0
--		BEGIN

--			DECLARE SimulationTransMemberPositionDetails CURSOR FOR
--				SELECT ID
--					FROM ScoreCardSimulationTransMemberPositionDetails
--						WHERE SimulationTransMemberDetailsID = @SimulationTransMemberPositionID

--			OPEN SimulationTransMemberPositionDetails
--			FETCH NEXT FROM SimulationTransMemberPositionDetails INTO @SimulationTransMemberPositionDetailsID

--			WHILE @@FETCH_STATUS = 0
--			BEGIN

--				SET @ScoreValue = 0

--				SELECT	@ScoreValue		= ISNULL(SUM(ScoreValue) , 0 )	,
--						@ActualValue	= ISNULL(SUM(ActualValue) , 0 )	, 
--						@TargetValue	= ISNULL(SUM(TargetValue) , 0 )
--					FROM ScoreCardSimulationTransMemberPositionDetailsGoals
--				WHERE SimulationTransMemberDetailsEmpID = @SimulationTransMemberPositionDetailsID
						
--				UPDATE ScoreCardSimulationTransMemberPositionDetails
--					SET ScoreValue	= ISNULL(@ScoreValue,0)		,
--						ActualValue	= ISNULL(@ActualValue,0)	,
--						TargetValue	= ISNULL(@TargetValue,0)
--				WHERE ID = @SimulationTransMemberPositionDetailsID

--				FETCH NEXT FROM SimulationTransMemberPositionDetails INTO @SimulationTransMemberPositionDetailsID

--			END

--			CLOSE SimulationTransMemberPositionDetails
--			DEALLOCATE SimulationTransMemberPositionDetails

--			SET @ScoreValue = 0

--			SELECT	@ScoreValue		= ISNULL(SUM(ScoreValue) , 0 )	,
--					@ActualValue	= ISNULL(SUM(ActualValue) , 0 )	, 
--					@TargetValue	= ISNULL(SUM(TargetValue) , 0 )
--				FROM ScoreCardSimulationTransMemberPositionDetails
--			WHERE SimulationTransMemberDetailsID = @SimulationTransMemberPositionID

--			UPDATE ScoreCardSimulationTransMemberPositions
--				SET ScoreValue = ISNULL(@ScoreValue,0)		,
--					ActualValue	= ISNULL(@ActualValue,0)
--			WHERE ID = @SimulationTransMemberPositionID

--			FETCH NEXT FROM SimulationTransMemberPositions INTO @SimulationTransMemberPositionID

--		END

--		CLOSE SimulationTransMemberPositions
--		DEALLOCATE SimulationTransMemberPositions

--		SET @ScoreValue = 0

--		SELECT	@ScoreValue		= ISNULL(SUM(ScoreValue) , 0 )	,
--				@ActualValue	= ISNULL(SUM(ActualValue) , 0 )
--			FROM ScoreCardSimulationTransMemberPositions
--		WHERE SimulationTransMemberID = @SimulationTransMemberID

--		UPDATE ScoreCardSimulationTransMembers
--			SET ScoreValue	= ISNULL(@ScoreValue,0)		,
--				ActualValue	= ISNULL(@ActualValue,0)
--		WHERE ID = @SimulationTransMemberID

--		FETCH NEXT FROM SimulationTransMembers INTO @SimulationTransMemberID

--	END

--	CLOSE SimulationTransMembers
--	DEALLOCATE SimulationTransMembers

--	FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID , @ForEachEmployee , @ForEachMember

--END

--CLOSE ScoreCardSimulationTrans
--DEALLOCATE ScoreCardSimulationTrans


--DECLARE ScoreCardSimulationTransMemberPositionDetailsGoals CURSOR FOR
--	SELECT ID , MeasurementMethodID
--		FROM ScoreCardSimulationTransMemberPositionDetailsGoals
--			WHERE ScoreCardID = @ScoreCardID

--OPEN ScoreCardSimulationTransMemberPositionDetailsGoals
--FETCH NEXT FROM ScoreCardSimulationTransMemberPositionDetailsGoals INTO @PositionDetailsGoalID , @MeasurementMethodID

--WHILE @@FETCH_STATUS = 0
--BEGIN
					
--	SET @TransCount = 0

--	SELECT @TransCount = COUNT(ID)
--		FROM ScoreCardSimulationTransMemberPositionDetailsGoals
--	WHERE ScoreCardID			=	@ScoreCardID
--	  AND MeasurementMethodID	<>	@MeasurementMethodID
--	  AND ID					<>	@PositionDetailsGoalID

--	IF ISNULL(@TransCount ,0) = 0
--	BEGIN
							
--		SELECT @ActualValue = ISNULL(SUM(ActualValue) , 0 )
--			FROM ScoreCardSimulationTransMemberPositionDetailsGoals
--		WHERE SimulationTransMemberDetailsEmpID = @SimulationTransMemberPositionDetailsID
						
--		UPDATE ScoreCardSimulationTransMemberPositionDetails
--			SET ActualValue	= ISNULL(@ActualValue,0)
--		WHERE ID = @SimulationTransMemberPositionDetailsID

--	END

--	ELSE
--	BEGIN

--		UPDATE ScoreCardSimulationTransMemberPositionDetails
--			SET ActualValue	= 0
--		WHERE ID = @SimulationTransMemberPositionDetailsID

--	END
						
--	FETCH NEXT FROM ScoreCardSimulationTransMemberPositionDetailsGoals INTO @PositionDetailsGoalID , @MeasurementMethodID

--END

--CLOSE ScoreCardSimulationTransMemberPositionDetailsGoals
--DEALLOCATE ScoreCardSimulationTransMemberPositionDetailsGoals


-- SQL_STORED_PROCEDURE ScoreCardSimulations_CalculateScoreValue_NEW

-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_CalculateScoreValue_NEW]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SimulationStatusID						VARCHAR(50)
	
	DECLARE @ScoreCardID							INT						DECLARE @SimulationTransID					INT

	DECLARE @SimulationTransEmployeeID				INT						DECLARE @SimulationTransEmployeeGoalID		INT
	DECLARE @SimulationTransMemberID				INT						DECLARE @SimulationTransMemberGoalID		INT
	DECLARE @SimulationTransGoalID					INT

	DECLARE @MemberID								INT						DECLARE @ScoreCardGoalID						INT

	DECLARE @TransMemberDetailsEmpID				INT
	DECLARE @PositionDetailsGoalID					INT						DECLARE @TargetValue						DECIMAL(18,6)
	DECLARE @Weight									DECIMAL(18,6)			DECLARE @MeasurementMethodID				INT

	DECLARE @ForEachEmployee						BIT						DECLARE @ForEachMember						BIT

	DECLARE @EmpID									INT
	DECLARE @ActualValueQuery						NVARCHAR(MAX)			DECLARE @ActualValueQuery_Len				INT

	DECLARE @ScoreValue								DECIMAL(18,6)			DECLARE @ActualValue						DECIMAL(18,6)

	DECLARE @TransCount								INT						DECLARE	@ErrorMessage						VARCHAR(255)

	SELECT	@SimulationStatusID	= SimulationStatusID
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Fetched'
	BEGIN

		DECLARE ScoreCardSimulationTrans CURSOR FOR
			SELECT SCST.ID , ScoreCardID  , ISNULL(ForEachEmployee,0) , ISNULL(ForEachMember,0)
				FROM ScoreCardSimulationTrans SCST
				INNER JOIN ScoreCards SC ON SC.ID = SCST.ScoreCardID
					WHERE SimulationID = @ID

		OPEN ScoreCardSimulationTrans
		FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID , @ForEachEmployee , @ForEachMember

		WHILE @@FETCH_STATUS = 0
		BEGIN

			DECLARE SimulationTransEmployees CURSOR FOR
				SELECT	STE.ID	, STE.MemberID				,
						STEG.ID , STEG.MeasurementMethodID	, STEG.EmpID
					FROM ScoreCardSimulationTransEmployees					STE
						INNER JOIN ScoreCardSimulationTransEmployeeGoals	STEG	ON STE.ID = STEG.SimulationTransEmployeeID
						WHERE STE.SimulationTransID = @SimulationTransID

			OPEN SimulationTransEmployees
			FETCH NEXT FROM SimulationTransEmployees INTO	@SimulationTransEmployeeID		, @MemberID				,
															@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, @EmpID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				--DECLARE SimulationTransEmployeeGoals CURSOR FOR
				--	SELECT ID , MeasurementMethodID , EmpID
				--		FROM ScoreCardSimulationTransEmployeeGoals
				--			WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

				--OPEN SimulationTransEmployeeGoals
				--FETCH NEXT FROM SimulationTransEmployeeGoals INTO	@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, 
				--													@EmpID

				--WHILE @@FETCH_STATUS = 0
				--BEGIN

					SELECT	@ActualValueQuery = ActualValueQuery
						FROM ScoreMeasurementMethods
					WHERE ID = @MeasurementMethodID

					IF @ActualValueQuery IS NULL
					BEGIN

						SET @ErrorMessage = 'There is actual value query from score measurement methods is null'

						IF @LanguageID = 2
						SET @ErrorMessage = 'هناك استعلام عن القيمة الفعلية من طرق قياس النتيجة فارغ'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SELECT	@ActualValueQuery		= ActualValueQuery		+ CONVERT(VARCHAR,@EmpID)		,
							@ActualValueQuery_Len	= LEN(ActualValueQuery) + LEN(CONVERT(VARCHAR,@EmpID))
						FROM ScoreMeasurementMethods
					WHERE ID = @MeasurementMethodID

					SET @ActualValueQuery = TRIM(@ActualValueQuery);

					SET @ActualValueQuery = SUBSTRING( @ActualValueQuery , 7 , @ActualValueQuery_Len )

					SET @ActualValueQuery = 'SELECT @ActualValue ' + ' = ' + @ActualValueQuery

					SET @ActualValue = 0

					EXECUTE sp_executesql	@ActualValueQuery						,
											N'@ActualValue DECIMAL(18,6) OUTPUT'	,
											@ActualValue OUTPUT

					UPDATE ScoreCardSimulationTransEmployeeGoals
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE ID = @SimulationTransEmployeeGoalID
					
					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE EmpID				= @EmpID
					  AND SimulationTransID = @SimulationTransID

					IF @ForEachEmployee = 1
					BEGIN

						UPDATE ScoreCardSimulationTransEmployeeGoals
							SET ScoreValue = ActualValue * Weight / TargetValue
						WHERE ID = @SimulationTransEmployeeGoalID

						SET @ScoreValue = 0

						SELECT @ScoreValue = SUM(ScoreValue)
							FROM ScoreCardSimulationTransEmployeeGoals
						WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

						UPDATE ScoreCardSimulationTransEmployees
							SET ScoreValue = ISNULL(@ScoreValue,0)
						WHERE ID = @SimulationTransEmployeeID

					END

				--	FETCH NEXT FROM SimulationTransEmployeeGoals INTO	@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, 
				--														@EmpID

				--END

				--CLOSE SimulationTransEmployeeGoals
				--DEALLOCATE SimulationTransEmployeeGoals

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployeeGoals
				WHERE SimulationTransEmployeeID = @SimulationTransEmployeeID

				UPDATE ScoreCardSimulationTransEmployees
					SET ActualValue = @ActualValue
				WHERE ID = @SimulationTransEmployeeID
				
				FETCH NEXT FROM SimulationTransEmployees INTO	@SimulationTransEmployeeID		, @MemberID				,
																@SimulationTransEmployeeGoalID	, @MeasurementMethodID	, @EmpID

				
			END

			CLOSE SimulationTransEmployees
			DEALLOCATE SimulationTransEmployees
			
			DECLARE ScoreCardSimulationTransMembers CURSOR FOR
				SELECT	STM.ID	, STM.MemberID			,
						STMG.ID , STMG.ScoreCardGoalID
					FROM ScoreCardSimulationTransMembers				STM
						INNER JOIN ScoreCardSimulationTransMemberGoals	STMG	ON STM.ID = STMG.SimulationTransMemberID
						WHERE STM.SimulationTransID = @SimulationTransID

			OPEN ScoreCardSimulationTransMembers
			FETCH NEXT FROM ScoreCardSimulationTransMembers INTO	@SimulationTransMemberID		, @MemberID			,
																	@SimulationTransMemberGoalID	, @ScoreCardGoalID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployees
				WHERE MemberID			= @MemberID
				  AND SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTransMembers
					SET ActualValue = ISNULL(@ActualValue,0)
				WHERE ID = @SimulationTransMemberID

				--DECLARE SimulationTransMemberGoals CURSOR FOR
				--	SELECT ID , ScoreCardGoalID
				--		FROM ScoreCardSimulationTransMemberGoals
				--			WHERE SimulationTransMemberID = @SimulationTransMemberID

				--OPEN SimulationTransMemberGoals
				--FETCH NEXT FROM SimulationTransMemberGoals INTO @SimulationTransMemberGoalID , @ScoreCardGoalID

				--WHILE @@FETCH_STATUS = 0
				--BEGIN

					SET @ActualValue = 0

					SELECT @ActualValue = SUM(ActualValue)
						FROM ScoreCardSimulationTransEmployeeGoals
					WHERE SimulationTransID	= @SimulationTransID
					  AND MemberID			= @MemberID
					  AND ScoreCardGoalID	= @ScoreCardGoalID

					UPDATE ScoreCardSimulationTransMemberGoals
						SET ActualValue = ISNULL(@ActualValue,0)
					WHERE ID = @SimulationTransMemberGoalID
					
					IF @ForEachMember = 1
					BEGIN

						UPDATE ScoreCardSimulationTransMemberGoals
							SET ScoreValue = ActualValue * Weight / TargetValue
						WHERE ID = @SimulationTransMemberGoalID
						
						SET @ScoreValue = 0

						SELECT @ScoreValue = SUM(ScoreValue)
							FROM ScoreCardSimulationTransMemberGoals
						WHERE SimulationTransMemberID = @SimulationTransMemberID

						UPDATE ScoreCardSimulationTransMembers
							SET ScoreValue = ISNULL(@ScoreValue,0)
						WHERE ID = @SimulationTransMemberID

					END

				--	FETCH NEXT FROM SimulationTransMemberGoals INTO @SimulationTransMemberGoalID , @ScoreCardGoalID

				--END

				--CLOSE SimulationTransMemberGoals
				--DEALLOCATE SimulationTransMemberGoals

				FETCH NEXT FROM ScoreCardSimulationTransMembers INTO	@SimulationTransMemberID		, @MemberID			,
																		@SimulationTransMemberGoalID	, @ScoreCardGoalID

			END

			CLOSE ScoreCardSimulationTransMembers
			DEALLOCATE ScoreCardSimulationTransMembers

			DECLARE SimulationTransGoals CURSOR FOR
				SELECT ID , ScoreCardGoalID
					FROM ScoreCardSimulationTransGoals
						WHERE SimulationTransID = @SimulationTransID

			OPEN SimulationTransGoals
			FETCH NEXT FROM SimulationTransGoals INTO @SimulationTransGoalID , @ScoreCardGoalID

			WHILE @@FETCH_STATUS = 0
			BEGIN

				SET @ActualValue = 0

				SELECT @ActualValue = SUM(ActualValue)
					FROM ScoreCardSimulationTransEmployeeGoals
				WHERE ScoreCardGoalID = @ScoreCardGoalID
				  AND SimulationTransID = @SimulationTransID

				UPDATE ScoreCardSimulationTransGoals
					SET ActualValue = ISNULL( @ActualValue , 0)
				WHERE ID = @SimulationTransGoalID
				
				IF	@ForEachEmployee	= 0
				AND @ForEachMember		= 0
				BEGIN

					UPDATE ScoreCardSimulationTransGoals
						SET ScoreValue = ActualValue * Weight / TargetValue
					WHERE ID = @SimulationTransGoalID
					
					SET @ScoreValue = 0

					SELECT @ScoreValue = SUM(ScoreValue)
						FROM ScoreCardSimulationTransGoals
					WHERE SimulationTransID = @SimulationTransID

					UPDATE ScoreCardSimulationTrans
						SET ScoreValue = ISNULL(@ScoreValue,0)
					WHERE ID = @SimulationTransID

				END

				FETCH NEXT FROM SimulationTransGoals INTO @SimulationTransGoalID , @ScoreCardGoalID

			END

			CLOSE SimulationTransGoals
			DEALLOCATE SimulationTransGoals

			SET @ActualValue = 0

			SELECT @ActualValue = SUM(ActualValue)
				FROM ScoreCardSimulationTransEmployeeGoals
			WHERE SimulationTransID = @SimulationTransID

			UPDATE ScoreCardSimulationTrans
				SET ActualValue = ISNULL( @ActualValue , 0)
			WHERE ID = @SimulationTransID

			FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID , @ForEachEmployee , @ForEachMember

		END

		CLOSE ScoreCardSimulationTrans
		DEALLOCATE ScoreCardSimulationTrans

		EXECUTE ScoreCardSimulations_CalculateActionAmount	NULL , @ID , @CompanyID , @UserID , @LanguageID
		
	END

END



-- SQL_STORED_PROCEDURE ScoreCardSimulations_Clear
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_Clear]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN

	DECLARE @SimulationStatusID		VARCHAR(50)
	
	SELECT	@SimulationStatusID	= SimulationStatusID
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID IN ( 'Fetched' , 'Created' , 'Calculated' )
	BEGIN

		DELETE FROM ScoreCardSimulationTransBeneficiaryEmployees
			WHERE SimulationTransID IN
								(	SELECT ID
										FROM ScoreCardSimulationTrans
									WHERE SimulationID = @ID )

		DELETE FROM ScoreCardSimulationTransEmployeeGoals
			WHERE SimulationTransID IN
								(	SELECT ID
										FROM ScoreCardSimulationTrans
									WHERE SimulationID = @ID )

		DELETE FROM ScoreCardSimulationTransMemberGoals
			WHERE SimulationTransID IN
								(	SELECT ID
										FROM ScoreCardSimulationTrans
									WHERE SimulationID = @ID )

		DELETE FROM ScoreCardSimulationTransEmployees
			WHERE SimulationTransID IN
									(	SELECT ID
											FROM ScoreCardSimulationTrans
										WHERE SimulationID = @ID )

		DELETE FROM ScoreCardSimulationTransBeneficiaries
			WHERE SimulationTransID IN
									(	SELECT ID
											FROM ScoreCardSimulationTrans
										WHERE SimulationID = @ID )

		DELETE FROM ScoreCardSimulationTransGoals
			WHERE SimulationTransID IN
									(	SELECT ID
											FROM ScoreCardSimulationTrans
										WHERE SimulationID = @ID )

		DELETE FROM ScoreCardSimulationTransMembers
			WHERE SimulationTransID IN
									(	SELECT ID
											FROM ScoreCardSimulationTrans
										WHERE SimulationID = @ID )

		DELETE FROM ScoreCardSimulationTrans
			WHERE SimulationID = @ID

		UPDATE ScoreCardSimulations
			SET SimulationStatusID = 'Created'
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE ScoreCardSimulations_Create
-- =============================================
-- Author:		<Mustafa + Abu Alhijaa , , Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ScoreCardSimulations_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DEClARE @SimulationStatusID				VARCHAR(50)			DEClARE @SimulationDate							DATETIME
	DEClARE @ScoreCard						VARCHAR(250)

	DECLARE @SimulationTransID				INT					DECLARE @ScoreCardID							INT

	DECLARE @ForEachMember					BIT					DECLARE @ForEachEmployee						BIT
	DECLARE @EmpID							INT

	DECLARE @SimulationTransMemberID		INT					DECLARE @MemberTypeID							VARCHAR(50)
	DECLARE @MemberID						INT					DECLARE @SimulationTransMemberDetailsID			INT
	DECLARE @ScoreCardMemberID				INT					DECLARE @SimulationTransMemberPositionDetailsID	INT
	DECLARE @MemberID_P						INT

	DECLARE @ScoreValue						DECIMAL(18,6)		DECLARE @ActualValue							DECIMAL(18,6)
	DECLARE @TargetValue					DECIMAL(18,6)

	DECLARE @TransCount						INT					DECLARE	@ErrorMessage							VARCHAR(255)

	SELECT	@SimulationStatusID	= SimulationStatusID	,
			@ScoreCard			= ScoreCard				,
			@SimulationDate		= SimulationDate
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Created'
	BEGIN

		SELECT	@ID								SimulationID			, 
				ID								ScoreCardID				,
				StartDate						StartDate				,
				EndDate							EndDate					,
				DescriptionEn					DescriptionEn			,
				DescriptionAr					DescriptionAr			,
				ScoreStatusID					ScoreStatusID			,
				LastSimulatedDate				LastSimulatedDate		,
				ISNULL(ForEachMember	, 0 )	ForEachMember			,
				ISNULL(ForEachEmployee	, 0 )	ForEachEmployee
			INTO #ScoreCards_Temp
			FROM ScoreCards
		WHERE ISNULL(@ScoreCard , '')													<> ''
		  AND DBO.Gen_MultiCheckBox_Compare (@ScoreCard , CONVERT(VARCHAR(10) , ID))	= 1

		SELECT *
			INTO #ScoreCardGoals
			FROM ScoreCardGoals
		WHERE ScoreCardID IN (SELECT ScoreCardID
									FROM #ScoreCards_Temp )

		SELECT	ScoreCardID											ScoreCardID		,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(TargetValue, 0)))	TargetValue_Sum
			INTO #ScoreCardGoals_Target
			FROM ScoreCardGoals
		WHERE ScoreCardID IN (SELECT ScoreCardID 
									FROM #ScoreCards_Temp)
		GROUP BY ScoreCardID

		INSERT INTO ScoreCardSimulationTrans
			(	CompanyID			, SimulationID		, ScoreCardID		,
				StartDate			, EndDate			, DescriptionEn		, DescriptionAr		,
				TargetValue			, ScoreValue		, ActualValue		, ActionAmount		)
		SELECT 	@CompanyID			, SimulationID		, SC.ScoreCardID	,
				SC.StartDate		, SC.EndDate		, SC.DescriptionEn	, SC.DescriptionAr	,
				IIF(SC.ForEachMember = 0, IIF(SC.ForEachEmployee = 0, ISNULL(SCG_T.TargetValue_Sum, 0), 0) , 0)	,
				0					, 0					, 0
			FROM #ScoreCards_Temp					SC
				INNER JOIN #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID = SC.ScoreCardID
		WHERE SC.SimulationID	= @ID
		  AND ScoreStatusID		= 'Active'
		  --AND ISNULL(CONVERT(DATE,LastSimulatedDate),CONVERT(DATE,StartDate))	< CONVERT(DATE,@SimulationDate)

		INSERT INTO ScoreCardSimulationTransGoals
            (	CompanyID		, SimulationID				, SimulationTransID		, ScoreCardID				,
				ScoreCardGoalID	, MeasurementMethodID		, DescriptionEn			, DescriptionAr				,
				ActualValue		, ScoreValue				, Weight				,
				TargetValue		)
		SELECT	@CompanyID		, @ID						, SCST.ID				, SC.ScoreCardID			,
				SCG.ID			, SCG.MeasurementMethodID	, SCG.DescriptionEn		, SCG.DescriptionAr			,
				0				, 0							, ISNULL(SCG.Weight, 0)	,
				IIF(SC.ForEachMember = 0, IIF(SC.ForEachEmployee = 0, ISNULL(SCG.TargetValue, 0), 0) , 0)
			FROM #ScoreCardGoals SCG
					INNER JOIN	#ScoreCards_Temp			SC		ON SC.ScoreCardID	= SCG.ScoreCardID
					INNER JOIN	ScoreCardSimulationTrans	SCST	ON SCST.ScoreCardID	= SC.ScoreCardID
		WHERE SCST.SimulationID	= @ID

		INSERT INTO ScoreCardSimulationTransBeneficiaries
			(	CompanyID						, SimulationID			, SimulationTransID		, ScoreCardID						,
				MemberTypeID					, MemberID				, DescriptionEn			, DescriptionAr						,
				BenefitPercentage				, BenefitTypeID			, CommissionAmount		, AllocatedPercentage				,
				MemberTypeID_Temp				, MemberID_Temp			)
		SELECT	@CompanyID						, @ID					, SCST.ID				, SC.ScoreCardID					,
				SCB.MemberTypeID				, SCB.MemberID			, SCB.DescriptionEn		, SCB.DescriptionAr					,
				ISNULL(SCB.BenefitPercentage, 0), SCB.BenefitTypeID		, 0						, ISNULL(SCB.AllocatedPercentage, 0),
				SCB.MemberTypeID_Temp	, SCB.MemberID_Temp
			FROM ScoreCardBeneficiaries SCB
					INNER JOIN	#ScoreCards_Temp			SC		ON SC.ScoreCardID	= SCB.ScoreCardID
					INNER JOIN	ScoreCardSimulationTrans	SCST	ON SCST.ScoreCardID	= SC.ScoreCardID
		WHERE SCST.SimulationID	= @ID

		-- ###### ###### Members ##### ###### START
		BEGIN

			INSERT INTO ScoreCardSimulationTransMembers
				(	CompanyID			, SimulationID		, SimulationTransID			,
					ScoreCardID			, ScoreCardMemberID	, AllocatedPercentage		,
					MemberTypeID		, MemberID			, TargetValue														,
					ActualValue			, ScoreValue		, ScoreActionCategoryID		, ActionAmount							)

			SELECT 	@CompanyID			, @ID				, SCST.ID					,
					SC.ScoreCardID		, SCM.ID			, SCM.AllocatedPercentage	,
					SCM.MemberTypeID	, SCM.MemberID		, IIF(SC.ForEachMember = 1, ISNULL(SCG_T.TargetValue_Sum, 0) , 0)	,
					0					, 0					, NULL						, 0
				FROM ScoreCardSimulationTrans SCST
						INNER JOIN	#ScoreCards_Temp		SC		ON SC.ScoreCardID	= SCST.ScoreCardID 
						LEFT JOIN	ScoreCardMembers		SCM		ON SCST.ScoreCardID = SCM.ScoreCardID
						LEFT JOIN	#ScoreCardGoals_Target	SCG_T	ON SCG_T.ScoreCardID = SC.ScoreCardID
			WHERE SCST.SimulationID	= @ID

			INSERT INTO ScoreCardSimulationTransMemberGoals
				(	CompanyID			, SimulationID			, SimulationTransID			, SimulationTransMemberID	,
					ScoreCardID			, ScoreCardGoalID		, MemberID					, MeasurementMethodID		, 
					DescriptionEn		, DescriptionAr			, ActualValue				,
					ScoreValue			, TargetValue			,
					Weight				)
			SELECT	@CompanyID			, @ID					, SCSTM.SimulationTransID	, SCSTM.ID					,
					SCG.ScoreCardID		, SCG.ID				, SCSTM.MemberID			, SCG.MeasurementMethodID	,
					SCG.DescriptionEn	, SCG.DescriptionAr		, 0							, 
					0					, IIF(SC.ForEachMember = 1 , ISNULL(SCG.TargetValue, 0) , 0 )					, 
					Weight
				FROM #ScoreCardGoals SCG
						INNER JOIN	#ScoreCards_Temp				SC		ON SC.ScoreCardID		= SCG.ScoreCardID
						INNER JOIN	ScoreCardSimulationTransMembers SCSTM	ON SCSTM.ScoreCardID	= SC.ScoreCardID
			WHERE SCSTM.SimulationID = @ID

		END
		-- ###### ###### Members ##### ###### END

		-- ###### ###### Employees ##### ###### START
		BEGIN
			
			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								, 
					EmpID			, PositionID		, MemberTypeID			, MemberID									, 
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	,
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN HrOrganizations			Org		ON	Org.ID				= STM.MemberID
																	AND	STM.MemberTypeID	= 'Organization'
						INNER JOIN HrEmpTable				ET		ON	Org.ID				= ET.OrgID
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								,
					EmpID			, PositionID		, MemberTypeID			, MemberID									,
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	, 
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN HrOrgPositions			OrgP	ON	OrgP.ID				= STM.MemberID
																	AND	STM.MemberTypeID	= 'Position'
						INNER JOIN HrEmpTable				ET		ON	OrgP.ID				= ET.PositionID
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								, 
					EmpID			, PositionID		, MemberTypeID			, MemberID									,
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	, 
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN HrJobRoles				JobR	ON	JobR.ID				= STM.MemberID
																	AND	STM.MemberTypeID	= 'JobRole'
						INNER JOIN HrOrgPositions			OrgP	ON	OrgP.JobRoleID		= JobR.ID
						INNER JOIN HrEmpTable				ET		ON	OrgP.ID				= ET.PositionID
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								, 
					EmpID			, PositionID		, MemberTypeID			, MemberID									,
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	, 
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN SalesDivisionPositions	SDP		ON	SDP.SalesDivisionID	= STM.MemberID
																	AND	STM.MemberTypeID	= 'SalesDivision'
						INNER JOIN HrEmpTable				ET		ON	SDP.PositionID		= ET.PositionID
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								, 
					EmpID			, PositionID		, MemberTypeID			, MemberID									,
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	, 
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN HrEmpTable				ET		ON	ET.ID				= STM.MemberID
																	AND	STM.MemberTypeID	= 'Employee'
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployeeGoals
				(	CompanyID				, SimulationID		, SimulationTransID			, SimulationTransEmployeeID		,
					ScoreCardID				, ScoreCardGoalID	,
					EmpID					, PositionID		, MemberID					,
					MeasurementMethodID		, DescriptionEn		, DescriptionAr				,
					ActualValue				, ScoreValue		, TargetValue				,
					Weight					)
			SELECT	@CompanyID				, @ID				, SCSTE.SimulationTransID	, SCSTE.ID						,
					SC.ScoreCardID			, SCG.ID			,
					SCSTE.EmpID				, SCSTE.PositionID	, SCSTE.MemberID			,
					SCG.MeasurementMethodID	, SCG.DescriptionEn	, SCG.DescriptionAr			,
					0						, 0					, IIF(SC.ForEachEmployee = 1, ISNULL(SCG.TargetValue, 0), 0), 
					Weight
				FROM #ScoreCardGoals SCG
						INNER JOIN	#ScoreCards_Temp					SC		ON SC.ScoreCardID		= SCG.ScoreCardID
						INNER JOIN	ScoreCardSimulationTransEmployees	SCSTE	ON SCSTE.ScoreCardID	= SC.ScoreCardID
			WHERE SCSTE.SimulationID = @ID

			SELECT *
				INTO #ScoreCardSimulationTransBeneficiaries
				FROM ScoreCardSimulationTransBeneficiaries
			WHERE SimulationID = @ID

			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
				(	CompanyID			, SimulationID						, SimulationTransID			, SimulationTransBeneficiaryID	,
					ScoreCardID			, EmpID								, DescriptionEn				, DescriptionAr					, 
					CommissionAmount	, SimulationTransBeneficiaryStatusID,
					MemberTypeID		, MemberID							, MemberTypeID_Temp			, MemberID_Temp					,
					ActualValue			)
			SELECT	@CompanyID			, @ID								, SCSTB.SimulationTransID	, SCSTB.ID						,
					STE.ScoreCardID		, STE.EmpID							, STE.DescriptionEn			, STE.DescriptionAr				,
					0					, 'Created'							,
					SCSTB.MemberTypeID	, SCSTB.MemberID					, MemberTypeID_Temp			, MemberID_Temp					,
					0
				FROM #ScoreCardSimulationTransBeneficiaries SCSTB
					INNER JOIN ScoreCardSimulationTransEmployees STE	ON	STE.SimulationTransID	= SCSTB.SimulationTransID
																		AND	STE.ScoreCardID			= SCSTB.ScoreCardID
																		AND	STE.PositionID			= SCSTB.MemberID
			WHERE STE.SimulationID		= @ID
			  AND SCSTB.MemberTypeID	= 'Position'

			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
				(	CompanyID			, SimulationID						, SimulationTransID			, SimulationTransBeneficiaryID	,
					ScoreCardID			, EmpID								, DescriptionEn				, DescriptionAr					, 
					CommissionAmount	, SimulationTransBeneficiaryStatusID,
					MemberTypeID		, MemberID							, MemberTypeID_Temp			, MemberID_Temp					,
					ActualValue			)
			SELECT	@CompanyID			, @ID								, SCSTB.SimulationTransID	, SCSTB.ID						,
					SCSTB.ScoreCardID	, ET.ID								, ET.FullNameEn				, ET.FullNameAr					,
					0					, 'Created'							,
					SCSTB.MemberTypeID	, SCSTB.MemberID					, MemberTypeID_Temp			, MemberID_Temp					,
					0
				FROM #ScoreCardSimulationTransBeneficiaries SCSTB
					INNER JOIN HrEmpTable ET ON	ET.PositionID		= SCSTB.MemberID
											AND SCSTB.MemberTypeID	= 'Position'
			WHERE SCSTB.SimulationID	= @ID
			  AND SCSTB.MemberTypeID	= 'Position'
			  AND NOT EXISTS(SELECT 1
								FROM ScoreCardSimulationTransEmployees STE_1
									WHERE STE_1.EmpID				= ET.ID	
										AND STE_1.SimulationTransID	= SCSTB.SimulationTransID
										AND STE_1.SimulationID		= @ID)

			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
				(	CompanyID			, SimulationID						, SimulationTransID			, SimulationTransBeneficiaryID	,
					ScoreCardID			, EmpID								, DescriptionEn				, DescriptionAr					, 
					CommissionAmount	, SimulationTransBeneficiaryStatusID,
					MemberTypeID		, MemberID							, MemberTypeID_Temp			, MemberID_Temp					,
					ActualValue			)
			SELECT	@CompanyID			, @ID								, SCSTB.SimulationTransID	, SCSTB.ID						,
					STE.ScoreCardID		, STE.EmpID							, STE.DescriptionEn			, STE.DescriptionAr				,
					0					, 'Created'							,
					SCSTB.MemberTypeID	, SCSTB.MemberID					, MemberTypeID_Temp			, MemberID_Temp					,
					0
				FROM ScoreCardSimulationTransEmployees STE
					INNER JOIN #ScoreCardSimulationTransBeneficiaries SCSTB	ON	STE.SimulationTransID	= SCSTB.SimulationTransID
																			AND	STE.ScoreCardID			= SCSTB.ScoreCardID
																			AND	STE.EmpID				= SCSTB.MemberID
																			AND	STE.MemberTypeID		= SCSTB.MemberTypeID
			WHERE STE.SimulationID		= @ID
			  AND SCSTB.MemberTypeID	= 'Employee'

		END
		-- ###### ###### Employees ##### ###### END

		DROP TABLE #ScoreCards_Temp
		
		DROP TABLE #ScoreCardGoals

		DROP TABLE #ScoreCardGoals_Target

		----- ( STEP 7 ) UPDATE SCORE CARD SIMULATIONS
		UPDATE ScoreCardSimulations
			SET SimulationStatusID = 'Fetched'
		WHERE ID	=	@ID

	END

END


-- SQL_STORED_PROCEDURE ScoreCardSimulations_Create_Backup
-- =============================================
-- Author:		<Mustafa + Abu Alhijaa , , Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ScoreCardSimulations_Create_Backup]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DEClARE @SimulationStatusID				VARCHAR(50)			DEClARE @SimulationDate							DATETIME
	DEClARE @ScoreCard						VARCHAR(50)

	DECLARE @SimulationTransID				INT					DECLARE @ScoreCardID							INT

	DECLARE @ForEachMember					BIT					DECLARE @ForEachEmployee						BIT
	DECLARE @EmpID							INT

	DECLARE @SimulationTransMemberID		INT					DECLARE @MemberTypeID							VARCHAR(50)
	DECLARE @MemberID						INT					DECLARE @SimulationTransMemberDetailsID			INT
	DECLARE @ScoreCardMemberID				INT					DECLARE @SimulationTransMemberPositionDetailsID	INT
	DECLARE @MemberID_P						INT

	DECLARE @ScoreValue						DECIMAL(18,6)		DECLARE @ActualValue							DECIMAL(18,6)
	DECLARE @TargetValue					DECIMAL(18,6)

	DECLARE @TransCount						INT					DECLARE	@ErrorMessage							VARCHAR(255)

	SELECT	@SimulationStatusID	= SimulationStatusID	,
			@ScoreCard			= ScoreCard				,
			@SimulationDate		= SimulationDate
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Created'
	BEGIN

		SELECT	@ID AS SimulationID , ID AS ScoreCardID , StartDate	, EndDate , DescriptionEn , DescriptionAr , ScoreStatusID , LastSimulatedDate INTO #ScoreCard
			FROM ScoreCards
		WHERE ISNULL(@ScoreCard , '')													<> ''
		  AND DBO.Gen_MultiCheckBox_Compare (@ScoreCard , CONVERT(VARCHAR(10) , ID))	= 1

		----- ( STEP 1 ) FETCH SCORE CARDS
		INSERT INTO ScoreCardSimulationTrans
			(	CompanyID			,
				SimulationID		, ScoreCardID		,
				StartDate			, EndDate			,
				DescriptionEn		, DescriptionAr		,
				TargetValue			, ScoreValue		, 
				ActualValue			, ActionAmount		)

		SELECT 	@CompanyID			,
				SimulationID		, ScoreCardID		,
				StartDate			, EndDate			,
				SC.DescriptionEn	, SC.DescriptionAr	,
				0					, 0					,
				0					, 0
			FROM #ScoreCard SC
		WHERE SimulationID														= @ID
		  AND ScoreStatusID														= 'Active'
		  --AND ISNULL(CONVERT(DATE,LastSimulatedDate),CONVERT(DATE,StartDate))	< CONVERT(DATE,@SimulationDate)

		DECLARE SimulationTrans CURSOR FOR
			SELECT  ID , ScoreCardID
				FROM ScoreCardSimulationTrans
					WHERE SimulationID = @ID

		OPEN SimulationTrans
		FETCH NEXT FROM SimulationTrans INTO @SimulationTransID , @ScoreCardID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SELECT	@ForEachMember		= ISNULL(ForEachMember		, 0 )	,
					@ForEachEmployee	= ISNULL(ForEachEmployee	, 0 )
				FROM ScoreCards
			WHERE ID = @ScoreCardID

			SELECT @TargetValue = SUM(TargetValue)
				FROM ScoreCardGoals
			WHERE ScoreCardID = @ScoreCardID

			IF	@ForEachMember		= 0
			AND @ForEachEmployee	= 0
			BEGIN

				UPDATE ScoreCardSimulationTrans
					SET TargetValue = @TargetValue
				WHERE ID = @SimulationTransID

			END

			------- ( STEP 2 ) FETCH SCORE CARDS MEMBERS
			INSERT INTO ScoreCardSimulationTransMembers
                (	CompanyID			, SimulationTransID		, ScoreCardMemberID								, SimulationID	,
					MemberTypeID		, MemberID				, TargetValue									, 
					ActualValue			, ScoreValue			, ScoreActionCategoryID							, 
					ActionAmount		, ScoreCardID			)

			SELECT 	@CompanyID			, @SimulationTransID	, SCM.ID										,@ID,
					MemberTypeID		, MemberID				, IIF(@ForEachMember = 1 , @TargetValue	, 0 )	,
					0					, 0						, NULL											,
					0					, @ScoreCardID
				FROM ScoreCardSimulationTrans SCST
					LEFT JOIN ScoreCardMembers SCM ON SCST.ScoreCardID = SCM.ScoreCardID
			WHERE SimulationID		= @ID
			  AND SCM.ScoreCardID	= @ScoreCardID

			SELECT *
				INTO #ScoreCardGoals
				FROM ScoreCardGoals
			WHERE ScoreCardID = @ScoreCardID

			SELECT *
				INTO #ScoreCardSimulationTransMembers
				FROM ScoreCardSimulationTransMembers
			WHERE SimulationTransID = @SimulationTransID

			INSERT INTO ScoreCardSimulationTransMemberGoals
				(	CompanyID		, SimulationTransMemberID							, ScoreCardID			, SimulationID	,
					ScoreCardGoalID	, MemberID											, MeasurementMethodID	, 
					DescriptionEn	, DescriptionAr										, ActualValue			, 
					ScoreValue		, TargetValue										, 
					Weight			, SimulationTransID									)
																						
			SELECT	@CompanyID		, SCSTM.ID											, @ScoreCardID			,@ID,
					SCG.ID			, @MemberID											, MeasurementMethodID	,
					DescriptionEn	, DescriptionAr										, 0						, 
					0				, IIF(@ForEachMember = 1 , SCG.TargetValue	, 0 )	, 
					Weight			, SCSTM.SimulationTransID
				FROM #ScoreCardGoals						SCG
				INNER JOIN #ScoreCardSimulationTransMembers SCSTM ON SCSTM.ScoreCardID = @ScoreCardID
			--WHERE DATEADD( MONTH , 1 , ISNULL(CONVERT(DATE,LastSimulatedDate),CONVERT(DATE,@SimulationDate)) ) < CONVERT(DATE,@SimulationDate)

			DECLARE ScoreCardSimulationTransMembers CURSOR FOR
				SELECT ID , MemberTypeID , MemberID
					FROM ScoreCardSimulationTransMembers
						WHERE SimulationTransID = @SimulationTransID

			OPEN ScoreCardSimulationTransMembers
			FETCH NEXT FROM ScoreCardSimulationTransMembers INTO @SimulationTransMemberID , @MemberTypeID , @MemberID

			WHILE @@FETCH_STATUS = 0
			BEGIN
			
				IF @MemberTypeID = 'Organization'
				BEGIN

					INSERT INTO ScoreCardSimulationTransEmployees
						(	CompanyID		, SimulationTransID		, ScoreCardID			, SimulationID	,
							EmpID			, PositionID			, MemberID				, 
							DescriptionEn	, DescriptionAr			, TargetValue			, 
							ActualValue		, ScoreValue			, ScoreActionCategoryID	, 
							ActionAmount	)

					SELECT	@CompanyID		, @SimulationTransID	, @ScoreCardID			,@ID,
							H.ID			, H.PositionID			, @MemberID				,
							H.FullNameEn	, H.FullNameAr			, IIF(@ForEachEmployee = 1 , @TargetValue	, 0 )	,
							0				, 0						, NULL					,
							0
						FROM  HrEmpTable				H
						LEFT JOIN	HrOrganizations		O	ON O.ID				= H.OrgID
						INNER JOIN	ScoreCardMembers	SCM	ON SCM.ScoreCardID	= @ScoreCardID
					WHERE O.ID		= @MemberID
					  AND H.EmpStatusID	= 'On Duty'
					  AND MemberID	= @MemberID

				END

				ELSE IF @MemberTypeID = 'Position'
				BEGIN
				
					INSERT INTO ScoreCardSimulationTransEmployees
						(	CompanyID		, SimulationTransID		, ScoreCardID			, SimulationID	,
							EmpID			, PositionID			, MemberID				, 
							DescriptionEn	, DescriptionAr			, TargetValue			, 
							ActualValue		, ScoreValue			, ScoreActionCategoryID	, 
							ActionAmount	)

					SELECT	@CompanyID		, @SimulationTransID	, @ScoreCardID			,@ID,
							H.ID			, H.PositionID			, @MemberID				,
							H.FullNameEn	, H.FullNameAr			, IIF(@ForEachEmployee = 1 , @TargetValue	, 0 )	,
							0				, 0						, NULL					,
							0
						FROM  HrEmpTable				H
						LEFT JOIN	HrOrgPositions		OP	ON OP.ID			= H.PositionID
						LEFT JOIN	ScoreCardMembers	SCM	ON SCM.ScoreCardID	= @ScoreCardID
					WHERE OP.ID		= @MemberID
					  AND H.EmpStatusID	= 'On Duty'
					  AND MemberID	= @MemberID

				END

				ELSE IF @MemberTypeID = 'JobRole'
				BEGIN
				
					INSERT INTO ScoreCardSimulationTransEmployees
						(	CompanyID		, SimulationTransID		, ScoreCardID			, SimulationID	,
							EmpID			, PositionID			, MemberID				, 
							DescriptionEn	, DescriptionAr			, TargetValue			, 
							ActualValue		, ScoreValue			, ScoreActionCategoryID	, 
							ActionAmount	)

					SELECT	@CompanyID		, @SimulationTransID	, @ScoreCardID			,@ID,
							H.ID			, H.PositionID			, @MemberID				,
							H.FullNameEn	, H.FullNameAr			, IIF(@ForEachEmployee = 1 , @TargetValue	, 0 )	,
							0				, 0						, NULL					,
							0
						FROM  HrEmpTable					H
						LEFT JOIN	HrOrgPositions		OP	ON OP.ID			= H.PositionID
						LEFT JOIN	HrJobRoles			JR	ON JR.ID			= OP.JobRoleID
						INNER JOIN	ScoreCardMembers	SCM	ON SCM.ScoreCardID	= @ScoreCardID
					WHERE OP.ID		= @MemberID
					  AND H.EmpStatusID	= 'On Duty'
					  AND MemberID	= @MemberID

				END 

				ELSE IF @MemberTypeID = 'SalesDivision'
				BEGIN
				
					INSERT INTO ScoreCardSimulationTransEmployees
						(	CompanyID		, SimulationTransID		, ScoreCardID			, SimulationID	,
							EmpID			, PositionID			, MemberID				, 
							DescriptionEn	, DescriptionAr			, TargetValue			, 
							ActualValue		, ScoreValue			, ScoreActionCategoryID	, 
							ActionAmount	)

					SELECT	@CompanyID		, @SimulationTransID	, @ScoreCardID			,@ID,
							H.ID			, H.PositionID			, @MemberID				,
							H.FullNameEn	, H.FullNameAr			, IIF(@ForEachEmployee = 1 , @TargetValue	, 0 )	,
							0				, 0						, NULL					,
							0
						FROM  HrEmpTable					H
						LEFT JOIN	SalesDivisionPositions	SD	ON SD.PositionID	= H.PositionID
						INNER JOIN ScoreCardMembers			SCM	ON SCM.ScoreCardID	= @ScoreCardID
					WHERE SD.ID		= @MemberID
					  AND H.EmpStatusID	= 'On Duty'
					  AND MemberID	= @MemberID

				END

				ELSE IF @MemberTypeID = 'Employee'
				BEGIN
				
					INSERT INTO ScoreCardSimulationTransEmployees
						(	CompanyID		, SimulationTransID		, ScoreCardID			, SimulationID	,
							EmpID			, PositionID			, MemberID				, 
							DescriptionEn	, DescriptionAr			, TargetValue			, 
							ActualValue		, ScoreValue			, ScoreActionCategoryID	, 
							ActionAmount	)

					SELECT	@CompanyID		, @SimulationTransID	, @ScoreCardID			,@ID,
							H.ID			, H.PositionID			, @MemberID				,
							H.FullNameEn	, H.FullNameAr			, IIF(@ForEachEmployee = 1 , @TargetValue	, 0 )	,
							0				, 0						, NULL					,
							0
						FROM  HrEmpTable H
						INNER JOIN ScoreCardMembers	SCM	ON SCM.ScoreCardID	= @ScoreCardID
					WHERE H.ID			= @MemberID
					  AND H.EmpStatusID	= 'On Duty'
					  AND MemberID		= @MemberID

				END 

				FETCH NEXT FROM ScoreCardSimulationTransMembers INTO @SimulationTransMemberID , @MemberTypeID , @MemberID

			END

			CLOSE ScoreCardSimulationTransMembers
			DEALLOCATE ScoreCardSimulationTransMembers

			INSERT INTO ScoreCardSimulationTransGoals
                (	CompanyID		, SimulationTransID		, ScoreCardID	, SimulationID	,
					ScoreCardGoalID	, MeasurementMethodID	, 
					DescriptionEn	, DescriptionAr			, 
					ActualValue		, ScoreValue			, TargetValue	,
					Weight			)

			SELECT	@CompanyID		, @SimulationTransID	, @ScoreCardID	, @ID,
					ID				, MeasurementMethodID	,
					DescriptionEn	, DescriptionAr			,
					0				, 0						, IIF(@ForEachMember = 0 , IIF(@ForEachEmployee = 0 ,  TargetValue	, 0 ) , 0 )	,
					Weight
				FROM #ScoreCardGoals
			--WHERE DATEADD( MONTH , 1 , ISNULL(CONVERT(DATE,LastSimulatedDate),CONVERT(DATE,@SimulationDate)) ) < CONVERT(DATE,@SimulationDate)

			SELECT *
				INTO #ScoreCardSimulationTransEmployees
				FROM ScoreCardSimulationTransEmployees
			WHERE SimulationTransID = @SimulationTransID

			INSERT INTO ScoreCardSimulationTransEmployeeGoals
				(	CompanyID			, SimulationTransEmployeeID	, ScoreCardID			, SimulationID	,
					ScoreCardGoalID		, EmpID						, MeasurementMethodID	, 
					DescriptionEn		, DescriptionAr				, ActualValue			, 
					ScoreValue			, TargetValue				, 
					Weight				, SimulationTransID			, PositionID			,
					MemberID			)

			SELECT	@CompanyID			, SCSTE.ID					, @ScoreCardID			,@ID,
					SCG.ID				, EmpID						, MeasurementMethodID	,
					SCG.DescriptionEn	, SCG.DescriptionAr			, 0						,
					0					, IIF(@ForEachEmployee = 1 , SCG.TargetValue, 0 )	,
					Weight				, SCSTE.SimulationTransID	, PositionID			,
					MemberID
				FROM #ScoreCardSimulationTransEmployees SCSTE
				INNER JOIN #ScoreCardGoals				SCG		ON SCG.ScoreCardID = @ScoreCardID
			--WHERE DATEADD( MONTH , 1 , ISNULL(CONVERT(DATE,LastSimulatedDate),CONVERT(DATE,@SimulationDate)) ) < CONVERT(DATE,@SimulationDate)

			SELECT *
				INTO #ScoreCardBeneficiaries
				FROM ScoreCardBeneficiaries
			WHERE ScoreCardID = @ScoreCardID

			INSERT INTO ScoreCardSimulationTransBeneficiaries
				(	CompanyID			, SimulationTransID		, ScoreCardID			,SimulationID	,
					MemberTypeID		, MemberID				,
					DescriptionEn		, DescriptionAr			, BenefitPercentage		,
					BenefitTypeID		, CommissionAmount		, AllocatedPercentage	,
					MemberTypeID_Temp	, MemberID_Temp			)

			SELECT	@CompanyID			, @SimulationTransID	, @ScoreCardID			,@ID,
					MemberTypeID		, MemberID				, 
					DescriptionEn		, DescriptionAr			, BenefitPercentage		,
					BenefitTypeID		, 0						, AllocatedPercentage	,
					MemberTypeID_Temp	, MemberID_Temp
				FROM #ScoreCardBeneficiaries

			SELECT *
				INTO #ScoreCardSimulationTransBeneficiaries
				FROM ScoreCardSimulationTransBeneficiaries
			WHERE SimulationTransID = @SimulationTransID
			  AND MemberTypeID		= 'Position'

			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
				(	CompanyID			, SimulationTransBeneficiaryID	, ScoreCardID							, SimulationID	,
					EmpID				, DescriptionEn					, DescriptionAr							, 
					CommissionAmount	, SimulationTransID				, SimulationTransBeneficiaryStatusID	,
					MemberTypeID		, MemberID						,
					MemberTypeID_Temp	, MemberID_Temp					)

			SELECT	@CompanyID			, SCSTB.ID						, @ScoreCardID							, @ID,
					H.EmpID				, H.DescriptionEn				, H.DescriptionAr						,
					0					, SCSTB.SimulationTransID		, 'Created'								,
					SCSTB.MemberTypeID	, SCSTB.MemberID				, 
					MemberTypeID_Temp	, MemberID_Temp
				FROM  #ScoreCardSimulationTransEmployees			H
				INNER JOIN #ScoreCardSimulationTransBeneficiaries	SCSTB	ON H.PositionID	= SCSTB.MemberID

			SELECT *
				INTO #ScoreCardSimulationTransBeneficiaries_Emp
				FROM ScoreCardSimulationTransBeneficiaries
			WHERE SimulationTransID = @SimulationTransID
			  AND MemberTypeID		= 'Employee'

			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
				(	CompanyID			, SimulationTransBeneficiaryID	, ScoreCardID							, SimulationID	,
					EmpID				, DescriptionEn					, DescriptionAr							, 
					CommissionAmount	, SimulationTransID				, SimulationTransBeneficiaryStatusID	,
					MemberTypeID		, MemberID						,
					MemberTypeID_Temp	, MemberID_Temp					)

			SELECT	@CompanyID			, SCSTB.ID						, @ScoreCardID							,@ID,
					H.EmpID				, H.DescriptionEn				, H.DescriptionAr						,
					0					, SCSTB.SimulationTransID		, 'Created'								,
					SCSTB.MemberTypeID	, SCSTB.MemberID				, 
					MemberTypeID_Temp	, MemberID_Temp
				FROM  #ScoreCardSimulationTransEmployees				H
				INNER JOIN #ScoreCardSimulationTransBeneficiaries_Emp	SCSTB	ON H.EmpID	= SCSTB.MemberID

			DROP TABLE #ScoreCardGoals

			DROP TABLE #ScoreCardSimulationTransMembers

			DROP TABLE #ScoreCardSimulationTransEmployees

			DROP TABLE #ScoreCardSimulationTransBeneficiaries_Emp

			DROP TABLE #ScoreCardBeneficiaries

			DROP TABLE #ScoreCardSimulationTransBeneficiaries

			FETCH NEXT FROM SimulationTrans INTO @SimulationTransID , @ScoreCardID

		END

		CLOSE SimulationTrans
		DEALLOCATE SimulationTrans

		DROP TABLE #ScoreCard
		
		----- ( STEP 7 ) UPDATE SCORE CARD SIMULATIONS
		UPDATE ScoreCardSimulations
			SET SimulationStatusID ='Fetched'
		WHERE ID	=	@ID

	END

END

		--DROP TABLE 

		----- ( STEP 3 ) FETCH SCORE CARDS MEMBERS POSITIONS , EMPLOYEES AND GOALS
		--DECLARE ScoreCardSimulationTrans CURSOR FOR
		--	SELECT ID , ScoreCardID
		--		FROM ScoreCardSimulationTrans
		--			WHERE SimulationID = @ID

		--OPEN ScoreCardSimulationTrans
		--FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID

		--WHILE @@FETCH_STATUS = 0
		--BEGIN

		--	----- ( STEP 4 ) FETCH SCORE CARDS MEMBERS POSITIONS
		--	--DECLARE ScoreCardSimulationTransMembers CURSOR FOR
		--	--	SELECT ID , MemberTypeID , MemberID , ScoreCardMemberID
		--	--		FROM ScoreCardSimulationTransMembers
		--	--			WHERE SimulationTransID = @SimulationTransID

		--	--OPEN ScoreCardSimulationTransMembers
		--	--FETCH NEXT FROM ScoreCardSimulationTransMembers INTO @SimulationTransMemberID , @MemberTypeID , @MemberID , @ScoreCardMemberID

		--	--WHILE @@FETCH_STATUS = 0
		--	--BEGIN

		--	--	BEGIN

		--	--		INSERT INTO ScoreCardSimulationTransBeneficiaries
		--	--			(	CompanyID			,
		--	--				MemberTypeID		, MemberID					, 
		--	--				DescriptionEn		, DescriptionAr				, 
		--	--				BenefitPercentage	, AllocatedPercentage		,
		--	--				SimulationTransID	)

		--	--		SELECT	@CompanyID			,
		--	--				MemberTypeID		, MemberID					, 
		--	--				DescriptionEn		, DescriptionAr				, 
		--	--				BenefitPercentage	, AllocatedPercentage		,
		--	--				@SimulationTransID
		--	--			FROM ScoreCardBeneficiaries
		--	--		WHERE ScoreCardID			= @ScoreCardID
		--	--		  AND ScoreCardMemberID		= @ScoreCardMemberID

		--	--		----- ( STEP 5 ) FETCH SCORE CARDS MEMBERS EMPLOYEES
		--	--		DECLARE SimulationTransMemberPositions CURSOR FOR
		--	--			SELECT ID , MemberID
		--	--				FROM ScoreCardSimulationTransBeneficiaries
		--	--					WHERE MemberID	= @MemberID

		--	--		OPEN SimulationTransMemberPositions
		--	--		FETCH NEXT FROM SimulationTransMemberPositions INTO @SimulationTransMemberDetailsID , @MemberID_P

		--	--		WHILE @@FETCH_STATUS = 0
		--	--		BEGIN

		--	--			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
		--	--				(	CompanyID				, 
		--	--					EmpID					, DescriptionEn						, DescriptionAr			,
		--	--					SimulationTransBeneficiaryID)

		--	--			SELECT	@CompanyID				,
		--	--					H.ID					, H.FullNameEn						, H.FullNameAr			,
		--	--					@SimulationTransMemberDetailsID
		--	--				FROM  HrEmpTable				H
		--	--				LEFT JOIN	HrOrgPositions		OP	ON OP.ID = H.PositionID
		--	--			WHERE OP.ID			=	@MemberID_P
		--	--			  AND H.EmpStatusID	IN	( 'On Duty' , 'Active' )

		--	--			----- ( STEP 6 ) FETCH SCORE CARDS MEMBERS GOALS
		--	--			--DECLARE SimulationTransMemberPositionDetails CURSOR FOR
		--	--			--	SELECT ID , EmpID
		--	--			--		FROM ScoreCardSimulationTransBeneficiaryEmployees
		--	--			--			WHERE SimulationTransMemberDetailsID = @SimulationTransMemberDetailsID

		--	--			--OPEN SimulationTransMemberPositionDetails
		--	--			--FETCH NEXT FROM SimulationTransMemberPositionDetails INTO @SimulationTransMemberPositionDetailsID , @EmpID

		--	--			--WHILE @@FETCH_STATUS = 0
		--	--			--BEGIN

		--	--			--	SELECT	@ForEachEmployee = ISNULL(ForEachEmployee , 0 )
		--	--			--		FROM ScoreCards
		--	--			--	WHERE ID = @ScoreCardID

		--	--			--	SET @TransCount = 0

		--	--			--	SELECT @TransCount = ISNULL(COUNT(ID),1)
		--	--			--		FROM ScoreCardMembers
		--	--			--	WHERE ScoreCardID = @ScoreCardID

		--	--			--	INSERT INTO ScoreCardSimulationTransMemberPositionDetailsGoals
		--	--			--		(	CompanyID			, SimulationTransMemberDetailsEmpID			, ScoreCardGoalID					,
		--	--			--			ScoreCardMemberID	, EmpID										, MeasurementMethodID				,
		--	--			--			DescriptionEn		, DescriptionAr								, 
		--	--			--			ActualValue			, ScoreValue								, 
		--	--			--			TargetValue																							,
		--	--			--			Weight				, TargetValueTemp							, ScoreCardID						)

		--	--			--	SELECT	@CompanyID			, @SimulationTransMemberPositionDetailsID	, ID								,
		--	--			--			@ScoreCardMemberID	, @EmpID									, MeasurementMethodID				,
		--	--			--			DescriptionEn		, DescriptionAr								,
		--	--			--			0					, 0											, 
		--	--			--			IIF(@ForEachEmployee = 1 , TargetValue	, 0 )					,
		--	--			--			Weight				, TargetValue								, @ScoreCardID
		--	--			--		FROM ScoreCardGoals
		--	--			--	WHERE ScoreCardID = @ScoreCardID

		--	--			--	FETCH NEXT FROM SimulationTransMemberPositionDetails INTO @SimulationTransMemberPositionDetailsID , @EmpID

		--	--			--END

		--	--			--CLOSE SimulationTransMemberPositionDetails
		--	--			--DEALLOCATE SimulationTransMemberPositionDetails

		--	--			FETCH NEXT FROM SimulationTransMemberPositions INTO @SimulationTransMemberDetailsID , @MemberID_P

		--	--		END

		--	--		CLOSE SimulationTransMemberPositions
		--	--		DEALLOCATE SimulationTransMemberPositions

		--	--	END

		--	--	FETCH NEXT FROM ScoreCardSimulationTransMembers INTO @SimulationTransMemberID , @MemberTypeID , @MemberID , @ScoreCardMemberID

		--	--END

		--	--CLOSE ScoreCardSimulationTransMembers
		--	--DEALLOCATE ScoreCardSimulationTransMembers

		--	FETCH NEXT FROM ScoreCardSimulationTrans INTO @SimulationTransID , @ScoreCardID

		--END

		--CLOSE ScoreCardSimulationTrans
		--DEALLOCATE ScoreCardSimulationTrans

		------- ( STEP 6 ) UPDATE TARGET VALUE 
		--DECLARE SimulationTrans CURSOR FOR
		--	SELECT ScoreCardID , ISNULL(ForEachMember, 0 ) , ISNULL(ForEachEmployee	, 0 )
		--		FROM ScoreCardSimulationTrans	SCST	
		--			INNER JOIN ScoreCards		SC		ON SC.ID = SCST.ScoreCardID
		--			WHERE SimulationID = @ID

		--OPEN SimulationTrans
		--FETCH NEXT FROM SimulationTrans INTO @ScoreCardID , @ForEachMember , @ForEachEmployee

		--WHILE @@FETCH_STATUS = 0
		--BEGIN

		--	--SELECT	@ForEachMember		= ISNULL(ForEachMember		, 0 )	,
		--	--		@ForEachEmployee	= ISNULL(ForEachEmployee	, 0 )
		--	--	FROM ScoreCards
		--	--WHERE ID = @ScoreCardID

		--	IF	@ForEachMember		= 0
		--	AND @ForEachEmployee	= 0
		--	BEGIN
		--	--RAISERROR('111' , 18 , 1)
		--	--		RETURN
		--		SET @TransCount = 0

		--		SELECT @TransCount = ISNULL(COUNT(ID),0)
		--			FROM ScoreCardSimulationTransMemberPositionDetails
		--		WHERE SimulationTransMemberDetailsID IN 
		--											(	SELECT ID
		--													FROM ScoreCardSimulationTransMemberPositions
		--												WHERE SimulationTransMemberID IN 
		--												(	SELECT ID
		--														FROM ScoreCardSimulationTransMembers
		--													WHERE SimulationTransID IN 
		--													(	SELECT ID
		--															FROM ScoreCardSimulationTrans
		--														WHERE SimulationID = @ID ) ) )
 
		--		UPDATE ScoreCardSimulationTransMemberPositionDetailsGoals
		--			SET TargetValue = TargetValueTemp / @TransCount
		--		WHERE ScoreCardID = @ScoreCardID

		--		--UPDATE ScoreCardSimulationTransMemberPositionDetailsGoals
		--		--	SET TargetValue = TargetValueTemp / @TransCount
		--		--WHERE SimulationTransMemberDetailsEmpID IN 
		--		--										(	SELECT ID 
		--		--												FROM ScoreCardSimulationTransMemberPositionDetails 
		--		--											WHERE SimulationTransMemberDetailsID IN 
		--		--											(	SELECT ID
		--		--													FROM ScoreCardSimulationTransMemberPositions
		--		--												WHERE SimulationTransMemberID IN 
		--		--												(	SELECT ID
		--		--														FROM ScoreCardSimulationTransMembers
		--		--													WHERE SimulationTransID IN (	SELECT ID
		--		--																						FROM ScoreCardSimulationTrans
		--		--																					WHERE SimulationID = @ID ) ) ) ) 

		--	END

		--	FETCH NEXT FROM SimulationTrans INTO @ScoreCardID , @ForEachMember , @ForEachEmployee

		--END

		--CLOSE SimulationTrans
		--DEALLOCATE SimulationTrans



-- SQL_STORED_PROCEDURE ScoreCardSimulations_Create_BACKUP_BACKUP
-- =============================================
-- Author:		<Mustafa + Abu Alhijaa , , Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ScoreCardSimulations_Create_BACKUP_BACKUP]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DEClARE @SimulationStatusID				VARCHAR(50)			DEClARE @SimulationDate							DATETIME
	DEClARE @ScoreCard						VARCHAR(250)

	DECLARE @SimulationTransID				INT					DECLARE @ScoreCardID							INT

	DECLARE @ForEachMember					BIT					DECLARE @ForEachEmployee						BIT
	DECLARE @EmpID							INT

	DECLARE @SimulationTransMemberID		INT					DECLARE @MemberTypeID							VARCHAR(50)
	DECLARE @MemberID						INT					DECLARE @SimulationTransMemberDetailsID			INT
	DECLARE @ScoreCardMemberID				INT					DECLARE @SimulationTransMemberPositionDetailsID	INT
	DECLARE @MemberID_P						INT

	DECLARE @ScoreValue						DECIMAL(18,6)		DECLARE @ActualValue							DECIMAL(18,6)
	DECLARE @TargetValue					DECIMAL(18,6)

	DECLARE @TransCount						INT					DECLARE	@ErrorMessage							VARCHAR(255)

	SELECT	@SimulationStatusID	= SimulationStatusID	,
			@ScoreCard			= ScoreCard				,
			@SimulationDate		= SimulationDate
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Created'
	BEGIN

		SELECT	@ID								SimulationID			, 
				ID								ScoreCardID				,
				StartDate						StartDate				,
				EndDate							EndDate					,
				DescriptionEn					DescriptionEn			,
				DescriptionAr					DescriptionAr			,
				ScoreStatusID					ScoreStatusID			,
				LastSimulatedDate				LastSimulatedDate		,
				ISNULL(ForEachMember	, 0 )	ForEachMember			,
				ISNULL(ForEachEmployee	, 0 )	ForEachEmployee
			INTO #ScoreCards_Temp
			FROM ScoreCards
		WHERE ISNULL(@ScoreCard , '')													<> ''
		  AND DBO.Gen_MultiCheckBox_Compare (@ScoreCard , CONVERT(VARCHAR(10) , ID))	= 1

		SELECT *
			INTO #ScoreCardGoals
			FROM ScoreCardGoals
		WHERE ScoreCardID IN (SELECT ScoreCardID
									FROM #ScoreCards_Temp )

		SELECT	ScoreCardID											ScoreCardID		,
				CONVERT(DECIMAL(18,6), SUM(ISNULL(TargetValue, 0)))	TargetValue_Sum
			INTO #ScoreCardGoals_Target
			FROM ScoreCardGoals
		WHERE ScoreCardID IN (SELECT ScoreCardID 
									FROM #ScoreCards_Temp)
		GROUP BY ScoreCardID

		INSERT INTO ScoreCardSimulationTrans
			(	CompanyID			, SimulationID		, ScoreCardID		,
				StartDate			, EndDate			, DescriptionEn		, DescriptionAr		,
				TargetValue			, ScoreValue		, ActualValue		, ActionAmount		)
		SELECT 	@CompanyID			, SimulationID		, SC.ScoreCardID	,
				SC.StartDate		, SC.EndDate		, SC.DescriptionEn	, SC.DescriptionAr	,
				IIF(SC.ForEachMember = 0, IIF(SC.ForEachEmployee = 0, ISNULL(SCG_T.TargetValue_Sum, 0), 0) , 0)	,
				0					, 0					, 0
			FROM #ScoreCards_Temp					SC
				INNER JOIN #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID = SC.ScoreCardID
		WHERE SC.SimulationID	= @ID
		  AND ScoreStatusID		= 'Active'
		  --AND ISNULL(CONVERT(DATE,LastSimulatedDate),CONVERT(DATE,StartDate))	< CONVERT(DATE,@SimulationDate)

		INSERT INTO ScoreCardSimulationTransGoals
            (	CompanyID		, SimulationID				, SimulationTransID		, ScoreCardID				,
				ScoreCardGoalID	, MeasurementMethodID		, DescriptionEn			, DescriptionAr				,
				ActualValue		, ScoreValue				, Weight				,
				TargetValue		)
		SELECT	@CompanyID		, @ID						, SCST.ID				, SC.ScoreCardID			,
				SCG.ID			, SCG.MeasurementMethodID	, SCG.DescriptionEn		, SCG.DescriptionAr			,
				0				, 0							, ISNULL(SCG.Weight, 0)	,
				IIF(SC.ForEachMember = 0, IIF(SC.ForEachEmployee = 0, ISNULL(SCG.TargetValue, 0), 0) , 0)
			FROM #ScoreCardGoals SCG
					INNER JOIN	#ScoreCards_Temp			SC		ON SC.ScoreCardID	= SCG.ScoreCardID
					INNER JOIN	ScoreCardSimulationTrans	SCST	ON SCST.ScoreCardID	= SC.ScoreCardID
		WHERE SCST.SimulationID	= @ID

		INSERT INTO ScoreCardSimulationTransBeneficiaries
			(	CompanyID						, SimulationID			, SimulationTransID		, ScoreCardID						,
				MemberTypeID					, MemberID				, DescriptionEn			, DescriptionAr						,
				BenefitPercentage				, BenefitTypeID			, CommissionAmount		, AllocatedPercentage				,
				MemberTypeID_Temp				, MemberID_Temp			)
		SELECT	@CompanyID						, @ID					, SCST.ID				, SC.ScoreCardID					,
				SCB.MemberTypeID				, SCB.MemberID			, SCB.DescriptionEn		, SCB.DescriptionAr					,
				ISNULL(SCB.BenefitPercentage, 0), SCB.BenefitTypeID		, 0						, ISNULL(SCB.AllocatedPercentage, 0),
				SCB.MemberTypeID_Temp	, SCB.MemberID_Temp
			FROM ScoreCardBeneficiaries SCB
					INNER JOIN	#ScoreCards_Temp			SC		ON SC.ScoreCardID	= SCB.ScoreCardID
					INNER JOIN	ScoreCardSimulationTrans	SCST	ON SCST.ScoreCardID	= SC.ScoreCardID
		WHERE SCST.SimulationID	= @ID

		-- ###### ###### Members ##### ###### START
		BEGIN

			INSERT INTO ScoreCardSimulationTransMembers
				(	CompanyID			, SimulationID		, SimulationTransID		,
					ScoreCardID			, ScoreCardMemberID	,
					MemberTypeID		, MemberID			, TargetValue													,
					ActualValue			, ScoreValue		, ScoreActionCategoryID	, ActionAmount							)
			SELECT 	@CompanyID			, @ID				, SCST.ID				,
					SC.ScoreCardID		, SCM.ID			,
					SCM.MemberTypeID	, SCM.MemberID		, IIF(SC.ForEachMember = 1, ISNULL(SCG_T.TargetValue_Sum, 0) , 0)	,
					0					, 0					, NULL					, 0
				FROM ScoreCardSimulationTrans SCST
						INNER JOIN	#ScoreCards_Temp		SC		ON SC.ScoreCardID	= SCST.ScoreCardID 
						LEFT JOIN	ScoreCardMembers		SCM		ON SCST.ScoreCardID = SCM.ScoreCardID
						LEFT JOIN	#ScoreCardGoals_Target	SCG_T	ON SCG_T.ScoreCardID = SC.ScoreCardID
			WHERE SCST.SimulationID	= @ID

			INSERT INTO ScoreCardSimulationTransMemberGoals
				(	CompanyID			, SimulationID			, SimulationTransID			, SimulationTransMemberID	,
					ScoreCardID			, ScoreCardGoalID		, MemberID					, MeasurementMethodID		, 
					DescriptionEn		, DescriptionAr			, ActualValue				,
					ScoreValue			, TargetValue			,
					Weight				)
			SELECT	@CompanyID			, @ID					, SCSTM.SimulationTransID	, SCSTM.ID					,
					SCG.ScoreCardID		, SCG.ID				, SCSTM.MemberID			, SCG.MeasurementMethodID	,
					SCG.DescriptionEn	, SCG.DescriptionAr		, 0							, 
					0					, IIF(SC.ForEachMember = 1 , ISNULL(SCG.TargetValue, 0) , 0 )					, 
					Weight
				FROM #ScoreCardGoals SCG
						INNER JOIN	#ScoreCards_Temp				SC		ON SC.ScoreCardID		= SCG.ScoreCardID
						INNER JOIN	ScoreCardSimulationTransMembers SCSTM	ON SCSTM.ScoreCardID	= SC.ScoreCardID
			WHERE SCSTM.SimulationID = @ID

		END
		-- ###### ###### Members ##### ###### END

		-- ###### ###### Employees ##### ###### START
		BEGIN
			
			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								, 
					EmpID			, PositionID		, MemberTypeID			, MemberID									, 
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	,
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN HrOrganizations			Org		ON	Org.ID				= STM.MemberID
																	AND	STM.MemberTypeID	= 'Organization'
						INNER JOIN HrEmpTable				ET		ON	Org.ID				= ET.OrgID
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								,
					EmpID			, PositionID		, MemberTypeID			, MemberID									,
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	, 
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN HrOrgPositions			OrgP	ON	OrgP.ID				= STM.MemberID
																	AND	STM.MemberTypeID	= 'Position'
						INNER JOIN HrEmpTable				ET		ON	OrgP.ID				= ET.PositionID
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								, 
					EmpID			, PositionID		, MemberTypeID			, MemberID									,
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	, 
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN HrJobRoles				JobR	ON	JobR.ID				= STM.MemberID
																	AND	STM.MemberTypeID	= 'JobRole'
						INNER JOIN HrOrgPositions			OrgP	ON	OrgP.JobRoleID		= JobR.ID
						INNER JOIN HrEmpTable				ET		ON	OrgP.ID				= ET.PositionID
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								, 
					EmpID			, PositionID		, MemberTypeID			, MemberID									,
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	, 
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN SalesDivisionPositions	SDP		ON	SDP.SalesDivisionID	= STM.MemberID
																	AND	STM.MemberTypeID	= 'SalesDivision'
						INNER JOIN HrEmpTable				ET		ON	SDP.PositionID		= ET.PositionID
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployees
				(	CompanyID		, SimulationID		, SimulationTransID		, ScoreCardID								, 
					EmpID			, PositionID		, MemberTypeID			, MemberID									,
					DescriptionEn	, DescriptionAr		, TargetValue			, 
					ActualValue		, ScoreValue		, ScoreActionCategoryID	, 
					ActionAmount	)
			SELECT	@CompanyID		, @ID				, STM.SimulationTransID	, SC.ScoreCardID							,
					ET.ID			, ET.PositionID		, STM.MemberTypeID		, STM.MemberID								,
					ET.FullNameEn	, ET.FullNameAr		, IIF(SC.ForEachEmployee = 1 , ISNULL(SCG_T.TargetValue_Sum, 0), 0)	,
					0				, 0					, NULL					,
					0
				FROM ScoreCardSimulationTransMembers STM
						INNER JOIN #ScoreCards_Temp			SC		ON	SC.ScoreCardID		= STM.ScoreCardID
						LEFT JOIN  #ScoreCardGoals_Target	SCG_T	ON	SCG_T.ScoreCardID	= SC.ScoreCardID
						INNER JOIN HrEmpTable				ET		ON	ET.ID				= STM.MemberID
																	AND	STM.MemberTypeID	= 'Employee'
			WHERE STM.SimulationID	= @ID
			  AND ET.EmpStatusID	= 'On Duty'

			INSERT INTO ScoreCardSimulationTransEmployeeGoals
				(	CompanyID				, SimulationID		, SimulationTransID			, SimulationTransEmployeeID		,
					ScoreCardID				, ScoreCardGoalID	,
					EmpID					, PositionID		, MemberID					,
					MeasurementMethodID		, DescriptionEn		, DescriptionAr				,
					ActualValue				, ScoreValue		, TargetValue				,
					Weight					)
			SELECT	@CompanyID				, @ID				, SCSTE.SimulationTransID	, SCSTE.ID						,
					SC.ScoreCardID			, SCG.ID			,
					SCSTE.EmpID				, SCSTE.PositionID	, SCSTE.MemberID			,
					SCG.MeasurementMethodID	, SCG.DescriptionEn	, SCG.DescriptionAr			,
					0						, 0					, IIF(SC.ForEachEmployee = 1, ISNULL(SCG.TargetValue, 0), 0), 
					Weight
				FROM #ScoreCardGoals SCG
						INNER JOIN	#ScoreCards_Temp					SC		ON SC.ScoreCardID		= SCG.ScoreCardID
						INNER JOIN	ScoreCardSimulationTransEmployees	SCSTE	ON SCSTE.ScoreCardID	= SC.ScoreCardID
			WHERE SCSTE.SimulationID = @ID

			SELECT *
				INTO #ScoreCardSimulationTransBeneficiaries
				FROM ScoreCardSimulationTransBeneficiaries
			WHERE SimulationID = @ID

			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
				(	CompanyID			, SimulationID						, SimulationTransID			, SimulationTransBeneficiaryID	,
					ScoreCardID			, EmpID								, DescriptionEn				, DescriptionAr					, 
					CommissionAmount	, SimulationTransBeneficiaryStatusID,
					MemberTypeID		, MemberID							, MemberTypeID_Temp			, MemberID_Temp					,
					ActualValue			)
			SELECT	@CompanyID			, @ID								, SCSTB.SimulationTransID	, SCSTB.ID						,
					STE.ScoreCardID		, STE.EmpID							, STE.DescriptionEn			, STE.DescriptionAr				,
					0					, 'Created'							,
					SCSTB.MemberTypeID	, SCSTB.MemberID					, MemberTypeID_Temp			, MemberID_Temp					,
					0
				FROM #ScoreCardSimulationTransBeneficiaries SCSTB
					INNER JOIN ScoreCardSimulationTransEmployees STE	ON	STE.SimulationTransID	= SCSTB.SimulationTransID
																		AND	STE.ScoreCardID			= SCSTB.ScoreCardID
																		AND	STE.PositionID			= SCSTB.MemberID
			WHERE STE.SimulationID		= @ID
			  AND SCSTB.MemberTypeID	= 'Position'

			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
				(	CompanyID			, SimulationID						, SimulationTransID			, SimulationTransBeneficiaryID	,
					ScoreCardID			, EmpID								, DescriptionEn				, DescriptionAr					, 
					CommissionAmount	, SimulationTransBeneficiaryStatusID,
					MemberTypeID		, MemberID							, MemberTypeID_Temp			, MemberID_Temp					,
					ActualValue			)
			SELECT	@CompanyID			, @ID								, SCSTB.SimulationTransID	, SCSTB.ID						,
					SCSTB.ScoreCardID	, ET.ID								, ET.FullNameEn				, ET.FullNameAr					,
					0					, 'Created'							,
					SCSTB.MemberTypeID	, SCSTB.MemberID					, MemberTypeID_Temp			, MemberID_Temp					,
					0
				FROM #ScoreCardSimulationTransBeneficiaries SCSTB
					INNER JOIN HrEmpTable ET ON	ET.PositionID		= SCSTB.MemberID
											AND SCSTB.MemberTypeID	= 'Position'
			WHERE SCSTB.SimulationID	= @ID
			  AND SCSTB.MemberTypeID	= 'Position'
			  AND NOT EXISTS(SELECT 1
								FROM ScoreCardSimulationTransEmployees STE_1
									WHERE STE_1.EmpID				= ET.ID	
										AND STE_1.SimulationTransID	= SCSTB.SimulationTransID
										AND STE_1.SimulationID		= @ID)

			INSERT INTO ScoreCardSimulationTransBeneficiaryEmployees
				(	CompanyID			, SimulationID						, SimulationTransID			, SimulationTransBeneficiaryID	,
					ScoreCardID			, EmpID								, DescriptionEn				, DescriptionAr					, 
					CommissionAmount	, SimulationTransBeneficiaryStatusID,
					MemberTypeID		, MemberID							, MemberTypeID_Temp			, MemberID_Temp					,
					ActualValue			)
			SELECT	@CompanyID			, @ID								, SCSTB.SimulationTransID	, SCSTB.ID						,
					STE.ScoreCardID		, STE.EmpID							, STE.DescriptionEn			, STE.DescriptionAr				,
					0					, 'Created'							,
					SCSTB.MemberTypeID	, SCSTB.MemberID					, MemberTypeID_Temp			, MemberID_Temp					,
					0
				FROM ScoreCardSimulationTransEmployees STE
					INNER JOIN #ScoreCardSimulationTransBeneficiaries SCSTB	ON	STE.SimulationTransID	= SCSTB.SimulationTransID
																			AND	STE.ScoreCardID			= SCSTB.ScoreCardID
																			AND	STE.EmpID				= SCSTB.MemberID
																			AND	STE.MemberTypeID		= SCSTB.MemberTypeID
			WHERE STE.SimulationID		= @ID
			  AND SCSTB.MemberTypeID	= 'Employee'

		END
		-- ###### ###### Employees ##### ###### END

		DROP TABLE #ScoreCards_Temp
		
		DROP TABLE #ScoreCardGoals

		DROP TABLE #ScoreCardGoals_Target

		----- ( STEP 7 ) UPDATE SCORE CARD SIMULATIONS
		UPDATE ScoreCardSimulations
			SET SimulationStatusID = 'Fetched'
		WHERE ID	=	@ID

	END

END


-- SQL_STORED_PROCEDURE ScoreCardSimulations_FinalApprove
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE  PROCEDURE [dbo].[ScoreCardSimulations_FinalApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SimulationStatusID						VARCHAR(50)			DECLARE @SimulationDate				DATE
	DECLARE @MainCurrencyID							VARCHAR(4)

	DECLARE @SimulationTransID						INT					DECLARE @ScoreCardID				INT

	DECLARE @ForEachEmployee						BIT					DECLARE @ForEachMember				BIT

	DECLARE @ScoreActionCategoryID					INT
	DECLARE @ScoreActionTypeID						VARCHAR(50)			DECLARE @LedgerAccountID			INT
	DECLARE @AllowanceTypeID						INT					DECLARE @DeductionTypeID			INT
	DECLARE @DescriptionEn							VARCHAR(250)		DECLARE @DescriptionAr				NVARCHAR(250)

	DECLARE @BeneficiaryEmployeeID					INT					DECLARE @CommissionAmount			DECIMAL(18,6)
	DECLARE @EmpID									INT					DECLARE @VoucherID					VARCHAR(50)
	DECLARE @PaymentOrderID							INT					DECLARE @EmpCode					VARCHAR(50)
	DECLARE @EmpFullNameEn							VARCHAR(250)		DECLARE @EmpFullNameAr				NVARCHAR(250)
	DECLARE @EmpCompanyID							INT

	DECLARE @DescriptionEn_Trans					VARCHAR(250)		DECLARE @DescriptionAr_Trans		NVARCHAR(250)

	DECLARE @DescriptionEn_Emp						VARCHAR(250)		DECLARE @DescriptionAr_Emp			NVARCHAR(250)

	DECLARE @ExpenseTypeID							INT					DECLARE @EmpTransID_Out				INT

	DECLARE @ReferenceTableName						VARCHAR(50)			DECLARE @ReferenceTableRecordID		INT
	DECLARE @ReferenceTableName_T					VARCHAR(50)			DECLARE @ReferenceTableRecordID_T	INT
	DECLARE @CreatedDate							DATE

	DECLARE @Note									NVARCHAR(250)
	DECLARE @TransCount								INT					DECLARE @ErrorMessage				VARCHAR(200)

	SELECT	@SimulationStatusID	= SimulationStatusID	,
			@SimulationDate		= SimulationDate
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Requested'
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		SET @CreatedDate	= GETDATE()

		DECLARE SimulationTrans CURSOR FOR
			SELECT ID , ScoreCardID
				FROM ScoreCardSimulationTrans
					WHERE SimulationID = @ID
		OPEN SimulationTrans
		FETCH NEXT FROM SimulationTrans INTO @SimulationTransID , @ScoreCardID

		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ReferenceTableName		= 'ScoreCardSimulationTrans'
			SET @ReferenceTableRecordID	= @SimulationTransID

			SET @TransCount = 0

			SELECT @TransCount = COUNT(STBE.ID)
				FROM ScoreCardSimulationTransBeneficiaryEmployees STBE
						INNER JOIN ScoreActionCategories SAC ON SAC.ID = STBE.ScoreActionCategoryID
			WHERE SimulationTransID		= @SimulationTransID
			  AND SAC.ScoreActionTypeID	= 'Allowance'

			IF ISNULL(@TransCount, 0) > 0
			BEGIN

				DECLARE SimulationTransBeneficiaryEmployee CURSOR FOR
					SELECT	STBE.ID					, ISNULL(STBE.CommissionAmount, 0)	, STBE.EmpID		, STBE.ScoreActionCategoryID	,
							SAC.ScoreActionTypeID	, SAC.AllowanceTypeID				, SAC.DescriptionEn , SAC.DescriptionAr				,
							ET.FullNameEn			, ET.FullNameAr
						FROM ScoreCardSimulationTransBeneficiaryEmployees STBE
								INNER JOIN ScoreActionCategories	SAC ON SAC.ID	= STBE.ScoreActionCategoryID
								INNER JOIN HrEmpTable				ET	ON ET.ID	= STBE.EmpID
							WHERE SimulationTransID				= @SimulationTransID
							  AND ISNULL(CommissionAmount, 0)	> 0
							  AND SAC.ScoreActionTypeID			= 'Allowance'

				OPEN SimulationTransBeneficiaryEmployee
				FETCH NEXT FROM SimulationTransBeneficiaryEmployee INTO	@BeneficiaryEmployeeID	, @CommissionAmount , @EmpID		, @ScoreActionCategoryID,
																		@ScoreActionTypeID		, @AllowanceTypeID	, @DescriptionEn, @DescriptionAr		,
																		@DescriptionEn_Emp		, @DescriptionAr_Emp

				WHILE @@FETCH_STATUS = 0
				BEGIN
					
					SET @EmpTransID_Out				= NULL
					SET @ReferenceTableName_T		= 'ScoreCardSimulationTransBeneficiaryEmployees'
					SET @ReferenceTableRecordID_T	= @BeneficiaryEmployeeID

					IF @AllowanceTypeID IS NULL
					BEGIN

						SET @ErrorMessage = 'Allowance type is not defined please specify it'

						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع البدل غير محدد يرجى تحديده'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID_Out		OUTPUT		, '****'						, 
																@EmpID							, @SimulationDate				,
																@DescriptionEn_Emp				, @DescriptionAr_Emp			, 
																@AllowanceTypeID				, NULL							, 
																'Manual'						, @CommissionAmount				, 
																@SimulationDate					, 1								,
																0								,
																@CommissionAmount				, 0								, 
																@CommissionAmount				,
																NULL							, NULL							,
																NULL							, @VoucherID					,
																NULL							, NULL							, 
																NULL							, NULL							, 
																NULL							, NULL							,
																NULL							, NULL							, 
																@MainCurrencyID					,
																@ReferenceTableName_T			, @ReferenceTableRecordID_T		,
																''								,
																@CompanyID						, @UserID						, 
																@LanguageID						, @ErrorMessage			OUTPUT

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET EmpTransID							= @EmpTransID_Out	,
							SimulationTransBeneficiaryStatusID	= 'Paid'
					WHERE ID = @BeneficiaryEmployeeID

					FETCH NEXT FROM SimulationTransBeneficiaryEmployee INTO	@BeneficiaryEmployeeID	, @CommissionAmount , @EmpID		, @ScoreActionCategoryID,
																			@ScoreActionTypeID		, @AllowanceTypeID	, @DescriptionEn, @DescriptionAr		,
																			@DescriptionEn_Emp		, @DescriptionAr_Emp

				END

				CLOSE SimulationTransBeneficiaryEmployee
				DEALLOCATE SimulationTransBeneficiaryEmployee

				UPDATE ScoreCardSimulations
					SET SimulationStatusID = 'Paid'		,
						PostedUser			= @UserID	,
						PostedDate			= GETDATE()
				WHERE ID = @ID

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(STBE.ID)
				FROM ScoreCardSimulationTransBeneficiaryEmployees STBE
						INNER JOIN ScoreActionCategories SAC ON SAC.ID = STBE.ScoreActionCategoryID
			WHERE SimulationTransID		= @SimulationTransID
			  AND SAC.ScoreActionTypeID	= 'Payment'

			IF ISNULL(@TransCount, 0) > 0
			BEGIN
			
				SET @CommissionAmount	= 0
				SET @PaymentOrderID		= NULL
				SET @CreatedDate		= GETDATE()

				SELECT @CommissionAmount = ISNULL(SUM(CommissionAmount),0)
					FROM ScoreCardSimulationTransBeneficiaryEmployees STBE
							INNER JOIN ScoreActionCategories SAC ON SAC.ID = STBE.ScoreActionCategoryID
				WHERE SimulationTransID				= @SimulationTransID
				  AND ISNULL(CommissionAmount, 0)	> 0
				  AND SAC.ScoreActionTypeID			= 'Payment'

				SET @CommissionAmount = ISNULL(@CommissionAmount, 0)

				IF @CommissionAmount > 0
				BEGIN

					EXECUTE CashPaymentOrders_CreateAutomatic	@PaymentOrderID	OUTPUT		, NULL						, 
																@CreatedDate				,
																@DescriptionEn				, @DescriptionAr			,
																NULL						, NULL						,
																NULL						, NULL						,
																NULL						, NULL						,
																NULL						, NULL						,
																@MainCurrencyID				, @MainCurrencyID			,
																0							, 1							,
																@CommissionAmount			, @CommissionAmount			,
																NULL						, 0							,
																0							, 0							,
																NULL						, NULL						,
																NULL						,
																NULL						, NULL						,
																NULL						, NULL						,
																NULL						, NULL						,
																NULL						, NULL						,
																NULL						,
																@ReferenceTableName			, @ReferenceTableRecordID	,
																@Note						, 
																@CompanyID					, @UserID					, 
																@LanguageID					, @ErrorMessage		OUTPUT

				END
				
				DECLARE SimulationTransBeneficiaryEmployee CURSOR FOR
					SELECT	STBE.ID					, ISNULL(STBE.CommissionAmount, 0)	, STBE.EmpID			, STBE.ScoreActionCategoryID	,
							SAC.ScoreActionTypeID	, SAC.AllowanceTypeID				, SAC.DescriptionEn		, SAC.DescriptionAr				,
							ET.FullNameEn			, ET.FullNameAr						, ET.Code				, ET.EmpCompanyID				,
							SAC.ExpenseTypeID		, CET.LedgerAccountID
						FROM ScoreCardSimulationTransBeneficiaryEmployees STBE
								INNER JOIN ScoreActionCategories	SAC ON SAC.ID	= STBE.ScoreActionCategoryID
								INNER JOIN HrEmpTable				ET	ON ET.ID	= STBE.EmpID
								LEFT JOIN CashExpenseTypes			CET	ON CET.ID	= SAC.ExpenseTypeID
							WHERE SimulationTransID				= @SimulationTransID
							  AND ISNULL(CommissionAmount, 0)	> 0
							  AND SAC.ScoreActionTypeID	= 'Payment'

				OPEN SimulationTransBeneficiaryEmployee
				FETCH NEXT FROM SimulationTransBeneficiaryEmployee INTO	@BeneficiaryEmployeeID	, @CommissionAmount	, @EmpID			, @ScoreActionCategoryID,
																		@ScoreActionTypeID		, @AllowanceTypeID	, @DescriptionEn	, @DescriptionAr		,
																		@DescriptionEn_Emp		, @DescriptionAr_Emp, @EmpCode			, @EmpCompanyID			,
																		@ExpenseTypeID			, @LedgerAccountID

				WHILE @@FETCH_STATUS = 0
				BEGIN

					SET @ReferenceTableName_T		= 'ScoreCardSimulationTransBeneficiaryEmployees'
					SET @ReferenceTableRecordID_T	= @BeneficiaryEmployeeID

					IF @ExpenseTypeID IS NULL
					BEGIN

						SET @ErrorMessage = 'Expense type is not defined please specify it'

						IF @LanguageID = 2
							SET @ErrorMessage = 'لم يتم تحديد نوع المصروفات ، يرجى تحديده'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					
					IF @LedgerAccountID IS NULL
					BEGIN

						SET @ErrorMessage = 'Ledger account is not defined please specify it'

						IF @LanguageID = 2
							SET @ErrorMessage = 'لم يتم تحديد حساب دفتر الأستاذ ، يرجى تحديده'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SET @DescriptionEn_Trans	= 'Payment Order for Commission Allowance : '	+ @EmpCode +
														' To Employee : ' + @EmpFullNameEn + ' -- ' + ISNULL(@DescriptionEn , ' ')

					SET @DescriptionAr_Trans	= ' امر دفع بدل عمولة : '	+ @EmpCode +
														' للموظف : ' + @EmpFullNameAr + ' -- ' + ISNULL(@DescriptionAr , ' ')

					EXECUTE CashPaymentOrderTrans_CreateAutomatic	@PaymentOrderID				, @EmpCompanyID							,
																	@DescriptionEn_Trans		, @DescriptionAr_Trans					,
																	'Employee'					, @EmpID								,
																	@EmpCode					, NULL									,
																	NULL						, @LedgerAccountID						,
																	@ExpenseTypeID				, @EmpFullNameEn						, 
																	NULL						, NULL									, 
																	@MainCurrencyID				, @MainCurrencyID						,
																	1							, 1										,
																	@CommissionAmount			, @CommissionAmount						,
																	@CommissionAmount			, 0										, 
																	0							, 
																	@CommissionAmount			, @CommissionAmount						,
																	NULL						, 0										,
																	0							,
																	0							, 0										,
																	@CommissionAmount			, @CommissionAmount						,
																	NULL						, NULL									,
																	NULL						,
																	NULL						, NULL									,
																	NULL						, 
																	NULL						, NULL									, 
																	NULL						, 
																	NULL						, NULL									,
																	NULL						, NULL									,
																	NULL						, NULL									,
																	NULL						, NULL									,
																	NULL						,
																	@ReferenceTableName_T		, @ReferenceTableRecordID_T				,
																	''							, 
																	@CompanyID					, @UserID								,
																	@LanguageID					, @ErrorMessage			OUTPUT

					UPDATE ScoreCardSimulationTransBeneficiaryEmployees
						SET PaymentOrderID						= @PaymentOrderID	,
							SimulationTransBeneficiaryStatusID	= 'Approved'
					WHERE ID = @BeneficiaryEmployeeID

					FETCH NEXT FROM SimulationTransBeneficiaryEmployee INTO	@BeneficiaryEmployeeID	, @CommissionAmount	, @EmpID			, @ScoreActionCategoryID,
																			@ScoreActionTypeID		, @AllowanceTypeID	, @DescriptionEn	, @DescriptionAr		,
																			@DescriptionEn_Emp		, @DescriptionAr_Emp, @EmpCode			, @EmpCompanyID			,
																			@ExpenseTypeID			, @LedgerAccountID

				END

				CLOSE SimulationTransBeneficiaryEmployee
				DEALLOCATE SimulationTransBeneficiaryEmployee

				UPDATE ScoreCardSimulations
					SET SimulationStatusID = 'Approved'	,
						PostedUser			= @UserID	,
						PostedDate			= GETDATE()
				WHERE ID = @ID

			END

			UPDATE ScoreCards
				SET LastSimulatedDate = @SimulationDate
			WHERE ID = @ScoreCardID

			UPDATE ScoreCardGoals
				SET LastSimulatedDate = @SimulationDate
			WHERE ScoreCardID = @ScoreCardID
			  AND ID IN ( SELECT ScoreCardGoalID FROM ScoreCardSimulationTransGoals WHERE SimulationTransID = @SimulationTransID )

			FETCH NEXT FROM SimulationTrans INTO @SimulationTransID , @ScoreCardID

		END

		CLOSE SimulationTrans
		DEALLOCATE SimulationTrans

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ScoreCardSimulationTransBeneficiaryEmployees
		WHERE SimulationTransID						IN ( SELECT ID FROM ScoreCardSimulationTrans WHERE SimulationID = @ID )
		  AND SimulationTransBeneficiaryStatusID	= 'Approved'

		IF ISNULL(@TransCount , 0 ) > 0
		BEGIN

			UPDATE ScoreCardSimulations
				SET SimulationStatusID = 'Approved'
			WHERE ID = @ID

		END

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Simulation status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة المحاكاة لا بد ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE ScoreCardSimulations_FirstApprove
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_FirstApprove]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SimulationStatusID		VARCHAR(50)

	DECLARE @SimulationDate			DATETIME
	DECLARE @TransCount				INT						DECLARE @ErrorMessage			VARCHAR(200)

	SELECT	@SimulationStatusID	= SimulationStatusID	,
			@SimulationDate		= SimulationDate
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Calculated'
	BEGIN

		IF CONVERT(DATE,@SimulationDate) <> CONVERT(DATE,GETDATE())
		BEGIN

			SET @ErrorMessage = 'Simulation date does not equal today date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ المحاكاة لا يساوي تاريخ اليوم'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE ScoreCardSimulations
			SET SimulationStatusID = 'Requested'
		WHERE ID = @ID

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Simulation status should be Calculated'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة المحاكاة لا بد ان تكون محسوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ScoreCardSimulations_Validate
-- =============================================
-- Author:		<AbuAlhijaa,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScoreCardSimulations_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT

AS
BEGIN

	DECLARE @SimulationStatusID		VARCHAR(50)

	DECLARE @SimulationDate			DATETIME
	DECLARE @MainCurrencyID			VARCHAR(4)

	DECLARE @SimulationTransID		INT						DECLARE @ScoreCardID			INT

	DECLARE @TransCount				INT						DECLARE @ErrorMessage			VARCHAR(200)

	SELECT	@SimulationStatusID	= SimulationStatusID	,
			@SimulationDate		= SimulationDate
		FROM ScoreCardSimulations
	WHERE ID = @ID

	IF @SimulationStatusID = 'Requested'
	BEGIN
	
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		IF CONVERT(DATE,@SimulationDate) <> CONVERT(DATE,GETDATE())
		BEGIN

			SET @ErrorMessage = 'Simulation date does not equal today date'

			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ المحاكاة لا يساوي تاريخ اليوم'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		DECLARE SimulationTrans CURSOR FOR
			SELECT ID , ScoreCardID
				FROM ScoreCardSimulationTrans
					WHERE SimulationID = @ID

		OPEN SimulationTrans
		FETCH NEXT FROM SimulationTrans INTO @SimulationTransID , @ScoreCardID

		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM ScoreCardSimulationTransBeneficiaryEmployees
			WHERE SimulationTransID		= @SimulationTransID
			  AND CommissionAmount		> 0
			  AND ScoreActionCategoryID IS NULL

			IF ISNULL(@TransCount,0) > 0
			BEGIN

				SET @ErrorMessage = 'There are beneficiary employee does not have scored action category , please check it'

				IF @LanguageID = 2
					SET @ErrorMessage = 'يوجد موظف مستفيد ليس لديه فئة عمل سجل ، يرجى التحقق منها'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(STBE.ID)
				FROM ScoreCardSimulationTransBeneficiaryEmployees	STBE
				INNER JOIN HrEmpTable								ET		ON ET.ID = STBE.EmpID
			WHERE SimulationTransID	= @SimulationTransID
			  AND CommissionAmount	> 0
			  AND ET.CurrencyID		<> @MainCurrencyID

			IF ISNULL(@TransCount,0) > 0
			BEGIN
			
				SET @ErrorMessage = 'There are a beneficiary employees whose currency is different from the main currency'

				IF @LanguageID = 2
					SET @ErrorMessage = 'هناك موظفون مستفيدون عملتهم مختلفة عن العملة الرئيسية'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			FETCH NEXT FROM SimulationTrans INTO @SimulationTransID , @ScoreCardID

		END

		CLOSE SimulationTrans
		DEALLOCATE SimulationTrans

	END

	ELSE
	BEGIN

		SET @ErrorMessage = 'Simulation status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة المحاكاة لا بد ان تكون مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE ScorePointTransactions_Create










-- =============================================
-- Author:		<Mohammad,,Name>
-- Create date: <2015-09-1,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScorePointTransactions_Create] 
@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
	
AS
BEGIN
	DECLARE @PointAmount						INT
	DECLARE	@PointQty							INT					DECLARE @TotalPointAmount					INT

	SELECT	@PointAmount	= PointAmount			,
			@PointQty		= PointQty
		FROM ScorePointTransactions 
	WHERE ID = @ID 
		
	
	Update ScorePointTransactions
		SET TotalPointAmount	 = @PointAmount * @PointQty
	WHERE ID = @ID
END












-- SQL_STORED_PROCEDURE ScorePointTransactionsRpt_Create


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[ScorePointTransactionsRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @FromDate							DATE				DECLARE @ToDate								DATE
	DECLARE	@AllowanceID						INT					DECLARE @DeductionID						INT			
				
	DECLARE	@Companies							VARCHAR(250)
	DECLARE	@CompaniesEn						VARCHAR(500)		DECLARE	@CompaniesAr						VARCHAR(500)
	
	DECLARE @Employees							VARCHAR(MAX)		DECLARE @PointAmount						INT
	DECLARE @EmployeesDescriptionEn				VARCHAR(MAX)		DECLARE @EmployeesDescriptionAr				VARCHAR(MAX)
	
	DECLARE	@PointQty							INT					DECLARE @TotalPointAmount					INT				
	
	DECLARE @CompaniesDescriptionEn				VARCHAR(250)		DECLARE @CompaniesDescriptionAr				VARCHAR(250)
	DECLARE	@DescriptionEn						VARCHAR(250)		DECLARE	@DescriptionAr						VARCHAR(250)
	DECLARE	@TypeID								VARCHAR(50)

	SELECT	@Employees	=	Employees					,
			@FromDate	=	CONVERT(DATE , FromDate	)	, 
			@ToDate		=	CONVERT(DATE , ToDate )	
		FROM ScorePointTransactionsRpt  
	WHERE ID = @ID
	
	-- Delete Temp Table
	DELETE FROM ScorePointTransactionsTemp
		WHERE RptID = @ID

	--### @Employees
	SELECT @ID AS ID , ID AS EmpID , FullNameEn AS DescriptionEn , FullNameAr AS DescriptionAr INTO #ScorePointTransactionsEmployees
		FROM HrEmpTable
	WHERE @Employees LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Employees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Employees LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Employees LIKE			CONVERT(VARCHAR(10) , ID)

	IF ISNULL(@Employees , '') = ''
	BEGIN
		SET @Employees				= NULL
		SET @EmployeesDescriptionEn = 'All'
		SET @EmployeesDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @EmployeesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #ScorePointTransactionsEmployees
											ORDER BY DescriptionEn
											FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @EmployeesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #ScorePointTransactionsEmployees
											ORDER BY DescriptionEn
											FOR XML PATH(''))
	END

	--### @Companies
	IF @Companies = ''
		SET @Companies = CONVERT(VARCHAR(10) , @CompanyID )

	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #ScorePointTransactions
		FROM Sys_CompanyInfo
	WHERE @Companies LIKE			CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID) + ',%' 
	   OR @Companies LIKE '%, ' +	CONVERT(VARCHAR(10) , ID)
	   OR @Companies LIKE			CONVERT(VARCHAR(10) , ID)

	SELECT	@CompaniesEn = COALESCE(@CompaniesEn + ' , ', '') + DescriptionEn	,
			@CompaniesAr = COALESCE(@CompaniesAr + ' , ', '') + DescriptionAr
		FROM #ScorePointTransactions

		--EmployeesDescriptionEn		= @EmployeesDescriptionEn		,
		--	EmployeesDescriptionAr		= @EmployeesDescriptionAr
	INSERT INTO ScorePointTransactionsTemp
		(	CompanyID			, RptID						, 
			TransDate			, DescriptionEn				, DescriptionAr				, 
			EmpID				, EmpDescriptionEn			, EmpDescriptionAr			, 
			AllowanceID			, AllowanceDescriptionEn	, AllowanceDescriptionAr	,
			DeductionID			, DeductionDescriptionEn	, DeductionDescriptionAr	, 
			PointQty			, PointAmount				, TotalPointAmount			,
			ScorePointType	
						
		)
	SELECT  SPT.CompanyID			, @ID						,
			SPT.TransDate			, SPT.DescriptionEn			, SPT.DescriptionAr			,
			SPT.EmpID				, EmT.FullNameEn			, EmT.FullNameAr			,
			SPT.AllowanceID			, SPAT.DescriptionEn		, SPAT.DescriptionAr		,
			SPT.DeductionID			, SPDT.DescriptionEn		, SPDT.DescriptionAr		,
			SPT.PointQty			, SPT.PointAmount			, SPT.TotalPointAmount		,
			IIF(SPT.AllowanceID IS NOT NULL , 'Allowance' , (IIF(SPT.DeductionID IS NOT NULL, 'Deduction' , '-') ))
		FROM  ScorePointTransactions AS SPT 
				LEFT JOIN		HrEmpTable					AS EmT  ON SPT.EmpID	= EmT.ID
				LEFT OUTER JOIN ScorePointAllowanceTypes	AS SPAT ON SPAT.ID		= SPT.AllowanceID
				LEFT OUTER JOIN	ScorePointDeductionTypes	AS SPDT ON SPDT.ID		= SPT.DeductionID

			WHERE CONVERT(DATE ,SPT.TransDate)	>= ISNULL(@FromDate,SPT.TransDate)
			  AND CONVERT(DATE ,SPT.TransDate)	<= ISNULL(@ToDate,SPT.TransDate)
			  AND ( @Employees IS NULL
					OR SPT.EmpID	IN (SELECT #ScorePointTransactionsEmployees.EmpID	
											FROM #ScorePointTransactionsEmployees		WHERE ID = @ID))

	--UPDATE ScorePointTransactionsTemp
	--	SET ScorePointTypeDescriptionEn	= IIF(ScorePointTypeID = 'Allowance' , AllowanceDescriptionEn , 
	--										(IIF(ScorePointTypeID = 'Deduction' , DeductionDescriptionEn , '-' )))	,
	--		ScorePointTypeDescriptionAr	= IIF(ScorePointTypeID = 'Allowance' , AllowanceDescriptionAr , 
	--										(IIF(ScorePointTypeID = 'Deduction' , DeductionDescriptionAr , '-' )))	,
	--		ScorePointTypeQty			= IIF(ScorePointTypeID = 'Allowance' , PointQty , 
	--										(IIF(ScorePointTypeID = 'Deduction' , PointQty * -1, 0 ))),
	--		ScorePointTypeAmount		= IIF(ScorePointTypeID = 'Allowance' , PointAmount , 
	--										(IIF(ScorePointTypeID = 'Deduction' , PointAmount * -1 , 0 ))),
	--		ScorePointTypeTotalAmount	= IIF(ScorePointTypeID = 'Allowance' , TotalPointAmount , 
	--										(IIF(ScorePointTypeID = 'Deduction' , TotalPointAmount * -1, 0 )))
	--WHERE RptID = @ID

	UPDATE ScorePointTransactionsTemp
		SET ScorePointTypeDescriptionEn			= 'Allowance'				,
			ScorePointTypeDescriptionAr			= 'بدل'						, 
			ScorePointTypeSourceDescriptionEn	= AllowanceDescriptionEn	,
			ScorePointTypeSourceDescriptionAr	= AllowanceDescriptionAr	, 
			ScorePointTypeQty					= PointQty					, 
			ScorePointTypeAmount				= PointAmount				, 
			ScorePointTypeTotalAmount			= TotalPointAmount
	WHERE RptID = @ID
	  AND ScorePointType = 'Allowance'

	
	UPDATE ScorePointTransactionsTemp
		SET ScorePointTypeDescriptionEn			= 'Deduction'				,
			ScorePointTypeDescriptionAr			= 'اقتطاع'					,		
			ScorePointTypeSourceDescriptionEn	= DeductionDescriptionEn	,
			ScorePointTypeSourceDescriptionAr	= DeductionDescriptionAr	, 
			ScorePointTypeQty					= PointQty * -1				,
			ScorePointTypeAmount				= PointAmount * -1			,
			ScorePointTypeTotalAmount			= TotalPointAmount * -1
	WHERE RptID = @ID
	  AND ScorePointType = 'Deduction'

--	SELECT * FROM ScorePointTransactionsTemp

END


