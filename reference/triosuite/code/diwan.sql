-- SQL_STORED_PROCEDURE DiwanGenericAccounts_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanGenericAccounts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code						VARCHAR(50)				DECLARE @GenericAccountSeqID		INT
	DECLARE @CreatedDate				DATE

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT @Code = Code
		FROM DiwanGenericAccounts
	WHERE ID = @ID

	IF @Code = '****'
	BEGIN
		
		SET @CreatedDate = GETDATE()

		SELECT @GenericAccountSeqID = GenericAccountSeqID
			FROM DiwanParameter
		WHERE ID = 1

		IF 	@GenericAccountSeqID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Generic Account Sequence Not Defined In Divan Parameter '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'Generic Account Sequence Not Defined In Divan Parameter '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
			
		EXECUTE SysSequences_GenerateSequence	@GenericAccountSeqID	,
												@CompanyID				, @CreatedDate			, 
												@Code			OUTPUT	, @ErrorMessage OUTPUT	, 1 
		IF @ErrorMessage <> 'OK' 
		BEGIN
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
			
		UPDATE DiwanGenericAccounts	
			SET Code = @Code
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE DiwanIncoming_Clear

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIncoming_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IncomingID					INT						DECLARE @IncomingDate			DATE
	DECLARE @IncomingStatusID			VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT

	DECLARE @TransID					INT						DECLARE @IncomingNumber			VARCHAR(50)			    
	DECLARE @IncomingSeqID				INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IncomingID				= ID				, @IncomingDate		= IncomingDate	, 
			@IncomingStatusID		= IncomingStatusID	, @EntityTypeID		= EntityTypeID	, 
			@EntityCode				= EntityCode		, @EntityID			= EntityID
		FROM DiwanIncoming
	WHERE ID = @ID
	
	IF @IncomingStatusID = 'Confirmed'
	BEGIN
		
		SELECT @IncomingSeqID = IncomingSeqID
			FROM DiwanEntityTypes
		WHERE ID = @EntityTypeID

		DECLARE DiwanIncomingTrans CURSOR FOR  
			SELECT ID , IncomingNumber
				FROM DiwanIncomingTrans
					WHERE IncomingID = @IncomingID
				
		OPEN DiwanIncomingTrans   
		FETCH NEXT FROM DiwanIncomingTrans INTO @TransID , @IncomingNumber
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			EXECUTE SysSequenceMissing_Create	@IncomingSeqID			, @IncomingNumber	OUTPUT	,
												'Received'				,
												'DiwanIncomingTrans'	, @TransID					,
												@CompanyID				, @IncomingDate				, 
												@ErrorMessage	 OUTPUT
			
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE DiwanIncomingTrans
				SET IncomingNumber = '****'
			WHERE ID = @TransID

			FETCH NEXT FROM DiwanIncomingTrans INTO @TransID , @IncomingNumber
			
		END
		CLOSE DiwanIncomingTrans   
		DEALLOCATE DiwanIncomingTrans

		UPDATE DiwanIncoming
			SET IncomingStatusID = 'Created'
		WHERE @IncomingID = @IncomingID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage ='Status Must Be Confirmed'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage ='لابد ان تكون الحالة مؤكدة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIncoming_Confirm

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIncoming_Confirm] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IncomingID					INT						DECLARE @IncomingDate			DATE
	DECLARE @IncomingStatusID			VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT

	DECLARE @TransID					INT						DECLARE @IncomingNumber			VARCHAR(50)			    
	DECLARE @IncomingSeqID				INT

	DECLARE @TransCount					INT						DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@IncomingID				= ID				, @IncomingDate		= IncomingDate	, 
			@IncomingStatusID		= IncomingStatusID	, @EntityTypeID		= EntityTypeID	, 
			@EntityCode				= EntityCode		, @EntityID			= EntityID
		FROM DiwanIncoming
	WHERE ID = @ID
	
	IF @IncomingStatusID = 'Created'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM DiwanIncomingTrans
		WHERE IncomingID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is no Transactions'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'There is no Transactions'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		IF @EntityTypeID IS NULL 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Entity type is not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الجهة غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM DiwanIncomingTrans
		WHERE IncomingID	= @ID
		  AND (EntityTypeID	IS NULL
			OR EntityCode	IS NULL
			OR EntityID		IS NULL)

		IF ISNULL(@TransCount, 0) > 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Transactions'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Transactions'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		DECLARE DiwanIncomingTrans CURSOR FOR  
			SELECT ID , ISNULL(IncomingNumber, '-')
				FROM DiwanIncomingTrans
					WHERE IncomingID = @IncomingID
				
		OPEN DiwanIncomingTrans   
		FETCH NEXT FROM DiwanIncomingTrans INTO @TransID , @IncomingNumber
			
		WHILE @@FETCH_STATUS = 0   
		BEGIN
			
			IF @IncomingNumber IN('****' , '-')
			BEGIN
				
				SET @IncomingNumber = '****'

				SELECT @IncomingSeqID = IncomingSeqID
					FROM DiwanEntityTypes
				WHERE ID = @EntityTypeID

				IF @IncomingSeqID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Incoming Sequence Not Defined In Diwan Entity Types '
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'Incoming Sequence Not Defined In Diwan Entity Types '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				EXECUTE SysSequences_GenerateSequence	@IncomingSeqID			,
														@CompanyID				, @IncomingDate			, 
														@IncomingNumber	OUTPUT	, @ErrorMessage OUTPUT	, 1 
				IF @ErrorMessage <> 'OK' 
				BEGIN
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				UPDATE DiwanIncomingTrans	
					SET IncomingNumber = @IncomingNumber
				WHERE ID = @TransID

			END

			FETCH NEXT FROM DiwanIncomingTrans INTO @TransID , @IncomingNumber
			
		END
		CLOSE DiwanIncomingTrans   
		DEALLOCATE DiwanIncomingTrans

		UPDATE DiwanIncoming
			SET IncomingStatusID = 'Confirmed'
		WHERE ID = @ID

	END

	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage ='Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage ='لابد ان تكون الحالة منشأة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIncoming_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIncoming_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IncomingID					INT						DECLARE @IncomingDate			DATE
	DECLARE @IncomingStatusID			VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE	@IncomingTransTypeID		VARCHAR(50)

	DECLARE @TransID					INT						DECLARE @IncomingNumber			VARCHAR(50)			    
	DECLARE @IncomingSeqID				INT

	DECLARE	@AccountNameAr				VARCHAR(250)			DECLARE	@AccountNameEn			VARCHAR(250)
	DECLARE @AccountPostingProfileID	INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IncomingID				= ID				, @IncomingDate		= IncomingDate	, 
			@IncomingStatusID		= IncomingStatusID	, @EntityTypeID		= EntityTypeID	, 
			@EntityCode				= EntityCode		, @EntityID			= EntityID
		FROM DiwanIncoming
	WHERE ID = @ID
	
	IF @IncomingStatusID = 'Created'
	BEGIN

		IF @IncomingTransTypeID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Incoming Trans Type ID Not Defined In Diwan Incoming '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'Incoming Trans Type ID Not Defined In Diwan Incoming '
		END
		
		IF @IncomingDate IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Incoming Date Not Defined In Diwan Incoming '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'Incoming Date Not Defined In Diwan Incoming '
		END

		IF @EntityTypeID IS NULL 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Entity type is not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الجهة غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE DiwanIncomingTrans
			SET EntityTypeID	= ISNULL(EntityTypeID	, @EntityTypeID)	, 
				EntityCode		= ISNULL(EntityCode		, @EntityCode)		,
				EntityID		= ISNULL(EntityID		, @EntityID)
		WHERE IncomingID = @ID

		UPDATE DIT
			SET DIT.EntityID = DE.ID
			FROM DiwanIncomingTrans DIT
					INNER JOiN DiwanEntity_All DE	ON	DE.EntityTypeID = DIT.EntityTypeID
													AND DE.Code			= DIT.EntityCode
		WHERE DIT.IncomingID = @ID

	END

