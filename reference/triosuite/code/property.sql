-- SQL_STORED_PROCEDURE REsEvEvaluationContracts_Cancel





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationContracts_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsEvEvaluationContracts_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,10-5-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationContracts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @ContractSeqID				INT						DECLARE @EvaluationContractStatusID				VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)				DECLARE @EvaluationContractDate					DATE

	DECLARE @CurrencyID					VARCHAR(4)
	DECLARE @MainCurrencyID				VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT  @Code								= Code							,
			@EvaluationContractStatusID			= EvaluationContractStatusID	,
			@EvaluationContractDate				= EvaluationContractDate		
		FROM REsEvEvaluationContracts
	WHERE ID = @ID
	
	IF(@EvaluationContractStatusID = 'Created') 
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @ContractSeqID	= EvaluationContractSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @ContractSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Evaluation Contract ID Sequence Is Not Defined In The Real State Parameter' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد التقييم غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@ContractSeqID			, 
													@CompanyID				, @EvaluationContractDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsEvEvaluationContracts
				SET Code			= @Code
			WHERE ID = @ID
		
		END
		
	END	

END



-- SQL_STORED_PROCEDURE REsEvEvaluationContracts_Delete

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsEvEvaluationContracts_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsEvEvaluationContracts_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationContracts_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @EvaluationContractID			INT				DECLARE @Code							VARCHAR(50)
	DECLARE @EvaluationContractStatusID		VARCHAR(50)		DECLARE @EvaluationContractDate			DATE

	DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@EvaluationContractID				= ID				,  
			@Code								= Code				,
			@EvaluationContractStatusID			= EvaluationContractStatusID	,
			@EvaluationContractDate				= EvaluationContractDate		
		FROM REsEvEvaluationContracts
	WHERE ID = @ID

	IF @EvaluationContractStatusID = 'Created'
	BEGIN

		-- Update REsEvaluationsContracts
		UPDATE REsEvEvaluationContracts
			SET EvaluationContractStatusID	= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()		
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsEvEvaluationContracts_FirstApprove




-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationContracts_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @StatusID							VARCHAR(250)		DECLARE @ProposalDate						VARCHAR(250)
	DECLARE @TargetPeriodYearID					VARCHAR(10)			DECLARE @SalesDivisionID					VARCHAR(500)
	DECLARE @SalesManID							INT					DECLARE @SalesCommisionConditionID			INT		
	DECLARE @ErrorMessage		VARCHAR(250)

	--SELECT @StatusID			= StatusID					, @ProposalDate				= ProposalDate		,
	--		@TargetPeriodYearID = TargetPeriodYearID		, @SalesDivisionID			= SalesDivisionID	, 
	--		@SalesManID			 = SalesManID				, @SalesCommisionConditionID = ConditionID
	--	FROM SalesCommisionProposals 
	--WHERE ID = @ID

	--IF @StatusID = 'Distributed'
	--BEGIN
					
	--	UPDATE SalesCommisionProposals 
	--			SET StatusID = 'Requested'
	--		WHERE ID = @ID
	--END
	--ELSE
	--BEGIN
	--	IF @LanguageID = 1
	--			SET @ErrorMessage = 'Status Should Be Distributed'
	--		ELSE IF @LanguageID = 2
	--			SET @ErrorMessage = 'الحاله يجب ان تكون موزعه' 
				
	--		RAISERROR(@ErrorMessage , 18 , 1)
	--		RETURN
	--END
			
END




-- SQL_STORED_PROCEDURE REsEvEvaluationContracts_Reject





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationContracts_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @EvaluationContractStatusID			VARCHAR(250)
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@EvaluationContractStatusID			= EvaluationContractStatusID					
		FROM REsEvEvaluationContracts 
	WHERE ID = @ID

	IF @EvaluationContractStatusID = 'Created'
	BEGIN
		UPDATE REsEvEvaluationContracts 
				SET EvaluationContractStatusID = 'Rejected'
		WHERE ID = @ID
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Should Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
			
END




-- SQL_STORED_PROCEDURE REsEvEvaluationContracts_Validate





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationContracts_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsEvEvaluationInvoices_Cancel





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationInvoices_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsEvEvaluationInvoices_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationInvoices_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @EvaluationInvoiceSeqID		INT						DECLARE @EvaluationInvoiceStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)				DECLARE @EvaluationInvoiceDate			DATE

	DECLARE @CurrencyID					VARCHAR(4)
	DECLARE @MainCurrencyID				VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT  @Code								= Code						,
			@EvaluationInvoiceStatusID			= EvaluationInvoiceStatusID	,
			@EvaluationInvoiceDate				= EvaluationInvoiceDate		,
			@CurrencyID							= CurrencyID		
		FROM REsEvEvaluationInvoices
	WHERE ID = @ID
	
	IF(@EvaluationInvoiceStatusID = 'Created') 
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @EvaluationInvoiceSeqID	= EvaluationInvoiceSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @EvaluationInvoiceSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Evaluation Invoice ID Sequence Is Not Defined In The Real State Parameter' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم فاتورة التقييم غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@EvaluationInvoiceSeqID			, 
													@CompanyID				, @EvaluationInvoiceDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsEvEvaluationInvoices
				SET Code			= @Code
			WHERE ID = @ID
		
		END
		
	END	

	--############# Currency #################
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = ' Currency IS NULL ' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = ' Main Currency IS NULL ' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @EvaluationInvoiceDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE REsEvEvaluationInvoices
				SET CurrencyID			= @CurrencyID		,
					MainCurrencyID		= @MainCurrencyID	,
					ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################
END



-- SQL_STORED_PROCEDURE REsEvEvaluationInvoices_Delete

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsEvEvaluationInvoices_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsEvEvaluationInvoices_FinalApprove





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationInvoices_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsEvEvaluationInvoices_FirstApprove




-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationInvoices_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @StatusID							VARCHAR(250)		DECLARE @ProposalDate						VARCHAR(250)
	DECLARE @TargetPeriodYearID					VARCHAR(10)			DECLARE @SalesDivisionID					VARCHAR(500)
	DECLARE @SalesManID							INT					DECLARE @SalesCommisionConditionID			INT		
	DECLARE @ErrorMessage		VARCHAR(250)

	--SELECT @StatusID			= StatusID					, @ProposalDate				= ProposalDate		,
	--		@TargetPeriodYearID = TargetPeriodYearID		, @SalesDivisionID			= SalesDivisionID	, 
	--		@SalesManID			 = SalesManID				, @SalesCommisionConditionID = ConditionID
	--	FROM SalesCommisionProposals 
	--WHERE ID = @ID

	--IF @StatusID = 'Distributed'
	--BEGIN
					
	--	UPDATE SalesCommisionProposals 
	--			SET StatusID = 'Requested'
	--		WHERE ID = @ID
	--END
	--ELSE
	--BEGIN
	--	IF @LanguageID = 1
	--			SET @ErrorMessage = 'Status Should Be Distributed'
	--		ELSE IF @LanguageID = 2
	--			SET @ErrorMessage = 'الحاله يجب ان تكون موزعه' 
				
	--		RAISERROR(@ErrorMessage , 18 , 1)
	--		RETURN
	--END
			
END




-- SQL_STORED_PROCEDURE REsEvEvaluationInvoices_Validate





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationInvoices_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsEvEvaluationTransactionPrintOut_Create










CREATE PROCEDURE[dbo].[REsEvEvaluationTransactionPrintOut_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @EvaluationTransactionID			INT					DECLARE @EvaluationTransactionStatusID		VARCHAR(50)								
	DECLARE @Code								VARCHAR(50)			DECLARE @EvaluationTransactionDate			DATE
	DECLARE @CustID								INT
	DECLARE @CustNameEn							VARCHAR(250)		DECLARE @CustNameAr							VARCHAR(250)
	DECLARE @EvaluatorID						INT
	DECLARE @EvaluatorNameEn					VARCHAR(250)		DECLARE @EvaluatorNameAr					VARCHAR(250)
	DECLARE @PropertyStatusTypeID				VARCHAR(MAX)
	DECLARE @PropertyStatusTypeEn				VARCHAR(MAX)		DECLARE @PropertyStatusTypeAr				VARCHAR(MAX)
	DECLARE @GeneralLocationTypeID				VARCHAR(MAX)
	DECLARE @GeneralLocationTypeEn				VARCHAR(MAX)		DECLARE @GeneralLocationTypeAr				VARCHAR(MAX)
	DECLARE @PropertyCategoryID					VARCHAR(MAX)
	DECLARE @PropertyCategoryEn					VARCHAR(MAX)		DECLARE @PropertyCategoryAr					VARCHAR(MAX)
	DECLARE @ArchitecturalDesignTypeID			VARCHAR(MAX)
	DECLARE @ArchitecturalDesignTypeEn			VARCHAR(MAX)		DECLARE @ArchitecturalDesignTypeAr			VARCHAR(MAX)
	DECLARE @PropertyLevelTypeID				VARCHAR(MAX)
	DECLARE @PropertyLevelTypeEn				VARCHAR(MAX)		DECLARE @PropertyLevelTypeAr				VARCHAR(MAX)
	DECLARE @PropertyServiceTypeID				VARCHAR(MAX)
	DECLARE @PropertyServiceTypeEn				VARCHAR(MAX)		DECLARE @PropertyServiceTypeAr				VARCHAR(MAX)
	DECLARE @PropertyStreetTypeID				VARCHAR(MAX)
	DECLARE @PropertyStreetTypeEn				VARCHAR(MAX)		DECLARE @PropertyStreetTypeAr				VARCHAR(MAX)
	DECLARE @BuildingSpecificationID			VARCHAR(MAX)
	DECLARE @BuildingSpecificationEn			VARCHAR(MAX)		DECLARE @BuildingSpecificationAr			VARCHAR(MAX)
	DECLARE @AirConditioningTypeID				VARCHAR(MAX)
	DECLARE @AirConditioningTypeEn				VARCHAR(MAX)		DECLARE @AirConditioningTypeAr				VARCHAR(MAX)
	DECLARE @BuildingStructureTypeID			VARCHAR(MAX)
	DECLARE @BuildingStructureTypeEn			VARCHAR(MAX)		DECLARE @BuildingStructureTypeAr			VARCHAR(MAX)
	DECLARE @RoofTypeID							VARCHAR(MAX)
	DECLARE @RoofTypeEn							VARCHAR(MAX)		DECLARE @RoofTypeAr							VARCHAR(MAX)

	DECLARE @CurrencyID							VARCHAR(4)



	-- Delete temp table
	DELETE FROM REsEvEvaluationTransactionPrintOut
		WHERE EvaluationTransactionID = @ID

	-- Set Values	
	SELECT	@EvaluationTransactionID		= ID							, @Code							= Code							,
			@EvaluationTransactionStatusID	= EvaluationTransactionStatusID	, @EvaluationTransactionDate	= EvaluationTransactionDate		,
			@CustID							= CustID						, @EvaluatorID					= EvaluatorID					,
			@PropertyStatusTypeID			= PropertyStatusTypeID			, @GeneralLocationTypeID		= GeneralLocationTypeID			,
			@PropertyCategoryID				= PropertyCategoryID			, @ArchitecturalDesignTypeID	= ArchitecturalDesignTypeID		,
			@PropertyLevelTypeID			= PropertyLevelTypeID			, @PropertyServiceTypeID		= PropertyServiceTypeID			,
			@PropertyStreetTypeID			= PropertyStreetTypeID			, @BuildingSpecificationID		= BuildingSpecificationID		,
			@AirConditioningTypeID			= AirConditioningTypeID			, @BuildingStructureTypeID		= BuildingStructureTypeID		,
			@RoofTypeID						= RoofTypeID					, @CurrencyID					= CurrencyID
		FROM REsEvEvaluationTransactions
	WHERE ID = @ID



	--### Customer
	SELECT	@CustNameAr			= DescriptionAr		, 
			@CustNameEn			= DescriptionEn		
		FROM CustTable
	WHERE ID = @CustID
	--### Customer


	--### Evaluator
	SELECT	@EvaluatorNameEn	= DescriptionEn		, 
			@EvaluatorNameAr	= DescriptionAr		
		FROM VendTable
	WHERE ID = @EvaluatorID
	--### Evaluator


	--### @PropertyStatusTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionPropertyStatusTypes
		FROM REsPropertyStatusTypes
	WHERE @PropertyStatusTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyStatusTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyStatusTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @PropertyStatusTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@PropertyStatusTypeID , '') = ''
	BEGIN
		SET @PropertyStatusTypeID		= NULL
		SET @PropertyStatusTypeEn		= NULL
		SET @PropertyStatusTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @PropertyStatusTypeEn = (SELECT DescriptionEn + ' , '
												FROM #EvaluationTransactionPropertyStatusTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @PropertyStatusTypeAr = (SELECT DescriptionAr + ' , '
												FROM #EvaluationTransactionPropertyStatusTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @PropertyStatusTypeID


	--### @GeneralLocationTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionGeneralLocationTypes
		FROM REsPropertyGeneralLocationTypes
	WHERE @GeneralLocationTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @GeneralLocationTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @GeneralLocationTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @GeneralLocationTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@GeneralLocationTypeID , '') = ''
	BEGIN
		SET @GeneralLocationTypeID		= NULL
		SET @GeneralLocationTypeEn		= NULL
		SET @GeneralLocationTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @GeneralLocationTypeEn = (SELECT DescriptionEn + ' , '
												FROM #EvaluationTransactionGeneralLocationTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @GeneralLocationTypeAr = (SELECT DescriptionAr + ' , '
												FROM #EvaluationTransactionGeneralLocationTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @GeneralLocationTypeID

	--### @PropertyCategoryID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionPropertyCategories
		FROM REsPropertyCategories
	WHERE @PropertyCategoryID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyCategoryID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyCategoryID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @PropertyCategoryID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@PropertyCategoryID , '') = ''
	BEGIN
		SET @PropertyCategoryID		= NULL
		SET @PropertyCategoryEn		= NULL
		SET @PropertyCategoryAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @PropertyCategoryEn = (SELECT DescriptionEn + ' , '
												FROM #EvaluationTransactionPropertyCategories
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @PropertyCategoryAr = (SELECT DescriptionAr + ' , '
												FROM #EvaluationTransactionPropertyCategories
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @PropertyCategoryID

	--### @ArchitecturalDesignTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionArchitecturalDesignTypes
		FROM REsPropertyArchitecturalDesignTypes
	WHERE @ArchitecturalDesignTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @ArchitecturalDesignTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @ArchitecturalDesignTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @ArchitecturalDesignTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@ArchitecturalDesignTypeID , '') = ''
	BEGIN
		SET @ArchitecturalDesignTypeID		= NULL
		SET @ArchitecturalDesignTypeEn		= NULL
		SET @ArchitecturalDesignTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @ArchitecturalDesignTypeEn = (SELECT DescriptionEn + ' , '
													FROM #EvaluationTransactionArchitecturalDesignTypes
												ORDER BY DescriptionEn
												FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @ArchitecturalDesignTypeAr = (SELECT DescriptionAr + ' , '
													FROM #EvaluationTransactionArchitecturalDesignTypes
												ORDER BY DescriptionEn
												FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @ArchitecturalDesignTypeID

	--### @PropertyLevelTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionPropertyLevelTypes
		FROM REsPropertyLevelTypes
	WHERE @PropertyLevelTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyLevelTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyLevelTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @PropertyLevelTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@PropertyLevelTypeID , '') = ''
	BEGIN
		SET @PropertyLevelTypeID		= NULL
		SET @PropertyLevelTypeEn		= NULL
		SET @PropertyLevelTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @PropertyLevelTypeEn = (SELECT DescriptionEn + ' , '
											FROM #EvaluationTransactionPropertyLevelTypes
										ORDER BY DescriptionEn
										FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @PropertyLevelTypeAr = (SELECT DescriptionAr + ' , '
											FROM #EvaluationTransactionPropertyLevelTypes
										ORDER BY DescriptionEn
										FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @PropertyLevelTypeID

	--### @PropertyServiceTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionServiceTypes
		FROM REsServiceTypes
	WHERE @PropertyServiceTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyServiceTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyServiceTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @PropertyServiceTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@PropertyServiceTypeID , '') = ''
	BEGIN
		SET @PropertyServiceTypeID		= NULL
		SET @PropertyServiceTypeEn		= NULL
		SET @PropertyServiceTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @PropertyServiceTypeEn = (SELECT DescriptionEn + ' , '
												FROM #EvaluationTransactionServiceTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @PropertyServiceTypeAr = (SELECT DescriptionAr + ' , '
												FROM #EvaluationTransactionServiceTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @PropertyServiceTypeID

	--### @PropertyStreetTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionPropertyStreetTypes
		FROM REsPropertyStreetTypes
	WHERE @PropertyStreetTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyStreetTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @PropertyStreetTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @PropertyStreetTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@PropertyStreetTypeID , '') = ''
	BEGIN
		SET @PropertyStreetTypeID		= NULL
		SET @PropertyStreetTypeEn		= NULL
		SET @PropertyStreetTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @PropertyStreetTypeEn = (SELECT DescriptionEn + ' , '
												FROM #EvaluationTransactionPropertyStreetTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @PropertyStreetTypeAr = (SELECT DescriptionAr + ' , '
												FROM #EvaluationTransactionPropertyStreetTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @PropertyStreetTypeID

	--### @BuildingSpecificationID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionBuildingSpecifications
		FROM REsPropertyBuildingSpecifications
	WHERE @BuildingSpecificationID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @BuildingSpecificationID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @BuildingSpecificationID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @BuildingSpecificationID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@BuildingSpecificationID , '') = ''
	BEGIN
		SET @BuildingSpecificationID		= NULL
		SET @BuildingSpecificationEn		= NULL
		SET @BuildingSpecificationAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @BuildingSpecificationEn = (SELECT DescriptionEn + ' , '
												FROM #EvaluationTransactionBuildingSpecifications
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @BuildingSpecificationAr = (SELECT DescriptionAr + ' , '
												FROM #EvaluationTransactionBuildingSpecifications
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @BuildingSpecificationID

	--### @AirConditioningTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionAirConditioningTypes
		FROM REsPropertyAirConditioningTypes
	WHERE @AirConditioningTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @AirConditioningTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @AirConditioningTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @AirConditioningTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@AirConditioningTypeID , '') = ''
	BEGIN
		SET @AirConditioningTypeID		= NULL
		SET @AirConditioningTypeEn		= NULL
		SET @AirConditioningTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @AirConditioningTypeEn = (SELECT DescriptionEn + ' , '
												FROM #EvaluationTransactionAirConditioningTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @AirConditioningTypeAr = (SELECT DescriptionAr + ' , '
												FROM #EvaluationTransactionAirConditioningTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @AirConditioningTypeID

	--### @BuildingStructureTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionBuildingStructureTypes
		FROM REsPropertyBuildingStructureTypes
	WHERE @BuildingStructureTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @BuildingStructureTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @BuildingStructureTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @BuildingStructureTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@BuildingStructureTypeID , '') = ''
	BEGIN
		SET @BuildingStructureTypeID		= NULL
		SET @BuildingStructureTypeEn		= NULL
		SET @BuildingStructureTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @BuildingStructureTypeEn = (SELECT DescriptionEn + ' , '
												FROM #EvaluationTransactionBuildingStructureTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @BuildingStructureTypeAr = (SELECT DescriptionAr + ' , '
												FROM #EvaluationTransactionBuildingStructureTypes
											ORDER BY DescriptionEn
											FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @BuildingStructureTypeID

	--### @RoofTypeID
	SELECT ID , DescriptionEn , DescriptionAr INTO #EvaluationTransactionPropertyRoofTypes
		FROM REsPropertyRoofTypes
	WHERE @RoofTypeID LIKE			CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @RoofTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID) + ',%' 
	   OR @RoofTypeID LIKE '%, ' +	CONVERT(VARCHAR(50) , ID)
	   OR @RoofTypeID LIKE			CONVERT(VARCHAR(50) , ID)

	IF ISNULL(@RoofTypeID , '') = ''
	BEGIN
		SET @RoofTypeID		= NULL
		SET @RoofTypeEn		= NULL
		SET @RoofTypeAr		= NULL
	END
	ELSE
	BEGIN
		
			SET @RoofTypeEn = (SELECT DescriptionEn + ' , '
									FROM #EvaluationTransactionPropertyRoofTypes
								ORDER BY DescriptionEn
								FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
		
			SET @RoofTypeAr = (SELECT DescriptionAr + ' , '
									FROM #EvaluationTransactionPropertyRoofTypes
								ORDER BY DescriptionEn
								FOR XML PATH('') , TYPE).value('.[1]','varchar(max)')
	END
	--### @RoofTypeID



	INSERT INTO REsEvEvaluationTransactionPrintOut
			(	CompanyID				, EvaluationTransactionID	, Code						, EvaluationTransactionDate	, EvaluationTransactionStatusID	, 
				DescriptionEn			, DescriptionAr				, CustID					, CustNameEn				, CustNameAr					, 
				EvaluatorID				, EvaluatorNameEn			, EvaluatorNameAr			,  
				PropertyTypeID			, PropertyTypeEn			, PropertyTypeAr			, DeedNumber				, DeedDate						, 
				PropertyNumber			, FloorNumber				, Buildinglicense			, BuildinglicenseDate		, 
				PropertyStatusTypeID	, PropertyStatusTypeEn		, PropertyStatusTypeAr		, PropertyAge				, 
				CityID					, CityNameEn				, CityNameAr				, SuburbID					, SuburbEn						, SuburbAr			, 
				PlotNumber				, SchemaNumber				, NorthernBorder			, SouthernBorder			, EasternBorder					, WesternBorder				, 
				GeneralLocationTypeID	, GeneralLocationTypeEn		, GeneralLocationTypeAr		, 
				PropertyCategoryID		, PropertyCategoryEn		, PropertyCategoryAr		, ArchitecturalDesignTypeID	, ArchitecturalDesignTypeEn		, ArchitecturalDesignTypeAr	, 
				PropertyLevelTypeID		, PropertyLevelTypeEn		, PropertyLevelTypeAr		, PropertyServiceTypeID		, PropertyServiceTypeEn			, PropertyServiceTypeAr		, 
				PropertyStreetTypeID	, PropertyStreetTypeEn		, PropertyStreetTypeAr		, BuildingStatusID			, BuildingStatusEn				, BuildingStatusAr			, 
				NeighborStatusID		, NeighborStatusEn			, NeighborStatusAr			, NearestStreetName			, NearestStreetDistance			, 
				BuildingSpecificationID	, BuildingSpecificationEn	, BuildingSpecificationAr	, NumberOfElevators			, NumberOfHeaters				, Bedrooms					, 
				LivingRooms				, Lounges					, Bathrooms					, Kitchens					, Food							, Jacuzzi					, 
				Others					, InsulationType			, AirConditioningTypeID		, AirConditioningTypeEn		, AirConditioningTypeAr			, 
				BuildingStructureTypeID	, BuildingStructureTypeEn	, BuildingStructureTypeAr	, RoofTypeID				, RoofTypeEn					, RoofTypeAr				, 
				NumberOfWaterMeters		, WaterMeterNumber			, NumberOfElectricMeters	, ElectricMeterNumber		, 
				TotalActualRent			, TotalRentEvaluations		, IsNearMosque				, IsNearSchool				, IsNearElectricBox				, IsPropertyCommercialStreet, IsElectricityAndWaterMeterSeparated, 
				IsSewageTankSeparated	, IsNearElectricMeter		, IsReadyForHousing			, 
				IsPropertyMatchBuildinglicense	, IsPropertyMatchBuildinglicenseNote	, 
				IsAllPropertiesHaveConcreteRoof	, IsAllPropertiesHaveConcreteRoofNote	, 
				IsPropertyNeedsMaintenance		, IsPropertyNeedsMaintenanceNote		,
				MaintenanceProposalAmount		, TotalMaintenanceAmount				, 
				PropertyAmountAfterCompletion	, OtherNote								, EvaluationNetTotal				,
				CurrencyID				, ExchangeRate				, MainCurrencyID			, ReferenceDocument			, ReferenceDate					, 
				CreatedUser				, CreatedDate				, PostedUser				, PostedDate				, Note							
			)
	SELECT      ET.CompanyID			, @ID						, ET.Code					, ET.EvaluationTransactionDate, ET.EvaluationTransactionStatusID, 
				ET.DescriptionEn		, ET.DescriptionAr			, ET.CustID					, @CustNameEn				, @CustNameAr						, 
				ET.EvaluatorID			, @EvaluatorNameEn			, @EvaluatorNameAr			,
				ET.PropertyTypeID		, PT.DescriptionEn			, PT.DescriptionAr			, ET.DeedNumber				, ET.DeedDate						, 
				ET.PropertyNumber		, ET.FloorNumber			, ET.Buildinglicense		, ET.BuildinglicenseDate	, 
				ET.PropertyStatusTypeID	, @PropertyStatusTypeEn		, @PropertyStatusTypeAr		, ET.PropertyAge			, 
				ET.CityID				, SCi.DescriptionEn			, SCi.DescriptionAr			, ET.SuburbID				, SCo.DescriptionEn					, SCo.DescriptionAr			, 
				ET.PlotNumber			, ET.SchemaNumber			, ET.NorthernBorder			, ET.SouthernBorder			, ET.EasternBorder					, ET.WesternBorder			, 
				ET.GeneralLocationTypeID, @GeneralLocationTypeEn	, @GeneralLocationTypeAr	,
				ET.PropertyCategoryID	, @PropertyCategoryEn		, @PropertyCategoryAr		, ET.ArchitecturalDesignTypeID, @ArchitecturalDesignTypeEn		, @ArchitecturalDesignTypeAr,
				ET.PropertyLevelTypeID	, @PropertyLevelTypeEn		, @PropertyLevelTypeAr		, ET.PropertyServiceTypeID	, @PropertyServiceTypeEn 			, @PropertyServiceTypeAr	,
				ET.PropertyStreetTypeID	, @PropertyStreetTypeEn		, @PropertyStreetTypeAr		, ET.BuildingStatusID		, PBS.DescriptionEn					, PBS.DescriptionAr			,
				ET.NeighborStatusID		, PNS.DescriptionEn			, PNS.DescriptionAr			, ET.NearestStreetName		, ET.NearestStreetDistance			, 
				ET.BuildingSpecificationID, @BuildingSpecificationEn, @BuildingSpecificationAr	, ET.NumberOfElevators		, ET.NumberOfHeaters				, ET.Bedrooms				, 
				ET.LivingRooms			, ET.Lounges				, ET.Bathrooms				, ET.Kitchens				, ET.Food							, ET.Jacuzzi				, 
				ET.Others				, ET.InsulationType			, ET.AirConditioningTypeID	, @AirConditioningTypeEn	, @AirConditioningTypeAr			,
				ET.BuildingStructureTypeID, @BuildingStructureTypeEn, @BuildingStructureTypeAr	, ET.RoofTypeID				, @RoofTypeEn						, @RoofTypeAr				,
				ET.NumberOfWaterMeters	, ET.WaterMeterNumber		, ET.NumberOfElectricMeters	, ET.ElectricMeterNumber	, 
				ET.TotalActualRent		, ET.TotalRentEvaluations	, ET.IsNearMosque			, ET.IsNearSchool			, ET.IsNearElectricBox				, ET.IsPropertyCommercialStreet, ET.IsElectricityAndWaterMeterSeparated, 
				ET.IsSewageTankSeparated, ET.IsNearElectricMeter	, ET.IsReadyForHousing		, 
				ET.IsPropertyMatchBuildinglicense	, ET.IsPropertyMatchBuildinglicenseNote	, 
				ET.IsAllPropertiesHaveConcreteRoof	, ET.IsAllPropertiesHaveConcreteRoofNote, 
				ET.IsPropertyNeedsMaintenance		, ET.IsPropertyNeedsMaintenanceNote		, 
                ET.MaintenanceProposalAmount		, ET.TotalMaintenanceAmount				, 
				ET.PropertyAmountAfterCompletion	, ET.OtherNote							, ET.EvaluationNetTotal			,
				ET.CurrencyID			, ET.ExchangeRate			, ET.MainCurrencyID			, ET.ReferenceDocument		, ET.ReferenceDate					, 
				ET.CreatedUser			, ET.CreatedDate			, ET.PostedUser				, ET.PostedDate				, ET.Note							
		FROM    REsEvEvaluationTransactions AS ET LEFT OUTER JOIN
				REsPropertyNeighborStatus	AS PNS ON ET.NeighborStatusID = PNS.ID LEFT OUTER JOIN
                REsPropertyBuildingStatus	AS PBS ON ET.BuildingStatusID = PBS.ID LEFT OUTER JOIN
                REsPropertyTypes			AS PT  ON ET.PropertyTypeID	= PT.ID	LEFT OUTER JOIN
                SysCities					AS SCi  ON ET.CityID	= SCi.ID	LEFT OUTER JOIN
                SysCountries				AS SCo  ON ET.CountryID	= SCo.ID
	WHERE ET.ID = @ID

END












-- SQL_STORED_PROCEDURE REsEvEvaluationTransactionRpt_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationTransactionRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @EvaluationTransactionSeqID		INT					DECLARE @EvaluationTransactionStatusID	VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)			DECLARE @EvaluationTransactionDate		DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate					INT

	DECLARE @TotalActualRent				DECIMAL(18,6)		DECLARE @TotalRentEvaluations			DECIMAL(18,6)
	DECLARE @MaintenanceProposalAmount		DECIMAL(18,6)		DECLARE @EvaluationNetTotal				DECIMAL(18,6)
	DECLARE @PropertyAmountAfterCompletion	DECIMAL(18,6)		
	DECLARE @IsPropertyNeedsMaintenance		BIT
	DECLARE	@TransCount						INT

	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code								= Code							,
			@EvaluationTransactionStatusID		= EvaluationTransactionStatusID	,
			@EvaluationTransactionDate			= EvaluationTransactionDate		,
			@CurrencyID							= CurrencyID					,
			@IsPropertyNeedsMaintenance			= IsPropertyNeedsMaintenance	,
			@MaintenanceProposalAmount			= MaintenanceProposalAmount		
		FROM REsEvEvaluationTransactions
	WHERE ID = @ID
	



END



-- SQL_STORED_PROCEDURE REsEvEvaluationTransactions_Cancel





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationTransactions_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsEvEvaluationTransactions_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationTransactions_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @EvaluationTransactionSeqID		INT					DECLARE @EvaluationTransactionStatusID	VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)			DECLARE @EvaluationTransactionDate		DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate					INT

	DECLARE @TotalActualRent				DECIMAL(18,6)		DECLARE @TotalRentEvaluations			DECIMAL(18,6)
	DECLARE @MaintenanceProposalAmount		DECIMAL(18,6)		DECLARE @EvaluationNetTotal				DECIMAL(18,6)
	DECLARE @PropertyAmountAfterCompletion	DECIMAL(18,6)		
	DECLARE @IsPropertyNeedsMaintenance		BIT
	DECLARE	@TransCount						INT

	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code								= Code							,
			@EvaluationTransactionStatusID		= EvaluationTransactionStatusID	,
			@EvaluationTransactionDate			= EvaluationTransactionDate		,
			@CurrencyID							= CurrencyID					,
			@IsPropertyNeedsMaintenance			= IsPropertyNeedsMaintenance	,
			@MaintenanceProposalAmount			= MaintenanceProposalAmount		
		FROM REsEvEvaluationTransactions
	WHERE ID = @ID
	
	IF(@EvaluationTransactionStatusID = 'Created') 
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @EvaluationTransactionSeqID	= EvaluationTransactionSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @EvaluationTransactionSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Evaluation Transaction ID Sequence Is Not Defined In The Real State Parameter' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم حركات التقييم غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@EvaluationTransactionSeqID			, 
													@CompanyID				, @EvaluationTransactionDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsEvEvaluationTransactions
				SET Code			= @Code
			WHERE ID = @ID
		
		END
		
	END	

	--############# Currency #################
	BEGIN
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = ' Currency IS NULL ' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = ' Main Currency IS NULL ' 
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @EvaluationTransactionDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			IF @LanguageID = 1
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE REsEvEvaluationTransactions
			SET CurrencyID			= @CurrencyID		,
				MainCurrencyID		= @MainCurrencyID	,
				ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################

	SET @TransCount = 0

	SELECT	@TransCount				= COUNT(ID)							,	
			@TotalActualRent		= SUM(ISNULL(ActualRent	 , 0))		,
			@TotalRentEvaluations	= SUM(ISNULL(RentEvaluations , 0))	
		FROM REsEvEvaluationTransactionRentDetails
	WHERE EvaluationTransactionID = @ID

	IF @TransCount > 0
	BEGIN

		SET @TotalActualRent				= DBO.Currency_GetRoundedValue(@TotalActualRent, @CurrencyID, -1)

		SET @TotalRentEvaluations			= DBO.Currency_GetRoundedValue(@TotalRentEvaluations, @CurrencyID, -1)

		UPDATE REsEvEvaluationTransactions
			SET TotalActualRent			= @TotalActualRent	,
				TotalRentEvaluations	= @TotalRentEvaluations
		WHERE ID = @ID
	END

	SET @TransCount = 0

	SELECT	@TransCount				= COUNT(ID)							,	
			@EvaluationNetTotal		= SUM(ISNULL(TotalAmount	 , 0))
		FROM REsEvEvaluationTransactionEvaluations
	WHERE EvaluationTransactionID = @ID

	IF @TransCount > 0
	BEGIN

		SET @EvaluationNetTotal				= DBO.Currency_GetRoundedValue(@EvaluationNetTotal, @CurrencyID, -1)

		UPDATE REsEvEvaluationTransactions
			SET EvaluationNetTotal			= @EvaluationNetTotal
		WHERE ID = @ID
	END

	IF ISNULL(@IsPropertyNeedsMaintenance ,0) = 1
	BEGIN

		SET @MaintenanceProposalAmount		= DBO.Currency_GetRoundedValue(@MaintenanceProposalAmount, @CurrencyID, -1)

		UPDATE REsEvEvaluationTransactions
			SET TotalMaintenanceAmount		= @MaintenanceProposalAmount
		WHERE ID = @ID
	END

END



-- SQL_STORED_PROCEDURE REsEvEvaluationTransactions_Delete

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsEvEvaluationTransactions_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsEvEvaluationTransactions_FinalApprove





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationTransactions_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @EvaluationTransactionID			INT				DECLARE @Code							VARCHAR(50)
	DECLARE @EvaluationTransactionStatusID		VARCHAR(50)		DECLARE @EvaluationTransactionDate		DATE

	DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@EvaluationTransactionID			= ID				,  
			@Code								= Code				,
			@EvaluationTransactionStatusID		= EvaluationTransactionStatusID	,
			@EvaluationTransactionDate			= EvaluationTransactionDate		
		FROM REsEvEvaluationTransactions
	WHERE ID = @ID

	IF @EvaluationTransactionStatusID = 'Created'
	BEGIN

		-- Update REsEvaluatorsContracts
		UPDATE REsEvEvaluationTransactions
			SET EvaluationTransactionStatusID	= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()		
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END




-- SQL_STORED_PROCEDURE REsEvEvaluationTransactions_FirstApprove




-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationTransactions_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @StatusID							VARCHAR(250)		DECLARE @ProposalDate						VARCHAR(250)
	DECLARE @TargetPeriodYearID					VARCHAR(10)			DECLARE @SalesDivisionID					VARCHAR(500)
	DECLARE @SalesManID							INT					DECLARE @SalesCommisionConditionID			INT		
	DECLARE @ErrorMessage		VARCHAR(250)

	--SELECT @StatusID			= StatusID					, @ProposalDate				= ProposalDate		,
	--		@TargetPeriodYearID = TargetPeriodYearID		, @SalesDivisionID			= SalesDivisionID	, 
	--		@SalesManID			 = SalesManID				, @SalesCommisionConditionID = ConditionID
	--	FROM SalesCommisionProposals 
	--WHERE ID = @ID

	--IF @StatusID = 'Distributed'
	--BEGIN
					
	--	UPDATE SalesCommisionProposals 
	--			SET StatusID = 'Requested'
	--		WHERE ID = @ID
	--END
	--ELSE
	--BEGIN
	--	IF @LanguageID = 1
	--			SET @ErrorMessage = 'Status Should Be Distributed'
	--		ELSE IF @LanguageID = 2
	--			SET @ErrorMessage = 'الحاله يجب ان تكون موزعه' 
				
	--		RAISERROR(@ErrorMessage , 18 , 1)
	--		RETURN
	--END
			
END




-- SQL_STORED_PROCEDURE REsEvEvaluationTransactions_Validate





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluationTransactions_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsEvEvaluatorContracts_Cancel





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluatorContracts_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsEvEvaluatorContracts_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluatorContracts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @EvaluatorContractsSeqID		INT						DECLARE @EvaluatorContractsStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @EvaluatorContractsDate			DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate						INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code									= Code							,
			@EvaluatorContractsStatusID				= EvaluatorContractStatusID		,
			@EvaluatorContractsDate					= EvaluatorContractDate		
		FROM REsEvEvaluatorContracts
	WHERE ID = @ID
	
	IF(@EvaluatorContractsStatusID = 'Created') 
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @EvaluatorContractsSeqID	= EvaluatorContractSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @EvaluatorContractsSeqID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Evaluator Contract ID Sequence Is Not Defined In The Real State Parameter' 
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد المقيم غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN
			END
			
			EXECUTE SysSequences_GenerateSequence	@EvaluatorContractsSeqID			, 
													@CompanyID				, @EvaluatorContractsDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsEvEvaluatorContracts
				SET Code			= @Code
			WHERE ID = @ID
		
		END
		
	END	

END



-- SQL_STORED_PROCEDURE REsEvEvaluatorContracts_Delete

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsEvEvaluatorContracts_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsEvEvaluatorContracts_FinalApprove





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluatorContracts_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @EvaluatorContractID			INT				DECLARE @Code							VARCHAR(50)
	DECLARE @EvaluatorContractStatusID		VARCHAR(50)		DECLARE @EvaluatorContractDate			DATE

	DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@EvaluatorContractID				= ID				,  
			@Code								= Code				,
			@EvaluatorContractStatusID			= EvaluatorContractStatusID	,
			@EvaluatorContractDate				= EvaluatorContractDate		
		FROM REsEvEvaluatorContracts
	WHERE ID = @ID

	IF @EvaluatorContractStatusID = 'Created'
	BEGIN

		-- Update REsEvaluatorsContracts
		UPDATE REsEvEvaluatorContracts
			SET EvaluatorContractStatusID	= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()		
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END




-- SQL_STORED_PROCEDURE REsEvEvaluatorContracts_FirstApprove




-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluatorContracts_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @StatusID							VARCHAR(250)		DECLARE @ProposalDate						VARCHAR(250)
	DECLARE @TargetPeriodYearID					VARCHAR(10)			DECLARE @SalesDivisionID					VARCHAR(500)
	DECLARE @SalesManID							INT					DECLARE @SalesCommisionConditionID			INT		
	DECLARE @ErrorMessage		VARCHAR(250)

	--SELECT @StatusID			= StatusID					, @ProposalDate				= ProposalDate		,
	--		@TargetPeriodYearID = TargetPeriodYearID		, @SalesDivisionID			= SalesDivisionID	, 
	--		@SalesManID			 = SalesManID				, @SalesCommisionConditionID = ConditionID
	--	FROM SalesCommisionProposals 
	--WHERE ID = @ID

	--IF @StatusID = 'Distributed'
	--BEGIN
					
	--	UPDATE SalesCommisionProposals 
	--			SET StatusID = 'Requested'
	--		WHERE ID = @ID
	--END
	--ELSE
	--BEGIN
	--	IF @LanguageID = 1
	--			SET @ErrorMessage = 'Status Should Be Distributed'
	--		ELSE IF @LanguageID = 2
	--			SET @ErrorMessage = 'الحاله يجب ان تكون موزعه' 
				
	--		RAISERROR(@ErrorMessage , 18 , 1)
	--		RETURN
	--END
			
END




-- SQL_STORED_PROCEDURE REsEvEvaluatorContracts_Reject





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluatorContracts_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @EvaluatorContractStatusID			VARCHAR(250)
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@EvaluatorContractStatusID			= EvaluatorContractStatusID					
		FROM REsEvEvaluatorContracts 
	WHERE ID = @ID

	IF @EvaluatorContractStatusID = 'Created'
	BEGIN
		UPDATE REsEvEvaluatorContracts 
				SET EvaluatorContractStatusID = 'Rejected'
		WHERE ID = @ID
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Should Be Created'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
			
END




-- SQL_STORED_PROCEDURE REsEvEvaluatorContracts_Validate





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsEvEvaluatorContracts_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsMaintenanceContracts_Cancel
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceContracts_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsMaintenanceContracts_Create







-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceContracts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @MaintenanceContractSeqID			INT				DECLARE @MaintenanceContractStatusID		VARCHAR(50)								
	DECLARE @Code								VARCHAR(50)		DECLARE @MaintenanceContractDate			DATE

	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)		DECLARE @ExchangeRate						INT
		
	DECLARE	@ErrorMessage						VARCHAR(250)			

	SELECT  @Code									= Code									,
			@MaintenanceContractStatusID	= PropertyMaintenanceContractStatusID	,
			@MaintenanceContractDate		= PropertyMaintenanceContractDate		
		FROM REsMaintenanceContracts
	WHERE ID = @ID
	
	IF(@MaintenanceContractStatusID = 'Created') 
	BEGIN
		
		IF @Code = '****'
		BEGIN

			SELECT @MaintenanceContractSeqID	= PropertyMaintenanceContractSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @MaintenanceContractSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Property Maintenance Contract Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل عقد صيانة العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@MaintenanceContractSeqID	, 
													@CompanyID					, @MaintenanceContractDate	, 
													@Code OUTPUT				, @ErrorMessage OUTPUT		, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE REsMaintenanceContracts
				SET Code			= @Code
			WHERE ID = @ID
		
		END
		
	END	


END




-- SQL_STORED_PROCEDURE REsMaintenanceContracts_Delete
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsMaintenanceContracts_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID

END




-- SQL_STORED_PROCEDURE REsMaintenanceContracts_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceContracts_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PropertyMaintenanceContractID				INT				
	DECLARE @Code										VARCHAR(50)
	DECLARE @PropertyMaintenanceContractStatusID		VARCHAR(50)		
	DECLARE @PropertyMaintenanceContractDate			DATE

	DECLARE	@ErrorMessage								VARCHAR(250)
	
	SELECT	@PropertyMaintenanceContractID			= ID									,  
			@Code									= Code									,
			@PropertyMaintenanceContractStatusID	= PropertyMaintenanceContractStatusID	,
			@PropertyMaintenanceContractDate		= PropertyMaintenanceContractDate		
		FROM REsMaintenanceContracts
	WHERE ID = @ID

	IF @PropertyMaintenanceContractStatusID = 'Requested'
	BEGIN

		-- Update REsPropertyMaintenanceContracts
		UPDATE REsMaintenanceContracts
			SET PropertyMaintenanceContractStatusID		= 'Approved'	,
				PostedUser								= @UserID		,
				PostedDate								= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsMaintenanceContracts_FirstApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceContracts_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyMaintenanceContractID				INT				
	DECLARE @Code										VARCHAR(50)
	DECLARE @PropertyMaintenanceContractStatusID		VARCHAR(50)		
	DECLARE @PropertyMaintenanceContractDate			DATE

	DECLARE	@ErrorMessage								VARCHAR(250)
	
	SELECT	@PropertyMaintenanceContractID			= ID									,  
			@Code									= Code									,
			@PropertyMaintenanceContractStatusID	= PropertyMaintenanceContractStatusID	,
			@PropertyMaintenanceContractDate		= PropertyMaintenanceContractDate		
		FROM REsMaintenanceContracts
	WHERE ID = @ID

	IF @PropertyMaintenanceContractStatusID = 'Created'
	BEGIN

		-- Update REsPropertyMaintenanceContracts
		UPDATE REsMaintenanceContracts
			SET PropertyMaintenanceContractStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsMaintenanceContracts_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceContracts_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyMaintenanceContractStatusID	VARCHAR(250)
	DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@PropertyMaintenanceContractStatusID	= PropertyMaintenanceContractStatusID					
		FROM REsMaintenanceContracts 
	WHERE ID = @ID

	IF @PropertyMaintenanceContractStatusID = 'Created'
	BEGIN

		UPDATE REsMaintenanceContracts 
			SET PropertyMaintenanceContractStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsMaintenanceContracts_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceContracts_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyMaintenanceContractStatusID	VARCHAR(250)
	DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@PropertyMaintenanceContractStatusID	= PropertyMaintenanceContractStatusID					
		FROM REsMaintenanceContracts 
	WHERE ID = @ID

	IF @PropertyMaintenanceContractStatusID = 'Requested'
	BEGIN

		UPDATE REsMaintenanceContracts 
			SET PropertyMaintenanceContractStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsMaintenanceContracts_Validate
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceContracts_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsMaintenanceRequest_Cancel
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceRequest_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsMaintenanceRequest_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceRequest_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @PropertyMaintenanceRequestSeqID	INT				DECLARE @PropertyMaintenanceRequestStatusID		VARCHAR(50)								
	DECLARE @Code								VARCHAR(50)		DECLARE @PropertyMaintenanceRequestDate			DATE

	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)		DECLARE @ExchangeRate							INT
		
	DECLARE	@ErrorMessage						VARCHAR(250)			

	SELECT  @Code									= Code									,
			@PropertyMaintenanceRequestStatusID		= PropertyMaintenanceRequestStatusID	,
			@PropertyMaintenanceRequestDate			= PropertyMaintenanceRequestDate		
		FROM REsMaintenanceRequest
	WHERE ID = @ID
	
	IF(@PropertyMaintenanceRequestStatusID = 'Created') 
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @PropertyMaintenanceRequestSeqID	= PropertyMaintenanceRequestSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyMaintenanceRequestSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property Maintenance Request Sequence Is Not Defined In The Real State Parameter' 

				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل طلب صيانة العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@PropertyMaintenanceRequestSeqID	, 
													@CompanyID							, @PropertyMaintenanceRequestDate	, 
													@Code OUTPUT						, @ErrorMessage OUTPUT				, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE REsMaintenanceRequest
				SET Code			= @Code
			WHERE ID = @ID

		END

	END	

END




-- SQL_STORED_PROCEDURE REsMaintenanceRequest_Delete


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsMaintenanceRequest_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsMaintenanceRequest_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceRequest_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PropertyMaintenanceRequestID				INT				
	DECLARE @Code										VARCHAR(50)
	DECLARE @PropertyMaintenanceRequestStatusID			VARCHAR(50)		
	DECLARE @PropertyMaintenanceRequestDate				DATE

	DECLARE	@ErrorMessage								VARCHAR(250)
	
	SELECT	@PropertyMaintenanceRequestID			= ID									,  
			@Code									= Code									,
			@PropertyMaintenanceRequestStatusID		= PropertyMaintenanceRequestStatusID	,
			@PropertyMaintenanceRequestDate			= PropertyMaintenanceRequestDate	
		FROM REsMaintenanceRequest
	WHERE ID = @ID

	IF @PropertyMaintenanceRequestStatusID = 'Requested'
	BEGIN

		-- Update REsPropertyMaintenanceRequest
		UPDATE REsMaintenanceRequest
			SET PropertyMaintenanceRequestStatusID		= 'Approved'	,
				PostedUser								= @UserID		,
				PostedDate								= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsMaintenanceRequest_FirstApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceRequest_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PropertyMaintenanceRequestID				INT				
	DECLARE @Code										VARCHAR(50)
	DECLARE @PropertyMaintenanceRequestStatusID			VARCHAR(50)		
	DECLARE @PropertyMaintenanceRequestDate				DATE

	DECLARE	@ErrorMessage								VARCHAR(250)
	
	SELECT	@PropertyMaintenanceRequestID			= ID									,  
			@Code									= Code									,
			@PropertyMaintenanceRequestStatusID		= PropertyMaintenanceRequestStatusID	,
			@PropertyMaintenanceRequestDate			= PropertyMaintenanceRequestDate	
		FROM REsMaintenanceRequest
	WHERE ID = @ID

	IF @PropertyMaintenanceRequestStatusID = 'Created'
	BEGIN

		-- Update REsPropertyMaintenanceRequest
		UPDATE REsMaintenanceRequest
			SET PropertyMaintenanceRequestStatusID = 'Requested'	
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsMaintenanceRequest_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceRequest_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyMaintenanceRequestStatusID		VARCHAR(250)
	DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@PropertyMaintenanceRequestStatusID = PropertyMaintenanceRequestStatusID					
		FROM REsMaintenanceRequest 
	WHERE ID = @ID

	IF @PropertyMaintenanceRequestStatusID = 'Created'
	BEGIN

		UPDATE REsMaintenanceRequest 
			SET PropertyMaintenanceRequestStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsMaintenanceRequest_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceRequest_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyMaintenanceRequestStatusID		VARCHAR(250)
	DECLARE @ErrorMessage							VARCHAR(250)

	SELECT	@PropertyMaintenanceRequestStatusID = PropertyMaintenanceRequestStatusID					
		FROM REsMaintenanceRequest 
	WHERE ID = @ID

	IF @PropertyMaintenanceRequestStatusID = 'Requested'
	BEGIN

		UPDATE REsMaintenanceRequest 
			SET PropertyMaintenanceRequestStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsMaintenanceRequest_Validate
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsMaintenanceRequest_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsOwnersContractInvoices_Clear
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractInvoices_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @ContractInvoiceStatusID	VARCHAR(50)								
		
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT @ContractInvoiceStatusID	= OwnerContractInvoiceStatusID	
		FROM REsOwnersContractInvoices
	WHERE ID = @ID 

	IF @ContractInvoiceStatusID = 'Fetched'
	BEGIN

		DELETE FROM REsOwnersContractInvoiceTrans
			WHERE OwnerContractInvoiceID = @ID

		UPDATE REsOwnersContractInvoices
			SET OwnerContractInvoiceStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Fetched  '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون جلب ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractInvoices_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractInvoices_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @OwnersContractsSeqID			INT						DECLARE @ContractInvoiceStatusID			VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @OwnerContractsDate					DATE
	DECLARE @OwnerContractID				INT						DECLARE @OwnerContractTypeID				INT
	DECLARE @OwnerContractsStatusID			VARCHAR(50)				DECLARE @InvoiceNo							VARCHAR(50)	
	
	DECLARE @OwnerContractDurationID		VARCHAR(50)

	DECLARE @DescriptionEn					VARCHAR(50)				DECLARE	@DescriptionAr						VARCHAR(50)

	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @TaxAmount						DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount				DECIMAL(18,6)

	DECLARE @FromDate						DATE					DECLARE @ToDate								DATE

	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE	@PaymentAmount					DECIMAL(18,6)			DECLARE @MainCurrencyPaymentAmount			DECIMAL(18,6)

	DECLARE @PaymentMethodID				INT						DECLARE	@PaymentMethodTypeID				VARCHAR(50)
	DECLARE @PaymentAccountTypeID			VARCHAR(50)
	DECLARE @PaymentAccountCode				VARCHAR(50)				DECLARE @PaymentAccountID					INT	

	DECLARE @Amount							DECIMAL(18, 6)			DECLARE @MainCurrencyAmount					DECIMAL(18, 6)

	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @TaxGroupID							INT
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate						DECIMAL(18, 6)
		
	DECLARE @TransCount						INT						DECLARE	@AccrualTypeID						INT
	DECLARE	@TransID						INT						DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT  @Code						= Code							, @OwnerContractsDate	= OwnerContractInvoiceDate		, 
			@ContractInvoiceStatusID	= OwnerContractInvoiceStatusID	, @OwnerContractID		= OwnerContractID				, 
			@AccountTypeID				= AccountTypeID					, @AccountCode			= AccountCode					, 
			@AccountID					= AccountID						, @InvoiceNo			= InvoiceNo						,
			@DescriptionEn				= DescriptionEn					, @DescriptionAr		= DescriptionAr					,
			@AccrualTypeID				= AccrualTypeID					,
			@PaymentMethodID			= PaymentMethodID				, 
			@PaymentAccountTypeID		= PaymentAccountTypeID			, @PaymentAccountCode	= PaymentAccountCode			,
			@PaymentAccountID			= PaymentAccountID				, @PaymentAmount		= PaymentAmount					,
			@CurrencyID					= CurrencyID					, @MainCurrencyID		= MainCurrencyID				, 
			@ExchangeRate				= ExchangeRate
		FROM REsOwnersContractInvoices
	WHERE ID = @ID 

	SELECT	@OwnerContractsStatusID	= OwnerContractStatusID	,
			@OwnerContractTypeID	= OwnerContractTypeID
		FROM REsOwnersContracts 
	WHERE ID = @OwnerContractID

	--SELECT @AccrualTypeID = AccrualTypeID
	--	FROM REsOwnersContractTypes 
	--WHERE ID = @OwnerContractTypeID

	IF @ContractInvoiceStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @OwnersContractsSeqID = OwnerContractInvoiceSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @OwnersContractsSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Owner ContracT Sequence is not defined in module parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد الملاك غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1)
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@OwnersContractsSeqID	, 
													@CompanyID				, @OwnerContractsDate	, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsOwnersContractInvoices
				SET Code = @Code
			WHERE ID = @ID

		END

		IF @OwnerContractsStatusID <> 'Approved'
		BEGIN

			SET @ErrorMessage = 'Owner Contracts Status is not Approved'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Owner Contracts Status is not Approved'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @OwnerContractTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Owner Contract Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع عقد المالك غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccrualTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Accrual Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Accrual Type is not defined'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
			
		IF @AccountCode IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Account Code is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountID IS NULL
		BEGIN

			SET @ErrorMessage = 'Account ID is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
		BEGIN

			SET @ErrorMessage = 'Account Type should be Customer or Vendor'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM REsOwnersContractInvoices 
		WHERE AccountID		= @AccountID
		  AND AccountTypeID	= @AccountTypeID
		  AND InvoiceNo		= @InvoiceNo
		  AND ID			<> @ID
	
		IF ISNULL(@TransCount , 0) > 0
		BEGIN
		
			SET @ErrorMessage = ' invoice number exist before for this Account, cannot enter it twoice.' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم الفاتورة موجود من قبل لنفس الحساب ولايمكن إدخاله مرة ثانية'	
		
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE REsOwnersContractInvoices_Fetch NULL , @ID , @CompanyID , @UserID , @LanguageID

	END

	--############# Currency #################
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @OwnerContractsDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

	END
	--############# Currency #################
	
	IF (@PaymentMethodID			IS NOT NULL 
		OR @PaymentMethodTypeID		IS NOT NULL
		OR @PaymentAccountTypeID	IS NOT NULL
		OR @PaymentAccountCode		IS NOT NULL
		OR @PaymentAccountID		IS NOT NULL
		OR @PaymentAmount			> 0			)
		BEGIN
				
			IF @PaymentMethodID				IS NULL 
				OR @PaymentMethodTypeID		IS NULL
				OR @PaymentAccountTypeID	IS NULL
				OR @PaymentAccountCode		IS NULL
				OR @PaymentAccountID		IS NULL
				OR @PaymentAmount			<= 0
			BEGIN

				SET @ErrorMessage = ' Please enter the Payment Method information and Payment Amount'
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
				
			SET @MainCurrencyPaymentAmount	= @PaymentAmount * @ExchangeRate
		
		END

	UPDATE REsOwnersContractInvoiceTrans
		SET CurrencyID			= @CurrencyID		,
			MainCurrencyID		= @MainCurrencyID	,
			ExchangeRate		= @ExchangeRate		,
			TaxGroupID			= @TaxGroupID	
	WHERE OwnerContractInvoiceID = @ID

	DECLARE REsOwnersContractInvoiceTrans CURSOR FOR  
		SELECT ID
			FROM REsOwnersContractInvoiceTrans
				WHERE OwnerContractInvoiceID = @ID
		
	OPEN REsOwnersContractInvoiceTrans   
		
	FETCH NEXT FROM REsOwnersContractInvoiceTrans INTO @TransID
		
	WHILE @@FETCH_STATUS = 0   
	BEGIN
			
		EXECUTE REsOwnersContractInvoiceTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID
			
		FETCH NEXT FROM REsOwnersContractInvoiceTrans INTO @TransID
			
	END

	CLOSE REsOwnersContractInvoiceTrans   
	DEALLOCATE REsOwnersContractInvoiceTrans

	EXECUTE LedgerTaxTransactions_CreateAutomatic	'REsOwnersContractInvoices'	, @ID		, NULL			,
													NULL						, NULL		, NULL			,
													NULL						, NULL		, NULL			,
													@CompanyID					, @UserID	, @LanguageID

	SELECT  @NetTotalBeforeDiscount				= ISNULL(SUM(NetTotalBeforeDiscount)			, 0),
			@NetTotalAfterDiscount				= ISNULL(SUM(NetTotalAfterDiscount)				, 0),
			@DiscountTotal						= ISNULL(SUM(DiscountTotal)						, 0),
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(SUM(MainCurrencyNetTotalAfterDiscount)	, 0),
			@TaxAmount							= ISNULL(SUM(TaxAmount)							, 0),
			@MainCurrencyTaxAmount				= ISNULL(SUM(MainCurrencyTaxAmount)				, 0),
			@NetTotalAfterTax					= ISNULL(SUM(NetTotalAfterTax)					, 0),
			@MainCurrencyNetTotalAfterTax		= ISNULL(SUM(MainCurrencyNetTotalAfterTax)		, 0)
		FROM REsOwnersContractInvoiceTrans 
	WHERE OwnerContractInvoiceID = @ID

	SET @NetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID		, -1)

	SET @NetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount				, @CurrencyID		, -1)

	SET @DiscountTotal						= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID		, -1)

	SET @MainCurrencyNetTotalAfterDiscount	= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID	, -1)

	SET @TaxAmount							= DBO.Currency_GetRoundedValue(@TaxAmount							, @CurrencyID		, -1)

	SET @NetTotalAfterTax					= DBO.Currency_GetRoundedValue(@NetTotalAfterTax					, @CurrencyID		, -1)

	SET @PaymentAmount						= DBO.Currency_GetRoundedValue(@PaymentAmount						, @CurrencyID		, -1)

	SET @MainCurrencyTaxAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount				, @MainCurrencyID	, -1)

	SET @MainCurrencyNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax		, @MainCurrencyID	, -1)

	SET @MainCurrencyPaymentAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyPaymentAmount			, @MainCurrencyID	, -1)

	IF @PaymentAmount > @MainCurrencyNetTotalAfterTax
	BEGIN

		SET @ErrorMessage = 'Total of Payment Amount Must Be Less Than Or Equal To Net Total After Tax'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى المبلغ المدفوع لابد أن يكون أقل من أو يساوى صافى الإجمالى بعد الضريبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE REsOwnersContractInvoices
		SET --AccrualTypeID						= @AccrualTypeID					,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount			,
			DiscountTotal						= @DiscountTotal					,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount			,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount,
			TaxAmount							= @TaxAmount						,
			NetTotalAfterTax					= @NetTotalAfterTax					,
			MainCurrencyTotalTax				= @MainCurrencyTaxAmount			,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterTax		,
			MainCurrencyPaymentAmount			= @MainCurrencyPaymentAmount		,
			MainCurrencyID						= @MainCurrencyID					,
			ExchangeRate						= @ExchangeRate
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE REsOwnersContractInvoices_Fetch
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractInvoices_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @OwnersContractsSeqID			INT						DECLARE @ContractInvoiceStatusID	VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @OwnerContractsDate			DATE
	DECLARE @OwnerContractID				INT						DECLARE @OwnerContractTypeID		INT
	DECLARE @OwnerContractsStatusID			VARCHAR(50)	
	
	DECLARE @OwnerContractDurationID		VARCHAR(50)			

	DECLARE @DescriptionEn					VARCHAR(50)				DECLARE	@DescriptionAr				VARCHAR(50)

	DECLARE @FromDate						DATE					DECLARE @ToDate						DATE

	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode				VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE @Amount							DECIMAL(18, 6)			DECLARE @MainCurrencyAmount			DECIMAL(18, 6)

	DECLARE @DiscountTotal					DECIMAL(18, 6)			DECLARE @TaxAmount					DECIMAL(18, 6)
	DECLARE @RemainingAmount				DECIMAL(18, 6)			

	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @TaxGroupID					INT
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate				DECIMAL(18, 6)
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code						= Code							, @OwnerContractsDate	= OwnerContractInvoiceDate		, 
			@ContractInvoiceStatusID	= OwnerContractInvoiceStatusID	, @OwnerContractID		= OwnerContractID				, 
			@DescriptionEn				= DescriptionEn					, @DescriptionAr		= DescriptionAr					,
			@AccountTypeID				= AccountTypeID					, @AccountCode			= AccountCode					, 
			@AccountID					= AccountID						, 
			@DiscountTotal				= DiscountTotal					, @TaxAmount			= TaxAmount						, 
			@CurrencyID					= CurrencyID					, @MainCurrencyID		= MainCurrencyID				, 
			@ExchangeRate				= ExchangeRate					, 
			@TaxGroupID					= TaxGroupID
		FROM REsOwnersContractInvoices
	WHERE ID = @ID 

	SELECT	@OwnerContractsStatusID		= OwnerContractStatusID	,
			@OwnerContractTypeID		= OwnerContractTypeID
		FROM REsOwnersContracts 
	WHERE ID = @OwnerContractID

	IF @ContractInvoiceStatusID = 'Created'
	BEGIN

		INSERT INTO REsOwnersContractInvoiceTrans
			(	CompanyID						, OwnerContractInvoiceID				, OwnerContractID		, 
				AccountTypeID					, AccountCode							, AccountID				, 
				Date							, DescriptionEn							, DescriptionAr			, 
				Amount							, NetTotalBeforeDiscount				, DiscountTypeID		, DiscountPerUnit	, 
				DiscountTotal					, NetTotalAfterDiscount					, TaxGroupID			, TaxAmount			, 
				NetTotalAfterTax				, CurrencyID							, MainCurrencyID		, ExchangeRate		, 
				MainCurrencyAmount				, MainCurrencyNetTotalAfterDiscount		, MainCurrencyTaxAmount	, 
				MainCurrencyNetTotalAfterTax	, OwnerContractPeriodID					, ScheduleID			, 
				Note							, LedgerAccountID
			)
		SELECT	@CompanyID						, @ID									, OwnerContractID		, 
				AccountTypeID					, AccountCode							, AccountID				, 
				Date							, DescriptionEn							, DescriptionAr			, 
				RemainingAmount					, RemainingAmount						, NULL					, 0					, 
				0								, 0										, NULL					, 0					, 
				0								, CurrencyID							, MainCurrencyID		, ExchangeRate		, 
				MainCurrencyAmount				, 0										, 0						,	 
				0								, NULL									, ID					, 
				Note							, NULL
			FROM REsOwnersContractsSchedule
		WHERE OwnerContractID				= @OwnerContractID
		  AND CONVERT(DATE , Date	)		<= CONVERT(DATE , @OwnerContractsDate)
		  AND ISNULL(RemainingAmount ,0 )	> 0
		  AND ScheduleStatusID				<>'InActive'

		UPDATE REsOwnersContractInvoices
			SET OwnerContractInvoiceStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Created  '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractInvoices_FinalApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractInvoices_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnerContractInvoiceCode			VARCHAR(50)				DECLARE	@OwnerContractInvoiceDate			DATE
	DECLARE @ContractInvoiceStatusID			VARCHAR(50)
	
	DECLARE @OwnerContractID					INT						DECLARE @OwnerContractTypeID				INT
	DECLARE @OwnerContractsStatusID				VARCHAR(50)
	
	DECLARE @OwnerContractDurationID			VARCHAR(50)				DECLARE @OwnersContractMainTypeID			VARCHAR(50)
	DECLARE @PeriodTypeID						VARCHAR(50)				DECLARE @NumberOfPeriods					INT
	DECLARE @DurationNumber						INT						DECLARE @InstallmentNumber					INT
	DECLARE	@NumberOfInstallment				INT

	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @NetTotalAfterTax					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @TaxAmount							DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount				DECIMAL(18,6)

	DECLARE @FromDate							DATE					DECLARE @ToDate								DATE

	DECLARE @AccountTypeID						VARCHAR(50)				DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID							INT

	DECLARE	@PaymentAmount						DECIMAL(18,6)			DECLARE @MainCurrencyPaymentAmount			DECIMAL(18,6)

	DECLARE @PaymentMethodID					INT						DECLARE	@PaymentMethodTypeID				VARCHAR(50)
	DECLARE @PaymentAccountTypeID				VARCHAR(50)
	DECLARE @PaymentAccountCode					VARCHAR(50)				DECLARE @PaymentAccountID					INT	

	DECLARE @Amount								DECIMAL(18, 6)			DECLARE @MainCurrencyAmount					DECIMAL(18, 6)

	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)				DECLARE @ExchangeRate						DECIMAL(18, 6)
	
	DECLARE @DescriptionEn						VARCHAR(250)			DECLARE @DescriptionAr						VARCHAR(250)
	
	DECLARE @ExpenseLedgerAccountID				INT						DECLARE @AccrualLedgerAccountID				INT
	DECLARE @ConsiderDimSource					BIT						DECLARE @AccrualID							INT	
	DECLARE @AccrualClassificationID			INT
	DECLARE @AccrualTypeID						INT						DECLARE @PeriodEndControl					BIT
	DECLARE @FixedAmount						BIT						DECLARE @ApplyAccrualsDimension				BIT

	DECLARE @ID_Journal							INT
	DECLARE @JournalNameID						INT						DECLARE @VoucherID							VARCHAR(50)
	DECLARE @VoucherDate						DATE
	DECLARE @ReferenceDocument					VARCHAR(50)				DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						INT						DECLARE @CreatedDate						DATE
	DECLARE @Note								VARCHAR(250)

	DECLARE @ID_Journal_Trans					INT
	DECLARE @LedgerAccountID_OUT				INT						DECLARE @OffsetLedgerAccountID_OUT			INT

	DECLARE @ReferenceTableName					VARCHAR(250)			DECLARE @ReferenceTableRecordID				INT

	DECLARE @TotalAmount						DECIMAL(18, 6)			DECLARE @SettledAmount						DECIMAL(18, 6)
	DECLARE @RemainingAmount					DECIMAL(18, 6)	

	DECLARE @DimensionID						VARCHAR(50)				DECLARE @DimensionTypeID					VARCHAR(50)

	DECLARE	@ScheduleID							INT						DECLARE	@ErrorMessage						VARCHAR(250)

	SELECT  @OwnerContractInvoiceCode			= Code								, @OwnerContractInvoiceDate			= OwnerContractInvoiceDate			, 
			@ContractInvoiceStatusID			= OwnerContractInvoiceStatusID		, @OwnerContractID					= OwnerContractID					, 
			@AccountTypeID						= AccountTypeID						, @AccountCode						= AccountCode						, 
			@AccountID							= AccountID							, 
			@DescriptionEn						= DescriptionEn						, @DescriptionAr					= DescriptionAr						,
			@AccrualClassificationID			= @AccrualClassificationID			, @AccrualTypeID					= AccrualTypeID						,
			@PaymentMethodID					= PaymentMethodID					, 
			@PaymentAccountTypeID				= PaymentAccountTypeID				, @PaymentAccountCode				= PaymentAccountCode				,
			@PaymentAccountID					= PaymentAccountID					, @PaymentAmount					= PaymentAmount						,
			@NetTotalAfterDiscount				= NetTotalAfterDiscount				, @MainCurrencyNetTotalAfterDiscount= MainCurrencyNetTotalAfterDiscount ,
			@NetTotalAfterTax					= NetTotalAfterTax					, @MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax		,
			@CurrencyID							= CurrencyID						, @MainCurrencyID					= MainCurrencyID					, 
			@ExchangeRate						= ExchangeRate
		FROM REsOwnersContractInvoices
	WHERE ID = @ID 

	SELECT	@OwnerContractDurationID	= OwnerContractDurationID	,
			@DurationNumber				= DurationNumber			, 
			@InstallmentNumber			= InstallmentNumber			,
			@OwnerContractsStatusID		= OwnerContractStatusID		,
			@OwnerContractTypeID		= OwnerContractTypeID
		FROM REsOwnersContracts 
	WHERE ID = @OwnerContractID

	SELECT @OwnersContractMainTypeID = OwnersContractMainTypeID 
		FROM REsOwnersContractTypes 
	WHERE ID = @OwnerContractTypeID

	IF @ContractInvoiceStatusID = 'Requested'
	BEGIN
		
		IF @OwnerContractsStatusID <> 'Approved'
		BEGIN

			SET @ErrorMessage = 'Owner Contracts Status is not Approved'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Owner Contracts Status is not Approved'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @OwnerContractTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Owner Contract Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع عقد المالك غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @OwnersContractMainTypeID = 'Management'
		BEGIN

			SET @ErrorMessage = 'Not Supported when Owners Contract Main Type is Management'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'Not Supported when Owners Contract Main Type is Management'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN


		END

		ELSE IF @OwnersContractMainTypeID = 'Renting'
		BEGIN

			IF @AccountTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account type is not defined'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountCode IS NULL
			BEGIN
					
				SET @ErrorMessage = 'Account Code is not defined'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account ID is not defined'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
			BEGIN

				SET @ErrorMessage = 'Account Type must be Customer or Vendor'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			SELECT	@AccrualClassificationID	= AccrualClassificationID		, 
					--@AccrualTypeID				= AccrualTypeID					,
					@ConsiderDimSource			= ISNULL(ConsiderDimSource , 0)	,
					@AccrualLedgerAccountID		= AccrualLedgerAccountID		,
					@ExpenseLedgerAccountID		= LedgerAccountID				,
					@JournalNameID				= JournalNameID
				FROM REsOwnersContractTypes
			WHERE ID = @OwnerContractTypeID

			-- ### ### ### Create Journal ### ### ### START
			BEGIN

				IF @JournalNameID IS NULL
				BEGIN
				
					SET @ErrorMessage = 'Journal Name ID IS NULL'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'اسم دفتر القيد فارغ'
			
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @VoucherID				= @OwnerContractInvoiceCode
				SET @VoucherDate			= @OwnerContractInvoiceDate

				SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
				SET @CreatedUser			= @UserID
				SET @CreatedDate			= GETDATE()

				SET @ReferenceTableName		= 'REsOwnersContracts'
				SET @ReferenceTableRecordID	= @ID

				EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @VoucherDate				, 
														@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
														@DescriptionAr		, @DescriptionEn			, @CurrencyID	,
														@ReferenceDocument	, @ReferenceDate			, 
														@ReferenceTableName	, @ReferenceTableRecordID	,
														@CreatedUser		, @CreatedDate				,
														@CompanyID			, @UserID					, @LanguageID	,
														@Note				, @ErrorMessage OUTPUT

			END
			-- ### ### ### Create Journal ### ### ### END
		
			-- ### ### ### CREATE JOURNAL TRANS -- Credit ### ### ### --Start
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW 	@ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans	OUTPUT		, 0										,
																		@AccountTypeID					, @AccountID							,
																		0								, @NetTotalAfterTax						,
																		0								, @MainCurrencyNetTotalAfterTax			,
																		@CurrencyID						, @ExchangeRate							,
																		NULL							, NULL									,
																		NULL							,
																		@DescriptionEn					, @DescriptionAr						,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		NULL							, NULL									,
																		NULL							,
																		0								, 0										,
																		NULL							,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		@ReferenceTableName				, @ReferenceTableRecordID				,
																		@Note							,
																		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																		@CompanyID						, @UserID								,
																		@LanguageID						, @ErrorMessage					OUTPUT
									
				IF @AccountTypeID = 'Vendor'
				BEGIN

					EXECUTE AccountJournalTransDetails_CreateAutomatic 	1						, @ID_Journal							,				
																		0						, @NetTotalAfterTax						,
																		0						, @MainCurrencyNetTotalAfterTax			,
																		NULL					, @ExchangeRate							,
																		@ID_Journal_Trans		, 								
																		@ReferenceTableName		, @ReferenceTableRecordID				,
																		'Journal Trans'			, @ReferenceTableRecordID				,
																		NULL					,
																		0						, ''									,
																		0						, NULL									,
																		NULL					,
																		0						, @CompanyID							,
																		@UserID					, @LanguageID

				END

			END
			-- ### ### ### CREATE JOURNAL TRANS -- Credit ### ### ### --End

			-- ### ### ### CREATE JOURNAL TRANS -- Debit ### ### ### --Start
			BEGIN
					
				IF @ExpenseLedgerAccountID IS NULL
				BEGIN

					SET @ErrorMessage = 'Expense Ledger Account is not defind in Owner Contract Type : ' + @OwnersContractMainTypeID
						
					IF @LanguageID = 2
						SET @ErrorMessage = 'حساب المصاريف المالي غير معرف في نوع عقد المالك :  ' + @OwnersContractMainTypeID

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				--IF ISNULL(@CreateAccruals,0) = 0
				IF @AccrualTypeID IS NULL
				BEGIN
						
					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW  	@ID_Journal							, @VoucherID							,
																			@ID_Journal_Trans	OUTPUT			, 0										,
																			'Ledger'							, @ExpenseLedgerAccountID				,
																			@NetTotalAfterDiscount				, 0										,
																			@MainCurrencyNetTotalAfterDiscount	, 0										,
																			@CurrencyID							, @ExchangeRate							,
																			NULL								, NULL									,
																			NULL								,
																			@DescriptionEn						, @DescriptionAr						,
																			NULL								, NULL									,
																			NULL								, NULL									,
																			NULL								,
																			NULL								, NULL									,
																			NULL								,
																			0									, 0										,
																			NULL								,
																			NULL								, NULL									,
																			NULL								, NULL									,
																			NULL								, NULL									,
																			NULL								, NULL									,
																			NULL								,
																			@ReferenceTableName					, @ReferenceTableRecordID				,
																			@Note								,
																			@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT	,
																			@CompanyID							, @UserID								,
																			@LanguageID							, @ErrorMessage					OUTPUT
				
				END
			--	ELSE IF ISNULL(@CreateAccruals,0) = 1
				ELSE IF @AccrualTypeID IS NOT NULL
				BEGIN

					IF @AccrualLedgerAccountID IS NULL
					BEGIN
				
						SET @ErrorMessage = 'Accrual Ledger Account is not defind in Owner Contract Type : ' + @OwnersContractMainTypeID
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'حساب المستحقات المالي غير معرف في نوع عقد المالك :  ' + @OwnersContractMainTypeID

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					SELECT	@PeriodTypeID			= PeriodTypeID							,  
							@NumberOfPeriods		= ISNULL(NumberOfPeriods		, 0)	,
							@PeriodEndControl		= ISNULL(PeriodEndControl		, 0)	, 
							@FixedAmount 			= ISNULL(FixedAmount			, 0)	,
							@ApplyAccrualsDimension	= ISNULL(ApplyAccrualsDimension , 0)
						FROM AccountAccrualTypes
					WHERE ID = @AccrualTypeID

					SELECT	@FromDate	= MIN(Date)	,
							@ToDate		= MAX(Date)
						FROM REsOwnersContractInvoiceTrans
					WHERE OwnerContractInvoiceID = @ID

					--SET @FromDate = @VoucherDate

					IF @PeriodTypeID IS NULL
					--@OwnerContractDurationID IS NULL
					BEGIN

						SET @ErrorMessage = 'Period Type is not defind'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'نوع الفترات غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @PeriodTypeID NOT IN ('Monthly','Yearly' )
					--@OwnerContractDurationID = 'Day'
					BEGIN
						
						SET @ErrorMessage = 'Owner Contract Duration Should be Monthly or Yearly  '
						
						IF @LanguageID = 2
							SET @ErrorMessage =  'Owner Contract Duration Should be Monthly or Yearly  '

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
					
					ELSE IF @PeriodTypeID = 'Monthly'
						--@OwnerContractDurationID = 'Month'
					BEGIN

					--	SET @NumberOfPeriods	= (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @InstallmentNumber )				
						SET @ToDate	= DATEADD(MONTH , @NumberOfPeriods , @FromDate)

					END
					ELSE IF @PeriodTypeID = 'Yearly'
						--@OwnerContractDurationID = 'Year'
					BEGIN

					--	SET @NumberOfPeriods	= (@DurationNumber * 12  / @InstallmentNumber )
						SET @ToDate	= DATEADD(YEAR , @NumberOfPeriods , @FromDate)

					END

					SET @ToDate = DATEADD(DAY , -1 , @ToDate)

					IF ISNULL(@NumberOfPeriods,0) <= 0
					BEGIN

						SET @ErrorMessage = 'Number Of Periods must be greater than zero'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'يجب أن يكون عدد الفترات أكبر من الصفر'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @FromDate IS NULL OR @ToDate IS NULL
					BEGIN

						SET @ErrorMessage = 'Contract Start Date or End Date is not defind'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'تاريخ بداية العقد او النهاية غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans	OUTPUT		, 0										,
																		'Ledger'						, @AccrualLedgerAccountID				,
																		@NetTotalAfterDiscount			, 0										,
																		@NetTotalAfterDiscount			, 0										,
																		@CurrencyID						, @ExchangeRate							,
																		NULL							, NULL									,
																		NULL							,
																		@DescriptionEn					, @DescriptionAr						,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		NULL							, NULL									,
																		NULL							,
																		0								, 0										,
																		NULL							,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		@ReferenceTableName				, @ReferenceTableRecordID				,
																		@Note							,
																		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																		@CompanyID						, @UserID								,
																		@LanguageID						, @ErrorMessage					OUTPUT

					EXECUTE	AccountAccruals_CreateAutomatic @AccrualID		OUTPUT			,
															@FromDate						, @ToDate					,
															'Ledger'						, NULL						,
															@ExpenseLedgerAccountID			,
															@DescriptionAr					, @DescriptionEn			,
															'Ledger'						, NULL						,
															@AccrualLedgerAccountID			,
															0								, @PeriodTypeID				,
															@NumberOfPeriods				,
															0								, @FixedAmount				,
															@NetTotalAfterDiscount			, 0							,
															@CurrencyID						, @ExchangeRate				,
															NULL							, NULL						,
															@AccrualClassificationID		, NULL						,
															NULL							, NULL						,
															@AccrualTypeID					, NULL						,
															NULL							, NULL						,
															@PeriodEndControl				,
															NULL							, NULL						,
															NULL							, NULL						,
															@ReferenceTableName				, @ReferenceTableRecordID	,
															@CompanyID						, @Note						,
															@CompanyID						, @UserID					,
															@LanguageID						, @ErrorMessage	OUTPUT
					
					IF @ApplyAccrualsDimension = 1
					BEGIN
						
						SET @DimensionTypeID = 'PropertyID'
						
						INSERT INTO AccountAccrualDimSources
							(	CompanyID								, AccrualID						, Active				,
								DimensionTypeID							, DimensionCode					, DimensionID			,
								DescriptionEn							, DescriptionAr					,
								PercentageValue							, AmountValue					, ConsiderDimSource		)
						SELECT	@CompanyID								, @AccrualID					, 1						,
								@DimensionTypeID						, P.Code						, P.ID					,
								DescriptionEn							, DescriptionAr					,
								ISNULL(OCP.AllocationPercentage	, 0 )	, ISNULL(AllocationAmount , 0 )	, @ConsiderDimSource
							FROM REsOwnersContractProperties OCP
									INNER JOIN REsProperties P ON OCP.PropertyID = P.ID
						WHERE OCP.OwnerContractID = @OwnerContractID

					END

					EXECUTE AccountAccruals_Create		NULL , @AccrualID , @CompanyID , @UserID , @LanguageID
					EXECUTE AccountAccruals_CreateLines	NULL , @AccrualID , @CompanyID , @UserID , @LanguageID
					EXECUTE AccountAccruals_Approve		NULL , @AccrualID , @CompanyID , @UserID , @LanguageID

				END

			END
	
			-- ### ### ### CREATE JOURNAL TRANS -- Debit ### ### ### --End
	
			DECLARE REsOwnersContractInvoiceTrans CURSOR FOR  
				SELECT ScheduleID , Amount
						FROM REsOwnersContractInvoiceTrans
							WHERE OwnerContractInvoiceID = @ID

			OPEN REsOwnersContractInvoiceTrans   

			FETCH NEXT FROM REsOwnersContractInvoiceTrans INTO @ScheduleID , @NetTotalAfterDiscount

			WHILE @@FETCH_STATUS = 0   
			BEGIN

				UPDATE REsOwnersContractsSchedule
					SET SettledAmount		= ISNULL(SettledAmount , 0 ) + ISNULL(@NetTotalAfterDiscount , 0 )	,
						ScheduleStatusID	= 'Invoiced'
				WHERE ID = @ScheduleID

				UPDATE REsOwnersContractsSchedule
					SET RemainingAmount	= ISNULL(Amount , 0 ) - ISNULL(SettledAmount , 0 )
				WHERE ID = @ScheduleID

				FETCH NEXT FROM REsOwnersContractInvoiceTrans INTO @ScheduleID , @NetTotalAfterDiscount

			END

			CLOSE REsOwnersContractInvoiceTrans
			DEALLOCATE REsOwnersContractInvoiceTrans

			SET @TotalAmount		= 0
			SET @SettledAmount		= 0
			SET @RemainingAmount	= 0

			SELECT	@TotalAmount		= ISNULL(SUM(Amount				) , 0 )	,
					@SettledAmount		= ISNULL(SUM(SettledAmount		) , 0 )	,
					@RemainingAmount	= ISNULL(SUM(RemainingAmount	) , 0 )
				FROM REsOwnersContractsSchedule 
			WHERE OwnerContractID	= @OwnerContractID
			  AND RenewID			IS NULL

			UPDATE REsOwnersContracts	
				SET Amount			= @TotalAmount		,
					SettledAmount	= @SettledAmount	,
					RemainingAmount	= @RemainingAmount
			WHERE ID = @OwnerContractID

			SET @TotalAmount		= 0
			SET @SettledAmount		= 0
			SET @RemainingAmount	= 0

			SELECT	@TotalAmount		= ISNULL(SUM(Amount				) , 0 )	,
					@SettledAmount		= ISNULL(SUM(SettledAmount		) , 0 )	,
					@RemainingAmount	= ISNULL(SUM(RemainingAmount	) , 0 )
				FROM REsOwnersContractsSchedule 
			WHERE OwnerContractID	= @OwnerContractID

			UPDATE REsOwnersContracts	
				SET TotalAmount				= @TotalAmount		,
					TotalSettledAmount		= @SettledAmount	,
					TotalRemainingAmount	= @RemainingAmount
			WHERE ID = @OwnerContractID

			EXECUTE LedgerTaxTransactions_PostAutomatic	'REsOwnersContractInvoices'	, @ID		,  @ID_Journal	, 
														@VoucherID					, 'Posted'	, 
														NULL						, NULL		, NULL			,
														NULL						, NULL		, NULL			,
														@CompanyID					, @UserID	, @LanguageID 
			
			IF @ID_Journal IS NOT NULL
				EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
													@CompanyID	, @UserID		, @LanguageID
			
			UPDATE REsOwnersContractInvoices
				SET OwnerContractInvoiceStatusID	= 'Approved'		,
					LedgerVoucherID					= @VoucherID		,
					AccrualID						= @AccrualID		,
					PostedUser						= @UserID			,
					PostedDate						= GETDATE()
			WHERE ID = @ID

		END
		
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractInvoices_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractInvoices_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @ContractInvoiceStatusID	VARCHAR(50)
		
	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT @ContractInvoiceStatusID	= OwnerContractInvoiceStatusID	
		FROM REsOwnersContractInvoices
	WHERE ID = @ID

	IF @ContractInvoiceStatusID = 'Fetched'
	BEGIN

		UPDATE REsOwnersContractInvoices
			SET OwnerContractInvoiceStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Fetched  '

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون جلب ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractInvoices_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractInvoices_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @ContractInvoiceStatusID	VARCHAR(50)								
		
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT @ContractInvoiceStatusID	= OwnerContractInvoiceStatusID	
		FROM REsOwnersContractInvoices
	WHERE ID = @ID 

	IF @ContractInvoiceStatusID IN('Fetched', 'Created')
	BEGIN

		DELETE FROM REsOwnersContractInvoiceTrans
			WHERE OwnerContractInvoiceID = @ID

		UPDATE REsOwnersContractInvoices
			SET OwnerContractInvoiceStatusID = 'Rejected'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Fetched or created '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون جلب او منشأة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractInvoices_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractInvoices_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @ContractInvoiceStatusID	VARCHAR(50)
		
	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT @ContractInvoiceStatusID	= OwnerContractInvoiceStatusID	
		FROM REsOwnersContractInvoices
	WHERE ID = @ID

	IF @ContractInvoiceStatusID = 'Requested'
	BEGIN

		UPDATE REsOwnersContractInvoices
			SET OwnerContractInvoiceStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractInvoiceTrans_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractInvoiceTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@PropertyInvoiceID					INT						DECLARE	@TransCompanyID						INT
	DECLARE	@Amount								DECIMAL(18,6)
	
	DECLARE @DiscountTypeID						INT
	DECLARE	@ManualDiscount						BIT						DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE @DiscountPerUnit					DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)			
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			
	DECLARE @DiscountPercentage					DECIMAL(18,6)	
	
	DECLARE @CurrencyID							VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyAmount					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)	
	
	DECLARE	@DimensionID						INT	
	DECLARE	@EmpID_Dim							INT
	DECLARE	@OrgID_Dim							INT						DECLARE	@OrgCategoryID_Dim					VARCHAR(50)
	DECLARE	@ProjectID_Dim						INT						DECLARE	@FAID_Dim							INT
	
	DECLARE @ErrorMessage						VARCHAR(250)			DECLARE @TransCount							INT
	
	SELECT	@Amount						= Amount							,
			@DiscountTypeID				= DiscountTypeID					,
			@DiscountPerUnit			= ISNULL(DiscountPerUnit	, 0)	,
			@DiscountTotal				= ISNULL(DiscountTotal		, 0)	, 
			@CurrencyID					= CurrencyID						,
			@MainCurrencyID				= MainCurrencyID					,
			@ExchangeRate				= ExchangeRate
		FROM REsOwnersContractInvoiceTrans 
	WHERE ID = @ID

	-- ### ### Discount ### ### --

	--Discount Types
	SELECT	@ManualDiscount						= ISNULL(Manual				, 0	)	,
			@DiscountPercentage_DiscountType	= ISNULL(DiscountPercentage , 0 )
		FROM CustDiscountTypes
	WHERE ID = @DiscountTypeID

	IF @ManualDiscount = 0
	BEGIN
		
		SET @DiscountPercentage = @DiscountPercentage_DiscountType
		SET @DiscountPerUnit	= 0
		SET @DiscountTotal		= 0

	END

	IF @Amount <= 0
	BEGIN
		
		SET @Amount				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0

	END
	
	SET @NetTotalBeforeDiscount	= @Amount
	
	IF @DiscountTotal > 0
	BEGIN
		SET @DiscountPerUnit	= 0
		SET	@DiscountPercentage	= 0
	END
	ELSE IF @DiscountPercentage > 0
	BEGIN
		SET @DiscountPerUnit	= 0
	END
	
	IF @Amount > 0
	BEGIN

		IF @DiscountPerUnit > 0
		BEGIN
		
			IF @DiscountPerUnit > @Amount OR @DiscountPerUnit < 0
				SET @DiscountPerUnit = 0

			SET @DiscountPercentage = @DiscountPerUnit * 100 / @Amount
			SET @DiscountTotal		= @DiscountPerUnit

		END
	
		ELSE IF @DiscountPercentage > 0
		BEGIN
			IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
				SET @DiscountPercentage = 0

			SET @DiscountPerUnit	= @Amount					* @DiscountPercentage / 100
			SET @DiscountTotal		= @NetTotalBeforeDiscount	* @DiscountPercentage / 100
		END

		ELSE IF @DiscountTotal > 0
		BEGIN
			IF @DiscountTotal > @NetTotalBeforeDiscount OR @DiscountTotal < 0
				SET @DiscountTotal = 0

			SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
			SET @DiscountPerUnit	= @DiscountTotal
		END
	END

	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
	SET @MainCurrencyAmount					= @Amount * @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate

	IF ABS(@Amount)					< 0.0000001 SET @Amount = 0
	SET	@Amount						= CAST (@Amount AS DECIMAL(18,6))
	
	SET @NetTotalBeforeDiscount		= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount, @CurrencyID, -1)

	IF ABS(@DiscountPerUnit)		< 0.0000001 SET @DiscountPerUnit = 0
	SET	@DiscountPerUnit			= CAST (@DiscountPerUnit AS DECIMAL(18,6))

	SET @DiscountTotal				= DBO.Currency_GetRoundedValue(@DiscountTotal, @CurrencyID, -1)

	SET @NetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)

	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN
		
		SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END
	 
	SET @MainCurrencyAmount						= @Amount					* @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount		= @NetTotalAfterDiscount	* @ExchangeRate
	
	SET @MainCurrencyAmount						= DBO.Currency_GetRoundedValue(@MainCurrencyAmount					, @MainCurrencyID, -1)
	SET @MainCurrencyNetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID, -1)


	UPDATE REsOwnersContractInvoiceTrans
		SET Amount								= @Amount								,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			DiscountPerUnit						= @DiscountPerUnit						,
			DiscountTotal						= @DiscountTotal						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			NetTotalAfterTax					= @NetTotalAfterDiscount				,
			ExchangeRate						= @ExchangeRate							,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE REsOwnersContractRpt_Create

CREATE PROCEDURE[dbo].[REsOwnersContractRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PeriodRangeID			VARCHAR(50)
	DECLARE @OwnersContractsSeqID	INT						DECLARE @OwnerContractStatusID		VARCHAR(50)								
	DECLARE @Code					VARCHAR(50)				DECLARE @OwnerContractsDate			DATE
	DECLARE @FromDate				DATE					DECLARE @ToDate						DATE
	DECLARE @OwnerID				INT

	UPDATE REsOwnersContractRpt
		SET CompanyID	= @CompanyID
	WHERE ID = @ID


	SELECT	--@OwnerID			= VendID			,
			@OwnerContractStatusID	= OwnerContractStatusID ,
			@PeriodRangeID		= PeriodRangeID		,
			@FromDate			= FromDate			, @ToDate					= ToDate	
		FROM REsOwnersContractRpt
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
	BEGIN
		SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
		SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
	END

	DELETE FROM REsOwnersContractTemp
		WHERE RptID = @ID


	INSERT INTO REsOwnersContractTemp
		(	CompanyID			, RptID					, --VendID					, 
			OwnerContractCode	, OwnerContractDate		, OwnerContractStatusID		, 
			--VendCode			, VendNameEn			, VendNameAr				,
			DescriptionEn		, DescriptionAr			, Note
		)
	SELECT	OC.CompanyID		, @ID					, --OC.VendID				, 
			OC.Code				, OC.OwnerContractDate	, OC.OwnerContractStatusID	, 
			--VT.Code				, VT.DescriptionEn		, VT.DescriptionAr			, 
			OC.DescriptionEn	, OC.DescriptionAr		, OC.Note
		FROM REsOwnersContracts AS OC --LEFT OUTER JOIN
              -- VendTable AS VT ON OC.VendID = VT.ID
	WHERE 
		--ISNULL(OC.VendID,0)				=  ISNULL( ISNULL(@OwnerID ,OC.VendID),0)
	 --AND 
	  OC.OwnerContractDate				>= IIF(@FromDate IS NULL ,OC.OwnerContractDate , @FromDate)
	  AND OC.OwnerContractDate				<= IIF(@ToDate IS NULL ,OC.OwnerContractDate , @ToDate)
	  AND OC.OwnerContractStatusID			=  ISNULL(@OwnerContractStatusID ,OC.OwnerContractStatusID)
	
END





-- SQL_STORED_PROCEDURE REsOwnersContracts_Calculate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContracts_Calculate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnerContractID				INT						DECLARE @Code						VARCHAR(50)
	DECLARE @OwnerContractsStatusID			VARCHAR(50)				DECLARE @VoucherDate				DATE

	DECLARE @OwnerContractTypeID			INT						DECLARE @OwnersContractMainTypeID	VARCHAR(50)
	DECLARE @FromDate						DATE					DECLARE @ToDate						DATE
	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode				VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)			DECLARE	@AccountNameEn				VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT						DECLARE	@PaymentTermID				INT	

	DECLARE @Amount							DECIMAL(18, 6)			DECLARE @MainCurrencyAmount			DECIMAL(18, 6)

	DECLARE @DescriptionAr					VARCHAR(250)			DECLARE @DescriptionEn				VARCHAR(250)
	DECLARE @DescriptionAr_Trans			VARCHAR(250)			DECLARE @DescriptionEn_Trans		VARCHAR(250)

	DECLARE @PropertyAmount					DECIMAL(18,6)
	DECLARE	@ScheduleAmount					DECIMAL(18,6)			DECLARE	@ScheduleDate				DATETIME
	DECLARE	@LastScheduleAmount				DECIMAL(18,6)
	DECLARE @ScheduleDescriptionAr			VARCHAR(250)			DECLARE @ScheduleDescriptionEn		VARCHAR(250)
	DECLARE	@NumberOfInstallment			INT

	DECLARE @TotalAmount					DECIMAL(18, 6)			DECLARE @SettledAmount				DECIMAL(18, 6)
	DECLARE @RemainingAmount				DECIMAL(18, 6)			

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate				INT

	DECLARE @ExpenseLedgerAccountID			INT
	DECLARE @CreateAccruals					BIT						DECLARE @AccrualLedgerAccountID		INT
	DECLARE @AccrualID						INT						DECLARE @AccrualTypeID				INT

	DECLARE @OwnerContractDurationID		VARCHAR(50)				
	DECLARE @DurationNumber					INT						DECLARE @InstallmentNumber			INT

	DECLARE	@TransCount						INT						DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT  @Code						= Code						, @OwnerContractsStatusID		= OwnerContractStatusID		,
			@VoucherDate				= OwnerContractDate			, @OwnerContractTypeID			= OwnerContractTypeID		,
			@AccountTypeID				= AccountTypeID				, 
			@AccountCode				= AccountCode				, @AccountID					= AccountID					,
			@OwnerContractDurationID	= OwnerContractDurationID	, @FromDate						= FromDate					,
			@DurationNumber				= DurationNumber			, @InstallmentNumber			= InstallmentNumber			,
			@FromDate					= FromDate					, @ToDate						= ToDate					,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr				, 
			@Amount						= ISNULL(Amount, 0)			, @MainCurrencyAmount			= MainCurrencyAmount		,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate				
		FROM REsOwnersContracts
	WHERE ID = @ID

	SELECT @OwnersContractMainTypeID = OwnersContractMainTypeID
		FROM REsOwnersContractTypes 
	WHERE ID = @OwnerContractTypeID

	SELECT	@AccrualTypeID				= AccrualTypeID				,
			@AccrualLedgerAccountID		= AccrualLedgerAccountID	,
			@ExpenseLedgerAccountID		= LedgerAccountID			
		FROM REsOwnersContractTypes
	WHERE ID = @OwnerContractTypeID

	IF @OwnerContractsStatusID = 'Created'
	BEGIN
		
		IF @OwnerContractTypeID IS NULL
		BEGIN

			
			SET @ErrorMessage = 'Owner Contract Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع عقد المالك غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccrualTypeID IS NOT NULL
			--ISNULL(@CreateAccruals,0) = 1
		BEGIN
						
			IF @AccrualLedgerAccountID IS NULL
			BEGIN

				
				SET @ErrorMessage = 'Accrual Ledger Account is not defind in Owner Contract Type : ' + @OwnersContractMainTypeID
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المستحقات المالي غير معرف في نوع عقد المالك :  ' + @OwnersContractMainTypeID

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			
		END

		IF @FromDate IS NULL OR @ToDate IS NULL
		BEGIN

			
			SET @ErrorMessage = 'Contract Start Date or End Date is not defind'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ بداية العقد او النهاية غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @OwnersContractMainTypeID = 'Management'
		BEGIN

			UPDATE REsOwnersContracts
				SET OwnerContractStatusID	= 'Approved'	,
					PostedUser				= @UserID		,
					PostedDate				= GETDATE()
			WHERE ID = @ID

		END

		ELSE IF @OwnersContractMainTypeID = 'Renting'
		BEGIN
			
			IF @AccountTypeID IS NULL
			BEGIN

			
				SET @ErrorMessage = 'Account type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountCode IS NULL
			BEGIN
					
				
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountID IS NULL
			BEGIN

				
				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
			BEGIN
			
				SET @ErrorMessage = 'Account Type must be Customer or Vendor'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @PropertyAmount	 = @Amount
			-- ### ### ### Schedule Amount ### ### ###

			SET @DescriptionEn = 'Installment For - '	+ @AccountCode + ' - In Date : '
			SET @DescriptionAr = 'قسط ل - '		+ @AccountCode + ' - بتاريخ : '

			SET @ScheduleDate	= @FromDate

			IF ISNULL(@InstallmentNumber , 0 ) > 0
			BEGIN

				SET @ScheduleAmount			= @PropertyAmount / @InstallmentNumber
			
				SET @ScheduleAmount			= ISNULL( @ScheduleAmount , 0 )
				SET @ScheduleAmount			= DBO.Currency_GetRoundedValue(@ScheduleAmount, @CurrencyID, -1)

			END

			IF ISNULL(@ScheduleAmount , 0 ) > @PropertyAmount
			BEGIN

				SET @ErrorMessage = 'Installment Monthly Amount Must Be Less Than Or Equal To Contract Amount'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'قيمة القسط الشهرى لابد أن تكون أقل من أو تساوى قيمة العقد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @FromDate IS NULL
			BEGIN
			
				SET	@ErrorMessage = 'Contract start date must not be null '
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بداية العقد يجب ان لا يكون فارغا'
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			-- ### ### ### Schedule Amount ### ### ###
		
			BEGIN

				SET @TransCount			= 1
				SET @LastScheduleAmount	= @ScheduleAmount + (@PropertyAmount - (@ScheduleAmount * @InstallmentNumber))
				SET @LastScheduleAmount	= DBO.Currency_GetRoundedValue(@LastScheduleAmount, @CurrencyID, -1)
				SET @ScheduleDate		= @FromDate

				IF @OwnerContractDurationID = 'Day'
				BEGIN
					SET @NumberOfInstallment	= @DurationNumber  * 24 / @InstallmentNumber
				END
				ELSE IF @OwnerContractDurationID = 'Month'
				BEGIN
					SET @NumberOfInstallment	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @InstallmentNumber
				END
				ELSE IF @OwnerContractDurationID = 'Year'
				BEGIN
					SET @NumberOfInstallment	= @DurationNumber * 12  / @InstallmentNumber 
				END

				SET @ScheduleDescriptionAr	= @DescriptionAr + CONVERT( VARCHAR(50) , @ScheduleDate)
				SET @ScheduleDescriptionEn	= @DescriptionEn + CONVERT( VARCHAR(50) , @ScheduleDate)
			END

			WHILE @TransCount < @InstallmentNumber
			BEGIN
			
				INSERT INTO REsOwnersContractsSchedule
					(	CompanyID			, OwnerContractID		, OwnerContractTypeID		, ScheduleStatusID			, 
						AccountTypeID		, AccountCode			, AccountID					, 
						Date				, DescriptionEn			, DescriptionAr				, 
						Amount				, SettledAmount			, RemainingAmount			, 
						CurrencyID			, MainCurrencyID		, 
						ExchangeRate		, MainCurrencyAmount	, LedgerVoucherID			, AccrualID					, 
						RenewID				, CreatedUser			, CreatedDate				, Note
					)
				VALUES        
					(	@CompanyID			, @ID					, @OwnerContractTypeID		, 'InActive'				, 
						@AccountTypeID		, @AccountCode			, @AccountID				, 
						@ScheduleDate		, @ScheduleDescriptionEn, @ScheduleDescriptionAr	, 
						@ScheduleAmount		, 0						, @ScheduleAmount			, 
						@CurrencyID			, @MainCurrencyID		, 
						@ExchangeRate		, @MainCurrencyAmount	, NULL						, NULL						, 
						NULL				, @UserID				, GETDATE()					, NULL
					)

				IF @OwnerContractDurationID = 'Day'
				BEGIN
					SET @ScheduleDate	= DATEADD(HOUR , (@NumberOfInstallment * @TransCount) , @FromDate)
				END
				ELSE IF @OwnerContractDurationID = 'Month'
				BEGIN
					SET @ScheduleDate	= DATEADD(MONTH , (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @InstallmentNumber * @TransCount) , @FromDate)
				END
				ELSE IF @OwnerContractDurationID = 'Year'
				BEGIN
					SET @ScheduleDate	= DATEADD(MONTH , (@NumberOfInstallment * @TransCount) , @FromDate)

				END

				SET @TransCount = @TransCount + 1
			
				SET @ScheduleDescriptionAr	= @DescriptionAr + CONVERT( VARCHAR(50) , @ScheduleDate)
				SET @ScheduleDescriptionEn	= @DescriptionEn + CONVERT( VARCHAR(50) , @ScheduleDate)
			END
			BEGIN

				INSERT INTO REsOwnersContractsSchedule
					(	CompanyID			, OwnerContractID			, OwnerContractTypeID		, ScheduleStatusID			, 
						AccountTypeID		, AccountCode				, AccountID					, 
						Date				, DescriptionEn				, DescriptionAr				, 
						Amount				, SettledAmount				, RemainingAmount			, 
						CurrencyID			, MainCurrencyID			, 
						ExchangeRate		, MainCurrencyAmount		, LedgerVoucherID			, AccrualID					, 
						RenewID				, CreatedUser				, CreatedDate				, Note
					)
				VALUES        
					(	@CompanyID			, @ID						, @OwnerContractTypeID		, 'InActive'				, 
						@AccountTypeID		, @AccountCode				, @AccountID				, 
						@ScheduleDate		, @ScheduleDescriptionEn	, @ScheduleDescriptionAr	, 
						@LastScheduleAmount	, 0							, @LastScheduleAmount		, 
						@CurrencyID			, @MainCurrencyID			, 
						@ExchangeRate		, @MainCurrencyAmount		, NULL						, NULL						, 
						NULL				, @UserID					, GETDATE()					, NULL
					)

			END

			SET @TotalAmount		= 0
			SET @SettledAmount		= 0
			SET @RemainingAmount	= 0

			SELECT	@TotalAmount		= ISNULL(SUM(Amount				) , 0 )	,
					@SettledAmount		= ISNULL(SUM(SettledAmount		) , 0 )	,
					@RemainingAmount	= ISNULL(SUM(RemainingAmount	) , 0 )
				FROM REsOwnersContractsSchedule 
			WHERE OwnerContractID	= @ID
			  AND RenewID			IS NULL

			UPDATE REsOwnersContracts	
				SET TotalAmount				= @TotalAmount		,
					RemainingAmount			= @RemainingAmount	,
					SettledAmount			= @SettledAmount	,
					TotalSettledAmount		= @SettledAmount	,
					TotalRemainingAmount	= @RemainingAmount
			WHERE ID = @ID

			UPDATE REsOwnersContracts
				SET OwnerContractStatusID	= 'Scheduled'	
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Must Be Created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsOwnersContracts_Cancel

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContracts_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsOwnersContracts_Clear

CREATE PROCEDURE[dbo].[REsOwnersContracts_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
			
	DECLARE @PropertyContractStatusID	VARCHAR(50)	
			
	DECLARE	@ErrorMessage				VARCHAR(500)


	SELECT @PropertyContractStatusID	= OwnerContractStatusID		
		FROM REsOwnersContracts
	WHERE ID = @ID

	IF @PropertyContractStatusID IN ('Fetched', 'Scheduled') 
	BEGIN
		
		DELETE FROM REsOwnersContractsSchedule
			WHERE OwnerContractID = @ID

		UPDATE REsOwnersContracts
			SET OwnerContractStatusID				= 'Created'	,
				SettledAmount						= 0			,
				RemainingAmount						= 0			, 
				TotalSettledAmount					= 0			,
				TotalRemainingAmount				= 0			,
				TotalAmount							= 0			
		WHERE ID = @ID

	END	
	ELSE
	BEGIN		
		
		SET @ErrorMessage = ' Status Must Be Fetched or Scheduled' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب او مجدولة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsOwnersContracts_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContracts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @OwnersContractsSeqID			INT						DECLARE @OwnerContractsStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @OwnerContractsDate			DATE
	DECLARE @OwnerContractTypeID			INT
	DECLARE @OwnerContractDurationID		VARCHAR(50)				
	DECLARE @DurationNumber					INT						DECLARE @InstallmentNumber			INT

	DECLARE @FromDate						DATE					DECLARE @ToDate						DATE

	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode				VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE @Amount							DECIMAL(18, 6)			DECLARE @MainCurrencyAmount			DECIMAL(18, 6)

	DECLARE @TotalAmount					DECIMAL(18, 6)			DECLARE @SettledAmount				DECIMAL(18, 6)
	DECLARE @RemainingAmount				DECIMAL(18, 6)			
	
	DECLARE @AllocationAmount_Sum			DECIMAL(18, 6)			DECLARE @AllocationPercentage_Sum	DECIMAL(18, 6)
	DECLARE @RecordCount					INT						DECLARE @MaxRecord					INT

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate				DECIMAL(18, 6)
		
	DECLARE @TransCount						INT						DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT  @Code						= Code						, @OwnerContractsStatusID		= OwnerContractStatusID			,
			@OwnerContractsDate			= OwnerContractDate			, @OwnerContractTypeID			= OwnerContractTypeID			,
			@AccountTypeID				= AccountTypeID				, 
			@AccountCode				= AccountCode				, @AccountID					= AccountID						,
			@OwnerContractDurationID	= OwnerContractDurationID	, @FromDate						= FromDate						,
			@DurationNumber				= DurationNumber			, @InstallmentNumber			= InstallmentNumber				,
			@Amount						= ISNULL(Amount, 0)			, @CurrencyID					= CurrencyID
		FROM REsOwnersContracts
	WHERE ID = @ID
	
	IF @OwnerContractsStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @OwnersContractsSeqID	= OwnerContractSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @OwnersContractsSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Owner Contract ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد الملاك غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@OwnersContractsSeqID			, 
													@CompanyID				, @OwnerContractsDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsOwnersContracts
				SET Code = @Code
			WHERE ID = @ID

		END

		--############# Currency #################
		BEGIN

			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
			IF @CurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' لاتوجد عملة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Main Currency IS NULL ' 
			
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @OwnerContractsDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @MainCurrencyAmount		= @Amount * @ExchangeRate
			SET @MainCurrencyAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

		END
		--############# Currency #################

		SET @AllocationAmount_Sum		= 0
		SET @AllocationPercentage_Sum	= 0
		SET @RecordCount				= 0

		SELECT	@RecordCount				= ISNULL(COUNT(ID) , 0)						,
				@AllocationAmount_Sum		= SUM(ISNULL(AllocationAmount		, 0) )	,
				@AllocationPercentage_Sum	= SUM(ISNULL(AllocationPercentage	, 0) )
			FROM REsOwnersContractProperties 
		WHERE OwnerContractID = @ID

		IF @AllocationAmount_Sum			> 0
				AND ISNULL(@RecordCount, 0)	> 0
		BEGIN
		
			IF @AllocationAmount_Sum <> @Amount
			BEGIN

				SET @ErrorMessage = 'Total allocation amount in dimension not equal total of accrual'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'اجمال مبلغ التوزيع في الابعاد لا يساوي اجمالي الاستحقاق'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE REsOwnersContractProperties
				SET AllocationPercentage	= (ISNULL(AllocationAmount , 0) / @Amount) * 100.00
			WHERE OwnerContractID = @ID

			SET @AllocationAmount_Sum	= 0
			SET @MaxRecord				= 0

			SELECT	@AllocationPercentage_Sum	= SUM(ISNULL(AllocationPercentage, 0))	,
					@MaxRecord					= MAX(ID)
				FROM REsOwnersContractProperties
			WHERE OwnerContractID = @ID

			IF @AllocationPercentage_Sum <> 100
				AND @AllocationPercentage_Sum BETWEEN 99.99 AND 100.01
			BEGIN
			
				UPDATE REsOwnersContractProperties
					SET AllocationPercentage	= ISNULL(AllocationPercentage, 0) + (100 - @AllocationPercentage_Sum)
				WHERE OwnerContractID	= @ID
				  AND ID				= @MaxRecord
				 
			END
		
		END

		IF @OwnerContractTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Owner Contract Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع عقد المالك غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
			
		IF @AccountCode IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Account Code is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountID IS NULL
		BEGIN

			SET @ErrorMessage = 'Account ID is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
		BEGIN
	
			SET @ErrorMessage = 'Account Type must be Customer or Vendor'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @ToDate IS NULL
		BEGIN

			IF @OwnerContractDurationID = 'Day'
			BEGIN
				SET @ToDate =  DATEADD(DAY , -1 , (DATEADD(DAY, @DurationNumber , CONVERT(DATE , @FromDate )) ))  
			END
			ELSE IF @OwnerContractDurationID = 'Month'
			BEGIN
				SET @ToDate =  DATEADD(DAY , -1 , (DATEADD(MONTH, @DurationNumber , CONVERT(DATE , @FromDate )) ))  
			END
			ELSE IF @OwnerContractDurationID = 'Year'
			BEGIN
				SET @ToDate =  DATEADD(DAY , -1 , (DATEADD(YEAR, @DurationNumber , CONVERT(DATE , @FromDate )) ))  
			END
			ELSE
			BEGIN
				SET @ToDate =  @FromDate  
			END

		END

		UPDATE REsOwnersContracts
			SET Amount				= @Amount						,
				MainCurrencyAmount	= @MainCurrencyAmount			,
				CurrencyID			= @CurrencyID					,
				MainCurrencyID		= @MainCurrencyID				,
				ExchangeRate		= @ExchangeRate					,
				RentPercentage		= ISNULL(RentPercentage	, 0)	,
				SalesPercentage		= ISNULL(SalesPercentage, 0)	,
				ToDate				= @ToDate
		WHERE ID = @ID

	END

	SET @TransCount = 0

	SELECT @TransCount =  COUNT(P.ID)
		FROM REsOwnersContractProperties OCP 
		INNER JOIN REsProperties P ON OCP.PropertyID = P.ID 
	WHERE OCP.OwnerContractID	= @ID
		AND P.OwnerContractID		IS NOT NULL

	IF ISNULL(@TransCount , 0) > 0
	BEGIN
			
		SET @ErrorMessage = 'there is property belong to another owner Contract'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'هناك ممتلكات تنتمي إلى عقد مالك آخر'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount =  COUNT(ID)
		FROM REsOwnersContractsSchedule
	WHERE OwnerContractID				= @ID
	  AND ISNULL(SettledAmount , 0)		> ISNULL( Amount , 0)

	IF ISNULL(@TransCount , 0) > 0
	BEGIN
			
		SET @ErrorMessage = 'Settled Amount more than Amount'
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'Settled Amount more than Amount'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE REsOwnersContractsSchedule
		SET RemainingAmount = Amount - SettledAmount
	WHERE OwnerContractID = @ID

	SET @TotalAmount		= 0
	SET @SettledAmount		= 0
	SET @RemainingAmount	= 0

	SELECT	@TotalAmount		= ISNULL(SUM(Amount				) , 0 )	,
			@SettledAmount		= ISNULL(SUM(SettledAmount		) , 0 )	,
			@RemainingAmount	= ISNULL(SUM(RemainingAmount	) , 0 )
		FROM REsOwnersContractsSchedule 
	WHERE OwnerContractID	= @ID
	  AND RenewID			IS NULL

	UPDATE REsOwnersContracts	
		SET TotalAmount				= @TotalAmount		,
			RemainingAmount			= @RemainingAmount	,
			SettledAmount			= @SettledAmount	,
			TotalSettledAmount		= @SettledAmount	,
			TotalRemainingAmount	= @RemainingAmount
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE REsOwnersContracts_Delete


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsOwnersContracts_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID

END




-- SQL_STORED_PROCEDURE REsOwnersContracts_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContracts_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnerContractID				INT						DECLARE @Code							VARCHAR(50)
	DECLARE @OwnerContractsStatusID			VARCHAR(50)				DECLARE @VoucherDate					DATE

	DECLARE @OwnerContractTypeID			INT						DECLARE @OwnersContractMainTypeID		VARCHAR(50)
	DECLARE @FromDate						DATE					DECLARE @ToDate							DATE
	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)			DECLARE	@AccountNameEn					VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT						DECLARE	@PaymentTermID					INT	

	DECLARE @Amount							DECIMAL(18, 6)			DECLARE @MainCurrencyAmount				DECIMAL(18, 6)

	DECLARE @DescriptionAr					VARCHAR(250)			DECLARE @DescriptionEn					VARCHAR(250)
	DECLARE @DescriptionAr_Trans			VARCHAR(250)			DECLARE @DescriptionEn_Trans			VARCHAR(250)

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT

	DECLARE @ExpenseLedgerAccountID			INT
	DECLARE @CreateAccruals					BIT						DECLARE @AccrualLedgerAccountID			INT
	DECLARE @AccrualID						INT

	DECLARE @ID_Journal						INT						DECLARE @ID_Journal_Trans				INT
	DECLARE @JournalNameID					INT						DECLARE @VoucherID						VARCHAR(50)
	DECLARE @JournalStatusID				VARCHAR(50)

	DECLARE @ReferenceDocument				VARCHAR(50)				DECLARE @ReferenceDate					DATE
	DECLARE @CreatedUser					INT						DECLARE @CreatedDate					DATE
	DECLARE @Note							VARCHAR(500)
	DECLARE @LedgerAccountID_OUT			INT						DECLARE @OffsetLedgerAccountID_OUT		INT

	DECLARE @AllocationAmount_Sum			DECIMAL(18, 6)			DECLARE @AllocationPercentage_Sum		DECIMAL(18, 6)
	DECLARE @RecordCount					INT						DECLARE @MaxRecord						INT

	DECLARE @PropertyID						INT

	DECLARE @ReferenceTableName				VARCHAR(250)			DECLARE @ReferenceTableRecordID			INT

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT  @Code				= Code					, @OwnerContractsStatusID	= OwnerContractStatusID		,
			@VoucherDate		= OwnerContractDate		, @OwnerContractTypeID		= OwnerContractTypeID		,
			@AccountTypeID		= AccountTypeID			,
			@AccountCode		= AccountCode			, @AccountID				= AccountID					,
			@FromDate			= FromDate				, @ToDate					= ToDate					,
			@DescriptionEn		= DescriptionEn			, @DescriptionAr			= DescriptionAr				, 
			@Amount				= ISNULL(Amount, 0)		, @MainCurrencyAmount		= MainCurrencyAmount		,
			@CurrencyID			= CurrencyID			, @ExchangeRate				= ExchangeRate				
		FROM REsOwnersContracts
	WHERE ID = @ID

	SELECT @OwnersContractMainTypeID = OwnersContractMainTypeID 
		FROM REsOwnersContractTypes 
	WHERE ID = @OwnerContractTypeID

	IF @OwnerContractsStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM REsOwnersContractsSchedule
		WHERE OwnerContractID = @ID 

		IF ISNULL(@TransCount , 0 ) = 0
		BEGIN
			
			SET @ErrorMessage = 'there is no transaction'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد تعاملات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM REsOwnersContractProperties
		WHERE OwnerContractID = @ID 

		IF ISNULL(@TransCount , 0 ) = 0
		BEGIN
			
			SET @ErrorMessage = 'there is no Properties'
		
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد عقارات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @AllocationAmount_Sum		= 0
		SET @AllocationPercentage_Sum	= 0
		SET @RecordCount				= 0

		SELECT	@RecordCount				= ISNULL(COUNT(ID) , 0)						,
				@AllocationAmount_Sum		= SUM(ISNULL(AllocationAmount		, 0) )	,
				@AllocationPercentage_Sum	= SUM(ISNULL(AllocationPercentage	, 0) )
			FROM REsOwnersContractProperties 
		WHERE OwnerContractID = @ID

		IF @AllocationAmount_Sum			> 0
				AND ISNULL(@RecordCount, 0)	> 0
		BEGIN
		
			IF @AllocationAmount_Sum <> @Amount
			BEGIN

				SET @ErrorMessage = 'Total allocation amount in dimension not equal total of accrual'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'اجمال مبلغ التوزيع في الابعاد لا يساوي اجمالي الاستحقاق'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
		END

		IF ISNULL(@AllocationPercentage_Sum, 0)	<> 100 
			AND ISNULL(@RecordCount, 0)			> 0
		BEGIN

			SET @ErrorMessage = 'Total Allocation Percentage in dimension should be 100'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نسبة التوزيع في البعد لا تساوي 100'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @OwnerContractTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Owner Contract Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع عقد المالك غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @FromDate IS NULL OR @ToDate IS NULL
		BEGIN

			SET @ErrorMessage = 'Contract Start Date or End Date is not defind'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ بداية العقد او النهاية غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @OwnersContractMainTypeID = 'Management'
		BEGIN

			UPDATE REsOwnersContracts
				SET OwnerContractStatusID	= 'Approved'	,
					PostedUser				= @UserID		,
					PostedDate				= GETDATE()
			WHERE ID = @ID

		END

		ELSE IF @OwnersContractMainTypeID = 'Renting'
		BEGIN
			
			IF @AccountTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountCode IS NULL
			BEGIN
					
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
			BEGIN

				SET @ErrorMessage = 'Account Type must be Customer or Vendor'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT	--@CreateAccruals				= ISNULL(CreateAccruals,0)	,
					@AccrualLedgerAccountID		= AccrualLedgerAccountID	,
					@ExpenseLedgerAccountID		= LedgerAccountID			,
					@JournalNameID				= JournalNameID
				 FROM REsOwnersContractTypes
			WHERE ID = @OwnerContractTypeID

			--IF @Amount > 0
			--BEGIN
				
			--	-- ### ### ### Create Journal ### ### ### END
			--	BEGIN

			--		IF @JournalNameID IS NULL
			--		BEGIN
				
			--			IF @LanguageID = 1
			--				SET @ErrorMessage = 'Journal Name ID IS NULL'
			--			ELSE IF @LanguageID = 2
			--				SET @ErrorMessage = 'اسم دفتر القيد فارغ'
			
			--			RAISERROR(@ErrorMessage , 18 , 1)
			--			RETURN

			--		END

			--		SET @VoucherID				= @Code
			--		SET @JournalStatusID		= 'Created'
			--		SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
			--		SET @CreatedUser			= @UserID
			--		SET @CreatedDate			= GETDATE()

			--		SET @ReferenceTableName		= 'REsOwnersContracts'
			--		SET @ReferenceTableRecordID	= @ID

			--		SET @DescriptionEn_Trans	= @DescriptionEn
			--		SET @DescriptionAr_Trans	= @DescriptionAr

			--		EXECUTE AccountJournal_CreateAutomatic	@JournalNameID			, @VoucherDate			, @ID_Journal	OUTPUT	, @VoucherID	OUTPUT		, 
			--											@DescriptionAr_Trans	, @DescriptionEn_Trans	, @MainCurrencyID		, 
			--											@ReferenceDocument		, @ReferenceDate		, @ReferenceTableName	, @ReferenceTableRecordID	,
			--											@CreatedUser			, @CreatedDate			, @CompanyID			, 
			--											@UserID					, @LanguageID			,
			--											@Note					, @ErrorMessage OUTPUT
				
			--	END

			--	-- ### ### ### CREATE JOURNAL TRANS -- Credit ### ### ### --Start
			--	BEGIN

			--		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW 	@ID_Journal						, @VoucherID							,
			--																@ID_Journal_Trans	OUTPUT		, 0										,
			--																@AccountTypeID					, @AccountID							,
			--																0								, @Amount								,
			--																0								, @MainCurrencyAmount					,
			--																@CurrencyID						, @ExchangeRate							,
			--																NULL							, NULL									,
			--																NULL							,
			--																@DescriptionEn					, @DescriptionAr						,
			--																NULL							, NULL									,
			--																NULL							, NULL									,
			--																NULL							,
			--																NULL							, NULL									,
			--																NULL							,
			--																0								, 0										,
			--																NULL							,
			--																NULL							, NULL									,
			--																NULL							, NULL									,
			--																NULL							, NULL									,
			--																NULL							, NULL									,
			--																NULL							,
			--																@ReferenceTableName				, @ReferenceTableRecordID				,
			--																@Note							,
			--																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
			--																@CompanyID						, @UserID								,
			--																@LanguageID						, @ErrorMessage					OUTPUT
									
			--		IF @AccountTypeID = 'Vendor'
			--		BEGIN

			--			EXECUTE AccountJournalTransDetails_CreateAutomatic 	1						, @ID_Journal					,				
			--																0						, @Amount						,
			--																0						, @MainCurrencyAmount			,
			--																NULL					, @ExchangeRate					,
			--																@ID_Journal_Trans		, 								
			--																@ReferenceTableName		, @ReferenceTableRecordID		,
			--																'Journal Trans'			, @ReferenceTableRecordID		,
			--																NULL					,
			--																0						, ''							,
			--																0						, NULL							,
			--																NULL					,
			--																0						, @CompanyID					,
			--																@UserID					, @LanguageID

			--		END
			--	END
			--	-- ### ### ### CREATE JOURNAL TRANS -- Credit ### ### ### --End

			--	-- ### ### ### CREATE JOURNAL TRANS -- Debit ### ### ### --Start
			--	BEGIN
					
			--		IF @ExpenseLedgerAccountID IS NULL
			--		BEGIN

			--			IF @LanguageID = 1
			--				SET @ErrorMessage = 'Expense Ledger Account is not defind in Owner Contract Type : ' + @OwnersContractMainTypeID
			--			ELSE IF @LanguageID = 2
			--				SET @ErrorMessage = 'حساب المصاريف المالي غير معرف في نوع عقد المالك :  ' + @OwnersContractMainTypeID

			--			RAISERROR(@ErrorMessage , 18 , 1)
			--			RETURN

			--		END

			--		IF ISNULL(@CreateAccruals,0) = 0 
			--		BEGIN
						
			--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW 	@ID_Journal						, @VoucherID							,
			--																	@ID_Journal_Trans	OUTPUT		, 0										,
			--																	'Ledger'						, @ExpenseLedgerAccountID				,
			--																	@Amount							, 0										,
			--																	@MainCurrencyAmount				, 0										,
			--																	@CurrencyID						, @ExchangeRate							,
			--																	NULL							, NULL									,
			--																	NULL							,
			--																	@DescriptionEn					, @DescriptionAr						,
			--																	NULL							, NULL									,
			--																	NULL							, NULL									,
			--																	NULL							,
			--																	NULL							, NULL									,
			--																	NULL							,
			--																	0								, 0										,
			--																	NULL							,
			--																	NULL							, NULL									,
			--																	NULL							, NULL									,
			--																	NULL							, NULL									,
			--																	NULL							, NULL									,
			--																	NULL							,
			--																	@ReferenceTableName				, @ReferenceTableRecordID				,
			--																	@Note							,
			--																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
			--																	@CompanyID						, @UserID								,
			--																	@LanguageID						, @ErrorMessage					OUTPUT
			--		END
			--		ELSE IF ISNULL(@CreateAccruals,0) = 1
			--		BEGIN
						
			--			IF @AccrualLedgerAccountID IS NULL
			--			BEGIN

			--				IF @LanguageID = 1
			--					SET @ErrorMessage = 'Accrual Ledger Account is not defind in Owner Contract Type : ' + @OwnersContractMainTypeID
			--				ELSE IF @LanguageID = 2
			--					SET @ErrorMessage = 'حساب المستحقات المالي غير معرف في نوع عقد المالك :  ' + @OwnersContractMainTypeID

			--				RAISERROR(@ErrorMessage , 18 , 1)
			--				RETURN

			--			END

			--			IF @FromDate IS NULL OR @ToDate IS NULL
			--			BEGIN

			--				IF @LanguageID = 1
			--					SET @ErrorMessage = 'Contract Start Date or End Date is not defind'
			--				ELSE IF @LanguageID = 2
			--					SET @ErrorMessage = 'تاريخ بداية العقد او النهاية غير معرف'

			--				RAISERROR(@ErrorMessage , 18 , 1)
			--				RETURN

			--			END

			--			IF @PeriodTypeID IS NULL
			--			BEGIN

			--				IF @LanguageID = 1
			--					SET @ErrorMessage = 'Period Type is not defind'
			--				ELSE IF @LanguageID = 2
			--					SET @ErrorMessage = 'نوع الفترات غير معرف'

			--				RAISERROR(@ErrorMessage , 18 , 1)
			--				RETURN

			--			END

			--			IF @NumberOfPeriods IS NULL
			--			BEGIN

			--				IF @LanguageID = 1
			--					SET @ErrorMessage = 'Number Of Periods must be greater than zero'
			--				ELSE IF @LanguageID = 2
			--					SET @ErrorMessage = 'يجب أن يكون عدد الفترات أكبر من الصفر'

			--				RAISERROR(@ErrorMessage , 18 , 1)
			--				RETURN

			--			END

			--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
			--																@ID_Journal_Trans	OUTPUT		, 0										,
			--																'Ledger'						, @AccrualLedgerAccountID				,
			--																@Amount							, 0										,
			--																@MainCurrencyAmount				, 0										,
			--																@CurrencyID						, @ExchangeRate							,
			--																NULL							, NULL									,
			--																NULL							,
			--																@DescriptionEn					, @DescriptionAr						,
			--																NULL							, NULL									,
			--																NULL							, NULL									,
			--																NULL							,
			--																NULL							, NULL									,
			--																NULL							,
			--																0								, 0										,
			--																NULL							,
			--																NULL							, NULL									,
			--																NULL							, NULL									,
			--																NULL							, NULL									,
			--																NULL							, NULL									,
			--																NULL							,
			--																@ReferenceTableName				, @ReferenceTableRecordID				,
			--																@Note							,
			--																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
			--																@CompanyID						, @UserID								,
			--																@LanguageID						, @ErrorMessage					OUTPUT
						
			--			EXECUTE	AccountAccruals_CreateAutomatic @AccrualID		OUTPUT			, 
			--													@FromDate						, @ToDate				,
			--													'Ledger'						, NULL					,
			--													@ExpenseLedgerAccountID			,
			--													@DescriptionAr					, @DescriptionEn		, 
			--													'Ledger'						, NULL					, 
			--													@AccrualLedgerAccountID			,
			--													0								, @PeriodTypeID			, 
			--													@NumberOfPeriods				,
			--													0								, 0						,
			--													@Amount							, 0						, 
			--													@CurrencyID						, @ExchangeRate			,
			--													NULL							, NULL					,
			--													@Note							, 
			--													NULL							, NULL					, 
			--													NULL							, NULL					, 
			--													NULL							, NULL					,
			--													@CompanyID						, NULL					, 
			--													NULL							,
			--													@CompanyID						, @UserID				,
			--													@LanguageID						, @ErrorMessage	OUTPUT
	
			--			EXECUTE AccountAccruals_Create		NULL , @AccrualID , @CompanyID , @UserID , @LanguageID
			--			EXECUTE AccountAccruals_CreatLines	NULL , @AccrualID , @CompanyID , @UserID , @LanguageID
			--			EXECUTE AccountAccruals_Approve		NULL , @AccrualID , @CompanyID , @UserID , @LanguageID

			--		END

			--	END
			--	-- ### ### ### CREATE JOURNAL TRANS -- Debit ### ### ### --End

			--END
			-- ### ### ### Create Journal ### ### ### END

			--IF @ID_Journal IS NOT NULL
			--	EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
													--@CompanyID	, @UserID		, @LanguageID
			
			UPDATE P
				SET P.OwnerContractID = @ID 
				FROM REsOwnersContractProperties OCP 
					INNER JOIN REsProperties P ON OCP.PropertyID = P.ID 
			WHERE OCP.OwnerContractID = @ID

			UPDATE REsOwnersContractsSchedule
				SET ScheduleStatusID = 'Closed'
			WHERE OwnerContractID				= @ID 
			  AND ISNULL(RemainingAmount , 0)	<= 0

			UPDATE REsOwnersContractsSchedule
				SET ScheduleStatusID = 'Active'
			WHERE OwnerContractID				= @ID
			  AND ISNULL(RemainingAmount , 0)	> 0

			UPDATE REsOwnersContracts
				SET OwnerContractStatusID	= 'Approved'		,
					LedgerVoucherID			= @VoucherID		,
					AccrualID				= @AccrualID		,
					PostedUser				= @UserID			,
					PostedDate				= GETDATE()
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsOwnersContracts_FirstApprove

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContracts_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @OwnersContractsStatusID			VARCHAR(250)
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@OwnersContractsStatusID			= OwnerContractStatusID					
		FROM REsOwnersContracts 
	WHERE ID = @ID

	IF @OwnersContractsStatusID = 'Scheduled'
	BEGIN

		UPDATE REsOwnersContracts 
			SET OwnerContractStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Scheduled'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مجدولة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsOwnersContracts_Open

CREATE PROCEDURE[dbo].[REsOwnersContracts_Open] 
	@MenuID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
			
	
	UPDATE OC
		SET OC.RemainingDays = DATEDIFF(DAY , CONVERT(DATE,GETDATE()) , CONVERT(DATE,OCR.ToDate) ) 
		FROM REsOwnersContracts OC 
			INNER JOIN REsOwnersContractsSchedule OCS ON OC.ID							= OCS.OwnerContractID
															AND CONVERT(DATE,OCS.Date)	= (	SELECT MAx(CONVERT(DATE,Date)) 
																								FROM REsOwnersContractsSchedule 
																									WHERE OwnerContractID	= OC.ID 
																							)		--  AND RenewID			IS NOT NULL
			INNER JOIN REsOwnersContractsRenewals	OCR	ON OCR.ID						= OCS.RenewID

	UPDATE REsOwnersContracts 
		SET RemainingDays = DATEDIFF(DAY , CONVERT(DATE,GETDATE()) , CONVERT(DATE,ToDate) ) 
	WHERE (SELECT COUNT(ISNULL(ID,0))
			FROM REsOwnersContractsSchedule 
				WHERE OwnerContractID	= REsOwnersContracts.ID 
				  AND RenewID			IS NOT NULL) = 0
		
END


-- SQL_STORED_PROCEDURE REsOwnersContracts_Reject

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContracts_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @OwnerContractsStatusID			VARCHAR(250)
	DECLARE @ErrorMessage					VARCHAR(250)

	SELECT	@OwnerContractsStatusID			= OwnerContractStatusID					
		FROM REsOwnersContracts 
	WHERE ID = @ID

	IF @OwnerContractsStatusID IN ('Created', 'Scheduled') 
	BEGIN
		
		DELETE FROM REsOwnersContractsSchedule
			WHERE OwnerContractID = @ID

		UPDATE REsOwnersContracts
			SET OwnerContractStatusID				= 'Rejected',
				PostedUser							= @UserID	,
				PostedDate							= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created or Scheduled '

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة او مجدولة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsOwnersContracts_ReturnBeginStep

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContracts_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @OwnersContractsStatusID			VARCHAR(250)
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@OwnersContractsStatusID			= OwnerContractStatusID					
		FROM REsOwnersContracts 
	WHERE ID = @ID

	IF @OwnersContractsStatusID = 'Requested'
	BEGIN

		UPDATE REsOwnersContracts
			SET OwnerContractStatusID = 'Scheduled'				
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsOwnersContracts_Validate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContracts_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsOwnersContractsClosings_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsClosings_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

        DECLARE @Code								VARCHAR(50)						DECLARE @OwnerContractCloseDate			DATE			
		DECLARE @OwnerContractCloseStatusID			VARCHAR(50)						DECLARE @OwnerContractID				INT
		DECLARE @AccountTypeID						VARCHAR(50)						DECLARE @AccountCode					VARCHAR(50)   
		DECLARE @AccountID							INT								DECLARE @DescriptionEn					VARCHAR(50) 
		DECLARE @DescriptionAr						VARCHAR(50)						DECLARE @ValidUntilDate					VARCHAR(50)  
		DECLARE @NoOfDueSchedules					INT								DECLARE @NoOfActiveSchedules			INT
        DECLARE @OwnerContractClosingSeqID			INT								DECLARE @ErrorMessage					NVARCHAR(250)
		                
         SELECT  @Code						  	= Code						  		, @OwnerContractCloseDate  = OwnerContractCloseDate	,
				 @OwnerContractCloseStatusID	= OwnerContractCloseStatusID	  	, @OwnerContractID		   = OwnerContractID		,
				 @AccountTypeID				  	= AccountTypeID				  	    , @AccountCode             = AccountCode           	,
				 @AccountID					  	= AccountID					  		, @DescriptionEn           = DescriptionEn         	,
				 @DescriptionAr				  	= DescriptionAr				  		, @ValidUntilDate		   = ValidUntilDate			,
				 @NoOfDueSchedules			  	= NoOfDueSchedules			  		, @NoOfActiveSchedules	   = NoOfActiveSchedules	 
				 
			 FROM REsOwnersContractsClosings
		WHERE ID = @ID


	IF @OwnerContractCloseStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @OwnerContractClosingSeqID	= OwnerContractClosingSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @OwnerContractClosingSeqID IS NULL
			BEGIN

				SET @ErrorMessage = 'Owner Contract Closing ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم اغلاق عقد الملاك غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@OwnerContractClosingSeqID			, 
													@CompanyID				, @OwnerContractCloseDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsOwnersContractsClosings
				SET Code = @Code
			WHERE ID = @ID

		END

	END

	SELECT @NoOfActiveSchedules = COUNT(ID)
		FROM REsOwnersContractsSchedule
	WHERE OwnerContractID = @OwnerContractID
	 AND ScheduleStatusID = 'Active'


	SELECT @NoOfDueSchedules = COUNT(ID)
		FROM REsOwnersContractsSchedule
	WHERE OwnerContractID = @OwnerContractID
	 AND ScheduleStatusID = 'Active'
	 AND Date <= GETDATE()

	SELECT @ValidUntilDate = MAX(ToDate)
		FROM REsOwnersContractsRenewals
	WHERE OwnerContractID = @OwnerContractID
	 AND OwnerContractRenewalStatusID = 'Approved'

	 IF @ValidUntilDate IS NULL
	 BEGIN

	 	SELECT @ValidUntilDate = MAX(ToDate)
			FROM REsOwnersContracts
		WHERE ID = @OwnerContractID
	 
	 END


	 UPDATE REsOwnersContractsClosings
		 SET NoOfActiveSchedules = @NoOfActiveSchedules ,
			 NoOfDueSchedules	 = @NoOfDueSchedules	,
			 ValidUntilDate     = @ValidUntilDate
	 WHERE ID = @ID

	 --IF @NoOfDueSchedules > 0 
	 --BEGIN
	 --	SET @ErrorMessage = 'You cannot close the contract because there is one or more due schedule to be invoiced ' 

	 --   IF @LanguageID = 2
	 --		SET @ErrorMessage = 'لا يمكن اغلاء العقد لانه يحتوي على فترات مستحقة غير مفوترة'
	 
	 --	RAISERROR(@ErrorMessage, 18 , 1 )
	 --	RETURN
	 --END

END



-- SQL_STORED_PROCEDURE REsOwnersContractsClosings_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsClosings_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnerContractCloseStatusID			VARCHAR(50)
    DECLARE @ErrorMessage						NVARCHAR(250)
	DECLARE @OwnerContractID				    INT		
	     
     SELECT  @OwnerContractCloseStatusID	= OwnerContractCloseStatusID	,
			 @OwnerContractID		        = OwnerContractID
		 FROM REsOwnersContractsClosings
	WHERE ID = @ID

	IF @OwnerContractCloseStatusID = 'Requested'
	BEGIN

		UPDATE REsOwnersContracts
			SET OwnerContractStatusID = 'Closed'
		WHERE ID = @OwnerContractID

		UPDATE REsOwnersContractsClosings
			SET OwnerContractCloseStatusID = 'Approved' , 
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should be Requested  '

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractsClosings_FirstApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsClosings_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnerContractCloseStatusID			VARCHAR(50)
    DECLARE @ErrorMessage						NVARCHAR(250)
	                
     SELECT  @OwnerContractCloseStatusID	= OwnerContractCloseStatusID	  	
		 FROM REsOwnersContractsClosings
	WHERE ID = @ID

	IF @OwnerContractCloseStatusID = 'Created'
	BEGIN

		UPDATE REsOwnersContractsClosings
			SET OwnerContractCloseStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should be Created  '

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractsClosings_Reject

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsClosings_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @OwnerContractCloseStatusID			VARCHAR(50)
    DECLARE @ErrorMessage						NVARCHAR(250)
	DECLARE @OwnerContractID				    INT		
	     
     SELECT  @OwnerContractCloseStatusID	= OwnerContractCloseStatusID	,
			 @OwnerContractID		        = OwnerContractID		
		 FROM REsOwnersContractsClosings
	WHERE ID = @ID

	IF @OwnerContractCloseStatusID IN ('Requested','Created')
	BEGIN

		UPDATE REsOwnersContractsClosings
			SET OwnerContractCloseStatusID	= 'Rejected'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should be Requested or Created'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة او مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractsClosings_ReturnBeginStep

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsClosings_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnerContractCloseStatusID			VARCHAR(50)
    DECLARE @ErrorMessage						NVARCHAR(250)
	                
     SELECT  @OwnerContractCloseStatusID	= OwnerContractCloseStatusID	  	
		 FROM REsOwnersContractsClosings
	WHERE ID = @ID

	IF @OwnerContractCloseStatusID = 'Requested'
	BEGIN

		UPDATE REsOwnersContractsClosings
			SET OwnerContractCloseStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should be Requested  '

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractsClosings_Validate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsClosings_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

        DECLARE @Code								VARCHAR(50)						DECLARE @OwnerContractCloseDate			DATE			
		DECLARE @OwnerContractCloseStatusID			VARCHAR(50)						DECLARE @OwnerContractID				INT
		DECLARE @AccountTypeID						VARCHAR(50)						DECLARE @AccountCode					VARCHAR(50)   
		DECLARE @AccountID							INT								DECLARE @DescriptionEn					VARCHAR(50) 
		DECLARE @DescriptionAr						VARCHAR(50)						DECLARE @ValidUntilDate					VARCHAR(50)  
		DECLARE @NoOfDueSchedules					INT								DECLARE @NoOfActiveSchedules			INT
        DECLARE @OwnerContractClosingSeqID			INT								DECLARE @ErrorMessage					NVARCHAR(250)
		                
		SELECT  @Code						  	= Code						  		, @OwnerContractCloseDate  = OwnerContractCloseDate	,
				 @OwnerContractCloseStatusID	= OwnerContractCloseStatusID	  	, @OwnerContractID		   = OwnerContractID		,
				 @AccountTypeID				  	= AccountTypeID				  	    , @AccountCode             = AccountCode           	,
				 @AccountID					  	= AccountID					  		, @DescriptionEn           = DescriptionEn         	,
				 @DescriptionAr				  	= DescriptionAr				  		, @ValidUntilDate		   = ValidUntilDate			,
				 @NoOfDueSchedules			  	= NoOfDueSchedules			  		, @NoOfActiveSchedules	   = NoOfActiveSchedules	 
			FROM REsOwnersContractsClosings
		WHERE ID = @ID

	SELECT @NoOfActiveSchedules = COUNT(ID)
		FROM REsOwnersContractsSchedule
	WHERE OwnerContractID = @OwnerContractID
	 AND ScheduleStatusID = 'Active'

	SELECT @NoOfDueSchedules = COUNT(ID)
		FROM REsOwnersContractsSchedule
	WHERE OwnerContractID = @OwnerContractID
	 AND ScheduleStatusID = 'Active'
	 AND Date <= GETDATE()

	SELECT @ValidUntilDate = MAX(ToDate)
		FROM REsOwnersContractsRenewals
	WHERE OwnerContractID = @OwnerContractID
	 AND OwnerContractRenewalStatusID = 'Approved'

	 IF @ValidUntilDate IS NULL
	 BEGIN

	 	SELECT @ValidUntilDate = MAX(ToDate)
			FROM REsOwnersContracts
		WHERE ID = @OwnerContractID

	 END

	 IF @NoOfDueSchedules > 0 
	 BEGIN

	 	SET @ErrorMessage = 'You cannot close the contract because there is one or more due schedules to be invoiced ' 

	    IF @LanguageID = 2
	 		SET @ErrorMessage = 'لا يمكن اغلاء العقد لانه يحتوي على فترات مستحقة غير مفوترة'

	 	RAISERROR(@ErrorMessage, 18 , 1 )
	 	RETURN

	 END

END



-- SQL_STORED_PROCEDURE REsOwnersContractsRenewals_Calculate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsRenewals_Calculate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnerContractID				INT						DECLARE @Code						VARCHAR(50)
	DECLARE @OwnerContractsStatusID			VARCHAR(50)				DECLARE @VoucherDate				DATE

	DECLARE @OwnerContractTypeID			INT						DECLARE @OwnersContractMainTypeID	VARCHAR(50)
	DECLARE @FromDate						DATE					DECLARE @ToDate						DATE
	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode				VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)			DECLARE	@AccountNameEn				VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT						DECLARE	@PaymentTermID				INT	

	DECLARE @Amount							DECIMAL(18, 6)			DECLARE @MainCurrencyAmount			DECIMAL(18, 6)

	DECLARE @DescriptionAr					VARCHAR(250)			DECLARE @DescriptionEn				VARCHAR(250)
	DECLARE @DescriptionAr_Trans			VARCHAR(250)			DECLARE @DescriptionEn_Trans		VARCHAR(250)

	DECLARE @PropertyAmount					DECIMAL(18,6)
	DECLARE	@ScheduleAmount					DECIMAL(18,6)			DECLARE	@ScheduleDate				DATETIME
	DECLARE	@LastScheduleAmount				DECIMAL(18,6)
	DECLARE @ScheduleDescriptionAr			VARCHAR(250)			DECLARE @ScheduleDescriptionEn		VARCHAR(250)
	DECLARE	@NumberOfInstallment			INT

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate				INT

	DECLARE @ExpenseLedgerAccountID			INT
	DECLARE @CreateAccruals					BIT						DECLARE @AccrualLedgerAccountID		INT
	DECLARE @AccrualID						INT						DECLARE @AccrualTypeID				INT

	DECLARE @TotalAmount					DECIMAL(18, 6)			DECLARE @SettledAmount				DECIMAL(18, 6)
	DECLARE @RemainingAmount				DECIMAL(18, 6)	

	DECLARE @OwnerContractDurationID		VARCHAR(50)				
	DECLARE @DurationNumber					INT						DECLARE @InstallmentNumber			INT

	DECLARE	@TransCount						INT						DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT  @Code						= Code						, @OwnerContractsStatusID		= OwnerContractRenewalStatusID	,
			@VoucherDate				= OwnerContractRenewalDate	, @OwnerContractTypeID			= OwnerContractTypeID			,
			@AccountTypeID				= AccountTypeID				, @OwnerContractID				= OwnerContractID				,
			@AccountCode				= AccountCode				, @AccountID					= AccountID						,
			@OwnerContractDurationID	= OwnerContractDurationID	, @FromDate						= FromDate						,
			@DurationNumber				= DurationNumber			, @InstallmentNumber			= InstallmentNumber				,
			@FromDate					= FromDate					, @ToDate						= ToDate						,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr					, 
			@Amount						= ISNULL(Amount, 0)			, @MainCurrencyAmount			= MainCurrencyAmount			,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate					
		FROM REsOwnersContractsRenewals
	WHERE ID = @ID

	SELECT @OwnersContractMainTypeID = OwnersContractMainTypeID
		FROM REsOwnersContractTypes 
	WHERE ID = @OwnerContractTypeID

	SELECT	@AccrualTypeID				= AccrualTypeID				,
		--	@CreateAccruals				= ISNULL(CreateAccruals,0)	,
			@AccrualLedgerAccountID		= AccrualLedgerAccountID	,
			@ExpenseLedgerAccountID		= LedgerAccountID			
		FROM REsOwnersContractTypes
	WHERE ID = @OwnerContractTypeID

	IF @OwnerContractsStatusID = 'Created'
	BEGIN
		
		IF @OwnerContractTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Owner Contract Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع عقد المالك غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccrualTypeID IS NOT NULL
			--ISNULL(@CreateAccruals,0) = 1
		BEGIN
						
			IF @AccrualLedgerAccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Accrual Ledger Account is not defind in Owner Contract Type : ' + @OwnersContractMainTypeID
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المستحقات المالي غير معرف في نوع عقد المالك :  ' + @OwnersContractMainTypeID

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
		END

		IF @FromDate IS NULL OR @ToDate IS NULL
		BEGIN

			SET @ErrorMessage = 'Contract Start Date or End Date is not defind'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ بداية العقد او النهاية غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @OwnersContractMainTypeID = 'Management'
		BEGIN

			UPDATE REsOwnersContracts
				SET OwnerContractStatusID	= 'Approved'	,
					PostedUser				= @UserID		,
					PostedDate				= GETDATE()
			WHERE ID = @ID

		END

		ELSE IF @OwnersContractMainTypeID = 'Renting'
		BEGIN
			
			IF @AccountTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountCode IS NULL
			BEGIN
					
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
			BEGIN

				SET @ErrorMessage = 'Account Type should be Customer or Vendor'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @PropertyAmount	 = @Amount
			-- ### ### ### Schedule Amount ### ### ###

			SET @DescriptionEn = 'Installment For - '	+ @AccountCode + ' - In Date : '
			SET @DescriptionAr = 'قسط ل - '		+ @AccountCode + ' - بتاريخ : '

			SET @ScheduleDate	= @FromDate

			IF ISNULL(@InstallmentNumber , 0 ) > 0
			BEGIN

				SET @ScheduleAmount			= @PropertyAmount / @InstallmentNumber
			
				SET @ScheduleAmount			= ISNULL( @ScheduleAmount , 0 )
				SET @ScheduleAmount			= DBO.Currency_GetRoundedValue(@ScheduleAmount, @CurrencyID, -1)

			END

			IF ISNULL(@ScheduleAmount , 0 ) > @PropertyAmount
			BEGIN

				SET @ErrorMessage = 'Installment Monthly Amount should Be Less Than Or Equal To Contract Amount'
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'قيمة القسط الشهرى لابد أن تكون أقل من أو تساوى قيمة العقد'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @FromDate IS NULL
			BEGIN
			
				SET	@ErrorMessage = 'Contract start date must not be null '
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'تاريخ بداية العقد يجب ان لا يكون فارغا'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			-- ### ### ### Schedule Amount ### ### ###
		
			BEGIN

				SET @TransCount			= 1
				SET @LastScheduleAmount	= @ScheduleAmount + (@PropertyAmount - (@ScheduleAmount * @InstallmentNumber))
				SET @LastScheduleAmount	= DBO.Currency_GetRoundedValue(@LastScheduleAmount, @CurrencyID, -1)
				SET @ScheduleDate		= @FromDate

				IF @OwnerContractDurationID = 'Day'
				BEGIN
					SET @NumberOfInstallment	= @DurationNumber  * 24 / @InstallmentNumber
				END
				ELSE IF @OwnerContractDurationID = 'Month'
				BEGIN
					SET @NumberOfInstallment	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @InstallmentNumber
				END
				ELSE IF @OwnerContractDurationID = 'Year'
				BEGIN
					SET @NumberOfInstallment	= @DurationNumber * 12  / @InstallmentNumber 
				END

				SET @ScheduleDescriptionAr	= @DescriptionAr + CONVERT( VARCHAR(50) , @ScheduleDate)
				SET @ScheduleDescriptionEn	= @DescriptionEn + CONVERT( VARCHAR(50) , @ScheduleDate)
			END

			WHILE @TransCount < @InstallmentNumber
			BEGIN
			
				INSERT INTO REsOwnersContractsSchedule
					(	CompanyID			, OwnerContractID		, OwnerContractTypeID		, ScheduleStatusID			, 
						AccountTypeID		, AccountCode			, AccountID					, 
						Date				, DescriptionEn			, DescriptionAr				, 
						Amount				, SettledAmount			, RemainingAmount			, 
						CurrencyID			, MainCurrencyID		, 
						ExchangeRate		, MainCurrencyAmount	, LedgerVoucherID			, AccrualID					, 
						RenewID				, CreatedUser			, CreatedDate				, Note
					)
				VALUES        
					(	@CompanyID			, NULL					, @OwnerContractTypeID		, 'InActive'				, 
						@AccountTypeID		, @AccountCode			, @AccountID				, 
						@ScheduleDate		, @ScheduleDescriptionEn, @ScheduleDescriptionAr	, 
						@ScheduleAmount		, 0						, @ScheduleAmount			, 
						@CurrencyID			, @MainCurrencyID		, 
						@ExchangeRate		, @MainCurrencyAmount	, NULL						, NULL						, 
						@ID					, @UserID				, GETDATE()					, NULL
					)

				IF @OwnerContractDurationID = 'Day'
				BEGIN
					SET @ScheduleDate	= DATEADD(HOUR , (@NumberOfInstallment * @TransCount) , @FromDate)
				END
				ELSE IF @OwnerContractDurationID = 'Month'
				BEGIN
					SET @ScheduleDate	= DATEADD(MONTH , (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @InstallmentNumber * @TransCount) , @FromDate)
				END
				ELSE IF @OwnerContractDurationID = 'Year'
				BEGIN
					SET @ScheduleDate	= DATEADD(MONTH , (@NumberOfInstallment * @TransCount) , @FromDate)

				END

				SET @TransCount = @TransCount + 1
			
				SET @ScheduleDescriptionAr	= @DescriptionAr + CONVERT( VARCHAR(50) , @ScheduleDate)
				SET @ScheduleDescriptionEn	= @DescriptionEn + CONVERT( VARCHAR(50) , @ScheduleDate)
			END
			BEGIN
			
				INSERT INTO REsOwnersContractsSchedule
					(	CompanyID			, OwnerContractID			, OwnerContractTypeID		, ScheduleStatusID			, 
						AccountTypeID		, AccountCode				, AccountID					, 
						Date				, DescriptionEn				, DescriptionAr				, 
						Amount				, SettledAmount				, RemainingAmount			, 
						CurrencyID			, MainCurrencyID			, 
						ExchangeRate		, MainCurrencyAmount		, LedgerVoucherID			, AccrualID					, 
						RenewID				, CreatedUser				, CreatedDate				, Note
					)
				VALUES        
					(	@CompanyID			, NULL						, @OwnerContractTypeID		, 'InActive'				, 
						@AccountTypeID		, @AccountCode				, @AccountID				, 
						@ScheduleDate		, @ScheduleDescriptionEn	, @ScheduleDescriptionAr	, 
						@LastScheduleAmount	, 0							, @LastScheduleAmount		, 
						@CurrencyID			, @MainCurrencyID			, 
						@ExchangeRate		, @MainCurrencyAmount		, NULL						, NULL						, 
						@ID					, @UserID					, GETDATE()					, NULL
					)

			END

			UPDATE REsOwnersContractsRenewals
				SET OwnerContractRenewalStatusID = 'Calculated'	
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status should Be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsOwnersContractsRenewals_Clear

CREATE PROCEDURE[dbo].[REsOwnersContractsRenewals_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
			
	DECLARE @PropertyContractStatusID	VARCHAR(50)	
			
	DECLARE	@ErrorMessage				VARCHAR(500)

	SELECT @PropertyContractStatusID = OwnerContractRenewalStatusID		
		FROM REsOwnersContractsRenewals
	WHERE ID = @ID

	IF @PropertyContractStatusID = 'Calculated'
	BEGIN
		
		DELETE FROM REsOwnersContractsSchedule
			WHERE RenewID = @ID

		UPDATE REsOwnersContractsRenewals
			SET OwnerContractRenewalStatusID = 'Created'	
		WHERE ID = @ID

	END	
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Calculated' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون محسوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsOwnersContractsRenewals_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsRenewals_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnersContractsSeqID			INT						DECLARE @OwnerContractsStatusID			VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @OwnerContractsDate				DATE
	DECLARE @OwnerContractTypeID			INT						DECLARE @InstallmentNumber				INT
	DECLARE @OwnerContractDurationID		VARCHAR(50)				
	DECLARE @DurationNumber					INT						DECLARE @OwnerContractID				INT

	DECLARE @OwnerContractToDate			DATE					DECLARE @ContractDurationNumber			INT
	DECLARE @ContractDurationID				VARCHAR(50)

	DECLARE @FromDate						DATE					DECLARE @ToDate							DATE

	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE @Amount							DECIMAL(18, 6)			DECLARE @MainCurrencyAmount				DECIMAL(18, 6)

	DECLARE @TotalAmount					DECIMAL(18, 6)			DECLARE @SettledAmount					DECIMAL(18, 6)
	DECLARE @RemainingAmount				DECIMAL(18, 6)			

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					DECIMAL(18, 6)
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code						= Code						, @OwnerContractsStatusID		= OwnerContractRenewalStatusID	,
			@OwnerContractsDate			= OwnerContractRenewalDate	, @OwnerContractTypeID			= OwnerContractTypeID			,
			@AccountTypeID				= AccountTypeID				, @OwnerContractID				= OwnerContractID				,
			@AccountCode				= AccountCode				, @AccountID					= AccountID						,
			@OwnerContractDurationID	= OwnerContractDurationID	, 
			@FromDate					= FromDate					, @ToDate						= ToDate						,
			@DurationNumber				= DurationNumber			, @InstallmentNumber			= InstallmentNumber				,
			@Amount						= ISNULL(Amount, 0)			, @CurrencyID					= CurrencyID
		FROM REsOwnersContractsRenewals
	WHERE ID = @ID
	
	SELECT	@OwnerContractTypeID = OwnerContractTypeID
		FROM REsOwnersContracts
	WHERE ID = @OwnerContractID

	IF @OwnerContractsStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @OwnersContractsSeqID	= OwnerContractRenewalSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @OwnersContractsSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Owner Contract ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد الملاك غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@OwnersContractsSeqID			, 
													@CompanyID				, @OwnerContractsDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsOwnersContractsRenewals
				SET Code = @Code
			WHERE ID = @ID

		END

		--############# Currency #################
		BEGIN

			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
			IF @CurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' لاتوجد عملة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyID IS NULL
			BEGIN

				SET @ErrorMessage = ' Main Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @OwnerContractsDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
			
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @MainCurrencyAmount		= @Amount * @ExchangeRate
			SET @MainCurrencyAmount		= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

		END
		--############# Currency #################

		IF @OwnerContractTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Owner Contract Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع عقد المالك غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
			
		IF @AccountCode IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Account Code is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountID IS NULL
		BEGIN

			SET @ErrorMessage = 'Account ID is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
		BEGIN

			SET @ErrorMessage = 'Account Type must be Customer or Vendor'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @OwnerContractToDate	= NULL
		SET @ContractDurationNumber = 0
		SET @ContractDurationID		= NULL

		SELECT	@OwnerContractToDate		= MAX(ToDate)				,
				@ContractDurationNumber		= DurationNumber			,
				@ContractDurationID			= OwnerContractDurationID			
			FROM REsOwnersContractsRenewals
		WHERE OwnerContractID				= @OwnerContractID
		  AND ID							<> @ID
		  AND OwnerContractRenewalStatusID	= 'Approved'
		GROUP BY DurationNumber	, OwnerContractDurationID

		IF @OwnerContractToDate IS NULL
		BEGIN

			SELECT	@OwnerContractToDate		= ToDate					,
					@ContractDurationNumber		= DurationNumber			,
					@ContractDurationID			= OwnerContractDurationID							
				FROM REsOwnersContracts 
			WHERE ID = @OwnerContractID

		END

		SET @FromDate = DATEADD(DAY, 1, @OwnerContractToDate)

		IF @ToDate IS NULL
		BEGIN

			IF @OwnerContractDurationID = 'Day'
				SET @ToDate =  DATEADD(DAY, -1, (DATEADD(DAY, @DurationNumber, CONVERT(DATE, @FromDate))))  

			ELSE IF @OwnerContractDurationID = 'Month'
				SET @ToDate =  DATEADD(DAY, -1, (DATEADD(MONTH, @DurationNumber, CONVERT(DATE, @FromDate))))  

			ELSE IF @OwnerContractDurationID = 'Year'
				SET @ToDate =  DATEADD(DAY, -1, (DATEADD(YEAR, @DurationNumber, CONVERT(DATE, @FromDate))))  

			ELSE
				SET @ToDate =  @FromDate  

		END

		UPDATE REsOwnersContractsRenewals
			SET Amount				= @Amount						,
				MainCurrencyAmount	= @MainCurrencyAmount			,
				CurrencyID			= @CurrencyID					,
				MainCurrencyID		= @MainCurrencyID				,
				ExchangeRate		= @ExchangeRate					,
				RentPercentage		= ISNULL(RentPercentage	, 0)	,
				SalesPercentage		= ISNULL(SalesPercentage, 0)	,
				OwnerContractTypeID	= @OwnerContractTypeID			,
				FromDate			= @FromDate						,
				ToDate				= @ToDate
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE REsOwnersContractsRenewals_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsOwnersContractsRenewals_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @OwnerContractID				INT						DECLARE @Code						VARCHAR(50)
	DECLARE @OwnerContractsStatusID			VARCHAR(50)				DECLARE @VoucherDate				DATE

	DECLARE @OwnerContractTypeID			INT						DECLARE @OwnersContractMainTypeID	VARCHAR(50)
	DECLARE @FromDate						DATE					DECLARE @ToDate						DATE
	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode				VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)			DECLARE	@AccountNameEn				VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT						DECLARE	@PaymentTermID				INT	

	DECLARE @Amount							DECIMAL(18, 6)			DECLARE @MainCurrencyAmount			DECIMAL(18, 6)

	DECLARE @DescriptionAr					VARCHAR(250)			DECLARE @DescriptionEn				VARCHAR(250)
	DECLARE @DescriptionAr_Trans			VARCHAR(250)			DECLARE @DescriptionEn_Trans		VARCHAR(250)

	DECLARE @PropertyAmount					DECIMAL(18,6)
	DECLARE	@ScheduleAmount					DECIMAL(18,6)			DECLARE	@ScheduleDate				DATETIME
	DECLARE	@LastScheduleAmount				DECIMAL(18,6)
	DECLARE @ScheduleDescriptionAr			VARCHAR(250)			DECLARE @ScheduleDescriptionEn		VARCHAR(250)
	DECLARE	@NumberOfInstallment			INT

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate				INT

	DECLARE @ExpenseLedgerAccountID			INT
	DECLARE @CreateAccruals					BIT						DECLARE @AccrualLedgerAccountID		INT
	DECLARE @AccrualID						INT						DECLARE @AccrualTypeID				INT

	DECLARE @TotalAmount					DECIMAL(18, 6)			DECLARE @SettledAmount				DECIMAL(18, 6)
	DECLARE @RemainingAmount				DECIMAL(18, 6)	

	DECLARE @OwnerContractDurationID		VARCHAR(50)				
	DECLARE @DurationNumber					INT						DECLARE @InstallmentNumber			INT

	DECLARE	@TransCount						INT						DECLARE	@ErrorMessage				VARCHAR(250)
	
	SELECT  @Code						= Code						, @OwnerContractsStatusID		= OwnerContractRenewalStatusID	,
			@VoucherDate				= OwnerContractRenewalDate	, @OwnerContractTypeID			= OwnerContractTypeID			,
			@AccountTypeID				= AccountTypeID				, @OwnerContractID				= OwnerContractID				,
			@AccountCode				= AccountCode				, @AccountID					= AccountID						,
			@OwnerContractDurationID	= OwnerContractDurationID	, @FromDate						= FromDate						,
			@DurationNumber				= DurationNumber			, @InstallmentNumber			= InstallmentNumber				,
			@FromDate					= FromDate					, @ToDate						= ToDate						,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr					, 
			@Amount						= ISNULL(Amount, 0)			, @MainCurrencyAmount			= MainCurrencyAmount			,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate					
		FROM REsOwnersContractsRenewals
	WHERE ID = @ID

	SELECT @OwnersContractMainTypeID = OwnersContractMainTypeID
		FROM REsOwnersContractTypes 
	WHERE ID = @OwnerContractTypeID

	SELECT	@AccrualTypeID				= AccrualTypeID				,
		--	@CreateAccruals				= ISNULL(CreateAccruals,0)	,
			@AccrualLedgerAccountID		= AccrualLedgerAccountID	,
			@ExpenseLedgerAccountID		= LedgerAccountID			
		FROM REsOwnersContractTypes
	WHERE ID = @OwnerContractTypeID

	IF @OwnerContractsStatusID = 'Requested'
	BEGIN
		
		IF @OwnerContractTypeID IS NULL
		BEGIN

			SET @ErrorMessage = 'Owner Contract Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع عقد المالك غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @AccrualTypeID IS NOT NULL
			--ISNULL(@CreateAccruals,0) = 1
		BEGIN
						
			IF @AccrualLedgerAccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Accrual Ledger Account is not defind in Owner Contract Type : ' + @OwnersContractMainTypeID
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'حساب المستحقات المالي غير معرف في نوع عقد المالك :  ' + @OwnersContractMainTypeID

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		IF @FromDate IS NULL OR @ToDate IS NULL
		BEGIN

			SET @ErrorMessage = 'Contract Start Date or End Date is not defind'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ بداية العقد او النهاية غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @OwnersContractMainTypeID = 'Management'
		BEGIN

			UPDATE REsOwnersContracts
				SET OwnerContractStatusID	= 'Approved'	,
					PostedUser				= @UserID		,
					PostedDate				= GETDATE()
			WHERE ID = @ID

		END

		ELSE IF @OwnersContractMainTypeID = 'Renting'
		BEGIN
			
			IF @AccountTypeID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			IF @AccountCode IS NULL
			BEGIN
					
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
			BEGIN

				SET @ErrorMessage = 'Account Type should be Customer or Vendor'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @PropertyAmount	 = @Amount
			
			UPDATE REsOwnersContractsSchedule
				SET ScheduleStatusID	= 'Active'			,
					OwnerContractID		= @OwnerContractID
			WHERE RenewID = @ID

			SET @TotalAmount		= 0
			SET @SettledAmount		= 0
			SET @RemainingAmount	= 0

			SELECT	@TotalAmount		= ISNULL(SUM(Amount				) , 0 )	,
					@SettledAmount		= ISNULL(SUM(SettledAmount		) , 0 )	,
					@RemainingAmount	= ISNULL(SUM(RemainingAmount	) , 0 )
				FROM REsOwnersContractsSchedule 
			WHERE OwnerContractID	= @OwnerContractID
						
			UPDATE REsOwnersContracts
				SET TotalAmount				= @TotalAmount		,
					TotalSettledAmount		= @SettledAmount	,
					TotalRemainingAmount	= @RemainingAmount
			WHERE ID = @OwnerContractID

		END

		UPDATE REsOwnersContractsRenewals
			SET OwnerContractRenewalStatusID	= 'Approved'	,
				PostedUser						= @UserID		,
				PostedDate						= GETDATE()
		WHERE ID = @ID


	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsOwnersContractsRenewals_FirstApprove

CREATE PROCEDURE[dbo].[REsOwnersContractsRenewals_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
			
	DECLARE @PropertyContractStatusID	VARCHAR(50)	
			
	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT @PropertyContractStatusID = OwnerContractRenewalStatusID		
		FROM REsOwnersContractsRenewals
	WHERE ID = @ID

	IF @PropertyContractStatusID = 'Calculated'
	BEGIN

		UPDATE REsOwnersContractsRenewals
			SET OwnerContractRenewalStatusID = 'Requested'	
		WHERE ID = @ID

	END	
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Calculated' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون محسوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsOwnersContractsRenewals_Reject

CREATE PROCEDURE[dbo].[REsOwnersContractsRenewals_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
			
	DECLARE @PropertyContractStatusID	VARCHAR(50)	

	DECLARE	@ErrorMessage				VARCHAR(500)

	SELECT @PropertyContractStatusID = OwnerContractRenewalStatusID
		FROM REsOwnersContractsRenewals
	WHERE ID = @ID

	IF @PropertyContractStatusID IN('Created','Calculated')
	BEGIN

		DELETE FROM REsOwnersContractsSchedule
			WHERE RenewID = @ID

		UPDATE REsOwnersContractsRenewals
			SET OwnerContractRenewalStatusID	= 'Rejected'	,
				PostedUser						= @UserID		,
				PostedDate						= GETDATE()
		WHERE ID = @ID

	END	
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status should be Calculated or created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون محسوبة او منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsOwnersContractsRenewals_ReturnBeginStep

CREATE PROCEDURE[dbo].[REsOwnersContractsRenewals_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractStatusID	VARCHAR(50)	

	DECLARE	@ErrorMessage				VARCHAR(500)

	SELECT @PropertyContractStatusID = OwnerContractRenewalStatusID
		FROM REsOwnersContractsRenewals
	WHERE ID = @ID

	IF @PropertyContractStatusID = 'Requested'
	BEGIN

		UPDATE REsOwnersContractsRenewals
			SET OwnerContractRenewalStatusID = 'Calculated'	
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status should be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsProperties_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsProperties_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertySeqID			INT					DECLARE @PropertyStatusID		VARCHAR(50)								
	DECLARE @Code					VARCHAR(50)			DECLARE @PropertyDate			DATE
	DECLARE @OwnerContractID		INT					DECLARE @VendID					INT
	DECLARE @DurationID				VARCHAR(50)			DECLARE @DurationID_Service		VARCHAR(50)
	DECLARE @ParentID				INT					DECLARE @OwnerID				INT

	DECLARE @CurrencyID				VARCHAR(4)
	DECLARE @MainCurrencyID			VARCHAR(4)			DECLARE @ExchangeRate			DECIMAL(18,6)

	DECLARE @ServiceID				INT					DECLARE @ServiceAmount			DECIMAL(18,6)
			
	DECLARE	@TransCount				INT					DECLARE	@ErrorMessage			VARCHAR(250)

	SELECT  @Code				= Code				,
			@PropertyDate		= PropertyDate		,
			@PropertyStatusID	= PropertyStatusID	,
			@DurationID			= DurationID		,
			@CurrencyID			= CurrencyID		,
			@ParentID			= ParentID
		FROM REsProperties
	WHERE ID = @ID
	
	IF @PropertyStatusID = 'In Active'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @PropertySeqID	= PropertySeqID 
				FROM REsParameter
			WHERE ID = 1

			IF 	@PropertySeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@PropertySeqID			, 
													@CompanyID				, @PropertyDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsProperties
				SET Code = @Code
			WHERE ID = @ID
		
		END

	END

	--############# Currency #################
	BEGIN
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PropertyDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE REsProperties
			SET	CurrencyID				= @CurrencyID		,
				MainCurrencyID			= @MainCurrencyID	,
				ExchangeRate			= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################
	
	--############# Validation ###########

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)	
		FROM REsPropertyPrices
	WHERE PropertyID = @ID

	IF ISNULL(@TransCount, 0) = 0
	BEGIN
		
		INSERT INTO REsPropertyPrices
			(	CompanyID					, PropertyID		, Active		, DurationID	, 
				DescriptionEn				, DescriptionAr		, 
				DurationNumber				, InstallmentNumber	, 
				CurrencyID					, RentAmount		, SalesAmount	, UpdateDate
			)
		VALUES
			(	@CompanyID					, @ID				, 1				, 'Year'		, 
				'Default price for duration', 'Default price For Duration'		, 
				100							, 1					, 
				@CurrencyID					, 0					, 0				, NULL
			)

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)	
		FROM REsPropertyPrices
	WHERE PropertyID	= @ID
	  AND CurrencyID	<> @CurrencyID
		 
	IF ISNULL(@TransCount, 0) > 0
	BEGIN
		
		SET @ErrorMessage = 'There are Prices Currency different than Property Currency'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد عملة في التسعير مختلفة عن عملة العقار'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM REsPropertyServices
	WHERE PropertyID	= @ID
	  AND CurrencyID	<> @CurrencyID
		 
	IF ISNULL(@TransCount, 0) > 0
	BEGIN
		
		SET @ErrorMessage = 'There are Services Currency different than Property Currency'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد عملة في الخدمات مختلفة عن عملة العقار'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM REsPropertyCustody
	WHERE PropertyID	= @ID
	  AND CurrencyID	<> @CurrencyID
		 
	IF ISNULL(@TransCount, 0) > 0
	BEGIN
		
		SET @ErrorMessage = 'There are Custody Currency different than Property Currency'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد عملة في عهدة العقار مختلفة عن عملة العقار'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	SET @TransCount = 0

	SELECT	@TransCount = COUNT(ID)	
		FROM REsPropertyServices
	WHERE PropertyID		= @ID
		AND PropertyPriceID	IS NULL
		AND @DurationID		= 'Day'
		AND DurationID		IN ('Month' , 'Year' )
		 
	IF ISNULL(@TransCount, 0) > 0
	BEGIN
		
		SET @ErrorMessage = 'The duration of services should be only days '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات ايام فقط ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT	@TransCount = COUNT(ID)	
		FROM REsPropertyServices
	WHERE PropertyID		= @ID
		AND PropertyPriceID	IS NULL
		AND @DurationID		= 'Month'
		AND DurationID		= 'Year'
		 
	IF ISNULL(@TransCount, 0) > 0
	BEGIN
		
		SET @ErrorMessage = 'The duration of services should be for months or days only '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات اشهر او ايام فقط ' 

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END
		
	SET @TransCount = 0

	SELECT @TransCount = COUNT(PS.ID)	
		FROM REsPropertyServices  PS
			INNER JOIN REsPropertyPrices PP ON PS.PropertyPriceID = PP.ID 
	WHERE PP.PropertyID = @ID
	  AND PP.DurationID = 'Day'
	  AND PS.DurationID	IN ('Month' , 'Year' )
		 
	IF ISNULL(@TransCount, 0) > 0
	BEGIN
		
		SET @ErrorMessage = 'The duration of services should be only days '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات ايام فقط ' 

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT	@TransCount = COUNT(PS.ID)	
		FROM REsPropertyServices  PS
			INNER JOIN REsPropertyPrices PP ON PS.PropertyPriceID = PP.ID 
	WHERE PP.PropertyID = @ID
	  AND PP.DurationID = 'Month'
	  AND PS.DurationID	= 'Year'
		 
	IF @TransCount > 0
	BEGIN
		
		SET @ErrorMessage = 'The duration of services should be for months or days only '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات اشهر او ايام فقط ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	--############# Validation ###########
	
	IF @ParentID IS NOT NULL
	BEGIN
		
		SET @OwnerContractID	= NULL
		SET @OwnerID			= NULL

		SELECT	@OwnerContractID	= OwnerContractID ,
				@OwnerID			= OwnerID
			FROM REsProperties
		WHERE ID = @ParentID

		UPDATE REsProperties
			SET OwnerContractID	= @OwnerContractID	,
				OwnerID			= @OwnerID
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE REsPropertyAllocation_Clear
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyAllocation_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @AllocationStatusID			VARCHAR(50)								
	
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT	@AllocationStatusID	= AllocationStatusID	
		FROM REsPropertyAllocation
	WHERE ID = @ID 

	IF @AllocationStatusID = 'Fetched'
	BEGIN
		
		DELETE FROM REsPropertyAllocationTrans
			WHERE AllocationID = @ID
           
		UPDATE REsPropertyAllocation
			SET AllocationStatusID = 'Created' 
		WHERE ID = @ID

	END
	ELSE
	BEGIN	
		
		SET @ErrorMessage = 'Status Must Be Fetched.'
		
		IF @LanguageID	= 2
			SET @ErrorMessage = 'الحاله يجب ان مجلوبه'	
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END

END



-- SQL_STORED_PROCEDURE REsPropertyAllocation_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyAllocation_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @PropertyAllocationSeqID	INT						DECLARE @AllocationStatusID				VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)				DECLARE @AllocationDate					DATE		

	DECLARE @OwnerContractID			INT						DECLARE @Properties						VARCHAR(250)
	DECLARE @OwnerContractTypeID		VARCHAR(50)

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)			DECLARE @LedgerAccountID				INT

	DECLARE @TotalAmount				DECIMAL(18,6)			DECLARE @TotalMainCurrencyAmount		DECIMAL(18,6)

	DECLARE @TransID					INT						DECLARE @CountID						INT

	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT	@Code				= Code					, @AllocationStatusID	= AllocationStatusID	, 
			@AllocationDate		= AllocationDate		, 
			@OwnerContractID	= OwnerContractID		, @Properties 			= Properties			,
			@CurrencyID			= CurrencyID
		FROM REsPropertyAllocation
	WHERE ID = @ID 

	
	IF @AllocationStatusID = 'Created'
	BEGIN
		
		SELECT @OwnerContractTypeID = OwnerContractTypeID 
			FROM REsOwnersContracts 
		WHERE ID = @OwnerContractID

		SELECT @LedgerAccountID = LedgerAccountID 
			FROM REsOwnersContractTypes
		WHERE ID = @OwnerContractTypeID

		IF @Code = '****'
		BEGIN
			
			SELECT @PropertyAllocationSeqID	= PropertyAllocationSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyAllocationSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property Allocation ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم توزيع الملكية غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@PropertyAllocationSeqID							, 
													@CompanyID				, @AllocationDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT		, 1 

			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsPropertyAllocation
				SET Code = @Code
			WHERE ID = @ID
		
		END

		IF @OwnerContractID IS NULL
		BEGIN
		
			
			SET @ErrorMessage = 'Please Enter Owner Contract' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الرجاء إدخال عقد المالك'

			RAISERROR(@ErrorMessage, 18 , 1 )
			RETURN

		END

		--############# Currency #################
		BEGIN

			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
			IF @CurrencyID IS NULL
			BEGIN
			
				SET @ErrorMessage = ' Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' لاتوجد عملة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyID IS NULL
			BEGIN
				
				SET @ErrorMessage = ' Main Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @AllocationDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN			
				
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			UPDATE REsPropertyAllocation
				SET CurrencyID			= @CurrencyID		,
					MainCurrencyID		= @MainCurrencyID	,
					ExchangeRate		= @ExchangeRate		,
					LedgerAccountID		= @LedgerAccountID
			WHERE ID = @ID

		END
		--############# Currency #################

		EXECUTE REsPropertyAllocation_Fetch NULL , @ID  , @CompanyID  , @UserID  , @LanguageID 

	END

	IF @AllocationStatusID = 'Fetched'
	BEGIN
		
		DECLARE REsPropertyAllocationTrans CURSOR FOR 
			SELECT ID 
				FROM REsPropertyAllocationTrans 
			WHERE AllocationID = @ID
				
		OPEN REsPropertyAllocationTrans
			
		FETCH NEXT FROM REsPropertyAllocationTrans INTO @TransID 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN 

			EXECUTE REsPropertyAllocationTrans_Create NULL , @TransID  , @CompanyID  , @UserID  , @LanguageID 

			FETCH NEXT FROM REsPropertyAllocationTrans INTO @TransID 

		END 

		CLOSE REsPropertyAllocationTrans 
		DEALLOCATE REsPropertyAllocationTrans

		SET @TotalAmount				= 0
		SET @TotalMainCurrencyAmount	= 0
		SET @CountID					= 0

		SELECT	@TotalAmount				= ISNULL(SUM(Amount),0)					,
				@TotalMainCurrencyAmount	= ISNULL(SUM(MainCurrencyAmount),0)		,
				@CountID					= COUNT(ID)
			FROM REsPropertyAllocationTrans 
		WHERE AllocationID = @ID

		UPDATE REsPropertyAllocation	
			SET Amount				= @TotalAmount				,
				MainCurrencyAmount	= @TotalMainCurrencyAmount
		WHERE ID = @ID 

	END

END



-- SQL_STORED_PROCEDURE REsPropertyAllocation_Fetch

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyAllocation_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @PropertyAllocationSeqID	INT						DECLARE @AllocationStatusID				VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)				DECLARE @AllocationDate					DATE
	DECLARE @LedgerAccountID			INT

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)

	DECLARE @OwnerContractID			INT						DECLARE @Properties						VARCHAR(250)
		
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT	@Code				= Code					, @AllocationStatusID	= AllocationStatusID	, 
			@AllocationDate		= AllocationDate		, 
			@OwnerContractID	= OwnerContractID		, @Properties 			= Properties			,
			@LedgerAccountID	= LedgerAccountID		 ,
			@CurrencyID			= CurrencyID			, @MainCurrencyID		= MainCurrencyID		,
			@ExchangeRate		= ExchangeRate
		FROM REsPropertyAllocation
	WHERE ID = @ID 

	IF @AllocationStatusID = 'Created'
	BEGIN
		
		SELECT @ID AS ID , ID AS PropertyID , DescriptionEn , DescriptionAr INTO #REsProperties
			FROM REsProperties
		WHERE ISNULL(@Properties , '')													<>''
		  AND DBO.Gen_MultiCheckBox_Compare (@Properties , CONVERT(VARCHAR(10) , ID))	= 1
		 
		IF ISNULL(@Properties , '') = ''
			SET @Properties = NULL

		INSERT INTO REsPropertyAllocationTrans
            (	CompanyID		, PropertyID		, DescriptionEn		, DescriptionAr		,
				AccountTypeID	, AccountID			, AccountCode		, LedgerAccountID	, 
				CurrencyID		, MainCurrencyID	, ExchangeRate		, Amount			, 
				ValidateCheck	, ValidateNote		, AllocationID		, 
				Note
			)
		SELECT	@CompanyID		, RP.ID				, RP.DescriptionEn	, RP.DescriptionAr	,
				AccountTypeID	, AccountID			, AccountCode		, @LedgerAccountID	, 
				@CurrencyID		, @MainCurrencyID	, @ExchangeRate		, 0					, 
				1				, NULL				, @ID				, 
				NULL
			FROM REsProperties RP
				LEFT JOIN REsPropertyContracts RPC ON RPC.ID								= RP.PropertyContractID  
														AND RPC.PropertyContractStatusID	= 'Approved'
		WHERE RP.OwnerContractID			= @OwnerContractID
		  AND (@Properties					IS NULL
			 OR RP.ID						IN (SELECT #REsProperties.PropertyID FROM #REsProperties WHERE ID = @ID))
		  AND RP.ID							NOT IN (SELECT ISNULL(ParentID, 0) FROM REsProperties)
		  AND PropertyStatusID				<> 'In Active'	 
        
		UPDATE REsPropertyAllocation
			SET AllocationStatusID = 'Fetched' 
		WHERE ID = @ID

	END
	ELSE
	BEGIN		

		SET @ErrorMessage = ' Status Must Be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsPropertyAllocation_FinalApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyAllocation_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @PropertyAllocationSeqID	INT						DECLARE @AllocationStatusID				VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)				DECLARE @VoucherDate					DATE		

	DECLARE @OwnerContractID			INT						DECLARE @Properties						VARCHAR(250)
	DECLARE @OwnerContractTypeID		VARCHAR(50)
	DECLARE	@DescriptionEn				VARCHAR(50)				DECLARE	@DescriptionAr					VARCHAR(50)

	DECLARE	@LedgerAccountID			VARCHAR(50)
	DECLARE @JournalNameID				INT						DECLARE @VoucherID						VARCHAR(50)
	DECLARE @ID_Journal					INT						DECLARE @ID_Journal_Trans				INT
	DECLARE @Note						VARCHAR(500)	
			
	DECLARE @LedgerAccountID_OUT		INT						DECLARE @OffsetLedgerAccountID_OUT		INT

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)			

	DECLARE @TotalAmount				DECIMAL(18,6)			DECLARE @TotalMainCurrencyAmount		DECIMAL(18,6)

	DECLARE @AccountTypeID				VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID					INT
	DECLARE @Amount						DECIMAL(18,6)			DECLARE @MainCurrencyAmount				DECIMAL(18,6)

	DECLARE @OrgID						INT						DECLARE @PropertyID						INT
	DECLARE	@PositionID					INT						DECLARE	@ProjectID						INT

	DECLARE @ReferenceDocument			VARCHAR(50)				DECLARE @ReferenceDate					DATE
	DECLARE @CreatedUser				INT						DECLARE @CreatedDate					DATE

	DECLARE @ReferenceTableName			VARCHAR(250)			DECLARE @ReferenceTableRecordID			INT

	DECLARE	@DimensionID				INT
	DECLARE	@DimensionSourceID			VARCHAR(50)				DECLARE @GroupByDimensions				VARCHAR(MAX)
	DECLARE	@ReferenceTableName_Dim		VARCHAR(250)			DECLARE @ReferenceTableRecordID_Dim		INT
	DECLARE	@ReferenceTableName_Dim_P	VARCHAR(250)			DECLARE @ReferenceTableRecordID_Dim_P	INT

	DECLARE @TransID					INT						DECLARE @CountID						INT

	DECLARE	@TransCount					INT						DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT	@Code						= Code					, @AllocationStatusID	= AllocationStatusID	, 
			@VoucherDate				= AllocationDate		, 
			@DescriptionEn				= DescriptionEn			, @DescriptionAr		= DescriptionAr			,  
			@OwnerContractID			= OwnerContractID		, @Properties 			= Properties			,
			@CurrencyID					= CurrencyID			, @LedgerAccountID		= LedgerAccountID		,
			@TotalMainCurrencyAmount	= MainCurrencyAmount	, @TotalAmount			= Amount			
		FROM REsPropertyAllocation
	WHERE ID = @ID 

	SET @ReferenceTableName		= 'REsPropertyAllocationTrans'
	SET @ReferenceTableRecordID	= @ID

	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

	IF @AllocationStatusID = 'Requsted'
	BEGIN
	
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID) 
			FROM REsPropertyAllocationTrans
		WHERE AllocationID				= @ID
		  AND ISNULL(ValidateCheck, 0)	= 0
			
		IF ISNULL(@TransCount , 0) > 0
		BEGIN
			
			SET @ErrorMessage = 'There are Error in Transaction '  
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد اخطاء في الحركات  ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN	

		END

		IF @LedgerAccountID IS NULL
		BEGIN
					
			SET @ErrorMessage = ' Ledger Account is not defined '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الحساب المالي غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN	

		END

		-- ### ### ### Create Journal ### ### ### START
		BEGIN

			SELECT  @JournalNameID = PropertyInvoiceJN
				FROM REsParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
								
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم دفتر القيد فارغ'
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ReferenceDocument			= NULL							SET @ReferenceDate			= NULL
			SET @MainCurrencyID				= DBO.Currency_GetMainCurrency(@CompanyID)
			SET	@ReferenceTableName			= 'AdminSimInvoices'
			SET	@ReferenceTableRecordID		= @ID							SET @CreatedDate			= GETDATE()
			SET @VoucherID					= @Code							SET @CreatedUser			= @UserID
			SET	@Note						= ''

			IF @MainCurrencyID IS NULL
			BEGIN
							
				SET @ErrorMessage = ' Main Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID				, @VoucherDate				,
													@ID_Journal			OUTPUT	, @VoucherID		 OUTPUT	, 
													@DescriptionEn				, @DescriptionAr			,						 
													@MainCurrencyID				, @ReferenceDocument		, @ReferenceDate		,
													@ReferenceTableName			, @ReferenceTableRecordID	,
													@CreatedUser				, @CreatedDate				, 
													@CompanyID					, @UserID					,
													@LanguageID					, @Note						, @ErrorMessage OUTPUT

		END
		-- ### ### ### Create Journal ### ### ### END

		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
															@ID_Journal_Trans	OUTPUT		, 0										,
															'Ledger'						, @LedgerAccountID						,
															0								, @TotalAmount							,
															0								, @TotalMainCurrencyAmount				,
															@CurrencyID						, @ExchangeRate							,
															NULL							, NULL									,
															NULL							,
															@DescriptionEn					, @DescriptionAr						,
															NULL							, NULL									,
															NULL							, NULL									,
															NULL							,
															NULL							, NULL									,
															NULL							,
															0								, 0										,
															NULL							,
															NULL							, NULL									,
															NULL							, NULL									,
															NULL							, NULL									,
															NULL							, NULL									,
															NULL							,
															@ReferenceTableName				, @ReferenceTableRecordID				,
															@Note							,
															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
															@CompanyID						, @UserID								,
															@LanguageID						, @ErrorMessage					OUTPUT
		

		SELECT	@DimensionSourceID	= DimensionSourceID ,
				@GroupByDimensions	= GroupByDimensions
			FROM HrCompanyParameters
		WHERE ForCompanyID = @CompanyID

		SELECT @ReferenceTableName_Dim = ReferenceTableName
			FROM HrGenDimensions
		WHERE ID = @DimensionSourceID

		SET @GroupByDimensions = REPLACE(@GroupByDimensions , ' ', '')
		SET @GroupByDimensions = ISNULL(@GroupByDimensions , '') 

		SELECT	ET.ID			EmpID		,
				ET.OrgID		OrgID		, 
				ET.PositionID	PositionID	, 
				ET.ProjectID	ProjectID
			INTO #HrEmpTable
			FROM REsPropertyAllocationTrans	PAT
				INNER JOIN HrEmpTable		ET ON PAT.AccountID = ET.ID 
		WHERE PAT.AccountTypeID				= 'Employee'
		  AND PAT.AllocationID				= @ID
		  AND ISNULL(PAT.ValidateCheck,0)	= 1

		DECLARE REsPropertyAllocationTrans CURSOR FOR 
			SELECT	PAT.ID		, AccountTypeID , AccountID				, 
					ET.OrgID	, ET.PositionID	, ET.ProjectID			,
					AccountCode	, PropertyID	,
					Amount		, MainCurrencyAmount	
				FROM REsPropertyAllocationTrans PAT
					LEFT JOIN #HrEmpTable		ET ON PAT.AccountID = ET.EmpID
			WHERE AllocationID = @ID
				
		OPEN REsPropertyAllocationTrans
			
		FETCH NEXT FROM REsPropertyAllocationTrans INTO @TransID		, @AccountTypeID	, @AccountID			, 
														@OrgID			, @PositionID		, @ProjectID			,
														@AccountCode	, @PropertyID		,
														@Amount			, @MainCurrencyAmount
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN 

			SET	@ReferenceTableRecordID = @TransID
			
			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																@ID_Journal_Trans	OUTPUT		, 0										,
																'Ledger'						, @LedgerAccountID						,
																@Amount							, 0										,
																@MainCurrencyAmount				, 0										,
																@CurrencyID						, @ExchangeRate							,
																NULL							, NULL									,
																NULL							,
																@DescriptionEn					, @DescriptionAr						,
																NULL							, NULL									,
																NULL							, NULL									,
																NULL							,
																NULL							, NULL									,
																NULL							,
																0								, 0										,
																NULL							,
																NULL							, NULL									,
																NULL							, NULL									,
																NULL							, NULL									,
																NULL							, NULL									,
																NULL							,
																@ReferenceTableName				, @ReferenceTableRecordID				,
																@Note							,
																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																@CompanyID						, @UserID								,
																@LanguageID						, @ErrorMessage					OUTPUT
			
			IF @AccountTypeID = 'Employee'
			BEGIN
				
				IF @DimensionSourceID IS NOT NULL
				BEGIN

					IF @DimensionSourceID = 'EmpID'
						SET @ReferenceTableRecordID_Dim = @AccountID
					ELSE IF @DimensionSourceID = 'OrgID'
						SET @ReferenceTableRecordID_Dim = @OrgID
					ELSE IF @DimensionSourceID = 'PositionID'
						SET @ReferenceTableRecordID_Dim = @PositionID
					ELSE IF @DimensionSourceID = 'ProjectID'
						SET @ReferenceTableRecordID_Dim = @ProjectID

				END

				EXECUTE Dimensions_CopyRecordByReference	NULL		, @ReferenceTableName_Dim	, @ReferenceTableRecordID_Dim	,
															NULL		, @ReferenceTableName		, @ReferenceTableRecordID		,
															1			, 1							,
															@CompanyID	, @UserID					, @LanguageID

				SET @DimensionID = NULL

				EXECUTE Dimensions_ValidateRecordByReference	@DimensionID		OUTPUT	,
																NULL						, NULL							,
																NULL						, NULL							, 
																NULL						, NULL							,
																NULL						, NULL							, 
																NULL						,
																NULL						, NULL							,
																NULL						, NULL							,
																NULL						, NULL							,
																NULL						, NULL							,
																100							, 0								,
																0							,
																0							, NULL							,
																0							, 0								,
																0							, 0								,
																NULL						, NULL							,
																NULL						,
																NULL						, 
																@ReferenceTableName			, @ReferenceTableRecordID		,
																1							, 1								,
																'REsPropertyAllocation'		, @ID							,
																@ReferenceTableName			, @ReferenceTableRecordID		,
																@UserID						, NULL							,
																0							,
																@CompanyID					, @UserID						,
																@LanguageID					, @ErrorMessage	OUTPUT

			END

			ELSE IF @AccountTypeID IS NULL
			BEGIN

				SET @ReferenceTableName_Dim_P		= 'REsProperties'
				SET @ReferenceTableRecordID_Dim_P	=  @PropertyID

				EXECUTE Dimensions_CopyRecordByReference	NULL		, @ReferenceTableName_Dim_P	, @ReferenceTableRecordID_Dim_P	,
															NULL		, @ReferenceTableName		, @ReferenceTableRecordID		,
															1			, 1							,
															@CompanyID	, @UserID					, @LanguageID

				SET @DimensionID = NULL

				EXECUTE Dimensions_ValidateRecordByReference	@DimensionID		OUTPUT	,
																NULL						, NULL							,
																NULL						, NULL							, 
																NULL						, NULL							,
																NULL						, NULL							, 
																NULL						,
																NULL						, NULL							,
																NULL						, NULL							,
																NULL						, NULL							,
																NULL						, NULL							,
																100							, 0								,
																0							,
																0							, NULL							,
																0							, 0								,
																0							, 0								,
																NULL						, NULL							,
																NULL						,
																NULL						, 
																@ReferenceTableName			, @ReferenceTableRecordID		,
																1							, 1								,
																'REsPropertyAllocation'		, @ID							,
																@ReferenceTableName			, @ReferenceTableRecordID		,
																@UserID						, NULL							,
																0							,
																@CompanyID					, @UserID						,
																@LanguageID					, @ErrorMessage	OUTPUT

			END

			FETCH NEXT FROM REsPropertyAllocationTrans INTO @TransID		, @AccountTypeID	, @AccountID			, 
															@OrgID			, @PositionID		, @ProjectID			,
															@AccountCode	, @PropertyID		,
															@Amount			, @MainCurrencyAmount

		END 

		CLOSE REsPropertyAllocationTrans 
		DEALLOCATE REsPropertyAllocationTrans

		IF @ID_Journal IS NOT NULL
			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT ,
												@CompanyID	, @UserID		, @LanguageID

		UPDATE REsPropertyAllocation 
			SET AllocationStatusID = 'Posted'		,
				LedgerVoucherID		= @VoucherID	,
				PostedUser			= @UserID		,
				PostedDate			= GETDATE()
		WHERE ID = @ID

		
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Should Be Requested ' 
			
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة أن تكون مطلوبة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsPropertyAllocation_FirstApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyAllocation_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @AllocationStatusID			VARCHAR(50)								
	
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT	@AllocationStatusID	= AllocationStatusID	
		FROM REsPropertyAllocation
	WHERE ID = @ID 

	IF @AllocationStatusID = 'Fetched'
	BEGIN
		
		UPDATE REsPropertyAllocation
			SET AllocationStatusID = 'Requsted'
		WHERE ID = @ID

	END
	ELSE
	BEGIN	
		
		SET @ErrorMessage = 'Status Must Be Fetched.'
		
		IF @LanguageID	= 2
			SET @ErrorMessage = 'الحاله يجب ان مجلوبه'	
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END
END



-- SQL_STORED_PROCEDURE REsPropertyAllocation_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyAllocation_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @AllocationStatusID			VARCHAR(50)
	
	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@AllocationStatusID	= AllocationStatusID	
		FROM REsPropertyAllocation
	WHERE ID = @ID 

	IF @AllocationStatusID IN ( 'Fetched','Requsted')
	BEGIN

		DELETE FROM REsPropertyAllocationTrans
			WHERE AllocationID = @ID

		UPDATE REsPropertyAllocation
			SET AllocationStatusID	= 'Rejected'	,
				PostedDate			= GETDATE()		,
				PostedUser			= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Must Be Fetched or Requsted .'

		IF @LanguageID	= 2
			SET @ErrorMessage = 'الحاله يجب ان مجلوبه او مطلوبه'	

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END

END



-- SQL_STORED_PROCEDURE REsPropertyAllocation_ReturnBeginStep
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyAllocation_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @AllocationStatusID			VARCHAR(50)
	
	DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@AllocationStatusID	= AllocationStatusID	
		FROM REsPropertyAllocation
	WHERE ID = @ID 

	IF @AllocationStatusID = 'Requsted'
	BEGIN
		
		UPDATE REsPropertyAllocation
			SET AllocationStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN	
		
		SET @ErrorMessage = 'Status Must Be Requsted.'
		
		IF @LanguageID	= 2
			SET @ErrorMessage = 'الحاله يجب ان مطلوبه'	
		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	
	END
END



-- SQL_STORED_PROCEDURE REsPropertyAllocationTrans_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyAllocationTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @CurrencyID					VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate				DECIMAL(18,6)

	DECLARE @LedgerAccountID			INT
	DECLARE @Amount						DECIMAL(18,6)			DECLARE @MainCurrencyAmount				DECIMAL(18,6)

	DECLARE	@ValidateCheck				BIT						DECLARE	@ValidateNote					VARCHAR(MAX)

	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT	@Amount				= Amount		, @LedgerAccountID	= LedgerAccountID		,
			@CurrencyID			= CurrencyID	, @MainCurrencyID	= MainCurrencyID	,
			@ExchangeRate		= ExchangeRate	
		FROM REsPropertyAllocationTrans
	WHERE ID = @ID 

	UPDATE REsPropertyAllocationTrans
		SET ValidateCheck	= 1		,
			ValidateNote	= ''
	WHERE ID = @ID

	IF ISNULL(@Amount,0) <= 0 
	BEGIN
		
		UPDATE REsPropertyAllocationTrans
			SET ValidateCheck	= 0					,
				ValidateNote	= 'Amount is Zero'
		WHERE ID = @ID
		
	END

	IF @LedgerAccountID IS NULL
	BEGIN 
		
		UPDATE REsPropertyAllocationTrans
			SET ValidateCheck	= 0													,
				ValidateNote	= ValidateNote + 'Ledger Account is not defiend'
		WHERE ID = @ID

	END

	SET @MainCurrencyAmount = 0

	SET @MainCurrencyAmount	= @Amount * @ExchangeRate

	SET @MainCurrencyAmount	 = DBO.Currency_GetRoundedValue(@MainCurrencyAmount	, @MainCurrencyID, -1)

	UPDATE REsPropertyAllocationTrans
		SET MainCurrencyAmount	= @MainCurrencyAmount
	WHERE ID = @ID 

END



-- SQL_STORED_PROCEDURE REsPropertyClaim_Clear

CREATE PROCEDURE[dbo].[REsPropertyClaim_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyClaimID			INT						
	DECLARE @PropertyClaimStatusID		VARCHAR(50)	

	SELECT	@PropertyClaimID			= ID					, 
			@PropertyClaimStatusID		= PropertyClaimStatusID	
		FROM REsPropertyClaim
	WHERE ID = @ID

	IF @PropertyClaimStatusID = 'Fetched'
	BEGIN
		
		DELETE REsPropertyClaimTrans 
			WHERE PropertyClaimID = @PropertyClaimID

		DELETE REsPropertyClaimTransDetails
			WHERE PropertyClaimID = @PropertyClaimID

		UPDATE REsPropertyClaim
			SET PropertyClaimStatusID = 'Created'	
		WHERE ID = @ID

	END	

END


-- SQL_STORED_PROCEDURE REsPropertyClaim_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyClaim_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyClaimSeqID				INT						DECLARE @PropertyClaimStatusID			VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyClaimDate				DATE

	DECLARE	@FetchUntilDate					DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					DECIMAL(18, 6)
	
	DECLARE	@TransID						INT	
	DECLARE	@TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code							= Code						,
			@PropertyClaimStatusID			= PropertyClaimStatusID		,
			@PropertyClaimDate				= PropertyClaimDate			,
			@CurrencyID						= CurrencyID
		FROM REsPropertyClaim
	WHERE ID = @ID
	
	IF @PropertyClaimStatusID = 'Created' 
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @PropertyClaimSeqID	= PropertyClaimSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyClaimSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property Claim ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@PropertyClaimSeqID	, 
													@CompanyID				, @PropertyClaimDate	, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsPropertyClaim
				SET Code = @Code
			WHERE ID = @ID

		END

	END	

	--############# Currency #################
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)

		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency IS NULL '

			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main Currency IS NULL ' 

			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PropertyClaimDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN

			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '

			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE REsPropertyClaim
			SET CurrencyID			= @CurrencyID		,
				MainCurrencyID		= @MainCurrencyID	,
				ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################

	DECLARE REsPropertyClaimTrans CURSOR FOR
		SELECT ID
			FROM REsPropertyClaimTrans 
		WHERE PropertyClaimID	= @ID

	OPEN REsPropertyClaimTrans

	FETCH NEXT FROM REsPropertyClaimTrans INTO	@TransID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		EXECUTE REsPropertyClaimTrans_Create NULL , @TransID , @CompanyID , @UserID , @LanguageID

		FETCH NEXT FROM REsPropertyClaimTrans INTO	@TransID
	END

	CLOSE REsPropertyClaimTrans
	DEALLOCATE REsPropertyClaimTrans

END


-- SQL_STORED_PROCEDURE REsPropertyClaim_Delete



-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyClaim_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsPropertyClaim_Fetch
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,1-8-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyClaim_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PropertyClaimID				INT						DECLARE @PropertyClaimStatusID			VARCHAR(50)
	DECLARE @PropertyClaimDate				DATE					DECLARE @PropertyClaimCode				VARCHAR(50)	
	DECLARE	@FetchUntilDate					DATE
	
	DECLARE @CustID							INT						DECLARE	@PropertyContractID				INT
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)

	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)			DECLARE	@AccountNameEn					VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT						DECLARE	@PaymentTermID					INT	
	
	DECLARE @EmpStatusID					VARCHAR(50)				DECLARE	@EmpCurrencyID					VARCHAR(4)

	DECLARE @AccountTypeID_Trans			VARCHAR(50)				DECLARE @AccountCode_Trans				VARCHAR(50)	
	DECLARE @AccountID_Trans				INT	

	DECLARE	@PropertyClaimTransID			INT						DECLARE @CompanyID_Trans				INT
	DECLARE @CustID_Trans					INT						DECLARE	@PropertyContractID_Trans		INT
	DECLARE	@ScheduleAmount_Sum				DECIMAL(18,6)			DECLARE	@ScheduleDate					DATE			
	DECLARE	@ScheduleTax_Sum				DECIMAL(18,6)			DECLARE	@ScheduleNetTotalAfterTax_Sum	DECIMAL(18,6)
	DECLARE	@CurrencyID_Trans				VARCHAR(4)

	DECLARE @ContractScheduleTypeID			VARCHAR(50)				DECLARE @PropertyContractDurationID		VARCHAR(50)

	DECLARE @DescriptionAr					VARCHAR(250)			DECLARE @DescriptionEn					VARCHAR(250)
	DECLARE @Note							VARCHAR(MAX)
	
	DECLARE	@Amount_Sum						DECIMAL(18,6)			DECLARE	@TaxAmount_Sum					DECIMAL(18,6)			
	DECLARE	@NetTotalAfterTax_Sum			DECIMAL(18,6)
		
	DECLARE	@TotalAmount					DECIMAL(18,6)
	DECLARE	@TotalTax						DECIMAL(18,6)			DECLARE	@TotalAfterTax					DECIMAL(18,6)
	
	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@PropertyClaimID		= ID					, @FetchUntilDate			= FetchUntilDate			,
			@PropertyClaimDate		= PropertyClaimDate		, @PropertyClaimStatusID	= PropertyClaimStatusID		,
			@PropertyClaimCode		= Code					,
			@AccountTypeID			= AccountTypeID			, @AccountCode				= AccountCode				,
			@AccountID				= AccountID				,
			@PropertyContractID		= PropertyContractID	,
			@DescriptionEn			= DescriptionEn			, @DescriptionAr			= DescriptionAr				,
			@CurrencyID				= CurrencyID			, @ExchangeRate				= ExchangeRate				,
			@MainCurrencyID			= MainCurrencyID			
		FROM REsPropertyClaim
	WHERE ID = @ID
		
	IF @PropertyClaimStatusID = 'Created'
	BEGIN
		
		DELETE REsPropertyClaimTrans 
			WHERE PropertyClaimID = @PropertyClaimID

		DELETE REsPropertyClaimTransDetails
			WHERE PropertyClaimID = @PropertyClaimID
		
		DECLARE REsPropertyContractSchedule CURSOR FOR
			SELECT	PCS.CompanyID				, PCS.PropertyContractID		, PCS.AccountID		, 
					PCS.CurrencyID				, PCS.AccountTypeID				, PCS.AccountCode	
				FROM REsPropertyContractSchedule PCS
						INNER JOIN REsPropertyContracts PC ON PCS.PropertyContractID = PC.ID
					WHERE PCS.PropertyContractID					= ISNULL(@PropertyContractID	, PCS.PropertyContractID)
					  AND PCS.AccountTypeID							= ISNULL(@AccountTypeID			, PCS.AccountTypeID		)
					  AND PCS.AccountID								= ISNULL(@AccountID				, PCS.AccountID			)
					  AND PCS.DATE 									<=ISNULL(@FetchUntilDate		, PCS.Date				)
					  AND PCS.ContractScheduleStatusID				= 'Active'
					  AND PC.PropertyContractStatusID				IN('Approved' , 'Renewed' )
					  AND PCS.CurrencyID							= @CurrencyID
					  AND ISNULL(PC.AutomaticContract,0)			= 0
					GROUP BY PCS.CompanyID , PCS.PropertyContractID , PCS.AccountID		, 
							PCS.CurrencyID , PCS.AccountTypeID		, PCS.AccountCode	
						ORDER BY AccountID
				
		OPEN REsPropertyContractSchedule
			
		FETCH NEXT FROM REsPropertyContractSchedule INTO	@CompanyID_Trans		, @PropertyContractID_Trans		, @AccountID_Trans	, 
															@CurrencyID_Trans		, @AccountTypeID_Trans			, @AccountCode_Trans
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			IF @AccountTypeID_Trans IS NOT NULL 
			BEGIN
			
				IF @AccountCode_Trans IS NULL
				BEGIN
					
					SET @ErrorMessage = 'Account Code is not defined'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				ELSE IF @AccountID_Trans IS NULL
				BEGIN
									
					SET @ErrorMessage = 'Account ID is not defined'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'رقم الحساب غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @AccountTypeID_Trans = 'Vendor'
				BEGIN

					SELECT	@AccountNameAr				= DescriptionAr			,
							@AccountNameEn				= DescriptionEn			,
							@AccountPostingProfileID	= VendPostingProfileID
						FROM VendTable
					WHERE ID = @AccountID_Trans

				END

				ELSE IF @AccountTypeID_Trans = 'Customer'
				BEGIN

					SELECT	@AccountNameAr				= DescriptionAr			,
							@AccountNameEn				= DescriptionEn			,
							@AccountPostingProfileID	= CustPostingProfileID
						FROM CustTable
					WHERE ID = @AccountID_Trans

				END

				ELSE IF @AccountTypeID_Trans = 'Employee'
				BEGIN
				
					SELECT	@AccountNameAr	= FullNameAr	,
							@AccountNameEn	= FullNameEn	,
							@EmpStatusID	= EmpStatusID
						FROM HrEmpTable
					WHERE ID = @AccountID_Trans

					IF @EmpStatusID <> 'On Duty'
					BEGIN

						SET @ErrorMessage = 'Employee Status Must Be On Duty'
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					IF @EmpCurrencyID <> @CurrencyID
					BEGIN
						
						SET @ErrorMessage = 'Employee Currency must be equal Currency '
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'Employee Currency must be equal Currency '

						RAISERROR(@ErrorMessage , 18 , 1)

						RETURN
					END

				END

				ELSE IF @AccountTypeID_Trans NOT IN ('Customer' , 'Vendor' , 'Employee')
				BEGIN
									
					SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			END

			ELSE
			BEGIN
				
				SET @ErrorMessage = 'Account type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			INSERT INTO REsPropertyClaimTrans
				(	CompanyID				, PropertyClaimID			, PropertyContractID			, 
					AccountID				, AccountTypeID				, AccountCode					,
					DescriptionEn			, DescriptionAr				, 
					Amount					, TaxAmount					, NetTotalAfterTax				,
					CurrencyID				, MainCurrencyID			, ExchangeRate					, 
					CreatedUser				, CreatedDate				, 
					PostedUser				, PostedDate				, Note
				)
			VALUES
				(	@CompanyID_Trans		, @PropertyClaimID			, @PropertyContractID_Trans		, 
					@AccountID_Trans		, @AccountTypeID_Trans		, @AccountCode_Trans			, 
					@AccountNameEn			, @AccountNameAr			,
					0						, 0							, 0								,
					@CurrencyID_Trans		, @MainCurrencyID			, 1								, 
					@UserID					, GETDATE()					, 
					NULL					, NULL						, ''
				)

			SET @PropertyClaimTransID	= SCOPE_IDENTITY()

			INSERT INTO REsPropertyClaimTransDetails
				(	CompanyID					, PropertyClaimID					, PropertyClaimTransID		, 
					PropertyContractID			, PropertyContractScheduleID		, ContractServiceID			,
					AccountID					, AccountTypeID						, AccountCode				,
					DescriptionEn				, DescriptionAr						, ScheduleDate				,
					ContractScheduleTypeID		, PropertyContractDurationID		, InstallmentNumber			,
					Amount						, TaxGroupID						, TaxAmount					, NetTotalAfterTax		,
					CurrencyID					, MainCurrencyID					, ExchangeRate				,
					LedgerAccountID				, Note
				)
			SELECT	PCS.CompanyID				, @PropertyClaimID					, @PropertyClaimTransID		, 
					PCS.PropertyContractID		, PCS.ID							, PCS.ContractServiceID		,
					PCS.AccountID				, PCS.AccountTypeID					, PCS.AccountCode			,
					PC.DescriptionEn			, PC.DescriptionAr					, PCS.Date					, 
					PCS.ContractScheduleTypeID	, PCS.PropertyContractDurationID	, PCS.InstallmentNumber		,
					PCS.Amount					, PCS.TaxGroupID					, PCS.TaxAmount				, PCS.NetTotalAfterTax	, 	
					PCS.CurrencyID				, PCS.MainCurrencyID				, PCS.ExchangeRate			,  
					PCS.LedgerAccountID			, PCS.Note
				FROM REsPropertyContractSchedule PCS
						INNER JOIN REsPropertyContracts PC ON PCS.PropertyContractID = PC.ID
			 WHERE PCS.PropertyContractID			= @PropertyContractID_Trans
			   AND PCS.AccountTypeID				= @AccountTypeID_Trans
			   AND PCS.AccountID					= @AccountID_Trans
			   AND PCS.DATE 						<=ISNULL(@FetchUntilDate	,  Date)
			   AND PCS.ContractScheduleStatusID		= 'Active'
			   AND PC.PropertyContractStatusID		IN ('Approved' , 'Renewed' )
			   AND NOT EXISTS ( SELECT PropertyContractScheduleID FROM REsPropertyClaimTransDetails PCTD
										INNER JOIN REsPropertyClaim PClm ON PClm.ID = PCTD.PropertyClaimID
									WHERE PCTD.PropertyContractScheduleID = PCS.ID
									  AND PClm.PropertyClaimStatusID NOT IN ( 'Approved' , 'Posted' , 'Rejected'))

			SELECT	@Amount_Sum				= SUM(ISNULL(Amount , 0))			,
					@TaxAmount_Sum			= SUM(ISNULL(TaxAmount , 0))		,
					@NetTotalAfterTax_Sum	= SUM(ISNULL(NetTotalAfterTax , 0)) 
				FROM REsPropertyClaimTransDetails
			WHERE PropertyClaimTransID = @PropertyClaimTransID

			SET @Amount_Sum					= DBO.Currency_GetRoundedValue(@Amount_Sum				, @CurrencyID, -1)
			SET @TaxAmount_Sum				= DBO.Currency_GetRoundedValue(@TaxAmount_Sum			, @CurrencyID, -1)
			SET @NetTotalAfterTax_Sum		= DBO.Currency_GetRoundedValue(@NetTotalAfterTax_Sum	, @CurrencyID, -1)

			UPDATE REsPropertyClaimTrans
				SET Amount				= @Amount_Sum				,
					TaxAmount			= @TaxAmount_Sum			,		
					NetTotalAfterTax	= @NetTotalAfterTax_Sum
			WHERE ID = @PropertyClaimTransID

		FETCH NEXT FROM REsPropertyContractSchedule INTO	@CompanyID_Trans		, @PropertyContractID_Trans		, @AccountID_Trans	, 
															@CurrencyID_Trans		, @AccountTypeID_Trans			, @AccountCode_Trans
		
		END 
		CLOSE REsPropertyContractSchedule 
		DEALLOCATE REsPropertyContractSchedule

		UPDATE REsPropertyClaim
			SET PropertyClaimStatusID = 'Fetched'						
		WHERE ID = @ID
		
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مُنشأة' 

		RAISERROR(@ErrorMessage, 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsPropertyClaim_FinalApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyClaim_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	
	DECLARE @PropertyClaimSeqID				INT						DECLARE @PropertyClaimStatusID			VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyClaimDate				DATE

	DECLARE	@FetchUntilDate					DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT

	DECLARE @PropertyContractID				INT						DECLARE @PropertyContractMainTypeID		VARCHAR(50)

	DECLARE	@TransID						INT						DECLARE @PropertyInvoiceID				INT	

	DECLARE @TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT  @Code					= Code						,
			@PropertyClaimStatusID	= PropertyClaimStatusID		,
			@PropertyClaimDate		= PropertyClaimDate			,
			@CurrencyID				= CurrencyID
		FROM REsPropertyClaim
	WHERE ID = @ID

	IF @PropertyClaimStatusID = 'Requested'
	BEGIN

		DELETE REsPropertyClaimTrans
			WHERE PropertyClaimID		= @ID
			  AND ISNULL(Selected , 0)	= 0

		-- ###### Selected Transaction Validate #######
		SET @TransCount = 0

		SELECT @TransCount = Count(ID)
			FROM REsPropertyClaimTrans
		WHERE PropertyClaimID		= @ID
		 AND ISNULL(Selected , 0)	= 1

		IF @TransCount = 0
		BEGIN

			SET @ErrorMessage = ' Not Selected Any Transaction From Claim Transaction '

			IF @LanguageID =2
				SET @ErrorMessage = 'لم يتم أختيار اي حركة من حركات المطالبة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		-- ###### Selected Transaction Validate #######

		DECLARE REsPropertyClaimTrans CURSOR FOR
			SELECT ClmT.ID , PC.ID , PCTyp.PropertyContractMainTypeID
				FROM REsPropertyClaimTrans ClmT
						INNER JOIN REsPropertyContracts		PC		ON ClmT.PropertyContractID		= PC.ID
						INNER JOIN REsPropertyContractTypes PCTyp	ON PC.PropertyContractTypeID	= PCTyp.ID
					WHERE ClmT.PropertyClaimID		= @ID
					  AND ISNULL(ClmT.Selected , 0)	= 1

		OPEN REsPropertyClaimTrans

		FETCH NEXT FROM REsPropertyClaimTrans INTO	@TransID , @PropertyContractID , @PropertyContractMainTypeID

		WHILE @@FETCH_STATUS = 0
		BEGIN 

			IF @PropertyContractMainTypeID IN ('Rent','Sales')
			BEGIN
				
				SET @PropertyInvoiceID = NULL

				INSERT INTO REsPropertyInvoices
					(	CompanyID							, Code						, PropertyInvoiceDate				, PropertyInvoiceStatusID	, 
						PropertyClaimID						, PropertyClaimTransID		, PropertyContractID				, AccountTypeID				, 
						AccountCode							, AccountID					, PaymentTermID						, TaxGroupID				, 
						DescriptionEn						, DescriptionAr				, NetTotalBeforeDiscount			, 
						DiscountTotal						, NetTotalAfterDiscount		, TaxAmount							, NetTotalAfterTax			, 
						CurrencyID							, MainCurrencyID			, ExchangeRate						, 
						MainCurrencyNetTotalAfterDiscount	, MainCurrencyTotalTax		, MainCurrencyNetTotalAfterTax		, 
						ReceiptAmount						, MainCurrencyReceiptAmount	, ReceiptMethodID					, ReceiptMethodTypeID		, 
						ReceiptAccountTypeID				, ReceiptAccountCode		, ReceiptAccountID					, 
						ReceiptBankNameID					, ReceiptChequeID			, ReceiptChequeNumber				, 
						ReceiptChequeDate					, CashierID					, CashBookID						, LedgerVoucherID			, 
						CreatedUser							, CreatedDate				, PostedUser						, PostedDate				, 
						Note								)
				SELECT	@CompanyID							, '****'					, GETDATE()							, 'Created'					, 
						PropertyClaimID						, ID						, PropertyContractID				, AccountTypeID				, 
						AccountCode							, AccountID					, NULL								, NULL						, 
						DescriptionEn						, DescriptionAr				, Amount							, 
						0									, Amount					, TaxAmount							, NetTotalAfterTax			, 
						CurrencyID							, MainCurrencyID			, ExchangeRate						, 
						0									, 0							, 0									, 
						0									, 0							, NULL								, NULL						, 
						NULL								, NULL						, NULL								, 
						NULL								, NULL						, NULL								, 
						NULL								, NULL						, NULL								, NULL						, 
						@UserID								, GETDATE()					, NULL								, NULL						, 
						Note
					FROM REsPropertyClaimTrans
				WHERE ID = @TransID

				SET @PropertyInvoiceID = SCOPE_IDENTITY()
		
				EXECUTE REsPropertyInvoices_Create NULL , @PropertyInvoiceID , @CompanyID , @UserID , @LanguageID

				INSERT INTO REsPropertyInvoiceTrans
					(	CompanyID							, PropertyInvoiceID			, PropertyContractScheduleID	, PropertyContractID			,
						PropertyClaimID						, PropertyClaimTransID		, PropertyClaimTransDetailsID	, ScheduleDate					,
						AccountTypeID						, AccountCode				, AccountID						, ContractScheduleTypeID		, 						
						DescriptionEn						, DescriptionAr				, InstallmentNumber				,
						Amount								, NetTotalBeforeDiscount	, DiscountPerUnit				, PropertyContractDurationID	, 
						DiscountTotal						, NetTotalAfterDiscount		, 
						TaxGroupID							, TaxAmount					, NetTotalAfterTax				,
						CurrencyID							, MainCurrencyID			, ExchangeRate					,
						MainCurrencyNetTotalAfterDiscount	, MainCurrencyTaxAmount		, MainCurrencyNetTotalAfterTax	,
						LedgerAccountID						, Note						)
				SELECT	CompanyID							, @PropertyInvoiceID		, PropertyContractScheduleID	, PropertyContractID			,
						PropertyClaimID						, PropertyClaimTransID		, ID							, ScheduleDate					,
						AccountTypeID						, AccountCode				, AccountID						, ContractScheduleTypeID		, 	
						'Auto Invoice'						, 'Auto Invoice'			, InstallmentNumber				,
						Amount								, Amount					, 0								, PropertyContractDurationID	, 
						0									, Amount					, 
						TaxGroupID							, TaxAmount					, NetTotalAfterTax				,
						CurrencyID							, MainCurrencyID			, ExchangeRate					,
						0									, 0							, 0								,
						LedgerAccountID						, Note
					FROM REsPropertyClaimTransDetails
				WHERE PropertyClaimTransID = @TransID

				UPDATE REsPropertyInvoices
					SET PropertyInvoiceStatusID	= 'Prepared'
				WHERE ID = @PropertyInvoiceID

			END

			UPDATE PCS
				SET PCS.ContractScheduleStatusID = 'Invoiced'
			FROM REsPropertyContractSchedule PCS
				INNER JOIN REsPropertyClaimTransDetails PCTD ON PCS.ID = PCTD.PropertyContractScheduleID
			WHERE PCTD.PropertyClaimTransID	= @TransID 
			  AND PCTD.PropertyClaimID		= @ID

			FETCH NEXT FROM REsPropertyClaimTrans INTO	@TransID , @PropertyContractID , @PropertyContractMainTypeID

		END 

		CLOSE REsPropertyClaimTrans 
		DEALLOCATE REsPropertyClaimTrans
								
		UPDATE REsPropertyClaim
			SET PropertyClaimStatusID	= 'Approved'	,
				PostedUser				= @UserID		,
				PostedDate				= GETDATE()
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = ' Status should be Requested'
		
		IF @LanguageID=2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END	
	
END


-- SQL_STORED_PROCEDURE REsPropertyClaim_FirstApprove
-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyClaim_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyClaimSeqID				INT						DECLARE @PropertyClaimStatusID			VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyClaimDate				DATE

	DECLARE	@FetchUntilDate					DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT  @Code							= Code						,
			@PropertyClaimStatusID			= PropertyClaimStatusID		,
			@PropertyClaimDate				= PropertyClaimDate			,
			@CurrencyID						= CurrencyID
		FROM REsPropertyClaim
	WHERE ID = @ID

	IF @PropertyClaimStatusID = 'Fetched'
	BEGIN

		UPDATE REsPropertyClaim 
			SET PropertyClaimStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status should be fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون جلب' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyClaim_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyClaim_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyClaimID			INT
	DECLARE @PropertyClaimStatusID		VARCHAR(50)	

	DECLARE	@ErrorMessage				VARCHAR(250)


	SELECT	@PropertyClaimID			= ID					,
			@PropertyClaimStatusID		= PropertyClaimStatusID
		FROM REsPropertyClaim
	WHERE ID = @ID

	IF @PropertyClaimStatusID IN ( 'Created' , 'Fetched' )
	BEGIN

		DELETE REsPropertyClaimTrans 
			WHERE PropertyClaimID = @PropertyClaimID

		DELETE REsPropertyClaimTransDetails
			WHERE PropertyClaimID = @PropertyClaimID

		UPDATE REsPropertyClaim
			SET PropertyClaimStatusID	= 'Rejected'	,
				PostedDate				= GETDATE()		,
				PostedUser				= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status Should Be Created or Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة او مجلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsPropertyClaim_ReturnBeginStep
-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyClaim_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PropertyClaimSeqID				INT						DECLARE @PropertyClaimStatusID			VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyClaimDate				DATE

	DECLARE	@FetchUntilDate					DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code							= Code						,
			@PropertyClaimStatusID			= PropertyClaimStatusID		,
			@PropertyClaimDate				= PropertyClaimDate			,
			@CurrencyID						= CurrencyID
		FROM REsPropertyClaim
	WHERE ID = @ID

	IF @PropertyClaimStatusID = 'Requested'
	BEGIN

		UPDATE REsPropertyClaim 
			SET PropertyClaimStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status Should Be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبه' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyClaim_Validate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyClaim_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END


-- SQL_STORED_PROCEDURE REsPropertyClaimTrans_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyClaimTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)	
	DECLARE @PropertyClaimTransDate			DATE

	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)
	
	DECLARE	@ID_Trans						INT						DECLARE @ScheduleRemaining				DECIMAL(18,6)			
	DECLARE @ScheduleTaxRemaining			DECIMAL(18,6)			DECLARE	@Amount							DECIMAL(18,6)
	DECLARE	@TaxAmount						DECIMAL(18,6)			DECLARE	@NetTotalAfterTax				DECIMAL(18,6)
	DECLARE	@TaxAmount_Temp					DECIMAL(18,6)

	DECLARE	@Amount_Sum						DECIMAL(18,6)			DECLARE	@TaxAmount_Sum					DECIMAL(18,6)			
	DECLARE	@NetTotalAfterTax_Sum			DECIMAL(18,6)

	DECLARE	@TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @CurrencyID	= CurrencyID
		FROM REsPropertyClaimTrans
	WHERE ID = @ID
	
	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)	
		FROM REsPropertyClaimTransDetails
	WHERE PropertyClaimTransID	= @ID

	IF @TransCount > 0
	BEGIN

		SELECT	@Amount_Sum				= SUM(ISNULL(Amount , 0))			,
				@TaxAmount_Sum			= SUM(ISNULL(TaxAmount , 0))		,
				@NetTotalAfterTax_Sum	= SUM(ISNULL(NetTotalAfterTax , 0)) 
			FROM REsPropertyClaimTransDetails
		WHERE PropertyClaimTransID = @ID

		SET @Amount_Sum					= DBO.Currency_GetRoundedValue(@Amount_Sum, @CurrencyID, -1)
		SET @TaxAmount_Sum				= DBO.Currency_GetRoundedValue(@TaxAmount_Sum, @CurrencyID, -1)
		SET @NetTotalAfterTax_Sum		= DBO.Currency_GetRoundedValue(@NetTotalAfterTax_Sum, @CurrencyID, -1)

		UPDATE REsPropertyClaimTrans
			SET Amount				= @Amount_Sum				,
				TaxAmount			= @TaxAmount_Sum			,		
				NetTotalAfterTax	= @NetTotalAfterTax_Sum
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE REsPropertyContractClosing_Cancel







-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractClosing_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsPropertyContractClosing_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractClosing_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractClosingSeqID			INT					DECLARE @Code							VARCHAR(50)		
	DECLARE @PropertyContractClosingStatusID		VARCHAR(50)			DECLARE @PropertyContractClosingDate	DATE

	DECLARE @PropertyContractID						INT					DECLARE	@PropertyContractCode			VARCHAR(50)
	DECLARE @ContractAmount							DECIMAL(18,6)

	DECLARE @CurrencyID								VARCHAR(4)
	DECLARE @MainCurrencyID							VARCHAR(4)			DECLARE @ExchangeRate					INT

	DECLARE	@TransCount								INT					DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT  @Code								= Code								,
			@PropertyContractClosingStatusID	= PropertyContractClosingStatusID	,
			@PropertyContractClosingDate		= PropertyContractClosingDate		,
			@CurrencyID							= CurrencyID						,
			@PropertyContractID					= PropertyContractID						
		FROM REsPropertyContractClosing
	WHERE ID = @ID
	
	SELECT	@PropertyContractCode	= Code				,
			@ContractAmount			= NetTotalAfterTax
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID

	SET @TransCount		= 0

	SELECT @TransCount = COUNT(ID)
		FROM REsPropertyContractClosing
	WHERE PropertyContractID				= @PropertyContractID
	  AND PropertyContractClosingStatusID	NOT IN ('Rejected','Approved','Posted','Fully Paid','Partially Paid') 
	  AND ID								<> @ID

	IF @TransCount > 0
	BEGIN
			
		SET @ErrorMessage = 'There Is Unclosed Property Contract Closing For The Same Selected Property Contract '
									+ CONVERT(VARCHAR(10) , @PropertyContractID ) + ' Code : ' + @PropertyContractCode
		IF @LanguageID = 2
			SET @ErrorMessage = 'يوجد اغلاق عقد عقار غير مغلق لنفس عقد العقار المختار رقمه  : '
									+ CONVERT(VARCHAR(10) , @PropertyContractID ) + ' Code : ' + @PropertyContractCode

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	IF @PropertyContractClosingStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @PropertyContractClosingSeqID	= PropertyContractClosingSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyContractClosingSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property Contract Closing Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل اغلاق عقد العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@PropertyContractClosingSeqID	, 
													@CompanyID						, @PropertyContractClosingDate			, 
													@Code OUTPUT					, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsPropertyContractClosing
				SET Code			= @Code
			WHERE ID = @ID
		
		END
		
	END	

	--############# Currency #################
	BEGIN
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN
					
			SET @ErrorMessage = ' Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN
			
			SET @ErrorMessage = ' Main Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PropertyContractClosingDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE REsPropertyContractClosing
			SET CurrencyID			= @CurrencyID		,
				MainCurrencyID		= @MainCurrencyID	,
				ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM REsPropertyContracts
	WHERE ID				= @PropertyContractID
	  AND PropertyReceiveID IS NOT NULL

	IF @TransCount = 1
	BEGIN
		
		UPDATE REsPropertyContractClosing
			SET PropertyContractClosingStatusID = 'Received'
		WHERE ID = @ID

	END

END



-- SQL_STORED_PROCEDURE REsPropertyContractClosing_CreateReceive

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractClosing_CreateReceive] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @PropertyContractClosingID				INT					DECLARE @Code							VARCHAR(50)
	DECLARE @PropertyContractClosingStatusID		VARCHAR(50)			DECLARE @PropertyContractClosingDate	DATE
	
	DECLARE @PropertyContractID						INT					DECLARE	@PropertyContractCode			VARCHAR(50)
	DECLARE @ContractAmount							DECIMAL(18,6)

	DECLARE @AccountTypeID							VARCHAR(50)			DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID								INT
	DECLARE	@AccountNameAr							VARCHAR(250)		DECLARE	@AccountNameEn					VARCHAR(250)
	DECLARE @AccountPostingProfileID				INT

	DECLARE @EmpStatusID							VARCHAR(50)			DECLARE	@EmpCurrencyID					VARCHAR(4)

	DECLARE @DescriptionAr							VARCHAR(250)		DECLARE @DescriptionEn					VARCHAR(250)

	DECLARE @CurrencyID								VARCHAR(4)
	DECLARE @MainCurrencyID							VARCHAR(4)			DECLARE @ExchangeRate					INT

	DECLARE @PropertyReceiveID						INT					DECLARE @AutomaticContract				BIT

	DECLARE	@TransCount								INT					DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT  @PropertyContractClosingID			= ID								,		
			@Code								= Code								,
			@PropertyContractClosingStatusID	= PropertyContractClosingStatusID	,
			@PropertyContractClosingDate		= PropertyContractClosingDate		,
			@PropertyContractID					= PropertyContractID				,
			@AccountTypeID						= AccountTypeID						, 
			@AccountCode						= AccountCode						,
			@AccountID							= AccountID							,
			@CurrencyID							= CurrencyID						,
			@ExchangeRate						= ExchangeRate
		FROM REsPropertyContractClosing
	WHERE ID = @ID
	
	SELECT	@PropertyContractCode	= Code							,
			@ContractAmount			= ISNULL(NetTotalAfterTax, 0)	,
			@AutomaticContract		= ISNULL(AutomaticContract, 0)
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID

	IF @PropertyContractClosingStatusID = 'Created'
	BEGIN
		
		SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)
		SET @TransCount		= 0

		SELECT @TransCount = COUNT(ID)	
			FROM REsPropertyReceive
		WHERE PropertyContractID		= @PropertyContractID
		  AND PropertyReceiveStatusID	NOT IN ('Rejected','Approved','Posted','Fully Paid','Partially Paid') 

		IF @TransCount > 0
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'There Is Unclosed Property Receive For The Same Selected Property Contract '
										+ CONVERT(VARCHAR(10) , @PropertyContractID ) + ' Code : ' + @PropertyContractCode
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'يوجد استلام عقار غير مغلق لنفس عقد العقار المختار رقمه  : '
										+ CONVERT(VARCHAR(10) , @PropertyContractID ) + ' Code : ' + @PropertyContractCode

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(PC.ID)	
			FROM REsPropertyContracts PC
					INNER JOIN REsPropertyReceive PR ON PR.ID = PC.PropertyReceiveID
		WHERE PC.ID							= @PropertyContractID
		  AND PR.PropertyReceiveStatusID	IN ('Approved','Posted','Fully Paid','Partially Paid') 

		IF @TransCount > 0
		BEGIN
		
			
			SET @ErrorMessage = 'This Property Contract ID ' + CONVERT(VARCHAR(10) , @PropertyContractID ) 
										+ ' Code : ' + @PropertyContractCode + ' Is received '
			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا عقد العقار ' + CONVERT(VARCHAR(10) , @PropertyContractID ) 
										+ ' الرمز : ' + @PropertyContractCode + ' مستلمة '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END

		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				SELECT	@AccountNameAr	= FullNameAr	,
						@AccountNameEn	= FullNameEn	,
						@EmpStatusID	= EmpStatusID
					FROM HrEmpTable
				WHERE ID = @AccountID

				IF @EmpStatusID <> 'On Duty'
				BEGIN

					SET @ErrorMessage = 'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @EmpCurrencyID <> @CurrencyID
				BEGIN
					
					SET @ErrorMessage = 'Employee Currency must be equal Currency '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Employee Currency must be equal Currency '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor' , 'Employee')
			BEGIN

				SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		END

		ELSE
		BEGIN

			
			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @DescriptionEn = 'Property Receive For Property Contract : ' + @PropertyContractCode + ' - ' 
								+ @AccountNameEn

		SET @DescriptionAr = 'استلام العقار لعقد العقار ' + @PropertyContractCode + ' - '
								+ @AccountNameAr

		INSERT INTO REsPropertyReceive
			(	CompanyID					, AccountID				, AccountTypeID				, AccountCode	,
				PropertyContractID			, 
				Code						, PropertyReceiveDate	, PropertyReceiveStatusID	, 
				DescriptionEn				, DescriptionAr			, ContractAmount			, PenaltyAmount	, 
				CurrencyID					, ExchangeRate			, MainCurrencyID			, 
                PropertyContractClosingID	, LedgerVoucherID		, 
				CreatedUser					, CreatedDate			, PostedUser				, PostedDate	, 
				Note
			)
		VALUES
			(	@CompanyID					, @AccountID			, @AccountTypeID			, @AccountCode	,
				@PropertyContractID			, 
				'****'						, GETDATE()				, 'Created'					, 
				@DescriptionEn				, @DescriptionAr		, @ContractAmount			, 0				, 
				@CurrencyID					, @ExchangeRate			, @MainCurrencyID			, 
                @ID							, NULL					, 
				@UserID						, GETDATE()				, NULL						, NULL			, 
				''
			)
		
		SET @PropertyReceiveID = SCOPE_IDENTITY()

		IF @PropertyReceiveID IS NULL
		BEGIN
	
			SET @ErrorMessage = ' Property Receive transaction is not genereate '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم انشاء حركة استلام العقار '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE REsPropertyReceive_Create NULL , @PropertyReceiveID , @CompanyID , @UserID , @LanguageID

		IF @AutomaticContract = 1
		BEGIN
			EXECUTE REsPropertyReceive_FirstApprove NULL , @PropertyReceiveID , @CompanyID , @UserID , @LanguageID
			EXECUTE REsPropertyReceive_Validate		NULL , @PropertyReceiveID , @CompanyID , @UserID , @LanguageID
			EXECUTE REsPropertyReceive_FinalApprove NULL , @PropertyReceiveID , @CompanyID , @UserID , @LanguageID
		END
	END

END



-- SQL_STORED_PROCEDURE REsPropertyContractClosing_Delete



-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyContractClosing_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsPropertyContractClosing_FinalApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractClosing_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractClosingID				INT					DECLARE @Code							VARCHAR(50)	
	DECLARE @PropertyContractClosingStatusID		VARCHAR(50)			DECLARE @PropertyContractClosingDate	DATE
	DECLARE @PropertyContractID						INT					DECLARE	@PropertyContractCode			VARCHAR(50)	

	DECLARE	@TransCount								INT					DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@PropertyContractClosingID				= ID								,  
			@Code									= Code								,
			@PropertyContractClosingStatusID		= PropertyContractClosingStatusID	,
			@PropertyContractClosingDate			= PropertyContractClosingDate		,
			@PropertyContractID						= PropertyContractID
		FROM REsPropertyContractClosing
	WHERE ID = @ID

	SELECT @PropertyContractCode = Code
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID

	IF @PropertyContractClosingStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM REsPropertyContracts
		WHERE ID				= @PropertyContractID
		  AND PropertyReceiveID IS NULL

		IF @TransCount > 0
		BEGIN		
			
			SET @ErrorMessage = 'This Contract ' + CONVERT(VARCHAR(10) , @PropertyContractID ) 
										+ ' Code : ' + @PropertyContractCode + ' must be received '
			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا العقد ' + CONVERT(VARCHAR(10) , @PropertyContractID ) 
										+ ' الرمز : ' + @PropertyContractCode + ' يجب استلامها '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		UPDATE REsPropertyContracts
			SET PropertyContractClosingID = @ID
		WHERE ID = @PropertyContractID

		-- Update REsEvaluatorsContracts
		UPDATE REsPropertyContractClosing
			SET PropertyContractClosingStatusID		= 'Approved'	,
				PostedUser							= @UserID		,
				PostedDate							= GETDATE()		
		WHERE ID = @ID

		UPDATE REsProperties 
			SET PropertyStatusID		= 'Active'		,
				PropertyQuotationID		= NULL			,
				PropertyContractID		= NULL 
		WHERE PropertyContractID		= @PropertyContractID
		  AND PropertyStatusID			= 'Used'
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Must Be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsPropertyContractClosing_FirstApprove
-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractClosing_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractClosingID				INT					DECLARE @Code							VARCHAR(50)	
	DECLARE @PropertyContractClosingStatusID		VARCHAR(50)			DECLARE @PropertyContractClosingDate	DATE
	DECLARE @PropertyContractID						INT					DECLARE	@PropertyContractCode			VARCHAR(50)	

	DECLARE	@TransCount								INT					DECLARE	@ErrorMessage					VARCHAR(250)
	

	SELECT	@PropertyContractClosingID				= ID								,  
			@Code									= Code								,
			@PropertyContractClosingStatusID		= PropertyContractClosingStatusID	,
			@PropertyContractClosingDate			= PropertyContractClosingDate		,
			@PropertyContractID						= PropertyContractID
		FROM REsPropertyContractClosing
	WHERE ID = @ID
	
	IF @PropertyContractClosingStatusID IN ('Created','Received')
	BEGIN

		UPDATE REsPropertyContractClosing
			SET PropertyContractClosingStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created or Received '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة أو مستلمة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyContractClosing_Reject


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractClosing_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractClosingStatusID	VARCHAR(250)
	DECLARE	@PropertyContractID					INT

	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@PropertyContractClosingStatusID	= PropertyContractClosingStatusID	,
			@PropertyContractID					= PropertyContractID	
		FROM REsPropertyContractClosing 
	WHERE ID = @ID

	IF @PropertyContractClosingStatusID = 'Created'
	BEGIN

		UPDATE REsPropertyContractClosing 
				SET PropertyContractClosingStatusID = 'Rejected'
		WHERE ID = @ID

		UPDATE REsPropertyContracts
			SET PropertyContractClosingID = NULL
		WHERE ID = @PropertyContractID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyContractClosing_ReturnBeginStep


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractClosing_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractClosingStatusID	VARCHAR(250)
	DECLARE	@PropertyContractID					INT

	DECLARE	@TransCount							INT					DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@PropertyContractClosingStatusID	= PropertyContractClosingStatusID	,
			@PropertyContractID					= PropertyContractID	
		FROM REsPropertyContractClosing 
	WHERE ID = @ID

	IF @PropertyContractClosingStatusID = 'Requested'
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM REsPropertyContracts
		WHERE ID				= @PropertyContractID
		  AND PropertyReceiveID IS NOT NULL

		IF @TransCount = 1
		BEGIN
		
			UPDATE REsPropertyContractClosing
				SET PropertyContractClosingStatusID = 'Received'
			WHERE ID = @ID

		END
		ELSE
		BEGIN
		
			UPDATE REsPropertyContractClosing
				SET PropertyContractClosingStatusID = 'Created'
			WHERE ID = @ID

		END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyContractClosing_Validate


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractClosing_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @PropertyContractClosingID				INT					DECLARE @Code							VARCHAR(50)	
	DECLARE @PropertyContractClosingStatusID		VARCHAR(50)			DECLARE @PropertyContractClosingDate	DATE
	DECLARE @PropertyContractID						INT					DECLARE	@PropertyContractCode			VARCHAR(50)	

	DECLARE	@TransCount								INT					DECLARE	@ErrorMessage					VARCHAR(250)
	

	SELECT	@PropertyContractClosingID				= ID								,  
			@Code									= Code								,
			@PropertyContractClosingStatusID		= PropertyContractClosingStatusID	,
			@PropertyContractClosingDate			= PropertyContractClosingDate		,
			@PropertyContractID						= PropertyContractID
		FROM REsPropertyContractClosing
	WHERE ID = @ID
	
	SELECT @PropertyContractCode = Code 
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID

	IF @PropertyContractClosingStatusID = 'Requested'
	BEGIN
		
		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyContracts
		WHERE ID				= @PropertyContractID
		  AND PropertyReceiveID IS NULL	

		IF @TransCount > 0
		BEGIN
		
			IF @LanguageID = 1
				SET @ErrorMessage = 'This Contract ' + CONVERT(VARCHAR(10) , @PropertyContractID ) 
										+ ' Code : ' + @PropertyContractCode + ' must be received '
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'هذا العقد ' + CONVERT(VARCHAR(10) , @PropertyContractID ) 
										+ ' الرمز : ' + @PropertyContractCode + ' يجب استلامها '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END

	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @ErrorMessage = 'Status Must Be Requested'
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
	
END




-- SQL_STORED_PROCEDURE REsPropertyContracts_Calculate
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyContracts_Calculate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractID				INT					DECLARE	@PropertyContractCode					VARCHAR(50)			
	DECLARE @PropertyContractSeqID			INT					DECLARE @PropertyContractStatusID				VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)			DECLARE @PropertyContractDate					DATE
	DECLARE @PropertyID						INT					DECLARE @PropertyID_Trans						INT
	DECLARE	@OwnerContractID				INT					DECLARE @PropertyContractTypeID					VARCHAR(50)
	DECLARE @PropertyContractDurationID		VARCHAR(50)			DECLARE @PropertyContractStartDate				DATETIME
	DECLARE @DurationNumber					INT					DECLARE @InstallmentNumber						INT
	DECLARE @PropertyContractEndDate		DATE				DECLARE @PropertyPriceID						INT
	DECLARE @RentAfterTax					DECIMAL(18,6)		DECLARE @SalesAfterTax							DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate							INT

	DECLARE @CustID							INT					DECLARE @CustCode								VARCHAR(250)
	DECLARE @CustDescriptionAr				VARCHAR(250)		DECLARE @CustDescriptionEn						VARCHAR(250)

	DECLARE @Rent							BIT					DECLARE @Sales									BIT
	DECLARE @PropertyAmount					DECIMAL(18,6)
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn							VARCHAR(250)
	DECLARE	@ScheduleAmount					DECIMAL(18,6)		DECLARE	@ScheduleDate							DATETIME
	DECLARE	@LastScheduleAmount				DECIMAL(18,6)
	DECLARE @ScheduleDescriptionAr			VARCHAR(250)		DECLARE @ScheduleDescriptionEn					VARCHAR(250)
	DECLARE	@NumberOfInstallment			INT

	DECLARE	@LedgerAccountID				INT					DECLARE	@LedgerAccountID_Service				INT
	DECLARE	@TaxGroupID						INT					DECLARE	@TaxGroupID_Service						INT

	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE	@AccountCode							VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)		DECLARE	@AccountNameEn							VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT					DECLARE	@PaymentTermID							INT	

	DECLARE @ContractServiceID				INT					DECLARE @ServiceAmount							DECIMAL(18,6)		
	DECLARE @ServiceAmount_Trans			DECIMAL(18,6)		DECLARE @DurationID_Trans						VARCHAR(50)			
	DECLARE @DurationNumber_Trans			INT					DECLARE @InstallmentNumber_Trans				INT
	DECLARE @ScheduleAmount_Services		DECIMAL(18,6)		DECLARE @PropertyAmount_Trans					DECIMAL(18,6)
	DECLARE	@ScheduleDate_Trans				DATETIME			DECLARE	@LastScheduleAmount_Trans				DECIMAL(18,6)
	DECLARE	@NumberOfInstallment_Trans		INT					DECLARE @InstallmentNumber_Trans_Temp			INT
	DECLARE @DescriptionAr_Trans			VARCHAR(250)		DECLARE @DescriptionEn_Trans					VARCHAR(250)
	DECLARE @ScheduleDescriptionAr_Trans	VARCHAR(250)		DECLARE @ScheduleDescriptionEn_Trans			VARCHAR(250)
	DECLARE @PropertyServiceID				INT					DECLARE @PropertyContractMainTypeID				VARCHAR(50)
	DECLARE @ContractScheduleTypeID			VARCHAR(50)

	DECLARE @DurationID_Service				VARCHAR(50)			DECLARE @DurationNumber_Service					INT
	DECLARE @ServiceBeforeDiscount			DECIMAL(18,6)		DECLARE @ServiceDiscount						DECIMAL(18,6)
	DECLARE @ServiceAfterDiscount			DECIMAL(18,6)		DECLARE @ServiceTaxAmount						DECIMAL(18,6)
	DECLARE @ServiceAfterTax				DECIMAL(18,6)		DECLARE @MainCurrencyServiceAfterTax			DECIMAL(18,6)

	DECLARE @ServiceNetTotalBeforeDiscount	DECIMAL(18,6)		DECLARE @ServiceTotalDiscount					DECIMAL(18,6)
	DECLARE @ServiceNetTotalAfterDiscount	DECIMAL(18,6)		DECLARE @ServiceTotalTax						DECIMAL(18,6)
	DECLARE @ServiceNetTotalAfterTax		DECIMAL(18,6)		DECLARE @MainCurrencyServiceNetTotalAfterTax	DECIMAL(18,6)

	DECLARE @NetTotalAfterTax				DECIMAL(18,6)		

	DECLARE	@TransCount						INT					DECLARE	@ErrorMessage							VARCHAR(250)			

	SELECT  @PropertyContractID				= ID							, @Code							= Code							,
			@PropertyContractStatusID		= PropertyContractStatusID		, @PropertyContractDate			= PropertyContractDate			,
			@AccountTypeID					= AccountTypeID					, @AccountCode					= AccountCode					,
			@AccountID						= AccountID						, 
			@PropertyID						= PropertyID					, @OwnerContractID				= OwnerContractID				, 
			@PropertyContractTypeID			= PropertyContractTypeID		, @PropertyContractDurationID	= PropertyContractDurationID	,
			@DurationNumber					= ISNULL(DurationNumber, 1)		, @InstallmentNumber			= ISNULL(InstallmentNumber, 1)	,
			@PropertyContractStartDate		= PropertyContractStartDate		, @PropertyContractEndDate		= PropertyContractEndDate		,
			@PropertyPriceID				= PropertyPriceID				, @RentAfterTax					= RentAfterTax					,
			@SalesAfterTax					= SalesAfterTax					, 
			@CurrencyID						= CurrencyID					, @ExchangeRate					= ExchangeRate					
		FROM REsPropertyContracts
	WHERE ID = @ID

	SELECT	@PropertyContractMainTypeID = PropertyContractMainTypeID
		FROM REsPropertyContractTypes
	WHERE ID = @PropertyContractTypeID

	IF @PropertyContractStatusID IN ('Created', 'Fetched') 
	BEGIN
		
		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN					
				
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN
							
				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor' , 'Employee')
			BEGIN
							
				SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Employee'
			BEGIN
				IF (SELECT EmpStatusID FROM HrEmpTable WHERE ID = @AccountID) <> 'On Duty'
				BEGIN
					
					SET @ErrorMessage = 'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF (SELECT CurrencyID FROM HrEmpTable WHERE ID = @AccountID) <> @CurrencyID
				BEGIN
					
					SET @ErrorMessage = 'Employee Currency must be equal Currency '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Employee Currency must be equal Currency '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

		END

		ELSE
		BEGIN
			
			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @PropertyAmount				= 0
		SET @TransCount					= 0
		SET @LedgerAccountID			= NULL
		SET @LedgerAccountID_Service	= NULL
		SET @TaxGroupID					= NULL
		SET @TaxGroupID_Service			= 0
		SET @MainCurrencyID				= DBO.Currency_GetMainCurrency(@CompanyID)

		SELECT	@LedgerAccountID	= LedgerAccountID ,
				@TaxGroupID			= TaxGroupID
			FROM REsPropertyContractTypes
		WHERE ID = @PropertyContractTypeID

		IF @LedgerAccountID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Ledger Account for Property Contract Type must be fill '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الحساب المالي لنوع عقد العقار يجب تعبئته '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--SELECT	@TransCount		= COUNT(ID)	
		--	FROM REsPropertyContractProperties
		--WHERE PropertyContractID = @ID

		------ الرجوع لها عند عمل العقار المتعدد وليس الواحد
		------ محمد ابوبكر

		--IF @TransCount > 0
		--BEGIN
		--	DECLARE REsPropertyContractProperties CURSOR FOR 
		--		SELECT PropertyID 
		--			FROM REsPropertyContractProperties 
		--		WHERE PropertyContractID = @ID
				
		--	OPEN REsPropertyContractProperties
			
		--	FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
			
		--	WHILE @@FETCH_STATUS = 0 
		--	BEGIN 
			
		--		IF ISNULL(@Rent, 0) = 1
		--		BEGIN
		--			SELECT @PropertyAmount_Trans	=  ISNULL(RentAmount, 0)
		--				FROM REsProperties 
		--			WHERE ID = @PropertyID_Trans

		--			SET @PropertyAmount = @PropertyAmount + @PropertyAmount_Trans
		--		END
		--		ELSE IF ISNULL(@Sales, 0) = 1
		--		BEGIN
		--			SELECT @PropertyAmount_Trans	= ISNULL(SalesAmount, 0)
		--				FROM REsProperties 
		--			WHERE ID = @PropertyID_Trans

		--			SET @PropertyAmount = @PropertyAmount + @PropertyAmount_Trans
		--		END

		--		FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
		--	END 
		--	CLOSE REsPropertyContractProperties 
		--	DEALLOCATE REsPropertyContractProperties

		--END
		--ELSE
		SELECT @TransCount = COUNT(ID) 
			FROM REsPropertyContractProperties
		WHERE PropertyContractID = @ID

		IF ISNULL(@TransCount,0) = 0
		BEGIN

			IF ISNULL(@PropertyID,0) = 0
			BEGIN
				
				SET @ErrorMessage = ' Property ID IS NULL '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معرف العقار فارغ ' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN

			END	

		END

		IF @PropertyContractMainTypeID = 'Rent'
		BEGIN
			SET @PropertyAmount			= @RentAfterTax
			SET @ContractScheduleTypeID	= 'Rent'
		END
		ELSE IF @PropertyContractMainTypeID = 'Sales'
		BEGIN
			SET @PropertyAmount			= @SalesAfterTax
			SET @ContractScheduleTypeID	= 'Sales'
		END

		-- ### ### ### Schedule Amount ### ### ###

		SET @DescriptionEn = 'Installment For - '	+ @AccountCode + ' - In Date : '
		SET @DescriptionAr = 'قسط ل - '		+ @AccountCode + ' - بتاريخ : '

		SET @ScheduleDate				= @PropertyContractStartDate

		IF ISNULL(@InstallmentNumber , 0 ) = 0
			SET @InstallmentNumber = 1

		IF ISNULL(@InstallmentNumber , 0 ) > 0
		BEGIN

			SET @ScheduleAmount			= @PropertyAmount / @InstallmentNumber
			
			SET @ScheduleAmount			= ISNULL( @ScheduleAmount , 0 )
			SET @ScheduleAmount			= DBO.Currency_GetRoundedValue(@ScheduleAmount, @CurrencyID, -1)

		END

		IF ISNULL(@ScheduleAmount , 0 ) > @PropertyAmount
		BEGIN
			
			SET @ErrorMessage = 'Installment Monthly Amount Must Be Less Than Or Equal To Contract Amount'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة القسط الشهرى لابد أن تكون أقل من أو تساوى قيمة العقد'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @PropertyContractStartDate IS NULL
		BEGIN
						
			SET	@ErrorMessage = 'Contract start date must not be null '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تاريخ بداية العقد يجب ان لا يكون فارغا'
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- ### ### ### Schedule Amount ### ### ###

		-- ### ### ### Insert Schedule Amount ### ### ###

		BEGIN

			SET @TransCount			= 1
			SET @LastScheduleAmount	= @ScheduleAmount + (@PropertyAmount - (@ScheduleAmount * @InstallmentNumber))
			SET @LastScheduleAmount	= DBO.Currency_GetRoundedValue(@LastScheduleAmount, @CurrencyID, -1)
			SET @ScheduleDate		= @PropertyContractStartDate

			IF @PropertyContractDurationID = 'Day'
			BEGIN
				SET @NumberOfInstallment	= @DurationNumber  * 24 / @InstallmentNumber
			END
			ELSE IF @PropertyContractDurationID = 'Month'
			BEGIN
				SET @NumberOfInstallment	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @InstallmentNumber
			END
			ELSE IF @PropertyContractDurationID = 'Year'
			BEGIN
				SET @NumberOfInstallment	= @DurationNumber * 12  / @InstallmentNumber 
			END

			SET @ScheduleDescriptionAr	= @DescriptionAr + CONVERT( VARCHAR(50) , @ScheduleDate)
			SET @ScheduleDescriptionEn	= @DescriptionEn + CONVERT( VARCHAR(50) , @ScheduleDate)
		END

		WHILE @TransCount < @InstallmentNumber
		BEGIN
			
			INSERT INTO REsPropertyContractSchedule
				(	CompanyID					, PropertyContractID		, PropertyContractCode		, ContractScheduleStatusID	, 
					ContractScheduleTypeID		, AccountTypeID				, AccountCode				, AccountID					,
 					DescriptionEn				, DescriptionAr				, Date						, InstallmentNumber			,
					Amount						, TaxGroupID				, TaxAmount					, NetTotalAfterTax			, 
					CurrencyID					, MainCurrencyID			, ExchangeRate				, 
					PropertyContractDurationID	, UpdateDate				, LedgerAccountID			, Note
				)
			VALUES
				(	@CompanyID					, @PropertyContractID		, @Code						, 'InActive'				, 
					@ContractScheduleTypeID		, @AccountTypeID			, @AccountCode				, @AccountID				,
					@ScheduleDescriptionEn		, @ScheduleDescriptionAr	, @ScheduleDate				, @InstallmentNumber		,
					@ScheduleAmount				, @TaxGroupID				, 0							, @ScheduleAmount			, 
					@CurrencyID					, @MainCurrencyID			, @ExchangeRate				, 
					@PropertyContractDurationID	, GETDATE()					, @LedgerAccountID			, ''
				)

			IF @PropertyContractDurationID = 'Day'
			BEGIN
				SET @ScheduleDate	= DATEADD(HOUR , (@NumberOfInstallment * @TransCount) , @PropertyContractStartDate)
			END
			ELSE IF @PropertyContractDurationID = 'Month'
			BEGIN
				SET @ScheduleDate	= DATEADD(MONTH , (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @InstallmentNumber * @TransCount) , @PropertyContractStartDate)
			END
			ELSE IF @PropertyContractDurationID = 'Year'
			BEGIN
				SET @ScheduleDate	= DATEADD(MONTH , (@NumberOfInstallment * @TransCount) , @PropertyContractStartDate)

			END

			SET @TransCount = @TransCount + 1
			
			SET @ScheduleDescriptionAr	= @DescriptionAr + CONVERT( VARCHAR(50) , @ScheduleDate)
			SET @ScheduleDescriptionEn	= @DescriptionEn + CONVERT( VARCHAR(50) , @ScheduleDate)
		END
		BEGIN
			
			INSERT INTO REsPropertyContractSchedule
				(	CompanyID					, PropertyContractID		, PropertyContractCode		, ContractScheduleStatusID	, 
					ContractScheduleTypeID		, AccountTypeID				, AccountCode				, AccountID					,
					DescriptionEn				, DescriptionAr				, Date						, InstallmentNumber			,
					Amount						, TaxGroupID				, TaxAmount					, NetTotalAfterTax			, 
					CurrencyID					, MainCurrencyID			, ExchangeRate				, 
					PropertyContractDurationID	, UpdateDate				, LedgerAccountID			, Note
				)
			VALUES
				(	@CompanyID					, @PropertyContractID		, @Code						, 'InActive'				, 
					@ContractScheduleTypeID		, @AccountTypeID			, @AccountCode				, @AccountID				,
					@ScheduleDescriptionEn		, @ScheduleDescriptionAr	, @ScheduleDate				, @InstallmentNumber		,
					@LastScheduleAmount			, @TaxGroupID				, 0							, @LastScheduleAmount		, 
					@CurrencyID					, @MainCurrencyID			, @ExchangeRate				, 
					@PropertyContractDurationID	, GETDATE()					, @LedgerAccountID			, ''
				)

		END

		-- ### ### ### Insert Schedule SERVICES ### ### ###

		DECLARE REsPropertyContractServices CURSOR FOR 
			SELECT	ID					, DurationID		, DurationNumber	, InstallmentNumber	, 
					ServiceAfterTax		, DescriptionEn		, DescriptionAr		, TaxGroupID		,
					PropertyServiceID
				FROM REsPropertyContractServices
			WHERE PropertyContractID	= @ID
			  AND DurationID			IS NOT NULL
				
		OPEN REsPropertyContractServices
			
		FETCH NEXT FROM REsPropertyContractServices INTO	@ContractServiceID	, @DurationID_Trans		, @DurationNumber_Trans	, @InstallmentNumber_Trans	, 
															@ServiceAmount_Trans, @DescriptionEn_Trans	, @DescriptionAr_Trans	, @TaxGroupID_Service		,
															@PropertyServiceID
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN
			
			SET @ContractScheduleTypeID		= 'Service'			
			SET @LedgerAccountID_Service	= NULL

			SELECT @LedgerAccountID_Service = LedgerAccountID
				FROM REsServices
			WHERE ID = @PropertyServiceID

			IF @LedgerAccountID_Service IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Ledger Account for Property Service ID : ' + CONVERT( VARCHAR(50) , @PropertyServiceID) + ' must be fill '
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الحساب المالي لنوع الخدمة : ' + CONVERT( VARCHAR(50) , @PropertyServiceID) + ' يجب تعبئته '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			BEGIN

				IF @PropertyContractDurationID  = 'Day'
				BEGIN
					IF @DurationID_Trans = 'Day'
					BEGIN
						SET @ScheduleAmount_Services		= @ServiceAmount_Trans / @InstallmentNumber_Trans
						SET @NumberOfInstallment_Trans		= @DurationNumber_Trans * 24 / @InstallmentNumber_Trans --- // الاقساط بالمدة حسب المدة في الخدمات 
						SET @InstallmentNumber_Trans_Temp	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @DurationNumber_Trans 
																* @InstallmentNumber_Trans   --- // عدد الاقساط خلال مدة العقد ومدة الخدمات
						SET @ServiceAmount_Trans			= @ScheduleAmount_Services * (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @DurationNumber_Trans 
																* @InstallmentNumber_Trans )  --- // قيمة الخدمة خلال مدة العقد ومدة الخدمات
					END											
				END
				ELSE IF @PropertyContractDurationID = 'Month'
				BEGIN
					IF @DurationID_Trans = 'Month'
					BEGIN
						SET @ScheduleAmount_Services		= @ServiceAmount_Trans / @InstallmentNumber_Trans
						SET @NumberOfInstallment_Trans		= @DurationNumber_Trans / @InstallmentNumber_Trans --- // الاقساط بالمدة حسب المدة في الخدمات 
						SET @InstallmentNumber_Trans_Temp	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @DurationNumber_Trans 
																* @InstallmentNumber_Trans   --- // عدد الاقساط خلال مدة العقد ومدة الخدمات
						SET @ServiceAmount_Trans			= @ScheduleAmount_Services * (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @DurationNumber_Trans 
																* @InstallmentNumber_Trans )  --- // قيمة الخدمة خلال مدة العقد ومدة الخدمات
					END
					ELSE IF @DurationID_Trans = 'Day'
					BEGIN
						SET @ScheduleAmount_Services		= @ServiceAmount_Trans  / @InstallmentNumber_Trans
						SET @NumberOfInstallment_Trans		= @DurationNumber_Trans * 24 / @InstallmentNumber_Trans --- // الاقساط بالمدة حسب المدة في الخدمات 
						SET @InstallmentNumber_Trans_Temp	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) * 30 / @DurationNumber_Trans 
																* @InstallmentNumber_Trans   --- // عدد الاقساط خلال مدة العقد ومدة الخدمات
						SET @ServiceAmount_Trans			= @ScheduleAmount_Services * (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) * 30 / @DurationNumber_Trans 
																* @InstallmentNumber_Trans )  --- // قيمة الخدمة خلال مدة العقد ومدة الخدمات
					END						
				END
				ELSE IF @PropertyContractDurationID = 'Year'
				BEGIN
					IF @DurationID_Trans = 'Year'
					BEGIN						
						SET @ScheduleAmount_Services		= @ServiceAmount_Trans / @InstallmentNumber_Trans
						SET @NumberOfInstallment_Trans		= @DurationNumber_Trans  * 12 / @InstallmentNumber_Trans --- // الاقساط بالمدة حسب المدة في الخدمات 
						SET @InstallmentNumber_Trans_Temp	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @DurationNumber_Trans 
																* @InstallmentNumber_Trans   --- // عدد الاقساط خلال مدة العقد ومدة الخدمات
						SET @ServiceAmount_Trans			= @ScheduleAmount_Services * (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) / @DurationNumber_Trans 
																* @InstallmentNumber_Trans )  --- // قيمة الخدمة خلال مدة العقد ومدة الخدمات
					END
					ELSE IF @DurationID_Trans = 'Month'
					BEGIN
						SET @ScheduleAmount_Services		= @ServiceAmount_Trans / @InstallmentNumber_Trans
						--SET @NumberOfInstallment_Trans		= @DurationNumber_Trans * 30 / @InstallmentNumber_Trans --- // الاقساط بالمدة حسب المدة في الخدمات 
						SET @NumberOfInstallment_Trans		= @DurationNumber_Trans / @InstallmentNumber_Trans --- // الاقساط بالمدة حسب المدة في الخدمات 
						SET @InstallmentNumber_Trans_Temp	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) * 12 / @DurationNumber_Trans 
																* @InstallmentNumber_Trans   --- // عدد الاقساط خلال مدة العقد ومدة الخدمات
						SET @ServiceAmount_Trans			= @ScheduleAmount_Services * (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) * 12 / @DurationNumber_Trans 
																* @InstallmentNumber_Trans )  --- // قيمة الخدمة خلال مدة العقد ومدة الخدمات
					END
					ELSE IF @DurationID_Trans = 'Day'
					BEGIN
						SET @ScheduleAmount_Services		= @ServiceAmount_Trans  / @InstallmentNumber_Trans
						SET @NumberOfInstallment_Trans		= @DurationNumber_Trans  / @InstallmentNumber_Trans --- // الاقساط بالمدة حسب المدة في الخدمات 
						SET @InstallmentNumber_Trans_Temp	= CONVERT(DECIMAL(18 ,6) , @DurationNumber ) * 365 / @DurationNumber_Trans 
																* @InstallmentNumber_Trans   --- // عدد الاقساط خلال مدة العقد ومدة الخدمات
						SET @ServiceAmount_Trans			= @ScheduleAmount_Services * (CONVERT(DECIMAL(18 ,6) , @DurationNumber ) * 365 / @DurationNumber_Trans 
																* @InstallmentNumber_Trans )  --- // قيمة الخدمة خلال مدة العقد ومدة الخدمات
					END		
				END

				SET @ScheduleAmount_Services = DBO.Currency_GetRoundedValue(@ScheduleAmount_Services, @CurrencyID, -1)

				IF ISNULL(@ScheduleAmount_Services , 0 ) <= 0
				BEGIN
					
					SET @ErrorMessage = 'Schedule Service Amount Must Be More Than Zero'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'قيمة قسط الخدمة لابد أن تكون أكبر من صفر '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@ScheduleAmount_Services , 0 ) > @ServiceAmount_Trans
				BEGIN
					
					SET @ErrorMessage = 'Schedule Service Amount Must Be Less Than Or Equal To Service Amount'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'قيمة قسط الخدمة لابد أن تكون أقل من أو تساوى قيمة الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @TransCount					= 1
				SET @ScheduleDate_Trans			= @PropertyContractStartDate

				--- // قيمة أخر قسط خلال مدة العقد ومدة الخدمات
				SET @LastScheduleAmount_Trans	= @ScheduleAmount_Services + (@ServiceAmount_Trans - (@ScheduleAmount_Services * @InstallmentNumber_Trans_Temp))
				SET @LastScheduleAmount_Trans	= DBO.Currency_GetRoundedValue(@LastScheduleAmount_Trans, @CurrencyID, -1)

				SET @DescriptionEn = 'Installment Services : ' + @DescriptionEn_Trans + ' For ' + @AccountCode + ' - ' + ' In Date : '
				SET @DescriptionAr = 'قسط خدمات : ' + @DescriptionAr_Trans + ' ل  ' + @AccountCode + ' - بتاريخ : '
				
				SET @ScheduleDescriptionEn_Trans	= @DescriptionEn + CONVERT( VARCHAR(50) , @ScheduleDate_Trans)
				SET @ScheduleDescriptionAr_Trans	= @DescriptionAr + CONVERT( VARCHAR(50) , @ScheduleDate_Trans)

			END

			WHILE @TransCount < @InstallmentNumber_Trans_Temp
			BEGIN
				
				INSERT INTO REsPropertyContractSchedule
					(	CompanyID						, PropertyContractID			, PropertyContractCode			, ContractScheduleStatusID		, 
						ContractScheduleTypeID			, AccountTypeID					, AccountCode					, AccountID						, 
						DescriptionEn					, DescriptionAr					, Date							, InstallmentNumber				,
						Amount							, TaxGroupID					, TaxAmount						, NetTotalAfterTax				, 
						CurrencyID						, MainCurrencyID				, ExchangeRate					, PropertyContractDurationID	, 
						ContractServiceID				, UpdateDate					, LedgerAccountID				, Note
					)
				VALUES
					(	@CompanyID						, @PropertyContractID			, @Code							, 'InActive'					, 
						@ContractScheduleTypeID			, @AccountTypeID				, @AccountCode					, @AccountID					, 
						@ScheduleDescriptionEn_Trans	, @ScheduleDescriptionAr_Trans	, @ScheduleDate_Trans			, @InstallmentNumber_Trans		,
						@ScheduleAmount_Services		, @TaxGroupID_Service			, 0								, @ScheduleAmount_Services		, 
						@CurrencyID						, @MainCurrencyID				, @ExchangeRate					, @DurationID_Trans				, 
						@ContractServiceID				, GETDATE()						, @LedgerAccountID_Service		, ''
					)

				IF @PropertyContractDurationID  = 'Day'
				BEGIN

					IF @DurationID_Trans = 'Day'
					BEGIN
						SET @ScheduleDate_Trans	= DATEADD(HOUR, (@NumberOfInstallment_Trans * @TransCount) , @PropertyContractStartDate)
					END
					ELSE
					BEGIN
						
						SET @ErrorMessage = 'The duration of services should be only days '
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات ايام فقط ' 

						RAISERROR( @ErrorMessage , 18 , 1 )
						RETURN

					END
				END
				ELSE IF @PropertyContractDurationID  = 'Month'
				BEGIN
					IF @DurationID_Trans = 'Month'
					BEGIN
						SET @ScheduleDate_Trans	= DATEADD(DAY, DAY(EOMONTH(@ScheduleDate_Trans)) / @InstallmentNumber_Trans , @ScheduleDate_Trans)
					END
					ELSE IF @DurationID_Trans = 'Day'
					BEGIN
						SET @ScheduleDate_Trans	= DATEADD(HOUR, (@NumberOfInstallment_Trans * @TransCount) , @PropertyContractStartDate)
					END
					ELSE
					BEGIN
						
						SET @ErrorMessage = 'The duration of services shall be for months or days only '
						
						IF @LanguageID = 2
							SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات اشهر او ايام فقط ' 

						RAISERROR( @ErrorMessage , 18 , 1 )
						RETURN

					END
				END
				ELSE IF @PropertyContractDurationID  = 'Year'
				BEGIN
					IF @DurationID_Trans = 'Year'
					BEGIN
						SET @ScheduleDate_Trans	= DATEADD(MONTH, (@NumberOfInstallment_Trans * @TransCount) , @PropertyContractStartDate)
					END

					--IF @DurationID_Trans = 'Month'
					--BEGIN
					--	SET @ScheduleDate_Trans	= DATEADD(DAY, DAY(EOMONTH(@ScheduleDate_Trans)) / @InstallmentNumber_Trans , @ScheduleDate_Trans)
					--END

					IF @DurationID_Trans = 'Month'
					BEGIN
						SET @ScheduleDate_Trans	= DATEADD(MONTH, (@NumberOfInstallment_Trans ) , @ScheduleDate_Trans)
					END

					IF @DurationID_Trans = 'Day'
					BEGIN
						SET @ScheduleDate_Trans	= DATEADD(DAY, (@NumberOfInstallment_Trans * @TransCount) , @PropertyContractStartDate)
					END
				END

				SET @TransCount		= @TransCount + 1
				
				SET @ScheduleDescriptionAr_Trans	= @DescriptionAr + CONVERT( VARCHAR(50) , @ScheduleDate_Trans)
				SET @ScheduleDescriptionEn_Trans	= @DescriptionEn + CONVERT( VARCHAR(50) , @ScheduleDate_Trans)
			END
			BEGIN
				
				INSERT INTO REsPropertyContractSchedule
					(	CompanyID						, PropertyContractID			, PropertyContractCode			, ContractScheduleStatusID		, 
						ContractScheduleTypeID			, AccountTypeID					, AccountCode					, AccountID						, 
						DescriptionEn					, DescriptionAr					, Date							, InstallmentNumber				,
						Amount							, TaxGroupID					, TaxAmount						, NetTotalAfterTax				, 
						CurrencyID						, MainCurrencyID				, ExchangeRate					, PropertyContractDurationID	,
						ContractServiceID				, UpdateDate					, LedgerAccountID				, Note
					)
				VALUES
					(	@CompanyID						, @PropertyContractID			, @Code							, 'InActive'					, 
						@ContractScheduleTypeID			, @AccountTypeID				, @AccountCode					, @AccountID					, 
						@ScheduleDescriptionEn_Trans	, @ScheduleDescriptionAr_Trans	, @ScheduleDate_Trans			, @InstallmentNumber_Trans		,
						@LastScheduleAmount_Trans		, @TaxGroupID_Service			, 0								, @LastScheduleAmount_Trans		, 
						@CurrencyID						, @MainCurrencyID				, @ExchangeRate					, @DurationID_Trans				, 
						@ContractServiceID				, GETDATE()						, @LedgerAccountID_Service		, ''
					)

			END

			FETCH NEXT FROM REsPropertyContractServices INTO	@ContractServiceID	, @DurationID_Trans		, @DurationNumber_Trans	, @InstallmentNumber_Trans	, 
																@ServiceAmount_Trans, @DescriptionEn_Trans	, @DescriptionAr_Trans	, @TaxGroupID_Service		,
																@PropertyServiceID

		END 
		CLOSE REsPropertyContractServices 
		DEALLOCATE REsPropertyContractServices

		--### ### ### SET NET TOTAL SERVICES ### ### #### START
		SET @TransCount								= 0
		SET @ServiceNetTotalBeforeDiscount			= 0	
		SET @ServiceTotalDiscount					= 0	
		SET @ServiceNetTotalAfterDiscount			= 0	
		SET @ServiceTotalTax						= 0	
		SET @ServiceNetTotalAfterTax				= 0	
		SET @MainCurrencyServiceNetTotalAfterTax	= 0

		SELECT @TransCount = COUNT(ID)	
			FROM REsPropertyContractServices
		WHERE PropertyContractID = @ID

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			UPDATE REsPropertyContractServices
				SET CurrencyID							= @CurrencyID									,
					ExchangeRate						= @ExchangeRate									,
					MainCurrencyID						= @MainCurrencyID								,
					MainCurrencyServiceAfterTax			= ServiceAfterTax * @ExchangeRate
			WHERE PropertyContractID = @ID

			DECLARE REsPropertyContractServices_1 CURSOR FOR 
				SELECT	DurationID				, DurationNumber	,	
						ServiceBeforeDiscount	, ServiceDiscount	, ServiceAfterDiscount			, 
						ServiceTaxAmount		, ServiceAfterTax	, MainCurrencyServiceAfterTax	
					FROM REsPropertyContractServices
				WHERE PropertyContractID	= @ID
				  AND DurationID			IS NOT NULL

			OPEN REsPropertyContractServices_1
			
			FETCH NEXT FROM REsPropertyContractServices_1 INTO	@DurationID_Service		, @DurationNumber_Service	,
																@ServiceBeforeDiscount	, @ServiceDiscount			, @ServiceAfterDiscount			, 
																@ServiceTaxAmount		, @ServiceAfterTax			, @MainCurrencyServiceAfterTax	
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN 

				IF @PropertyContractDurationID  = 'Day'
				BEGIN
					IF @DurationID_Service = 'Day'
					BEGIN
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ ( @ServiceBeforeDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ ( @ServiceDiscount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ ( @ServiceAfterDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ ( @ServiceTaxAmount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ ( @ServiceAfterTax		* ( @DurationNumber / @DurationNumber_Service ) )
					END											
				END
				ELSE IF @PropertyContractDurationID = 'Month'
				BEGIN
					IF @DurationID_Service = 'Month'
					BEGIN
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ ( @ServiceBeforeDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ ( @ServiceDiscount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ ( @ServiceAfterDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ ( @ServiceTaxAmount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ ( @ServiceAfterTax		* ( @DurationNumber / @DurationNumber_Service ) )
					END
					ELSE IF @DurationID_Service = 'Day'
					BEGIN
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ (@ServiceBeforeDiscount	* (30 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ (@ServiceDiscount			* (30 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ (@ServiceAfterDiscount	* (30 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ (@ServiceTaxAmount		* (30 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ (@ServiceAfterTax			* (30 / @DurationNumber_Service) * @DurationNumber )
					END						
				END
				ELSE IF @PropertyContractDurationID = 'Year'
				BEGIN
					IF @DurationID_Service = 'Year'
					BEGIN						
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ ( @ServiceBeforeDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ ( @ServiceDiscount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ ( @ServiceAfterDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ ( @ServiceTaxAmount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ ( @ServiceAfterTax		* ( @DurationNumber / @DurationNumber_Service ) )
					END
					ELSE IF @DurationID_Service = 'Month'
					BEGIN
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ (@ServiceBeforeDiscount	* (12 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ (@ServiceDiscount			* (12 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ (@ServiceAfterDiscount	* (12 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ (@ServiceTaxAmount		* (12 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ (@ServiceAfterTax			* (12 / @DurationNumber_Service) * @DurationNumber )
					END									
					ELSE IF @DurationID_Service = 'Day'	
					BEGIN								
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ (@ServiceBeforeDiscount	* (365 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ (@ServiceDiscount			* (365 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ (@ServiceAfterDiscount	* (365 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ (@ServiceTaxAmount		* (365 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ (@ServiceAfterTax			* (365 / @DurationNumber_Service) * @DurationNumber )
					END		
				END

				FETCH NEXT FROM REsPropertyContractServices_1 INTO	@DurationID_Service		, @DurationNumber_Service	,
																	@ServiceBeforeDiscount	, @ServiceDiscount			, @ServiceAfterDiscount			, 
																	@ServiceTaxAmount		, @ServiceAfterTax			, @MainCurrencyServiceAfterTax
			END 
			CLOSE REsPropertyContractServices_1 
			DEALLOCATE REsPropertyContractServices_1

			SET @ServiceNetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@ServiceNetTotalBeforeDiscount, @CurrencyID, -1)
			SET @ServiceTotalDiscount						= DBO.Currency_GetRoundedValue(@ServiceTotalDiscount, @CurrencyID, -1)
			SET @ServiceTotalTax							= DBO.Currency_GetRoundedValue(@ServiceTotalTax, @CurrencyID, -1)

			SET @ServiceNetTotalAfterDiscount				= @ServiceNetTotalBeforeDiscount - @ServiceTotalDiscount
			SET @ServiceNetTotalAfterTax					= @ServiceNetTotalAfterDiscount + @ServiceTotalTax
			SET @MainCurrencyServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax * @ExchangeRate

			SET @ServiceNetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@ServiceNetTotalAfterDiscount, @CurrencyID, -1)
			SET @MainCurrencyServiceNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyServiceNetTotalAfterTax, @MainCurrencyID, -1)

			UPDATE REsPropertyContracts
				SET ServiceNetTotalBeforeDiscount		= @ServiceNetTotalBeforeDiscount		,
					ServiceTotalDiscount				= @ServiceTotalDiscount					, 
					ServiceNetTotalAfterDiscount		= @ServiceNetTotalAfterDiscount			,
					ServiceTotalTax						= @ServiceTotalTax						,
					ServiceNetTotalAfterTax				= @ServiceNetTotalAfterTax				,
					MainCurrencyServiceNetTotalAfterTax	= @MainCurrencyServiceNetTotalAfterTax
			WHERE ID = @ID

		END
	--### ### ### SET NET TOTAL SERVICES ### ### #### End

	--### ### ### UPDATE TOTALS ### ### ### START
		BEGIN

			UPDATE REsPropertyContracts
				SET PropertyContractStatusID	= 'Calculated'	,
					NetTotalBeforeDiscount		= (ISNULL(RentBeforeDiscount, 0 )	+ ISNULL(SalesBeforeDiscount, 0) + ISNULL(ServiceNetTotalBeforeDiscount	, 0))	,
					DiscountTotal				= (ISNULL(RentDiscount		, 0 )	+ ISNULL(SalesDiscount		, 0) + ISNULL(ServiceTotalDiscount			, 0))	,
					NetTotalAfterDiscount		= (ISNULL(RentAfterDiscount	, 0 )	+ ISNULL(SalesAfterDiscount	, 0) + ISNULL(ServiceNetTotalAfterDiscount	, 0))	,
					TotalTax					= (ISNULL(RentTaxAmount		, 0 )	+ ISNULL(SalesTaxAmount		, 0) + ISNULL(ServiceTotalTax				, 0))	,
					NetTotalAfterTax			= (ISNULL(RentAfterTax		, 0 )	+ ISNULL(SalesAfterTax		, 0) + ISNULL(ServiceNetTotalAfterTax		, 0))
			WHERE ID = @ID

		END
	--### ### ### UPDATE TOTALS ### ### ### END

	END

END



-- SQL_STORED_PROCEDURE REsPropertyContracts_Cancel

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContracts_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsPropertyContracts_Clear

CREATE PROCEDURE[dbo].[REsPropertyContracts_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractID			INT						
	DECLARE @PropertyContractStatusID	VARCHAR(50)	
			
	DECLARE	@ErrorMessage				VARCHAR(500)


	SELECT	@PropertyContractID			= ID						, 
			@PropertyContractStatusID	= PropertyContractStatusID		
		FROM REsPropertyContracts
	WHERE ID = @ID

	IF @PropertyContractStatusID IN ('Fetched', 'Calculated') 
	BEGIN
		
		DELETE FROM REsPropertyContractServices
			WHERE PropertyContractID = @ID

		DELETE REsPropertyContractSchedule 
			WHERE PropertyContractID = @ID

		UPDATE REsPropertyContracts
			SET PropertyContractStatusID			= 'Created'	,
				ServiceNetTotalBeforeDiscount		= 0			,
				ServiceTotalDiscount				= 0			, 
				ServiceNetTotalAfterDiscount		= 0			,
				ServiceTotalTax						= 0			,
				ServiceNetTotalAfterTax				= 0			,
				MainCurrencyServiceNetTotalAfterTax	= 0		
		WHERE ID = @ID

	END	
	ELSE
	BEGIN
				
		SET @ErrorMessage = ' Status Must Be Fetched or Calculated' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب او محسوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsPropertyContracts_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContracts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractID					INT						DECLARE @PropertyQuotationID						INT
	DECLARE @PropertyContractSeqID				INT						DECLARE @PropertyContractStatusID					VARCHAR(50)
	DECLARE @Code								VARCHAR(50)				DECLARE @PropertyContractDate						DATE
	DECLARE @PropertyContractTypeID				VARCHAR(50)				DECLARE	@OwnerContractID							INT	
	DECLARE @PropertyID							INT						DECLARE @PropertyPriceID							INT	
	DECLARE @PropertyContractDurationID			VARCHAR(50)				DECLARE @PropertyContractDurationID_Day				BIT
	DECLARE @DurationNumber						INT						DECLARE @InstallmentNumber							INT
	DECLARE @Rent								BIT						DECLARE @Sales										BIT

	DECLARE @RentBeforeDiscount					DECIMAL(18,6)			DECLARE @RentDiscount								DECIMAL(18,6)
	DECLARE @RentAfterDiscount					DECIMAL(18,6)			DECLARE @RentTaxAmount								DECIMAL(18,6)
	DECLARE @RentAfterTax						DECIMAL(18,6)			DECLARE @MainCurrencyRentAfterTax					DECIMAL(18,6)

	DECLARE @SalesBeforeDiscount				DECIMAL(18,6)			DECLARE @SalesDiscount								DECIMAL(18,6)
	DECLARE @SalesAfterDiscount					DECIMAL(18,6)			DECLARE @SalesTaxAmount								DECIMAL(18,6)
	DECLARE @SalesAfterTax						DECIMAL(18,6)			DECLARE @MainCurrencySalesAfterTax					DECIMAL(18,6)

	DECLARE @ServiceNetTotalBeforeDiscount		DECIMAL(18,6)			DECLARE @ServiceTotalDiscount						DECIMAL(18,6)
	DECLARE @ServiceNetTotalAfterDiscount		DECIMAL(18,6)			DECLARE @ServiceTotalTax							DECIMAL(18,6)
	DECLARE @ServiceNetTotalAfterTax			DECIMAL(18,6)			DECLARE @MainCurrencyServiceNetTotalAfterTax		DECIMAL(18,6)

	DECLARE @PropertyContractDurationID_Month	BIT						DECLARE @PropertyContractDurationID_Manual			BIT
	DECLARE @PropertyContractStartDate			DATE					DECLARE @PropertyContractEndDate					DATE
	DECLARE @NumberOfMonth_Duration				INT						DECLARE @NumberOfDay_Duration						INT

	DECLARE @CurrencyID							VARCHAR(4)				
	DECLARE @MainCurrencyID						VARCHAR(4)				DECLARE @ExchangeRate								INT
	DECLARE @ServiceAmount						DECIMAL(18,6)
	DECLARE @PropertyID_Trans					INT

	DECLARE @PropertyContractMainTypeID			VARCHAR(50)				DECLARE @AutomaticContract							BIT

	DECLARE	@TransCount							INT						DECLARE	@ErrorMessage								VARCHAR(250)			

	SELECT  @PropertyContractID				= ID								, @Code							= Code									,
			@PropertyContractStatusID		= PropertyContractStatusID			, @PropertyContractDate			= PropertyContractDate					,
			@CurrencyID						= CurrencyID						, @PropertyID					= PropertyID							,
			@OwnerContractID				= OwnerContractID					, @PropertyContractTypeID		= PropertyContractTypeID				,
			@PropertyContractDurationID		= PropertyContractDurationID		, @PropertyContractStartDate	= PropertyContractStartDate				,
			@DurationNumber					= DurationNumber					, @InstallmentNumber			= InstallmentNumber						,
			@PropertyPriceID				= PropertyPriceID					, @RentBeforeDiscount			= ISNULL(RentBeforeDiscount	, 0)		, 
			@RentDiscount					= ISNULL(RentDiscount	, 0)		, @RentTaxAmount				= ISNULL(RentTaxAmount	, 0)			, 
			@SalesBeforeDiscount			= ISNULL(SalesBeforeDiscount, 0)	, @SalesDiscount				= ISNULL(SalesDiscount	, 0)			, 
			@SalesTaxAmount					= ISNULL(SalesTaxAmount, 0)			,
			@PropertyQuotationID			= PropertyQuotationID				, @AutomaticContract			= ISNULL(AutomaticContract	, 0)
		FROM REsPropertyContracts
	WHERE ID = @ID
	
	SELECT	@PropertyContractMainTypeID = PropertyContractMainTypeID
		FROM REsPropertyContractTypes
	WHERE ID = @PropertyContractTypeID

	IF @PropertyContractStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @PropertyContractSeqID	= PropertyContractSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyContractSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property Contract ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@PropertyContractSeqID	, 
													@CompanyID				, @PropertyContractDate	, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsPropertyContracts
				SET Code			= @Code
			WHERE ID = @ID
		
		END

	END
	--##### END Create

	--############# Currency #################
	BEGIN
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN

			
			SET @ErrorMessage = ' Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN

	
			SET @ErrorMessage = ' Main Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PropertyContractDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
						
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE REsPropertyContracts
				SET	CurrencyID			= @CurrencyID		,
					MainCurrencyID		= @MainCurrencyID	,
					ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################
	
	IF @PropertyContractMainTypeID ='Rent'
	BEGIN
		
		SET @RentBeforeDiscount				= DBO.Currency_GetRoundedValue(@RentBeforeDiscount, @CurrencyID, -1)

		SET @RentDiscount					= DBO.Currency_GetRoundedValue(@RentDiscount, @CurrencyID, -1)

		SET @RentTaxAmount					= DBO.Currency_GetRoundedValue(@RentTaxAmount, @CurrencyID, -1)

		SET @RentAfterDiscount				= @RentBeforeDiscount - @RentDiscount
		SET @RentAfterTax					= @RentAfterDiscount + @RentTaxAmount
		SET @MainCurrencyRentAfterTax		= @RentAfterTax * @ExchangeRate
		SET @SalesBeforeDiscount			= 0
		SET @SalesDiscount					= 0
		SET @SalesAfterDiscount				= 0
		SET @SalesTaxAmount					= 0
		SET @SalesAfterTax					= 0
		SET @MainCurrencySalesAfterTax		= 0

		SET @RentAfterDiscount			= DBO.Currency_GetRoundedValue(@RentAfterDiscount, @CurrencyID, -1)

		SET @RentAfterTax				= DBO.Currency_GetRoundedValue(@RentAfterTax, @CurrencyID, -1)

		SET @MainCurrencyRentAfterTax	= DBO.Currency_GetRoundedValue(@MainCurrencyRentAfterTax, @MainCurrencyID, -1)

	END

	ELSE IF @PropertyContractMainTypeID = 'Sales'
	BEGIN

		SET @SalesBeforeDiscount			= DBO.Currency_GetRoundedValue(@SalesBeforeDiscount, @CurrencyID, -1)

		SET @SalesDiscount					= DBO.Currency_GetRoundedValue(@SalesDiscount, @CurrencyID, -1)

		SET @SalesTaxAmount					= DBO.Currency_GetRoundedValue(@SalesTaxAmount, @CurrencyID, -1)

		SET @SalesAfterDiscount				= @SalesBeforeDiscount - @SalesDiscount
		SET @SalesAfterTax					= @SalesAfterDiscount + @SalesTaxAmount
		SET @MainCurrencySalesAfterTax		= @SalesAfterTax * @ExchangeRate
		SET @RentBeforeDiscount				= 0
		SET @RentDiscount					= 0
		SET @RentAfterDiscount				= 0
		SET @RentTaxAmount					= 0
		SET @RentAfterTax					= 0
		SET @MainCurrencyRentAfterTax		= 0

		SET @SalesAfterDiscount					= DBO.Currency_GetRoundedValue(@SalesAfterDiscount, @CurrencyID, -1)

		SET @SalesAfterTax						= DBO.Currency_GetRoundedValue(@SalesAfterTax, @CurrencyID, -1)

		SET @MainCurrencySalesAfterTax			= DBO.Currency_GetRoundedValue(@MainCurrencySalesAfterTax, @MainCurrencyID, -1)

	END

	--####### Update Contract Duration ####### START

	IF @PropertyContractDurationID = 'Day'
	BEGIN
		SET @PropertyContractEndDate =  DATEADD(DAY , -1 , (DATEADD(DAY, @DurationNumber , CONVERT(DATE , @PropertyContractStartDate )) ))  
	END
	ELSE IF @PropertyContractDurationID = 'Month'
	BEGIN
		SET @PropertyContractEndDate =  DATEADD(DAY , -1 , (DATEADD(MONTH, @DurationNumber , CONVERT(DATE , @PropertyContractStartDate )) ))  
	END
	ELSE IF @PropertyContractDurationID = 'Year'
	BEGIN
		SET @PropertyContractEndDate =  DATEADD(DAY , -1 , (DATEADD(YEAR, @DurationNumber , CONVERT(DATE , @PropertyContractStartDate )) ))  
	END
	ELSE
	BEGIN
		SET @PropertyContractEndDate =  @PropertyContractStartDate  
	END
	--####### Update Contract Duration ####### END

	UPDATE REsPropertyContracts
		SET PropertyContractMainTypeID		= @PropertyContractMainTypeID	,
			PropertyContractEndDate			= @PropertyContractEndDate		,
			RentAfterDiscount				= @RentAfterDiscount			,
			RentBeforeDiscount				= @RentBeforeDiscount			,
			RentDiscount					= @RentDiscount					,
			RentTaxAmount					= @RentTaxAmount				,
			RentAfterTax					= @RentAfterTax					,
			SalesBeforeDiscount				= @SalesBeforeDiscount			,
			SalesDiscount					= @SalesDiscount				,
			SalesAfterDiscount				= @SalesAfterDiscount			,
			SalesTaxAmount					= @SalesTaxAmount				,
			SalesAfterTax					= @SalesAfterTax				,
			MainCurrencyRentAfterTax		= @MainCurrencyRentAfterTax		,
			MainCurrencySalesAfterTax		= @MainCurrencySalesAfterTax	,
			AutomaticContract				= @AutomaticContract
	WHERE ID = @ID 

	--############# Validation ###########
	SET @TransCount = 0

	SELECT	@TransCount		= COUNT(ID)	
		FROM REsPropertyContractServices
	WHERE PropertyContractID			= @ID
	  AND @PropertyContractDurationID	= 'Day'
	  AND DurationID					IN ('Month' , 'Year' )
		 
	IF @TransCount > 0
	BEGIN
		
		SET @ErrorMessage = 'The duration of services should be only days '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات ايام فقط ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)	
		FROM REsPropertyContractServices
	WHERE PropertyContractID			= @ID
	  AND @PropertyContractDurationID	= 'Month'
	  AND DurationID					= 'Year'
		 
	IF @TransCount > 0
	BEGIN
		
		SET @ErrorMessage = 'The duration of services should be for months or days only '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات اشهر او ايام فقط ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END
	--############# Validation ###########

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)	
		FROM REsPropertyContractServices
	WHERE PropertyContractID = @ID

	IF @TransCount > 0
	BEGIN
		
		UPDATE REsPropertyContractServices
			SET CurrencyID							= @CurrencyID									,
				ExchangeRate						= @ExchangeRate									,
				MainCurrencyID						= @MainCurrencyID								,
				MainCurrencyServiceAfterTax			= MainCurrencyServiceAfterTax * @ExchangeRate
		WHERE PropertyContractID = @ID

	END

	-- ### ### ### Update REsProperties ### ### ###	 
	SET @TransCount = 0

	SELECT	@TransCount = COUNT(ID)	
		FROM REsPropertyContractProperties
	WHERE PropertyContractID = @ID

	UPDATE REsProperties
		SET PropertyStatusID		= 'Active'		,
			PropertyQuotationID		= Null			,
			PropertyContractID		= Null
	WHERE PropertyContractID				= ISNULL(@PropertyContractID	, PropertyContractID			)
	  AND ISNULL(PropertyQuotationID, 0)	= ISNULL(@PropertyQuotationID	, ISNULL(PropertyQuotationID, 0))

	IF @TransCount > 0
	BEGIN
		DECLARE REsPropertyContractProperties CURSOR FOR 
			SELECT PropertyID 
				FROM REsPropertyContractProperties 
			WHERE PropertyContractID = @ID
				
		OPEN REsPropertyContractProperties
			
		FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN 

			UPDATE REsProperties 
				SET PropertyStatusID		= 'Reserved'			,
					PropertyQuotationID		= @PropertyQuotationID	,
					PropertyContractID		= @PropertyContractID 
			WHERE ID = @PropertyID_Trans

			FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
		END 
		CLOSE REsPropertyContractProperties 
		DEALLOCATE REsPropertyContractProperties

		UPDATE REsPropertyContracts
			SET PropertyID			= NULL	,
				OwnerContractID		= NULL
		WHERE ID = @ID

		SET @PropertyID				= NULL
		SET @OwnerContractID		= NULL
	END
	ELSE
	BEGIN

		UPDATE REsProperties 
			SET PropertyStatusID		= 'Reserved'			,
				PropertyQuotationID		= @PropertyQuotationID	,
				PropertyContractID		= @PropertyContractID 
		WHERE ID = @PropertyID

	END
	-- ### ### ### Update REsProperties ### ### ###

END


-- SQL_STORED_PROCEDURE REsPropertyContracts_Delete


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyContracts_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsPropertyContracts_FetchServices

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContracts_FetchServices] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractID			INT
	DECLARE @PropertyContractSeqID		INT					DECLARE @PropertyContractStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)			DECLARE @PropertyContractDate			DATE
	DECLARE @PropertyID					INT					DECLARE @PropertyID_Trans				INT
	DECLARE	@OwnerContractID			INT					DECLARE @PropertyContractTypeID			VARCHAR(50)
	DECLARE @PropertyPriceID			INT

	DECLARE @ContractType_Rent			BIT					DECLARE @ContractType_Sale				BIT
	DECLARE @ServiceAmount				DECIMAL(18,6)		DECLARE @MainCurrencyServiceAmount		DECIMAL(18,6)
	DECLARE @TaxAmount					DECIMAL(18,6)		DECLARE @MainCurrencyTaxAmount			DECIMAL(18,6)


	DECLARE @CurrencyID					VARCHAR(4)
	DECLARE @MainCurrencyID				VARCHAR(4)			DECLARE @ExchangeRate					INT
	
	DECLARE	@TransCount					INT
	DECLARE	@ErrorMessage				VARCHAR(250)	

	SELECT  @PropertyContractID			= ID						,
			@Code						= Code						,
			@PropertyContractStatusID	= PropertyContractStatusID	,
			@PropertyContractDate		= PropertyContractDate		,
			@CurrencyID					= CurrencyID				,
			@PropertyID					= PropertyID				,
			@OwnerContractID			= OwnerContractID			,
			@PropertyContractTypeID		= PropertyContractTypeID	,
			@PropertyPriceID			= PropertyPriceID			
		FROM REsPropertyContracts
	WHERE ID = @ID
	
	IF @PropertyContractStatusID = 'Created' 
	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)	
			FROM REsPropertyContractProperties
		WHERE PropertyContractID = @ID

		IF ISNULL(@TransCount, 0) > 0
		BEGIN

			DECLARE REsPropertyContractProperties CURSOR FOR 
				SELECT PropertyID 
					FROM REsPropertyContractProperties 
						WHERE PropertyContractID = @ID
				
			OPEN REsPropertyContractProperties
			
			FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN 
				
				INSERT INTO REsPropertyContractServices
					(	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr					, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						ServiceBeforeDiscount	, ServiceDiscount		, ServiceAfterDiscount	,
						TaxGroupID				, ServiceTaxAmount		, ServiceAfterTax		,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyServiceAfterTax	, 
						PropertyID				, PropertyContractID	, Note			
					)
				SELECT	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr					, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						Amount					, 0						, Amount				,
						NULL					, 0						, Amount				,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyAmount			, 
						PropertyID				, @PropertyContractID	, Note
					FROM REsPropertyServices
				WHERE PropertyID = @PropertyID_Trans

				UPDATE PCS
					SET TaxGroupID = Srv.TaxGroupID
				FROM REsPropertyContractServices PCS
						INNER JOIN REsServices Srv ON Srv.ID = PCS.PropertyServiceID
				WHERE PropertyContractID = @PropertyContractID

				FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans
			END
			CLOSE REsPropertyContractProperties
			DEALLOCATE REsPropertyContractProperties

		END
		ELSE
		BEGIN

			IF ISNULL(@PropertyID , 0) = 0
			BEGIN
				
				SET @ErrorMessage = ' Property ID IS NULL '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معرف العقار فارغ '

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN

			END	
		
			IF @PropertyPriceID IS NULL
			BEGIN
				
				INSERT INTO REsPropertyContractServices
					(	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr					, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						ServiceBeforeDiscount	, ServiceDiscount		, ServiceAfterDiscount	,
						TaxGroupID				, ServiceTaxAmount		, ServiceAfterTax		,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyServiceAfterTax	, 
						PropertyID				, PropertyContractID	, Note			
					)
				SELECT	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr					, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						Amount					, 0						, Amount				,
						NULL					, 0						, Amount				,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyAmount			, 
						PropertyID				, @PropertyContractID	, Note
					FROM REsPropertyServices
				WHERE PropertyID		= @PropertyID
				  AND PropertyPriceID	IS NULL

				UPDATE PCS
					SET TaxGroupID = Srv.TaxGroupID
				FROM REsPropertyContractServices PCS
						INNER JOIN REsServices Srv ON Srv.ID = PCS.PropertyServiceID
				WHERE PropertyContractID = @PropertyContractID

			END

			ELSE IF @PropertyPriceID IS NOT NULL
			BEGIN
				
				INSERT INTO REsPropertyContractServices
					(	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr						, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						ServiceBeforeDiscount	, ServiceDiscount		, ServiceAfterDiscount	,
						TaxGroupID				, ServiceTaxAmount		, ServiceAfterTax		,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyServiceAfterTax		, 
						PropertyID				, PropertyContractID	, Note			
					)
				SELECT	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr						, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						Amount					, 0						, Amount				,
						NULL					, 0						, Amount				,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyAmount				, 
						PropertyID				, @PropertyContractID	, Note
					FROM REsPropertyServices
				WHERE PropertyID		= @PropertyID
				  AND PropertyPriceID	= @PropertyPriceID

				UPDATE PCS
					SET TaxGroupID = Srv.TaxGroupID
				FROM REsPropertyContractServices PCS
						INNER JOIN REsServices Srv ON Srv.ID = PCS.PropertyServiceID
				WHERE PropertyContractID = @PropertyContractID

			END

		END

		UPDATE REsPropertyContracts
			SET	PropertyContractStatusID = 'Fetched' 
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
	
		SET @ErrorMessage = ' Status Should Be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsPropertyContracts_FinalApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContracts_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyContractID					INT					DECLARE @PropertyContractCode			VARCHAR(50)
	DECLARE @PropertyContractStatusID			VARCHAR(50)			DECLARE @PropertyContractDate			DATE
	DECLARE @PropertyContractTypeID				VARCHAR(50)			DECLARE @PropertyID						INT
	DECLARE @CustID								INT	
	DECLARE @DescriptionAr						VARCHAR(250)		DECLARE @DescriptionEn					VARCHAR(250)
	
	DECLARE @DescriptionAr_Trans				VARCHAR(250)		DECLARE @DescriptionEn_Trans			VARCHAR(250)
	DECLARE @PropertyID_Trans					INT
	
	DECLARE @AccountTypeID						VARCHAR(50)			DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID							INT
	DECLARE	@AccountNameAr						VARCHAR(250)		DECLARE	@AccountNameEn					VARCHAR(250)
	DECLARE @AccountPostingProfileID			INT					DECLARE	@PaymentTermID					INT	
	
	DECLARE @EmpStatusID						VARCHAR(50)			DECLARE	@EmpCurrencyID					VARCHAR(4)

	DECLARE @NetTotalAfterTax_H					DECIMAL(18,6)
	DECLARE @NetTotalAfterTax_S					DECIMAL(18,6)		DECLARE @ServiceAfterTax_H				DECIMAL(18,6)
	DECLARE @RentAfterTax_H						DECIMAL(18,6)		DECLARE @SalesAfterTax_H				DECIMAL(18,6)
							
	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID					VARCHAR(4)		
	DECLARE @ExchangeRate						DECIMAL(18,6)
	
	DECLARE @PropertyQuotationID				INT					DECLARE @AutomaticContract				BIT

	DECLARE	@TransCount							INT					DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@PropertyContractID			= ID							, @PropertyContractCode		= Code							, 
			@PropertyContractDate		= PropertyContractDate			, @PropertyContractStatusID	= PropertyContractStatusID		,
			@PropertyID					= PropertyID					, @PropertyContractTypeID	= PropertyContractTypeID		,
			@DescriptionAr				= DescriptionAr					, @DescriptionEn			= DescriptionEn					,  
			@AccountTypeID				= AccountTypeID					, @AccountCode				= AccountCode					,
			@AccountID					= AccountID						, @CurrencyID				= CurrencyID					,
			@NetTotalAfterTax_H			= NetTotalAfterTax				, @ExchangeRate				= ExchangeRate					,
			@PropertyQuotationID		= PropertyQuotationID			, @ServiceAfterTax_H		= ServiceNetTotalAfterTax		,
			@RentAfterTax_H				= ISNULL(RentAfterTax 	,0)		, @SalesAfterTax_H			= ISNULL(SalesAfterTax,0)		,
			@AutomaticContract			= ISNULL(AutomaticContract, 0)
		FROM REsPropertyContracts
	WHERE ID = @ID

	IF @PropertyContractStatusID = 'Requested'
	BEGIN
		
		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				SELECT	@AccountNameAr	= FullNameAr	,
						@AccountNameEn	= FullNameEn	,
						@EmpStatusID	= EmpStatusID
					FROM HrEmpTable
				WHERE ID = @AccountID

				IF @EmpStatusID <> 'On Duty'
				BEGIN
									
					SET @ErrorMessage = 'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @EmpCurrencyID <> @CurrencyID
				BEGIN
					
					SET @ErrorMessage = 'Employee Currency must be equal Currency '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Employee Currency must be equal Currency '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor' , 'Employee')
			BEGIN

				
				SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		END

		ELSE
		BEGIN
					
			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF ISNULL(@NetTotalAfterTax_H , 0) <= 0 AND @AutomaticContract = 0
		BEGIN
			
			SET @ErrorMessage =  ' Net Total After Tax Must Be More Than Zero' 										
			
			IF @LanguageID = 2
				SET @ErrorMessage =  ' الإجمالي بعد الضريبة يجب ان يكون اكبر من صفر ' 

			RAISERROR (@ErrorMessage , 18 , 1)
			RETURN
			
		END

		IF @NetTotalAfterTax_H <> (@RentAfterTax_H + @SalesAfterTax_H + @ServiceAfterTax_H)
		BEGIN

			
			SET @ErrorMessage = 'Net Total After Tax is not Equal (Rent After Tax +  Sales After Tax + Service After Tax) '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الإجمالي بعد الضريبة لا تساوي الايجار بعد الضريبة + البيع بعد الضريبة + الخدمات بعد الضريبة '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		SELECT @NetTotalAfterTax_S	= SUM(ISNULL( NetTotalAfterTax , 0))
			FROM REsPropertyContractSchedule
		WHERE PropertyContractID = @ID

		SET @NetTotalAfterTax_S	= DBO.Currency_GetRoundedValue(ISNULL(@NetTotalAfterTax_S, 0), @CurrencyID, -1)

		IF @NetTotalAfterTax_S <> @NetTotalAfterTax_H
		BEGIN
			
			SET @ErrorMessage = 'Net Total After Tax In Contract Schedule is not Equal Net Total After Tax In Contract '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الإجمالي بعد الضريبة فى جدولة العقد لا تساوي الإجمالي بعد الضريبة فى العقد '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		UPDATE REsPropertyContracts
			SET PropertyContractStatusID	= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()
		WHERE ID = @ID

		UPDATE REsPropertyContractSchedule
			SET ContractScheduleStatusID	= 'Active'			
		WHERE PropertyContractID			= @PropertyContractID

		-- ### ### ### Update REsProperties ### ### ### 
		SET @TransCount = 0

		SELECT @TransCount	= COUNT(ID)	
			FROM REsPropertyContractProperties
		WHERE PropertyContractID = @ID

		IF @TransCount > 0
		BEGIN

			DECLARE REsPropertyContractProperties CURSOR FOR 
				SELECT PropertyID 
					FROM REsPropertyContractProperties 
				WHERE PropertyContractID = @ID
				
			OPEN REsPropertyContractProperties
			
			FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN 

				UPDATE REsProperties 
					SET PropertyStatusID		= 'Used'				,
						PropertyQuotationID		= @PropertyQuotationID	,
						PropertyContractID		= @PropertyContractID 
				WHERE ID = @PropertyID_Trans

				FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
			END 
			CLOSE REsPropertyContractProperties 
			DEALLOCATE REsPropertyContractProperties

		END
		ELSE
		BEGIN

			IF ISNULL(@PropertyID , 0) = 0
			BEGIN
							
				SET @ErrorMessage = ' Property ID IS NULL '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معرف العقار فارغ ' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN

			END	

			UPDATE REsProperties 
				SET PropertyStatusID		= 'Used'				,
					PropertyQuotationID		= @PropertyQuotationID	,
					PropertyContractID		= @PropertyContractID 
			WHERE ID = @PropertyID

		END

		-- ### ### ### Update REsProperties ### ### ###

	END
	ELSE
	BEGIN
				
		SET @ErrorMessage = ' Status Should Be Requested'
		
		IF @LanguageID=2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة '

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END	
	
END


-- SQL_STORED_PROCEDURE REsPropertyContracts_FirstApprove

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContracts_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PropertyContractSeqID		INT					DECLARE @PropertyContractStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)			DECLARE @PropertyContractDate			DATE

	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT  @Code								= Code						,
			@PropertyContractStatusID			= PropertyContractStatusID	,
			@PropertyContractDate				= PropertyContractDate		
		FROM REsPropertyContracts
	WHERE ID = @ID

	IF @PropertyContractStatusID = 'Calculated'
	BEGIN
					
		UPDATE REsPropertyContracts
			SET PropertyContractStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Calculated'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون محسوب' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyContracts_Reject

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContracts_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PropertyContractID			INT					DECLARE @PropertyQuotationID			INT
	DECLARE @PropertyContractSeqID		INT					DECLARE @PropertyContractStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)			DECLARE @PropertyContractDate			DATE
			
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT  @PropertyContractID					= ID						,
			@Code								= Code						,
			@PropertyContractStatusID			= PropertyContractStatusID	,
			@PropertyContractDate				= PropertyContractDate		,
			@PropertyQuotationID				= PropertyQuotationID			
		FROM REsPropertyContracts
	WHERE ID = @ID

	IF @PropertyContractStatusID IN ('Created' , 'Fetched' , 'Calculated')
	BEGIN

		DELETE FROM REsPropertyContractServices
			WHERE PropertyContractID = @ID

		DELETE REsPropertyContractSchedule 
			WHERE PropertyContractID = @ID

		UPDATE REsPropertyContracts 
			SET PropertyContractStatusID	= 'Rejected'	,
			PostedDate						= GETDATE()		,
			PostedUser						= @UserID

		WHERE ID = @ID

		UPDATE REsProperties 
			SET PropertyStatusID		= 'Active'	,
				PropertyContractID		= NULL		,
				PropertyQuotationID		= Null		 
		WHERE PropertyContractID		= @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created or Fetched or Calculated'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأةاو مجلوبة او محسوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsPropertyContracts_ReturnBeginStep





-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContracts_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @PropertyContractSeqID		INT					DECLARE @PropertyContractStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)			DECLARE @PropertyContractDate			DATE

	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT  @Code								= Code						,
			@PropertyContractStatusID			= PropertyContractStatusID	,
			@PropertyContractDate				= PropertyContractDate		
		FROM REsPropertyContracts
	WHERE ID = @ID

	IF @PropertyContractStatusID = 'Requested'
	BEGIN
					
		UPDATE REsPropertyContracts 
			SET PropertyContractStatusID = 'Calculated'
		WHERE ID = @ID
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبه' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyContracts_Validate


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContracts_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @PropertyContractID				INT
	DECLARE @PropertyContractSeqID			INT					DECLARE @PropertyContractStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)			DECLARE @PropertyContractDate			DATE

	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE @PropertyID						INT					DECLARE @PropertyID_Trans				INT
	DECLARE	@OwnerContractID				INT					DECLARE @PropertyContractTypeID			VARCHAR(50)
	DECLARE @PropertyContractDurationID		VARCHAR(50)			
	
	DECLARE @NetTotalAfterTax_H				DECIMAL(18,6)		DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @NetTotalAfterTax_S				DECIMAL(18,6)		DECLARE @ServiceAfterTax_H				DECIMAL(18,6)
	DECLARE @RentAfterTax_H					DECIMAL(18,6)		DECLARE @SalesAfterTax_H				DECIMAL(18,6)

	DECLARE @AutomaticContract				BIT

	DECLARE	@TransCount						INT					DECLARE	@ErrorMessage					VARCHAR(250)	

	SELECT  @PropertyContractID				= ID									, @Code							= Code								,
			@PropertyContractStatusID		= PropertyContractStatusID				, @PropertyContractDate			= PropertyContractDate				,
			@AccountTypeID					= AccountTypeID							, @AccountCode					= AccountCode						,
			@AccountID						= AccountID								,
			@PropertyContractDurationID		= PropertyContractDurationID			, @PropertyID					= PropertyID						,
			@OwnerContractID				= OwnerContractID						, @PropertyContractTypeID		= PropertyContractTypeID			,
			@ServiceAfterTax_H				= ISNULL( ServiceNetTotalAfterTax , 0)	, @RentAfterTax_H				= ISNULL( RentAfterTax , 0)			,
			@SalesAfterTax_H				= ISNULL( SalesAfterTax , 0)			, @NetTotalAfterTax_H			= ISNULL( NetTotalAfterTax , 0)		,
			@CurrencyID						= CurrencyID							, @AutomaticContract			= ISNULL(AutomaticContract, 0)
		FROM REsPropertyContracts
	WHERE ID = @ID


	IF @PropertyContractStatusID = 'Calculated'
	BEGIN
		
		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN
									
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN
							
				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor' , 'Employee')
			BEGIN
							
				SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Employee'
			BEGIN
				IF (SELECT EmpStatusID FROM HrEmpTable WHERE ID = @AccountID) <> 'On Duty'
				BEGIN
									
					SET @ErrorMessage = 'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF (SELECT CurrencyID FROM HrEmpTable WHERE ID = @AccountID) <> @CurrencyID
				BEGIN
					
					SET @ErrorMessage = 'Employee Currency must be equal Currency '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Employee Currency must be equal Currency '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

		END

		ELSE
		BEGIN
					
			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)	
			FROM REsPropertyContractProperties
		WHERE PropertyContractID = @ID

		IF ISNULL(@TransCount, 0) = 0 AND ISNULL(@PropertyID, 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Property ID IS NULL '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معرف العقار فارغ ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)	
			FROM REsPropertyContractServices
		WHERE PropertyContractID			= @ID
		  AND @PropertyContractDurationID	= 'Day'
		  AND DurationID					IN ('Month' , 'Year' )
		 
		IF ISNULL(@TransCount, 0) > 0
		BEGIN
			
			SET @ErrorMessage = 'The duration of services should be only days '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات ايام فقط ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
			
		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)	
			FROM REsPropertyContractServices
		WHERE PropertyContractID			= @ID
		  AND @PropertyContractDurationID	= 'Month'
		  AND DurationID					= 'Year'
		 
		IF ISNULL(@TransCount, 0) > 0
		BEGIN
			
			SET @ErrorMessage = 'The duration of services should be for months or days only '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات اشهر او ايام فقط ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		IF @NetTotalAfterTax_H <> ( @RentAfterTax_H + @SalesAfterTax_H + @ServiceAfterTax_H )
		BEGIN
			
			SET @ErrorMessage = 'Net Total After Tax is not Equal (Rent After Tax +  Sales After Tax + Service After Tax ) '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الإجمالي بعد الضريبة لا تساوي الايجار بعد الضريبة + البيع بعد الضريبة + الخدمات بعد الضريبة '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		SELECT @NetTotalAfterTax_S	= SUM(ISNULL( NetTotalAfterTax , 0))
			FROM REsPropertyContractSchedule
		WHERE PropertyContractID = @ID

		SET @NetTotalAfterTax_S		= DBO.Currency_GetRoundedValue(ISNULL(@NetTotalAfterTax_S, 0), @CurrencyID, -1)

		IF @NetTotalAfterTax_S <> @NetTotalAfterTax_H
		BEGIN
			
			SET @ErrorMessage = 'Net Total After Tax In Contract Schedule is not Equal Net Total After Tax In Contract '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الإجمالي بعد الضريبة فى جدولة العقد لا تساوي الإجمالي بعد الضريبة فى العقد '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

	END
	
END


-- SQL_STORED_PROCEDURE REsPropertyContractsRpt_Create

CREATE PROCEDURE[dbo].[REsPropertyContractsRpt_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PeriodRangeID							VARCHAR(50)
	DECLARE @FromDate								DATE				DECLARE @ToDate									DATE
	
	DECLARE	@Companies								VARCHAR(250)		
	DECLARE @CompaniesDescriptionEn					VARCHAR(250)		DECLARE @CompaniesDescriptionAr					VARCHAR(250)

	DECLARE @PropertyContracts						VARCHAR(250)
	DECLARE @PropertyContractsDescriptionEn			VARCHAR(MAX)		DECLARE @PropertyContractsDescriptionAr			VARCHAR(MAX)
	
	DECLARE	@PropertyContractStatus					VARCHAR(250)		
	DECLARE @PropertyContractStatusDescriptionEn	VARCHAR(250)		DECLARE @PropertyContractStatusDescriptionAr	VARCHAR(250)

	DECLARE @Customers								VARCHAR(250)
	DECLARE @CustomersDescriptionEn					VARCHAR(250)		DECLARE @CustomersDescriptionAr					VARCHAR(250)
		
	DECLARE @Properties								VARCHAR(250)
	DECLARE @PropertiesDescriptionEn				VARCHAR(250)		DECLARE @PropertiesDescriptionAr				VARCHAR(250)
	
	DECLARE @OwnerContracts							VARCHAR(250)
	DECLARE @OwnerContractsDescriptionEn			VARCHAR(250)		DECLARE @OwnerContractsDescriptionAr			VARCHAR(250)
	
	DECLARE @Rent									BIT					DECLARE @Sales									BIT
	

	SELECT	@PeriodRangeID			= PeriodRangeID					,
			@FromDate				= CONVERT( DATE , FromDate	)	, @ToDate					= CONVERT( DATE , ToDate )	,
			@Companies				= Companies						,
			@PropertyContracts		= PropertyContracts				, @PropertyContractStatus	= PropertyContractStatus	,
			@Properties				= Properties					, @OwnerContracts			= OwnerContracts								
		FROM REsPropertyContractRpt  
	WHERE ID = @ID

	IF @PeriodRangeID IS NOT NULL
BEGIN
	SET	@FromDate	= DBO.GenPeriodRanges_GetFromDate(@PeriodRangeID)
	SET @ToDate		= DBO.GenPeriodRanges_GetToDate(@PeriodRangeID) 
END

	-- Delete Temp Table
	DELETE FROM REsPropertyContractTemp
		WHERE RptID = @ID  
	
	--### @Companies
	SELECT @ID AS ID , ID AS CompanyID , DescriptionEn , DescriptionAr INTO #Companies
		FROM Sys_CompanyInfo
	WHERE ISNULL(@Companies , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Companies , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Companies , '') = ''
	BEGIN
		SET @Companies				= NULL
		SET @CompaniesDescriptionEn = 'All'
		SET @CompaniesDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @CompaniesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Companies
													ORDER BY DescriptionEn
														FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @CompaniesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Companies
													ORDER BY DescriptionEn
														FOR XML PATH(''))
	END

	--### @PropertyContracts
	SELECT @ID AS ID , ID AS ContractID , DescriptionEn , DescriptionAr INTO #PropertyContracts
		FROM REsPropertyContracts
	WHERE ISNULL(@PropertyContracts , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@PropertyContracts , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@PropertyContracts , '') = ''
	BEGIN
		SET @PropertyContracts				= NULL
		SET @PropertyContractsDescriptionEn = 'All'
		SET @PropertyContractsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @PropertyContractsDescriptionEn = (SELECT DescriptionEn + ' , '
														FROM #PropertyContracts
															ORDER BY DescriptionEn
																FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @PropertyContractsDescriptionAr = (SELECT DescriptionAr + ' , '
														FROM #PropertyContracts
															ORDER BY DescriptionEn
																FOR XML PATH(''))
	END


	--### @PropertyContractStatus
	SELECT @ID AS ID , ID AS StatusID , DescriptionEn , DescriptionAr INTO #PropertyContractStatus
		FROM REsPropertyContractStatus
	WHERE ISNULL(@PropertyContractStatus , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@PropertyContractStatus , CONVERT(VARCHAR(10) , ID))	= 1
	
	IF ISNULL(@PropertyContractStatus , '') = ''
	BEGIN
		SET @PropertyContractStatus				= NULL
		SET @PropertyContractStatusDescriptionEn	= 'All'
		SET @PropertyContractStatusDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN

		IF @LanguageID = 1
			SET @PropertyContractStatusDescriptionEn = (SELECT DescriptionEn + ' , '
															FROM #PropertyContractStatus
																ORDER BY DescriptionEn
																	FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @PropertyContractStatusDescriptionAr = (SELECT DescriptionAr + ' , '
															FROM #PropertyContractStatus
																ORDER BY DescriptionEn
																	FOR XML PATH(''))	
	END

	
	
	--### @Properties
	SELECT @ID AS ID , ID AS PropertyID , DescriptionEn , DescriptionAr INTO #Properties
		FROM REsProperties
	WHERE ISNULL(@Properties , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@Properties , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@Properties , '') = ''
	BEGIN
		SET @Properties				= NULL
		SET @PropertiesDescriptionEn	= 'All'
		SET @PropertiesDescriptionAr	= 'الكل'
	END
	ELSE
	BEGIN
	
		IF @LanguageID = 1
			SET @PropertiesDescriptionEn = (SELECT DescriptionEn + ' , '
												FROM #Properties
													ORDER BY DescriptionEn
														FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @PropertiesDescriptionAr = (SELECT DescriptionAr + ' , '
												FROM #Properties
													ORDER BY DescriptionEn
														FOR XML PATH(''))
	END
	
	--### @OwnerContracts
	SELECT @ID AS ID , ID AS OwnerContractID , DescriptionEn , DescriptionAr INTO #OwnerContracts
		FROM REsOwnersContracts
	WHERE ISNULL(@OwnerContracts , '')													<>''
	  AND DBO.Gen_MultiCheckBox_Compare (@OwnerContracts , CONVERT(VARCHAR(10) , ID))	= 1

	IF ISNULL(@OwnerContracts , '') = ''
	BEGIN
		SET @OwnerContracts				= NULL
		SET @OwnerContractsDescriptionEn = 'All'
		SET @OwnerContractsDescriptionAr = 'الكل'
	END
	ELSE
	BEGIN
		IF @LanguageID = 1
			SET @OwnerContractsDescriptionEn = (SELECT DescriptionEn + ' , '
													FROM #OwnerContracts
														ORDER BY DescriptionEn
															FOR XML PATH(''))
		ELSE IF @LanguageID = 2
			SET @OwnerContractsDescriptionAr = (SELECT DescriptionAr + ' , '
													FROM #OwnerContracts
														ORDER BY DescriptionEn
															FOR XML PATH(''))
	END
	
	UPDATE REsPropertyContractRpt
		SET CompaniesDescriptionEn				= @CompaniesDescriptionEn				,
			CompaniesDescriptionAr				= @CompaniesDescriptionAr				,
			PropertyContractsDescriptionEn		= @PropertyContractsDescriptionEn		,
			PropertyContractsDescriptionAr		= @PropertyContractsDescriptionAr		,
			PropertyContractStatusDescriptionEn	= @PropertyContractStatusDescriptionEn	,
			PropertyContractStatusDescriptionAr	= @PropertyContractStatusDescriptionAr	,
			PropertiesDescriptionEn				= @PropertiesDescriptionEn				,
			PropertiesDescriptionAr				= @PropertiesDescriptionAr				,
			OwnerContractsDescriptionEn			= @OwnerContractsDescriptionEn			,
			OwnerContractsDescriptionAr			= @OwnerContractsDescriptionAr			,
			CompanyID							= @CompanyID							,
			FromDate							= @FromDate								,
			ToDate								= @ToDate
	WHERE ID = @ID	

	--DELETE FROM REsPropertyContractTemp
	--	WHERE RptID = @ID

	--##### INSERT Contracts DATA  #####

	INSERT INTO REsPropertyContractTemp
		(	CompanyID							, RptID										, 
			PropertyContractID					, PropertyContractDate						,
			ProprtyContractCode					, DescriptionEn								, DescriptionAr								, 
			PropertyContractStatusID			, PropertyContractStatusDescriptionEn		, PropertyContractStatusDescriptionAr		,
			PropertyContractTypeID				, PropertyContractTypeDescriptionEn			, PropertyContractTypeDescriptionAr			, 
--			OwnerContractID						, OwnerContractDescriptionEn				, OwnerContractDescriptionAr				,
			PropertyID							, PropertyDescriptionEn						, PropertyDescriptionAr						,
			PropertyContractDurationID			, DurationNumber							, InstallmentNumber							, 
			PropertyContractStartDate			, PropertyContractEndDate					, CurrencyID								, 
			RentBeforeDiscount					, RentDiscount								, RentAfterDiscount							, 
			RentTaxAmount						, RentAfterTax								, 
			SalesBeforeDiscount					, SalesDiscount								, SalesAfterDiscount						, 
			SalesTaxAmount						, SalesAfterTax								, 
			ServiceNetTotalBeforeDiscount		, ServiceTotalDiscount						, ServiceNetTotalAfterDiscount				, 
			ServiceTotalTax						, ServiceNetTotalAfterTax					, 
			--Rent								, 
			AutoRenewContract					, AccountTypeID								,
			--Sales								, 
			PropertyManagement					, AccountCode								,
			NetTotalBeforeDiscount				, DiscountTotal								, NetTotalAfterDiscount						, 
			TotalTax							, NetTotalAfterTax							, 
			MainCurrencyRentAfterTax			, MainCurrencySalesAfterTax					, MainCurrencyServiceNetTotalAfterTax		
			
		)
	SELECT	REsPC.CompanyID						, @ID										, 
			REsPC.ID							, REsPC.PropertyContractDate				,
			REsPC.Code							, REsPC.DescriptionEn						, REsPC.DescriptionAr						, 
			REsPC.PropertyContractStatusID		, REsPCS.DescriptionEn						, REsPCS.DescriptionAr						,
			REsPC.PropertyContractTypeID		, REsPCT.DescriptionEn						, REsPCT.DescriptionAr						,
--			REsPC.OwnerContractID				, REsOC.DescriptionEn						, REsOC.DescriptionAr						,
			REsPC.PropertyID					, REsP.DescriptionEn						, REsP.DescriptionAr						,
			REsPC.PropertyContractDurationID	, REsPC.DurationNumber						, REsPC.InstallmentNumber					, 
			REsPC.PropertyContractStartDate		, REsPC.PropertyContractEndDate				, REsPC.CurrencyID							, 
			REsPC.RentBeforeDiscount			, REsPC.RentDiscount						, REsPC.RentAfterDiscount					, 
			REsPC.RentTaxAmount					, REsPC.RentAfterTax						, 
			REsPC.SalesBeforeDiscount			, REsPC.SalesDiscount						, REsPC.SalesAfterDiscount					, 
			REsPC.SalesTaxAmount				, REsPC.SalesAfterTax						, 
			REsPC.ServiceNetTotalBeforeDiscount	, REsPC.ServiceTotalDiscount				, REsPC.ServiceNetTotalAfterDiscount		, 
			REsPC.ServiceTotalTax				, REsPC.ServiceNetTotalAfterTax				, 
			--REsPC.Rent						,
			REsPC.AutoRenewContract				, ACT.ID									,
			--REsPC.Sales						,
			REsPC.PropertyManagement			, AA.Code									,
			REsPC.NetTotalBeforeDiscount		, REsPC.DiscountTotal						, REsPC.NetTotalAfterDiscount				, 
			REsPC.TotalTax						, REsPC.NetTotalAfterTax					, 
			REsPC.MainCurrencyRentAfterTax		, REsPC.MainCurrencySalesAfterTax			, REsPC.MainCurrencyServiceNetTotalAfterTax	
			

		FROM REsPropertyContracts REsPC	
				LEFT OUTER JOIN REsProperties				REsP	ON REsPC.PropertyID					= REsP.ID 
				LEFT OUTER JOIN	REsOwnersContracts			REsOC	ON REsPC.OwnerContractID			= REsOC.ID 
				LEFT OUTER JOIN	REsPropertyContractTypes	REsPCT	ON REsPC.PropertyContractTypeID		= REsPCT.ID 
				LEFT OUTER JOIN	REsPropertyContractStatus	REsPCS	ON REsPC.PropertyContractStatusID	= REsPCS.ID
				LEFT OUTER JOIN AccountTypes				ACT		on REsPC.AccountTypeID				= ACT.ID
				LEFT OUTER JOIN Accounts_All				AA		on REsPC.AccountCode				= AA.Code
	WHERE CONVERT(DATE , REsPC.PropertyContractStartDate	)	>= @FromDate
	  AND CONVERT(DATE , REsPC.PropertyContractStartDate	)	<= @ToDate
	  --AND REsPC.Rent											=  ISNULL(@Rent , REsPC.Rent)
	  --AND REsPC.Sales											=  ISNULL(@Sales , REsPC.Sales)
	  AND (@Companies				IS NULL 
		OR REsPC.CompanyID					IN (SELECT #Companies.CompanyID				FROM #Companies					WHERE ID = @ID))
	  AND (@PropertyContracts		IS NULL 
		OR REsPC.ID							IN (SELECT #PropertyContracts.ContractID	FROM #PropertyContracts			WHERE ID = @ID))
	  AND (@PropertyContractStatus	IS NULL 
		OR REsPC.PropertyContractStatusID	IN (SELECT #PropertyContractStatus.StatusID	FROM #PropertyContractStatus	WHERE ID = @ID))
	  AND (@Properties				IS NULL 
		OR REsPC.PropertyID					IN (SELECT #Properties.PropertyID			FROM #Properties				WHERE ID = @ID))
	  AND (@OwnerContracts			IS NULL
		OR REsPC.OwnerContractID			IN (SELECT #OwnerContracts.OwnerContractID	FROM #OwnerContracts			WHERE ID = @ID))

END









-- SQL_STORED_PROCEDURE REsPropertyContractStatusPrerequisite_Create


CREATE PROCEDURE[dbo].[REsPropertyContractStatusPrerequisite_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @UntilDate							DATE			
	DECLARE @PropertyContractMainTypeID			VARCHAR(250)		
	DECLARE @PropertyContractID					INT
	
	DECLARE @AutoRenewContract					BIT

	SELECT	@PropertyContractID			= PropertyContractID				, 
			@UntilDate					= UntilDate						, 
			@PropertyContractMainTypeID	= PropertyContractMainTypeID		, 
			@AutoRenewContract			= AutoRenewContract
		FROM REsPropertyContractStatusPrerequisite
	WHERE ID = @ID 
	
	DELETE FROM REsPropertyContractStatusTemp    
		WHERE RptID = @ID

	INSERT INTO REsPropertyContractStatusTemp
        (	CompanyID					, RptID													, Indicator						, 
			AccountTypeID				, AccountID												, AccountCode					,			
			DescriptionEn				, DescriptionAr											, PropertyContractID			, 
			PropertyContractDurationID	, PropertyContractStartDate								, PropertyContractEndDate		, 
			UntilDate					, NumberOfDays											, PropertyContractMainTypeID	, 
			AutoRenewContract			, RenewedContractID										, ContractClosingID
		)
	SELECT	CompanyID					, @ID													, NULL							,  
			AccountTypeID				, AccountID												, AccountCode					,			
			DescriptionEn				, DescriptionAr											, ID							, 
			PropertyContractDurationID	, PropertyContractStartDate								, PropertyContractEndDate		, 
			@UntilDate					, DATEDIFF(day, @UntilDate , PropertyContractEndDate)	, @PropertyContractMainTypeID	, 
			AutoRenewContract			, RenewedContractID										, PropertyContractClosingID
		FROM REsPropertyContracts
	WHERE ID							= ISNULL(@PropertyContractID,ID)
	  AND PropertyContractMainTypeID	= ISNULL(@PropertyContractMainTypeID,PropertyContractMainTypeID)
	  AND PropertyContractStatusID		= 'Approved'

	UPDATE REsPropertyContractStatusTemp 
		SET Indicator = (	SELECT IndicatorImage
								FROM dbo.SysIndicatorDetails
							 WHERE (IndicatorID = 11) 
							   AND (FromValue <= NumberOfDays) 
							   AND (ToValue >= NumberOfDays)
						) 
	WHERE RptID = @ID 

	                     
END


-- SQL_STORED_PROCEDURE REsPropertyContractStatusTemp_Close
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractStatusTemp_Close] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@PropertyContractID				INT					DECLARE	@PropertyContractCode		VARCHAR(50)

	DECLARE	@PropertyContractID_New			INT					DECLARE @ContractClosingID			INT

	DECLARE	@TransCount						INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT @PropertyContractID = PropertyContractID
		FROM REsPropertyContractStatusTemp
	WHERE ID = @ID

	SELECT @PropertyContractCode = Code
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)
		FROM REsPropertyContractClosing
	WHERE PropertyContractID				= @PropertyContractID
	  AND PropertyContractClosingStatusID	NOT IN( 'Approved' , 'Rejected' , 'Posted')

	IF @TransCount > 0
	BEGIN

		SET @ErrorMessage = 'This Contract ' + CONVERT(VARCHAR(10) , @PropertyContractID ) + ' Code : ' + @PropertyContractCode 
								+ ' is Under Contract Closing '

		IF @LanguageID = 2
			SET @ErrorMessage = 'هذا العقد ' + CONVERT(VARCHAR(10) , @PropertyContractID ) + ' Code : ' + @PropertyContractCode 
								+ ' تحت اغلاق العقد '

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	INSERT INTO REsPropertyContractClosing
		(	CompanyID		, PropertyContractID			,
			Code			, PropertyContractClosingDate	, PropertyContractClosingStatusID	,
			AccountTypeID	, AccountCode					, AccountID							,
			DescriptionEn	, DescriptionAr					, ContractEndDate					,
			CurrencyID		, ExchangeRate					, MainCurrencyID					,
			CreatedUser		, CreatedDate					,
			PostedUser		, PostedDate					, Note								)
	SELECT	@CompanyID		, ID							,
			'****'			, GETDATE()						, 'Created'							,
			AccountTypeID	, AccountCode					, AccountID							,
			DescriptionEn	, DescriptionAr					, PropertyContractEndDate			,
			CurrencyID		, ExchangeRate					, MainCurrencyID					,
			@UserID			, GETDATE()						,
			NULL			, NULL							, Note
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID

	SELECT @ContractClosingID = SCOPE_IDENTITY()

	IF @ContractClosingID IS NULL
	BEGIN

		SET @ErrorMessage = ' Property Contract Closing transaction is not genereate '

		IF @LanguageID = 2
			SET @ErrorMessage = 'لم يتم انشاء حركة اغلاق عقد العقار '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	EXECUTE REsPropertyContractClosing_Create NULL , @ContractClosingID , @CompanyID  , @UserID , @LanguageID

	UPDATE REsPropertyContractStatusTemp
		SET ContractClosingID = @ContractClosingID
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE REsPropertyContractStatusTemp_Renewal
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyContractStatusTemp_Renewal] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@PropertyContractID				INT					DECLARE	@PropertyContractCode		VARCHAR(50)	
	DECLARE	@PropertyContractCode_New		VARCHAR(50)			DECLARE	@PropertyContractID_New		INT

	DECLARE @AutoRenewContract				BIT					DECLARE @RenewedContractID			INT

	DECLARE	@TransCount						INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@PropertyContractID = PropertyContractID			,
			@AutoRenewContract	= ISNULL(AutoRenewContract, 0)	,
			@RenewedContractID	= RenewedContractID
		FROM REsPropertyContractStatusTemp
	WHERE ID = @ID

	SELECT @PropertyContractCode = Code 
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID

	BEGIN
		
		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)
			FROM REsPropertyContracts
		WHERE ID						= @PropertyContractID
		  AND PropertyContractStatusID	= 'Renewed'

		IF @TransCount > 0
		BEGIN
		
			SET @ErrorMessage = 'This Contract ' + CONVERT(VARCHAR(10) , @PropertyContractID ) + ' Code : ' + @PropertyContractCode + ' is Renewal Contract '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا العقد ' + CONVERT(VARCHAR(10) , @PropertyContractID ) + ' الرمز : ' + @PropertyContractCode + ' مجدد العقد '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END
		
		IF @AutoRenewContract = 0
			OR @RenewedContractID IS NOT NULL
		BEGIN
			
			SET @ErrorMessage = 'This Contract ' + CONVERT(VARCHAR(10) , @PropertyContractID ) + ' Code : ' + @PropertyContractCode 
									+ ' , is not under auto renewal or this contract is renewed'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'هذا العقد ' + CONVERT(VARCHAR(10) , @PropertyContractID ) + ' الرمز : ' + @PropertyContractCode 
									+ ' , لا يخضع للتجديد التلقائي أو تم تجديد هذا العقد '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		INSERT INTO REsPropertyContracts
            (	CompanyID					, Code									, PropertyContractDate		, PropertyContractStatusID				,
				PropertyQuotationID			, PropertyContractTypeID				,
				AccountTypeID				, AccountCode							, AccountID					, TaxGroupID							,
				OwnerContractID				, DescriptionEn							, DescriptionAr				, PropertyID							,
				PropertyPriceID				, PropertyContractDurationID			, DurationNumber			, InstallmentNumber						,
				PropertyContractStartDate											, PropertyContractEndDate	,
				CurrencyID					, ExchangeRate							, MainCurrencyID			,
				RentBeforeDiscount			, RentDiscount							, RentAfterDiscount			,
				RentTaxAmount				, RentAfterTax							, SalesBeforeDiscount		, SalesDiscount							,
				SalesAfterDiscount			, SalesTaxAmount						, SalesAfterTax				, ServiceNetTotalBeforeDiscount			,
				ServiceTotalDiscount		, ServiceNetTotalAfterDiscount			, ServiceTotalTax			, ServiceNetTotalAfterTax				,
				AutoRenewContract			, PropertyManagement					, NetTotalBeforeDiscount	, DiscountTotal							,
				NetTotalAfterDiscount		, TotalTax								, NetTotalAfterTax			, MainCurrencyRentAfterTax				,
				MainCurrencySalesAfterTax	, MainCurrencyServiceNetTotalAfterTax	, LedgerVoucherID			,
				PropertyReceiveID			, PropertyDeliveryID					, PropertyContractClosingID	, PreviousContractID					,
				RenewedContractID			, CreatedUser							, CreatedDate				,
				PropertyContractMainTypeID	, PostedUser							, PostedDate				, Note									)
		SELECT  @CompanyID					, '****'								, GETDATE()					, 'Created'								,
				PropertyQuotationID			, PropertyContractTypeID				,
				AccountTypeID				, AccountCode							, AccountID					, TaxGroupID							,
				OwnerContractID				, DescriptionEn							, DescriptionAr				, PropertyID							,
				PropertyPriceID				, PropertyContractDurationID			, DurationNumber			, InstallmentNumber						,
				DATEADD(DAY, 1, PropertyContractEndDate)							, PropertyContractEndDate	,
				CurrencyID					, ExchangeRate							, MainCurrencyID			,
				RentBeforeDiscount			, RentDiscount							, RentAfterDiscount			,
				RentTaxAmount				, RentAfterTax							, SalesBeforeDiscount		, SalesDiscount							,
				SalesAfterDiscount			, SalesTaxAmount						, SalesAfterTax				, ServiceNetTotalBeforeDiscount			,
				ServiceTotalDiscount		, ServiceNetTotalAfterDiscount			, ServiceTotalTax			, ServiceNetTotalAfterTax				,
				AutoRenewContract			, PropertyManagement					, NetTotalBeforeDiscount	, DiscountTotal							,
                NetTotalAfterDiscount		, TotalTax								, NetTotalAfterTax			, MainCurrencyRentAfterTax				,
				MainCurrencySalesAfterTax	, MainCurrencyServiceNetTotalAfterTax	, NULL						,
				PropertyReceiveID			, PropertyDeliveryID					, PropertyContractClosingID	, @PropertyContractID					,
				NULL						, @UserID								, GETDATE()					,
				PropertyContractMainTypeID	, NULL									, NULL						, Note
			FROM REsPropertyContracts
		WHERE ID = @PropertyContractID

		SELECT @PropertyContractID_New = SCOPE_IDENTITY()

		IF @PropertyContractID_New IS NULL
		BEGIN
			
			SET @ErrorMessage = ' Property Contract Renewal transaction is not genereate '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم انشاء حركة تجديد عقد العقار '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		EXECUTE REsPropertyContracts_Create NULL , @PropertyContractID_New , @CompanyID  , @UserID , @LanguageID

		SELECT @PropertyContractCode_New = Code
			FROM REsPropertyContracts
		WHERE ID = @PropertyContractID_New

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)	
			FROM REsPropertyContractProperties
		WHERE PropertyContractID = @PropertyContractID

		IF @TransCount > 0
		BEGIN

			INSERT INTO REsPropertyContractProperties
				(	CompanyID		, PropertyContractID		, OwnerContractID		, PropertyID	, 
					DescriptionEn	, DescriptionAr				, PropertyQuotationID	)
			SELECT  CompanyID		, @PropertyContractID_New	, OwnerContractID		, PropertyID	, 
					DescriptionEn	, DescriptionAr				, PropertyQuotationID
				FROM REsPropertyContractProperties
			WHERE PropertyContractID = @PropertyContractID

		END

		SET @TransCount = 0

		SELECT @TransCount = COUNT(ID)	
			FROM REsPropertyContractServices
		WHERE PropertyContractID = @PropertyContractID

		IF @TransCount > 0
		BEGIN
			
			INSERT INTO REsPropertyContractServices
				(	CompanyID				, PropertyContractID		, PropertyQuotationID	, PropertyID					,
					PropertyServiceID		, DescriptionEn				, DescriptionAr			,
					DurationID				, DurationNumber			, InstallmentNumber		,
					ServiceBeforeDiscount	, ServiceDiscount			, ServiceAfterDiscount	,
					ServiceTaxAmount		, ServiceAfterTax			,
					CurrencyID				, ExchangeRate				, MainCurrencyID		, MainCurrencyServiceAfterTax	,
					Note					)
			SELECT	CompanyID				, @PropertyContractID_New	, PropertyQuotationID	, PropertyID					,
					PropertyServiceID		, DescriptionEn				, DescriptionAr			, 
					DurationID				, DurationNumber			, InstallmentNumber		,
					ServiceBeforeDiscount	, ServiceDiscount			, ServiceAfterDiscount	,
					ServiceTaxAmount		, ServiceAfterTax			,
					CurrencyID				, ExchangeRate				, MainCurrencyID		, MainCurrencyServiceAfterTax	,
					'' 
				FROM REsPropertyContractServices
			WHERE PropertyContractID = @PropertyContractID

		END

		EXECUTE REsPropertyContracts_Calculate		NULL , @PropertyContractID_New, @CompanyID, @UserID, @LanguageID

		EXECUTE REsPropertyContracts_FirstApprove	NULL , @PropertyContractID_New, @CompanyID, @UserID, @LanguageID

		EXECUTE REsPropertyContracts_Validate		NULL , @PropertyContractID_New, @CompanyID, @UserID, @LanguageID

		EXECUTE REsPropertyContracts_FinalApprove	NULL , @PropertyContractID_New, @CompanyID, @UserID, @LanguageID

		UPDATE REsPropertyContracts
			SET PropertyContractStatusID	= 'Renewed'					,
				RenewedContractID			= @PropertyContractID_New
		WHERE ID = @PropertyContractID

		UPDATE REsPropertyContractStatusTemp
			SET RenewedContractID = @PropertyContractID_New
		WHERE ID = @ID

	END
	
END


-- SQL_STORED_PROCEDURE REsPropertyDelivery_Cancel






-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyDelivery_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsPropertyDelivery_Clear


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-6-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyDelivery_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	
	DECLARE @PropertyDeliverySeqID			INT					DECLARE @PropertyDeliveryStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)			DECLARE @PropertyDeliveryDate			DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code							= Code							,
			@PropertyDeliveryStatusID		= PropertyDeliveryStatusID		,
			@PropertyDeliveryDate			= PropertyDeliveryDate			,
			@CurrencyID						= CurrencyID		
		FROM REsPropertyDelivery
	WHERE ID = @ID
	
	IF @PropertyDeliveryStatusID = 'Fetched'
	BEGIN
		
		DELETE FROM REsPropertyDeliveryCustody
			WHERE PropertyDeliveryID = @ID

		UPDATE REsPropertyDelivery
			SET PropertyDeliveryStatusID = 'Created'	
		WHERE ID = @ID

	END	
	ELSE
	BEGIN
				
		SET @ErrorMessage = ' Status Must Be Fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


























-- SQL_STORED_PROCEDURE REsPropertyDelivery_Create

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyDelivery_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyDeliverySeqID			INT					DECLARE @PropertyDeliveryStatusID		VARCHAR(50)
	DECLARE @Code							VARCHAR(50)			DECLARE @PropertyDeliveryDate			DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT  @Code							= Code							,
			@PropertyDeliveryStatusID		= PropertyDeliveryStatusID		,
			@PropertyDeliveryDate			= PropertyDeliveryDate			,
			@CurrencyID						= CurrencyID		
		FROM REsPropertyDelivery
	WHERE ID = @ID
	
	IF @PropertyDeliveryStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @PropertyDeliverySeqID	= PropertyDeliverySeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyDeliverySeqID IS NULL
			BEGIN
			
				SET @ErrorMessage = 'Property Delivery Sequence Is Not Defined In The Real State Parameter' 
			
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل تسليم العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@PropertyDeliverySeqID	, 
													@CompanyID				, @PropertyDeliveryDate			, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsPropertyDelivery
				SET Code = @Code
			WHERE ID = @ID
		
		END
		
	END	

	--############# Currency #################
	BEGIN
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PropertyDeliveryDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
						
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE REsPropertyDelivery
				SET CurrencyID			= @CurrencyID		,
					MainCurrencyID		= @MainCurrencyID	,
					ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################

END



-- SQL_STORED_PROCEDURE REsPropertyDelivery_Delete


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyDelivery_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsPropertyDelivery_Fetch

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-6-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyDelivery_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PropertyDeliveryID				INT					DECLARE @Code							VARCHAR(50)
	DECLARE @PropertyDeliveryStatusID		VARCHAR(50)			DECLARE @PropertyDeliveryDate			DATE
	DECLARE @PropertyContractID				INT
	DECLARE @PropertyID						INT					DECLARE @PropertyID_Trans				INT
	DECLARE	@OwnerContractID				INT					DECLARE @PropertyContractTypeID			VARCHAR(50)
	DECLARE @PropertyPriceID				INT

	DECLARE @ContractType_Rent				BIT					DECLARE @ContractType_Sale				BIT
	DECLARE @ServiceAmount					DECIMAL(18,6)		DECLARE @MainCurrencyServiceAmount		DECIMAL(18,6)
	DECLARE @TaxAmount						DECIMAL(18,6)		DECLARE @MainCurrencyTaxAmount			DECIMAL(18,6)


	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate					INT
	
	DECLARE	@TransCount						INT
	DECLARE	@ErrorMessage					VARCHAR(250)	

	SELECT	@PropertyDeliveryID				= ID							,
			@Code							= Code							,  
			@PropertyDeliveryStatusID		= PropertyDeliveryStatusID		,
			@PropertyDeliveryDate			= PropertyDeliveryDate			,
			@PropertyContractID				= PropertyContractID			,
			@CurrencyID						= CurrencyID						
		FROM REsPropertyDelivery
	WHERE ID = @ID

	IF ISNULL(@PropertyContractID , 0) = 0
	BEGIN
		
		SET @ErrorMessage = ' Property Contract ID IS NULL '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' معرف عقد العقار فارغ ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END	

	SELECT	@PropertyID						= PropertyID					,
			@OwnerContractID				= OwnerContractID				,
			@PropertyContractTypeID			= PropertyContractTypeID
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID
	
	IF @PropertyDeliveryStatusID = 'Created' 
	BEGIN
		
		SET @TransCount = 0

		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyContractProperties
		WHERE PropertyContractID = @PropertyContractID

		IF @TransCount > 0
		BEGIN

			DECLARE REsPropertyContractProperties CURSOR FOR 
				SELECT PropertyID 
					FROM REsPropertyContractProperties 
				WHERE PropertyContractID = @PropertyContractID
				
			OPEN REsPropertyContractProperties
			
			FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN 

				INSERT INTO REsPropertyDeliveryCustody
                    (	CompanyID				, PropertyDeliveryID		, PropertyID		, 
						PropertyCustodyTypeID	, PropertyCustodyStatusID	, DescriptionEn		, DescriptionAr	, 
						PropertyCustodyAmount	, InsuranceAmount			, 
						CurrencyID				, ExchangeRate				, MainCurrencyID	, Note
					)
				SELECT	CompanyID				, @ID						, PropertyID		, 
						PropertyCustodyTypeID	, PropertyCustodyStatusID	, DescriptionEn		, DescriptionAr	, 
						PropertyCustodyAmount	, InsuranceAmount			, 
						CurrencyID				, ExchangeRate				, MainCurrencyID	, Note
					FROM REsPropertyCustody
				WHERE PropertyID = @PropertyID_Trans
								
				FETCH NEXT FROM REsPropertyContractProperties INTO @PropertyID_Trans 
			END 
			CLOSE REsPropertyContractProperties 
			DEALLOCATE REsPropertyContractProperties

		END
		ELSE
		BEGIN

			IF ISNULL(@PropertyID , 0) = 0
			BEGIN
				
				SET @ErrorMessage = ' Property ID IS NULL '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معرف العقار فارغ ' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END	
			
			INSERT INTO REsPropertyDeliveryCustody
                (	CompanyID				, PropertyDeliveryID		, PropertyID		, 
					PropertyCustodyTypeID	, PropertyCustodyStatusID	, DescriptionEn		, DescriptionAr	, 
					PropertyCustodyAmount	, InsuranceAmount			, 
					CurrencyID				, ExchangeRate				, MainCurrencyID	, Note
				)
			SELECT	CompanyID				, @ID						, PropertyID		, 
					PropertyCustodyTypeID	, PropertyCustodyStatusID	, DescriptionEn		, DescriptionAr	, 
					PropertyCustodyAmount	, InsuranceAmount			, 
					CurrencyID				, ExchangeRate				, MainCurrencyID	, Note
				FROM REsPropertyCustody
			WHERE PropertyID = @PropertyID

		END

		UPDATE REsPropertyDelivery
			SET	PropertyDeliveryStatusID = 'Fetched' 
		WHERE ID = @ID

	END
	ELSE
	BEGIN
				
		SET @ErrorMessage = ' Status Must Be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END


-- SQL_STORED_PROCEDURE REsPropertyDelivery_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyDelivery_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyDeliveryID				INT					DECLARE @Code						VARCHAR(50)
	DECLARE @PropertyDeliveryStatusID		VARCHAR(50)			DECLARE @PropertyDeliveryDate		DATE
	DECLARE @PropertyContractID				INT

	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE	@AccountCode				VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)		DECLARE	@AccountNameEn				VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT					DECLARE	@PaymentTermID				INT	

	DECLARE @EmpStatusID					VARCHAR(50)			DECLARE	@EmpCurrencyID				VARCHAR(4)

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate				INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@PropertyDeliveryID			= ID							, @Code					= Code					,  
			@PropertyDeliveryStatusID	= PropertyDeliveryStatusID		, 
			@AccountTypeID				= AccountTypeID					, @AccountCode			= AccountCode			,
			@AccountID					= AccountID						,
			@PropertyDeliveryDate		= PropertyDeliveryDate			, @PropertyContractID	= PropertyContractID	,
			@CurrencyID					= CurrencyID						
		FROM REsPropertyDelivery
	WHERE ID = @ID

	IF @PropertyDeliveryStatusID = 'Requested'
	BEGIN
		
		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN
									
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN
							
				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				SELECT	@AccountNameAr	= FullNameAr	,
						@AccountNameEn	= FullNameEn	,
						@EmpStatusID	= EmpStatusID
					FROM HrEmpTable
				WHERE ID = @AccountID

				IF @EmpStatusID <> 'On Duty'
				BEGIN

					SET @ErrorMessage = 'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @EmpCurrencyID <> @CurrencyID
				BEGIN
					
					SET @ErrorMessage = 'Employee Currency must be equal Currency '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Employee Currency must be equal Currency '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor' , 'Employee')
			BEGIN
							
				SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		ELSE
		BEGIN

			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- Update REsPropertyDelivery
		UPDATE REsPropertyContracts
			SET PropertyDeliveryID	= @PropertyDeliveryID	
		WHERE ID = @PropertyContractID

		-- Update REsPropertyDelivery
		UPDATE REsPropertyDelivery
			SET PropertyDeliveryStatusID	= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()		
		WHERE ID = @PropertyDeliveryID
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsPropertyDelivery_FirstApprove

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyDelivery_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyDeliveryID				INT					DECLARE @Code						VARCHAR(50)
	DECLARE @PropertyDeliveryStatusID		VARCHAR(50)			DECLARE @PropertyDeliveryDate		DATE
	DECLARE @PropertyContractID				INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@PropertyDeliveryID			= ID							, @Code					= Code					,  
			@PropertyDeliveryStatusID	= PropertyDeliveryStatusID
		FROM REsPropertyDelivery
	WHERE ID = @ID

	IF @PropertyDeliveryStatusID = 'Fetched'
	BEGIN

		UPDATE REsPropertyDelivery
			SET PropertyDeliveryStatusID	= 'Requested'	
		WHERE ID = @PropertyDeliveryID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة جلب'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsPropertyDelivery_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyDelivery_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyDeliveryStatusID			VARCHAR(250)
	
	DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyDeliveryStatusID		= PropertyDeliveryStatusID					
		FROM REsPropertyDelivery 
	WHERE ID = @ID

	IF @PropertyDeliveryStatusID IN ('Created','Fetched')
	BEGIN

		DELETE FROM REsPropertyDeliveryCustody
			WHERE PropertyDeliveryID = @ID

		UPDATE REsPropertyDelivery 
			SET PropertyDeliveryStatusID	= 'Rejected'	,
				PostedDate					= GETDATE()		,
				PostedUser					= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created or Fetched '

		IF @LanguageID = 2
			SET @ErrorMessage = ' الحاله يجب ان تكون منشأة او جلب' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyDelivery_ReturnBeginStep

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyDelivery_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyDeliveryID				INT					DECLARE @Code						VARCHAR(50)
	DECLARE @PropertyDeliveryStatusID		VARCHAR(50)			DECLARE @PropertyDeliveryDate		DATE
	DECLARE @PropertyContractID				INT

	DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@PropertyDeliveryID			= ID							, @Code					= Code					,  
			@PropertyDeliveryStatusID	= PropertyDeliveryStatusID
		FROM REsPropertyDelivery
	WHERE ID = @ID

	IF @PropertyDeliveryStatusID = 'Requested'
	BEGIN

		UPDATE REsPropertyDelivery
			SET PropertyDeliveryStatusID	= 'Fetched'	
		WHERE ID = @PropertyDeliveryID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsPropertyDelivery_Validate


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyDelivery_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsPropertyInvoiceReceipts_Create


-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoiceReceipts_Create] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@PropertyInvoiceID				INT						
	DECLARE	@ReceiptAmount					DECIMAL(18,6)			DECLARE	@MainCurrencyReceiptAmount		DECIMAL(18,6)
	DECLARE	@ReceiptMethodID				INT
	
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)

	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT	@PropertyInvoiceID		= PropertyInvoiceID		,
			@ReceiptAmount			= ReceiptAmount			, @CurrencyID		= CurrencyID	,
			@ReceiptMethodID		= ReceiptMethodID		, @ExchangeRate		= ExchangeRate
		FROM REsPropertyInvoiceReceipts
	WHERE ID = @ID
	
	SET @MainCurrencyReceiptAmount = @ReceiptAmount * @ExchangeRate

	--IF ABS(@MainCurrencyReceiptAmount)		< 0.001 SET @MainCurrencyReceiptAmount = 0
	--SET	@MainCurrencyReceiptAmount			= CAST (@MainCurrencyReceiptAmount AS DECIMAL(18,2))
	SET @MainCurrencyReceiptAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyReceiptAmount, @CurrencyID, -1)

			
	UPDATE REsPropertyInvoiceReceipts
		SET MainCurrencyReceiptAmount			= @MainCurrencyReceiptAmount			
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE REsPropertyInvoiceReceipts_CreateVoucher



CREATE PROCEDURE[dbo].[REsPropertyInvoiceReceipts_CreateVoucher]
	@MenuID INT , @ID INT , @ID_Journal INT , @VoucherID VARCHAR(50) , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PropertyInvoiceID					INT					DECLARE	@PropertyInvoiceCode				VARCHAR(50)
	DECLARE	@PropertyInvoiceDate				DATE

	DECLARE @CurrencyID							VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @ReceiptAmount						DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	
	DECLARE @ReceiptMethodID					INT					DECLARE	@ReceiptMethodTypeID				VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT					DECLARE @ReceiptCompanyID					INT
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE				DECLARE	@ReceiptChequeID					INT

	DECLARE	@EmpID								INT

	DECLARE @ID_Journal_Trans					INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			
	
	DECLARE @DescriptionEn						VARCHAR(250)		DECLARE @DescriptionAr						VARCHAR(250)
	
	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@DimensionTransID_IN				INT					DECLARE @TransCompanyID						INT
	
	DECLARE @ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID				INT
	
	DECLARE @TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyInvoiceID			= PropertyInvoiceID			,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr				,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate				,
			@MainCurrencyID				= MainCurrencyID			, 
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM REsPropertyInvoiceReceipts
	WHERE ID = @ID

	SELECT	@PropertyInvoiceDate	= PropertyInvoiceDate	,
			@PropertyInvoiceCode	= Code
		FROM REsPropertyInvoices
	WHERE ID = @PropertyInvoiceID

	SET @ReferenceTableName		= 'REsPropertyInvoiceReceipts'
	SET @ReferenceTableRecordID	= @ID
	
	SET @DescriptionEn	= 'Direct Receipt from Property invoice : '	+ @PropertyInvoiceCode	
								+ ', In : '		+ CONVERT( VARCHAR(30) , @PropertyInvoiceDate) + ' : ' + ISNULL(@DescriptionEn , '')
	SET @DescriptionAr	= 'الاستلام المباشر من فاتورة العقار رقم : '	+ @PropertyInvoiceCode	
								+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @PropertyInvoiceDate) + ' : ' + ISNULL(@DescriptionAr , '')
	
	IF ISNULL(@ReceiptAmount , 0) <= 0
	BEGIN
					
		SET @ErrorMessage = 'Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
	BEGIN
				
		SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
	-- ### ### Receipt Method Type ### ### START
	IF @ReceiptMethodID IS NULL
	BEGIN
			
		SET @ErrorMessage =  'Receipt Method is not defined'

		IF @LanguageID = 2
			SET @ErrorMessage =  'طريقة الاستلام غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	ELSE IF @ReceiptMethodTypeID IS NOT NULL 
	BEGIN
				
		IF @ReceiptAccountTypeID IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ReceiptAccountCode IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Receipt Account Code is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ReceiptAccountID IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		SET @ReceiptCompanyID = @CompanyID

		IF @ReceiptMethodTypeID = 'Cheque'
		BEGIN
						
			IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
			BEGIN
				
				SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN
			END

			IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Cashier' , 'Bank')
			BEGIN
						
				
				SET @ErrorMessage =  ' Whwn Method Type is Cheque the Receipt Account Type must be Ledger, Cashier OR Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام شيك يجب ان يكون نوع حساب الاستلام هو حسابات، كاشير او بنك'
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END
					
		END
				
		ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
			(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
		BEGIN
							
			SET @ErrorMessage =  ' Cheque Details must be empty' 										
			
			IF @LanguageID = 2
				SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		ELSE IF @ReceiptMethodTypeID = 'Cash'
		BEGIN
									
			IF @ReceiptAccountTypeID <> 'Cashier'
			BEGIN

				SET @ErrorMessage =  ' Whwn Method Type is Cash the Receipt Account Type must be Cashier'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			SET @CashierStatusID		= NULL
			SET @CashierMangaedByUser	= NULL
			SET @CashierEmpID			= NULL

			SELECT	@CashierStatusID		= StatusID		,
					@CashierMangaedByUser	= MangaedByUser
				FROM Cashiers
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CashierStatusID , '-') <> 'Active'
			BEGIN
							
				SET @ErrorMessage = 'Cashier must be Active'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @CashierMangaedByUser IS NOT NULL
			BEGIN

				SELECT @CashierEmpID = ID
					FROM HrEmpTable 
				WHERE UserID		= @CashierMangaedByUser
					AND EmpStatusID	= 'On Duty'

				IF @CashierEmpID IS NULL
				BEGIN							
					
					SET @ErrorMessage = 'Cashier id is not belong to any employee'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'
						
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			ELSE
			BEGIN
				
				SET @ErrorMessage = 'Cashier managed by user is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID = 'Custody' 
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Custody'
			BEGIN
									
				SET @ErrorMessage =  ' Whwn Method Type is Custody the Receipt Account Type must be Custody'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			SELECT	@CustodyStatusID	= CustodyStatusID	,
					@EmpID				= EmpID
				FROM CashCustodyTable
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
			BEGIN
							
				SET @ErrorMessage = 'Custody must be Paid'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
				
		ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Bank'
			BEGIN
				
				SET @ErrorMessage =  ' Whwn Method Type is Bank Transfeer or e-Receipt the Receipt Account Type must be Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي ااو دفع الكتروني يجب ان يكون نوع حساب الاستلام هو بنك'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @ReceiptCompanyID = BankCompanyID
				FROM BankTable
			WHERE ID = @ReceiptAccountID

		END
				
		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN
							
				SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END

		END
				
		ELSE
		BEGIN
								
			SET @ErrorMessage = 'Receipt method is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
				
		END
			
	END
			
	ELSE
	BEGIN

		SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Method Type ### ### END

	-- ### ### Receipt Account Type ### ### START
	IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' )
	BEGIN
				
		SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Account Type ### ### END
				
	SET @DimensionTransID_IN = NULL


	EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
														@ID_Journal_Trans		OUTPUT	, 0										,
														@ReceiptAccountTypeID			, @ReceiptAccountID						,
														@ReceiptAmount					, 0										,  
														@MainCurrencyReceiptAmount		, 0										,
														@CurrencyID						, @ExchangeRate							,
														NULL							, NULL									,
														NULL							, 
														@DescriptionEn					, @DescriptionAr						, 
														NULL							, NULL									, 
														NULL							, NULL									, 
														NULL							,
														NULL							, NULL									, 
														NULL							,
														0								, 0										,
														@DimensionTransID_IN			, 
														NULL							, NULL									,
														NULL							, NULL									, 
														NULL							, NULL									,
														NULL							, NULL									,
														NULL							,
														@ReferenceTableName				, @ReferenceTableRecordID				,
														''								,
														@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
														@ReceiptCompanyID				, @UserID								,
														@LanguageID						, @ErrorMessage					OUTPUT
	IF ISNULL(@LedgerAccountID_OUT , 0) = 0
	BEGIN
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsPropertyInvoiceReceipts_FinalApprove



CREATE PROCEDURE[dbo].[REsPropertyInvoiceReceipts_FinalApprove]
	@MenuID INT , @ID INT , @ID_Journal INT , @VoucherID VARCHAR(50) , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PropertyInvoiceID					INT					DECLARE	@PropertyInvoiceCode				VARCHAR(50)
	DECLARE	@PropertyInvoiceDate				DATE				DECLARE	@CustID								INT

	DECLARE @CurrencyID							VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @ReceiptAmount						DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	
	DECLARE @ReceiptMethodID					INT					DECLARE	@ReceiptMethodTypeID				VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT					DECLARE @ReceiptCompanyID					INT
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE				DECLARE	@ReceiptChequeID					INT

	DECLARE	@EmpID								INT

	DECLARE @ID_Journal_Trans					INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			
	
	DECLARE @DescriptionEn						VARCHAR(250)		DECLARE @DescriptionAr						VARCHAR(250)
	
	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@DimensionTransID_IN				INT					DECLARE @TransCompanyID						INT
	
	DECLARE @ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID				INT
	
	DECLARE @TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyInvoiceID			= PropertyInvoiceID			,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr				,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate				,
			@MainCurrencyID				= MainCurrencyID			, 
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM REsPropertyInvoiceReceipts
	WHERE ID = @ID

	--SELECT	@PropertyInvoiceDate	= PropertyInvoiceDate	,
	--		@CustID					= CustID				,
	--		@PropertyInvoiceCode	= Code
	--	FROM REsPropertyInvoices
	--WHERE ID = @PropertyInvoiceID

	SET @ReferenceTableName		= 'REsPropertyInvoiceReceipts'
	SET @ReferenceTableRecordID	= @ID
	
	SET @DescriptionEn	= 'Direct Receipt from Property invoice : '		+ @PropertyInvoiceCode	
							+ ', In : '		+ CONVERT( VARCHAR(30) , @PropertyInvoiceDate) + ' : ' + ISNULL(@DescriptionEn , '')
	SET @DescriptionAr	= 'الاستلام المباشر من فاتورة العقار رقم : '	+ @PropertyInvoiceCode	
							+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @PropertyInvoiceDate) + ' : ' + ISNULL(@DescriptionAr , '')
	
	IF ISNULL(@ReceiptAmount , 0) <= 0
	BEGIN
					
		SET @ErrorMessage = 'Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
	BEGIN
					
		SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
	-- ### ### Receipt Method Type ### ### START
	IF @ReceiptMethodID IS NULL
	BEGIN
				
		SET @ErrorMessage =  'Receipt Method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'طريقة الاستلام غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	ELSE IF @ReceiptMethodTypeID IS NOT NULL 
	BEGIN
				
		IF @ReceiptAccountTypeID IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ReceiptAccountCode IS NULL
		BEGIN

			SET @ErrorMessage = 'Receipt Account Code is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ReceiptAccountID IS NULL
		BEGIN

			SET @ErrorMessage = 'Receipt Account is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		SET @ReceiptCompanyID = @CompanyID

		IF @ReceiptMethodTypeID = 'Cheque'
		BEGIN
						
			IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN
			END

			IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Cashier' , 'Bank')
			BEGIN
									
				SET @ErrorMessage =  ' Whwn Method Type is Cheque the Receipt Account Type must be Ledger, Cashier OR Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام شيك يجب ان يكون نوع حساب الاستلام هو حسابات، كاشير او بنك'
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END
					
		END
				
		ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
			(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
		BEGIN
			
			SET @ErrorMessage =  ' Cheque Details must be empty' 										
			
			IF @LanguageID = 2
				SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		ELSE IF @ReceiptMethodTypeID = 'Cash'
		BEGIN
									
			IF @ReceiptAccountTypeID <> 'Cashier'
			BEGIN

				SET @ErrorMessage =  ' Whwn Method Type is Cash the Receipt Account Type must be Cashier'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			SET @CashierStatusID		= NULL
			SET @CashierMangaedByUser	= NULL
			SET @CashierEmpID			= NULL

			SELECT	@CashierStatusID		= StatusID		,
					@CashierMangaedByUser	= MangaedByUser
				FROM Cashiers
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CashierStatusID , '-') <> 'Active'
			BEGIN

				SET @ErrorMessage = 'Cashier must be Active'

				IF @LanguageID = 2
					SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @CashierMangaedByUser IS NOT NULL
			BEGIN

				SELECT @CashierEmpID = ID
					FROM HrEmpTable 
				WHERE UserID		= @CashierMangaedByUser
					AND EmpStatusID	= 'On Duty'

				IF @CashierEmpID IS NULL
				BEGIN
			
					SET @ErrorMessage = 'Cashier id is not belong to any employee'

					IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			ELSE
			BEGIN
				
				SET @ErrorMessage = 'Cashier managed by user is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID = 'Custody' 
		BEGIN

			IF @ReceiptAccountTypeID <> 'Custody'
			BEGIN

				SET @ErrorMessage =  ' Whwn Method Type is Custody the Receipt Account Type must be Custody'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
	
			SELECT	@CustodyStatusID	= CustodyStatusID	,
					@EmpID				= EmpID
				FROM CashCustodyTable
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
			BEGIN

				SET @ErrorMessage = 'Custody must be Paid'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE CashCustodyTable_ReceiptAutomatic	@ReceiptAccountID			, @EmpID					, 
														@PropertyInvoiceDate		, @ReceiptAmount			, 
														@DescriptionEn				, @DescriptionAr			,
														@CurrencyID					, @MainCurrencyID			, 
														@ExchangeRate				, NULL						,
														NULL						, NULL						,
														NULL						, NULL						, 
														NULL						, NULL						,
														NULL						, NULL						,
														@ReferenceTableName			, @ReferenceTableRecordID	, 
														@CompanyID					, @LanguageID				, 
														@ErrorMessage	OUTPUT

		END
				
		ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Bank'
			BEGIN
				
				SET @ErrorMessage =  ' Whwn Method Type is Bank Transfeer or e-Receipt the Receipt Account Type must be Bank'
					
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي ااو دفع الكتروني يجب ان يكون نوع حساب الاستلام هو بنك'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @ReceiptCompanyID = BankCompanyID
				FROM BankTable
			WHERE ID = @ReceiptAccountID

		END
				
		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN
							
				SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END

		END
				
		ELSE
		BEGIN					
			
			SET @ErrorMessage = 'Receipt method is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
				
		END
			
	END
			
	ELSE
	BEGIN
	
		SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Method Type ### ### END

	-- ### ### Receipt Account Type ### ### START
	IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' )
	BEGIN				
		
		SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Account Type ### ### END
				
	SET @DimensionTransID_IN = NULL


	EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
														@ID_Journal_Trans		OUTPUT	, 0										,
														@ReceiptAccountTypeID			, @ReceiptAccountID						,
														@ReceiptAmount					, 0										,  
														@MainCurrencyReceiptAmount		, 0										,
														@CurrencyID						, @ExchangeRate							,
														NULL							, NULL									,
														NULL							, 
														@DescriptionEn					, @DescriptionAr						, 
														NULL							, NULL									, 
														NULL							, NULL									, 
														NULL							,
														NULL							, NULL									, 
														NULL							,
														0								, 0										,
														@DimensionTransID_IN			, 
														NULL							, NULL									,
														NULL							, NULL									, 
														NULL							, NULL									,
														NULL							, NULL									,
														NULL							,
														@ReferenceTableName				, @ReferenceTableRecordID				,
														''								,
														@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
														@ReceiptCompanyID				, @UserID								,
														@LanguageID						, @ErrorMessage					OUTPUT

	IF @ReceiptMethodTypeID = 'Cheque'
	BEGIN

		EXECUTE CashReceiptCheques_Receive	@ReceiptBankNameID			, @ReceiptChequeNumber			, 
											@ReceiptChequeID 	OUTPUT	,
											@PropertyInvoiceDate		, @ReceiptChequeDate			, 
											@ReceiptAccountTypeID		, @ReceiptAccountID				, 
											@CashierID					, @ReceiptMethodID				,
											'Customer'					, @CustID						, 
											@ID_Journal					, @ID_Journal_Trans				,
											'REsPropertyInvoices'		, @PropertyInvoiceID			,
											@ReferenceTableName			, @ReferenceTableRecordID		,
											@UserID						, @PropertyInvoiceDate			, 
											@CompanyID					, @UserID						, @LanguageID

	END
	

END



-- SQL_STORED_PROCEDURE REsPropertyInvoiceReceipts_Validate



CREATE PROCEDURE[dbo].[REsPropertyInvoiceReceipts_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@PropertyInvoiceID					INT
	
	DECLARE @ReceiptAmount						DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)

	DECLARE	@ReceiptMethodID					INT					DECLARE @ReceiptMethodTypeID				VARCHAR(50)
	DECLARE @ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT
	
	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE	@TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@PropertyInvoiceID			= PropertyInvoiceID			,
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM REsPropertyInvoiceReceipts
	WHERE ID = @ID
	
	IF ISNULL(@ReceiptAmount , 0) <= 0
	BEGIN
				
		SET @ErrorMessage = 'Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
	BEGIN
					
		SET @ErrorMessage = 'Main Currency Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ العمله الرئيسيه صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	-- ### ### Receipt Method Type ### ### START
	IF @ReceiptMethodID IS NULL
	BEGIN
		
		SET @ErrorMessage =  'Receipt Method is empty' 					
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'طريقة الاستلام فارغه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	ELSE IF @ReceiptMethodTypeID IS NOT NULL 
	BEGIN
				
		IF @ReceiptAccountTypeID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Receipt Account Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		ELSE IF @ReceiptAccountCode IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account Code is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		ELSE IF @ReceiptAccountID IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END
					
		IF @ReceiptMethodTypeID = 'Cheque'
		BEGIN
											
			IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
			BEGIN
									
				SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END	
		END

		ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
			(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage =  ' Cheque Details must be empty' 										
			ELSE IF @LanguageID = 2
				SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END	
			
		ELSE IF @ReceiptMethodTypeID = 'Cash'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Cashier'
			BEGIN
									
				SET @ErrorMessage =  ' Whwn Method Type is Cash the Receipt Account Type must be Cashier'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @CashierStatusID		= NULL
			SET @CashierMangaedByUser	= NULL
			SET @CashierEmpID			= NULL

			SELECT	@CashierStatusID		= StatusID		,
					@CashierMangaedByUser	= MangaedByUser
				FROM Cashiers
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CashierStatusID , '-') <> 'Active'
			BEGIN

			
				SET @ErrorMessage = 'Cashier must be Active'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
						
			IF @CashierMangaedByUser IS NOT NULL
			BEGIN

				SELECT @CashierEmpID = ID
					FROM HrEmpTable 
				WHERE UserID		= @CashierMangaedByUser
					AND EmpStatusID	= 'On Duty'

				IF @CashierEmpID IS NULL
				BEGIN
											
					SET @ErrorMessage = 'Cashier id is not belong to any employee'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'
						
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			ELSE
			BEGIN
							
				SET @ErrorMessage = 'Cashier managed by user is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID = 'Custody' 
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Custody'
			BEGIN
									
				SET @ErrorMessage =  ' Whwn Method Type is Custody the Receipt Account Type must be Custody'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT	@CustodyStatusID	= CustodyStatusID
				FROM CashCustodyTable
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
			BEGIN

			
				SET @ErrorMessage = 'Custody must be Paid'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Bank'
			BEGIN
				
				SET @ErrorMessage =  ' Whwn Method Type is Bank Transfeer the Receipt Account Type must be Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي يجب ان يكون نوع حساب الاستلام هو بنك'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN
									
				SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
			
		ELSE
		BEGIN
								
			SET @ErrorMessage = 'Receipt method is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
				
		END
	END
		
	ELSE
	BEGIN
			
				
		SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Method Type ### ### END

	-- ### ### Receipt Account Type ### ### START
	IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' ) 
	BEGIN
				
		SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END
	-- ### ### Receipt Account Type ### ### END
END



-- SQL_STORED_PROCEDURE REsPropertyInvoices_Cancel






-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoices_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsPropertyInvoices_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoices_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PropertyInvoiceID				INT
	DECLARE @PropertyInvoiceSeqID			INT						DECLARE @PropertyInvoiceStatusID			VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyInvoiceDate				DATE
	DECLARE @CustID							INT						DECLARE	@PropertyContractID					INT
	DECLARE @CustPostingProfileID			INT						DECLARE	@PaymentTermID						INT

	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE @TaxAmount						DECIMAL(18,6)			DECLARE @MainCurrencyTaxAmount				DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate					INT
	
	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE @ReceiptAmount					DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	DECLARE @ReceiptAmount_Validation		DECIMAL(18,6)

	DECLARE @ReceiptMethodID				INT						DECLARE	@ReceiptMethodTypeID				VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID			VARCHAR(50)				DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID				INT
	
	DECLARE @ReferenceTableName				VARCHAR(50)				DECLARE @ReferenceTableRecordID				INT

	DECLARE	@TransID						INT		
	DECLARE @TransCount						INT						DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyInvoiceID			= ID						, @Code							= Code						, 
			@PropertyInvoiceDate		= PropertyInvoiceDate		, @PropertyInvoiceStatusID		= PropertyInvoiceStatusID	, 
			@AccountTypeID				= AccountTypeID				, @AccountCode					= AccountCode				,
			@AccountID					= AccountID					, 
			@PaymentTermID				= PaymentTermID				,
			@ReceiptAmount				= ReceiptAmount				, @PropertyContractID			= PropertyContractID		,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, @CurrencyID					= CurrencyID
		FROM REsPropertyInvoices
	WHERE ID = @ID

	IF @PropertyInvoiceStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @PropertyInvoiceSeqID	= PropertyInvoiceSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyInvoiceSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property Invoice ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@PropertyInvoiceSeqID	, 
													@CompanyID				, @PropertyInvoiceDate	, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsPropertyInvoices
				SET Code			= @Code
			WHERE ID = @ID
		
		END

		SET @ReferenceTableName		= 'REsPropertyInvoices'
		SET @ReferenceTableRecordID	= @ID

	END	

	--############# Currency #################
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN
					
			SET @ErrorMessage = ' Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN
			
			SET @ErrorMessage = ' Main Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PropertyInvoiceDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
						
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		UPDATE REsPropertyInvoices
			SET CurrencyID			= @CurrencyID		,
				MainCurrencyID		= @MainCurrencyID	,
				ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################

	--### ### ###  Update REsPropertyInvoiceTrans ### ### ###  START

	UPDATE REsPropertyInvoiceTrans
		SET CurrencyID		= @CurrencyID		,
			MainCurrencyID	= @MainCurrencyID	,
			ExchangeRate	= @ExchangeRate
	WHERE PropertyInvoiceID = @ID

	DECLARE REsPropertyInvoiceTrans CURSOR FOR  
		SELECT ID
			FROM REsPropertyInvoiceTrans
				WHERE PropertyInvoiceID = @ID
		
	OPEN REsPropertyInvoiceTrans   
		
	FETCH NEXT FROM REsPropertyInvoiceTrans INTO @TransID
		
	WHILE @@FETCH_STATUS = 0   
	BEGIN
			
		EXECUTE REsPropertyInvoiceTrans_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
		FETCH NEXT FROM REsPropertyInvoiceTrans INTO @TransID
			
	END

	CLOSE REsPropertyInvoiceTrans   
	DEALLOCATE REsPropertyInvoiceTrans

	--### ### ###  Update REsPropertyInvoiceTrans ### ### ###  END

	-- ### #### ##### Receipts ### #### ##### START
	BEGIN
			
		SET @TransCount	= 0

		SELECT @TransCount	= COUNT(ID)
			FROM REsPropertyInvoiceReceipts
		WHERE PropertyInvoiceID = @ID

		IF ISNULL(@TransCount , 0) = 0 
		AND (@ReceiptMethodID			IS NOT NULL 
			OR @ReceiptMethodTypeID		IS NOT NULL
			OR @ReceiptAccountTypeID	IS NOT NULL
			OR @ReceiptAccountCode		IS NOT NULL
			OR @ReceiptAccountID		IS NOT NULL
			OR @ReceiptAmount			> 0			)
		BEGIN
				
			IF @ReceiptMethodID				IS NULL 
				OR @ReceiptMethodTypeID		IS NULL
				OR @ReceiptAccountTypeID	IS NULL
				OR @ReceiptAccountCode		IS NULL
				OR @ReceiptAccountID		IS NULL
				OR @ReceiptAmount			<= 0
			BEGIN

				SET @ErrorMessage	= ' Please enter the Receipt Method information and Receipt Amount'
				
				IF @LanguageID = 2
					SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
				
			SET @MainCurrencyReceiptAmount	= @ReceiptAmount * @ExchangeRate
		
		END
		ELSE IF @TransCount > 0
		BEGIN
			
			IF @ReceiptMethodID				IS NOT NULL 
				OR @ReceiptMethodTypeID		IS NOT NULL
				OR @ReceiptAccountTypeID	IS NOT NULL
				OR @ReceiptAccountCode		IS NOT NULL
				OR @ReceiptAccountID		IS NOT NULL
			BEGIN
					
				SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
				
				IF @LanguageID = 2
					SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
				
			SET @ReceiptAmount				= 0
			SET @MainCurrencyReceiptAmount	= 0
				
			UPDATE REsPropertyInvoiceReceipts
				SET CurrencyID					= @CurrencyID					,
					MainCurrencyID				= @MainCurrencyID				,
					ExchangeRate				= @ExchangeRate					,
					MainCurrencyReceiptAmount	= ReceiptAmount * @ExchangeRate
			WHERE PropertyInvoiceID = @ID

			UPDATE REsPropertyInvoiceReceipts
				SET	MainCurrencyReceiptAmount	= DBO.Currency_GetRoundedValue(MainCurrencyReceiptAmount, @MainCurrencyID, -1)
			WHERE PropertyInvoiceID = @ID


			DECLARE REsPropertyInvoiceReceipts CURSOR FOR  
				SELECT ID
					FROM REsPropertyInvoiceReceipts
						WHERE PropertyInvoiceID = @ID

			OPEN REsPropertyInvoiceReceipts

			FETCH NEXT FROM REsPropertyInvoiceReceipts INTO @TransID
			
			WHILE @@FETCH_STATUS = 0   
			BEGIN
			
				EXECUTE REsPropertyInvoiceReceipts_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
				FETCH NEXT FROM REsPropertyInvoiceReceipts INTO @TransID
			
			END

			CLOSE REsPropertyInvoiceReceipts   
			DEALLOCATE REsPropertyInvoiceReceipts

			SELECT	@ReceiptAmount				= SUM(ReceiptAmount)	,
					@MainCurrencyReceiptAmount	= SUM(MainCurrencyReceiptAmount)
				FROM REsPropertyInvoiceReceipts
			WHERE PropertyInvoiceID = @ID

			SET @ReceiptAmount				= ISNULL(@ReceiptAmount				, 0)
			SET @MainCurrencyReceiptAmount	= ISNULL(@MainCurrencyReceiptAmount , 0)
			
			SET @ReceiptMethodID		= NULL
			SET @ReceiptMethodTypeID	= NULL
			SET @ReceiptAccountTypeID	= NULL
			SET @ReceiptAccountID		= NULL
			SET @ReceiptAccountCode		= NULL
		
		END

	END
	-- ### #### ##### Receipts ### #### ##### END

	-- الرجع لتفعيلها بعد عمل كود للعقار في الضرائب
	--EXECUTE LedgerTaxTransactions_CreateAutomatic	'CI'		, @ID		, NULL			, 
	--												NULL		, NULL		, NULL			,
	--												NULL		, NULL		, NULL			,
	--												@CompanyID	, @UserID	, @LanguageID

	SELECT  @NetTotalBeforeDiscount				= ISNULL(SUM(NetTotalBeforeDiscount)			, 0)	,
			@NetTotalAfterDiscount				= ISNULL(SUM(NetTotalAfterDiscount)				, 0)	,
			@DiscountTotal						= ISNULL(SUM(DiscountTotal)						, 0)	,
			@MainCurrencyNetTotalAfterDiscount	= ISNULL(SUM(MainCurrencyNetTotalAfterDiscount)	, 0)	,
			@TaxAmount							= ISNULL(SUM(TaxAmount)							, 0)	,
			@MainCurrencyTaxAmount				= ISNULL(SUM(MainCurrencyTaxAmount)				, 0)	,
			@NetTotalAfterTax					= ISNULL(SUM(NetTotalAfterTax)					, 0)	,
			@MainCurrencyNetTotalAfterTax		= ISNULL(SUM(MainCurrencyNetTotalAfterTax)		, 0)
		FROM REsPropertyInvoiceTrans 
	WHERE PropertyInvoiceID = @ID

	SET @NetTotalBeforeDiscount					= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount				, @CurrencyID		, -1)

	SET @NetTotalAfterDiscount					= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount				, @CurrencyID		, -1)

	SET @DiscountTotal							= DBO.Currency_GetRoundedValue(@DiscountTotal						, @CurrencyID		, -1)

	SET @MainCurrencyNetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID	, -1)

	SET @TaxAmount								= DBO.Currency_GetRoundedValue(@TaxAmount							, @CurrencyID		, -1)

	SET @NetTotalAfterTax						= DBO.Currency_GetRoundedValue(@NetTotalAfterTax					, @CurrencyID		, -1)

	SET @MainCurrencyTaxAmount					= DBO.Currency_GetRoundedValue(@MainCurrencyTaxAmount				, @MainCurrencyID	, -1)

	SET @MainCurrencyNetTotalAfterTax			= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax		, @MainCurrencyID	, -1)

	SET @ReceiptAmount							= DBO.Currency_GetRoundedValue(@ReceiptAmount						, @CurrencyID		, -1)

	SET @MainCurrencyReceiptAmount				= DBO.Currency_GetRoundedValue(@MainCurrencyReceiptAmount			, @MainCurrencyID	, -1)


	IF @ReceiptAmount > @NetTotalAfterTax
	BEGIN
			
		SET @ErrorMessage = 'Total of receipt amount should be less than Or equal To net total after tax '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى المبلغ المستلم لابد أن يكون أقل من أو يساوى صافى الإجمالى بعد الضريبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF @MainCurrencyReceiptAmount > @MainCurrencyNetTotalAfterTax
	BEGIN

		SET @ErrorMessage = 'Total of main currency receipt amount must be less than or equal main currency net total after tax'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى المبلغ المستلم للعمله الرئيسيه لابد أن يكون أقل من أو يساوى صافى الإجمالى بعد الضريبة للعمله الرئيسيه'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	UPDATE REsPropertyInvoices
		SET NetTotalBeforeDiscount				= @NetTotalBeforeDiscount			,
			DiscountTotal						= @DiscountTotal					,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount			,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount,
			TaxAmount							= @TaxAmount						,
			NetTotalAfterTax					= @NetTotalAfterTax					,
			MainCurrencyTotalTax				= @MainCurrencyTaxAmount			,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterTax		,
			MainCurrencyID						= @MainCurrencyID					,
			ExchangeRate						= @ExchangeRate						,
			ReceiptAmount						= @ReceiptAmount					,
			MainCurrencyReceiptAmount			= @MainCurrencyReceiptAmount		,
			ReceiptMethodID						= @ReceiptMethodID					,
			ReceiptMethodTypeID					= @ReceiptMethodTypeID				,
			ReceiptAccountTypeID				= @ReceiptAccountTypeID				,
			ReceiptAccountCode					= @ReceiptAccountCode				,
			ReceiptAccountID					= @ReceiptAccountID			
	WHERE ID = @ID

END


-- SQL_STORED_PROCEDURE REsPropertyInvoices_Delete


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyInvoices_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsPropertyInvoices_FinalApprove


-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoices_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE @PropertyInvoiceID					INT					DECLARE @PropertyInvoiceCode				VARCHAR(50)
	DECLARE	@PropertyInvoiceStatusID			VARCHAR(50)			DECLARE @PropertyInvoiceDate				DATE
	DECLARE	@CustInvoiceDueDate					DATE

	DECLARE @AccountTypeID						VARCHAR(50)			DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID							INT
	DECLARE	@AccountNameAr						VARCHAR(250)		DECLARE	@AccountNameEn						VARCHAR(250)
	DECLARE @AccountPostingProfileID			INT					DECLARE	@PaymentTermID						INT	
	DECLARE @EmpStatusID						VARCHAR(50)			DECLARE @DeductionTypeID					INT

	DECLARE @DescriptionAr						VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @DescriptionAr_Trans				VARCHAR(250)		DECLARE @DescriptionEn_Trans				VARCHAR(250)
		
	DECLARE @CustPostingProfileID				INT
		
	DECLARE	@NumberOfDays						INT					DECLARE	@AutomaticReceipt					BIT
	DECLARE	@PaymentPercentage					DECIMAL(18,2)

	DECLARE @ReceiptAmount						DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	DECLARE @ReceiptAmount_Validation			DECIMAL(18,6)

	DECLARE @ReceiptMethodID					INT					DECLARE	@ReceiptMethodTypeID				VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT					DECLARE @ReceiptCompanyID					INT
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	DECLARE @CashBookID							INT					DECLARE @CashBookStatusID					VARCHAR(50)
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE				DECLARE	@ReceiptChequeID					INT

	DECLARE @ID_Journal							INT					DECLARE @ID_Journal_Trans					INT
	DECLARE @JournalNameID						INT					DECLARE @VoucherID							VARCHAR(50)
	DECLARE @JournalStatusID					VARCHAR(50)

	DECLARE @ID_Journal_Trans_Cust				INT

	DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						INT					DECLARE @CreatedDate						DATE
	DECLARE @Note								VARCHAR(500)

	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@ExchangeRate						DECIMAL(18,6)				
	
	DECLARE @TransID							INT					DECLARE @TransCompanyID						INT
	
	DECLARE @LedgerAccountID					INT
	
	DECLARE @ID_Journal_Trans_Debit				INT					DECLARE @ID_Journal_Trans_Credit			INT

	DECLARE @EmpID								INT					DECLARE @EmpTransID_Out						INT
	DECLARE @EmpCompanyID						INT

	DECLARE @PropertyContractTypeID				INT					DECLARE @PropertyContractMainTypeID			VARCHAR(50)
	DECLARE @PropertyContractID					INT	

	DECLARE	@Qty								INT
	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@DiscountTypeID						INT					DECLARE	@DiscountAccountTypeID				VARCHAR(50)
	DECLARE	@DiscountAccountID					INT					DECLARE	@DiscountAccountCode				VARCHAR(50)
	DECLARE @NetTotalAfterDiscount				DECIMAL(18,6)		DECLARE	@MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax					DECIMAL(18,6)		DECLARE	@MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax_Sum				DECIMAL(18,6)		DECLARE	@MainCurrencyNetTotalAfterTax_Sum	DECIMAL(18,6)
	
	DECLARE @ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID				INT
		
	DECLARE	@TransCount							INT					DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyInvoiceID					= ID								, @PropertyInvoiceCode				= Code							,
			@AccountTypeID						= AccountTypeID						, @AccountCode						= AccountCode					,
			@AccountID							= AccountID							, @PropertyContractID				= PropertyContractID			,
			@PropertyInvoiceStatusID			= PropertyInvoiceStatusID			, @PropertyInvoiceDate				= PropertyInvoiceDate			, 
			@DescriptionEn						= DescriptionEn						, @DescriptionAr					= DescriptionAr					, 
			@PaymentTermID						= PaymentTermID						, 
			@ReceiptAmount						= ReceiptAmount						, @MainCurrencyReceiptAmount		= MainCurrencyReceiptAmount		,
			@ReceiptMethodID					= ReceiptMethodID					, @ReceiptMethodTypeID				= ReceiptMethodTypeID			,
			@ReceiptAccountTypeID				= ReceiptAccountTypeID				, @ReceiptAccountCode				= ReceiptAccountCode			,
			@ReceiptAccountID					= ReceiptAccountID					,
			@ReceiptBankNameID					= ReceiptBankNameID					, @ReceiptChequeNumber				= ReceiptChequeNumber			,
			@ReceiptChequeDate					= ReceiptChequeDate					, @CashierID						= CashierID						,
			@CurrencyID							= CurrencyID						, @ExchangeRate						= ExchangeRate					,
			@NetTotalBeforeDiscount				= NetTotalBeforeDiscount			, 
			@DiscountTotal						= DiscountTotal						, @NetTotalAfterDiscount			= NetTotalAfterDiscount			,
			@NetTotalAfterTax					= NetTotalAfterTax					, 
			@MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount , @MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax	,
			@VoucherID							= LedgerVoucherID
		FROM REsPropertyInvoices
	WHERE ID = @ID

	SELECT	@PropertyContractTypeID		= PropertyContractTypeID		,
			@PropertyContractMainTypeID	= PropertyContractMainTypeID
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID

	SET @ReferenceTableName		= 'REsPropertyInvoices'
	SET @ReferenceTableRecordID	= @PropertyInvoiceID

	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

		
	IF @PropertyInvoiceStatusID = 'Requested'
	BEGIN

		-- ### ### ###	Validation ### ### ### -- BEGIN
		BEGIN
			
			-- 2 Customer Invoice Trans No Records
			SELECT @TransCount = COUNT(ID) 
				FROM REsPropertyInvoiceTrans
			WHERE PropertyInvoiceID = @PropertyInvoiceID
			
			IF ISNULL(@TransCount , 0) = 0
			BEGIN

				SET @ErrorMessage = 'There is no records in Customer invoice trans'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'لاتوجد حركات لفاتورة العميل'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ReceiptAmount > @NetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Receipt amount should be less than Or Equal Net Total After Tax'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المستلم لابد أن يكون أقل من أو يساوى إجمالي الفاتوره بعد الضريبه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyReceiptAmount > @MainCurrencyNetTotalAfterTax
			BEGIN

				SET @ErrorMessage = 'Main Currency Receipt amount should be less than Or Equal Main Currency Net Total After Tax'
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' المبلغ المستلم بالعمله الرئيسيه لابد أن يكون أقل من أو يساوى إجمالي الفاتوره بعد الضريبه بالعمله الرئيسيه '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		-- ### ### ###	Validation	### ### --End
		
		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN
					
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN

				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
	
				SELECT	@AccountNameAr	= FullNameAr	,
						@AccountNameEn	= FullNameEn	,
						@EmpStatusID	= EmpStatusID	,
						@EmpCompanyID	= EmpCompanyID
					FROM HrEmpTable
				WHERE ID = @AccountID

				IF @EmpStatusID <> 'On Duty'
				BEGIN

					SET @ErrorMessage = 'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor' , 'Employee')
			BEGIN

				SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		ELSE
		BEGIN

			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @PropertyInvoiceStatusID = 'Posted'

		IF @ReceiptAmount > 0 AND @ReceiptAmount < @NetTotalAfterTax
		BEGIN
			SET @PropertyInvoiceStatusID = 'Partially Paid'
		END 
		ELSE IF @ReceiptAmount > 0 AND @ReceiptAmount = @NetTotalAfterTax
		BEGIN
			SET @PropertyInvoiceStatusID = 'Fully Paid'
		END

		-- ### ### ### Create Journal ### ### ### START
		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
		SET @CreatedUser			= @UserID
		SET @CreatedDate			= GETDATE()

		SET @DescriptionEn_Trans	= @DescriptionEn
		SET @DescriptionAr_Trans	= @DescriptionAr

		IF @ID_Journal IS NULL
		BEGIN
			
			SELECT  @JournalNameID = PropertyInvoiceJN
				FROM REsParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Journal Name ID IS NULL'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'اسم دفتر القيد فارغ'
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID			= @PropertyInvoiceCode
			SET @JournalStatusID	= 'Created'
			
			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID			, @PropertyInvoiceDate	, @ID_Journal	OUTPUT	, @VoucherID	OUTPUT		, 
													@DescriptionAr_Trans	, @DescriptionEn_Trans	, @MainCurrencyID		, 
													@ReferenceDocument		, @ReferenceDate		, @ReferenceTableName	, @ReferenceTableRecordID	,
													@CreatedUser			, @CreatedDate			, @CompanyID			, 
													@UserID					, @LanguageID			,
													@Note					, @ErrorMessage OUTPUT
		END
		ELSE
		BEGIN
			
			DELETE Dimensions
				WHERE AccountJournalID = @ID_Journal

			DELETE AccountJournalTransDetails
				WHERE AccountJournalID = @ID_Journal

			DELETE AccountJournalTrans
				WHERE AccountJournalID = @ID_Journal

			UPDATE AccountJournals
				SET VoucherDate		= @PropertyInvoiceDate		,
					DescriptionEn	= @DescriptionEn_Trans	,
					DescriptionAr	= @DescriptionAr_Trans	,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END
		-- ### ### ### Create Journal ### ### ### END
		
		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --Start
		IF @NetTotalAfterTax > 0
		BEGIN

			IF @AccountTypeID IN ('Customer' , 'Vendor')
			BEGIN

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	 	@ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans	OUTPUT		, 0										,
																		@AccountTypeID					, @AccountID							,
																		@NetTotalAfterTax				, 0										,
																		@MainCurrencyNetTotalAfterTax	, 0										,
																		@CurrencyID						, @ExchangeRate							,
																		NULL							, NULL									,
																		NULL							,
																		@DescriptionEn					, @DescriptionAr						,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		NULL							, NULL									,
																		NULL							,
																		0								, 0										,
																		NULL							,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		@ReferenceTableName				, @ReferenceTableRecordID				,
																		@Note							,
																		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																		@CompanyID						, @UserID								,
																		@LanguageID						, @ErrorMessage					OUTPUT

				SET @ID_Journal_Trans_Cust = @ID_Journal_Trans

				IF @AccountTypeID = 'Customer' 
				BEGIN

					EXECUTE AccountJournalTransDetails_CreateAutomatic	1									, @ID_Journal						,				
																		@NetTotalAfterTax					, 0									,
																		@MainCurrencyNetTotalAfterTax		, 0									,
																		@CurrencyID							, 0								,
																		@ID_Journal_Trans_Cust				, 								
																		@ReferenceTableName					, @ReferenceTableRecordID			,
																		'Journal Trans'						, @ID_Journal_Trans					,
																		NULL								,
																		0									, ''								,
																		0									, NULL								,
																		@CustInvoiceDueDate					,
																		0									, @CompanyID						,
																		@UserID								, @LanguageID

				END

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN

				SET @DeductionTypeID	= NULL
				SET @EmpID				= @AccountID
				SET @EmpTransID_Out		= NULL

				SELECT @DeductionTypeID = DeductionTypeID
					FROM REsPropertyContractTypes
				WHERE ID = @PropertyContractTypeID

				IF @DeductionTypeID IS NULL
				BEGIN

				
				SET @ErrorMessage = 'Deduction Type is not defind in Property Contract Type : ' + CONVERT(VARCHAR(10), @PropertyContractTypeID)
				
				IF @LanguageID = 2
						SET @ErrorMessage = 'نوع الاقتطاع غير معرف في انواع عقود العقار :  ' + CONVERT(VARCHAR(10), @PropertyContractTypeID)

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				EXECUTE HrEmpTransactions_CreateAutomatic	@EmpTransID_Out		OUTPUT	, '****'						, 
															@EmpID						, @PropertyInvoiceDate			,
															@DescriptionEn				, @DescriptionAr				, 
															NULL						, @DeductionTypeID				, 
															'Manual'					, @NetTotalAfterTax				, 
															@PropertyInvoiceDate		, 1								,
															0							, 
															@NetTotalAfterTax			, 0								, 
															@NetTotalAfterTax			,
															NULL						, NULL							,
															NULL						, @VoucherID					,
															NULL						, NULL							, 
															NULL						, NULL							, 
															NULL						, NULL							,
															NULL						, NULL							, 
															@CurrencyID					,
															@ReferenceTableName			, @ReferenceTableRecordID		,
															''							, 
															@EmpCompanyID				, @UserID						, 
															@LanguageID					, @ErrorMessage			OUTPUT

			END

		END
		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --End
		
		---- ### ### ### CREATE JOURNAL TRANS -- Invoice Trans ### ### ### -- Start
		BEGIN

			SET @ReferenceTableName = 'REsPropertyInvoiceTrans'

			DECLARE REsPropertyInvoiceTrans CURSOR FOR  
				SELECT	PIT.ID						, PIT.CompanyID			, PIT.LedgerAccountID		, 
						PIT.DescriptionEn			, PIT.DescriptionAr		, 
						PIT.NetTotalBeforeDiscount	, PIT.DiscountTotal		, PIT.NetTotalAfterDiscount	,
						PIT.DiscountTypeID			, CDT.AccountTypeID		, CDT.AccountID				, CDT.AccountCode
					FROM REsPropertyInvoiceTrans PIT
							LEFT JOIN CustDiscountTypes CDT ON PIT.DiscountTypeID = CDT.ID
						WHERE PropertyInvoiceID = @PropertyInvoiceID
				
			OPEN REsPropertyInvoiceTrans
			
			FETCH NEXT FROM REsPropertyInvoiceTrans INTO	@TransID				, @TransCompanyID			, @LedgerAccountID			, 
															@DescriptionEn			, @DescriptionAr			, 
															@NetTotalBeforeDiscount	, @DiscountTotal			, @NetTotalAfterDiscount	,
															@DiscountTypeID			, @DiscountAccountTypeID	, @DiscountAccountID		, @DiscountAccountCode
			WHILE @@FETCH_STATUS = 0   
			BEGIN   
				
				SET @ReferenceTableRecordID	= @TransID
				SET @EmpID					= NULL

				IF @LedgerAccountID IS NULL
				BEGIN

					
					SET @ErrorMessage = 'Ledger Account must be fill '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الحساب المالي يجب تعبئته '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				IF @NetTotalBeforeDiscount > 0 AND @DiscountTypeID IS NOT NULL AND @DiscountAccountID IS NOT NULL
					SET @NetTotalAfterDiscount = @NetTotalBeforeDiscount
				
				IF @NetTotalAfterDiscount > 0
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	@ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans	OUTPUT		, 0										,
																		'Ledger'						, @LedgerAccountID						,
																		0								, @NetTotalAfterDiscount				,
																		0								, 0										,
																		@CurrencyID						, @ExchangeRate							,
																		NULL							, NULL									,
																		NULL							,
																		@DescriptionEn					, @DescriptionAr						,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		NULL							, NULL									,
																		NULL							,
																		0								, 0										,
																		NULL							,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		@ReferenceTableName				, @ReferenceTableRecordID				,
																		@Note							,
																		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																		@TransCompanyID					, @UserID								,
																		@LanguageID						, @ErrorMessage					OUTPUT

				END

				IF @DiscountTotal > 0 AND @DiscountTypeID IS NOT NULL AND @DiscountAccountID IS NOT NULL
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW		@ID_Journal						, @VoucherID							,
																			@ID_Journal_Trans	OUTPUT		, 0										,
																			@DiscountAccountTypeID			, @DiscountAccountID					,
																			@DiscountTotal					, 0										,
																			0								, 0										,
																			@CurrencyID						, @ExchangeRate							,
																			NULL							, NULL									,
																			NULL							,
																			@DescriptionEn					, @DescriptionAr						,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							,
																			NULL							, NULL									,
																			NULL							,
																			0								, 0										,
																			NULL							,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							,
																			@ReferenceTableName				, @ReferenceTableRecordID				,
																			@Note							,
																			@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																			@TransCompanyID					, @UserID								,
																			@LanguageID						, @ErrorMessage					OUTPUT

				END

				-- ### ### Intercompany ### ### START
				IF @CompanyID <> @TransCompanyID
				BEGIN
					
					EXECUTE LedgerInterCompanies_CreateAutomatic	@ID_Journal							, @VoucherID							,
																	@ID_Journal_Trans_Debit	OUTPUT		, @ID_Journal_Trans_Credit	OUTPUT		,
																	@CompanyID							, @TransCompanyID						, 
																	@NetTotalAfterDiscount				, @MainCurrencyNetTotalAfterDiscount	,
																	@CurrencyID							, @MainCurrencyID						,
																	0									,
																	@DescriptionEn						, @DescriptionAr						,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	NULL								, NULL									,
																	@ReferenceTableName					, @ReferenceTableRecordID				,
																	@Note								,
																	@CompanyID							, @UserID								,
																	@LanguageID							, @ErrorMessage		OUTPUT

				END
				-- ### ### Intercompany ### ### END
				
				FETCH NEXT FROM REsPropertyInvoiceTrans INTO	@TransID				, @TransCompanyID			, @LedgerAccountID			, 
																@DescriptionEn			, @DescriptionAr			, 
																@NetTotalBeforeDiscount	, @DiscountTotal			, @NetTotalAfterDiscount	,
																@DiscountTypeID			, @DiscountAccountTypeID	, @DiscountAccountID		, @DiscountAccountCode
			
			END

			CLOSE REsPropertyInvoiceTrans
			DEALLOCATE REsPropertyInvoiceTrans


		END

		---- ### ### ### Receipts  ### ### ### --Start
		--BEGIN
			
		--	IF @CashierID IS NOT NULL
		--	BEGIN

		--		SELECT @CashierStatusID = StatusID
		--			FROM Cashiers
		--		WHERE ID = @CashierID
			
		--		IF ISNULL(@CashierStatusID , '-') <> 'Active'
		--		BEGIN
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Selected Cashier IS Not Active'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'الكاشير المختار غير مُفعل'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN
		--		END

		--	END
				
		--	EXECUTE CustPaymentTerms_ReceiptMethodValidation	@PaymentTermID					, @ReceiptMethodID						,
		--														@NetTotalAfterTax					, @ReceiptAmount						,
		--														@ReceiptAmount_Validation	OUTPUT	,
		--														@NumberOfDays				OUTPUT	, @PaymentPercentage			OUTPUT	,
		--														@AutomaticReceipt			OUTPUT	,
		--														@CompanyID							, @UserID								,
		--														@LanguageID							, @ErrorMessage					OUTPUT
		--	IF @ErrorMessage <> 'OK'
		--	BEGIN

		--		RAISERROR(@ErrorMessage , 18 , 1)
		--		RETURN

		--	END
			
		--	SET @ReferenceTableName		= 'REsPropertyInvoices'
		--	SET @ReferenceTableRecordID	= @PropertyInvoiceID

		--	SET @DescriptionEn_Trans	= 'Direct receipt from Property invoice : '		+ @PropertyInvoiceCode	+ ', In : '		+ CONVERT( VARCHAR(30) , @PropertyInvoiceDate)
		--	SET @DescriptionAr_Trans	= 'الاستلام المباشر من فاتورة العقار رقم : '	+ @PropertyInvoiceCode	+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @PropertyInvoiceDate)
			
		--	SET @TransCount	= 0

		--	SELECT @TransCount	= COUNT(ID)
		--		FROM REsPropertyInvoiceReceipts
		--	WHERE PropertyInvoiceID = @PropertyInvoiceID

		--	IF ISNULL(@TransCount , 0) = 0 
		--	AND (@ReceiptMethodID			IS NOT NULL 
		--		OR @ReceiptMethodTypeID		IS NOT NULL
		--		OR @ReceiptAccountTypeID	IS NOT NULL
		--		OR @ReceiptAccountCode		IS NOT NULL
		--		OR @ReceiptAccountID		IS NOT NULL
		--		OR @ReceiptAmount			> 0			)
		--	BEGIN
				
		--		IF @ReceiptMethodID				IS NULL 
		--			OR @ReceiptMethodTypeID		IS NULL
		--			OR @ReceiptAccountTypeID	IS NULL
		--			OR @ReceiptAccountCode		IS NULL
		--			OR @ReceiptAccountID		IS NULL
		--			OR @ReceiptAmount			<= 0
		--		BEGIN

		--			IF @LanguageID = 1
		--				SET @ErrorMessage	= ' Please enter the Receipt Method information and Receipt Amount'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		IF ISNULL(@ReceiptAmount , 0) <= 0
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Receipt Amount Is Zero'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
			
		--		-- ### ### Receipt Method Type ### ### START
		--		IF @ReceiptMethodID IS NULL
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage =  'Receipt Method is not defined'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage =  'طريقة الاستلام غير معرف'

		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
		
		--		ELSE IF @ReceiptMethodTypeID IS NOT NULL 
		--		BEGIN
				
		--			IF @ReceiptAccountTypeID IS NULL
		--			BEGIN

		--				IF @LanguageID = 1
		--					SET @ErrorMessage = 'Receipt Account Type is not defined'
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN

		--			END

		--			ELSE IF @ReceiptAccountCode IS NULL
		--			BEGIN

		--				IF @LanguageID = 1
		--					SET @ErrorMessage = 'Receipt Account Code is not defined'
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN

		--			END

		--			ELSE IF @ReceiptAccountID IS NULL
		--			BEGIN

		--				IF @LanguageID = 1
		--					SET @ErrorMessage = 'Receipt Account is not defined'
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN

		--			END
				
		--			SET @ReceiptCompanyID = @CompanyID

		--			IF @ReceiptMethodTypeID = 'Cheque'
		--			BEGIN
						
		--				IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
		--				BEGIN
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN
		--				END

		--				IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Cashier' , 'Bank')
		--				BEGIN
						
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' When Method Type is Cheque the Receipt Account Type must be Ledger, Cashier OR Bank'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام شيك يجب ان يكون نوع حساب الاستلام هو حسابات، كاشير او بنك'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END
					
		--			END
				
		--			ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
		--				(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
		--			BEGIN
					
		--				IF @LanguageID = 1
		--					SET @ErrorMessage =  ' Cheque Details must be empty' 										
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN

		--			END
				
		--			ELSE IF @ReceiptMethodTypeID = 'Cash'
		--			BEGIN
									
		--				IF @ReceiptAccountTypeID <> 'Cashier'
		--				BEGIN

		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' When Method Type is Cash the Receipt Account Type must be Cashier'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END
					
		--				SET @CashierStatusID		= NULL
		--				SET @CashierMangaedByUser	= NULL
		--				SET @CashierEmpID			= NULL

		--				SELECT	@CashierStatusID		= StatusID		,
		--						@CashierMangaedByUser	= MangaedByUser
		--					FROM Cashiers
		--				WHERE ID = @ReceiptAccountID

		--				IF ISNULL(@CashierStatusID , '-') <> 'Active'
		--				BEGIN

		--					IF @LanguageID = 1
		--						SET @ErrorMessage = 'Cashier must be Active'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--				IF @CashierMangaedByUser IS NOT NULL
		--				BEGIN

		--					SELECT @CashierEmpID = ID
		--						FROM HrEmpTable 
		--					WHERE UserID		= @CashierMangaedByUser
		--						AND EmpStatusID	= 'On Duty'

		--					IF @CashierEmpID IS NULL
		--					BEGIN
							
		--						IF @LanguageID = 1
		--							SET @ErrorMessage = 'Cashier id is not belong to any employee'
		--						ELSE IF @LanguageID = 2
		--							SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'
						
		--						RAISERROR(@ErrorMessage , 18 , 1)
		--						RETURN

		--					END

		--				END
		--				ELSE
		--				BEGIN

		--					IF @LanguageID = 1
		--						SET @ErrorMessage = 'Cashier managed by user is not defined'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--			END

		--			ELSE IF @ReceiptMethodTypeID = 'Custody' 
		--			BEGIN
					
		--				IF @ReceiptAccountTypeID <> 'Custody'
		--				BEGIN
					
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' When Method Type is Custody the Receipt Account Type must be Custody'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END
					
		--				SELECT	@CustodyStatusID	= CustodyStatusID	,
		--						@EmpID				= EmpID
		--					FROM CashCustodyTable
		--				WHERE ID = @ReceiptAccountID

		--				IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
		--				BEGIN

		--					IF @LanguageID = 1
		--						SET @ErrorMessage = 'Custody must be Paid'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--				EXECUTE CashCustodyTable_ReceiptAutomatic	@ReceiptAccountID			, @EmpID					, 
		--															@PropertyInvoiceDate		, @ReceiptAmount			, 
		--															@DescriptionEn				, @DescriptionAr			,
		--															@CurrencyID					, @MainCurrencyID			, 
		--															@ExchangeRate				, NULL						,
		--															NULL						, NULL						,
		--															NULL						, NULL						, 
		--															NULL						, NULL						,
		--															NULL						, NULL						,
		--															@ReferenceTableName			, @ReferenceTableRecordID	, 
		--															@CompanyID					, @LanguageID				, 
		--															@ErrorMessage	OUTPUT
				
		--			END
				
		--			ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		--			BEGIN
				
		--				IF @ReceiptAccountTypeID <> 'Bank'
		--				BEGIN
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' When Method Type is Bank Transfeer or e-Receipt the Receipt Account Type must be Bank'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي ااو دفع الكتروني يجب ان يكون نوع حساب الاستلام هو بنك'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN
		--				END

		--				SELECT @ReceiptCompanyID = BankCompanyID
		--					FROM BankTable
		--				WHERE ID = @ReceiptAccountID

		--			END
				
		--			ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		--			BEGIN
					
		--				IF @ReceiptAccountTypeID <> 'Ledger'
		--				BEGIN

		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' When Method Type is Card the Receipt Account Type must be Ledger'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--			END
				
		--			ELSE
		--			BEGIN
					
		--				IF @LanguageID = 1
		--					SET @ErrorMessage = 'Receipt method is not defined'
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN
				
		--			END
			
		--		END
			
		--		ELSE
		--		BEGIN

		--			IF @LanguageID = 1
		--				SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
		--		-- ### ### Receipt Method Type ### ### END

		--		-- ### ### Receipt Account Type ### ### START
		--		IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' )
		--		BEGIN
				
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
		--		-- ### ### Receipt Account Type ### ### END

		--		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
		--															@ID_Journal_Trans		OUTPUT	, 0										,
		--															@AccountTypeID					, @AccountID							, 
		--															0								, @ReceiptAmount						, 
		--															0								, @MainCurrencyReceiptAmount			, 
		--															@CurrencyID						, @ExchangeRate							,
		--															NULL							, NULL									,
		--															NULL							, 
		--															@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
		--															NULL							, NULL									, 
		--															NULL							, NULL									, 
		--															NULL							,
		--															NULL							, NULL									, 
		--															NULL							,
		--															0								, 0										,
		--															NULL							, 
		--															NULL							, NULL									,
		--															NULL							, NULL									, 
		--															NULL							, NULL									,
		--															NULL							, NULL									,
		--															NULL							,
		--															@ReferenceTableName				, @ReferenceTableRecordID				,
		--															NULL							,
		--															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
		--															@CompanyID						, @UserID								,
		--															@LanguageID						, @ErrorMessage					OUTPUT

		--		IF @AccountTypeID = 'Customer' 
		--		BEGIN

		--			EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
		--																0								, @ReceiptAmount					,
		--																0								, @MainCurrencyReceiptAmount		,
		--																NULL							, @ExchangeRate						,
		--																@ID_Journal_Trans				, 								
		--																@ReferenceTableName				, @ReferenceTableRecordID			,
		--																'Journal Trans'					, @ID_Journal_Trans					,
		--																@ID_Journal_Trans_Cust			,
		--																0								, ''								,
		--																0								, NULL								,
		--																NULL							,
		--																0								, @CompanyID						,
		--																@UserID							, @LanguageID
		--		END

		--		EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
		--															@ID_Journal_Trans		OUTPUT	, 0										,
		--															@ReceiptAccountTypeID			, @ReceiptAccountID						,
		--															@ReceiptAmount					, 0										,  
		--															@MainCurrencyReceiptAmount		, 0										,
		--															@CurrencyID						, @ExchangeRate							,
		--															NULL							, NULL									,
		--															NULL							, 
		--															@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
		--															NULL							, NULL									, 
		--															NULL							, NULL									, 
		--															NULL							,
		--															NULL							, NULL									, 
		--															NULL							,
		--															0								, 0										,
		--															NULL							, 
		--															NULL							, NULL									,
		--															NULL							, NULL									, 
		--															NULL							, NULL									,
		--															NULL							, NULL									,
		--															NULL							,
		--															@ReferenceTableName				, @ReferenceTableRecordID				,
		--															''								,
		--															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
		--															@ReceiptCompanyID				, @UserID								,
		--															@LanguageID						, @ErrorMessage					OUTPUT

		--		IF @ReceiptMethodTypeID = 'Cheque'
		--		BEGIN
				
		--			EXECUTE CashReceiptCheques_Receive	@ReceiptBankNameID			, @ReceiptChequeNumber		, @ReceiptChequeID 	OUTPUT	,
		--												@PropertyInvoiceDate		, @ReceiptChequeDate		, 
		--												@ReceiptAccountTypeID		, @ReceiptAccountID			, 
		--												@CashierID					, @ReceiptMethodID			,
		--												@AccountTypeID				, @AccountID				, 
		--												@ID_Journal					, @ID_Journal_Trans			, 
		--												@ReferenceTableName			, @ReferenceTableRecordID	,
		--												@UserID						, @PropertyInvoiceDate		, 
		--												@CompanyID					, @UserID					, @LanguageID

		--		END

		--		-- ### ### Intercompany ### ### START
		--		IF @ReceiptCompanyID <> @CompanyID
		--		BEGIN

		--			SET @LedgerAccountID = NULL
					
		--			SELECT @LedgerAccountID = CompanyACreditAccountID
		--				FROM LedgerInterCompanies
		--			WHERE CompanyAID = @CompanyID
		--			  AND CompanyBID = @ReceiptCompanyID
		
		--			IF @LedgerAccountID IS NULL
		--				SELECT @LedgerAccountID = CompanyBCreditAccountID
		--					FROM LedgerInterCompanies 
		--				WHERE CompanyBID = @CompanyID 
		--				  AND CompanyAID = @ReceiptCompanyID
						  
		--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
		--																@ID_Journal_Trans		OUTPUT	, 0										,
		--																'Ledger'						, @LedgerAccountID						,
		--																@ReceiptAmount					, 0										, 
		--																@MainCurrencyReceiptAmount		, 0										, 
		--																@CurrencyID						, @ExchangeRate							,
		--																NULL							, NULL									,
		--																NULL							, 
		--																@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
		--																NULL							, NULL									, 
		--																NULL							, NULL									, 
		--																NULL							,
		--																NULL							, NULL									, 
		--																NULL							,
		--																0								, 0										,
		--																NULL							, 
		--																NULL							, NULL									,
		--																NULL							, NULL									, 
		--																NULL							, NULL									,
		--																NULL							, NULL									,
		--																NULL							,
		--																@ReferenceTableName				, @ReferenceTableRecordID				,
		--																''								,
		--																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
		--																@CompanyID						, @UserID								,
		--																@LanguageID						, @ErrorMessage					OUTPUT

		--			SET @LedgerAccountID = NULL
						
		--			SELECT @LedgerAccountID = CompanyBDebitAccountID 
		--				FROM LedgerInterCompanies
		--			WHERE CompanyBID = @ReceiptCompanyID 
		--			  AND CompanyAID = @CompanyID
						
		--			IF @LedgerAccountID IS NULL
		--				SELECT @LedgerAccountID = CompanyADebitAccountID 
		--					FROM LedgerInterCompanies 
		--				WHERE CompanyAID = @ReceiptCompanyID
		--				  AND CompanyBID = @CompanyID

		--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
		--																@ID_Journal_Trans		OUTPUT	, 0										,
		--																'Ledger'						, @LedgerAccountID						,
		--																0								, @ReceiptAmount						,
		--																0								, @MainCurrencyReceiptAmount			,
		--																@CurrencyID						, @ExchangeRate							,
		--																NULL							, NULL									,
		--																NULL							, 
		--																@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
		--																NULL							, NULL									, 
		--																NULL							, NULL									, 
		--																NULL							,
		--																NULL							, NULL									, 
		--																NULL							,
		--																0								, 0										,
		--																NULL							, 
		--																NULL							, NULL									,
		--																NULL							, NULL									, 
		--																NULL							, NULL									,
		--																NULL							, NULL									,
		--																NULL							,
		--																@ReferenceTableName				, @ReferenceTableRecordID				,
		--																''								,
		--																@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
		--																@ReceiptCompanyID				, @UserID								,
		--																@LanguageID						, @ErrorMessage					OUTPUT
			
		--		END
		--		-- ### ### Intercompany ### ### END
				
		--	END
			
		--	ELSE IF @TransCount > 0 
		--	BEGIN
				
		--		IF @ReceiptMethodID				IS NOT NULL 
		--			OR @ReceiptMethodTypeID		IS NOT NULL
		--			OR @ReceiptAccountTypeID	IS NOT NULL
		--			OR @ReceiptAccountCode		IS NOT NULL
		--			OR @ReceiptAccountID		IS NOT NULL
		--		BEGIN
					
		--			IF @LanguageID = 1
		--				SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
				
		--		IF ISNULL(@ReceiptAmount , 0) <= 0
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Receipt Amount Is Zero'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		SET @ReferenceTableName		= 'REsPropertyInvoiceReceipts'
			
		--		DECLARE REsPropertyInvoiceReceipts CURSOR FOR  
		--			SELECT ID , ReceiptAmount , MainCurrencyReceiptAmount , CompanyID 
		--				FROM REsPropertyInvoiceReceipts
		--					WHERE PropertyInvoiceID = @PropertyInvoiceID

		--		OPEN REsPropertyInvoiceReceipts

		--		FETCH NEXT FROM REsPropertyInvoiceReceipts INTO @TransID , @ReceiptAmount , @MainCurrencyReceiptAmount , @TransCompanyID
			
		--		WHILE @@FETCH_STATUS = 0   
		--		BEGIN
					
		--			SET @ReferenceTableRecordID	= @TransID
					
		--			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal					, @VoucherID							,
		--															@ID_Journal_Trans		OUTPUT	, 0										,
		--															@AccountTypeID					, @AccountID							, 
		--															0								, @ReceiptAmount						, 
		--															0								, @MainCurrencyReceiptAmount			, 
		--															@CurrencyID						, @ExchangeRate							,
		--															NULL							, NULL									,
		--															NULL							, 
		--															@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
		--															NULL							, NULL									, 
		--															NULL							, NULL									, 
		--															NULL							,
		--															NULL							, NULL									, 
		--															NULL							,
		--															0								, 0										,
		--															NULL							, 
		--															NULL							, NULL									,
		--															NULL							, NULL									, 
		--															NULL							, NULL									,
		--															NULL							, NULL									,
		--															NULL							,
		--															@ReferenceTableName				, @ReferenceTableRecordID				,
		--															NULL							,
		--															@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
		--															@CompanyID						, @UserID								,
		--															@LanguageID						, @ErrorMessage					OUTPUT

		--			IF @AccountTypeID = 'Customer' AND @ID_Journal_Trans_Cust IS NOT NULL
		--			BEGIN

		--				EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
		--																	0								, @ReceiptAmount					,
		--																	0								, @MainCurrencyReceiptAmount		,
		--																	NULL							, @ExchangeRate						,
		--																	@ID_Journal_Trans				, 								
		--																	@ReferenceTableName				, @ReferenceTableRecordID			,
		--																	'CI'							, @PropertyInvoiceID				,
		--																	@ID_Journal_Trans_Cust			,
		--																	0								, NULL								,
		--																	0								, NULL								,
		--																	NULL							,
		--																	0								, @CompanyID						,
		--																	@UserID							, @LanguageID
						
		--			END

		--			-- ### ### Intercompany ### ### START
		--			IF @ReceiptCompanyID <> @TransCompanyID
		--			BEGIN

		--				SET @LedgerAccountID = NULL
					
		--				SELECT @LedgerAccountID = CompanyACreditAccountID
		--					FROM LedgerInterCompanies
		--				WHERE CompanyAID = @TransCompanyID
		--				  AND CompanyBID = @ReceiptCompanyID
		
		--				IF @LedgerAccountID IS NULL
		--					SELECT @LedgerAccountID = CompanyBCreditAccountID
		--						FROM LedgerInterCompanies 
		--					WHERE CompanyBID = @TransCompanyID 
		--					  AND CompanyAID = @ReceiptCompanyID
						  
		--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
		--																	@ID_Journal_Trans		OUTPUT	, 0										,
		--																	'Ledger'						, @LedgerAccountID						,
		--																	@ReceiptAmount					, 0										, 
		--																	@MainCurrencyReceiptAmount		, 0										, 
		--																	@CurrencyID						, @ExchangeRate							,
		--																	NULL							, NULL									,
		--																	NULL							, 
		--																	@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
		--																	NULL							, NULL									, 
		--																	NULL							, NULL									, 
		--																	NULL							,
		--																	NULL							, NULL									, 
		--																	NULL							,
		--																	0								, 0										,
		--																	NULL							, 
		--																	NULL							, NULL									,
		--																	NULL							, NULL									, 
		--																	NULL							, NULL									,
		--																	NULL							, NULL									,
		--																	NULL							,
		--																	@ReferenceTableName				, @ReferenceTableRecordID				,
		--																	''								,
		--																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
		--																	@TransCompanyID					, @UserID								,
		--																	@LanguageID						, @ErrorMessage					OUTPUT

		--				SET @LedgerAccountID = NULL
						
		--				SELECT @LedgerAccountID = CompanyBDebitAccountID 
		--					FROM LedgerInterCompanies
		--				WHERE CompanyBID = @ReceiptCompanyID 
		--				  AND CompanyAID = @TransCompanyID
						
		--				IF @LedgerAccountID IS NULL
		--					SELECT @LedgerAccountID = CompanyADebitAccountID 
		--						FROM LedgerInterCompanies 
		--					WHERE CompanyAID = @ReceiptCompanyID
		--					  AND CompanyBID = @TransCompanyID

		--				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
		--																	@ID_Journal_Trans		OUTPUT	, 0										,
		--																	'Ledger'						, @LedgerAccountID						,
		--																	0								, @ReceiptAmount						,
		--																	0								, @MainCurrencyReceiptAmount			,
		--																	@CurrencyID						, @ExchangeRate							,
		--																	NULL							, NULL									,
		--																	NULL							, 
		--																	@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
		--																	NULL							, NULL									, 
		--																	NULL							, NULL									, 
		--																	NULL							,
		--																	NULL							, NULL									, 
		--																	NULL							,
		--																	0								, 0										,
		--																	NULL							, 
		--																	NULL							, NULL									,
		--																	NULL							, NULL									, 
		--																	NULL							, NULL									,
		--																	NULL							, NULL									,
		--																	NULL							,
		--																	@ReferenceTableName				, @ReferenceTableRecordID				,
		--																	''								,
		--																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
		--																	@ReceiptCompanyID				, @UserID								,
		--																	@LanguageID						, @ErrorMessage					OUTPUT
			
		--			END
		--			-- ### ### Intercompany ### ### END

		--			EXECUTE CustInvoiceReceipts_FinalApprove @MenuID , @TransID ,  @ID_Journal , @VoucherID , @CompanyID , @UserID , @LanguageID
					
		--			FETCH NEXT FROM REsPropertyInvoiceReceipts INTO @TransID , @ReceiptAmount , @MainCurrencyReceiptAmount , @TransCompanyID
			
		--		END

		--		CLOSE REsPropertyInvoiceReceipts   
		--		DEALLOCATE REsPropertyInvoiceReceipts
			
		--	END
			
		--END
		---- ### ### ### Receipts  ### ### ### --End

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID

		UPDATE PCS
			SET ContractScheduleStatusID = @PropertyInvoiceStatusID
		FROM REsPropertyContractSchedule PCS
			INNER JOIN REsPropertyInvoiceTrans PIT ON PCS.ID = PIT.PropertyContractScheduleID
		WHERE PIT.PropertyInvoiceID = @ID

		UPDATE REsPropertyInvoices
			SET PropertyInvoiceStatusID	= @PropertyInvoiceStatusID	,
				LedgerVoucherID			= @VoucherID				,
				EmpTransID				= @EmpTransID_Out			,
				PostedUser				= @UserID					,
				PostedDate				= GETDATE()
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Customer Invoice Status Should Be Requested ' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'حالة فاتورة العميل لابد أن تكون مطلوبة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END

END



-- SQL_STORED_PROCEDURE REsPropertyInvoices_FinalApprove_Backup
-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoices_FinalApprove_Backup] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT	
AS
BEGIN
	
	DECLARE @PropertyInvoiceID					INT					DECLARE @PropertyInvoiceCode				VARCHAR(50)
	DECLARE	@PropertyInvoiceStatusID			VARCHAR(50)			DECLARE @PropertyInvoiceDate				DATE
	DECLARE	@CustInvoiceDueDate					DATE

	DECLARE @AccountTypeID						VARCHAR(50)			DECLARE	@AccountCode						VARCHAR(50)
	DECLARE @AccountID							INT
	DECLARE	@AccountNameAr						VARCHAR(250)		DECLARE	@AccountNameEn						VARCHAR(250)
	DECLARE @AccountPostingProfileID			INT					DECLARE	@PaymentTermID						INT	
		
	DECLARE @DescriptionAr						VARCHAR(250)		DECLARE @DescriptionEn						VARCHAR(250)
	DECLARE @DescriptionAr_Trans				VARCHAR(250)		DECLARE @DescriptionEn_Trans				VARCHAR(250)
		
	DECLARE @CustPostingProfileID				INT					
		
	DECLARE	@NumberOfDays						INT					DECLARE	@AutomaticReceipt					BIT
	DECLARE	@PaymentPercentage					DECIMAL(18,2)

	DECLARE @ReceiptAmount						DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	DECLARE @ReceiptAmount_Validation			DECIMAL(18,6)

	DECLARE @ReceiptMethodID					INT					DECLARE	@ReceiptMethodTypeID				VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT					DECLARE @ReceiptCompanyID					INT
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	DECLARE @CashBookID							INT					DECLARE @CashBookStatusID					VARCHAR(50)
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE				DECLARE	@ReceiptChequeID					INT

	DECLARE @ID_Journal							INT					DECLARE @ID_Journal_Trans					INT
	DECLARE @JournalNameID						INT					DECLARE @VoucherID							VARCHAR(50)
	DECLARE @JournalStatusID					VARCHAR(50)

	DECLARE @ID_Journal_Trans_Cust				INT

	DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate						DATE
	DECLARE @CreatedUser						INT					DECLARE @CreatedDate						DATE
	DECLARE @Note								VARCHAR(500)

	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID						VARCHAR(4)
	DECLARE	@ExchangeRate						DECIMAL(18,6)				
	
	DECLARE @TransID							INT					DECLARE @TransCompanyID						INT
	
	DECLARE @LedgerAccountID					INT
	
	DECLARE @EmpID								INT

	DECLARE	@Qty								INT
	DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)		DECLARE	@DiscountTotal						DECIMAL(18,6)
	DECLARE	@DiscountTypeID						INT					DECLARE	@DiscountAccountTypeID				VARCHAR(50)
	DECLARE	@DiscountAccountID					INT					DECLARE	@DiscountAccountCode				VARCHAR(50)
	DECLARE @NetTotalAfterDiscount				DECIMAL(18,6)		DECLARE	@MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax					DECIMAL(18,6)		DECLARE	@MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	DECLARE	@NetTotalAfterTax_Sum				DECIMAL(18,6)		DECLARE	@MainCurrencyNetTotalAfterTax_Sum	DECIMAL(18,6)
		
	DECLARE @ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID				INT
		
	DECLARE	@TransCount							INT					DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyInvoiceID					= ID								, @PropertyInvoiceCode				= Code							,
			@AccountTypeID						= AccountTypeID						, @AccountCode						= AccountCode					,
			@AccountID							= AccountID							,
			@PropertyInvoiceStatusID			= PropertyInvoiceStatusID			, @PropertyInvoiceDate				= PropertyInvoiceDate			, 
			@DescriptionEn						= DescriptionEn						, @DescriptionAr					= DescriptionAr					, 
			@PaymentTermID						= PaymentTermID						, 
			@ReceiptAmount						= ReceiptAmount						, @MainCurrencyReceiptAmount		= MainCurrencyReceiptAmount		,
			@ReceiptMethodID					= ReceiptMethodID					, @ReceiptMethodTypeID				= ReceiptMethodTypeID			,
			@ReceiptAccountTypeID				= ReceiptAccountTypeID				, @ReceiptAccountCode				= ReceiptAccountCode			,
			@ReceiptAccountID					= ReceiptAccountID					,
			@ReceiptBankNameID					= ReceiptBankNameID					, @ReceiptChequeNumber				= ReceiptChequeNumber			,
			@ReceiptChequeDate					= ReceiptChequeDate					, @CashierID						= CashierID						,
			@CurrencyID							= CurrencyID						, @ExchangeRate						= ExchangeRate					,
			@NetTotalBeforeDiscount				= NetTotalBeforeDiscount			, 
			@DiscountTotal						= DiscountTotal						, @NetTotalAfterDiscount			= NetTotalAfterDiscount			,
			@NetTotalAfterTax					= NetTotalAfterTax					, 
			@MainCurrencyNetTotalAfterDiscount	= MainCurrencyNetTotalAfterDiscount , @MainCurrencyNetTotalAfterTax		= MainCurrencyNetTotalAfterTax	,
			@VoucherID							= LedgerVoucherID
		FROM REsPropertyInvoices
	WHERE ID = @ID

	SET @ReferenceTableName		= 'REsPropertyInvoices'
	SET @ReferenceTableRecordID	= @PropertyInvoiceID

	SET @MainCurrencyID	= DBO.Currency_GetMainCurrency(@CompanyID)

		
	IF @PropertyInvoiceStatusID = 'Requested'
	BEGIN

		-- ### ### ###	Validation ### ### ### -- BEGIN
		BEGIN
			
			--IF @CustPostingProfileID IS NULL
			--BEGIN
				
			--	IF @LanguageID = 1
			--		SET @ErrorMessage = 'Customer Posting Profile IS NULL'
			--	ELSE IF @LanguageID = 2
			--		SET @ErrorMessage = 'ملف ترحيل العميل غير موجود'

			--	RAISERROR(@ErrorMessage , 18 , 1)
			--	RETURN

			--END
			
			-- 2 Customer Invoice Trans No Records
			SELECT @TransCount = COUNT(ID) 
				FROM REsPropertyInvoiceTrans
			WHERE PropertyInvoiceID = @PropertyInvoiceID
			
			IF ISNULL(@TransCount , 0) = 0
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'There is no records in Customer invoice trans'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'لاتوجد حركات لفاتورة العميل'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ReceiptAmount > @NetTotalAfterTax
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Receipt amount should be less than Or Equal Net Total After Tax'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'المبلغ المستلم لابد أن يكون أقل من أو يساوى إجمالي الفاتوره بعد الضريبه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyReceiptAmount > @MainCurrencyNetTotalAfterTax
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Main Currency Receipt amount should be less than Or Equal Main Currency Net Total After Tax'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = ' المبلغ المستلم بالعمله الرئيسيه لابد أن يكون أقل من أو يساوى إجمالي الفاتوره بعد الضريبه بالعمله الرئيسيه '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
		-- ### ### ###	Validation	### ### --End
		
		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN
					
				IF @LanguageID = 1
					SET @ErrorMessage = 'Account Code is not defined'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Account ID is not defined'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage = 'Account Type must be Customer or Vendor'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		END
		ELSE
		BEGIN

			IF @LanguageID = 1
				SET @ErrorMessage = 'Account type is not defined'
			ELSE IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @PropertyInvoiceStatusID = 'Posted'

		IF @ReceiptAmount > 0 AND @ReceiptAmount < @NetTotalAfterTax
		BEGIN
			SET @PropertyInvoiceStatusID = 'Partially Paid'
		END 
		ELSE IF @ReceiptAmount > 0 AND @ReceiptAmount = @NetTotalAfterTax
		BEGIN
			SET @PropertyInvoiceStatusID = 'Fully Paid'
		END

		-- ### ### ### Create Journal ### ### ### START
		SELECT @ID_Journal = ID
			FROM AccountJournals
		WHERE VoucherID = @VoucherID

		SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
		SET @CreatedUser			= @UserID
		SET @CreatedDate			= GETDATE()

		SET @DescriptionEn_Trans	= @DescriptionEn
		SET @DescriptionAr_Trans	= @DescriptionAr

		IF @ID_Journal IS NULL
		BEGIN
			
			SELECT  @JournalNameID = PropertyInvoiceJN
				FROM REsParameter
			WHERE ID = 1

			IF @JournalNameID IS NULL
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Journal Name ID IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'اسم دفتر القيد فارغ'
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @VoucherID			= @PropertyInvoiceCode
			SET @JournalStatusID	= 'Created'
			
			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID			, @PropertyInvoiceDate	, @ID_Journal	OUTPUT	, @VoucherID	OUTPUT		, 
													@DescriptionAr_Trans	, @DescriptionEn_Trans	, @MainCurrencyID		, 
													@ReferenceDocument		, @ReferenceDate		, @ReferenceTableName	, @ReferenceTableRecordID	,
													@CreatedUser			, @CreatedDate			, @CompanyID			, 
													@UserID					, @LanguageID			,
													@Note					, @ErrorMessage OUTPUT
		END
		ELSE
		BEGIN
			
			DELETE Dimensions
				WHERE AccountJournalID = @ID_Journal

			DELETE AccountJournalTransDetails
				WHERE AccountJournalID = @ID_Journal

			DELETE AccountJournalTrans
				WHERE AccountJournalID = @ID_Journal

			UPDATE AccountJournals
				SET VoucherDate		= @PropertyInvoiceDate		,
					DescriptionEn	= @DescriptionEn_Trans	,
					DescriptionAr	= @DescriptionAr_Trans	,
					CreatedDate		= @CreatedDate			,
					CreatedUser		= @CreatedUser
			WHERE ID = @ID_Journal

		END
		-- ### ### ### Create Journal ### ### ### END
		
		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --Start
		IF @NetTotalAfterTax > 0
		BEGIN	
			
			EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW    	@ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@AccountTypeID					, @AccountID							, 
																	@NetTotalAfterTax				, 0										, 
																	@MainCurrencyNetTotalAfterTax	, 0										, 
																	@CurrencyID						, @ExchangeRate							,
																	NULL							, NULL									,
																	NULL							, 
																	@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
																	NULL							, NULL									, 
																	NULL							, NULL									, 
																	NULL							,
																	NULL							, NULL									, 
																	NULL							,
																	0								, 0										,
																	NULL							, 
																	NULL							, NULL									,
																	NULL							, NULL									, 
																	NULL							, NULL									,
																	NULL							, NULL									,
																	NULL							,
																	@ReferenceTableName				, @ReferenceTableRecordID				,
																	NULL							,
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID						, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT

			SET @ID_Journal_Trans_Cust = @ID_Journal_Trans

			IF @AccountTypeID = 'Customer' 
			BEGIN

				EXECUTE AccountJournalTransDetails_CreateAutomatic	1									, @ID_Journal						,				
																	@NetTotalAfterTax					, 0									,
																	@MainCurrencyNetTotalAfterTax		, 0									,
																	NULL								, @ExchangeRate						,
																	@ID_Journal_Trans					, 								
																	@ReferenceTableName					, @ReferenceTableRecordID			,
																	'Journal Trans'						, @ID_Journal_Trans					,
																	NULL								,
																	0									, ''								,
																	0									, NULL								,
																	@CustInvoiceDueDate					,
																	0									, @CompanyID						,
																	@UserID								, @LanguageID

			END

		END
		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --End
		
		---- ### ### ### CREATE JOURNAL TRANS -- Invoice Trans ### ### ### -- Start
		BEGIN
			
			SET @ReferenceTableName = 'REsPropertyInvoiceTrans'

			DECLARE REsPropertyInvoiceTrans CURSOR FOR  
				SELECT	PIT.ID						, PIT.CompanyID			, PIT.LedgerAccountID		, 
						PIT.DescriptionEn			, PIT.DescriptionAr		, 
						PIT.NetTotalBeforeDiscount	, PIT.DiscountTotal		, PIT.NetTotalAfterDiscount	,
						PIT.DiscountTypeID			, CDT.AccountTypeID		, CDT.AccountID				, CDT.AccountCode
					FROM REsPropertyInvoiceTrans PIT
							LEFT JOIN CustDiscountTypes CDT ON PIT.DiscountTypeID = CDT.ID
						WHERE PropertyInvoiceID = @PropertyInvoiceID
				
			OPEN REsPropertyInvoiceTrans   
			
			FETCH NEXT FROM REsPropertyInvoiceTrans INTO	@TransID				, @TransCompanyID			, @LedgerAccountID			, 
															@DescriptionEn			, @DescriptionAr			, 
															@NetTotalBeforeDiscount	, @DiscountTotal			, @NetTotalAfterDiscount	,
															@DiscountTypeID			, @DiscountAccountTypeID	, @DiscountAccountID		, @DiscountAccountCode
			WHILE @@FETCH_STATUS = 0   
			BEGIN   
				
				SET @ReferenceTableRecordID	= @TransID

				SET @EmpID					= NULL

				IF	@LedgerAccountID IS NULL
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Ledger Account must be fill '
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'الحساب المالي يجب تعبئته '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END
				
				IF @NetTotalBeforeDiscount > 0 AND @DiscountTypeID IS NOT NULL AND @DiscountAccountID IS NOT NULL
					SET @NetTotalAfterDiscount = @NetTotalBeforeDiscount
				
				IF @NetTotalAfterDiscount > 0
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW	 	@ID_Journal						, @VoucherID							,
																			@ID_Journal_Trans	OUTPUT		, 0										,
																			'Ledger'						, @LedgerAccountID						,
																			0								, @NetTotalAfterDiscount				,
																			0								, 0										,
																			@CurrencyID						, @ExchangeRate							,
																			NULL							, NULL									,
																			NULL							,
																			@DescriptionEn					, @DescriptionAr						,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							,
																			NULL							, NULL									,
																			NULL							,
																			0								, 0										,
																			NULL							,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							,
																			@ReferenceTableName				, @ReferenceTableRecordID				,
																			@Note							,
																			@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																			@TransCompanyID					, @UserID								,
																			@LanguageID						, @ErrorMessage					OUTPUT

				END

				IF @DiscountTotal > 0 AND @DiscountTypeID IS NOT NULL AND @DiscountAccountID IS NOT NULL
				BEGIN

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW		@ID_Journal						, @VoucherID							,
																			@ID_Journal_Trans	OUTPUT		, 0										,
																			@DiscountAccountTypeID			, @DiscountAccountID					,
																			@DiscountTotal					, 0										,
																			0								, 0										,
																			@CurrencyID						, @ExchangeRate							,
																			NULL							, NULL									,
																			NULL							,
																			@DescriptionEn					, @DescriptionAr						,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							,
																			NULL							, NULL									,
																			NULL							,
																			0								, 0										,
																			NULL							,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							,
																			@ReferenceTableName				, @ReferenceTableRecordID				,
																			@Note							,
																			@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																			@TransCompanyID					, @UserID								,
																			@LanguageID						, @ErrorMessage					OUTPUT

				END

				-- ### ### Intercompany ### ### START
				IF @CompanyID <> @TransCompanyID
				BEGIN
					
					SET @LedgerAccountID = NULL
					
					SELECT @LedgerAccountID = CompanyACreditAccountID
						FROM LedgerInterCompanies
					WHERE CompanyAID = @TransCompanyID
					  AND CompanyBID = @CompanyID
		
					IF @LedgerAccountID IS NULL
						SELECT @LedgerAccountID = CompanyBCreditAccountID
							FROM LedgerInterCompanies 
						WHERE CompanyBID = @TransCompanyID 
						  AND CompanyAID = @CompanyID

					EXECUTE	AccountJournalTrans_CreateAutomatic_NEW	0									, @ID_Journal							, @VoucherID		, 
																	'Ledger'							, @LedgerAccountID						,
																	@NetTotalAfterDiscount				, 0										,
																	@MainCurrencyNetTotalAfterDiscount	, 0										,
																	@CurrencyID							, @ExchangeRate							,
																	NULL								, NULL									, NULL				,
																	@DescriptionAr_Trans				, @DescriptionEn_Trans					, 
																	NULL								, NULL									, NULL				,
																	NULL								, NULL									, NULL				,
																	@ReferenceTableName					, @ReferenceTableRecordID				, ''				, 
																	NULL								, @TransCompanyID						,
																	@UserID								, @LanguageID							, 
																	@ID_Journal_Trans		OUTPUT		, @ErrorMessage					OUTPUT	, 
																	@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT
			
					SET @LedgerAccountID = NULL
						
					SELECT @LedgerAccountID = CompanyBDebitAccountID 
						FROM LedgerInterCompanies
					WHERE CompanyBID = @CompanyID 
					  AND CompanyAID = @TransCompanyID
						
					IF @LedgerAccountID IS NULL
						SELECT @LedgerAccountID = CompanyADebitAccountID 
							FROM LedgerInterCompanies 
						WHERE CompanyAID = @CompanyID
						  AND CompanyBID = @TransCompanyID

					EXECUTE	AccountJournalTrans_CreateAutomatic_NEW	0									, @ID_Journal							, @VoucherID		,
																	'Ledger'							, @LedgerAccountID						,
																	0									, @NetTotalAfterDiscount				,
																	0									, @MainCurrencyNetTotalAfterDiscount	,
																	@CurrencyID							, @ExchangeRate							,
																	NULL								, NULL									, NULL				,
																	@DescriptionAr_Trans				, @DescriptionEn_Trans					, 
																	NULL								, NULL									, NULL				,
																	NULL								, NULL									, NULL				,
																	@ReferenceTableName					, @ReferenceTableRecordID				, ''				, 
																	NULL								, @CompanyID							, 
																	@UserID								, @LanguageID							, 
																	@ID_Journal_Trans		OUTPUT		, @ErrorMessage					OUTPUT	, 
																	@LedgerAccountID_OUT	OUTPUT		, @OffsetLedgerAccountID_OUT	OUTPUT

				END
				-- ### ### Intercompany ### ### END
				
				FETCH NEXT FROM REsPropertyInvoiceTrans INTO	@TransID				, @TransCompanyID			, @LedgerAccountID			, 
																@DescriptionEn			, @DescriptionAr			, 
																@NetTotalBeforeDiscount	, @DiscountTotal			, @NetTotalAfterDiscount	,
																@DiscountTypeID			, @DiscountAccountTypeID	, @DiscountAccountID		, @DiscountAccountCode
			
			END

			CLOSE REsPropertyInvoiceTrans
			DEALLOCATE REsPropertyInvoiceTrans

		END
		-- ### ### ### CREATE JOURNAL TRANS -- Invoice Trans ### ### ### -- End

		-- ### ### ### Receipts  ### ### ### --Start
		BEGIN
			
			IF @CashierID IS NOT NULL
			BEGIN

				SELECT @CashierStatusID = StatusID
					FROM Cashiers
				WHERE ID = @CashierID
			
				IF ISNULL(@CashierStatusID , '-') <> 'Active'
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage = 'Selected Cashier IS Not Active'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير المختار غير مُفعل'
			
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN
				END

			END
				
			EXECUTE CustPaymentTerms_ReceiptMethodValidation	@PaymentTermID					, @ReceiptMethodID						,
																@NetTotalAfterTax					, @ReceiptAmount						,
																@ReceiptAmount_Validation	OUTPUT	,
																@NumberOfDays				OUTPUT	, @PaymentPercentage			OUTPUT	,
																@AutomaticReceipt			OUTPUT	,
																@CompanyID							, @UserID								,
																@LanguageID							, @ErrorMessage					OUTPUT
			IF @ErrorMessage <> 'OK'
			BEGIN

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			SET @ReferenceTableName		= 'REsPropertyInvoices'
			SET @ReferenceTableRecordID	= @PropertyInvoiceID

			SET @DescriptionEn_Trans	= 'Direct receipt from Property invoice : '		+ @PropertyInvoiceCode	+ ', In : '		+ CONVERT( VARCHAR(30) , @PropertyInvoiceDate)
			SET @DescriptionAr_Trans	= 'الاستلام المباشر من فاتورة العقار رقم : '	+ @PropertyInvoiceCode	+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @PropertyInvoiceDate)
			
			SET @TransCount	= 0

			SELECT @TransCount	= COUNT(ID)
				FROM REsPropertyInvoiceReceipts
			WHERE PropertyInvoiceID = @PropertyInvoiceID

			IF ISNULL(@TransCount , 0) = 0 
			AND (@ReceiptMethodID			IS NOT NULL 
				OR @ReceiptMethodTypeID		IS NOT NULL
				OR @ReceiptAccountTypeID	IS NOT NULL
				OR @ReceiptAccountCode		IS NOT NULL
				OR @ReceiptAccountID		IS NOT NULL
				OR @ReceiptAmount			> 0			)
			BEGIN
				
				IF @ReceiptMethodID				IS NULL 
					OR @ReceiptMethodTypeID		IS NULL
					OR @ReceiptAccountTypeID	IS NULL
					OR @ReceiptAccountCode		IS NULL
					OR @ReceiptAccountID		IS NULL
					OR @ReceiptAmount			<= 0
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage	= ' Please enter the Receipt Method information and Receipt Amount'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@ReceiptAmount , 0) <= 0
				BEGIN
			
					IF @LanguageID = 1
						SET @ErrorMessage = 'Receipt Amount Is Zero'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
				BEGIN
			
					IF @LanguageID = 1
						SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			
				-- ### ### Receipt Method Type ### ### START
				IF @ReceiptMethodID IS NULL
				BEGIN
			
					IF @LanguageID = 1
						SET @ErrorMessage =  'Receipt Method is not defined'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =  'طريقة الاستلام غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
		
				ELSE IF @ReceiptMethodTypeID IS NOT NULL 
				BEGIN
				
					IF @ReceiptAccountTypeID IS NULL
					BEGIN

						IF @LanguageID = 1
							SET @ErrorMessage = 'Receipt Account Type is not defined'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					ELSE IF @ReceiptAccountCode IS NULL
					BEGIN

						IF @LanguageID = 1
							SET @ErrorMessage = 'Receipt Account Code is not defined'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END

					ELSE IF @ReceiptAccountID IS NULL
					BEGIN

						IF @LanguageID = 1
							SET @ErrorMessage = 'Receipt Account is not defined'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
				
					SET @ReceiptCompanyID = @CompanyID

					IF @ReceiptMethodTypeID = 'Cheque'
					BEGIN
						
						IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN
						END

						IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Cashier' , 'Bank')
						BEGIN
						
							IF @LanguageID = 1
								SET @ErrorMessage =  ' When Method Type is Cheque the Receipt Account Type must be Ledger, Cashier OR Bank'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage =  'عندما يكون نوع الاستلام شيك يجب ان يكون نوع حساب الاستلام هو حسابات، كاشير او بنك'
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
					
					END
				
					ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
						(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
					BEGIN
					
						IF @LanguageID = 1
							SET @ErrorMessage =  ' Cheque Details must be empty' 										
						ELSE IF @LanguageID = 2
							SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN

					END
				
					ELSE IF @ReceiptMethodTypeID = 'Cash'
					BEGIN
									
						IF @ReceiptAccountTypeID <> 'Cashier'
						BEGIN

							IF @LanguageID = 1
								SET @ErrorMessage =  ' When Method Type is Cash the Receipt Account Type must be Cashier'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
					
						SET @CashierStatusID		= NULL
						SET @CashierMangaedByUser	= NULL
						SET @CashierEmpID			= NULL

						SELECT	@CashierStatusID		= StatusID		,
								@CashierMangaedByUser	= MangaedByUser
							FROM Cashiers
						WHERE ID = @ReceiptAccountID

						IF ISNULL(@CashierStatusID , '-') <> 'Active'
						BEGIN

							IF @LanguageID = 1
								SET @ErrorMessage = 'Cashier must be Active'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						IF @CashierMangaedByUser IS NOT NULL
						BEGIN

							SELECT @CashierEmpID = ID
								FROM HrEmpTable 
							WHERE UserID		= @CashierMangaedByUser
							  AND EmpStatusID	= 'On Duty'

							IF @CashierEmpID IS NULL
							BEGIN
							
								IF @LanguageID = 1
									SET @ErrorMessage = 'Cashier id is not belong to any employee'
								ELSE IF @LanguageID = 2
									SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'
						
								RAISERROR(@ErrorMessage , 18 , 1)
								RETURN

							END

						END
						ELSE
						BEGIN

							IF @LanguageID = 1
								SET @ErrorMessage = 'Cashier managed by user is not defined'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END

					ELSE IF @ReceiptMethodTypeID = 'Custody' 
					BEGIN
					
						IF @ReceiptAccountTypeID <> 'Custody'
						BEGIN
					
							IF @LanguageID = 1
								SET @ErrorMessage =  ' When Method Type is Custody the Receipt Account Type must be Custody'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END
					
						SELECT	@CustodyStatusID	= CustodyStatusID	,
								@EmpID				= EmpID
							FROM CashCustodyTable
						WHERE ID = @ReceiptAccountID

						IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
						BEGIN

							IF @LanguageID = 1
								SET @ErrorMessage = 'Custody must be Paid'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

						EXECUTE CashCustodyTable_ReceiptAutomatic	@ReceiptAccountID			, @EmpID					, 
																	@PropertyInvoiceDate		, @ReceiptAmount			, 
																	@DescriptionEn				, @DescriptionAr			,
																	@CurrencyID					, @MainCurrencyID			, 
																	@ExchangeRate				, NULL						,
																	NULL						, NULL						,
																	NULL						, NULL						, 
																	NULL						, NULL						,
																	NULL						, NULL						,
																	@ReferenceTableName			, @ReferenceTableRecordID	, 
																	@CompanyID					, @LanguageID				, 
																	@ErrorMessage	OUTPUT
				
					END
				
					ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
					BEGIN
				
						IF @ReceiptAccountTypeID <> 'Bank'
						BEGIN
							IF @LanguageID = 1
								SET @ErrorMessage =  ' When Method Type is Bank Transfeer or e-Receipt the Receipt Account Type must be Bank'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي ااو دفع الكتروني يجب ان يكون نوع حساب الاستلام هو بنك'
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN
						END

						SELECT @ReceiptCompanyID = BankCompanyID
							FROM BankTable
						WHERE ID = @ReceiptAccountID

					END
				
					ELSE IF @ReceiptMethodTypeID = 'Card'
					BEGIN
					
						IF @ReceiptAccountTypeID <> 'Ledger'
						BEGIN

							IF @LanguageID = 1
								SET @ErrorMessage =  ' When Method Type is Card the Receipt Account Type must be Ledger'
							ELSE IF @LanguageID = 2
								SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
							RAISERROR(@ErrorMessage , 18 , 1)
							RETURN

						END

					END
				
					ELSE
					BEGIN
					
						IF @LanguageID = 1
							SET @ErrorMessage = 'Receipt method is not defined'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

						RAISERROR(@ErrorMessage , 18 , 1)
						RETURN
				
					END
			
				END
			
				ELSE
				BEGIN

					IF @LanguageID = 1
						SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				-- ### ### Receipt Method Type ### ### END

				-- ### ### Receipt Account Type ### ### START
				IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' )
				BEGIN
				
					IF @LanguageID = 1
						SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				-- ### ### Receipt Account Type ### ### END
				
				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@AccountTypeID					, @AccountID							, 
																	0								, @ReceiptAmount						, 
																	0								, @MainCurrencyReceiptAmount			, 
																	@CurrencyID						, @ExchangeRate							,
																	NULL							, NULL									,
																	NULL							, 
																	@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
																	NULL							, NULL									, 
																	NULL							, NULL									, 
																	NULL							,
																	NULL							, NULL									, 
																	NULL							,
																	0								, 0										,
																	NULL							, 
																	NULL							, NULL									,
																	NULL							, NULL									, 
																	NULL							, NULL									,
																	NULL							, NULL									,
																	NULL							,
																	@ReferenceTableName				, @ReferenceTableRecordID				,
																	NULL							,
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID						, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT
				IF @AccountTypeID = 'Customer'
				BEGIN

					EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
																		0								, @ReceiptAmount					,
																		0								, @MainCurrencyReceiptAmount		,
																		NULL							, @ExchangeRate						,
																		@ID_Journal_Trans				, 								
																		@ReferenceTableName				, @ReferenceTableRecordID			,
																		'Journal Trans'					, @ID_Journal_Trans					,
																		@ID_Journal_Trans_Cust			,
																		0								, ''								,
																		0								, NULL								,
																		NULL							,
																		0								, @CompanyID						,
																		@UserID							, @LanguageID
				END

				EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@ReceiptAccountTypeID			, @ReceiptAccountID						,
																	@ReceiptAmount					, 0										,  
																	@MainCurrencyReceiptAmount		, 0										,
																	@CurrencyID						, @ExchangeRate							,
																	NULL							, NULL									,
																	NULL							, 
																	@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
																	NULL							, NULL									, 
																	NULL							, NULL									, 
																	NULL							,
																	NULL							, NULL									, 
																	NULL							,
																	0								, 0										,
																	NULL							, 
																	NULL							, NULL									,
																	NULL							, NULL									, 
																	NULL							, NULL									,
																	NULL							, NULL									,
																	NULL							,
																	@ReferenceTableName				, @ReferenceTableRecordID				,
																	''								,
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@ReceiptCompanyID				, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT

				IF @ReceiptMethodTypeID = 'Cheque'
				BEGIN
				
					EXECUTE CashReceiptCheques_Receive	@ReceiptBankNameID			, @ReceiptChequeNumber		, @ReceiptChequeID 	OUTPUT	,
														@PropertyInvoiceDate		, @ReceiptChequeDate		, 
														@ReceiptAccountTypeID		, @ReceiptAccountID			, 
														@CashierID					, @ReceiptMethodID			,
														@AccountTypeID				, @AccountID				, 
														@ID_Journal					, @ID_Journal_Trans			, 
														@ReferenceTableName			, @ReferenceTableRecordID	,
														@UserID						, @PropertyInvoiceDate		, 
														@CompanyID					, @UserID					, @LanguageID

				END

				-- ### ### Intercompany ### ### START
				IF @ReceiptCompanyID <> @CompanyID
				BEGIN

					SET @LedgerAccountID = NULL
					
					SELECT @LedgerAccountID = CompanyACreditAccountID
						FROM LedgerInterCompanies
					WHERE CompanyAID = @CompanyID
					  AND CompanyBID = @ReceiptCompanyID
		
					IF @LedgerAccountID IS NULL
						SELECT @LedgerAccountID = CompanyBCreditAccountID
							FROM LedgerInterCompanies 
						WHERE CompanyBID = @CompanyID 
						  AND CompanyAID = @ReceiptCompanyID
						  
					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Ledger'						, @LedgerAccountID						,
																		@ReceiptAmount					, 0										, 
																		@MainCurrencyReceiptAmount		, 0										, 
																		@CurrencyID						, @ExchangeRate							,
																		NULL							, NULL									,
																		NULL							, 
																		@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
																		NULL							, NULL									, 
																		NULL							, NULL									, 
																		NULL							,
																		NULL							, NULL									, 
																		NULL							,
																		0								, 0										,
																		NULL							, 
																		NULL							, NULL									,
																		NULL							, NULL									, 
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		@ReferenceTableName				, @ReferenceTableRecordID				,
																		''								,
																		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																		@CompanyID						, @UserID								,
																		@LanguageID						, @ErrorMessage					OUTPUT

					SET @LedgerAccountID = NULL
						
					SELECT @LedgerAccountID = CompanyBDebitAccountID 
						FROM LedgerInterCompanies
					WHERE CompanyBID = @ReceiptCompanyID 
					  AND CompanyAID = @CompanyID
						
					IF @LedgerAccountID IS NULL
						SELECT @LedgerAccountID = CompanyADebitAccountID 
							FROM LedgerInterCompanies 
						WHERE CompanyAID = @ReceiptCompanyID
						  AND CompanyBID = @CompanyID

					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																		@ID_Journal_Trans		OUTPUT	, 0										,
																		'Ledger'						, @LedgerAccountID						,
																		0								, @ReceiptAmount						,
																		0								, @MainCurrencyReceiptAmount			,
																		@CurrencyID						, @ExchangeRate							,
																		NULL							, NULL									,
																		NULL							, 
																		@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
																		NULL							, NULL									, 
																		NULL							, NULL									, 
																		NULL							,
																		NULL							, NULL									, 
																		NULL							,
																		0								, 0										,
																		NULL							, 
																		NULL							, NULL									,
																		NULL							, NULL									, 
																		NULL							, NULL									,
																		NULL							, NULL									,
																		NULL							,
																		@ReferenceTableName				, @ReferenceTableRecordID				,
																		''								,
																		@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																		@ReceiptCompanyID				, @UserID								,
																		@LanguageID						, @ErrorMessage					OUTPUT
			
				END
				-- ### ### Intercompany ### ### END
				
			END
			
			ELSE IF @TransCount > 0 
			BEGIN
				
				IF @ReceiptMethodID				IS NOT NULL 
					OR @ReceiptMethodTypeID		IS NOT NULL
					OR @ReceiptAccountTypeID	IS NOT NULL
					OR @ReceiptAccountCode		IS NOT NULL
					OR @ReceiptAccountID		IS NOT NULL
				BEGIN
					
					IF @LanguageID = 1
						SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
					ELSE IF @LanguageID = 2
						SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
				
				IF ISNULL(@ReceiptAmount , 0) <= 0
				BEGIN
			
					IF @LanguageID = 1
						SET @ErrorMessage = 'Receipt Amount Is Zero'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
				BEGIN
			
					IF @LanguageID = 1
						SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
					ELSE IF @LanguageID = 2
						SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				SET @ReferenceTableName		= 'REsPropertyInvoiceReceipts'
			
				DECLARE REsPropertyInvoiceReceipts CURSOR FOR  
					SELECT ID , ReceiptAmount , MainCurrencyReceiptAmount , CompanyID 
						FROM REsPropertyInvoiceReceipts
							WHERE PropertyInvoiceID = @PropertyInvoiceID

				OPEN REsPropertyInvoiceReceipts

				FETCH NEXT FROM REsPropertyInvoiceReceipts INTO @TransID , @ReceiptAmount , @MainCurrencyReceiptAmount , @TransCompanyID
			
				WHILE @@FETCH_STATUS = 0   
				BEGIN
					
					SET @ReferenceTableRecordID	= @TransID
					
					EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal					, @VoucherID							,
																	@ID_Journal_Trans		OUTPUT	, 0										,
																	@AccountTypeID					, @AccountID							, 
																	0								, @ReceiptAmount						, 
																	0								, @MainCurrencyReceiptAmount			, 
																	@CurrencyID						, @ExchangeRate							,
																	NULL							, NULL									,
																	NULL							, 
																	@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
																	NULL							, NULL									, 
																	NULL							, NULL									, 
																	NULL							,
																	NULL							, NULL									, 
																	NULL							,
																	0								, 0										,
																	NULL							, 
																	NULL							, NULL									,
																	NULL							, NULL									, 
																	NULL							, NULL									,
																	NULL							, NULL									,
																	NULL							,
																	@ReferenceTableName				, @ReferenceTableRecordID				,
																	NULL							,
																	@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																	@CompanyID						, @UserID								,
																	@LanguageID						, @ErrorMessage					OUTPUT

					IF @AccountTypeID = 'Customer'
					BEGIN

						EXECUTE AccountJournalTransDetails_CreateAutomatic	0								, @ID_Journal						,
																			0								, @ReceiptAmount					,
																			0								, @MainCurrencyReceiptAmount		,
																			NULL							, @ExchangeRate						,
																			@ID_Journal_Trans				, 								
																			@ReferenceTableName				, @ReferenceTableRecordID			,
																			'CI'							, @PropertyInvoiceID				,
																			@ID_Journal_Trans_Cust			,
																			0								, NULL								,
																			0								, NULL								,
																			NULL							,
																			0								, @CompanyID						,
																			@UserID							, @LanguageID
						
					END

					-- ### ### Intercompany ### ### START
					IF @ReceiptCompanyID <> @TransCompanyID
					BEGIN

						SET @LedgerAccountID = NULL
					
						SELECT @LedgerAccountID = CompanyACreditAccountID
							FROM LedgerInterCompanies
						WHERE CompanyAID = @TransCompanyID
						  AND CompanyBID = @ReceiptCompanyID
		
						IF @LedgerAccountID IS NULL
							SELECT @LedgerAccountID = CompanyBCreditAccountID
								FROM LedgerInterCompanies 
							WHERE CompanyBID = @TransCompanyID 
							  AND CompanyAID = @ReceiptCompanyID
						  
						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																			@ID_Journal_Trans		OUTPUT	, 0										,
																			'Ledger'						, @LedgerAccountID						,
																			@ReceiptAmount					, 0										, 
																			@MainCurrencyReceiptAmount		, 0										, 
																			@CurrencyID						, @ExchangeRate							,
																			NULL							, NULL									,
																			NULL							, 
																			@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
																			NULL							, NULL									, 
																			NULL							, NULL									, 
																			NULL							,
																			NULL							, NULL									, 
																			NULL							,
																			0								, 0										,
																			NULL							, 
																			NULL							, NULL									,
																			NULL							, NULL									, 
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							,
																			@ReferenceTableName				, @ReferenceTableRecordID				,
																			''								,
																			@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																			@TransCompanyID					, @UserID								,
																			@LanguageID						, @ErrorMessage					OUTPUT

						SET @LedgerAccountID = NULL
						
						SELECT @LedgerAccountID = CompanyBDebitAccountID 
							FROM LedgerInterCompanies
						WHERE CompanyBID = @ReceiptCompanyID 
						  AND CompanyAID = @TransCompanyID
						
						IF @LedgerAccountID IS NULL
							SELECT @LedgerAccountID = CompanyADebitAccountID 
								FROM LedgerInterCompanies 
							WHERE CompanyAID = @ReceiptCompanyID
							  AND CompanyBID = @TransCompanyID

						EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
																			@ID_Journal_Trans		OUTPUT	, 0										,
																			'Ledger'						, @LedgerAccountID						,
																			0								, @ReceiptAmount						,
																			0								, @MainCurrencyReceiptAmount			,
																			@CurrencyID						, @ExchangeRate							,
																			NULL							, NULL									,
																			NULL							, 
																			@DescriptionEn_Trans			, @DescriptionAr_Trans					, 
																			NULL							, NULL									, 
																			NULL							, NULL									, 
																			NULL							,
																			NULL							, NULL									, 
																			NULL							,
																			0								, 0										,
																			NULL							, 
																			NULL							, NULL									,
																			NULL							, NULL									, 
																			NULL							, NULL									,
																			NULL							, NULL									,
																			NULL							,
																			@ReferenceTableName				, @ReferenceTableRecordID				,
																			''								,
																			@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
																			@ReceiptCompanyID				, @UserID								,
																			@LanguageID						, @ErrorMessage					OUTPUT
			
					END
					-- ### ### Intercompany ### ### END

					EXECUTE CustInvoiceReceipts_FinalApprove @MenuID , @TransID ,  @ID_Journal , @VoucherID , @CompanyID , @UserID , @LanguageID
					
					FETCH NEXT FROM REsPropertyInvoiceReceipts INTO @TransID , @ReceiptAmount , @MainCurrencyReceiptAmount , @TransCompanyID
			
				END

				CLOSE REsPropertyInvoiceReceipts   
				DEALLOCATE REsPropertyInvoiceReceipts
			
			END
			
		END
		-- ### ### ### Receipts  ### ### ### --End

		-- يجب تفعيلها بعد كتاة كود الضريبة الخاص في فاتورة العقار

		--EXECUTE LedgerTaxTransactions_PostAutomatic_NEW	'CI'		, @ID			,  @ID_Journal	, @VoucherID	, 'Posted'	, 
		--													@CompanyID	, @UserID		, @MenuID		, @LanguageID 

		EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
											@CompanyID	, @UserID		, @LanguageID
			
		UPDATE PCS
			SET ContractScheduleStatusID = @PropertyInvoiceStatusID
		FROM REsPropertyContractSchedule PCS
			INNER JOIN REsPropertyInvoiceTrans PIT ON PCS.ID = PIT.PropertyContractScheduleID
		WHERE PIT.PropertyInvoiceID = @ID

		UPDATE REsPropertyInvoices
			SET PropertyInvoiceStatusID	= @PropertyInvoiceStatusID	,
				LedgerVoucherID			= @VoucherID				,
				PostedUser				= @UserID					,
				PostedDate				= GETDATE()
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		
		IF @LanguageID = 1
			SET @ErrorMessage = ' Customer Invoice Status Should Be Requested ' 
		ELSE IF @LanguageID = 2
			SET @ErrorMessage = 'حالة فاتورة العميل لابد أن تكون مطلوبة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN
	END
END



-- SQL_STORED_PROCEDURE REsPropertyInvoices_FinalApprove-Old



-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoices_FinalApprove-Old] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @PropertyInvoiceID					INT					DECLARE @PropertyInvoiceCode			VARCHAR(50)
	DECLARE @PropertyInvoiceStatusID			VARCHAR(50)			DECLARE @PropertyInvoiceDate			DATE
	DECLARE	@PropertyContractID					INT
	DECLARE @DescriptionAr						VARCHAR(250)		DECLARE @DescriptionEn					VARCHAR(250)
	
	DECLARE @DescriptionAr_Trans				VARCHAR(250)		DECLARE @DescriptionEn_Trans			VARCHAR(250)
	DECLARE @PropertyID_Trans					INT
	DECLARE @PropertyInvoiceTypeID				INT					DECLARE @PropertyID						INT				
	DECLARE @PropertyQuotationID				INT
	DECLARE @PropertyClaimTransID				INT

	DECLARE	@ReceiptMethodID					INT					DECLARE @ReceiptMethodTypeID			VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID				VARCHAR(50)			DECLARE @ReceiptAccountID				INT
	DECLARE @ReceiptCompanyID					INT

	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber			INT
	DECLARE	@ReceiptChequeID					VARCHAR(50)			DECLARE	@ReceiptChequeDate				DATE

	DECLARE @CustID								INT					
	DECLARE	@CustNameAr							VARCHAR(250)		DECLARE	@CustNameEn						VARCHAR(250)
	DECLARE @CustPostingProfileID				INT					
	DECLARE	@CurrencyID							VARCHAR(4)			DECLARE	@MainCurrencyID					VARCHAR(4)		
	DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE @Amount								DECIMAL(18,6)		DECLARE @ReceiptAmount					DECIMAL(18,6)
	DECLARE @Amount_Trans						DECIMAL(18,6)		DECLARE	@MainCurrencyReceiptAmount		DECIMAL(18,6)

	DECLARE @PropertyContractScheduleID			INT
	DECLARE	@ScheduleAmount						DECIMAL(18,6)		DECLARE	@ScheduleDate					DATE			
	DECLARE	@ScheduleSettled					DECIMAL(18,6)		DECLARE	@ScheduleRemaining				DECIMAL(18,6)
	DECLARE	@ReceiptAmount_T					DECIMAL(18,6)	

	DECLARE @CashBookID							INT					DECLARE @CashBookStatusID				VARCHAR(50)
	DECLARE @CashierID							INT					DECLARE @CashierStatusID				VARCHAR(50)
	DECLARE	@EmpID								INT

	DECLARE @JournalNameID						INT					DECLARE @VoucherID						VARCHAR(50)			
	DECLARE @JournalStatusID					VARCHAR(50)			DECLARE @VoucherDate					DATE
	DECLARE @ReferenceTableName					VARCHAR(100)		DECLARE @ReferenceTableRecordID			INT
	DECLARE @ReferenceDocument					VARCHAR(50)			DECLARE @ReferenceDate					DATE
	DECLARE @CreatedUser						INT					DECLARE @CreatedDate					DATE			
	DECLARE @Note								VARCHAR(500)		DECLARE @ID_Journal						INT
	DECLARE	@DimensionTransID_IN				INT

	DECLARE @ID_Journal_Trans					INT
	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT		INT
	
	DECLARE	@TransCount							INT					DECLARE	@ErrorMessage					VARCHAR(250)
	
	SELECT	@PropertyInvoiceID			= ID						, @PropertyInvoiceCode		= Code						, 
			@PropertyInvoiceDate		= PropertyInvoiceDate		, @PropertyInvoiceStatusID	= PropertyInvoiceStatusID	,
			@PropertyContractID			= PropertyContractID		, @PropertyClaimTransID		= PropertyClaimTransID		,
			@DescriptionAr				= DescriptionAr				, @DescriptionEn			= DescriptionEn				,  
			@CustID						= CustID					, @CustPostingProfileID		= CustPostingProfileID		,	
			@ReceiptAmount				= ReceiptAmount				, @MainCurrencyReceiptAmount= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID		= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountID			= ReceiptAccountID			,
			@ReceiptBankNameID			= ReceiptBankNameID			, 
			@ReceiptChequeNumber		= ReceiptChequeNumber		, @ReceiptChequeDate		= ReceiptChequeDate			, 
			@CurrencyID					= CurrencyID				, @ExchangeRate				= ExchangeRate				,
			@CashBookID					= CashBookID				, @CashierID				= CashierID	
		FROM REsPropertyInvoices
	WHERE ID = @ID

	SELECT	@CustNameAr = DescriptionAr	, 
			@CustNameEn = DescriptionEn 
		FROM CustTable
	WHERE ID = @CustID


	IF @PropertyInvoiceStatusID = 'Created'
	BEGIN
		
		IF ISNULL(@ReceiptAmount , 0) <= 0
		BEGIN
			IF @LanguageID = 1
				SET @ErrorMessage =  ' Payment Amount Must Be More Than Zero' 										
			ELSE IF @LanguageID = 2
				SET @ErrorMessage =  ' مبلغ الدفعة يجب ان يكون اكبر من صفر ' 

			RAISERROR (@ErrorMessage , 18 , 1)
			RETURN
			
		END
		

		BEGIN
		 
			SELECT  @JournalNameID = PropertyInvoiceJN
				FROM REsParameter
			WHERE ID = 1
			
			IF( @JournalNameID IS NULL )
			BEGIN
				IF @LanguageID=1
					SET @ErrorMessage = 'Journal Name ID IS NULL'
				ELSE IF @LanguageID=2
					SET @ErrorMessage = 'اسم دفتر القيد فارغ'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			IF( @CustPostingProfileID IS NULL )
			BEGIN
				
				IF @LanguageID = 1
					SET @ErrorMessage = 'Customer Posting Profile IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'ملف ترحيل العميل غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		END

		-- ### ### ### CREATE JOURNAL	### ### ### -- BEGIN
		BEGIN
			SET @MainCurrencyID		= DBO.Currency_MainCurrency()
			SET	@Note				= '-'							SET @JournalStatusID	= 'Created'
			SET @CreatedUser		= @UserID						SET @CreatedDate		= GETDATE()
			SET @VoucherDate		= @PropertyInvoiceDate

			SET @DescriptionAr_Trans = 'قيد استلام من العملاء للعميل ' + @CustNameAr +
									' بتاريخ ' + CONVERT( VARCHAR(30) , @PropertyInvoiceDate) 
										+ ' - ' + ISNULL(@DescriptionAr , ' ')

			SET @DescriptionEn_Trans = 'Automatic Customer Receipt For Customer ' + @CustNameEn +
									' In ' + CONVERT( VARCHAR(30) , @PropertyInvoiceDate) 
										+ ' - ' + ISNULL(@DescriptionEn , ' ')

			SET @ReferenceTableName		= 'REsPropertyInvoices'
			SET @ReferenceTableRecordID	= @PropertyInvoiceID

			EXECUTE AccountJournal_CreateAutomatic	@JournalNameID		, @PropertyInvoiceDate		,
													@ID_Journal OUTPUT	, @VoucherID OUTPUT			, 
													@DescriptionEn_Trans, @DescriptionAr_Trans		, 
													@MainCurrencyID		, @ReferenceDocument		, @ReferenceDate	, 
													@ReferenceTableName	, @ReferenceTableRecordID	,
													@CreatedUser		, @CreatedDate				, 
													@CompanyID			, @UserID					, @LanguageID		, 
													@Note				, @ErrorMessage OUTPUT
		END
		-- ### ### ### CREATE JOURNAL ### ### ### --End

		-- ### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --Start
		BEGIN
			
			IF ISNULL(@ReceiptAmount , 0) = 0
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage =  ' Receipt Amount Must Be More Than Zero'										
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  ' المبلغ الاستلام يجب ان يكون اكبر من صفر '

				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal				, @VoucherID			, 
														'Customer'				, @CustID					, 
														0						, @ReceiptAmount			,
														0						, 0							, 
														@CurrencyID				, @ExchangeRate				, 
														@CustPostingProfileID	, NULL						, 'Receipt'				,
														@DescriptionAr_Trans	, @DescriptionEn_Trans		, 
														NULL					, NULL						, NULL					,
														@ReferenceTableName		, @ReferenceTableRecordID	,
														''						, @DimensionTransID_IN		,
														@CompanyID				, @UserID					, @LanguageID			, 
														@ID_Journal_Trans			OUTPUT	, @ErrorMessage					OUTPUT	, 
														@LedgerAccountID_OUT		OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT
			
			IF ISNULL(@LedgerAccountID_OUT , 0 ) = 0
			BEGIN
				RAISERROR(@ErrorMessage ,18,1)
				RETURN
			END
			
			-- ### ### Cash Book Validation ### ### START			
			IF @CashierID IS NULL
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Cashier ID IS NULL'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الكاشير غير موجود'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END
		
			SELECT @CashierStatusID = StatusID
				FROM Cashiers
			WHERE ID = @CashierID
			
			IF @CashierStatusID <> 'Active'
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Selected Cashier IS Not Active'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'الكاشير المختار غير مُفعل'
			
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END	
			-- ### ### Cash Book Validation ### ### END

			IF @ReceiptMethodID IS NULL
			BEGIN					
				IF @LanguageID = 1
					SET @ErrorMessage =  ' Receipt Method is empty'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'طريقة الاستلام المبلغ فارغ '

				RAISERROR (@ErrorMessage,18, 2)
				RETURN
			END
		
			IF @ReceiptMethodTypeID IS NULL
			BEGIN					
				IF @LanguageID = 1
					SET @ErrorMessage =  ' Receipt method type is empty'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'نوع طريقة الاستلام المبلغ فارغ '

				RAISERROR (@ErrorMessage,18, 2)
				RETURN
			END

			IF @ReceiptAccountID IS NULL
			BEGIN					
			
				IF @LanguageID = 1
					SET @ErrorMessage =  ' Receipt Method Account ID Is Null'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  ' حساب طريقة استلام المبلغ فارغ '

				RAISERROR (@ErrorMessage,18, 2)
				RETURN
			END

			SET @ReceiptCompanyID = @CompanyID

			-- ### ### Receipt Method Type ### ### START
			IF @ReceiptMethodTypeID IS NOT NULL 
			BEGIN

				IF @ReceiptMethodTypeID = 'Cheque'
				BEGIN					
					IF ISNULL(@ReceiptChequeNumber,0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
						RAISERROR (@ErrorMessage , 18 , 1)
						RETURN
					END	
				END
				ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
						(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
				BEGIN
					IF @LanguageID = 1
						SET @ErrorMessage =  ' Cheque Details must be empty' 										
					ELSE IF @LanguageID = 2
						SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
					RAISERROR (@ErrorMessage,18, 2)
					RETURN
				END	
				ELSE  IF @ReceiptMethodTypeID = 'Cash'
				BEGIN
				
					IF @ReceiptAccountTypeID <> 'Cashier'
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage =  ' Whwn Method Type is Cash the Receipt Account Type must be Cashier'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
						RAISERROR (@ErrorMessage , 18 , 1)
						RETURN
					END

					SELECT	@EmpID				= MangaedByUser	,
							@CashierStatusID	= StatusID
						FROM Cashiers
					WHERE ID = @ReceiptAccountID

					IF @CashierStatusID <> 'Active'
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage = 'Cashier must be Active'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

						RAISERROR( @ErrorMessage , 18 , 1 )
						RETURN
					END

				END
				ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
				BEGIN
				
					IF @ReceiptAccountTypeID <> 'Bank'
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage =  ' Whwn Method Type is Bank Transfeer or e-Receipt the Receipt Account Type must be Bank'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي ااو دفع الكتروني يجب ان يكون نوع حساب الاستلام هو بنك'
					
						RAISERROR (@ErrorMessage , 18 , 1)
						RETURN
					END

					SELECT @ReceiptCompanyID = BankCompanyID
						FROM BankTable
					WHERE ID = @ReceiptAccountID

				END
				ELSE IF @ReceiptMethodTypeID = 'Card'
				BEGIN
					IF @ReceiptAccountTypeID <> 'Ledger'
					BEGIN
						IF @LanguageID = 1
							SET @ErrorMessage =  ' Whwn Method Type is Card the Receipt Account Type must be Ledger'
						ELSE IF @LanguageID = 2
							SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
						RAISERROR (@ErrorMessage , 18 , 1)
						RETURN
					END
				END
			END	
			ELSE IF @ReceiptMethodTypeID IS NULL OR @ReceiptMethodTypeID NOT IN('Cheque', 'Cash', 'Bank Transfeer', 'Card')
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage =  'Method Type related with Receipt method is not defined'										
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام' 	
																		
				RAISERROR (@ErrorMessage,18, 2)
				RETURN
			END

			IF @ReceiptAccountTypeID IN ('Employee' , 'FA' ,  'Vendor' , 'Customer', 'Custody') 
			BEGIN
				IF @LanguageID = 1
					SET @ErrorMessage = 'Is not supported when account type is FA, Employee, Custody, Vendor or Customer'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage = 'ليس مدعم نوع الحساب عندما يكون اصول ثابته، موظف، عهده، عميل او مورد '

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN
			END
			-- ### ### Receipt Method Type ### ### END

			EXECUTE AccountJournalTrans_CreateAutomatic	0						, @ID_Journal					, @VoucherID		, 
														@ReceiptAccountTypeID	, @ReceiptAccountID				,
														@ReceiptAmount			, 0								,
														0						, 0								,
														@CurrencyID				, @ExchangeRate					, 
														NULL					, NULL							, NULL				,
														@DescriptionAr_Trans	, @DescriptionEn_Trans			, 
														NULL					, NULL							, NULL				,
														@ReferenceTableName		, @ReferenceTableRecordID		,
														''						, @DimensionTransID_IN			,
														@ReceiptCompanyID		, @UserID						, @LanguageID		, 
														@ID_Journal_Trans			OUTPUT	, @ErrorMessage					OUTPUT	, 
														@LedgerAccountID_OUT		OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT

			IF ISNULL(@LedgerAccountID_OUT , 0 ) = 0
			BEGIN
				RAISERROR(@ErrorMessage ,18,1)
				RETURN
			END

			IF @ReceiptMethodTypeID = 'Cheque'
			BEGIN
		
				EXECUTE CashReceiptCheques_Receive	@ReceiptBankNameID		, @ReceiptChequeNumber		, @ReceiptChequeID 	OUTPUT	,							
													@VoucherDate			, @ReceiptChequeDate		, 
													@ReceiptAccountTypeID	, @ReceiptAccountID			, @CashierID				, 
													'Customer'				, @CustID					, 
													@ID_Journal				, @ID_Journal_Trans			, 
													@ReferenceTableName		, @ReferenceTableRecordID	,
													@UserID					, @VoucherDate				, 
													@CompanyID				, @UserID					, @LanguageID

			END

		END
		--### ### ### CREATE JOURNAL TRANS -- Customer ### ### ### --END
		
		-- ### ### ### POST ### ### ###
		BEGIN	
			
			EXECUTE AccountJournal_GeneralPost	@MenuID		, @ID_Journal	, @VoucherID OUTPUT , 
												@CompanyID	, @UserID		, @LanguageID
													
			UPDATE REsPropertyInvoices
				SET PropertyInvoiceStatusID			= 'Posted'							,
					LedgerVoucherID					= @VoucherID						,
					PostedUser						= @UserID							,
					PostedDate						= GETDATE()
			WHERE ID = @ID

		END

		-- ### ### ### POST ### ### ###
			
	END
	ELSE
	BEGIN
		IF @LanguageID = 1			
			SET @ErrorMessage = ' Status Must Be Created'
		ELSE IF @LanguageID=2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة '

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN
	END	
	
END




-- SQL_STORED_PROCEDURE REsPropertyInvoices_FirstApprove


-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoices_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyInvoiceSeqID			INT						DECLARE @PropertyInvoiceStatusID			VARCHAR(50)
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyInvoiceDate				DATE
	DECLARE @CustID							INT						DECLARE	@PropertyContractID					INT	

	DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT  @Code						= Code						,
			@PropertyInvoiceStatusID	= PropertyInvoiceStatusID	,
			@PropertyInvoiceDate		= PropertyInvoiceDate		,
			@PropertyContractID			= PropertyContractID
		FROM REsPropertyInvoices
	WHERE ID = @ID

	IF @PropertyInvoiceStatusID IN ('Created' , 'Prepared')
	BEGIN
					
		UPDATE REsPropertyInvoices 
			SET PropertyInvoiceStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created or Prepared '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة او جاهزة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsPropertyInvoices_Reject



-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoices_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyInvoiceSeqID		INT					DECLARE @PropertyInvoiceStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)			DECLARE @PropertyInvoiceDate			DATE

	DECLARE @PropertyClaimID			INT					DECLARE @PropertyClaimTransID			INT	
		
	DECLARE	@ErrorMessage				VARCHAR(250)			

	SELECT  @Code								= Code						,
			@PropertyInvoiceStatusID			= PropertyInvoiceStatusID	,
			@PropertyInvoiceDate				= PropertyInvoiceDate		,
			@PropertyClaimID					= PropertyClaimID			,
			@PropertyClaimTransID				= PropertyClaimTransID
		FROM REsPropertyInvoices
	WHERE ID = @ID

	IF @PropertyInvoiceStatusID IN ('Created','Prepared')
	BEGIN
		
		UPDATE PCS
			SET ContractScheduleStatusID = 'Active'
		FROM REsPropertyContractSchedule PCS
			INNER JOIN REsPropertyInvoiceTrans PIT ON PCS.ID = PIT.PropertyContractScheduleID
		WHERE PIT.PropertyInvoiceID = @ID

		UPDATE REsPropertyInvoices 
			SET PropertyInvoiceStatusID = 'Rejected'	,
				PostedDate				= GETDATE()		,
				PostedUser				= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created or Prepared'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأةاو جاهزة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyInvoices_Validate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-6-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoices_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@PropertyInvoiceID					INT					DECLARE	@PropertyInvoiceStatusID			VARCHAR(50)

	DECLARE	@CustID								INT					DECLARE	@PaymentTermID						INT
	
	DECLARE	@NumberOfDays						INT					DECLARE	@AutomaticReceipt					BIT
	DECLARE	@ReceiptPercentage					DECIMAL(18,2)

	DECLARE	@ReceiptMethodID					INT					DECLARE @ReceiptMethodTypeID				VARCHAR(50)
	DECLARE @ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT
	
	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE @ReceiptAmount						DECIMAL(18 , 6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18 , 6)
	DECLARE @ReceiptAmount_Validation			DECIMAL(18 , 6)
	
	DECLARE @NetTotalAfterTax					DECIMAL(18,6)		DECLARE @MainCurrencyNetTotalAfterTax		DECIMAL(18,6)
	
	DECLARE @TransID							INT
	DECLARE	@NetTotalAfterTax_Sum				DECIMAL(18,6)		DECLARE	@MainCurrencyNetTotalAfterTax_Sum	DECIMAL(18,6)

	DECLARE @ReferenceTableName					VARCHAR(250)		DECLARE	@ReferenceTableRecordID				INT
	
	DECLARE @TransCount							INT					DECLARE	@ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyInvoiceID				= ID										, @PropertyInvoiceStatusID		= PropertyInvoiceStatusID		,
			@PaymentTermID					= PaymentTermID								,
			@ReceiptAmount					= ReceiptAmount 							, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount		,
			@ReceiptMethodID				= ReceiptMethodID							, @ReceiptMethodTypeID			= ReceiptMethodTypeID			,
			@ReceiptAccountTypeID			= ReceiptAccountTypeID						, @ReceiptAccountCode			= ReceiptAccountCode			,
			@ReceiptAccountID				= ReceiptAccountID							, 
			@ReceiptBankNameID				= ReceiptBankNameID							, @ReceiptChequeDate			= ReceiptChequeDate				,
			@ReceiptChequeNumber			= ReceiptChequeNumber						, @CashierID					= CashierID						,
			@NetTotalAfterTax				= ISNULL(NetTotalAfterTax				, 0),
			@MainCurrencyNetTotalAfterTax	= ISNULL(MainCurrencyNetTotalAfterTax	, 0)
		FROM REsPropertyInvoices 
	WHERE ID = @ID
	
	SET @ReferenceTableName		= 'REsPropertyInvoices'
	SET @ReferenceTableRecordID	= @ID

	IF @PropertyInvoiceStatusID = 'Requested'
	BEGIN
		
		SELECT @TransCount = COUNT(ID) 
			FROM REsPropertyInvoiceTrans
		WHERE PropertyInvoiceID = @ID
			
		IF ISNULL(@TransCount , 0) = 0
		BEGIN
			
			SET @ErrorMessage = 'There is no records in Property invoice trans'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لاتوجد حركات لفاتورة العقار'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @ReceiptAmount > @NetTotalAfterTax
		BEGIN

			SET @ErrorMessage = 'Receipt amount should be less than Or Equal Net Total After Tax'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'المبلغ المستلم لابد أن يكون أقل من أو يساوى إجمالي الفاتوره بعد الضريبه'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyReceiptAmount > @MainCurrencyNetTotalAfterTax
		BEGIN

			
			SET @ErrorMessage = 'Main Currency Receipt amount should be less than Or Equal Main Currency Net Total After Tax'
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' المبلغ المستلم بالعمله الرئيسيه لابد أن يكون أقل من أو يساوى إجمالي الفاتوره بعد الضريبه بالعمله الرئيسيه '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SELECT	@NetTotalAfterTax_SUM				= ISNULL(SUM(NetTotalAfterTax				)	, 0)	,
				@MainCurrencyNetTotalAfterTax_SUM	= ISNULL(SUM(MainCurrencyNetTotalAfterTax	)	, 0)
			FROM REsPropertyInvoiceTrans
		WHERE PropertyInvoiceID = @ID

		IF @NetTotalAfterTax <> @NetTotalAfterTax_Sum
		BEGIN
						
			SET @ErrorMessage = 'Net Total After Tax In Header Is Not Equal The Transaction Net Total After Tax'
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' قيمة المبلغ الإجمالي بعد الضريبة بالرئيسي لاتساوى قيمة المبلغ الإجمالي بعد الضريبة بالحركات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @MainCurrencyNetTotalAfterTax <> @MainCurrencyNetTotalAfterTax_Sum
		BEGIN
						
			SET @ErrorMessage = 'Main Currency Net Total After Tax In Header Is Not Equal The Transaction Main Currency Net Total After Tax'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'قيمة المبلغ الإجمالي بعد الضريبة بالعمله الرئيسيه بالرئيسي لاتساوى قيمة المبلغ الإجمالي بعد الضريبة  بالعمله الرئيسيه بالحركات'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		---- ### #### ##### Receipts ### #### ##### START
		--BEGIN
			
		--	EXECUTE CustPaymentTerms_ReceiptMethodValidation	@PaymentTermID						, @ReceiptMethodID						,
		--														@NetTotalAfterTax					, @ReceiptAmount						,
		--														@ReceiptAmount_Validation	OUTPUT	,
		--														@NumberOfDays				OUTPUT	, @ReceiptPercentage			OUTPUT	,
		--														@AutomaticReceipt			OUTPUT	,
		--														@CompanyID							, @UserID								,
		--														@LanguageID							, @ErrorMessage					OUTPUT
		--	IF @ErrorMessage <> 'OK'
		--	BEGIN
				
		--		RAISERROR(@ErrorMessage , 18 , 1)
		--		RETURN

		--	END

		--	IF @CashierID IS NOT NULL
		--	BEGIN

		--		SELECT @CashierStatusID = StatusID
		--			FROM Cashiers
		--		WHERE ID = @CashierID
			
		--		IF ISNULL(@CashierStatusID , '-') <> 'Active'
		--		BEGIN
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Selected Cashier IS Not Active'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'الكاشير المختار غير مُفعل'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN
		--		END

		--	END
			
		--	SET @ReferenceTableName		= 'REsPropertyInvoices'
		--	SET @ReferenceTableRecordID	= @PropertyInvoiceID

		--	SET @TransCount	= 0

		--	SELECT @TransCount	= COUNT(ID)
		--		FROM REsPropertyInvoiceReceipts
		--	WHERE PropertyInvoiceID = @PropertyInvoiceID

		--	IF ISNULL(@TransCount , 0) = 0 
		--	AND (@ReceiptMethodID			IS NOT NULL 
		--		OR @ReceiptMethodTypeID		IS NOT NULL
		--		OR @ReceiptAccountTypeID	IS NOT NULL
		--		OR @ReceiptAccountCode		IS NOT NULL
		--		OR @ReceiptAccountID		IS NOT NULL
		--		OR @ReceiptAmount			> 0			)
		--	BEGIN
				
		--		IF @ReceiptMethodID				IS NULL 
		--			OR @ReceiptMethodTypeID		IS NULL
		--			OR @ReceiptAccountTypeID	IS NULL
		--			OR @ReceiptAccountCode		IS NULL
		--			OR @ReceiptAccountID		IS NULL
		--			OR @ReceiptAmount			<= 0
		--		BEGIN

		--			IF @LanguageID = 1
		--				SET @ErrorMessage	= ' Please enter the Receipt Method information and Receipt Amount'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		IF ISNULL(@ReceiptAmount , 0) <= 0
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Receipt Amount Is Zero'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
		
		--		-- ### ### Receipt Method Type ### ### START
		--		IF @ReceiptMethodID IS NULL
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage =  'Receipt Method is empty' 					
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage =  'طريقة الاستلام فارغه '

		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
		
		--		ELSE IF @ReceiptMethodTypeID IS NOT NULL 
		--		BEGIN
				
		--			IF @ReceiptAccountTypeID IS NULL
		--			BEGIN
		--				IF @LanguageID = 1
		--					SET @ErrorMessage = 'Receipt Account Type is not defined'
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN
		--			END

		--			ELSE IF @ReceiptAccountCode IS NULL
		--			BEGIN

		--				IF @LanguageID = 1
		--					SET @ErrorMessage = 'Receipt Account Code is not defined'
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN

		--			END

		--			ELSE IF @ReceiptAccountID IS NULL
		--			BEGIN

		--				IF @LanguageID = 1
		--					SET @ErrorMessage = 'Receipt Account is not defined'
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN

		--			END
					
		--			IF @ReceiptMethodTypeID = 'Cheque'
		--			BEGIN
											
		--				IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
		--				BEGIN
					
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END	
		--			END

		--			ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
		--				(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
		--			BEGIN
						
		--				IF @LanguageID = 1
		--					SET @ErrorMessage =  ' Cheque Details must be empty' 										
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN

		--			END	
			
		--			ELSE IF @ReceiptMethodTypeID = 'Cash'
		--			BEGIN
				
		--				IF @ReceiptAccountTypeID <> 'Cashier'
		--				BEGIN
					
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' Whwn Method Type is Cash the Receipt Account Type must be Cashier'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--				SET @CashierStatusID		= NULL
		--				SET @CashierMangaedByUser	= NULL
		--				SET @CashierEmpID			= NULL

		--				SELECT	@CashierStatusID		= StatusID		,
		--						@CashierMangaedByUser	= MangaedByUser
		--					FROM Cashiers
		--				WHERE ID = @ReceiptAccountID

		--				IF ISNULL(@CashierStatusID , '-') <> 'Active'
		--				BEGIN

		--					IF @LanguageID = 1
		--						SET @ErrorMessage = 'Cashier must be Active'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END
						
		--				IF @CashierMangaedByUser IS NOT NULL
		--				BEGIN

		--					SELECT @CashierEmpID = ID
		--						FROM HrEmpTable 
		--					WHERE UserID		= @CashierMangaedByUser
		--					  AND EmpStatusID	= 'On Duty'

		--					IF @CashierEmpID IS NULL
		--					BEGIN
						
		--						IF @LanguageID = 1
		--							SET @ErrorMessage = 'Cashier id is not belong to any employee'
		--						ELSE IF @LanguageID = 2
		--							SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'
						
		--						RAISERROR(@ErrorMessage , 18 , 1)
		--						RETURN

		--					END

		--				END
		--				ELSE
		--				BEGIN

		--					IF @LanguageID = 1
		--						SET @ErrorMessage = 'Cashier managed by user is not defined'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--			END

		--			ELSE IF @ReceiptMethodTypeID = 'Custody' 
		--			BEGIN
				
		--				IF @ReceiptAccountTypeID <> 'Custody'
		--				BEGIN
					
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' Whwn Method Type is Custody the Receipt Account Type must be Custody'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--				SELECT	@CustodyStatusID	= CustodyStatusID
		--					FROM CashCustodyTable
		--				WHERE ID = @ReceiptAccountID

		--				IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
		--				BEGIN

		--					IF @LanguageID = 1
		--						SET @ErrorMessage = 'Custody must be Paid'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--			END

		--			ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		--			BEGIN
				
		--				IF @ReceiptAccountTypeID <> 'Bank'
		--				BEGIN
					
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' Whwn Method Type is Bank Transfeer the Receipt Account Type must be Bank'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي يجب ان يكون نوع حساب الاستلام هو بنك'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--			END

		--			ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		--			BEGIN
				
		--				IF @ReceiptAccountTypeID <> 'Ledger'
		--				BEGIN
					
		--					IF @LanguageID = 1
		--						SET @ErrorMessage =  ' When Method Type is Card the Receipt Account Type must be Ledger'
		--					ELSE IF @LanguageID = 2
		--						SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
		--					RAISERROR(@ErrorMessage , 18 , 1)
		--					RETURN

		--				END

		--			END
			
		--			ELSE
		--			BEGIN
					
		--				IF @LanguageID = 1
		--					SET @ErrorMessage = 'Receipt method is not defined'
		--				ELSE IF @LanguageID = 2
		--					SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

		--				RAISERROR(@ErrorMessage , 18 , 1)
		--				RETURN
				
		--			END
		--		END
		
		--		ELSE
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
		--		-- ### ### Receipt Method Type ### ### END

		--		-- ### ### Receipt Account Type ### ### START
		--		IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' ) 
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END
		--		-- ### ### Receipt Account Type ### ### END

		--	END
			
		--	ELSE IF @TransCount > 0
		--	BEGIN

		--		IF @ReceiptMethodID				IS NOT NULL 
		--			OR @ReceiptMethodTypeID		IS NOT NULL
		--			OR @ReceiptAccountTypeID	IS NOT NULL
		--			OR @ReceiptAccountCode		IS NOT NULL
		--			OR @ReceiptAccountID		IS NOT NULL
		--		BEGIN
					
		--			IF @LanguageID = 1
		--				SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		IF ISNULL(@ReceiptAmount , 0) <= 0
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Receipt Amount Is Zero'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
		--		BEGIN
			
		--			IF @LanguageID = 1
		--				SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
		--			ELSE IF @LanguageID = 2
		--				SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
		--			RAISERROR(@ErrorMessage , 18 , 1)
		--			RETURN

		--		END

		--		DECLARE REsPropertyInvoiceReceipts CURSOR FOR  
		--			SELECT ID
		--				FROM REsPropertyInvoiceReceipts
		--					WHERE PropertyInvoiceID = @PropertyInvoiceID

		--		OPEN REsPropertyInvoiceReceipts

		--		FETCH NEXT FROM REsPropertyInvoiceReceipts INTO @TransID
			
		--		WHILE @@FETCH_STATUS = 0   
		--		BEGIN
			
		--			EXECUTE REsPropertyInvoiceReceipts_Validate @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
		--			FETCH NEXT FROM REsPropertyInvoiceReceipts INTO @TransID
			
		--		END

		--		CLOSE REsPropertyInvoiceReceipts   
		--		DEALLOCATE REsPropertyInvoiceReceipts
		
		--	END

		--END
		---- ### #### ##### Receipts ### #### ##### END

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' الحالة لابد أن تكون منشأة ' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END	
		
END



-- SQL_STORED_PROCEDURE REsPropertyInvoiceTrans_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyInvoiceTrans_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@PropertyInvoiceID					INT						DECLARE	@TransCompanyID						INT
	DECLARE	@Amount								DECIMAL(18,6)
	
	DECLARE @DiscountTypeID						INT
	DECLARE	@ManualDiscount						BIT						DECLARE	@DiscountPercentage_DiscountType	DECIMAL(18,6)
	DECLARE @DiscountPerUnit					DECIMAL(18,6)			DECLARE	@DiscountTotal						DECIMAL(18,6)			
	DECLARE	@NetTotalAfterDiscount				DECIMAL(18,6)			DECLARE	@NetTotalBeforeDiscount				DECIMAL(18,6)			
	DECLARE @DiscountPercentage					DECIMAL(18,6)	
	
	DECLARE @CurrencyID							VARCHAR(4)				DECLARE @MainCurrencyID						VARCHAR(4)
	DECLARE @ExchangeRate						DECIMAL(18,6)
	DECLARE @MainCurrencyAmount					DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount	DECIMAL(18,6)	
	
	DECLARE	@DimensionID						INT	
	DECLARE	@EmpID_Dim							INT
	DECLARE	@OrgID_Dim							INT						DECLARE	@OrgCategoryID_Dim					VARCHAR(50)
	DECLARE	@ProjectID_Dim						INT						DECLARE	@FAID_Dim							INT
	
	DECLARE @ErrorMessage						VARCHAR(250)			DECLARE @TransCount							INT
	
	SELECT	@PropertyInvoiceID			= PropertyInvoiceID					,
			@Amount						= Amount							,
			@DiscountTypeID				= DiscountTypeID					,
			@DiscountPerUnit			= ISNULL(DiscountPerUnit	, 0)	,
			@DiscountTotal				= ISNULL(DiscountTotal		, 0)	, 
			@CurrencyID					= CurrencyID						,
			@MainCurrencyID				= MainCurrencyID					,
			@ExchangeRate				= ExchangeRate
		FROM REsPropertyInvoiceTrans 
	WHERE ID = @ID

	-- ### ### Discount ### ### --

	--Discount Types
	SELECT	@ManualDiscount						= ISNULL(Manual				, 0	)	,
			@DiscountPercentage_DiscountType	= ISNULL(DiscountPercentage , 0 )
		FROM CustDiscountTypes
	WHERE ID = @DiscountTypeID

	IF @ManualDiscount = 0
	BEGIN
		
		SET @DiscountPercentage = @DiscountPercentage_DiscountType
		SET @DiscountPerUnit	= 0
		SET @DiscountTotal		= 0

	END

	IF @Amount <= 0
	BEGIN
		
		SET @Amount				= 0
		SET	@DiscountPerUnit	= 0
		SET @DiscountTotal		= 0
		SET	@DiscountPercentage	= 0

	END
	
	SET @NetTotalBeforeDiscount	= @Amount
	
	IF @DiscountTotal > 0
	BEGIN
		SET @DiscountPerUnit	= 0
		SET	@DiscountPercentage	= 0
	END
	ELSE IF @DiscountPercentage > 0
	BEGIN
		SET @DiscountPerUnit	= 0
	END
	
	IF @Amount > 0
	BEGIN

		IF @DiscountPerUnit > 0
		BEGIN
		
			IF @DiscountPerUnit > @Amount OR @DiscountPerUnit < 0
				SET @DiscountPerUnit = 0

			SET @DiscountPercentage = @DiscountPerUnit * 100 / @Amount
			SET @DiscountTotal		= @DiscountPerUnit

		END
	
		ELSE IF @DiscountPercentage > 0
		BEGIN
			IF @DiscountPercentage > 100 OR @DiscountPercentage < 0
				SET @DiscountPercentage = 0

			SET @DiscountPerUnit	= @Amount					* @DiscountPercentage / 100
			SET @DiscountTotal		= @NetTotalBeforeDiscount	* @DiscountPercentage / 100
		END

		ELSE IF @DiscountTotal > 0
		BEGIN
			IF @DiscountTotal > @NetTotalBeforeDiscount OR @DiscountTotal < 0
				SET @DiscountTotal = 0

			SET @DiscountPercentage = @DiscountTotal * 100	/ @NetTotalBeforeDiscount
			SET @DiscountPerUnit	= @DiscountTotal
		END
	END

	SET @NetTotalAfterDiscount				= @NetTotalBeforeDiscount - @DiscountTotal
	SET @MainCurrencyAmount					= @Amount * @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate

	IF ABS(@Amount)					< 0.0000001 SET @Amount = 0
	SET	@Amount						= CAST (@Amount AS DECIMAL(18,6))
	
	SET @NetTotalBeforeDiscount		= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount, @CurrencyID, -1)

	IF ABS(@DiscountPerUnit)		< 0.0000001 SET @DiscountPerUnit = 0
	SET	@DiscountPerUnit			= CAST (@DiscountPerUnit AS DECIMAL(18,6))

	SET @DiscountTotal				= DBO.Currency_GetRoundedValue(@DiscountTotal, @CurrencyID, -1)

	SET @NetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)

	IF @DiscountTotal > @NetTotalBeforeDiscount
	BEGIN
		
		SET @ErrorMessage = 'Discount Total Must Be Less Than Or Equal To Net Total Before Discount'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'إجمالى الخصم لابد أن يكون أقل من أو يساوى صافى الاجمالى قبل الخصم'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END
	 
	SET @MainCurrencyAmount						= @Amount					* @ExchangeRate
	SET @MainCurrencyNetTotalAfterDiscount		= @NetTotalAfterDiscount	* @ExchangeRate
	
	SET @MainCurrencyAmount						= DBO.Currency_GetRoundedValue(@MainCurrencyAmount					, @MainCurrencyID, -1)
	SET @MainCurrencyNetTotalAfterDiscount		= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount	, @MainCurrencyID, -1)

	-- ## ## ##	## ## ## --
	
	EXECUTE Dimensions_ValidateRecordByReference	@DimensionID			OUTPUT	,
													NULL							, NULL						,
													NULL							, @ProjectID_Dim			, 
													@FAID_Dim						, NULL						,
													NULL							, NULL						, 
													NULL							,
													NULL							, NULL						,
													NULL							, NULL						,
													NULL							, NULL						,
													NULL							, NULL						,
													100								, @Amount					,
													@MainCurrencyAmount				,
													0								, NULL						,
													0								, 0							,
													0								, 0							,
													@CurrencyID						, @MainCurrencyID			,
													@ExchangeRate					,
													NULL							, 
													'REsPropertyInvoiceTrans'		, @ID						,
													0								, 0							,
													'REsPropertyInvoices'			, @PropertyInvoiceID		,
													'REsPropertyInvoiceTrans'		, @ID						,
													@UserID							, NULL						,
													0								,
													@CompanyID						, @UserID					,
													@LanguageID						, @ErrorMessage	OUTPUT

	-- ## ## ##	## ## ## --

	UPDATE REsPropertyInvoiceTrans
		SET Amount								= @Amount								,
			NetTotalBeforeDiscount				= @NetTotalBeforeDiscount				,
			DiscountPerUnit						= @DiscountPerUnit						,
			DiscountTotal						= @DiscountTotal						,
			NetTotalAfterDiscount				= @NetTotalAfterDiscount				,
			NetTotalAfterTax					= @NetTotalAfterDiscount				,
			ExchangeRate						= @ExchangeRate							,
			MainCurrencyAmount					= @MainCurrencyAmount					,
			MainCurrencyNetTotalAfterDiscount	= @MainCurrencyNetTotalAfterDiscount	,
			MainCurrencyNetTotalAfterTax		= @MainCurrencyNetTotalAfterDiscount
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE REsPropertyQuotations_Calculate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyQuotations_Calculate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE @PropertyQuotationID				INT
	DECLARE @PropertyQuotationSeqID				INT					DECLARE @PropertyQuotationStatusID					VARCHAR(50)								
	DECLARE @Code								VARCHAR(50)			DECLARE @PropertyQuotationDate						DATE
	
	DECLARE @PropertyContractDurationID			VARCHAR(50)
	DECLARE @DurationNumber						INT					DECLARE @InstallmentNumber							INT
	DECLARE @PropertyContractStartDate			DATETIME			DECLARE @PropertyContractEndDate					DATE		

	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate								INT

	DECLARE @QuotationServiceID					INT	
	DECLARE @DurationID_Service					VARCHAR(50)			DECLARE @DurationNumber_Service						INT
	DECLARE @ServiceBeforeDiscount				DECIMAL(18,6)		DECLARE @ServiceDiscount							DECIMAL(18,6)
	DECLARE @ServiceAfterDiscount				DECIMAL(18,6)		DECLARE @ServiceTaxAmount							DECIMAL(18,6)
	DECLARE @ServiceAfterTax					DECIMAL(18,6)		DECLARE @MainCurrencyServiceAfterTax				DECIMAL(18,6)

	DECLARE @ServiceNetTotalBeforeDiscount		DECIMAL(18,6)		DECLARE @ServiceTotalDiscount						DECIMAL(18,6)
	DECLARE @ServiceNetTotalAfterDiscount		DECIMAL(18,6)		DECLARE @ServiceTotalTax							DECIMAL(18,6)
	DECLARE @ServiceNetTotalAfterTax			DECIMAL(18,6)		DECLARE @MainCurrencyServiceNetTotalAfterTax		DECIMAL(18,6)

	DECLARE @NetTotalAfterTax					DECIMAL(18,6)

	DECLARE	@TransCount							INT					DECLARE	@ErrorMessage								VARCHAR(250)			

	SELECT  @PropertyQuotationID			= ID							, @Code							= Code							,
			@PropertyQuotationStatusID		= PropertyQuotationStatusID		, @PropertyQuotationDate		= PropertyQuotationDate			,
			@PropertyContractDurationID		= PropertyContractDurationID	,
			@DurationNumber					= DurationNumber				, @InstallmentNumber			= InstallmentNumber				,
			@PropertyContractStartDate		= PropertyContractStartDate		, @PropertyContractEndDate		= PropertyContractEndDate		,
			@CurrencyID						= CurrencyID					, @ExchangeRate					= ExchangeRate					
		FROM REsPropertyQuotations
	WHERE ID = @ID
	
	IF @PropertyQuotationStatusID IN ('Created', 'Fetched') 
	BEGIN

	--### ### ### SET NET TOTAL SERVICES ### ### #### START
		SET @TransCount								= 0
		SET @ServiceNetTotalBeforeDiscount			= 0	
		SET @ServiceTotalDiscount					= 0	
		SET @ServiceNetTotalAfterDiscount			= 0	
		SET @ServiceTotalTax						= 0	
		SET @ServiceNetTotalAfterTax				= 0	
		SET @MainCurrencyServiceNetTotalAfterTax	= 0
		SET @MainCurrencyID							= DBO.Currency_GetMainCurrency(@CompanyID)

		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyQuotationServices
		WHERE PropertyQuotationID = @ID

		IF @TransCount > 0
		BEGIN

			UPDATE REsPropertyQuotationServices
				SET CurrencyID							= @CurrencyID									,
					ExchangeRate						= @ExchangeRate									,
					MainCurrencyID						= @MainCurrencyID								,
					MainCurrencyServiceAfterTax			= ServiceAfterTax * @ExchangeRate
			WHERE PropertyQuotationID = @ID

			DECLARE REsPropertyQuotationServices CURSOR FOR 
				SELECT	ID						, DurationID		, DurationNumber				,	
						ServiceBeforeDiscount	, ServiceDiscount	, ServiceAfterDiscount			, 
						ServiceTaxAmount		, ServiceAfterTax	, MainCurrencyServiceAfterTax	
					FROM REsPropertyQuotationServices
				WHERE PropertyQuotationID	= @ID
					AND DurationID			IS NOT NULL

			OPEN REsPropertyQuotationServices
			
			FETCH NEXT FROM REsPropertyQuotationServices INTO	@QuotationServiceID		, @DurationID_Service	, @DurationNumber_Service		,
																@ServiceBeforeDiscount	, @ServiceDiscount		, @ServiceAfterDiscount			, 
																@ServiceTaxAmount		, @ServiceAfterTax		, @MainCurrencyServiceAfterTax	
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN 

				IF @PropertyContractDurationID  = 'Day'
				BEGIN
					IF @DurationID_Service = 'Day'
					BEGIN
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ ( @ServiceBeforeDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ ( @ServiceDiscount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ ( @ServiceAfterDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ ( @ServiceTaxAmount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ ( @ServiceAfterTax		* ( @DurationNumber / @DurationNumber_Service ) )
					END											
				END
				ELSE IF @PropertyContractDurationID = 'Month'
				BEGIN
					IF @DurationID_Service = 'Month'
					BEGIN
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ ( @ServiceBeforeDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ ( @ServiceDiscount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ ( @ServiceAfterDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ ( @ServiceTaxAmount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ ( @ServiceAfterTax		* ( @DurationNumber / @DurationNumber_Service ) )
					END
					ELSE IF @DurationID_Service = 'Day'
					BEGIN
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ (@ServiceBeforeDiscount	* (30 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ (@ServiceDiscount			* (30 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ (@ServiceAfterDiscount	* (30 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ (@ServiceTaxAmount		* (30 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ (@ServiceAfterTax			* (30 / @DurationNumber_Service) * @DurationNumber )
					END						
				END
				ELSE IF @PropertyContractDurationID = 'Year'
				BEGIN
					IF @DurationID_Service = 'Year'
					BEGIN						
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ ( @ServiceBeforeDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ ( @ServiceDiscount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ ( @ServiceAfterDiscount	* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ ( @ServiceTaxAmount		* ( @DurationNumber / @DurationNumber_Service ) )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ ( @ServiceAfterTax		* ( @DurationNumber / @DurationNumber_Service ) )
					END
					ELSE IF @DurationID_Service = 'Month'
					BEGIN
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ (@ServiceBeforeDiscount	* (12 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ (@ServiceDiscount			* (12 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ (@ServiceAfterDiscount	* (12 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ (@ServiceTaxAmount		* (12 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ (@ServiceAfterTax			* (12 / @DurationNumber_Service) * @DurationNumber )
					END									
					ELSE IF @DurationID_Service = 'Day'	
					BEGIN								
						SET @ServiceNetTotalBeforeDiscount	= @ServiceNetTotalBeforeDiscount	+ (@ServiceBeforeDiscount	* (365 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalDiscount			= @ServiceTotalDiscount				+ (@ServiceDiscount			* (365 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterDiscount	= @ServiceNetTotalAfterDiscount		+ (@ServiceAfterDiscount	* (365 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceTotalTax				= @ServiceTotalTax					+ (@ServiceTaxAmount		* (365 / @DurationNumber_Service) * @DurationNumber )
						SET @ServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax			+ (@ServiceAfterTax			* (365 / @DurationNumber_Service) * @DurationNumber )
					END		
				END

				FETCH NEXT FROM REsPropertyQuotationServices INTO	@QuotationServiceID		, @DurationID_Service	, @DurationNumber_Service		,
																	@ServiceBeforeDiscount	, @ServiceDiscount		, @ServiceAfterDiscount			, 
																	@ServiceTaxAmount		, @ServiceAfterTax		, @MainCurrencyServiceAfterTax
			END 
			CLOSE REsPropertyQuotationServices 
			DEALLOCATE REsPropertyQuotationServices

			SET @ServiceNetTotalBeforeDiscount				= DBO.Currency_GetRoundedValue(@ServiceNetTotalBeforeDiscount, @CurrencyID, -1)
			SET @ServiceTotalDiscount						= DBO.Currency_GetRoundedValue(@ServiceTotalDiscount, @CurrencyID, -1)
			SET @ServiceTotalTax							= DBO.Currency_GetRoundedValue(@ServiceTotalTax, @CurrencyID, -1)

			SET @ServiceNetTotalAfterDiscount				= @ServiceNetTotalBeforeDiscount - @ServiceTotalDiscount
			SET @ServiceNetTotalAfterTax					= @ServiceNetTotalAfterDiscount + @ServiceTotalTax
			SET @MainCurrencyServiceNetTotalAfterTax		= @ServiceNetTotalAfterTax * @ExchangeRate
			SET @ServiceNetTotalAfterDiscount				= DBO.Currency_GetRoundedValue(@ServiceNetTotalAfterDiscount, @CurrencyID, -1)
			SET @MainCurrencyServiceNetTotalAfterTax		= DBO.Currency_GetRoundedValue(@MainCurrencyServiceNetTotalAfterTax, @MainCurrencyID, -1)

			UPDATE REsPropertyQuotations
				SET ServiceNetTotalBeforeDiscount		= @ServiceNetTotalBeforeDiscount		,
					ServiceTotalDiscount				= @ServiceTotalDiscount					, 
					ServiceNetTotalAfterDiscount		= @ServiceNetTotalAfterDiscount			,
					ServiceTotalTax						= @ServiceTotalTax						,
					ServiceNetTotalAfterTax				= @ServiceNetTotalAfterTax				,
					MainCurrencyServiceNetTotalAfterTax	= @MainCurrencyServiceNetTotalAfterTax
			WHERE ID = @ID

		END
	--### ### ### SET NET TOTAL SERVICES ### ### #### End

	--### ### ### UPDATE TOTALS ### ### ### START
		BEGIN
		
			UPDATE REsPropertyQuotations
				SET PropertyQuotationStatusID	= 'Calculated'	,
					NetTotalBeforeDiscount		= (ISNULL(RentBeforeDiscount, 0 )	+ ISNULL(SalesBeforeDiscount, 0)	+ ISNULL(ServiceNetTotalBeforeDiscount	, 0))	,
					DiscountTotal				= (ISNULL(RentDiscount		, 0 )	+ ISNULL(SalesDiscount		, 0)	+ ISNULL(ServiceTotalDiscount			, 0))	,
					NetTotalAfterDiscount		= (ISNULL(RentAfterDiscount	, 0 )	+ ISNULL(SalesAfterDiscount	, 0)	+ ISNULL(ServiceNetTotalAfterDiscount	, 0))	,
					TotalTax					= (ISNULL(RentTaxAmount		, 0 )	+ ISNULL(SalesTaxAmount		, 0)	+ ISNULL(ServiceTotalTax				, 0))	,
					NetTotalAfterTax			= (ISNULL(RentAfterTax		, 0 )	+ ISNULL(SalesAfterTax		, 0)	+ ISNULL(ServiceNetTotalAfterTax		, 0))	
			WHERE ID = @ID

		END
	--### ### ### UPDATE TOTALS ### ### ### END

	END

END


-- SQL_STORED_PROCEDURE REsPropertyQuotations_Cancel






-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsPropertyQuotations_Clear



-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,15-8-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyQuotationID		INT					DECLARE @PropertyQuotationStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)			DECLARE @PropertyQuotationDate			DATE

	DECLARE	@ErrorMessage				VARCHAR(500)



	SELECT  @PropertyQuotationID				= ID						,
			@Code								= Code						,
			@PropertyQuotationStatusID			= PropertyQuotationStatusID	,
			@PropertyQuotationDate				= PropertyQuotationDate		
		FROM REsPropertyQuotations
	WHERE ID = @ID

	IF @PropertyQuotationStatusID IN ('Fetched', 'Calculated')
	BEGIN
		
		DELETE FROM REsPropertyQuotationServices
			WHERE PropertyQuotationID = @ID

		UPDATE REsPropertyQuotations
			SET	PropertyQuotationStatusID			= 'Created'	,
				ServiceNetTotalBeforeDiscount		= 0			,
				ServiceTotalDiscount				= 0			, 
				ServiceNetTotalAfterDiscount		= 0			,
				ServiceTotalTax						= 0			,
				ServiceNetTotalAfterTax				= 0			,
				MainCurrencyServiceNetTotalAfterTax	= 0			,
				NetTotalBeforeDiscount				= 0			,
				DiscountTotal						= 0			,
				NetTotalAfterDiscount				= 0			,
				TotalTax							= 0			,
				NetTotalAfterTax					= 0	
		WHERE ID = @ID

	END
	ELSE
	BEGIN		
		
		SET @ErrorMessage = ' Status Must Be Fetched or Calculated' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب او محسوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END























-- SQL_STORED_PROCEDURE REsPropertyQuotations_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @PropertyQuotationID				INT
	DECLARE @PropertyQuotationSeqID				INT					DECLARE @PropertyQuotationStatusID					VARCHAR(50)
	DECLARE @Code								VARCHAR(50)			DECLARE @PropertyQuotationDate						DATE
	DECLARE @PropertyID							INT					DECLARE @PropertyID_Trans							INT
	DECLARE	@OwnerContractID					INT					DECLARE @PropertyContractTypeID						VARCHAR(50)
	DECLARE @PropertyPriceID					INT					DECLARE @PropertyContractDurationID					VARCHAR(50)
	DECLARE @DurationNumber						INT					DECLARE @InstallmentNumber							INT
	DECLARE @PropertyContractStartDate			DATE				DECLARE @PropertyContractEndDate					DATE
	DECLARE @RentAmount							DECIMAL(18,6)		DECLARE @SalesAmount								DECIMAL(18,6)
	DECLARE @PropertyContractMainTypeID			VARCHAR(50)

	DECLARE @AccountTypeID						VARCHAR(50)			DECLARE	@AccountCode								VARCHAR(50)
	DECLARE @AccountID							INT

	DECLARE @RentBeforeDiscount					DECIMAL(18,6)		DECLARE @RentDiscount								DECIMAL(18,6)
	DECLARE @RentAfterDiscount					DECIMAL(18,6)		DECLARE @RentTaxAmount								DECIMAL(18,6)
	DECLARE @RentAfterTax						DECIMAL(18,6)		DECLARE @MainCurrencyRentAfterTax					DECIMAL(18,6)

	DECLARE @SalesBeforeDiscount				DECIMAL(18,6)		DECLARE @SalesDiscount								DECIMAL(18,6)
	DECLARE @SalesAfterDiscount					DECIMAL(18,6)		DECLARE @SalesTaxAmount								DECIMAL(18,6)
	DECLARE @SalesAfterTax						DECIMAL(18,6)		DECLARE @MainCurrencySalesAfterTax					DECIMAL(18,6)

	DECLARE @CurrencyID							VARCHAR(4)
	DECLARE @MainCurrencyID						VARCHAR(4)			DECLARE @ExchangeRate								INT

	DECLARE	@TransCount							INT					DECLARE	@ErrorMessage								VARCHAR(250)			

	SELECT  @PropertyQuotationID			= ID							, @Code							= Code								,
			@AccountTypeID					= AccountTypeID					, @AccountCode					= AccountCode						,
			@AccountID						= AccountID						,
			@PropertyQuotationStatusID		= PropertyQuotationStatusID		, @PropertyQuotationDate		= PropertyQuotationDate				,
			@CurrencyID						= CurrencyID					, @PropertyID					= PropertyID						,
			@OwnerContractID				= OwnerContractID				, @PropertyContractTypeID		= PropertyContractTypeID			,
			@PropertyContractDurationID		= PropertyContractDurationID	, @PropertyContractStartDate	= PropertyContractStartDate			,
			@DurationNumber					= DurationNumber				, @InstallmentNumber			= InstallmentNumber					,
			@PropertyPriceID				= PropertyPriceID				, @RentBeforeDiscount			= ISNULL(RentBeforeDiscount	, 0)	, 
			@RentDiscount					= ISNULL(RentDiscount	, 0)	, @RentTaxAmount				= ISNULL(RentTaxAmount	, 0)		, 
			@SalesBeforeDiscount			= ISNULL(SalesBeforeDiscount, 0), @SalesDiscount				= ISNULL(SalesDiscount	, 0)		, 
			@SalesTaxAmount					= ISNULL(SalesTaxAmount, 0)	
		FROM REsPropertyQuotations
	WHERE ID = @ID
	
	IF @PropertyQuotationStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @PropertyQuotationSeqID	= PropertyQuotationSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyQuotationSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property Quotation ID Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عرض سعر العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@PropertyQuotationSeqID	, 
													@CompanyID				, @PropertyQuotationDate, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsPropertyQuotations
				SET Code			= @Code
			WHERE ID = @ID
		
		END	
	END	

	--############# Currency #################
	BEGIN

		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN
					
			SET @ErrorMessage = ' Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN

			SET @ErrorMessage = ' Main Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PropertyQuotationDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE REsPropertyQuotations
			SET CurrencyID			= @CurrencyID		,
				MainCurrencyID		= @MainCurrencyID	,
				ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################

	SELECT	@PropertyContractMainTypeID = PropertyContractMainTypeID
		FROM REsPropertyContractTypes
	WHERE ID = @PropertyContractTypeID

	IF @PropertyContractMainTypeID IN('Rent' , 'Renting')
	BEGIN

		SET @RentBeforeDiscount			= DBO.Currency_GetRoundedValue(@RentBeforeDiscount, @CurrencyID, -1)

		SET @RentDiscount				= DBO.Currency_GetRoundedValue(@RentDiscount, @CurrencyID, -1)

		SET @RentTaxAmount				= DBO.Currency_GetRoundedValue(@RentTaxAmount, @CurrencyID, -1)

		SET @RentAfterDiscount			= @RentBeforeDiscount - @RentDiscount
		SET @RentAfterTax				= @RentAfterDiscount + @RentTaxAmount
		SET @MainCurrencyRentAfterTax	= @RentAfterTax * @ExchangeRate
		SET @SalesBeforeDiscount		= 0
		SET @SalesDiscount				= 0
		SET @SalesAfterDiscount			= 0
		SET @SalesTaxAmount				= 0
		SET @SalesAfterTax				= 0
		SET @MainCurrencySalesAfterTax	= 0

		SET @RentAfterDiscount			= DBO.Currency_GetRoundedValue(@RentAfterDiscount, @CurrencyID, -1)

		SET @RentAfterTax				= DBO.Currency_GetRoundedValue(@RentAfterTax, @CurrencyID, -1)

		SET @MainCurrencyRentAfterTax	= DBO.Currency_GetRoundedValue(@MainCurrencyRentAfterTax, @MainCurrencyID, -1)


	END
	ELSE IF @PropertyContractMainTypeID = 'Sales'
	BEGIN

		SET @SalesBeforeDiscount		= DBO.Currency_GetRoundedValue(@SalesBeforeDiscount, @CurrencyID, -1)

		SET @SalesDiscount				= DBO.Currency_GetRoundedValue(@SalesDiscount, @CurrencyID, -1)

		SET @SalesTaxAmount				= DBO.Currency_GetRoundedValue(@SalesTaxAmount, @CurrencyID, -1)

		SET @SalesAfterDiscount			= @SalesBeforeDiscount - @SalesDiscount
		SET @SalesAfterTax				= @SalesAfterDiscount + @SalesTaxAmount
		SET @MainCurrencySalesAfterTax	= @SalesAfterTax * @ExchangeRate
		SET @RentBeforeDiscount			= 0
		SET @RentDiscount				= 0
		SET @RentAfterDiscount			= 0
		SET @RentTaxAmount				= 0
		SET @RentAfterTax				= 0
		SET @MainCurrencyRentAfterTax	= 0

		SET @SalesAfterDiscount					= DBO.Currency_GetRoundedValue(@SalesAfterDiscount, @CurrencyID, -1)

		SET @SalesAfterTax						= DBO.Currency_GetRoundedValue(@SalesAfterTax, @CurrencyID, -1)

		SET @MainCurrencySalesAfterTax			= DBO.Currency_GetRoundedValue(@MainCurrencySalesAfterTax, @MainCurrencyID, -1)
	END 

	UPDATE REsPropertyQuotations
		SET	PropertyContractMainTypeID	= @PropertyContractMainTypeID	,
			RentAfterDiscount			= @RentAfterDiscount			,
			RentBeforeDiscount			= @RentBeforeDiscount			,
			RentDiscount				= @RentDiscount					,
			RentTaxAmount				= @RentTaxAmount				,
			RentAfterTax				= @RentAfterTax					,
			SalesBeforeDiscount			= @SalesBeforeDiscount			,
			SalesDiscount				= @SalesDiscount				,
			SalesAfterDiscount			= @SalesAfterDiscount			,
			SalesTaxAmount				= @SalesTaxAmount				,
			SalesAfterTax				= @SalesAfterTax				,
			MainCurrencyRentAfterTax	= @MainCurrencyRentAfterTax		,
			MainCurrencySalesAfterTax	= @MainCurrencySalesAfterTax
	WHERE ID = @ID 

	--####### Update Property Duration And Prices ####### START

	IF @PropertyContractDurationID = 'Day'
	BEGIN
		SET @PropertyContractEndDate =  DATEADD(DAY , -1 , (DATEADD(DAY, @DurationNumber , CONVERT(DATE , @PropertyContractStartDate )) ))  
	END
	ELSE IF @PropertyContractDurationID = 'Month'
	BEGIN
		SET @PropertyContractEndDate =  DATEADD(DAY , -1 , (DATEADD(MONTH, @DurationNumber , CONVERT(DATE , @PropertyContractStartDate )) ))  
	END
	ELSE IF @PropertyContractDurationID = 'Year'
	BEGIN
		SET @PropertyContractEndDate =  DATEADD(DAY , -1 , (DATEADD(YEAR, @DurationNumber , CONVERT(DATE , @PropertyContractStartDate )) ))  
	END
	ELSE
	BEGIN
		SET @PropertyContractEndDate =  @PropertyContractStartDate  
	END

	UPDATE REsPropertyQuotations
		SET PropertyContractEndDate	= @PropertyContractEndDate
	WHERE ID = @PropertyQuotationID

	--####### Update  Property Duration And Prices ####### END

	--############# Validation ###########
	SET @TransCount = 0

	SELECT	@TransCount		= COUNT(ID)	
		FROM REsPropertyQuotationServices
	WHERE PropertyQuotationID			= @ID
	  AND @PropertyContractDurationID	= 'Day'
	  AND DurationID					IN ('Month' , 'Year' )
		 
	IF @TransCount > 0
	BEGIN
		
		SET @ErrorMessage = 'The duration of services should be only days '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات ايام فقط ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END

	SET @TransCount = 0

	SELECT @TransCount = COUNT(ID)	
		FROM REsPropertyQuotationServices
	WHERE PropertyQuotationID			= @ID
	  AND @PropertyContractDurationID	= 'Month'
	  AND DurationID					= 'Year'
		 
	IF @TransCount > 0
	BEGIN
		
		SET @ErrorMessage = 'The duration of services should be for months or days only '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات اشهر او ايام فقط ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END
	--############# Validation ###########

	-- ### ### ### Update REsProperties ### ### ###	 
	SET @TransCount = 0

	SELECT	@TransCount		= COUNT(ID)	
		FROM REsPropertyQuotationProperties
	WHERE PropertyQuotationID = @ID

	UPDATE REsProperties 
		SET PropertyStatusID		= 'Active' ,
			PropertyQuotationID		= Null 
	WHERE PropertyQuotationID		= @PropertyQuotationID
	  AND PropertyStatusID			= 'Under Reserved'

	IF @TransCount > 0
	BEGIN
		DECLARE REsPropertyQuotationProperties CURSOR FOR 
			SELECT PropertyID 
				FROM REsPropertyQuotationProperties 
			WHERE PropertyQuotationID	= @ID
				
		OPEN REsPropertyQuotationProperties
			
		FETCH NEXT FROM REsPropertyQuotationProperties INTO @PropertyID_Trans 
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN 

			UPDATE REsProperties 
				SET PropertyStatusID		= 'Under Reserved' ,
					PropertyQuotationID		= @PropertyQuotationID 
			WHERE ID = @PropertyID_Trans

			FETCH NEXT FROM REsPropertyQuotationProperties INTO @PropertyID_Trans 
		END 
		CLOSE REsPropertyQuotationProperties 
		DEALLOCATE REsPropertyQuotationProperties

		UPDATE REsPropertyQuotations
			SET PropertyID			= NULL	,
				OwnerContractID		= NULL
		WHERE ID = @ID

		SET @PropertyID			= NULL
		SET @OwnerContractID	= NULL
	END
	ELSE IF @TransCount = 0 AND @PropertyID IS NOT NULL
	BEGIN

		UPDATE REsProperties 
			SET PropertyStatusID		= 'Under Reserved' ,
				PropertyQuotationID		= @PropertyQuotationID 
		WHERE ID = @PropertyID
	END

	-- ### ### ### Update REsProperties ### ### ###

END


-- SQL_STORED_PROCEDURE REsPropertyQuotations_Delete


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyQuotations_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsPropertyQuotations_FetchServices




-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_FetchServices] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyQuotationID		INT
	DECLARE @PropertyQuotationSeqID		INT					DECLARE @PropertyQuotationStatusID		VARCHAR(50)								
	DECLARE @Code						VARCHAR(50)			DECLARE @PropertyQuotationDate			DATE
	DECLARE @PropertyID					INT					DECLARE @PropertyID_Trans				INT
	DECLARE	@OwnerContractID			INT					DECLARE @PropertyContractTypeID			VARCHAR(50)
	DECLARE @PropertyPriceID			INT

	DECLARE @ServiceAmount				DECIMAL(18,6)		DECLARE @MainCurrencyServiceAmount		DECIMAL(18,6)
	DECLARE @TaxAmount					DECIMAL(18,6)		DECLARE @MainCurrencyTaxAmount			DECIMAL(18,6)

	DECLARE @CurrencyID					VARCHAR(4)
	DECLARE @MainCurrencyID				VARCHAR(4)			DECLARE @ExchangeRate					INT
	
	DECLARE	@TransCount					INT
	DECLARE	@ErrorMessage				VARCHAR(250)	


	SELECT  @PropertyQuotationID			= ID						,
			@Code							= Code						,
			@PropertyQuotationStatusID		= PropertyQuotationStatusID	,
			@PropertyQuotationDate			= PropertyQuotationDate		,
			@CurrencyID						= CurrencyID				,
			@PropertyID						= PropertyID				,
			@OwnerContractID				= OwnerContractID			,
			@PropertyContractTypeID			= PropertyContractTypeID	,
			@PropertyPriceID				= PropertyPriceID
		FROM REsPropertyQuotations
	WHERE ID = @ID
	
	IF @PropertyQuotationStatusID = 'Created' 
	BEGIN
		
		SET @TransCount = 0

		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyQuotationProperties
		WHERE PropertyQuotationID = @ID

		IF @TransCount > 0
		BEGIN

			DECLARE REsPropertyQuotationProperties CURSOR FOR 
				SELECT PropertyID 
					FROM REsPropertyQuotationProperties 
				WHERE PropertyQuotationID	= @ID
				
			OPEN REsPropertyQuotationProperties
			
			FETCH NEXT FROM REsPropertyQuotationProperties INTO @PropertyID_Trans 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN 

				INSERT INTO REsPropertyQuotationServices
					(	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr						, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						ServiceBeforeDiscount	, ServiceDiscount		, ServiceAfterDiscount	,
						TaxGroupID				, ServiceTaxAmount		, ServiceAfterTax		,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyServiceAfterTax		, 
						PropertyID				, PropertyQuotationID	, Note			
					)
				SELECT	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr						, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						Amount					, 0						, Amount				,
						NULL					, 0						, Amount				,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyAmount				, 
						PropertyID				, @PropertyQuotationID	, Note
					FROM REsPropertyServices
				WHERE PropertyID = @PropertyID_Trans
				
				UPDATE PQS
					SET TaxGroupID = Srv.TaxGroupID
				FROM REsPropertyQuotationServices PQS
						INNER JOIN REsServices Srv ON Srv.ID = PQS.PropertyServiceID
				WHERE PropertyQuotationID = @PropertyQuotationID

				FETCH NEXT FROM REsPropertyQuotationProperties INTO @PropertyID_Trans 
			END 
			CLOSE REsPropertyQuotationProperties 
			DEALLOCATE REsPropertyQuotationProperties

		END
		ELSE
		BEGIN

			IF ISNULL(@PropertyID,0) = 0
			BEGIN
				
				SET @ErrorMessage = ' Property ID IS NULL '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معرف العقار فارغ ' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN

			END	
		
			IF @PropertyPriceID IS NULL
			BEGIN

				INSERT INTO REsPropertyQuotationServices
					(	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr						, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						ServiceBeforeDiscount	, ServiceDiscount		, ServiceAfterDiscount	,
						TaxGroupID				, ServiceTaxAmount		, ServiceAfterTax		,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyServiceAfterTax		, 
						PropertyID				, PropertyQuotationID	, Note			
					)
				SELECT	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr						, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						Amount					, 0						, Amount				,
						NULL					, 0						, Amount				,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyAmount				, 
						PropertyID				, @PropertyQuotationID	, Note
					FROM REsPropertyServices
				WHERE PropertyID		= @PropertyID
				  AND PropertyPriceID	IS NULL

				UPDATE PQS
					SET TaxGroupID = Srv.TaxGroupID
				FROM REsPropertyQuotationServices PQS
						INNER JOIN REsServices Srv ON Srv.ID = PQS.PropertyServiceID
				WHERE PropertyQuotationID = @PropertyQuotationID

			END

			ELSE IF @PropertyPriceID IS NOT NULL
			BEGIN

				INSERT INTO REsPropertyQuotationServices
					(	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr						, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						ServiceBeforeDiscount	, ServiceDiscount		, ServiceAfterDiscount	,
						TaxGroupID				, ServiceTaxAmount		, ServiceAfterTax		,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyServiceAfterTax		, 
						PropertyID				, PropertyQuotationID	, Note			
					)
				SELECT	CompanyID				, PropertyServiceID		, DescriptionEn			, DescriptionAr						, 
						DurationID				, DurationNumber		, InstallmentNumber		, 
						Amount					, 0						, Amount				,
						NULL					, 0						, Amount				,
						CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyAmount				, 
						PropertyID				, @PropertyQuotationID	, Note
					FROM REsPropertyServices
				WHERE PropertyID		= @PropertyID
				  AND PropertyPriceID	= @PropertyPriceID

				UPDATE PQS
					SET TaxGroupID = Srv.TaxGroupID
				FROM REsPropertyQuotationServices PQS
						INNER JOIN REsServices Srv ON Srv.ID = PQS.PropertyServiceID
				WHERE PropertyQuotationID = @PropertyQuotationID

			END
		END

		UPDATE REsPropertyQuotations
			SET	PropertyQuotationStatusID	= 'Fetched' 
		WHERE ID = @ID

	END
	ELSE
	BEGIN
				
		SET @ErrorMessage = ' Status Should Be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END























-- SQL_STORED_PROCEDURE REsPropertyQuotations_FinalApprove
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,> ;;;;;;;;;;;;;;;;;;;;;;;;
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyQuotationID			INT					DECLARE	@PropertyQuotationCode		VARCHAR(50)
	DECLARE @PropertyQuotationStatusID		VARCHAR(50)			DECLARE @PropertyQuotationDate		DATE
	DECLARE	@OwnerContractID				INT				
	DECLARE @DescriptionAr					VARCHAR(250)		DECLARE @DescriptionEn				VARCHAR(250)
	DECLARE @DescriptionAr_Contract			VARCHAR(250)		DECLARE @DescriptionEn_Contract		VARCHAR(250)

	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE	@AccountCode				VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)		DECLARE	@AccountNameEn				VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT					DECLARE	@PaymentTermID				INT	

	DECLARE @EmpStatusID					VARCHAR(50)			DECLARE	@EmpCurrencyID				VARCHAR(4)

	DECLARE @CustPostingProfileID			INT
	DECLARE @PropertyContractTypeID			VARCHAR(50)			DECLARE @PropertyID					INT
	DECLARE @PropertyContractStartDate		DATE				DECLARE @PropertyContractEndDate	DATE
	DECLARE @PropertyContractDurationID		VARCHAR(50)
	DECLARE @PropertyID_Trans				INT

	DECLARE @NetTotalAfterTax_H				DECIMAL(18,6)
	DECLARE @NetTotalAfterTax_S				DECIMAL(18,6)		DECLARE @ServiceAfterTax_H			DECIMAL(18,6)
	DECLARE @RentAfterTax_H					DECIMAL(18,6)		DECLARE @SalesAfterTax_H			DECIMAL(18,6)

	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE	@MainCurrencyID				VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)
	
	DECLARE	@PropertyContractID				INT					DECLARE	@PropertyContractCode		VARCHAR(50)
		
	DECLARE	@TransCount						INT					DECLARE	@ErrorMessage				VARCHAR(250)

	SELECT	@PropertyQuotationID			= ID							, @PropertyQuotationCode	= Code						,
			@PropertyQuotationStatusID		= PropertyQuotationStatusID		, @PropertyQuotationDate	= PropertyQuotationDate		,
			@DescriptionAr					= DescriptionAr					, @DescriptionEn			= DescriptionEn				,
			@CurrencyID						= CurrencyID					, @ExchangeRate				= ExchangeRate				,
			@AccountTypeID					= AccountTypeID					, @AccountCode				= AccountCode				,
			@AccountID						= AccountID						,
			@PropertyContractTypeID			= PropertyContractTypeID		, @PropertyID				= PropertyID				,
			@PropertyContractStartDate		= PropertyContractStartDate		, @PropertyContractEndDate	= PropertyContractEndDate	,
			@PropertyContractDurationID		= PropertyContractDurationID	, @OwnerContractID			= OwnerContractID			,
			@ServiceAfterTax_H				= ServiceNetTotalAfterTax		, @RentAfterTax_H			= RentAfterTax 				,
			@SalesAfterTax_H				= SalesAfterTax					, @NetTotalAfterTax_H		= NetTotalAfterTax	
		FROM REsPropertyQuotations
	WHERE ID = @ID

	IF @PropertyQuotationStatusID = 'Requested'
	BEGIN
		

		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN
									
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN
							
				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Vendor'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= VendPostingProfileID
					FROM VendTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Customer'
			BEGIN

				SELECT	@AccountNameAr				= DescriptionAr			,
						@AccountNameEn				= DescriptionEn			,
						@AccountPostingProfileID	= CustPostingProfileID
					FROM CustTable
				WHERE ID = @AccountID

			END

			ELSE IF @AccountTypeID = 'Employee'
			BEGIN
				
				SELECT	@AccountNameAr	= FullNameAr	,
						@AccountNameEn	= FullNameEn	,
						@EmpStatusID	= EmpStatusID	,
						@EmpCurrencyID	= CurrencyID
					FROM HrEmpTable
				WHERE ID = @AccountID

				IF @EmpStatusID <> 'On Duty'
				BEGIN
									
					SET @ErrorMessage = 'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @EmpCurrencyID <> @CurrencyID
				BEGIN
					
					SET @ErrorMessage = 'Employee Currency must be equal Currency '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Employee Currency must be equal Currency '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor' , 'Employee')
			BEGIN
							
				SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		END

		ELSE
		BEGIN
					
			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		IF @NetTotalAfterTax_H <> (@RentAfterTax_H + @SalesAfterTax_H + @ServiceAfterTax_H)
		BEGIN
			
			SET @ErrorMessage = 'Net Total After Tax is not Equal (Rent After Tax +  Sales After Tax + Service After Tax) '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'الإجمالي بعد الضريبة لا تساوي الايجار بعد الضريبة + البيع بعد الضريبة + الخدمات بعد الضريبة '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN
		END

		SET @MainCurrencyID			= DBO.Currency_GetMainCurrency(@CompanyID)
		SET @DescriptionEn_Contract = 'Property Contract for : ' +  @AccountNameEn
		SET @DescriptionAr_Contract = 'عقد عقاري ل : ' + @AccountNameAr

		INSERT INTO REsPropertyContracts
            (	CompanyID					, Code									, PropertyContractDate		, PropertyContractStatusID				,	 
				PropertyQuotationID			, PropertyContractTypeID				,
				AccountTypeID				, AccountCode							, AccountID					, TaxGroupID							, 
				OwnerContractID				, DescriptionEn							, DescriptionAr				, PropertyID							, 
				PropertyPriceID				, PropertyContractDurationID			, DurationNumber			, InstallmentNumber						, 
				PropertyContractStartDate	, PropertyContractEndDate				, CurrencyID				, ExchangeRate							, 
				MainCurrencyID				, RentBeforeDiscount					, RentDiscount				, RentAfterDiscount						, 
				RentTaxAmount				, RentAfterTax							, SalesBeforeDiscount		, SalesDiscount							, 
				SalesAfterDiscount			, SalesTaxAmount						, SalesAfterTax				, ServiceNetTotalBeforeDiscount			, 
				ServiceTotalDiscount		, ServiceNetTotalAfterDiscount			, ServiceTotalTax			, ServiceNetTotalAfterTax				, 
				AutoRenewContract			, PropertyManagement					, NetTotalBeforeDiscount	, DiscountTotal							, 
				NetTotalAfterDiscount		, TotalTax								, NetTotalAfterTax			, MainCurrencyRentAfterTax				, 
				MainCurrencySalesAfterTax	, MainCurrencyServiceNetTotalAfterTax	, LedgerVoucherID			,
				PropertyReceiveID			, PropertyDeliveryID					, PropertyContractClosingID	, PreviousContractID					, 
				RenewedContractID			, CreatedUser							, CreatedDate				,
				PropertyContractMainTypeID	, PostedUser							, PostedDate				, Note
			)
		SELECT  @CompanyID					, '****'								, GETDATE()					, 'Created'								, 
				@PropertyQuotationID		, PropertyContractTypeID				, 
				AccountTypeID				, AccountCode							, AccountID					, TaxGroupID							, 
				OwnerContractID				, DescriptionEn							, DescriptionAr				, PropertyID							,  
				PropertyPriceID				, PropertyContractDurationID			, DurationNumber			, InstallmentNumber						, 
				PropertyContractStartDate	, PropertyContractEndDate				, CurrencyID				, ExchangeRate							, 
                MainCurrencyID				, RentBeforeDiscount					, RentDiscount				, RentAfterDiscount						, 
				RentTaxAmount				, RentAfterTax							, SalesBeforeDiscount		, SalesDiscount							, 
				SalesAfterDiscount			, SalesTaxAmount						, SalesAfterTax				, ServiceNetTotalBeforeDiscount			, 
				ServiceTotalDiscount		, ServiceNetTotalAfterDiscount			, ServiceTotalTax			, ServiceNetTotalAfterTax				, 
				AutoRenewContract			, PropertyManagement					, NetTotalBeforeDiscount	, DiscountTotal							, 
                NetTotalAfterDiscount		, TotalTax								, NetTotalAfterTax			, MainCurrencyRentAfterTax				, 
				MainCurrencySalesAfterTax	, MainCurrencyServiceNetTotalAfterTax	, NULL						, 
				NULL						, NULL									, NULL						, NULL									, 
				NULL						, @UserID								, GETDATE()					, 
				PropertyContractMainTypeID	, NULL									, NULL						, Note
			FROM REsPropertyQuotations
		WHERE ID = @PropertyQuotationID

		SELECT @PropertyContractID = SCOPE_IDENTITY()

		IF @PropertyContractID IS NULL
		BEGIN
			
			SET @ErrorMessage = ' Property Contract transaction is not genereate '

			IF @LanguageID = 2
				SET @ErrorMessage = 'لم يتم انشاء حركة عقد عقارات '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		SET @TransCount = 0

		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyQuotationProperties
		WHERE PropertyQuotationID = @ID

		IF @TransCount > 0
		BEGIN

			INSERT INTO REsPropertyContractProperties
				(	CompanyID		, PropertyContractID	, OwnerContractID		, PropertyID	, 
					DescriptionEn	, DescriptionAr			, PropertyQuotationID
				)
			SELECT  CompanyID		, @PropertyContractID	, OwnerContractID		, PropertyID	, 
					DescriptionEn	, DescriptionAr			, @ID
				FROM REsPropertyQuotationProperties
			WHERE PropertyQuotationID = @ID

		END

		SET @TransCount = 0

		SELECT	@TransCount	= COUNT(ID)	
			FROM REsPropertyQuotationServices
		WHERE PropertyQuotationID = @ID

		IF @TransCount > 0
		BEGIN

			INSERT INTO REsPropertyContractServices
				(	CompanyID				, PropertyContractID	, PropertyQuotationID	, PropertyID					,
					PropertyServiceID		, DescriptionEn			, DescriptionAr			, 
					DurationID				, DurationNumber		, InstallmentNumber		,
					ServiceBeforeDiscount	, ServiceDiscount		, ServiceAfterDiscount	,
					TaxGroupID				, ServiceTaxAmount		, ServiceAfterTax		,
					CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyServiceAfterTax	,
					Note					)
			SELECT	CompanyID				, @PropertyContractID	, @PropertyQuotationID	, PropertyID					,
					PropertyServiceID		, DescriptionEn			, DescriptionAr			, 
					DurationID				, DurationNumber		, InstallmentNumber		,
					ServiceBeforeDiscount	, ServiceDiscount		, ServiceAfterDiscount	,
					TaxGroupID				, ServiceTaxAmount		, ServiceAfterTax		,
					CurrencyID				, ExchangeRate			, MainCurrencyID		, MainCurrencyServiceAfterTax	,
					'' 
				FROM REsPropertyQuotationServices
			WHERE PropertyQuotationID = @ID
				
		END

		EXECUTE REsPropertyContracts_Create NULL , @PropertyContractID , @CompanyID  , @UserID , @LanguageID
			
		SELECT @PropertyContractCode = Code
			FROM REsPropertyContracts
		WHERE ID = @PropertyContractID


		UPDATE REsPropertyContracts
			SET PropertyContractStatusID	= 'Fetched'			
		WHERE ID = @PropertyContractID

		UPDATE REsPropertyQuotations
			SET PropertyQuotationStatusID	= 'Approved'			,
				MainCurrencyID				= @MainCurrencyID		,
				ExchangeRate				= @ExchangeRate			,
				PropertyContractID			= @PropertyContractID	,
				PostedUser					= @UserID				,
				PostedDate					= GETDATE()				
		WHERE ID = @ID

		-- ### ### ### Update REsProperties ### ### ### 
		SET @TransCount = 0

		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyQuotationProperties
		WHERE PropertyQuotationID = @ID

		UPDATE REsProperties 
			SET PropertyStatusID		= 'Active' ,
				PropertyQuotationID		= Null 
		WHERE PropertyQuotationID		= @PropertyQuotationID
			AND PropertyStatusID			= 'Under Reserved'

		IF @TransCount > 0
		BEGIN
			DECLARE REsPropertyQuotationProperties CURSOR FOR 
				SELECT PropertyID 
					FROM REsPropertyQuotationProperties 
				WHERE PropertyQuotationID	= @ID
				
			OPEN REsPropertyQuotationProperties
			
			FETCH NEXT FROM REsPropertyQuotationProperties INTO @PropertyID_Trans 
			
			WHILE @@FETCH_STATUS = 0 
			BEGIN 

				UPDATE REsProperties 
					SET PropertyStatusID		= 'Reserved' ,
						PropertyQuotationID		= @PropertyQuotationID 
				WHERE ID = @PropertyID_Trans

				FETCH NEXT FROM REsPropertyQuotationProperties INTO @PropertyID_Trans 
			END 
			CLOSE REsPropertyQuotationProperties 
			DEALLOCATE REsPropertyQuotationProperties
		END
		ELSE
		BEGIN

			IF ISNULL(@PropertyID , 0) = 0
			BEGIN
				
				SET @ErrorMessage = ' Property ID IS NULL '

				IF @LanguageID = 2
					SET @ErrorMessage = ' معرف العقار فارغ ' 

				RAISERROR( @ErrorMessage , 18 , 1 )
				RETURN

			END	

			UPDATE REsProperties 
				SET PropertyStatusID		= 'Reserved' ,
					PropertyQuotationID		= @PropertyQuotationID 
			WHERE ID = @PropertyID
		END

		-- ### ### ### Update REsProperties ### ### ###

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Requested'

		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsPropertyQuotations_FirstApprove
-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @QuotationSeqID		INT					DECLARE @PropertyQuotationStatusID		VARCHAR(50)
	DECLARE @Code				VARCHAR(50)
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT  @Code						= Code						,
			@PropertyQuotationStatusID	= PropertyQuotationStatusID
		FROM REsPropertyQuotations
	WHERE ID = @ID

	IF @PropertyQuotationStatusID = 'Calculated'
	BEGIN

		UPDATE REsPropertyQuotations 
			SET PropertyQuotationStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN

		SET @ErrorMessage = 'Status Should Be Calculated'

		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون محسوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsPropertyQuotations_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyQuotationID			INT				DECLARE @QuotationSeqID			INT
	DECLARE @PropertyQuotationStatusID		VARCHAR(50)		DECLARE @Code					VARCHAR(50)		
				
	DECLARE @ErrorMessage					VARCHAR(250)

	SELECT  @PropertyQuotationID		= ID						,
			@Code						= Code						,
			@PropertyQuotationStatusID	= PropertyQuotationStatusID	
		FROM REsPropertyQuotations
	WHERE ID = @ID

	IF @PropertyQuotationStatusID IN ('Created' , 'Fetched' , 'Calculated')
	BEGIN
		
		DELETE FROM REsPropertyQuotationServices
			WHERE PropertyQuotationID = @ID

		UPDATE REsPropertyQuotations 
			SET PropertyQuotationStatusID	= 'Rejected'	,
				PostedDate					= GETDATE()		,
				PostedUser					= @UserID
		WHERE ID = @ID

		UPDATE REsProperties 
			SET PropertyStatusID		= 'Active' ,
				PropertyQuotationID		= Null 
		WHERE PropertyQuotationID		= @ID

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status Should Be Created or Fetched or Calculated'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأةاو مجلوبة او محسوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyQuotations_ReturnBeginStep
-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @QuotationSeqID		INT					DECLARE @PropertyQuotationStatusID		VARCHAR(50)								
	DECLARE @Code				VARCHAR(50)					
	DECLARE @ErrorMessage		VARCHAR(250)

	SELECT  @Code						= Code				,
			@PropertyQuotationStatusID	= PropertyQuotationStatusID	
		FROM REsPropertyQuotations
	WHERE ID = @ID

	IF @PropertyQuotationStatusID = 'Requested'
	BEGIN
					
		UPDATE REsPropertyQuotations 
			SET @PropertyQuotationStatusID = 'Calculated'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyQuotations_Validate
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyQuotations_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @PropertyQuotationID			INT
	DECLARE @PropertyQuotationSeqID			INT					DECLARE @PropertyQuotationStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)			DECLARE @PropertyQuotationDate			DATE
	DECLARE @PropertyID						INT					DECLARE @PropertyID_Trans				INT
	DECLARE	@OwnerContractID				INT					DECLARE @PropertyContractTypeID			VARCHAR(50)
	DECLARE @PropertyContractDurationID		VARCHAR(50)			
	
	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID						INT

	DECLARE	@CurrencyID						VARCHAR(4)			DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE	@ExchangeRate					DECIMAL(18,6)

	DECLARE @NetTotalAfterTax_H				DECIMAL(18,6)
	DECLARE @NetTotalAfterTax_S				DECIMAL(18,6)		DECLARE @ServiceAfterTax_H				DECIMAL(18,6)
	DECLARE @RentAfterTax_H					DECIMAL(18,6)		DECLARE @SalesAfterTax_H				DECIMAL(18,6)
	
	DECLARE	@TransCount						INT					DECLARE	@ErrorMessage					VARCHAR(250)	

	SELECT  @PropertyQuotationID				= ID										, @Code							= Code								,
			@PropertyQuotationStatusID			= PropertyQuotationStatusID					, @PropertyQuotationDate		= PropertyQuotationDate				,
			@AccountTypeID						= AccountTypeID								, @AccountCode					= AccountCode						,
			@AccountID							= AccountID									, @CurrencyID					= CurrencyID						,
			@PropertyContractDurationID			= PropertyContractDurationID				, @PropertyID					= PropertyID						,
			@OwnerContractID					= OwnerContractID							, @PropertyContractTypeID		= PropertyContractTypeID			,
			@ServiceAfterTax_H					= ISNULL( ServiceNetTotalAfterTax , 0)		, @RentAfterTax_H				= ISNULL( RentAfterTax , 0)			,
			@SalesAfterTax_H					= ISNULL( SalesAfterTax , 0)				, @NetTotalAfterTax_H			= ISNULL( NetTotalAfterTax , 0)		
		FROM REsPropertyQuotations
	WHERE ID = @ID

	IF @PropertyQuotationStatusID = 'Requested'
	BEGIN
		
		IF @AccountTypeID IS NOT NULL 
		BEGIN
			
			IF @AccountCode IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Account Code is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Account ID is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'رقم الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor' , 'Employee')
			BEGIN
							
				SET @ErrorMessage = 'Account Type must be Customer , Vendor or Employee'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين او موظفين'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @AccountTypeID = 'Employee'
			BEGIN
				IF (SELECT EmpStatusID FROM HrEmpTable WHERE ID = @AccountID) <> 'On Duty'
				BEGIN
									
					SET @ErrorMessage = 'Employee Status Must Be On Duty'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'حالة الموظف يجب ان تكون في الخدمة'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF (SELECT CurrencyID FROM HrEmpTable WHERE ID = @AccountID) <> @CurrencyID
				BEGIN
					
					SET @ErrorMessage = 'Employee Currency must be equal Currency '
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'Employee Currency must be equal Currency '

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END

		END

		ELSE
		BEGIN
					
			SET @ErrorMessage = 'Account type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع الحساب غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyQuotationProperties
		WHERE PropertyQuotationID = @ID

		IF @TransCount = 0 AND ISNULL(@PropertyID, 0) = 0
		BEGIN
			
			SET @ErrorMessage = ' Property ID IS NULL '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معرف العقار فارغ ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyQuotationServices
		WHERE PropertyQuotationID			= @ID
		  AND @PropertyContractDurationID	= 'Day'
		  AND DurationID					IN ('Month' , 'Year' )
		 
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'The duration of services should be only days '

			IF @LanguageID = 2
				SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات ايام فقط ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		SET @TransCount = 0

		SELECT	@TransCount		= COUNT(ID)	
			FROM REsPropertyQuotationServices
		WHERE PropertyQuotationID			= @ID
		  AND @PropertyContractDurationID	= 'Month'
		  AND DurationID					= 'Year'
		 
		IF @TransCount > 0
		BEGIN
			
			SET @ErrorMessage = 'The duration of services should be for months or days only '
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'يجب ان تكون المدة في الخدمات اشهر او ايام فقط ' 

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

		IF @NetTotalAfterTax_H <> ( @RentAfterTax_H + @SalesAfterTax_H + @ServiceAfterTax_H)
		BEGIN
			
			SET @ErrorMessage = 'Net Total After Tax is not Equal (Rent After Tax +  Sales After Tax + Service After Tax) '

			IF @LanguageID = 2
				SET @ErrorMessage = 'الإجمالي بعد الضريبة لا تساوي الايجار بعد الضريبة + البيع بعد الضريبة + الخدمات بعد الضريبة '

			RAISERROR( @ErrorMessage , 18 , 1 )
			RETURN

		END

	END

	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requested'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsPropertyReceive_Cancel






-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceive_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsPropertyReceive_Clear

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2019,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyReceive_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyReceiveSeqID			INT						DECLARE @PropertyReceiveStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyReceiveDate			DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code							= Code							,
			@PropertyReceiveStatusID		= PropertyReceiveStatusID		,
			@PropertyReceiveDate			= PropertyReceiveDate			,
			@CurrencyID						= CurrencyID	
		FROM REsPropertyReceive
	WHERE ID = @ID

	IF @PropertyReceiveStatusID = 'Fetched'
	BEGIN
		
		DELETE FROM REsPropertyReceiveCustody
			WHERE PropertyReceiveID = @ID

		UPDATE REsPropertyReceive
			SET PropertyReceiveStatusID = 'Created'	,
				PenaltyAmount			= 0
		WHERE ID = @ID

	END	
	ELSE
	BEGIN
				
		SET @ErrorMessage = ' Status Should Be Fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون جلب' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


























-- SQL_STORED_PROCEDURE REsPropertyReceive_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceive_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyReceiveID				INT	
	DECLARE @PropertyReceiveSeqID			INT						DECLARE @PropertyReceiveStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyReceiveDate			DATE
	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)			DECLARE	@AccountNameEn					VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT						DECLARE	@PaymentTermID					INT

	DECLARE	@PropertyContractID				INT	

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT

	DECLARE	@PenaltyAmount					DECIMAL(18,6)

	DECLARE @ReceiptAmount					DECIMAL(18,6)			DECLARE @MainCurrencyReceiptAmount		DECIMAL(18,6)
	DECLARE @ReceiptAmount_Validation		DECIMAL(18,6)

	DECLARE @ReceiptMethodID				INT						DECLARE	@ReceiptMethodTypeID			VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID			VARCHAR(50)				DECLARE	@ReceiptAccountCode				VARCHAR(50)
	DECLARE @ReceiptAccountID				INT

	DECLARE	@TransID						INT	
	DECLARE	@TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT	@PropertyReceiveID			= ID						, @Code							= Code						, 
			@PropertyReceiveDate		= PropertyReceiveDate		, @PropertyReceiveStatusID		= PropertyReceiveStatusID	, 
			@AccountTypeID				= AccountTypeID				, @AccountCode					= AccountCode				,
			@AccountID					= AccountID					,
			@PaymentTermID				= PaymentTermID				,
			@ReceiptAmount				= ReceiptAmount				, @PropertyContractID			= PropertyContractID		,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, @CurrencyID					= CurrencyID
		FROM REsPropertyReceive
	WHERE ID = @ID

	IF @PropertyReceiveStatusID = 'Created'
	BEGIN

		IF @Code = '****'
		BEGIN

			SELECT @PropertyReceiveSeqID	= PropertyReceiveSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @PropertyReceiveSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Property Receive Sequence Is Not Defined In The Real State Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل استلام العقار غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END

			EXECUTE SysSequences_GenerateSequence	@PropertyReceiveSeqID	, 
													@CompanyID				, @PropertyReceiveDate	, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsPropertyReceive
				SET Code = @Code
			WHERE ID = @ID
		
		END

		--############# Currency #################
		BEGIN
		
			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
			IF @CurrencyID IS NULL
			BEGIN
							
				SET @ErrorMessage = ' Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' لاتوجد عملة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyID IS NULL
			BEGIN
							
				SET @ErrorMessage = ' Main Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @PropertyReceiveDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
							
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			UPDATE REsPropertyReceive
				SET CurrencyID			= @CurrencyID		,
					MainCurrencyID		= @MainCurrencyID	,
					ExchangeRate		= @ExchangeRate		
			WHERE ID = @ID

		END
		--############# Currency #################

		EXECUTE REsPropertyReceive_Fetch @MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END	

	SET @TransCount	= 0

	SELECT @TransCount	= COUNT(ID)
		FROM REsPropertyReceiveCustody
	WHERE PropertyReceiveID = @ID

	IF @TransCount > 0
	BEGIN
		
		SET @PenaltyAmount = 0

		SELECT @PenaltyAmount = ISNULL(SUM(PenaltyAmount) , 0)
			FROM REsPropertyReceiveCustody
		WHERE PropertyReceiveID = @ID

		SET @PenaltyAmount = DBO.Currency_GetRoundedValue(@PenaltyAmount, @CurrencyID, -1)

		UPDATE REsPropertyReceive
			SET PenaltyAmount = @PenaltyAmount
		WHERE ID = @ID

	END

	-- ### #### ##### Receipts ### #### ##### START
	BEGIN
			
		SET @TransCount	= 0

		SELECT @TransCount	= COUNT(ID)
			FROM REsPropertyReceiveReceipts
		WHERE PropertyReceiveID = @ID

		IF ISNULL(@TransCount , 0) = 0 
		AND (@ReceiptMethodID			IS NOT NULL
			OR @ReceiptMethodTypeID		IS NOT NULL
			OR @ReceiptAccountTypeID	IS NOT NULL
			OR @ReceiptAccountCode		IS NOT NULL
			OR @ReceiptAccountID		IS NOT NULL
			OR @ReceiptAmount			> 0			)
		BEGIN
				
			IF @ReceiptMethodID				IS NULL 
				OR @ReceiptMethodTypeID		IS NULL
				OR @ReceiptAccountTypeID	IS NULL
				OR @ReceiptAccountCode		IS NULL
				OR @ReceiptAccountID		IS NULL
				OR @ReceiptAmount			<= 0
			BEGIN

				SET @ErrorMessage	= ' Please enter the Receipt Method information and Receipt Amount'
				
				IF @LanguageID = 2
					SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام ومبلغ الاستلام'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
				
			SET @MainCurrencyReceiptAmount	= @ReceiptAmount * @ExchangeRate
		
		END
		ELSE IF @TransCount > 0
		BEGIN
			
			IF @ReceiptMethodID				IS NOT NULL 
				OR @ReceiptMethodTypeID		IS NOT NULL
				OR @ReceiptAccountTypeID	IS NOT NULL
				OR @ReceiptAccountCode		IS NOT NULL
				OR @ReceiptAccountID		IS NOT NULL
			BEGIN

				SET @ErrorMessage	= ' Please enter the Receipt Method in the main or in multi Receipt '
				
				IF @LanguageID = 2
					SET @ErrorMessage	= ' يرجى إدخال طريقة الاستلام بالرئيسية أو المتعددة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ReceiptAmount				= 0
			SET @MainCurrencyReceiptAmount	= 0

			UPDATE REsPropertyReceiveReceipts
				SET CurrencyID					= @CurrencyID					,
					MainCurrencyID				= @MainCurrencyID				,
					ExchangeRate				= @ExchangeRate					,
					MainCurrencyReceiptAmount	= ReceiptAmount * @ExchangeRate
			WHERE PropertyReceiveID = @ID

			UPDATE REsPropertyReceiveReceipts
				SET	MainCurrencyReceiptAmount = DBO.Currency_GetRoundedValue(MainCurrencyReceiptAmount, @MainCurrencyID, -1)
			WHERE PropertyReceiveID = @ID

			DECLARE REsPropertyReceiveReceipts CURSOR FOR  
				SELECT ID
					FROM REsPropertyReceiveReceipts
						WHERE PropertyReceiveID = @ID

			OPEN REsPropertyReceiveReceipts

			FETCH NEXT FROM REsPropertyReceiveReceipts INTO @TransID

			WHILE @@FETCH_STATUS = 0   
			BEGIN
			
				EXECUTE REsPropertyReceiveReceipts_Create @MenuID , @TransID , @CompanyID , @UserID , @LanguageID
			
				FETCH NEXT FROM REsPropertyReceiveReceipts INTO @TransID
			
			END

			CLOSE REsPropertyReceiveReceipts   
			DEALLOCATE REsPropertyReceiveReceipts

			SELECT	@ReceiptAmount				= SUM(ReceiptAmount)	,
					@MainCurrencyReceiptAmount	= SUM(MainCurrencyReceiptAmount)
				FROM REsPropertyReceiveReceipts
			WHERE PropertyReceiveID = @ID

			SET @ReceiptAmount				= ISNULL(@ReceiptAmount				, 0)
			SET @MainCurrencyReceiptAmount	= ISNULL(@MainCurrencyReceiptAmount , 0)
			
			SET @ReceiptMethodID		= NULL
			SET @ReceiptMethodTypeID	= NULL
			SET @ReceiptAccountTypeID	= NULL
			SET @ReceiptAccountID		= NULL
			SET @ReceiptAccountCode		= NULL
		
		END

	END
	-- ### #### ##### Receipts ### #### ##### END

END



-- SQL_STORED_PROCEDURE REsPropertyReceive_Delete


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsPropertyReceive_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsPropertyReceive_Fetch


-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceive_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyReceiveID				INT					DECLARE @Code							VARCHAR(50)
	DECLARE @PropertyReceiveStatusID		VARCHAR(50)			DECLARE @PropertyReceiveDate			DATE
	DECLARE @PropertyContractID				INT					DECLARE @PropertyDeliveryID				INT

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate					INT
	
	DECLARE	@TransCount						INT
	DECLARE	@ErrorMessage					VARCHAR(250)	

	SELECT	@PropertyReceiveID				= ID							,  
			@Code							= Code							,
			@PropertyReceiveStatusID		= PropertyReceiveStatusID		,
			@PropertyReceiveDate			= PropertyReceiveDate			,
			@PropertyContractID				= PropertyContractID			,
			@CurrencyID						= CurrencyID	
		FROM REsPropertyReceive
	WHERE ID = @ID

	IF @PropertyContractID IS NULL
	BEGIN
		
		SET @ErrorMessage = ' Property Contract ID IS NULL '
		
		IF @LanguageID = 2
			SET @ErrorMessage = ' معرف عقد العقار فارغ ' 

		RAISERROR( @ErrorMessage , 18 , 1 )
		RETURN

	END	

	SELECT @PropertyDeliveryID = PropertyDeliveryID
		FROM REsPropertyContracts
	WHERE ID = @PropertyContractID
	
	IF @PropertyReceiveStatusID = 'Created'
	BEGIN

		IF @PropertyDeliveryID IS NOT NULL
		BEGIN

			INSERT INTO REsPropertyReceiveCustody
                (	CompanyID				, PropertyReceiveID			, 
					PropertyDeliveryID		, PropertyDeliveryCustodyID	, PropertyID		, 
					PropertyCustodyTypeID	, PropertyCustodyStatusID	, DescriptionEn		, DescriptionAr	, 
					PropertyCustodyAmount	, InsuranceAmount			, PenaltyAmount		,
					CurrencyID				, ExchangeRate				, MainCurrencyID	, Note
				)
			SELECT	CompanyID				, @ID						, 
					PropertyDeliveryID		, ID						, PropertyID		, 
					PropertyCustodyTypeID	, PropertyCustodyStatusID	, DescriptionEn		, DescriptionAr	, 
					PropertyCustodyAmount	, InsuranceAmount			, 0					,
					CurrencyID				, ExchangeRate				, MainCurrencyID	, Note
				FROM REsPropertyDeliveryCustody
			WHERE PropertyDeliveryID = @PropertyDeliveryID

		END

		UPDATE REsPropertyReceive
			SET	PropertyReceiveStatusID = 'Fetched' 
		WHERE ID = @ID

	END
	ELSE
	BEGIN
				
		SET @ErrorMessage = ' Status Should Be Created' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون منشأة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsPropertyReceive_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceive_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyReceiveID				INT						DECLARE @PropertyReceiveStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @PropertyReceiveDate			DATE
	DECLARE @PropertyContractID				INT						DECLARE	@CustID							INT
	DECLARE @PropertyContractClosingID		INT

	DECLARE @AccountTypeID					VARCHAR(50)				DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)			DECLARE	@AccountNameEn					VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT						DECLARE	@PaymentTermID					INT

	DECLARE	@PenaltyAmount					DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)				DECLARE @MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate					INT

	DECLARE	@TransCount						INT						DECLARE	@ErrorMessage					VARCHAR(250)

	SELECT	@PropertyReceiveID			= ID						, @Code							= Code						,
			@PropertyReceiveStatusID	= PropertyReceiveStatusID	, @PropertyReceiveDate			= PropertyReceiveDate		,
			@PropertyContractID			= PropertyContractID		, @PropertyContractClosingID	= PropertyContractClosingID	,
			@AccountTypeID				= AccountTypeID				, @AccountCode					= AccountCode				,
			@AccountID					= AccountID					,
			@CurrencyID					= CurrencyID				, @PenaltyAmount				= ISNULL(PenaltyAmount ,0)
		FROM REsPropertyReceive
	WHERE ID = @ID

	IF @PropertyReceiveStatusID = 'Requsted'
	BEGIN
		
		IF ISNULL(@PenaltyAmount ,0) > 0
		BEGIN
						
			SET @ErrorMessage = 'Under Development'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'تحت التطوير'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		-- اضافة قيد اذا وجد قيمة الجزاء
		-- بالاضافة الى الاستلام المبلغ من نفس الشاشة 
		
		-- Update REsPropertyContractClosing
		IF @PropertyContractClosingID IS NOT NULL
		BEGIN

			UPDATE REsPropertyContractClosing
				SET PropertyContractClosingStatusID = 'Received'
			WHERE ID = @PropertyContractClosingID
		END
		ELSE
		BEGIN
			
			SET @TransCount		= 0

			SELECT @TransCount = COUNT(ID)	
				FROM REsPropertyContractClosing
			WHERE PropertyContractID				= @PropertyContractID
			  AND PropertyContractClosingStatusID	NOT IN ('Rejected','Approved','Posted','Fully Paid','Partially Paid') 

			IF @TransCount = 1
			BEGIN
				
				SELECT @PropertyContractClosingID = ID
					FROM REsPropertyContractClosing
				WHERE PropertyContractID				= @PropertyContractID
				  AND PropertyContractClosingStatusID	NOT IN ('Rejected','Approved','Posted','Fully Paid','Partially Paid')

				UPDATE REsPropertyContractClosing
					SET PropertyContractClosingStatusID = 'Received'
				WHERE ID = @PropertyContractClosingID

			END

		END

		-- Update REsPropertyContracts
		UPDATE REsPropertyContracts
			SET PropertyReceiveID = @PropertyReceiveID	
		WHERE ID = @PropertyContractID

		-- Update REsPropertyReceive
		UPDATE REsPropertyReceive
			SET PropertyReceiveStatusID		= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()		
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requsted'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END


-- SQL_STORED_PROCEDURE REsPropertyReceive_FirstApprove

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceive_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
		
	DECLARE @PropertyReceiveStatusID			VARCHAR(250)			DECLARE @PropertyContractID						INT	

	DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyReceiveStatusID	= PropertyReceiveStatusID	,
			@PropertyContractID			= PropertyContractID
		FROM REsPropertyReceive 
	WHERE ID = @ID

	IF @PropertyReceiveStatusID = 'Fetched'
	BEGIN
		
		UPDATE REsPropertyReceive 
			SET PropertyReceiveStatusID = 'Requsted'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Fetched'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون جلب' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE REsPropertyReceive_Reject


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceive_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @PropertyReceiveStatusID			VARCHAR(250)			DECLARE @PropertyContractID						INT	

	DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyReceiveStatusID	= PropertyReceiveStatusID	,
			@PropertyContractID			= PropertyContractID
		FROM REsPropertyReceive 
	WHERE ID = @ID

	IF @PropertyReceiveStatusID = 'Created'
	BEGIN
		
		UPDATE REsPropertyReceive 
			SET PropertyReceiveStatusID = 'Rejected'	,
				PostedDate				= GETDATE()		,
				PostedUser				= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status Should Be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsPropertyReceive_ReturnBeginStep

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceive_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
		
	DECLARE @PropertyReceiveStatusID			VARCHAR(250)			DECLARE @PropertyContractID						INT	

	DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyReceiveStatusID	= PropertyReceiveStatusID	,
			@PropertyContractID			= PropertyContractID
		FROM REsPropertyReceive 
	WHERE ID = @ID

	IF @PropertyReceiveStatusID = 'Requsted'
	BEGIN
		
		UPDATE REsPropertyReceive 
			SET PropertyReceiveStatusID = 'Fetched'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requsted'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون مطلوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	
END


-- SQL_STORED_PROCEDURE REsPropertyReceive_Validate

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceive_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE	@Code					VARCHAR(250)
	
END


-- SQL_STORED_PROCEDURE REsPropertyReceiveReceipts_Create

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsPropertyReceiveReceipts_Create] 
	 @MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@PropertyReceiveID				INT						
	DECLARE	@ReceiptAmount					DECIMAL(18,6)			DECLARE	@MainCurrencyReceiptAmount		DECIMAL(18,6)
	DECLARE	@ReceiptMethodID				INT
	
	DECLARE	@CurrencyID						VARCHAR(4)				DECLARE	@MainCurrencyID					VARCHAR(4)
	DECLARE @ExchangeRate					DECIMAL(18,6)

	DECLARE @ErrorMessage					VARCHAR(250)
	
	SELECT	@PropertyReceiveID		= PropertyReceiveID		,
			@ReceiptAmount			= ReceiptAmount			, @CurrencyID		= CurrencyID	,
			@ReceiptMethodID		= ReceiptMethodID		, @ExchangeRate		= ExchangeRate
		FROM REsPropertyReceiveReceipts
	WHERE ID = @ID
	
	SET @MainCurrencyReceiptAmount = @ReceiptAmount * @ExchangeRate

	--IF ABS(@MainCurrencyReceiptAmount)		< 0.001 SET @MainCurrencyReceiptAmount = 0
	--SET	@MainCurrencyReceiptAmount			= CAST (@MainCurrencyReceiptAmount AS DECIMAL(18,2))
	SET @MainCurrencyReceiptAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyReceiptAmount, @MainCurrencyID, -1)

			
	UPDATE REsPropertyReceiveReceipts
		SET @MainCurrencyReceiptAmount = @MainCurrencyReceiptAmount			
	WHERE ID = @ID

END



-- SQL_STORED_PROCEDURE REsPropertyReceiveReceipts_CreateVoucher


CREATE PROCEDURE[dbo].[REsPropertyReceiveReceipts_CreateVoucher]
	@MenuID INT , @ID INT , @ID_Journal INT , @VoucherID VARCHAR(50) , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PropertyReceiveID					INT					DECLARE	@PropertyReceiveCode					VARCHAR(50)
	DECLARE	@PropertyReceiveDate				DATE				DECLARE	@CustID								INT
	DECLARE @AccountID							INT

	DECLARE @CurrencyID							VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @ReceiptAmount						DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	
	DECLARE @ReceiptMethodID					INT					DECLARE	@ReceiptMethodTypeID				VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT					DECLARE @ReceiptCompanyID					INT
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE				DECLARE	@ReceiptChequeID					INT

	DECLARE	@EmpID								INT

	DECLARE @ID_Journal_Trans					INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			
	
	DECLARE @DescriptionEn						VARCHAR(250)		DECLARE @DescriptionAr						VARCHAR(250)
	
	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@DimensionTransID_IN				INT					DECLARE @TransCompanyID						INT
	
	DECLARE @ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID				INT
	
	DECLARE @TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyReceiveID			= PropertyReceiveID			, 
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr				,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate				,
			@MainCurrencyID				= MainCurrencyID			, 
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM REsPropertyReceiveReceipts
	WHERE ID = @ID

	SELECT	@PropertyReceiveDate	= PropertyReceiveDate	,
			@AccountID				= AccountID				,
			@PropertyReceiveCode	= Code
		FROM REsPropertyReceive
	WHERE ID = @PropertyReceiveID

	SET @ReferenceTableName		= 'REsPropertyReceiveReceipts'
	SET @ReferenceTableRecordID	= @ID
	
	SET @DescriptionEn	= 'Direct Receipt from Property Receive : '	+ @PropertyReceiveCode	
								+ ', In : '		+ CONVERT( VARCHAR(30) , @PropertyReceiveDate) + ' : ' + ISNULL(@DescriptionEn , '')
	SET @DescriptionAr	= 'الاستلام المباشر من استلام العقار رقم : '	+ @PropertyReceiveCode	
								+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @PropertyReceiveDate) + ' : ' + ISNULL(@DescriptionAr , '')
	
	IF ISNULL(@ReceiptAmount , 0) <= 0
	BEGIN
				
		SET @ErrorMessage = 'Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
	BEGIN
				
		SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
	-- ### ### Receipt Method Type ### ### START
	IF @ReceiptMethodID IS NULL
	BEGIN
			
		
		SET @ErrorMessage =  'Receipt Method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'طريقة الاستلام غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	ELSE IF @ReceiptMethodTypeID IS NOT NULL 
	BEGIN
				
		IF @ReceiptAccountTypeID IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Receipt Account Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ReceiptAccountCode IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account Code is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ReceiptAccountID IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		SET @ReceiptCompanyID = @CompanyID

		IF @ReceiptMethodTypeID = 'Cheque'
		BEGIN
						
			IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
			BEGIN
				
				SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN
			END

			IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Cashier' , 'Bank')
			BEGIN
								
				SET @ErrorMessage =  ' When Method Type is Cheque the Receipt Account Type must be Ledger, Cashier OR Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام شيك يجب ان يكون نوع حساب الاستلام هو حسابات، كاشير او بنك'
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END
					
		END
				
		ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
			(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
		BEGIN
						
			SET @ErrorMessage =  ' Cheque Details must be empty' 										
			
			IF @LanguageID = 2
				SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		ELSE IF @ReceiptMethodTypeID = 'Cash'
		BEGIN
									
			IF @ReceiptAccountTypeID <> 'Cashier'
			BEGIN

				IF @LanguageID = 1
					SET @ErrorMessage =  ' When Method Type is Cash the Receipt Account Type must be Cashier'
				ELSE IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			SET @CashierStatusID		= NULL
			SET @CashierMangaedByUser	= NULL
			SET @CashierEmpID			= NULL

			SELECT	@CashierStatusID		= StatusID		,
					@CashierMangaedByUser	= MangaedByUser
				FROM Cashiers
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CashierStatusID , '-') <> 'Active'
			BEGIN
							
				SET @ErrorMessage = 'Cashier must be Active'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @CashierMangaedByUser IS NOT NULL
			BEGIN

				SELECT @CashierEmpID = ID
					FROM HrEmpTable 
				WHERE UserID		= @CashierMangaedByUser
					AND EmpStatusID	= 'On Duty'

				IF @CashierEmpID IS NULL
				BEGIN
										
					SET @ErrorMessage = 'Cashier id is not belong to any employee'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'
						
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			ELSE
			BEGIN
							
				SET @ErrorMessage = 'Cashier managed by user is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID = 'Custody' 
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Custody'
			BEGIN
								
				SET @ErrorMessage =  ' When Method Type is Custody the Receipt Account Type must be Custody'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			SELECT	@CustodyStatusID	= CustodyStatusID	,
					@EmpID				= EmpID
				FROM CashCustodyTable
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
			BEGIN
							
				SET @ErrorMessage = 'Custody must be Paid'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
				
		ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Bank'
			BEGIN
				
				SET @ErrorMessage =  ' When Method Type is Bank Transfeer or e-Receipt the Receipt Account Type must be Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي ااو دفع الكتروني يجب ان يكون نوع حساب الاستلام هو بنك'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @ReceiptCompanyID = BankCompanyID
				FROM BankTable
			WHERE ID = @ReceiptAccountID

		END
				
		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN
							
				SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END

		END
				
		ELSE
		BEGIN
						
			SET @ErrorMessage = 'Receipt method is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
				
		END
			
	END
			
	ELSE
	BEGIN
		
		SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Method Type ### ### END

	-- ### ### Receipt Account Type ### ### START
	IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' )
	BEGIN
				
		SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Account Type ### ### END
				
	SET @DimensionTransID_IN = NULL


	EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
														@ID_Journal_Trans		OUTPUT	, 0										,
														@ReceiptAccountTypeID			, @ReceiptAccountID						,
														@ReceiptAmount					, 0										,  
														@MainCurrencyReceiptAmount		, 0										,
														@CurrencyID						, @ExchangeRate							,
														NULL							, NULL									,
														NULL							, 
														@DescriptionEn					, @DescriptionAr						, 
														NULL							, NULL									, 
														NULL							, NULL									, 
														NULL							,
														NULL							, NULL									, 
														NULL							,
														0								, 0										,
														@DimensionTransID_IN			, 
														NULL							, NULL									,
														NULL							, NULL									, 
														NULL							, NULL									,
														NULL							, NULL									,
														NULL							,
														@ReferenceTableName				, @ReferenceTableRecordID				,
														''								,
														@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
														@ReceiptCompanyID				, @UserID								,
														@LanguageID						, @ErrorMessage					OUTPUT
	IF ISNULL(@LedgerAccountID_OUT , 0) = 0
	BEGIN
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END



-- SQL_STORED_PROCEDURE REsPropertyReceiveReceipts_FinalApprove


CREATE PROCEDURE[dbo].[REsPropertyReceiveReceipts_FinalApprove]
	@MenuID INT , @ID INT , @ID_Journal INT , @VoucherID VARCHAR(50) , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE @PropertyReceiveID					INT					DECLARE	@PropertyReceiveCode				VARCHAR(50)
	DECLARE	@PropertyReceiveDate				DATE				DECLARE	@CustID								INT

	DECLARE @CurrencyID							VARCHAR(4)			DECLARE	@ExchangeRate						DECIMAL(18,6)
	DECLARE @ReceiptAmount						DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)
	
	DECLARE @ReceiptMethodID					INT					DECLARE	@ReceiptMethodTypeID				VARCHAR(50)
	DECLARE	@ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT					DECLARE @ReceiptCompanyID					INT
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE				DECLARE	@ReceiptChequeID					INT

	DECLARE	@EmpID								INT

	DECLARE @ID_Journal_Trans					INT
	DECLARE	@MainCurrencyID						VARCHAR(4)			
	
	DECLARE @DescriptionEn						VARCHAR(250)		DECLARE @DescriptionAr						VARCHAR(250)
	
	DECLARE @LedgerAccountID_OUT				INT					DECLARE @OffsetLedgerAccountID_OUT			INT
	
	DECLARE	@DimensionTransID_IN				INT					DECLARE @TransCompanyID						INT
	
	DECLARE @ReferenceTableName					VARCHAR(250)		DECLARE @ReferenceTableRecordID				INT
	
	DECLARE @TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)
	
	SELECT	@PropertyReceiveID			= PropertyReceiveID			,
			@DescriptionEn				= DescriptionEn				, @DescriptionAr				= DescriptionAr				,
			@CurrencyID					= CurrencyID				, @ExchangeRate					= ExchangeRate				,
			@MainCurrencyID				= MainCurrencyID			, 
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM REsPropertyReceiveReceipts
	WHERE ID = @ID

	SELECT	@PropertyReceiveDate	= PropertyReceiveDate	,
			@CustID					= AccountID				,
			@PropertyReceiveCode	= Code
		FROM REsPropertyReceive
	WHERE ID = @PropertyReceiveID

	SET @ReferenceTableName		= 'REsPropertyReceiveReceipts'
	SET @ReferenceTableRecordID	= @ID
	
	SET @DescriptionEn	= 'Direct Receipt from Property Receive : '		+ @PropertyReceiveCode	
							+ ', In : '		+ CONVERT( VARCHAR(30) , @PropertyReceiveDate) + ' : ' + ISNULL(@DescriptionEn , '')
	SET @DescriptionAr	= 'الاستلام المباشر من استلام العقار رقم : '	+ @PropertyReceiveCode	
							+ ', بتاريخ : '	+ CONVERT( VARCHAR(30) , @PropertyReceiveDate) + ' : ' + ISNULL(@DescriptionAr , '')
	
	IF ISNULL(@ReceiptAmount , 0) <= 0
	BEGIN
				
		SET @ErrorMessage = 'Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
	BEGIN
				
		SET @ErrorMessage = 'Main Currency Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام بالعمله الرئيسيه صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
	-- ### ### Receipt Method Type ### ### START
	IF @ReceiptMethodID IS NULL
	BEGIN
				
		SET @ErrorMessage =  'Receipt Method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'طريقة الاستلام غير معرف'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	ELSE IF @ReceiptMethodTypeID IS NOT NULL 
	BEGIN
				
		IF @ReceiptAccountTypeID IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ReceiptAccountCode IS NULL
		BEGIN
				
			SET @ErrorMessage = 'Receipt Account Code is not defined'

			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		ELSE IF @ReceiptAccountID IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		SET @ReceiptCompanyID = @CompanyID

		IF @ReceiptMethodTypeID = 'Cheque'
		BEGIN
						
			IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
			BEGIN
				
				SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Cashier' , 'Bank')
			BEGIN
								
				SET @ErrorMessage =  ' When Method Type is Cheque the Receipt Account Type must be Ledger, Cashier OR Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام شيك يجب ان يكون نوع حساب الاستلام هو حسابات، كاشير او بنك'
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END
					
		END
				
		ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
			(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
		BEGIN
						
			SET @ErrorMessage =  ' Cheque Details must be empty' 										
			
			IF @LanguageID = 2
				SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
				
		ELSE IF @ReceiptMethodTypeID = 'Cash'
		BEGIN
									
			IF @ReceiptAccountTypeID <> 'Cashier'
			BEGIN
							
				SET @ErrorMessage =  ' When Method Type is Cash the Receipt Account Type must be Cashier'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			SET @CashierStatusID		= NULL
			SET @CashierMangaedByUser	= NULL
			SET @CashierEmpID			= NULL

			SELECT	@CashierStatusID		= StatusID		,
					@CashierMangaedByUser	= MangaedByUser
				FROM Cashiers
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CashierStatusID , '-') <> 'Active'
			BEGIN
							
				SET @ErrorMessage = 'Cashier must be Active'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			IF @CashierMangaedByUser IS NOT NULL
			BEGIN

				SELECT @CashierEmpID = ID
					FROM HrEmpTable 
				WHERE UserID		= @CashierMangaedByUser
					AND EmpStatusID	= 'On Duty'

				IF @CashierEmpID IS NULL
				BEGIN
									
					SET @ErrorMessage = 'Cashier id is not belong to any employee'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'
						
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			ELSE
			BEGIN

				
				SET @ErrorMessage = 'Cashier managed by user is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID = 'Custody' 
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Custody'
			BEGIN
								
				SET @ErrorMessage =  ' When Method Type is Custody the Receipt Account Type must be Custody'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
					
			SELECT	@CustodyStatusID	= CustodyStatusID	,
					@EmpID				= EmpID
				FROM CashCustodyTable
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
			BEGIN
						
				SET @ErrorMessage = 'Custody must be Paid'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			EXECUTE CashCustodyTable_ReceiptAutomatic	@ReceiptAccountID			, @EmpID					, 
														@PropertyReceiveDate		, @ReceiptAmount			, 
														@DescriptionEn				, @DescriptionAr			,
														@CurrencyID					, @MainCurrencyID			, 
														@ExchangeRate				, NULL						,
														NULL						, NULL						,
														NULL						, NULL						, 
														NULL						, NULL						,
														NULL						, NULL						,
														@ReferenceTableName			, @ReferenceTableRecordID	, 
														@CompanyID					, @LanguageID				, 
														@ErrorMessage	OUTPUT
				
		END
				
		ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Bank'
			BEGIN
				
				SET @ErrorMessage =  ' When Method Type is Bank Transfeer or e-Receipt the Receipt Account Type must be Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي ااو دفع الكتروني يجب ان يكون نوع حساب الاستلام هو بنك'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT @ReceiptCompanyID = BankCompanyID
				FROM BankTable
			WHERE ID = @ReceiptAccountID

		END
				
		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
					
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN
							
				SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
				RAISERROR (@ErrorMessage , 18 , 1)
				RETURN

			END

		END
				
		ELSE
		BEGIN
						
			SET @ErrorMessage = 'Receipt method is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
				
		END
			
	END
			
	ELSE
	BEGIN
			
		SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Method Type ### ### END

	-- ### ### Receipt Account Type ### ### START
	IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' )
	BEGIN
				
		SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Account Type ### ### END
				
	SET @DimensionTransID_IN = NULL


	EXECUTE AccountJournalTrans_CreateAutomatic_NEW_NEW @ID_Journal						, @VoucherID							,
														@ID_Journal_Trans		OUTPUT	, 0										,
														@ReceiptAccountTypeID			, @ReceiptAccountID						,
														@ReceiptAmount					, 0										,  
														@MainCurrencyReceiptAmount		, 0										,
														@CurrencyID						, @ExchangeRate							,
														NULL							, NULL									,
														NULL							, 
														@DescriptionEn					, @DescriptionAr						, 
														NULL							, NULL									, 
														NULL							, NULL									, 
														NULL							,
														NULL							, NULL									, 
														NULL							,
														0								, 0										,
														@DimensionTransID_IN			, 
														NULL							, NULL									,
														NULL							, NULL									, 
														NULL							, NULL									,
														NULL							, NULL									,
														NULL							,
														@ReferenceTableName				, @ReferenceTableRecordID				,
														''								,
														@LedgerAccountID_OUT	OUTPUT	, @OffsetLedgerAccountID_OUT	OUTPUT	,
														@ReceiptCompanyID				, @UserID								,
														@LanguageID						, @ErrorMessage					OUTPUT

	IF @ReceiptMethodTypeID = 'Cheque'
	BEGIN

		EXECUTE CashReceiptCheques_Receive	@ReceiptBankNameID			, @ReceiptChequeNumber			,
											@ReceiptChequeID 	OUTPUT	,
											@PropertyReceiveDate		, @ReceiptChequeDate			,
											@ReceiptAccountTypeID		, @ReceiptAccountID				,
											@CashierID					, @ReceiptMethodID				,
											'Customer'					, @CustID						,
											@ID_Journal					, @ID_Journal_Trans				,
											'REsPropertyReceive'		, @PropertyReceiveID			,
											@ReferenceTableName			, @ReferenceTableRecordID		,
											@UserID						, @PropertyReceiveDate			,
											@CompanyID					, @UserID						, @LanguageID

	END
	

END



-- SQL_STORED_PROCEDURE REsPropertyReceiveReceipts_Validate


CREATE PROCEDURE[dbo].[REsPropertyReceiveReceipts_Validate]
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	DECLARE	@PropertyReceiveID					INT
	
	DECLARE @ReceiptAmount						DECIMAL(18,6)		DECLARE @MainCurrencyReceiptAmount			DECIMAL(18,6)

	DECLARE	@ReceiptMethodID					INT					DECLARE @ReceiptMethodTypeID				VARCHAR(50)
	DECLARE @ReceiptAccountTypeID				VARCHAR(50)			DECLARE	@ReceiptAccountCode					VARCHAR(50)
	DECLARE @ReceiptAccountID					INT
	
	DECLARE	@ReceiptBankNameID					INT					DECLARE	@ReceiptChequeNumber				INT
	DECLARE	@ReceiptChequeDate					DATE
	
	DECLARE @CashierID							INT					DECLARE @CashierStatusID					VARCHAR(50)
	DECLARE @CashierMangaedByUser				INT					DECLARE @CashierEmpID						INT
	
	DECLARE	@CustodyStatusID					VARCHAR(50)

	DECLARE	@TransCount							INT					DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@PropertyReceiveID			= PropertyReceiveID			,
			@ReceiptAmount				= ReceiptAmount 			, @MainCurrencyReceiptAmount	= MainCurrencyReceiptAmount	,
			@ReceiptMethodID			= ReceiptMethodID			, @ReceiptMethodTypeID			= ReceiptMethodTypeID		,
			@ReceiptAccountTypeID		= ReceiptAccountTypeID		, @ReceiptAccountCode			= ReceiptAccountCode		,
			@ReceiptAccountID			= ReceiptAccountID			, 
			@ReceiptBankNameID			= ReceiptBankNameID			, @ReceiptChequeDate			= ReceiptChequeDate			,
			@ReceiptChequeNumber		= ReceiptChequeNumber
		FROM REsPropertyReceiveReceipts
	WHERE ID = @ID
	
	IF ISNULL(@ReceiptAmount , 0) <= 0
	BEGIN
			
		SET @ErrorMessage = 'Receipt Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ الاستلام صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

	IF ISNULL(@MainCurrencyReceiptAmount , 0) <= 0
	BEGIN
			
		
		SET @ErrorMessage = 'Main Currency Amount Is Zero'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'مبلغ العمله الرئيسيه صفر'
			
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	-- ### ### Receipt Method Type ### ### START
	IF @ReceiptMethodID IS NULL
	BEGIN
				
		SET @ErrorMessage =  'Receipt Method is empty' 					
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'طريقة الاستلام فارغه '

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
		
	ELSE IF @ReceiptMethodTypeID IS NOT NULL 
	BEGIN
				
		IF @ReceiptAccountTypeID IS NULL
		BEGIN
			
			SET @ErrorMessage = 'Receipt Account Type is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'
			
			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
		END

		ELSE IF @ReceiptAccountCode IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account Code is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رمز حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END

		ELSE IF @ReceiptAccountID IS NULL
		BEGIN
					
			SET @ErrorMessage = 'Receipt Account is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'رقم حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN

		END
					
		IF @ReceiptMethodTypeID = 'Cheque'
		BEGIN
											
			IF ISNULL(@ReceiptChequeNumber , 0) = 0 OR (@ReceiptChequeDate IS NULL) OR (@ReceiptBankNameID IS NULL)
			BEGIN
								
				SET @ErrorMessage =  ' Fill Cheque Details Bank, Number and Date'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  ' أملئ المعلومات الخاصة بالشيك البنك ، رقم الشيك والتاريخ '
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END	
		END

		ELSE IF @ReceiptMethodTypeID <> 'Cheque' AND
			(@ReceiptChequeNumber IS NOT NULL OR @ReceiptChequeDate IS NOT NULL OR @ReceiptBankNameID IS NOT NULL)
		BEGIN
			
			SET @ErrorMessage =  ' Cheque Details must be empty' 										
			
			IF @LanguageID = 2
				SET @ErrorMessage =  'معلومات الشيك يجب ان تكون فارغه '
				
			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN
		END	
			
		ELSE IF @ReceiptMethodTypeID = 'Cash'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Cashier'
			BEGIN
								
				SET @ErrorMessage =  ' Whwn Method Type is Cash the Receipt Account Type must be Cashier'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام نقدي يجب ان يكون نوع حساب الاستلام هو الصندوق'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @CashierStatusID		= NULL
			SET @CashierMangaedByUser	= NULL
			SET @CashierEmpID			= NULL

			SELECT	@CashierStatusID		= StatusID		,
					@CashierMangaedByUser	= MangaedByUser
				FROM Cashiers
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CashierStatusID , '-') <> 'Active'
			BEGIN
							
				SET @ErrorMessage = 'Cashier must be Active'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الصندوق يجب ان يكون فعال'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
						
			IF @CashierMangaedByUser IS NOT NULL
			BEGIN

				SELECT @CashierEmpID = ID
					FROM HrEmpTable 
				WHERE UserID		= @CashierMangaedByUser
					AND EmpStatusID	= 'On Duty'

				IF @CashierEmpID IS NULL
				BEGIN
						
					SET @ErrorMessage = 'Cashier id is not belong to any employee'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'الكاشير غير معرف على اى موظف'
						
					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

			END
			ELSE
			BEGIN
							
				SET @ErrorMessage = 'Cashier managed by user is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'الكاشير غير معرف على اي مستخدم'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID = 'Custody' 
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Custody'
			BEGIN
								
				SET @ErrorMessage =  ' Whwn Method Type is Custody the Receipt Account Type must be Custody'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام عهده يجب ان يكون نوع حساب الاستلام هو عهده'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SELECT	@CustodyStatusID	= CustodyStatusID
				FROM CashCustodyTable
			WHERE ID = @ReceiptAccountID

			IF ISNULL(@CustodyStatusID , '-') <> 'Paid'
			BEGIN
							
				SET @ErrorMessage = 'Custody must be Paid'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'العهده يجب ان تكون مدفوعه'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID = 'Bank Transfeer'
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Bank'
			BEGIN
								
				SET @ErrorMessage =  ' Whwn Method Type is Bank Transfeer the Receipt Account Type must be Bank'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام تحويل بنكي يجب ان يكون نوع حساب الاستلام هو بنك'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END

		ELSE IF @ReceiptMethodTypeID IN('Card', 'Ledger')
		BEGIN
				
			IF @ReceiptAccountTypeID <> 'Ledger'
			BEGIN
								
				SET @ErrorMessage =  ' When Method Type is Card or ledger the Receipt Account Type must be Ledger'
				
				IF @LanguageID = 2
					SET @ErrorMessage =  'عندما يكون نوع الاستلام بطاقات يجب ان يكون نوع حساب الاستلام هو حسابات'
					
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

		END
			
		ELSE
		BEGIN
						
			SET @ErrorMessage = 'Receipt method is not defined'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'نوع حساب الاستلام غير معرف'

			RAISERROR(@ErrorMessage , 18 , 1 )
			RETURN
				
		END
	END
		
	ELSE
	BEGIN
				
		SET @ErrorMessage =  'Method Type related with Receipt method is not defined'
		
		IF @LanguageID = 2
			SET @ErrorMessage =  'لم يتم تعريف نوع الطريقة المتعلقة بطريقة الاستلام'
																		
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
	-- ### ### Receipt Method Type ### ### END

	-- ### ### Receipt Account Type ### ### START
	IF @ReceiptAccountTypeID NOT IN ('Ledger' , 'Bank' , 'Cashier' , 'Custody' ) 
	BEGIN
				
		SET @ErrorMessage = 'Receipt Account Type must be Ledger, Bank, Cashier or Custody'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'نوع حساب الاستلام يجب ان يكون حسابات، بنك، كاشير او عهده'

		RAISERROR(@ErrorMessage , 18 , 1 )
		RETURN

	END
	-- ### ### Receipt Account Type ### ### END

END



-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_Calculate

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsServiceVendorContractInvoices_Calculate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ServiceInvoiceID				INT					DECLARE	@ServiceInvoiceCode				VARCHAR(50)
	DECLARE @ServiceInvoiceStatusID			VARCHAR(50)			DECLARE @ServiceInvoiceDate				DATE
	DECLARE @ServiceContractID				INT					DECLARE @PropertyServiceID				INT
	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)			DECLARE @ExchangeRate					INT

	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)		DECLARE @NetTotalAfterTax				DECIMAL(18,6)		

	DECLARE	@NumberOfContract				INT					DECLARE @PropertyContractID				INT
	DECLARE	@PropertyContractCode			VARCHAR(50)	

	DECLARE @AccountTypeID					VARCHAR(50)			DECLARE	@AccountCode					VARCHAR(50)
	DECLARE @AccountID						INT
	DECLARE	@AccountNameAr					VARCHAR(250)		DECLARE	@AccountNameEn					VARCHAR(250)
	DECLARE @AccountPostingProfileID		INT					DECLARE	@PaymentTermID					INT	
	

	DECLARE @PropertyID						INT
	DECLARE @CustID							INT					DECLARE @CustCode						VARCHAR(250)
	DECLARE @CustDescriptionAr				VARCHAR(250)		DECLARE @CustDescriptionEn				VARCHAR(250)

	DECLARE	@ScheduleAmount					DECIMAL(18,6)		DECLARE	@ScheduleDate					DATETIME
	DECLARE	@LastScheduleAmount				DECIMAL(18,6)
	DECLARE @ScheduleDescriptionAr			VARCHAR(250)		DECLARE @ScheduleDescriptionEn			VARCHAR(250)

	DECLARE	@ServiceCode					VARCHAR(50)	
	DECLARE @ServiceDescriptionEn			VARCHAR(250)		DECLARE @ServiceDescriptionAr			VARCHAR(250)		

	DECLARE	@TransCount						INT					DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @ServiceInvoiceID			= ID							, @ServiceInvoiceCode		= Code						,
			@ServiceInvoiceStatusID		= ServiceInvoiceStatusID		, @ServiceInvoiceDate		= ServiceInvoiceDate		,
			@ServiceContractID			= ServiceContractID				, @PropertyServiceID		= PropertyServiceID			,
			@NetTotalAfterDiscount		= NetTotalAfterDiscount			, @NetTotalAfterTax			= NetTotalAfterTax			,
			@CurrencyID					= CurrencyID					, @ExchangeRate				= ExchangeRate				,
			@MainCurrencyID				= MainCurrencyID				
		FROM REsServiceVendorContractInvoices
	WHERE ID = @ID

	SELECT @ServiceCode				= Code			,  
		   @ServiceDescriptionEn	= DescriptionEn ,
		   @ServiceDescriptionAr	= DescriptionAr
		FROM REsServices
	WHERE ID = @PropertyServiceID

	IF @ServiceInvoiceStatusID = 'Fetched'
	BEGIN

		IF ISNULL(@NetTotalAfterTax , 0 ) <= 0
		BEGIN
			
			SET @ErrorMessage = 'Net Total After Tax  Must Be More Than Zero'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'القيمة بعد الضريبة لابد أن تكون أكبر من صفر '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @TransCount = 0

		--SELECT @TransCount = COUNT(REsPCS.ID)
		--	FROM REsPropertyContractServices REsPCS INNER JOIN
  --                      REsPropertyContracts REsPC ON REsPCS.PropertyContractID = REsPC.ID
		--WHERE REsPC.PropertyContractStatusID = 'Approved'
		--  AND REsPCS.PropertyServiceID = @PropertyServiceID

		SELECT @TransCount = COUNT(ID)
			FROM REsServiceVendorContractInvoiceTrans
		WHERE ServiceContractInvoiceID = @ID

		IF @TransCount = 0
		BEGIN
			
			SET @ErrorMessage = 'There are no property contracts associated with this service'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد عقود عقار مرتبطة بهذه الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		--SET @TransCount = 0

		--SELECT @TransCount = COUNT(REsPC.ID)
		--	FROM REsPropertyContracts REsPC LEFT OUTER JOIN
		--				REsPropertyContractServices REsPCS ON REsPCS.PropertyContractID = REsPC.ID
		--WHERE REsPC.PropertyContractStatusID = 'Approved'
		--  AND REsPCS.PropertyServiceID = @PropertyServiceID

		ELSE IF @TransCount > 0
		BEGIN
			
			SET @NumberOfContract		= @TransCount
			SET @ScheduleDate			= @ServiceInvoiceDate

			SET @ScheduleAmount			= @NetTotalAfterTax / @NumberOfContract
			
			SET @ScheduleAmount			= ISNULL( @ScheduleAmount , 0 )
			--IF ABS(@ScheduleAmount)		< 0.001 SET @ScheduleAmount = 0
			--SET @ScheduleAmount			= CAST (@ScheduleAmount AS NUMERIC(18,2))
			SET @ScheduleAmount			= DBO.Currency_GetRoundedValue(@ScheduleAmount, @CurrencyID, -1)


			SET @LastScheduleAmount	= @ScheduleAmount + (@NetTotalAfterTax - (@ScheduleAmount * @NumberOfContract))

			SET @TransCount = 1
		END


		 --### ### ### Insert Schedule SERVICES ### ### ###

		--DECLARE REsPropertyContracts CURSOR FOR 
		--	SELECT	REsPC.ID, REsPC.Code		, REsPC.CustID		, 
		--			CT.Code , CT.DescriptionEn	, CT.DescriptionAr
		--		FROM REsPropertyContracts REsPC 
		--				LEFT OUTER JOIN	CustTable CT ON REsPC.CustID = CT.ID 
		--				LEFT OUTER JOIN	REsPropertyContractServices REsPCS ON REsPCS.PropertyContractID = REsPC.ID
		--			WHERE REsPC.PropertyContractStatusID = 'Approved'
		--			  AND REsPCS.PropertyServiceID = @PropertyServiceID

		DECLARE REsServiceVendorContractInvoiceTrans CURSOR FOR 
			SELECT	PropertyContractID	, PropertyContractCode	, AccountID		, 
					AccountTypeID		, AccountCode
				FROM REsServiceVendorContractInvoiceTrans 
						--LEFT OUTER JOIN	CustTable CT ON SVCIT.CustID = CT.ID 
		OPEN REsServiceVendorContractInvoiceTrans
			
		FETCH NEXT FROM REsServiceVendorContractInvoiceTrans INTO	@PropertyContractID , @PropertyContractCode , @AccountID			,
																	@AccountTypeID		, @AccountCode			
			
		WHILE @@FETCH_STATUS = 0 
		BEGIN 
			
			IF @AccountTypeID IS NOT NULL 
			BEGIN
			
				IF @AccountCode IS NULL
				BEGIN
										
					SET @ErrorMessage = 'Account Code is not defined'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'رمز حساب الدائن غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				ELSE IF @AccountID IS NULL
				BEGIN
								
					SET @ErrorMessage = 'Account ID is not defined'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'رقم الحساب غير معرف'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END

				IF @AccountTypeID = 'Vendor'
				BEGIN

					SELECT	@AccountNameAr				= DescriptionAr			,
							@AccountNameEn				= DescriptionEn			,
							@AccountPostingProfileID	= VendPostingProfileID
						FROM VendTable
					WHERE ID = @AccountID

				END

				ELSE IF @AccountTypeID = 'Customer'
				BEGIN

					SELECT	@AccountNameAr				= DescriptionAr			,
							@AccountNameEn				= DescriptionEn			,
							@AccountPostingProfileID	= CustPostingProfileID
						FROM CustTable
					WHERE ID = @AccountID

				END

				ELSE IF @AccountTypeID NOT IN ('Customer' , 'Vendor')
				BEGIN
									
					SET @ErrorMessage = 'Account Type must be Customer or Vendor'
					
					IF @LanguageID = 2
						SET @ErrorMessage = 'نوع حساب يجب ان يكون عملاء او موردين'

					RAISERROR(@ErrorMessage , 18 , 1)
					RETURN

				END
			END
			ELSE
			BEGIN
						
				SET @ErrorMessage = 'Account type is not defined'
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'نوع الحساب غير معرف'

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ScheduleDescriptionEn	= 'Installment Services : ' + @ServiceDescriptionEn + 
											' For ' + @AccountCode + ' - ' + @AccountNameEn + 
											' In Date : ' + CONVERT( VARCHAR(50) , @ScheduleDate)
			SET @ScheduleDescriptionAr	= 'قسط خدمات : ' + @ServiceDescriptionAr + 
											' ل  ' + @AccountCode + ' - ' + @AccountNameAr + 
											' بتاريخ : ' + CONVERT( VARCHAR(50) , @ScheduleDate)

			IF @TransCount < @NumberOfContract
			BEGIN
				
				INSERT INTO REsPropertyContractSchedule
					(	CompanyID				, PropertyContractID		, PropertyContractCode	, ContractScheduleStatusID	, 
						AccountID				, AccountTypeID				, AccountCode			,
						DescriptionEn			, DescriptionAr				, Date					, 
						Amount					, TaxAmount					, NetTotalAfterTax		, 
						CurrencyID				, MainCurrencyID			, ExchangeRate			, 
						ServiceInvoiceID		, ContractServiceID			,
						UpdateDate				, LedgerAccountID			, Note
					)
				VALUES
					(	@CompanyID				, @PropertyContractID		, @PropertyContractCode	, 'InActive'				, 
						@AccountID				, @AccountTypeID			, @AccountCode			,
						@ScheduleDescriptionEn	, @ScheduleDescriptionAr	, @ScheduleDate				, 
						@ScheduleAmount			, 0							, @ScheduleAmount		, 
						@CurrencyID				, @MainCurrencyID			, @ExchangeRate			, 
						@ID						, NULL						,
						GETDATE()				, NULL						, ''
					)
	
				SET @TransCount	= @TransCount + 1
			END
			ELSE
			BEGIN
				
				INSERT INTO REsPropertyContractSchedule
					(	CompanyID				, PropertyContractID		, PropertyContractCode	, ContractScheduleStatusID	, 
						AccountID				, AccountTypeID				, AccountCode			,
						DescriptionEn			, DescriptionAr				, Date					, 
						Amount					, TaxAmount					, NetTotalAfterTax		, 
						CurrencyID				, MainCurrencyID			, ExchangeRate			, 
						ServiceInvoiceID		, ContractServiceID			,
						UpdateDate				, LedgerAccountID			, Note
					)
				VALUES
					(	@CompanyID				, @PropertyContractID		, @PropertyContractCode	, 'InActive'				, 
						@AccountID				, @AccountTypeID			, @AccountCode			,
						@ScheduleDescriptionEn	, @ScheduleDescriptionAr	, @ScheduleDate			, 
						@LastScheduleAmount		, 0							, @LastScheduleAmount	, 
						@CurrencyID				, @MainCurrencyID			, @ExchangeRate			, 
						@ID						, NULL						,
						GETDATE()				, NULL						, ''
					)

			END
		
			FETCH NEXT FROM REsServiceVendorContractInvoiceTrans INTO	@PropertyContractID , @PropertyContractCode , @AccountID	,
																		@AccountTypeID		, @AccountCode		
		END 
		CLOSE REsServiceVendorContractInvoiceTrans 
		DEALLOCATE REsServiceVendorContractInvoiceTrans

		UPDATE REsServiceVendorContractInvoices
			SET ServiceInvoiceStatusID	= 'Calculated'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
				
		SET @ErrorMessage = ' Status Should Be Fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مجلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END





-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_Cancel








-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContractInvoices_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_Clear




-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,15-8-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContractInvoices_Clear] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractInvoiceStatusID		VARCHAR(50)								
	DECLARE @ServiceContractInvoiceDate		DATE
	
	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate						INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			


	SELECT  @Code								= Code						,
			@ServiceContractInvoiceStatusID		= ServiceInvoiceStatusID	,
			@ServiceContractInvoiceDate			= ServiceInvoiceDate		,
			@CurrencyID							= CurrencyID						
		FROM REsServiceVendorContractInvoices
	WHERE ID = @ID

	
	IF @ServiceContractInvoiceStatusID IN ( 'Calculated' , 'Fetched')
	BEGIN
		
		DELETE FROM REsServiceVendorContractInvoiceTrans
			WHERE ServiceContractInvoiceID = @ID

		DELETE FROM REsPropertyContractSchedule
			WHERE ServiceInvoiceID = @ID
		 
		UPDATE REsServiceVendorContractInvoices
			SET	ServiceInvoiceStatusID = 'Created'
		WHERE ID = @ID

	END
	ELSE
	BEGIN		
		
		SET @ErrorMessage = ' Status Must Be Calculated or Fetched' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون محسوبة او مجلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END























-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContractInvoices_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	

	DECLARE @ServiceContractInvoiceSeqID	INT						DECLARE @ServiceContractInvoiceStatusID			VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractInvoiceDate				DATE

	DECLARE	@NetTotalBeforeDiscount			DECIMAL(18,6)			DECLARE	@DiscountTotal							DECIMAL(18,6)
	DECLARE	@NetTotalAfterDiscount			DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterDiscount		DECIMAL(18,6)
	DECLARE @NetTotalAfterTax				DECIMAL(18,6)			DECLARE @MainCurrencyNetTotalAfterTax			DECIMAL(18,6)
	DECLARE @TotalTax						DECIMAL(18,6)			DECLARE @MainCurrencyTotalTax					DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate							INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code								= Code									,
			@ServiceContractInvoiceStatusID		= ServiceInvoiceStatusID				,
			@ServiceContractInvoiceDate			= ServiceInvoiceDate					,
			@NetTotalBeforeDiscount				= ISNULL(NetTotalBeforeDiscount , 0)	,
			@DiscountTotal						= ISNULL(DiscountTotal , 0)				,
			@TotalTax							= ISNULL(TotalTax , 0)					,
			@CurrencyID							= CurrencyID						
		FROM REsServiceVendorContractInvoices
	WHERE ID = @ID

	IF @ServiceContractInvoiceStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @ServiceContractInvoiceSeqID	= ServiceContractInvoiceSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @ServiceContractInvoiceSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Service Contract Invoice Sequence Is Not Defined In The Real Estate Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل فاتورة عقد الخدمات غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@ServiceContractInvoiceSeqID, 
													@CompanyID					, @ServiceContractInvoiceDate	, 
													@Code OUTPUT				, @ErrorMessage OUTPUT			, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsServiceVendorContractInvoices
				SET Code = @Code
			WHERE ID = @ID
		
		END
		
		--############# Currency #################
		BEGIN
			SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
			IF @CurrencyID IS NULL
			BEGIN
							
				SET @ErrorMessage = ' Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' لاتوجد عملة '

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
		
			IF @MainCurrencyID IS NULL
			BEGIN
							
				SET @ErrorMessage = ' Main Currency IS NULL ' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END

			SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ServiceContractInvoiceDate)

			IF ISNULL(@ExchangeRate , 0) = 0
			BEGIN
							
				SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
				
				IF @LanguageID = 2
					SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN

			END
			
			UPDATE REsServiceVendorContractInvoices
				SET CurrencyID			= @CurrencyID		,
					MainCurrencyID		= @MainCurrencyID	,
					ExchangeRate		= @ExchangeRate		
			WHERE ID = @ID

		END
		--############# Currency #################

		SET @NetTotalBeforeDiscount			= DBO.Currency_GetRoundedValue(@NetTotalBeforeDiscount, @CurrencyID, -1)

		SET @DiscountTotal					= DBO.Currency_GetRoundedValue(@DiscountTotal, @CurrencyID, -1)

		SET @TotalTax						= DBO.Currency_GetRoundedValue(@TotalTax, @CurrencyID, -1)

		SET @NetTotalAfterDiscount			= @NetTotalBeforeDiscount - @DiscountTotal

		SET @NetTotalAfterDiscount			= DBO.Currency_GetRoundedValue(@NetTotalAfterDiscount, @CurrencyID, -1)

		SET @NetTotalAfterTax				= @NetTotalAfterDiscount + @TotalTax

		SET @NetTotalAfterTax				= DBO.Currency_GetRoundedValue(@NetTotalAfterTax, @CurrencyID, -1)

		SET @MainCurrencyNetTotalAfterDiscount	= @NetTotalAfterDiscount * @ExchangeRate
		SET @MainCurrencyNetTotalAfterTax		= @NetTotalAfterTax		 * @ExchangeRate
		SET @MainCurrencyTotalTax				= @TotalTax				 * @ExchangeRate

		SET @MainCurrencyNetTotalAfterDiscount			= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterDiscount, @MainCurrencyID, -1)

		SET @MainCurrencyNetTotalAfterTax				= DBO.Currency_GetRoundedValue(@MainCurrencyNetTotalAfterTax, @MainCurrencyID, -1)

		SET @MainCurrencyTotalTax						= DBO.Currency_GetRoundedValue(@MainCurrencyTotalTax, @MainCurrencyID, -1)

		UPDATE REsServiceVendorContractInvoices
			SET NetTotalBeforeDiscount					= @NetTotalBeforeDiscount				,			
				DiscountTotal							= @DiscountTotal						,
				NetTotalAfterDiscount					= @NetTotalAfterDiscount				,
				TotalTax								= @TotalTax								,
				NetTotalAfterTax						= @NetTotalAfterTax						,
				MainCurrencyNetTotalAfterDiscount		= @MainCurrencyNetTotalAfterDiscount	,
				MainCurrencyNetTotalAfterTax			= @MainCurrencyNetTotalAfterTax			,
				MainCurrencyTotalTax					= @MainCurrencyTotalTax				
		WHERE ID = @ID

		EXECUTE REsServiceVendorContractInvoices_Fetch	@MenuID , @ID , @CompanyID , @UserID , @LanguageID

	END
END



-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_Delete




-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsServiceVendorContractInvoices_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_Fetch

-- =============================================
-- Author:		<Mustafa,,Name>
-- Create date: <Create Date,19-6-2012,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsServiceVendorContractInvoices_Fetch] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ServiceContractInvoiceID		INT					DECLARE	@ServiceInvoiceCode				VARCHAR(50)
	DECLARE @ServiceInvoiceStatusID			VARCHAR(50)			DECLARE @ServiceInvoiceDate				DATE
	DECLARE @ServiceContractID				INT					DECLARE @PropertyServiceID				INT

	DECLARE	@TransCount						INT					DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @ServiceContractInvoiceID	= ID							, @ServiceInvoiceCode		= Code						,
			@ServiceInvoiceStatusID		= ServiceInvoiceStatusID		, @ServiceInvoiceDate		= ServiceInvoiceDate		,
			@ServiceContractID			= ServiceContractID				, @PropertyServiceID		= PropertyServiceID
		FROM REsServiceVendorContractInvoices
	WHERE ID = @ID

	IF @ServiceInvoiceStatusID = 'Created'
	BEGIN

		SET @TransCount = 0

		SELECT @TransCount = COUNT(REsPCS.ID)
			FROM REsPropertyContractServices REsPCS INNER JOIN
                        REsPropertyContracts REsPC ON REsPCS.PropertyContractID = REsPC.ID
		WHERE REsPC.PropertyContractStatusID = 'Approved'
		  AND REsPCS.PropertyServiceID = @PropertyServiceID

		IF @TransCount = 0
		BEGIN
			
			SET @ErrorMessage = 'There are no property contracts associated with this service'
			
			IF @LanguageID = 2
				SET @ErrorMessage = 'لا يوجد عقود عقار مرتبطة بهذه الخدمة'

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		INSERT INTO REsServiceVendorContractInvoiceTrans
			(	CompanyID			, ServiceContractInvoiceID	, PropertyContractID	, PropertyContractCode	, 
				AccountID			, AccountTypeID				, AccountCode			,
				PropertyID			, DescriptionEn				, DescriptionAr			, 
				BuildingArea		, PlotArea					, PercentageArea								,
				Note
			)
		SELECT	@CompanyID			, @ServiceContractInvoiceID	, REsPC.ID				, REsPC.Code			, 
				AccountID			, AccountTypeID				, AccountCode			,
				REsPC.PropertyID	, REsP.DescriptionEn		, REsP.DescriptionAr	,
				REsP.BuildingArea	, REsP.PlotArea				, REsP.BuildingArea / REsP.PlotArea * 100		,	
				''
			FROM REsPropertyContracts REsPC
				LEFT OUTER JOIN	REsProperties				REsP	ON REsPC.PropertyID			 = REsP.ID
				LEFT OUTER JOIN	REsPropertyContractServices REsPCS	ON REsPCS.PropertyContractID = REsPC.ID
		WHERE REsPC.PropertyContractStatusID	= 'Approved'
		  AND REsPCS.PropertyServiceID			= @PropertyServiceID
		  AND REsPCS.DurationID					IS NULL

		UPDATE REsServiceVendorContractInvoiceTrans
			SET PercentageArea = CAST (PercentageArea AS NUMERIC(18,6))
		WHERE ServiceContractInvoiceID = @ID

		UPDATE REsServiceVendorContractInvoices
			SET ServiceInvoiceStatusID	= 'Fetched'
		WHERE ID = @ID

	END

END


-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_FinalApprove

-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContractInvoices_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractInvoiceStatusID		VARCHAR(50)								
	DECLARE @ServiceContractInvoiceDate		DATE					
	
	DECLARE @PropertyContractID				INT						DECLARE	@ScheduleAmount						DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate						INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			


	SELECT  @Code								= Code						,
			@ServiceContractInvoiceStatusID		= ServiceInvoiceStatusID	,
			@ServiceContractInvoiceDate			= ServiceInvoiceDate		,
			@CurrencyID							= CurrencyID				,
			@ExchangeRate						= ExchangeRate								
		FROM REsServiceVendorContractInvoices
	WHERE ID = @ID

	
	IF @ServiceContractInvoiceStatusID = 'Requested'
	BEGIN
		
		DECLARE REsPropertyContractSchedule CURSOR FOR
			SELECT PropertyContractID , Amount
				FROM REsPropertyContractSchedule
					WHERE ServiceInvoiceID = @ID		 	
	
		OPEN REsPropertyContractSchedule
		FETCH NEXT FROM REsPropertyContractSchedule INTO	@PropertyContractID , @ScheduleAmount
		WHILE @@FETCH_STATUS = 0
		BEGIN
			
			SET @ScheduleAmount			= ISNULL( @ScheduleAmount , 0 )
			--IF ABS(@ScheduleAmount)		< 0.001 SET @ScheduleAmount = 0
			--SET @ScheduleAmount			= CAST (@ScheduleAmount AS NUMERIC(18,2))
			SET @ScheduleAmount			= DBO.Currency_GetRoundedValue(@ScheduleAmount, @CurrencyID, -1)


			UPDATE REsPropertyContracts
				SET NetTotalBeforeDiscount					= NetTotalBeforeDiscount		+ @ScheduleAmount	,
					NetTotalAfterDiscount					= NetTotalAfterDiscount			+ @ScheduleAmount	,
					NetTotalAfterTax						= NetTotalAfterTax				+ @ScheduleAmount	,
					ServiceNetTotalBeforeDiscount			= ServiceNetTotalBeforeDiscount + @ScheduleAmount	,
					ServiceNetTotalAfterDiscount			= ServiceNetTotalAfterDiscount	+ @ScheduleAmount	,
					ServiceNetTotalAfterTax					= ServiceNetTotalAfterTax		+ @ScheduleAmount	,
					MainCurrencyServiceNetTotalAftertax		= MainCurrencyServiceNetTotalAftertax + (@ScheduleAmount * @ExchangeRate)
			WHERE ID = @PropertyContractID

			FETCH NEXT FROM REsPropertyContractSchedule INTO	@PropertyContractID , @ScheduleAmount
		END

		CLOSE REsPropertyContractSchedule
		DEALLOCATE REsPropertyContractSchedule

		UPDATE REsPropertyContractSchedule
			SET ContractScheduleStatusID	= 'Active'
		WHERE ServiceInvoiceID = @ID

		-- Update REsServiceVendorContractInvoices
		UPDATE REsServiceVendorContractInvoices
			SET ServiceInvoiceStatusID		= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()		
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = ' Status Should Be Requested' 
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحالة لابد أن تكون مطلوبة' 

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
END




-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_FirstApprove







-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContractInvoices_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @ServiceContractInvoiceStatusID			VARCHAR(250)
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@ServiceContractInvoiceStatusID			= ServiceInvoiceStatusID					
		FROM REsServiceVendorContractInvoices 
	WHERE ID = @ID

	IF @ServiceContractInvoiceStatusID = 'Calculated'
	BEGIN

		UPDATE REsOwnersContracts 
				SET @ServiceContractInvoiceStatusID = 'Requested'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Calculated'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون محسوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_Reject




-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContractInvoices_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractInvoiceStatusID		VARCHAR(50)								
	DECLARE @ServiceContractInvoiceDate		DATE
	
	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate						INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			


	SELECT  @Code								= Code						,
			@ServiceContractInvoiceStatusID		= ServiceInvoiceStatusID	,
			@ServiceContractInvoiceDate			= ServiceInvoiceDate		,
			@CurrencyID							= CurrencyID						
		FROM REsServiceVendorContractInvoices
	WHERE ID = @ID

	
	IF @ServiceContractInvoiceStatusID IN ('Created' , 'Calculated' , 'Fetched')
	BEGIN
		
		DELETE FROM REsServiceVendorContractInvoiceTrans
			WHERE ServiceContractInvoiceID = @ID

		DELETE FROM REsPropertyContractSchedule
			WHERE ServiceInvoiceID = @ID

		UPDATE REsServiceVendorContractInvoices
			SET	ServiceInvoiceStatusID	= 'Rejected'	,
			PostedDate					= GETDATE()		,
			PostedUser					= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
	
		SET @ErrorMessage = 'Status Should Be Created or Calculated or Fetched '
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة او محسوبة او جلب ' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_ReturnBeginStep







-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContractInvoices_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	DECLARE @ServiceContractInvoiceStatusID			VARCHAR(250)
	DECLARE @ErrorMessage						VARCHAR(250)

	SELECT	@ServiceContractInvoiceStatusID			= ServiceInvoiceStatusID					
		FROM REsServiceVendorContractInvoices 
	WHERE ID = @ID

	IF @ServiceContractInvoiceStatusID = 'Requested'
	BEGIN

		UPDATE REsOwnersContracts 
				SET @ServiceContractInvoiceStatusID = 'Calculated'
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Calculated'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون محسوبة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsServiceVendorContractInvoices_Validate








-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContractInvoices_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsServiceVendorContracts_Cancel








-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContracts_Cancel] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END




-- SQL_STORED_PROCEDURE REsServiceVendorContracts_Create
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContracts_Create] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ServiceContractSeqID			INT						DECLARE @ServiceContractStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractDate			DATE
	DECLARE @ServiceContractDurationID		VARCHAR(50)				DECLARE @DurationNumber					INT
	DECLARE @ServiceContractStartDate		DATE					DECLARE @ServiceContractEndDate			DATE
	DECLARE @Amount							DECIMAL(18,6)			DECLARE @MainCurrencyAmount				DECIMAL(18,6)

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code						= Code						,
			@ServiceContractStatusID	= ServiceContractStatusID	,
			@ServiceContractDate		= ServiceContractDate		,
			@Amount						= Amount					,
			@ServiceContractDurationID	= ServiceContractDurationID	,
			@ServiceContractStartDate	= ServiceContractStartDate	,
			@DurationNumber				= DurationNumber			,
			@CurrencyID					= CurrencyID						
		FROM REsServiceVendorContracts
	WHERE ID = @ID
	
	IF @ServiceContractStatusID = 'Created'
	BEGIN
		
		IF @Code = '****'
		BEGIN
			
			SELECT @ServiceContractSeqID	= ServiceContractSeqID
				FROM REsParameter
			WHERE ID = 1

			IF @ServiceContractSeqID IS NULL
			BEGIN
				
				SET @ErrorMessage = 'Service Contract ID Sequence Is Not Defined In The Real Estate Parameter' 
				
				IF @LanguageID = 2
					SET @ErrorMessage = 'تسلسل رقم عقد الخدمات غير معرف فى متغيرات العقارات'

				RAISERROR(@ErrorMessage, 18 , 1 )
				RETURN

			END
			
			EXECUTE SysSequences_GenerateSequence	@ServiceContractSeqID	, 
													@CompanyID				, @ServiceContractDate	, 
													@Code OUTPUT			, @ErrorMessage OUTPUT	, 1 
			IF @ErrorMessage <> 'OK'
			BEGIN
				RAISERROR(@ErrorMessage , 18 , 1)
				RETURN
			END

			UPDATE REsServiceVendorContracts
				SET Code			= @Code
			WHERE ID = @ID
		
		END
		
	END	

	--############# Currency #################
	BEGIN
		SET @MainCurrencyID = DBO.Currency_GetMainCurrency(@CompanyID)
		
		IF @CurrencyID IS NULL
		BEGIN
					
			SET @ErrorMessage = ' Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' لاتوجد عملة '

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		IF @MainCurrencyID IS NULL
		BEGIN
					
			SET @ErrorMessage = ' Main Currency IS NULL ' 
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' العملة الرئيسية غير موجودة ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END

		SET @ExchangeRate = DBO.Currency_GetExchangeRateByCurrency(@CompanyID , @CurrencyID , @MainCurrencyID , 0 , @ServiceContractDate)

		IF ISNULL(@ExchangeRate , 0) = 0
		BEGIN
						
			SET @ErrorMessage = ' Exchange Rate IS NULL OR Equal Zero '
			
			IF @LanguageID = 2
				SET @ErrorMessage = ' معدل الصرف فارغ أو يساوى صفر ' 

			RAISERROR(@ErrorMessage , 18 , 1)
			RETURN

		END
		
		UPDATE REsServiceVendorContracts
			SET CurrencyID			= @CurrencyID		,
				MainCurrencyID		= @MainCurrencyID	,
				ExchangeRate		= @ExchangeRate		
		WHERE ID = @ID

	END
	--############# Currency #################

	--############# Contract End Date #################

	IF @ServiceContractDurationID = 'Day'
	BEGIN
		SET @ServiceContractEndDate =  DATEADD(DAY , -1 , (DATEADD(DAY, @DurationNumber , CONVERT(DATE , @ServiceContractStartDate )) ))  
	END
	ELSE IF @ServiceContractDurationID = 'Month'
	BEGIN
		SET @ServiceContractEndDate =  DATEADD(DAY , -1 , (DATEADD(MONTH, @DurationNumber , CONVERT(DATE , @ServiceContractStartDate )) ))  
	END
	ELSE IF @ServiceContractDurationID = 'Year'
	BEGIN
		SET @ServiceContractEndDate =  DATEADD(DAY , -1 , (DATEADD(YEAR, @DurationNumber , CONVERT(DATE , @ServiceContractStartDate )) ))  
	END
	ELSE
	BEGIN
		SET @ServiceContractEndDate =  @ServiceContractStartDate  
	END

	SET @MainCurrencyAmount			= ISNULL(@Amount , 0) * @ExchangeRate
			
	SET @MainCurrencyAmount			= DBO.Currency_GetRoundedValue(@MainCurrencyAmount, @MainCurrencyID, -1)

	UPDATE REsServiceVendorContracts
		SET ServiceContractEndDate	= @ServiceContractEndDate	,
			MainCurrencyAmount		= @MainCurrencyAmount
	WHERE ID = @ID

	--############# Contract End Date #################
END



-- SQL_STORED_PROCEDURE REsServiceVendorContracts_Delete




-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE[dbo].[REsServiceVendorContracts_Delete] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
	
	SET @ID = @ID
END




-- SQL_STORED_PROCEDURE REsServiceVendorContracts_FinalApprove


-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContracts_FinalApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ServiceContractSeqID			INT						DECLARE @ServiceContractStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractDate			DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code						= Code						,
			@ServiceContractStatusID	= ServiceContractStatusID	,
			@ServiceContractDate		= ServiceContractDate		,
			@CurrencyID					= CurrencyID						
		FROM REsServiceVendorContracts
	WHERE ID = @ID

	IF @ServiceContractStatusID = 'Requsted'
	BEGIN

		-- Update REsServiceVendorContracts
		UPDATE REsServiceVendorContracts
			SET ServiceContractStatusID		= 'Approved'	,
				PostedUser					= @UserID		,
				PostedDate					= GETDATE()		
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requsted'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END

END




-- SQL_STORED_PROCEDURE REsServiceVendorContracts_FirstApprove

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContracts_FirstApprove] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
DECLARE @ServiceContractSeqID			INT						DECLARE @ServiceContractStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractDate			DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)	

	SELECT  @Code						= Code						,
			@ServiceContractStatusID	= ServiceContractStatusID	,
			@ServiceContractDate		= ServiceContractDate		,
			@CurrencyID					= CurrencyID						
		FROM REsServiceVendorContracts
	WHERE ID = @ID

	IF @ServiceContractStatusID = 'Created'
	BEGIN
	
		UPDATE REsServiceVendorContracts
			SET ServiceContractStatusID		= 'Requsted'			
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة منشأة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsServiceVendorContracts_Reject
-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContracts_Reject] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN

	DECLARE @ServiceContractStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractDate			DATE

	DECLARE	@ErrorMessage					VARCHAR(250)			

	SELECT  @Code						= Code						,
			@ServiceContractStatusID	= ServiceContractStatusID	,
			@ServiceContractDate		= ServiceContractDate							
		FROM REsServiceVendorContracts
	WHERE ID = @ID

	IF @ServiceContractStatusID = 'Created'
	BEGIN

		UPDATE REsServiceVendorContracts 
			SET ServiceContractStatusID		= 'Rejected'	,
				PostedDate					= GETDATE()		,
				PostedUser					= @UserID
		WHERE ID = @ID

	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Created'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'الحاله يجب ان تكون منشأة' 
				
		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsServiceVendorContracts_ReturnBeginStep

-- =============================================
-- Author:		<AbuBaker,,Name>
-- Create date: <Create Date,,21-07-2018>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContracts_ReturnBeginStep] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN
DECLARE @ServiceContractSeqID			INT						DECLARE @ServiceContractStatusID		VARCHAR(50)								
	DECLARE @Code							VARCHAR(50)				DECLARE @ServiceContractDate			DATE

	DECLARE @CurrencyID						VARCHAR(4)
	DECLARE @MainCurrencyID					VARCHAR(4)				DECLARE @ExchangeRate					INT
		
	DECLARE	@ErrorMessage					VARCHAR(250)	

	SELECT  @Code						= Code						,
			@ServiceContractStatusID	= ServiceContractStatusID	,
			@ServiceContractDate		= ServiceContractDate		,
			@CurrencyID					= CurrencyID						
		FROM REsServiceVendorContracts
	WHERE ID = @ID

	IF @ServiceContractStatusID = 'Requsted'
	BEGIN
	
		UPDATE REsServiceVendorContracts
			SET ServiceContractStatusID	= 'Created'			
		WHERE ID = @ID
	
	END
	ELSE
	BEGIN
		
		SET @ErrorMessage = 'Status Should Be Requsted'
		
		IF @LanguageID = 2
			SET @ErrorMessage = 'لابد أن تكون الحالة مطلوبة'

		RAISERROR(@ErrorMessage , 18 , 1)
		RETURN

	END
			
END




-- SQL_STORED_PROCEDURE REsServiceVendorContracts_Validate





-- =============================================
-- Author:		<Abubaker,,Name>
-- Create date: <Create Date,18-7-2018,>
-- Description:	<Serial,,>
-- =============================================
CREATE PROCEDURE [dbo].[REsServiceVendorContracts_Validate] 
	@MenuID INT , @ID INT , @CompanyID INT , @UserID INT , @LanguageID INT
AS
BEGIN	
	DECLARE	@Code					VARCHAR(250)
	
END



