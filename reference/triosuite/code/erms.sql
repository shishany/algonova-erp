-- SQL_STORED_PROCEDURE ErmsInstitutionCard_Create
-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[ErmsInstitutionCard_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @Code						VARCHAR(250)			DECLARE	@InstitutionCardSeqID			INT
	DECLARE @ParticipantStatuesID		VARCHAR(50)				DECLARE @TransactionDate				DATE
	DECLARE @NationalityID				VARCHAR(25)				DECLARE @NationalID						VARCHAR(25)
	DECLARE @ProfessionalSector			INT						DECLARE	@WorkShopID						INT
	DECLARE @SecurityNumberID			INT						
	
	DECLARE @TransCount					INT						DECLARE @ErrorMessage					VARCHAR(250)
	DECLARE	@EmployerFormsTemplateID    INT	
	SELECT	@Code					= Code				, 
			@TransactionDate		= TransactionDate   ,
			@EmployerFormsTemplateID=EmployerFormTemplateID
		FROM ErmsInstitutionCard
	WHERE ID = @ID

	IF @Code = '****'
	BEGIN

		SELECT @InstitutionCardSeqID	= InstitutionEmployerCardSeqID
			FROM ErmsParameters
		WHERE ID = 1

		IF @InstitutionCardSeqID IS NULL
		BEGIN

			SET @ErrorMessage = 'Institution card seq id is not defined in erms parameter'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Institution card seq id is not defined in erms parameter'
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		EXECUTE SysSequences_GenerateSequence	@InstitutionCardSeqID					, 
												@CompanyID			, @TransactionDate		, 
												@Code		OUTPUT	, @ErrorMessage OUTPUT	, 1 
			
		IF @ErrorMessage <> 'OK'
		BEGIN

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		UPDATE ErmsInstitutionCard
			SET Code = @Code
		WHERE ID = @ID

	END 

	UPDATE ErmsInstitutionCardJobOpportunities
		SET NumberOfParticipants			= ISNULL(NumberOfParticipants			, 0)		,
			NumberOfContractedParticipants	= ISNULL(NumberOfContractedParticipants	, 0)		,
			RemainingParticipants			= ISNULL(NumberOfParticipants			, 0) 
												- ISNULL(NumberOfContractedParticipants , 0)	,
			SalaryRangeStart				= ISNULL(SalaryRangeStart				, 0)		,
			SalaryRangeEnd					= ISNULL(SalaryRangeEnd					, 0)		,
			WorkingHours					= ISNULL(WorkingHours					, 0)		,
			SocialSecurity					= ISNULL(SocialSecurity					, 0)		,
			Insurance						= ISNULL(Insurance						, 0)		,
			TrainingDuration				= ISNULL(TrainingDuration				, 0)		,
			TotalTraineerRecruitment		= ISNULL(TotalTraineerRecruitment		, 0)
	WHERE InstitutionID = @ID

	INSERT INTO ErmsInstitutionCardEmployerForm
        (	CompanyID		, InstitutionID	, InstitutionCheckListID	,
			DescriptionEn	, DescriptionAr	, 
			Yes				, No			, Note	
			,TemplateID)
	SELECT	@CompanyID		, @ID			, ID						,
			DescriptionEn	, DescriptionAr	, 
			0				, 0				, NULL ,TemplateID
		FROM ErmsInstitutionCardCheckList
	WHERE ID NOT IN (SELECT InstitutionCheckListID
						FROM ErmsInstitutionCardEmployerForm
							WHERE InstitutionID = @ID  AND TemplateID = @EmployerFormsTemplateID)

END



-- SQL_STORED_PROCEDURE ErmsInterviews_Create


-- =============================================
-- Author:		<,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================

CREATE PROCEDURE [dbo].[ErmsInterviews_Create]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @InterviewStatusID			VARCHAR(50)				DECLARE @InterviewDate      			DATE
	
	DECLARE @ProjectID					INT						DECLARE @ProjectStatusID			VARCHAR(50)
	
	DECLARE @ParticipantID				INT						DECLARE @ParticipantStatusID		VARCHAR(50)

	DECLARE @InterviewTemplateID		INT

	DECLARE @TransCount					INT						DECLARE @ErrorMessage				VARCHAR(250)

	SELECT	@InterviewDate			= InterviewDate			, @InterviewStatusID		= InterviewStatusID		, 
			@ProjectID				= ProjectID				, @ParticipantID			= ParticipantID			,
			@InterviewTemplateID	= InterviewTemplateID
		FROM ErmsInterviews
	WHERE ID = @ID

	IF @InterviewStatusID = 'Created'
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ErmsParticipantProjectEnrolled
		WHERE ParticipantID			= @ParticipantID
		  AND ProjectID				<> @ProjectID

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'this Participant not related in this project'

			IF @LanguageID = 2
				SET @ErrorMessage = 'this Participant not related in this project'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SELECT @ParticipantStatusID = ParticipantStatusID
			FROM ErmsParticipants
		WHERE ID = @ParticipantID

		IF @ParticipantStatusID NOT IN ('Enrolled', 'Scheduled')
		BEGIN
			
			SET @ErrorMessage = 'Participant status should be Enrolled or Scheduled'

			IF @LanguageID = 2
				SET @ErrorMessage = 'Participant status should be Enrolled or Scheduled'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ErmsInterviews
		WHERE ID					<> @ID
		  AND ParticipantID			= @ParticipantID
		  AND InterviewStatusID		NOT IN('Rejected' , 'Approved')

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'There is this Participant in another interview' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد هذا المشارك في مقابلة آخر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM ErmsInterviews
		WHERE ID					<> @ID
		  AND ParticipantID			= @ParticipantID
		  AND ProjectID				= @ProjectID
		  AND InterviewStatusID		= 'Approved'

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			SET @ErrorMessage = 'This participant already has a previous interview for the same project.' 

			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا المشارك بالفعل موجود له مقابلة سابقة لنفس المشروع' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		INSERT INTO ErmsInterviewCheckList
			(	CompanyID		, InterviewID	, TemplateID	, TemplateCheckListID	,
				DescriptionEn	, DescriptionAr	, Yes			, No					)
		SELECT	@CompanyID		, @ID			, TemplateID	, ID					,
				DescriptionEn	, DescriptionAr	, 0				, 0
			FROM ErmsInterviewTemplateCheckList
		WHERE TemplateID	= @InterviewTemplateID
		  AND ID			NOT IN (SELECT TemplateCheckListID 
										FROM ErmsInterviewCheckList
											WHERE InterviewID = @ID)

	END

END