END


-- SQL_STORED_PROCEDURE DiwanIncoming_FinalApprove

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIncoming_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IncomingID					INT						DECLARE @IncomingDate			DATE
	DECLARE @IncomingStatusID			VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE @IncomingTransTypeID		VARCHAR(50)

	DECLARE @TransID					INT						DECLARE @IncomingNumber			VARCHAR(50)			    
	DECLARE @IncomingSeqID				INT

	DECLARE @TransCount					INT						DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@IncomingID				= ID				, @IncomingDate		= IncomingDate	, 
			@IncomingStatusID		= IncomingStatusID	, @EntityTypeID		= EntityTypeID	, 
			@EntityCode				= EntityCode		, @EntityID			= EntityID		,
			@IncomingTransTypeID	= IncomingTransTypeID
		FROM DiwanIncoming
	WHERE ID = @ID
	
	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM DiwanIncomingTrans
	WHERE IncomingID = @ID

	IF ISNULL(@TransCount, 0) = 0
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'There is no Transactions'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'There is no Transactions'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID) 
		FROM DiwanIncomingTrans
	WHERE IncomingID	= @ID
	  AND (EntityTypeID	IS NULL
		OR EntityCode	IS NULL
		OR EntityID		IS NULL)

	IF ISNULL(@TransCount, 0) > 0
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Transactions'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Transactions'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	IF @IncomingTransTypeID = 'Incoming'
	BEGIN

		IF @IncomingStatusID = 'Confirmed'
		BEGIN

			UPDATE DiwanIncoming
				SET IncomingStatusID = 'Approved'
			WHERE ID = @ID

		END
		ELSE
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage ='Status Must Be Confirmed'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage ='لابد ان تكون الحالة مصدقه'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
	END

	ELSE IF @IncomingTransTypeID = 'Incoming-Issued'
	BEGIN

		IF @IncomingStatusID = 'Issued'
		BEGIN

			UPDATE DiwanIncoming
				SET IncomingStatusID = 'Approved'
			WHERE ID = @ID

		END
		ELSE
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage ='Status Must Be Issued'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage ='لابد ان تكون الحالة صادرة'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'There is Issued Trans Type is not defind'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'There is Issued Trans Type is not defind'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIncoming_Incoming

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIncoming_Incoming] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IssuedID					INT						DECLARE @IncomingDate			DATE
	DECLARE @IncomingStatusID			VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE @IncomingTransTypeID		VARCHAR(50)

	DECLARE @TransID					INT						DECLARE @IssuedNumber			VARCHAR(50)
	DECLARE @IssuedSeqID				INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IssuedID				= ID				, @IncomingDate			= IncomingDate			,
			@IncomingStatusID		= IncomingStatusID	, @IncomingTransTypeID	= IncomingTransTypeID		,
			@EntityTypeID			= EntityTypeID		, 
			@EntityCode				= EntityCode		, @EntityID				= EntityID
		FROM DiwanIncoming
	WHERE ID = @ID
	
	IF @IncomingStatusID = 'Confirmed' AND @IncomingTransTypeID = 'Incoming-Issued'
	BEGIN
		
		UPDATE DiwanIncoming
			SET IncomingStatusID = 'Incoming'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Confirmed and Incoming Type is Incoming and Issued'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مؤكدة والنوع وارد وصادر'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIncoming_Issued

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIncoming_Issued] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IncomingDate				DATE
	DECLARE @IncomingStatusID			VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE @IncomingTransTypeID		VARCHAR(50)

	DECLARE @TransID					INT						DECLARE @IssuedNumber			VARCHAR(50)
	DECLARE @IssuedSeqID				INT

	DECLARE @IssuedID					INT						DECLARE @IncomingID				INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IncomingID				= ID				, @IncomingDate			= IncomingDate			,
			@IncomingStatusID		= IncomingStatusID	, @IncomingTransTypeID	= IncomingTransTypeID	,
			@EntityTypeID			= EntityTypeID		,
			@EntityCode				= EntityCode		, @EntityID				= EntityID
		FROM DiwanIncoming
	WHERE ID = @ID
	
	IF @IncomingStatusID = 'Incoming' AND @IncomingTransTypeID = 'Incoming-Issued'
	BEGIN
		
		INSERT INTO DiwanIssued
			(	CompanyID		, IssuedDate		, IssuedStatusID		, IssuedTransTypeID	, 
				EntityTypeID	, EntityCode		, EntityID				, 
				DescriptionEn	, DescriptionAr		, TransactionPriorityID	, IncomingID		, 
				CreatedUser		, CreatedDate		, PostedUser			, PostedDate		, 
				Note
			)
		VALUES
			(	@CompanyID		, GETDATE()			, 'Created'				, 'Issued'			, 
				NULL			, NULL				, NULL					, 
				NULL			, NULL				, NULL					, @ID				, 
				@UserID			, GETDATE()			, NULL					, NULL				, 
				NULL
			)

		SET @IssuedID = SCOPE_IDENTITY()

		INSERT INTO DiwanIssuedTrans
			(	CompanyID			, IssuedID			, IssuedNumber		,
				DocumentCategoryID	, DescriptionEn		, DescriptionAr		, 
				EmpID				, OrgID				, ProjectID			,
				EntityTypeID		, EntityCode		, EntityID			, 
				TransactionCopyID	, IncomingID		, IncomingTransID	, 
				CreatedUser			, CreatedDate		, Note
			)
		SELECT	@CompanyID			, @IssuedID			, '****'			,
				DocumentCategoryID	, DescriptionEn		, DescriptionAr		, 
				EmpID				, OrgID				, ProjectID			,
				NULL				, NULL				, NULL				, 
				TransactionCopyID	, @ID				, ID				, 
				@UserID				, GETDATE()			, Note
			FROM DiwanIncomingTrans
		WHERE IncomingID = @ID

		UPDATE DiwanIncoming
			SET IncomingStatusID = 'IssuedPending'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Incoming and Incoming Type is Incoming and Issued'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة وارده والنوع وارد وصادر'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIncoming_Reject

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIncoming_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IncomingID					INT						DECLARE @IncomingDate			DATE
	DECLARE @IncomingStatusID			VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT

	DECLARE @TransID					INT						DECLARE @IncomingNumber			VARCHAR(50)			    
	DECLARE @IncomingSeqID				INT

	DECLARE	@AccountNameAr				VARCHAR(250)			DECLARE	@AccountNameEn			VARCHAR(250)
	DECLARE @AccountPostingProfileID	INT
	DECLARE @PostedUser					VARCHAR(50)				DECLARE @PostedDate			DATE

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IncomingID				= ID				, @IncomingDate		= IncomingDate	, 
			@IncomingStatusID		= IncomingStatusID	, @EntityTypeID		= EntityTypeID	, 
			@EntityCode				= EntityCode		, @EntityID			= EntityID		,
			@PostedUser				= PostedUser		, @PostedDate		= PostedDate
		FROM DiwanIncoming
	WHERE ID = @ID
	
	IF @IncomingStatusID = 'Created'
	BEGIN
		
		UPDATE DiwanIncoming
			SET IncomingStatusID = 'Rejected',
				PostedUser = @UserID ,
				PostedDate = GETDATE()
		WHERE ID = @ID
		
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
		SET @ErrorMessage = 'Status Must Be Created '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIssued_Clear

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIssued_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IssuedID					INT						DECLARE @IssuedDate				DATE
	DECLARE @IssuedStatusID				VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT

	DECLARE @TransID					INT						DECLARE @IssuedNumber			VARCHAR(50)			    
	DECLARE @IssuedSeqID				INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IssuedID				= ID				, @IssuedDate		= IssuedDate	, 
			@IssuedStatusID			= IssuedStatusID	, @EntityTypeID		= EntityTypeID	, 
			@EntityCode				= EntityCode		, @EntityID			= EntityID
		FROM DiwanIssued
	WHERE ID = @ID
	
	IF @IssuedStatusID = 'Confirmed'
	BEGIN
		
		SELECT @IssuedSeqID = IssuedSeqID
			FROM DiwanEntityTypes
		WHERE ID = @EntityTypeID

		DECLARE DiwanIssuedTrans CURSOR FOR  
			SELECT ID , IssuedNumber
				FROM DiwanIssuedTrans
					WHERE IssuedID = @IssuedID
				
		OPEN DiwanIssuedTrans   
		FETCH NEXT FROM DiwanIssuedTrans INTO @TransID , @IssuedNumber
			
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			EXECUTE SysSequenceMissing_Create	@IssuedSeqID			, @IssuedNumber	OUTPUT	,
												'Received'				,
												'DiwanIssuedTrans'		, @TransID				,
												@CompanyID				, @IssuedDate			, 
												@ErrorMessage	 OUTPUT
			
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE DiwanIssuedTrans
				SET IssuedNumber = '****'
			WHERE ID = @TransID

			FETCH NEXT FROM DiwanIssuedTrans INTO @TransID , @IssuedNumber
			
		END
		CLOSE DiwanIssuedTrans
		DEALLOCATE DiwanIssuedTrans

		UPDATE DiwanIssued
			SET IssuedStatusID = 'Created'
		WHERE @IssuedID = @IssuedID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage ='Status Must Be Confirmed'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage ='لابد ان تكون الحالة مؤكدة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIssued_Confirm

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIssued_Confirm] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IssuedID					INT						DECLARE @IssuedDate				DATE
	DECLARE @IssuedStatusID				VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE @IncomingID					INT
	DECLARE @TransID					INT						DECLARE @IssuedNumber			VARCHAR(50)			    
	DECLARE @IssuedSeqID				INT						DECLARE @MultiEntityFlag		BIT			    
	DECLARE @EntityTypeID_T				VARCHAR(50)

	DECLARE @TransCount					INT						DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@IssuedID				= ID				, @IssuedDate		= IssuedDate	, 
			@IssuedStatusID			= IssuedStatusID	, @EntityTypeID		= EntityTypeID	, 
			@EntityCode				= EntityCode		, @EntityID			= EntityID
		FROM DiwanIssued
	WHERE ID = @ID
	
	IF @IssuedStatusID = 'Created'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM DiwanIssuedTrans
		WHERE IssuedID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is no Transactions'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'There is no Transactions'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		IF @EntityTypeID IS NULL 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Entity type is not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الجهة غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @EntityTypeID = 'MultiEntity'
		BEGIN
			
			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM DiwanIssuedEntity 
			WHERE IssuedID = @ID

			IF ISNULL(@TransCount, 0) = 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'There is no multi Entity'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'There is no multi Entity'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM DiwanIssuedEntity 
			WHERE IssuedID		= @ID
			  AND (EntityTypeID	IS NULL
				OR EntityCode	IS NULL
				OR EntityID		IS NULL)

			IF ISNULL(@TransCount, 0) > 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Multi Entity'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Multi Entity'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		END
		ELSE
		BEGIN

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID) 
				FROM DiwanIssuedTrans
			WHERE IssuedID		= @ID
			  AND (EntityTypeID	IS NULL
				OR EntityCode	IS NULL
				OR EntityID		IS NULL)

			IF ISNULL(@TransCount, 0) > 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Transactions'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Transactions'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			SET @TransCount = 0

			SELECT @TransCount = COUNT(ID)
				FROM DiwanIssuedEntity 
			WHERE IssuedID = @ID

			IF ISNULL(@TransCount, 0) > 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'There is multi Entity - Please Delete it'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'There is multi Entity - Please Delete it'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		END

		DECLARE DiwanIssuedTrans CURSOR FOR  
			SELECT ID , ISNULL(IssuedNumber, '-') , EntityTypeID
				FROM DiwanIssuedTrans
					WHERE IssuedID = @IssuedID
				
		OPEN DiwanIssuedTrans   
		FETCH NEXT FROM DiwanIssuedTrans INTO @TransID , @IssuedNumber , @EntityTypeID_T
			
		WHILE @@FETCH_STATUS = 0   
		BEGIN
			
			IF @EntityTypeID_T IS NULL
				SET @EntityTypeID_T = @EntityTypeID

			IF @IssuedNumber IN('****' , '-')
			BEGIN
				
				SET @IssuedNumber = '****'

				SELECT @IssuedSeqID = IssuedSeqID
					FROM DiwanEntityTypes
				WHERE ID = @EntityTypeID_T

				IF @IssuedSeqID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Issued Sequence Not Defined In Diwan Entity Types '
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'Issued Sequence Not Defined In Diwan Entity Types '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				EXECUTE SysSequences_GenerateSequence	@IssuedSeqID			,
														@CompanyID				, @IssuedDate			, 
														@IssuedNumber	OUTPUT	, @ErrorMessage OUTPUT	, 1 
				IF @ErrorMessage <> 'OK'
				BEGIN
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

				UPDATE DiwanIssuedTrans	
					SET IssuedNumber = @IssuedNumber
				WHERE ID = @TransID

			END

			FETCH NEXT FROM DiwanIssuedTrans INTO @TransID , @IssuedNumber , @EntityTypeID_T
			
		END
		CLOSE DiwanIssuedTrans   
		DEALLOCATE DiwanIssuedTrans

		UPDATE DiwanIssued
			SET IssuedStatusID = 'Confirmed'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage ='Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage ='لابد ان تكون الحالة منشأة'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIssued_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIssued_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IssuedID					INT						DECLARE @IssuedDate				DATE
	DECLARE @IssuedStatusID				VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE @IssuedTransTypeID			VARCHAR(50)				DECLARE @MultiEntity			BIT

	DECLARE @TransID					INT						DECLARE @IssuedNumber			VARCHAR(50)			    
	DECLARE @IssuedSeqID				INT

	DECLARE	@AccountNameAr				VARCHAR(250)			DECLARE	@AccountNameEn			VARCHAR(250)
	DECLARE @AccountPostingProfileID	INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IssuedID				= ID				, @IssuedDate		= IssuedDate					, 
			@IssuedStatusID			= IssuedStatusID	, @EntityTypeID		= EntityTypeID					, 
			@EntityCode				= EntityCode		, @EntityID			= EntityID						,
			@IssuedTransTypeID		= IssuedTransTypeID	
		FROM DiwanIssued
	WHERE ID = @ID
	
	IF @IssuedStatusID = 'Created'
	BEGIN
		
		IF @IssuedTransTypeID IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Issued Trans Type ID Not Defined In Diwan Issued '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'Issued Trans Type ID Not Defined In Diwan Issued '
		END

		IF @IssuedDate IS NULL
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'Issued Date Not Defined In Diwan Issued '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'Issued Date Not Defined In Diwan Issued '
		END

		IF @EntityTypeID IS NULL 
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Entity type is not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الجهة غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @EntityTypeID = 'MultiEntity'
		BEGIN

			UPDATE DiwanIssuedTrans
				SET EntityTypeID	= NULL	,
					EntityCode		= NULL	,
					EntityID		= NULL
			WHERE IssuedID = @ID

			UPDATE DiwanIssued
				SET EntityCode		= NULL	,
					EntityID		= NULL
			WHERE ID = @ID

			UPDATE DIE
				SET DIE.EntityID = DE.ID
				FROM DiwanIssuedEntity DIE
						INNER JOiN DiwanEntity_All DE	ON	DE.EntityTypeID = DIE.EntityTypeID
														AND DE.Code			= DIE.EntityCode
			WHERE DIE.IssuedID = @ID

		END
		ELSE
		BEGIN

			UPDATE DiwanIssuedTrans
				SET EntityTypeID	= ISNULL(EntityTypeID	, @EntityTypeID)	, 
					EntityCode		= ISNULL(EntityCode		, @EntityCode)		,
					EntityID		= ISNULL(EntityID		, @EntityID)
			WHERE IssuedID = @ID

			UPDATE DIT
				SET DIT.EntityID = DE.ID
				FROM DiwanIssuedTrans DIT
						INNER JOiN DiwanEntity_All DE	ON	DE.EntityTypeID = DIT.EntityTypeID
														AND DE.Code			= DIT.EntityCode
			WHERE DIT.IssuedID = @ID

		END
		
	END

END


-- SQL_STORED_PROCEDURE DiwanIssued_FinalApprove

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIssued_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IssuedID					INT						DECLARE @IssuedDate				DATE
	DECLARE @IssuedStatusID				VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE @IssuedTransTypeID			VARCHAR(50)
	DECLARE @IncomingID					INT

	DECLARE @TransID					INT						DECLARE @IssuedNumber			VARCHAR(50)			    
	DECLARE @IssuedSeqID				INT

	DECLARE @TransCount					INT						DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT	@IssuedID				= ID				, @IssuedDate			= IssuedDate			, 
			@IssuedStatusID			= IssuedStatusID	, @IssuedTransTypeID	= IssuedTransTypeID		,
			@EntityTypeID			= EntityTypeID		, 
			@EntityCode				= EntityCode		, @EntityID				= EntityID				,
			@IncomingID				= IncomingID
		FROM DiwanIssued
	WHERE ID = @ID
	
	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM DiwanIssuedTrans
	WHERE IssuedID = @ID

	IF ISNULL(@TransCount, 0) = 0
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'There is no Transactions'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'There is no Transactions'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

	IF @EntityTypeID IS NULL 
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Entity type is not defined'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'نوع الجهة غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @IncomingID IS NOT NULL AND @IssuedTransTypeID <> 'Issued'
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'Incoming ID defined AND Issued Trans Type must be Issued'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'رقم الوارد معرف و نوع المعامله الصادره ليست صادره'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @EntityTypeID = 'MultiEntity'
	BEGIN
			
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM DiwanIssuedEntity 
		WHERE IssuedID = @ID

		IF ISNULL(@TransCount, 0) = 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There is no multi Entity'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'There is no multi Entity'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM DiwanIssuedEntity 
		WHERE IssuedID		= @ID
		  AND (EntityTypeID	IS NULL
			OR EntityCode	IS NULL
			OR EntityID		IS NULL)

		IF ISNULL(@TransCount, 0) > 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Multi Entity'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Multi Entity'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
	END
	ELSE
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM DiwanIssuedTrans
		WHERE IssuedID		= @ID
		  AND (EntityTypeID	IS NULL
			OR EntityCode	IS NULL
			OR EntityID		IS NULL)

		IF ISNULL(@TransCount, 0) > 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Transactions'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'There are Entity Type Or Entity Code is not defind - in Transactions'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END
	END

	IF @IssuedTransTypeID = 'Issued'
	BEGIN
			
		IF @IssuedStatusID = 'Confirmed'
		BEGIN

			UPDATE DiwanIssued
				SET IssuedStatusID = 'Approved'
			WHERE ID = @ID

			IF @IncomingID IS NOT NULL
			BEGIN

				UPDATE DiwanIncoming
					SET IncomingStatusID = 'Issued'
				WHERE ID = @IncomingID
			END

		END
		ELSE
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage ='Status Must Be Confirmed'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage ='لابد ان تكون الحالة مصدقه'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

	END
	ELSE IF @IssuedTransTypeID = 'Issued-Incoming'
	BEGIN

		IF @IssuedStatusID = 'Incoming'
		BEGIN

			UPDATE DiwanIssued
				SET IssuedStatusID = 'Approved'
			WHERE ID = @ID

		END
		ELSE
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage ='Status Must Be Incoming'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage ='لابد ان تكون الحالة واردة'
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'There is Issued Trans Type is not defind'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'There is Issued Trans Type is not defind'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE DiwanIssued_Incoming

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIssued_Incoming] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IssuedID					INT						DECLARE @IssuedDate				DATE
	DECLARE @IssuedStatusID				VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE @IssuedTransTypeID			VARCHAR(50)

	DECLARE @TransID					INT						DECLARE @IssuedNumber			VARCHAR(50)
	DECLARE @IssuedSeqID				INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IssuedID				= ID				, @IssuedDate			= IssuedDate			,
			@IssuedStatusID			= IssuedStatusID	, @IssuedTransTypeID	= IssuedTransTypeID		,
			@EntityTypeID			= EntityTypeID		, 
			@EntityCode				= EntityCode		, @EntityID				= EntityID
		FROM DiwanIssued
	WHERE ID = @ID
	
	IF @IssuedStatusID = 'IssuedPending' AND @IssuedTransTypeID = 'Issued-Incoming'
	BEGIN
		
		UPDATE DiwanIssued
			SET IssuedStatusID = 'Incoming'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Issued - Pending and Issued Type is Issued-Incoming'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة مصدرة وبانتظار الوارد'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIssued_Issued

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIssued_Issued] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IssuedID					INT						DECLARE @IssuedDate				DATE
	DECLARE @IssuedStatusID				VARCHAR(50)				DECLARE @EntityTypeID			VARCHAR(50)
	DECLARE @EntityCode					VARCHAR(50)				DECLARE @EntityID				INT
	DECLARE @IssuedTransTypeID			VARCHAR(50)

	DECLARE @TransID					INT						DECLARE @IssuedNumber			VARCHAR(50)			    
	DECLARE @IssuedSeqID				INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IssuedID				= ID				, @IssuedDate			= IssuedDate			, 
			@IssuedStatusID			= IssuedStatusID	, @IssuedTransTypeID	= IssuedTransTypeID		,
			@EntityTypeID			= EntityTypeID		, 
			@EntityCode				= EntityCode		, @EntityID				= EntityID
		FROM DiwanIssued
	WHERE ID = @ID
	
	IF @IssuedStatusID = 'Confirmed' AND @IssuedTransTypeID = 'Issued-Incoming'
	BEGIN
		
		UPDATE DiwanIssued
			SET IssuedStatusID = 'IssuedPending'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Confirmed and Issued Type is Issued-Incoming'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'Status Must Be Confirmed and Issued Type is Issued-Incoming'
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END


-- SQL_STORED_PROCEDURE DiwanIssued_Reject

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[DiwanIssued_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @IncomingDate				DATE
	DECLARE @IssuedStatusID				VARCHAR(50)				
	DECLARE @IncomingID					INT

	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@IssuedStatusID		= IssuedStatusID	, 
			@IncomingDate		= IssuedDate		,
			@IncomingID			= IncomingID	
		FROM DiwanIssued
	WHERE ID = @ID
	
	IF @IncomingID IS NOT NULL
	BEGIN

		IF @LanguageID = 1
			SET @ErrorMessage = 'It cannot be rejected, when the incoming number is an identifier'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لا يمكن رفضها ، عندما يكون رقم الوارد معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @IssuedStatusID = 'Created'
	BEGIN
		
		UPDATE DiwanIssued
			SET IssuedStatusID	= 'Rejected'	,
				PostedUser		= @UserID		,
				PostedDate		= GETDATE()
		WHERE ID = @ID
		
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
		SET @ErrorMessage = 'Status Must Be Created '
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد ان تكون الحالة منشأة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END

